'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
require('../builds/web/bundle.js');
const {app:A,bout:B,commands:C,actors,arena}=PF;

function ring(id=0,side=0,calm=false){
  const g=A.create(PF_ASSETS.league,PF_ASSETS.atlas,false);
  g.presidents=true;g.mode='local';const foe=g.db[id].kit.foe??(id^1);g.pick=side?[foe,id]:[id,foe];g.cfg.calm=calm;
  A.start(g);g.s.phase='fight';g.s.fighters[0].x=1426;g.s.fighters[1].x=1646;
  g.s.fighters[side].meter=100;return g;
}
function draw(g){
  const ops=[];
  A.draw(new Proxy({},{get:(_,op)=>(...args)=>{
    for(const n of args.flat())if(typeof n==='number')assert.ok(Number.isFinite(n));
    ops.push([op,...args]);
  }}),g);
  return ops;
}
test('A knockout paces a 54 tick opening at 1/3 with hitstop, settles and finishes on schedule',()=>{
  for(const id of [0,1,2,3])for(const move of [C.P,C.HK,C.THROW,C.X])for(const side of [0,1]){
    const g=ring(id,side),s=g.s,down=s.fighters[1-side];
    down.hp=1;
    for(let t=0;t<70&&s.phase==='fight';t++)A.tick(g,!side&&!t?move:0,side&&!t?move:0);
    assert.equal(s.phase,'round_end',[id,move,side].join());
    assert.equal(s.winner,side);assert.equal(s.pause_ticks,116);assert.ok(s.freeze>0);
    let land=0,delta=0;
    for(let i=0;i<116;i++){
      assert.equal(B.slow(s),i<54);
      const y=down.y,motion=g.motion;
      const allowed=!s.freeze&&(i%3===0||i>=54);
      if([0,19,40,74].includes(i)){
        const labels=draw(g).filter(op=>op[0]==='label').map(o=>o[1]);
        assert.equal(labels.includes('K.O.'),i>=19&&i<72);
        if(i===74)assert.ok(labels.includes(side?'GANA J2':'GANA J1'));
      }
      A.tick(g,0,0);assert.equal(g.motion-motion,+allowed);
      if(!allowed)assert.equal(down.y,y);
      delta+=+(y!==down.y);
      land+=+s.events.some(e=>e.kind==='land'&&e.side!==side);
    }
    assert.ok(delta>=10);assert.equal(land,1);assert.equal(s.phase,'intro');
    assert.equal(s.round,2);assert.deepEqual(s.finisher,{});
  }
  const g=ring();g.s.clock=1;g.s.fighters[1].hp=99;
  A.tick(g,0,0);assert.ok(!B.slow(g.s));
  assert.ok(draw(g).some(o=>o[1]==='TIEMPO'));
});
test('Throw hands and tumble share the held frame and separate only after contact',()=>{
  for(const id of [0,1])for(const side of [0,1])for(const reverse of [true,false]){
    const g=ring(id,side),s=g.s,a=s.fighters[side],b=s.fighters[1-side];
    const frames=new Set(),falls=new Set(),rise=[];
    for(let t=0;t<43;t++){
      let key=t?0:C.THROW|(reverse?(side?C.R:C.L):0);
      A.tick(g,side?0:key,side?key:0);
      frames.add(actors.pose(g,a));falls.add(actors.pose(g,b));rise.push(actors.throw_height(g,b));
      if(s.freeze)assert.deepEqual([actors.pose(g,a),actors.pose(g,b)],[81,84]);
      if(t===22)draw(g);
    }
    assert.ok(frames.has(81)&&frames.has(82));assert.equal(frames.has(83),reverse);
    for(const cel of [84,85,86,87,88,89])assert.ok(falls.has(cel),'victim cel '+cel);
    assert.equal(Math.max(...rise),59);assert.equal(rise.at(-1),0);
  }
  const g=ring(0,0,true);
  for(let n=0;n<33;n++){
    A.tick(g,n?0:C.THROW,0);assert.equal(actors.throw_height(g,g.s.fighters[1]),0);
  }
});
test('Every special continues visually after its active window without dealing extra damage',()=>{
  for(let id=0;id<PF_ASSETS.league.kits.length;id++)for(const key of B.KEYS){
    const g=ring(id),s=g.s,f=s.fighters[0],enemy=s.fighters[1];
    f.x=800;enemy.x=2400;
    B.begin(s,g.db,f,key);const m=g.db[id].book[key];
    for(let t=0;t<=m.start;t++)A.tick(g,0,0);
    const echo=g.fx.find(e=>e.kind==='echo');assert.equal(echo.key,key);
    assert.equal(echo.life-echo.delay,key==='super'?50:28);assert.equal(echo.age,0);
    for(let t=1;t<echo.life;t++){
      A.tick(g,0,0);assert.ok(g.fx.includes(echo));
      if(t===echo.delay+12){
        assert.equal(B.strike(g.db,f).length,0);
        draw(g);
      }
    }
    A.tick(g,0,0);assert.ok(!g.fx.includes(echo));
  }
});
