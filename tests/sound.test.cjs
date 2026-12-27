'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const {createHash}=require('node:crypto');
const fs=require('node:fs');
require('../builds/web/bundle.js');
const {cues:FX,app:A,bout:B,commands:C}=PF;
const game=()=>A.create(PF_ASSETS.league,PF_ASSETS.atlas,true);

test('Native WAV and web PCM16 samples agree, with unique attacks and clean endings',()=>{
  const hashes=new Set();
  const releases=new Set(Object.values(FX.TECHNIQUES).map(recipe=>recipe[1]));
  assert.equal(releases.size,20);
  assert.equal(FX.SAMPLES.length,42);
  for(const name of FX.SAMPLES){
    const data=Buffer.from(PF_ASSETS.effects[name],'base64');
    const file=fs.readFileSync('assets/audio/sfx/'+name+'.wav');
    assert.equal(file.readUInt32LE(24),22050);assert.equal(file.readUInt16LE(22),1);
    const bits=file.readUInt16LE(34);
    const pos=file.indexOf('data');assert.ok(pos>=36);
    const native=file.subarray(pos+8,pos+8+file.readUInt32LE(pos+4));
    assert.equal(data.length,16*native.length/bits);
    assert.ok(bits===16||bits===8);
    let peak=0,sq=0,offset=0,clips=0;
    for(let j=0;j<data.length;j+=2){
      const v=data.readInt16LE(j);
      if(v!==(bits===16?native.readInt16LE(j):(native[j/2]-128)*256))assert.fail(name+' PCM at '+j);
      peak=Math.max(peak,Math.abs(v));sq+=v*v;offset+=v;
      if(v===-32768||v===32767)clips++;
    }
    assert.ok(peak>2000&&peak<32767&&clips===0,name);
    assert.ok(Math.sqrt(2*sq/data.length)>300,name+' unexpectedly quiet');
    if(bits===16){
      assert.ok(Math.abs(2*offset/data.length)<16,name+' offset');
      assert.equal(data.readInt16LE(0),0);assert.equal(data.readInt16LE(data.length-2),0);
    }
    if(releases.has(name))assert.equal(bits,16);
    const signature=createHash('sha256').update(data).digest('hex');
    assert.ok(!hashes.has(signature));hashes.add(signature);
  }
});

test('Stereo follows the contact in arena coordinates without saturating or changing the simulation',()=>{
  const g=game();
  for(const pan of [-60,0,60]){
    g.pan=pan;
    for(const [x,want] of [[30,-50],[205,-25],[320,0],[435,25],[599,50]]){
      g.sounds.length=0;
      FX.event(g,{kind:'hit',detail:'storm',x:(x+64+pan)*4},1,5);
      assert.equal(g.sounds.length,2);
      assert.ok(g.sounds.every(row=>row[3]===want&&row[2]<=100));
    }
  }
  const a=game(),b=game();
  a.cfg.ambience=0;b.cfg.ambience=100;
  for(const s of [a,b]){s.mode='local';A.start(s)}
  for(let t=0;t<825;t++){
    const command=t%48===0?C.S:C.R;
    for(const s of [a,b])A.tick(s,command,C.G);
  }
  assert.deepEqual(a.s,b.s);assert.deepEqual(a.tape,b.tape);
  assert.ok(b.sounds.length>a.sounds.length);
  assert.deepEqual(a.sounds,b.sounds.filter(row=>!['shutter','wings','scooter','crowd','quito_air','mayo_air'].includes(row[0])));
});

test('Ambience responds once to the stage, camera and flight clocks and respects reduced effects',()=>{
  for(const stage of [0,1]){
    const g=game();g.stage=stage;g.cfg.quality=2;
    g.s=B.create(0,1,false,false);
    for(let t=1;t<624;t++){g.motion=t;FX.scene(g)}
    const plays=id=>g.sounds.filter(row=>row[0]===id);
    assert.equal(plays('shutter').length,stage?3:2);
    assert.equal(plays('shutter')[0][3],stage?50:-50);
    assert.equal(plays('wings').length,1);
    assert.equal(plays('scooter').length,1);
    assert.equal(plays(stage?'mayo_air':'quito_air').length,2);
    g.sounds.length=0;
    g.motion=150-stage*83;g.s.freeze=5;
    FX.scene(g);assert.equal(g.sounds.length,0);
    g.s.freeze=0;g.cfg.calm=true;FX.scene(g);assert.equal(g.sounds.length,0);
    g.s.events=[{kind:'round_end'}];g.s.phase='round_end';FX.scene(g);assert.equal(plays('crowd').length,1);
    g.cfg.ambience=0;FX.scene(g);assert.equal(plays('crowd').length,1);
    A.action(g,'adjust',['ambience',1]);assert.equal(g.cfg.ambience,10);
    const other=game();assert.ok(A.restore(other,g.cfg));assert.equal(other.cfg.ambience,10);
    A.restore(other,{version:1,ambience:101});assert.equal(other.cfg.ambience,50);
  }
});
