'use strict';
// A reproducible sparring sample, not a tournament ranking. Simulate both seats.
const assert=require('node:assert/strict');
const {performance}=require('node:perf_hooks');
require('../builds/web/bundle.js');
const {bout:B,cpu:AI}=PF;
const db=B.library(PF_ASSETS.league);
const seeds=Number(process.argv[2]||8), first=Number(process.argv[3]||9);
assert.ok(Number.isInteger(seeds)&&seeds>0&&Number.isInteger(first)&&first>0);
const names=db.map(f=>f.kit.id);
const results=db.map(()=>db.map(()=>0));
const styles=db.map(({kit})=>({id:kit.id,wins:0,matches:0,hits:0,throws:0,supers:0,counters:0,blocked:0,shots:0,damage:0}));
const totals={games:0,ticks:0,rounds:0,timeouts:0,draws:0};
const start=performance.now();
for(let i=0;i<db.length;i++)for(let j=0;j<db.length;j++){
  if(i===j)continue;
  for(let k=0;k<seeds;k++)for(const level of [0,1,2]){
    const s=B.create(i,j);s.seed=(k+first)*1471+level*977;
    const ids=[i,j],bots=[AI.init(),AI.init()];
    while(s.phase!=='done'&&s.ticks<42000){
      const left=AI.choose(bots[0],s,db,0,level),right=AI.choose(bots[1],s,db,1,level);
      const hp=[s.fighters[0].hp,s.fighters[1].hp];
      B.step(s,db,left,right);
      for(const e of s.events){
        if(e.kind==='round_end'){
          totals.rounds++;totals.timeouts+=Number(e.detail==='time');totals.draws+=Number(s.winner===-1);
        }
        if(e.side<0)continue;
        const rec=styles[ids[e.side]];
        if(e.kind==='hit'){
          rec.hits++;rec.shots+=Number(e.detail==='orb');rec.throws+=Number(e.detail==='throw');
          rec.damage+=hp[1-e.side]-s.fighters[1-e.side].hp;
        }
        if(e.kind==='super')rec.supers++;
        if(e.kind==='parry')rec.counters++;
        if(e.kind==='block')rec.blocked++;
      }
    }
    assert.equal(s.phase,'done','unresolved sparring match '+[i,j,s.seed]);
    totals.games++;totals.ticks+=s.ticks;
    const win=ids[s.winner],lose=ids[1-s.winner];
    styles[i].matches++;styles[j].matches++;results[win][lose]++;styles[win].wins++;
  }
}
const elapsed=performance.now()-start;
console.log(JSON.stringify({seeds,first,names,styles,results,totals},null,2));
console.error('Node '+process.version+', '+totals.games+' matches, '+totals.ticks+' steps in '+(elapsed/1000).toFixed(2)+' s, '+(elapsed*1000/totals.ticks).toFixed(2)+' us per step (CPU + simulation, no rendering)');
