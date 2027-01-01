'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');
const path = require('node:path');
process.chdir(path.join(__dirname, '..'));
const source = execFileSync('python3',['tools/portable.py','input/commands','combat/bout','ai/cpu','input/touch'],{encoding:'utf8'});
require('node:vm').runInThisContext(source);
const {commands:C,bout:B,cpu:AI,touch:T} = PF;
const db = B.library(require('../data/league.json'));
const close = (a=0,b=0,dx=54) => {
  const s=B.create(a,b,false,false);
  s.fighters[0].x=1400;
  s.fighters[1].x=1400+dx*4;
  return s;
};
const tick = (s,l=0,r=0,n=1)=>{for(let i=0;i<n;i++)B.step(s,db,l,r);return s.events.map(e=>e.kind)};
test('start, active, recovery, hitstop, command buffer, cancel & damage scaling',()=>{
  const s=close(), [a,b]=s.fighters;
  tick(s,C.P,0,5);
  assert.equal(a.mode,'startup');assert.equal(b.hp,1000);
  assert.ok(tick(s).includes('hit'));assert.equal(b.hp,952);
  assert.equal(s.freeze,6);const clock=s.clock;
  tick(s,C.P);tick(s,0,0,5);
  assert.equal(a.age,6);assert.equal(s.clock,clock);
  tick(s);assert.equal(a.move,'mp');
  tick(s,0,0,8);assert.equal(b.combo,2);assert.equal(b.hp,890);
  const miss=close(0,0,160);
  tick(miss,C.P,0,8);assert.equal(miss.fighters[0].mode,'active');
  tick(miss,0,0,9);assert.equal(miss.fighters[0].mode,'recovery');
  tick(miss);assert.equal(miss.fighters[0].mode,'idle');
  assert.equal(miss.fighters[1].hp,1000);
});
test('six normal buttons, two lows and air normals',()=>{
  for(const [mask,key] of [[C.P,'lp'],[C.K,'lk'],[C.MP,'mp'],[C.MK,'mk'],[C.HP,'hp'],[C.HK,'hk'],[C.D|C.P,'cp'],[C.D|C.K,'ck']]){
    const s=close();tick(s,mask);assert.equal(s.fighters[0].move,key);
    tick(s,0,0,db[0].book[key].start);assert.ok(s.fighters[1].hp<1000,key);
  }
  for(const [mask,key] of [[C.P,'ap'],[C.K,'ak']]){
    const s=close();tick(s,C.U);tick(s,mask);assert.equal(s.fighters[0].move,key);
  }
});
test('guard direction, high and low block, precise guard and recovery',()=>{
  for(const [atk,def,guard] of [[C.P,C.R,true],[C.HK,C.G,true],[C.K,C.G,false],[C.K,C.G|C.D,true],[C.P,C.G,true]]){
    const s=close();tick(s,atk,def,14);assert.equal(s.fighters[1].hp===1000,guard);
  }
  const s=close();tick(s,C.P,0,5);assert.ok(tick(s,0,C.G).includes('parry'));
});
test('simultaneous contacts trade, priority interrupts, double KO draws',()=>{
  let s=close();tick(s,C.P,C.P,6);
  assert.deepEqual(s.fighters.map(f=>f.hp),[952,952]);
  s=close();tick(s,C.MP,0,3);tick(s,0,C.P,6);
  assert.equal(s.fighters[0].hp,1000);assert.ok(s.fighters[1].hp<1000);
  s=close();s.fighters.forEach(f=>f.hp=1);tick(s,C.P,C.P,6);
  assert.equal(s.winner,-1);assert.equal(s.phase,'round_end');assert.deepEqual(s.points,[0,0]);
});
test('throws ignore block, can be teched and miss airborne targets',()=>{
  let s=close();tick(s,C.P|C.K,C.G,5);assert.equal(s.fighters[1].hp,867);
  s=close();tick(s,C.P|C.K,0,4);assert.ok(tick(s,0,C.THROW).includes('tech'));
  assert.equal(s.fighters[0].hp+s.fighters[1].hp,2000);
  s=close();tick(s,C.THROW,C.U,5);assert.equal(s.fighters[1].hp,1000);
});
test('special inputs relative to facing; casual and classic use same move data',()=>{
  for(const face of [1,-1]){
    const front=face===1?C.R:C.L,back=face===1?C.L:C.R;
    const quarter=[C.D,C.D|front,front];
    for(const [seq,mv] of [[[...quarter,C.P],'s0'],[[C.D,C.D|back,back,C.P],'s1'],[[C.D,C.D|back,back,C.K],'s2'],[[front,C.D,C.D|front,C.P],'s3'],[[...quarter,...quarter,C.P],'super']]){
      const c=C.fresh();c.assisted=false;
      for(const mask of seq)C.sample(c,mask,face,false,0,100,false);
      assert.equal(c.buf,mv);
    }
    for(const [dir,mv] of [[0,'s0'],[front,'s1'],[back,'s2'],[C.D,'s3']]){
      const c=C.fresh();C.sample(c,dir|C.S,face,false,0,100,false);assert.equal(c.buf,mv);
    }
  }
});
test('double tap, jump crossing and no stuck states',()=>{
  const s=close();tick(s,C.R);tick(s);tick(s,C.R);assert.equal(s.fighters[0].mode,'dash');
  tick(s,0,0,12);tick(s,C.R|C.U);tick(s,0,0,50);
  assert.equal(s.fighters[0].face,-1);assert.equal(s.fighters[1].face,1);
  for(const f of s.fighters){assert.equal(f.mode,'idle');assert.equal(f.y,0)}
});
test('meter gates super, super can be guarded, timeout and best of three',()=>{
  const s=close();tick(s,C.X);assert.equal(s.fighters[0].move,'');tick(s);
  s.fighters[0].meter=100;tick(s,C.X,C.G,30);
  assert.equal(s.fighters[0].meter,0);assert.ok(s.fighters[1].hp>900);
  tick(s,0,0,80);s.clock=1;tick(s);assert.equal(s.winner,0);
  tick(s,0,0,196);assert.equal(s.round,2);assert.equal(s.clock,5940);
  s.fighters[1].hp=1;tick(s,C.X);s.clock=1;tick(s);tick(s,0,0,120);
  assert.equal(s.phase,'done');assert.equal(s.points[0],2);
});
test('touch ownership, 8-way joystick, independent releases, cancel and sub-tick tap',()=>{
  for(const mirrored of [true,false]){
    const t=T.state(),cfg=T.settings();cfg.mirror=mirrored;
    const p=T.layout(cfg),[x,y]=p[0];
    const press=(i,id)=>T.pointer(t,cfg,p,1,id,p[i][0],p[i][1]);
    press(0,33);press(1,11);press(2,88);
    assert.equal(T.read(t),C.P|C.K);
    for(const [dx,dy,expected] of [[0,0,0],[1,0,C.R],[1,1,C.R|C.D],[0,1,C.D],[-1,1,C.L|C.D],[-1,0,C.L],[-1,-1,C.L|C.U],[0,-1,C.U],[1,-1,C.U|C.R]]){
      T.pointer(t,cfg,p,2,33,x+30*dx,y+30*dy);assert.equal(T.read(t),expected|C.P|C.K);
    }
    T.pointer(t,cfg,p,0,11,-99,888);assert.equal(T.read(t),C.K|C.R|C.U);
    T.pointer(t,cfg,p,3,33,0,0);assert.equal(T.read(t),C.K);
    T.reset(t);assert.equal(T.read(t),0);press(3,0);T.pointer(t,cfg,p,0,0,0,0);
    assert.equal(T.read(t),C.S);assert.equal(T.read(t),0);
  }
});
test('snapshots restore complete state, equal inputs converge exactly',()=>{
  const s=close(0,1);tick(s,C.P,C.MP,12);const replay=B.snapshot(s);
  for(let i=0;i<2400;i++){
    const masks=[i%11?0:C.P,i%37?C.L:C.S];tick(s,...masks);tick(replay,...masks);
    if(i%200===0)assert.deepEqual(replay,s);
  }
  assert.deepEqual(s,replay);
});
test('all pairings complete a best of three using seeded CPU decisions',()=>{
  for(let i=0;i<db.length;i++)for(let j=0;j<db.length;j++)for(let level=0;level<3;level++){
    const s=B.create(i,j),bots=[AI.init(),AI.init()];s.seed=(i+3)*(j+11)*17+level;
    while(s.phase!=='done' && s.ticks<36000){
      tick(s,...bots.map((bot,seat)=>AI.choose(bot,s,db,seat,level)));
      for(const f of s.fighters)assert.ok(f.hp>=0&&f.hp<=1000&&f.meter>=0&&f.meter<=100&&f.x>=B.FLOOR_LEFT&&f.x<=B.FLOOR_RIGHT&&f.y>=0);
    }
    assert.equal(s.phase,'done',JSON.stringify([i,j,level,s.fighters.map(f=>f.mode)]));
  }
});
test('throw chord tolerates two staggered presses without skipping startup',()=>{
  for(const [first,second] of [[C.P,C.K],[C.K,C.P]])for(const delay of [1,2,3]){
    const s=close();tick(s,first,0,delay);tick(s,first|second);
    const [a,b]=s.fighters;
    assert.equal(a.move,delay<=2?'throw':first===C.K?'lk':'lp');
    if(delay<=2){
      assert.equal(a.age,1);tick(s,0,0,3);assert.equal(b.hp,1000);
      tick(s);assert.equal(b.hp,867);
    }
  }
});
test('aerial KO settles and a captured target is discharged exactly once',()=>{
  const s=close();s.fighters[1].hp=1;
  tick(s,C.THROW,0,5);assert.equal(s.phase,'round_end');
  tick(s,0,0,18);assert.ok(s.fighters[1].y>0);
  tick(s,0,0,65);assert.equal(s.fighters[1].y,0);assert.equal(s.freeze,0);
  const q=close(2,3);q.fighters[0].meter=100;
  let total=0,high=0;
  for(let i=0;i<140;i++){
    const events=tick(q,i===0?C.X:0);
    if(events.includes('discharge'))total++;
    high=Math.max(q.fighters[1].y,high);
  }
  assert.equal(total,1);assert.equal(high,284);assert.equal(q.fighters[1].mode,'idle');
});

