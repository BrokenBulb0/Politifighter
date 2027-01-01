'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
require('../builds/web/bundle.js');
const {bout:B,app:A,commands:C,cpu:AI,journal:J,rollback:R} = PF;
const {league,atlas} = PF_ASSETS;
const db = B.library(league);

function match(a,b){
  const s=B.create(a,b);
  s.fighters[1].pad.assisted=false;
  return s;
}

test('Malformed indices, values, duplicates and remote overrun never change the state',()=>{
  const n=R.create(B.create(0,1),0);
  for(const [seq,cmd] of [[0,0],[2,0],['1',0],[1,0.5],[1,-1],[1,C.ALL+1],[1,null],[1,false],[1,'3'],[1,NaN],[1,Infinity]]){
    assert.equal(R.receive(n,seq,cmd),false);
  }
  assert.equal(n.received,0);
  for(let i=1;i<=R.WINDOW;i++)assert.ok(R.receive(n,i,0));
  assert.equal(R.receive(n,R.WINDOW,12),false);
  assert.equal(R.receive(n,R.WINDOW+1,0),false);
  assert.deepEqual(n.remote,Array(R.WINDOW).fill(0));
});

test('Bounded prediction latches one chord while waiting and never repeats a remote attack',()=>{
  const n=R.create(B.create(1,2,false,false),0),t=J.empty();
  assert.ok(R.receive(n,1,C.G|C.P|C.L));
  for(let i=0;i<=R.WINDOW;i++)R.advance(n,db,0,t);
  assert.equal(n.view.ticks,1+R.WINDOW);
  assert.equal(n.known.ticks,1);
  assert.equal(t.ticks,1);
  for(const entry of n.local)assert.equal(entry[1],C.G|C.L);
  const chord=C.D|C.P|C.K;
  for(const input of [0,C.G,chord,C.S,0])assert.deepEqual(R.advance(n,db,input,t),[]);
  assert.equal(n.stalls,5);
  assert.equal(n.commits.length,0);
  assert.equal(n.local.length,R.WINDOW);
  assert.ok(R.receive(n,2,0));
  assert.deepEqual(R.advance(n,db,0,t),[2+R.WINDOW,chord]);
  assert.equal(n.buffer,0);
  assert.equal(n.known.ticks,2);
});

test('A speculative hit corrected to a block produces precisely one confirmed block',()=>{
  const s=B.create(0,1,false,false);
  s.fighters[0].x=1400;
  s.fighters[1].x=1400+54*4;
  const n=R.create(s,0),t=J.empty(),pg=A.create(league,atlas);
  for(let i=0;i<7;i++)R.advance(n,db,i===0?C.P:0,t);
  assert.ok(n.view.fighters[1].hp<1000);
  assert.equal(n.known.fighters[1].hp,1000);
  assert.equal(n.commits.length,0);
  for(let i=1;i<=7;i++)assert.ok(R.receive(n,i,C.G));
  R.advance(n,db,0,t);
  const events=[];
  for(const st of n.commits){
    events.push(...st.events.map(e=>e.kind));
    pg.s=st;
    A.update_view(pg);
  }
  assert.equal(events.filter(x=>x==='block').length,1);
  assert.equal(events.filter(x=>x==='hit').length,0);
  assert.equal(pg.fx.filter(f=>f.kind==='block').length,1);
  assert.equal(pg.shake,0);
  assert.equal(n.known.fighters[1].hp,1000);
  assert.equal(n.corrections,7);
});

function script(a,b,initial=match(a,b)){
  const s=B.snapshot(initial),bots=[AI.init(),AI.init()],stream=[];
  while(s.phase!=='done'&&s.ticks<24000){
    const keys=bots.map((bot,side)=>AI.choose(bot,s,db,side,2));
    stream.push(keys);
    B.step(s,db,...keys);
  }
  assert.equal(s.phase,'done');
  return stream;
}

