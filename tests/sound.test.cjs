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
  assert.equal(releases.size,5*PF_ASSETS.league.kits.length);
  assert.equal(FX.SAMPLES.length,33+releases.size+Object.keys(require('../references/voice.json')).length);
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

test('Licensed close combat sounds fire on contact, air movement and ground impact',()=>{
  const log=require('../references/impacts.json');
  const g=game();g.s=B.create(0,1,false,false);
  const cases=[['hit','jab',1,'hook'],['hit','drive',3,'smash'],['hit','kick',2,'heel'],
    ['hit','sweep',2,'low'],['block','cross',2,'braced'],['active','throw',4,'clamp'],
    ['active','cross',2,'swing'],['active','axe',3,'arc'],['dash','',0,'gust'],
    ['land','',0,'step'],['land','knockdown',0,'ground']];
  assert.equal(cases.length,Object.keys(log.mix).length);
  for(const [kind,detail,power,name] of cases){
    g.sounds=[];g.s.fighters[0].tumble=detail==='knockdown';
    FX.event(g,{kind,side:0,x:1088,detail},0,power);
    assert.equal(g.sounds[0][0],name);assert.ok(g.sounds[0][3]<0);
    const sha=createHash('sha256').update(fs.readFileSync('assets/audio/sfx/'+name+'.wav')).digest('hex');
    assert.equal(sha,log.mix[name]);
  }
});

test('Only Bucaram uses the authorized first call, unchanged speed and independent voice level',()=>{
  const recorded=fs.readFileSync('assets/audio/sfx/ahora.wav');
  const entry=require('../references/voice.json').bucaram;
  assert.equal(createHash('sha256').update(recorded).digest('hex'),entry.sha256);
  assert.equal(recorded.readUInt32LE(40)/2,Math.round(22050*(entry.end_ms-entry.start_ms)/1000));
  for(const level of [0,30,100]){
    const g=game();
    for(let n=100;n>level;n-=10)A.action(g,'adjust',['voice',-1]);
    assert.equal(g.cfg.voice,level);
    const h=game();assert.equal(A.restore(h,g.cfg),true);
    assert.equal(h.cfg.voice,level);
    h.s=B.create(1,0,false,false);
    FX.event(h,{kind:'super',detail:'super',side:1,x:2304},0,6);
    FX.event(h,{kind:'super',detail:'super',side:0,x:840},1,6);
    assert.deepEqual(h.sounds.filter(q=>q[0]==='ahora'),level?[['ahora',100,level,50]]:[]);
    assert.equal(h.sounds.filter(q=>q[0]==='super').length,2);
  }
});

test('Effects, voices and ambience use independent levels in both audio adapters',()=>{
  const g=game();g.cfg.sound=0;g.cfg.voice=80;
  A.action(g,'voices');A.action(g,'listen');
  assert.ok(g.listening>0);
  assert.ok(g.sounds.some(q=>q[0]==='ahora'&&q[2]===80));
  assert.equal(FX.output_gain('hit',100,0),0);
  assert.ok(FX.output_gain('hit',100,72)>0);
  const samples=Object.values(require('../references/voice.json')).map(x=>x.sample);
  assert.deepEqual(Object.keys(FX.VOICE_GAIN).sort(),samples.slice().sort());
  for(const sample of samples.concat(FX.AMBIENT)){
    const gain=FX.output_gain(sample,100,0);
    assert.ok(gain>0&&gain<1);
    assert.equal(FX.output_gain(sample,0,100),0);
    assert.equal(FX.output_gain(sample,100,100),gain);
    assert.equal(FX.output_gain(sample,50,100),gain/2);
  }
  g.s=B.create(0,1,false,false);
  FX.event(g,{kind:'super',detail:'super',side:0,x:2304},0,6);
  assert.equal(g.duck,g.db[0].kit.phrase_frames);
});

test('All 70 opening tracks are distinct recordings and appear in the radio',()=>{
  const tracks=PF.arena.TRACKS;
  assert.equal(tracks.length,70);
  const hashes=tracks.map(name=>{
    assert.ok(PF.arena.MUSIC.includes(name));
    return createHash('sha256').update(fs.readFileSync('assets/audio/music/'+name+'.mp3')).digest('hex');
  });
  assert.equal(new Set(hashes).size,70);
  assert.deepEqual([...new Set(PF.arena.MUSIC)].sort(),Object.keys(PF.screens.SONGS).sort());
});

test('Every pair of archive quotes keeps the full WAV, pan and one speaker at a time, even on simultaneous supers',()=>{
  const g=game(),cast=g.db.map((d,i)=>i).filter(i=>g.db[i].kit.voice);
  assert.equal(cast.length,21);
  for(const actor of cast){
    const kit=g.db[actor].kit;
    const wav=fs.readFileSync('assets/audio/sfx/'+kit.voice+'.wav');
    assert.ok(Math.abs(wav.readUInt32LE(40)*60/(2*22050)-kit.phrase_frames)<=1,kit.id);
  }
  for(const left of cast)for(const right of cast){
    g.s=B.create(left,right,false,false);g.fx=[];g.sounds=[];g.duck=0;
    const first=g.db[left].kit,second=g.db[right].kit;
    FX.event(g,{kind:'super',detail:'super',side:0,x:544},left,6);
    FX.event(g,{kind:'super',detail:'super',side:1,x:2544},right,6);
    const speech=()=>g.sounds.filter(row=>FX.VOICE_GAIN[row[0]]);
    assert.deepEqual(speech(),[[first.voice,100,100,-50]]);
    assert.equal(g.sounds.filter(row=>row[0]==='super').length,2);
    for(let i=1;i<first.phrase_frames+3;i++)FX.advance_quotes(g);
    assert.equal(speech().length,1);
    FX.advance_quotes(g);
    assert.deepEqual(speech()[1],[second.voice,100,100,50]);
    assert.equal(g.fx.length,1);assert.equal(g.fx[0].actor,right);
    assert.equal(g.fx[0].age,0);assert.equal(g.fx[0].life,second.phrase_frames);
    for(let i=0;i<second.phrase_frames;i++)FX.advance_quotes(g);
    assert.equal(g.fx.length,0);
  }
});
