'use strict';
// Compare native and portable simulations at phase changes, events and every second.
const assert=require('node:assert/strict');
const path=require('node:path');
const fs=require('node:fs');
require('../builds/web/bundle.js');
const {bout:B,cpu:AI}=PF;
const db=B.library(PF_ASSETS.league), trace=[];
const file=process.argv[2];
const records=file?fs.readFileSync(path.join(path.dirname(file),'states.ndjson'),'utf8').trim().split(/\r?\n/):[];
let index=0,total=0;
for(let i=0;i<db.length;i++)for(let j=0;j<db.length;j++){
  if((i>=4||j>=4)&&j!==db[i].kit.foe&&j!==(i+9)%db.length)continue;
  const s=B.create(i,j);s.seed=(i+1)*1709+j*37;
  const a=AI.init(),b=AI.init();
  while(s.phase!=='done'&&s.ticks<36000){
    const left=AI.choose(a,s,db,0,1),right=AI.choose(b,s,db,1,2);
    const before=s.phase;
    B.step(s,db,left,right);
    total++;
    if(file&&(s.ticks%60===0||s.events.length||s.phase!==before)){
      const tag='pair '+i+'/'+j+' at tick '+s.ticks;
      assert.ok(index<records.length,'Missing native checkpoint for '+tag);
      const native=JSON.parse(records[index++]);
      // JSON serializes -0 as 0, matching the integer coordinates of GDScript.
      const portable=JSON.parse(JSON.stringify([i,j,s,a,b,left,right]));
      try{assert.deepEqual(portable,native)}
      catch(e){console.error('First divergence in '+tag+' (record '+index+')');throw e}
    }
  }
  assert.equal(s.phase,'done');
  trace.push([s.ticks,s.winner,s.points,s.fighters[0].hp,s.fighters[1].hp]);
}
console.log(JSON.stringify(trace));
if(file){
  const log=fs.readFileSync(file,'utf8');
  const found=log.split('\n').find(s=>s.startsWith('PF_TRACE '));
  assert.ok(found,'No native trace');
  assert.deepEqual(JSON.parse(found.slice(9)),trace);
  assert.ok(index>total/60);
  assert.equal(index,records.length,'Extra native checkpoints');
  console.log('Godot and portable results agree for '+trace.length+' matchups. Full checkpoints:',index,'ticks:',total);
}
