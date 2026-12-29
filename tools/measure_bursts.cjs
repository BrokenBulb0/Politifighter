'use strict';
// Measure transparent gutters independently on each row. Never rewrite the PNGs.
// The source-coordinate rectangles are shared by both renderers.
const fs = require('node:fs'), path = require('node:path');
const assert = require('node:assert/strict'), sharp = require('sharp');
const root = path.resolve(__dirname, '..');
function gutters(values) {
  const limits=[0], n=values.length;
  for(let center=1; center<4; center++){
    const target = Math.round(n*center/4);
    let best=target, score=Infinity;
    for(let j=target-90; j<target+90; j++){
      const density=values[j-1]+values[j]*2+values[j+1]+0.16*Math.abs(j-target);
      if(density<score){score=density;best=j}
    }
    limits.push(best);
  }
  return limits.concat(n);
}
async function measure(id) {
  const {data,info}=await sharp(path.join(root,'assets/fx',id+'.png')).ensureAlpha().raw().toBuffer({resolveWithObject:true});
  const {width:w,height:h}=info;
  const alpha=(x,y)=>data[(y*w+x)*4+3]>=110?1:0;
  const rows=Array(h).fill(0),cells=[];
  for(let y=0;y<h;y++)for(let x=0;x<w;x++)rows[y]+=alpha(x,y);
  const lines=gutters(rows);
  for(let j=0;j<4;j++){
    const a=lines[j],b=lines[j+1],cols=Array(w).fill(0);
    for(let x=0;x<w;x++)for(let y=a;y<b;y++)cols[x]+=alpha(x,y);
    const cuts=gutters(cols);
    for(let q=0;q<4;q++){
      const l=cuts[q],r=cuts[q+1];
      assert.ok(r-l>150&&b-a>150&&cols.slice(l,r).reduce((s,v)=>s+v,0)>8500,id);
      cells.push([l,a,r-l,b-a]);
    }
  }
  return cells;
}
(async()=>{
  const filename=path.join(root,'data/atlas.json'),atlas=JSON.parse(fs.readFileSync(filename));
  for(let idx=0;idx<7;idx++){
    const name='ultimas'+idx, rects=await measure(name);
    if(process.argv.includes('--write'))atlas[name]=rects;
    else assert.deepEqual(atlas[name],rects,name);
  }
  if(process.argv.includes('--write'))fs.writeFileSync(filename,JSON.stringify(atlas,null,1)+'\n');
  console.log('Validated 112 burst cels');
})().catch(error=>{console.error(error);process.exitCode=1});