for(const [a,b] of [[0,1],[2,3]])test('Asymmetric jitter, >8 tick stalls, canonical effects and both replays '+a+'/'+b,()=>{
  const stream=script(a,b),game=match(a,b);
  const peers=[0,1].map(seat=>({n:R.create(game,seat),queue:[],t:J.empty(),g:A.create(league,atlas),ref:B.snapshot(game)}));
  for(let wall=0;wall<40000&&peers.some(p=>p.n.known.phase!=='done');wall++){
    for(const {queue,n} of peers){
      while(queue.length&&queue[0][0]<=wall){
        const [,seq,mask]=queue.shift();
        assert.ok(R.receive(n,seq,mask));
      }
    }
    for(const [seat,{n,t,g,ref}] of peers.entries()){
      const outgoing=R.advance(n,db,n.stalled&&n.remote.length===0?0:stream[n.sent]?.[seat]||0,t);
      if(outgoing.length){
        const delay=wall%181<8?14:1+((wall*13+3)%(seat===0?3:7));
        peers[1-seat].queue.push([wall+delay,...outgoing]);
      }
      for(const confirmed of n.commits){
        B.step(ref,db,...stream[ref.ticks]);
        assert.deepEqual(confirmed,ref);
        g.s=confirmed;
        A.update_view(g);
      }
      assert.ok(n.local.length<=R.WINDOW);
      assert.ok(n.remote.length<=R.WINDOW);
      assert.ok(n.view.ticks-n.known.ticks<=R.WINDOW);
    }
  }
  for(const {n,t} of peers){
    assert.equal(n.known.phase,'done');
    assert.ok(n.corrections>0&&n.stalls>0);
    assert.equal(t.ticks,stream.length);
    t.summary=J.summary(n.known);
    assert.ok(J.valid(t));
    const replay=J.start({tape:t}),review=B.create(a,b);
    while(J.resume_round(replay,review,db)){}
    assert.ok(replay.ok);
    assert.deepEqual(review,n.known);
  }
  assert.deepEqual(peers[0].g.sounds,peers[1].g.sounds);
  assert.deepEqual(peers[0].t,peers[1].t);
});

function connected(leftAssist=false){
  const peers=[0,1].map(()=>A.create(league,atlas,true));
  for(const [seat,g] of peers.entries())assert.ok(A.join(g,seat,2,3,1,leftAssist,!leftAssist));
  const flush=()=>{
    for(const [seat,g] of peers.entries()){
      for(const msg of g.room.out.splice(0)){
        assert.ok(A.receive(peers[1-seat],msg),'unexpected message '+JSON.stringify(msg));
      }
    }
  };
  return {peers,flush};
}

test('Pause interrupts both players, consent can be withdrawn and abandonment does not award a win',()=>{
  const {peers:[a,b],flush}=connected();
  for(let i=0;i<110;i++){A.tick(a,C.R,0);A.tick(b,C.L,0);flush()}
  assert.equal(a.room.net.known.fighters[0].pad.held,C.R);
  assert.equal(b.room.net.known.fighters[1].pad.held,C.L);
  A.pause(a);A.interrupt(b);flush();
  assert.equal(a.screen,'pause');assert.equal(b.screen,'pause');
  A.pause(a);A.pause(b);A.interrupt(a);flush();
  assert.equal(a.screen,'pause');assert.equal(b.screen,'pause');
  const saved=B.snapshot(a.room.net.known);
  for(let i=0;i<15;i++){A.tick(a,C.HK,0);A.tick(b,C.S,0)}
  assert.deepEqual(a.room.net.known,saved);
  A.pause(a);flush();
  assert.equal(a.screen,'fight');assert.equal(b.screen,'fight');
  assert.equal(a.resume,35);assert.equal(b.resume,35);
  for(let i=0;i<60;i++){A.tick(a,0,0);A.tick(b,0,0);flush()}
  assert.equal(a.room.checked,120);assert.equal(b.room.checked,120);
  A.back(b);flush();A.action(a,'home');A.drop(b,'Conexión cerrada');
  for(const g of [a,b]){
    assert.equal(g.cfg.history.length,0);assert.equal(g.live,false);
    assert.equal(g.screen,'home');
  }
});

