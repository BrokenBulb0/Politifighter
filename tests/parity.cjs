'use strict';
// Compare the actual Godot trace with the portable build without sharing fixtures.
const assert=require('node:assert/strict');
require('../builds/web/bundle.js');
const {bout:B,cpu:AI}=PF;
const db=B.library(PF_ASSETS.league), trace=[];
for(let i=0;i<4;i++)for(let j=0;j<4;j++){
  const s=B.create(i,j);s.seed=(i+1)*1709+j*37;
  const a=AI.init(),b=AI.init();
  while(s.phase!=='done'&&s.ticks<36000)B.step(s,db,AI.choose(a,s,db,0,1),AI.choose(b,s,db,1,2));
  assert.equal(s.phase,'done');
  trace.push([s.ticks,s.winner,s.points,s.fighters[0].hp,s.fighters[1].hp]);
}
console.log(JSON.stringify(trace));
if(process.argv[2]){
  const log=require('node:fs').readFileSync(process.argv[2],'utf8');
  const found=log.split('\n').find(s=>s.startsWith('PF_TRACE '));
  assert.ok(found,'No native trace');
  assert.deepEqual(JSON.parse(found.slice(9)),trace);
  console.log('Godot and portable results agree for all 16 matchups.');
}