test('Four throws have individual launch arcs under both orientations and the same command costs',()=>{
  const arcs=new Set();
  for(let kit=0;kit<4;kit++)for(let side=0;side<2;side++)for(const assist of [true,false]){
    const s=close(kit,kit,54);
    const a=s.fighters[side],b=s.fighters[1-side];
    a.pad.assisted=assist;
    const input=side?[C.G,C.THROW]:[C.THROW,C.G];
    tick(s,...input,4);
    assert.equal(b.hp,1000);assert.equal(a.mode,'startup');
    tick(s,...input,1);
    assert.equal(b.hp,867);
    assert.equal(b.vy,db[kit].kit.grapple.lift);
    assert.equal(b.push,(side?-1:1)*db[kit].kit.grapple.push);
    assert.deepEqual(s.crossing,[]);
    const from=b.x;
    let peak=0;
    for(let i=0;i<52;i++){tick(s);peak=Math.max(peak,b.y)}
    arcs.add([peak,Math.abs(b.x-from)].join(':'));
    assert.ok(b.y===0&&b.mode==='idle'&&a.mode==='idle');
  }
  assert.equal(arcs.size,4);
});

test('Reverse throws change sides without escaping the floor or draining input during hitstop',()=>{
  let cases=0;
  for(let i=0;i<4;i++)for(let j=0;j<4;j++)for(const seat of [0,1])for(const corner of [0,1,2])for(const chord of [C.THROW,C.P|C.K]){
    const s=close(i,j);
    const gap=4*(db[i].kit.wide+db[j].kit.wide+6);
    s.fighters[0].x=[B.FLOOR_LEFT,1395,B.FLOOR_RIGHT-gap][corner];
    s.fighters[1].x=s.fighters[0].x+gap;
    const [x0,x1]=s.fighters.map(f=>f.x);
    const atk=s.fighters[seat],victim=s.fighters[1-seat];
    const mask=chord|(seat===0?C.L:C.R);
    tick(s,seat?0:mask,seat?mask:0);tick(s,0,0,4);
    assert.equal(victim.hp,867,[i,j,seat,gap].join('/'));
    assert.equal(atk.reverse,true);
    assert.deepEqual(s.crossing,[seat,0,atk.x,victim.x]);
    while(s.freeze){tick(s);assert.deepEqual(s.fighters.map(f=>f.x),[x0,x1])}
    for(let k=0;k<16;k++){
      tick(s);
      for(const f of s.fighters)assert.ok(f.x>=B.FLOOR_LEFT&&f.x<=B.FLOOR_RIGHT);
      assert.equal(atk.x+victim.x,x0+x1);
      if(k===7)assert.ok(victim.y>0&&Math.abs(atk.x-victim.x)<=1);
    }
    assert.deepEqual(s.crossing,[]);
    assert.deepEqual(s.fighters.map(f=>f.x),[x1,x0]);
    assert.deepEqual(s.fighters.map(f=>f.face),[-1,1]);
    tick(s,0,0,28);assert.ok(s.fighters.every(f=>f.mode==='idle'));
    cases++;
  }
  assert.equal(cases,192);
});