test('An invalid invitation, forged command, premature acknowledgement or disagreement fails closed',()=>{
  const first=A.create(league,atlas);
  for(const invite of [[0,league.kits.length,2,0,true,true],[2,0,1,0,true,true],[1,0,1,70,true,true],[1,0,1,-1,true,true],[0,0,1,1,true,0]]){
    assert.equal(A.join(first,...invite),false);
  }
  for(const packet of [false,{},null,['i',1.5,4],['i',1,C.ALL+1],['ack',13],['check',120,'?'],['ready',1],['hold',0],['ready',null],['end',1,'abc']]){
    const {peers:[a]}=connected();
    assert.equal(A.receive(a,packet),false);
    assert.equal(a.screen,'home');
    assert.equal(a.cfg.history.length,0);
  }
  const {peers:[a,b],flush}=connected();
  for(let i=0;i<120;i++){A.tick(a,0,0);A.tick(b,0,0);flush()}
  A.tick(a,0,0);A.tick(b,0,0);
  assert.ok(A.receive(b,a.room.out.shift()));
  const row=a.room.out.shift();assert.equal(row[0],'check');
  row[2]='invalid';
  assert.equal(A.receive(b,row),false);
  assert.equal(b.cfg.history.length,0);
});

for(const leftAssist of [true,false])test('Both applications confirm finish, cues, replay and history with variable delay and J1 assist '+leftAssist,()=>{
  const {peers}=connected(leftAssist);
  const stream=script(2,3,peers[0].room.net.known);
  const pending=[[],[]],recorded=[];
  for(let i=0;i<30000&&peers.some(p=>p.live);i++){
    for(const [seat,g] of peers.entries()){
      const q=pending[seat];
      while(q.length&&q[0][0]<=i){
        const msg=q.shift()[1];
        if(msg[0]==='ack')assert.equal(g.cfg.history.length,0);
        assert.ok(A.receive(g,msg),msg[0]+' to '+seat);
      }
      if(!g.live)continue;
      const n=g.room.net;
      A.tick(g,!n.stalled||n.remote.length?stream[n.sent]?.[seat]||0:0,C.ALL);
      if(g.s.phase==='done'&&g.live)assert.equal(g.cfg.history.length,0);
      for(const msg of g.room.out.splice(0)){
        if(msg[0]==='ack')recorded.push(seat);
        pending[1-seat].push([i+1+(i%239===5?19:seat+(i%4)),msg]);
      }
    }
  }
  for(const g of peers)assert.equal(g.room.net.known.ticks,stream.length,'the original input sequence must decide the match');
  assert.deepEqual(recorded.sort(),[0,1]);
  assert.deepEqual(peers[0].cfg.history,peers[1].cfg.history);
  assert.deepEqual(peers[0].sounds,peers[1].sounds);
  for(const g of peers){
    assert.equal(g.screen,'result');assert.equal(g.room.out.length,0);
    assert.equal(g.cfg.history[0].mode,'online');
    const visitor=A.create(league,atlas);
    assert.ok(A.restore(visitor,JSON.parse(JSON.stringify(g.cfg))));
    assert.deepEqual(visitor.cfg.history[0],g.cfg.history[0]);
    if(g.s.fighters.some(f=>f.hp===0)){
      const previous=g.s.ticks;
      A.review(g,0,true);assert.ok(g.replay.origin>0);
      assert.ok(previous-g.s.ticks<=PF.bout.OUTRO+225);
      for(let f=0;f<350&&!g.replay.ended;f++)A.tick(g,0,0);
      assert.ok(g.replay.ok);A.end_review(g);
      assert.equal(g.screen,'result');assert.equal(g.cfg.history.length,1);
    }
    A.review(g,0);
    for(let f=0;f<25000&&!g.replay.ended;f++)A.tick(g,0,0);
    assert.equal(g.replay.ok,true);
    A.end_review(g);assert.equal(g.screen,'result');
  }
});