test('Breaking, hopping over and finishing during a reverse throw never starts a side switch',()=>{
  for(const escape of [C.THROW,C.U]){
    const s=close();tick(s,C.L|C.THROW,escape,7);assert.deepEqual(s.crossing,[]);
    assert.equal(s.fighters[1].hp,1000);
  }
  const ko=close();ko.fighters[1].hp=1;
  tick(ko,C.L|C.THROW,0,5);assert.equal(ko.phase,'round_end');assert.deepEqual(ko.crossing,[]);
  const legacy=close(3,1);legacy.rules=1;tick(legacy,C.L|C.THROW,0,5);
  assert.equal(legacy.fighters[1].vy,29);assert.equal(legacy.fighters[1].push,15);
  assert.deepEqual(legacy.crossing,[]);
});

test('Air guard needs G, respects parry timing and leaves old tapes unchanged',()=>{
  for(const [rules,input,when,event] of [[3,C.G,1,'block'],[3,C.G,6,'parry'],[2,C.G,1,'hit'],[1,C.G,1,'hit'],[3,C.R,1,'hit'],[3,C.G|C.D,1,'hit']]){
    const s=close(0,1,50);s.rules=rules;
    tick(s,C.U,C.U);
    for(let i=1;i<6;i++)tick(s,i===1?C.P:0,i>=when?input:0);
    assert.ok(tick(s,0,input).includes(event));
    const [a,b]=s.fighters;
    assert.equal(b.hp<1000,event==='hit');assert.ok(b.y>0);
    assert.equal(B.guarded(b,db[0].book.super,rules),false);
    assert.equal(B.guarded(b,db[0].book.lk,rules),false);
    assert.equal(B.guarded(b,db[0].book.throw,rules),false);
    assert.equal(B.guarded(a,db[1].book.ap,rules),false);
  }
});
test('Air punch chains into a kick on confirmed contact, never on block or whiff',()=>{
  for(const [rules,gap,guard,chains] of [[3,50,0,true],[2,50,0,false],[1,50,0,false],[3,180,0,false],[3,50,C.G,false]]){
    const s=close(0,1,gap);s.rules=rules;
    tick(s,C.U,C.U);tick(s,C.P,guard);tick(s,0,guard,5);
    const [a,b]=s.fighters;
    tick(s,C.K,guard);tick(s,0,guard,6);
    assert.equal(a.move==='ak',chains);
    if(chains){
      tick(s,0,0,7);
      assert.equal(b.combo,2);assert.ok(a.y>0&&b.y>0);
    }
    tick(s,0,0,60);
    assert.ok(a.y===0&&b.y===0);
  }
});
