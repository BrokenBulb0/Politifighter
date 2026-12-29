// Original PNG files stay intact. Boxes identify the 21 independently
// illustrated participants on six transparent still-art plates.
'use strict';
const fs=require('node:fs');
const assert=require('node:assert/strict');
const sharp=require('sharp');
const atlasFile='data/atlas.json';
const profiles=[
 [[180,2,192],[780,3,244],[128,632,232],[760,632,242]],
 [[175,0,230],[771,0,226],[125,636,232],[766,631,250]],
 [[213,32,227],[817,8,230],[194,635,203],[821,635,247]],
 [[190,0,250],[823,0,276],[181,628,252],[792,626,273]],
 [[177,0,206],[775,26,296],[189,627,216],[777,628,226]],
 [[301,0,463]]
];

function divide(axis){
  const mid=Math.floor(axis.length/2);
  let best=mid,score=Infinity;
  for(let pos=mid-55;pos<=mid+55;pos++){
    const cost=2*(axis[pos]+axis[pos-1])+axis[pos-2]+axis[pos+1]+Math.abs(pos-mid)/10;
    if(cost<score){score=cost;best=pos}
  }
  return best;
}
async function read(key,count){
  const {data,info:{width:w,height:h}}=await sharp('assets/fighters/sur/'+key+'.png')
    .ensureAlpha().raw().toBuffer({resolveWithObject:true});
  const solid=(x,y)=>data[4*(w*y+x)+3]>90;
  const rows=new Uint32Array(h);
  for(let y=0;y<h;y++)for(let x=0;x<w;x++)if(solid(x,y))rows[y]++;
  const boxes=[],ys=count===4?[0,divide(rows),h]:[0,h];
  for(let j=1;j<ys.length;j++){
    const t=ys[j-1],b=ys[j],cols=new Uint32Array(w);
    for(let y=t;y<b;y++)for(let x=0;x<w;x++)if(solid(x,y))cols[x]++;
    const xs=count===4?[0,divide(cols),w]:[0,w];
    for(let i=1;i<xs.length;i++){
      const l=xs[i-1],r=xs[i];
      let x0=r,y0=b,x1=l,y1=t,pixels=0;
      for(let y=t;y<b;y++)for(let x=l;x<r;x++)if(solid(x,y)){
        x0=Math.min(x,x0);y0=Math.min(y,y0);x1=Math.max(x,x1);y1=Math.max(y,y1);pixels++;
      }
      assert.ok(pixels>60000&&pixels<(b-t)*(r-l)*0.72,key+' alpha density');
      const left=Math.max(x0-2,l),top=Math.max(y0-2,t);
      boxes.push([left,top,Math.min(r,x1+3)-left,Math.min(b,y1+3)-top]);
    }
  }
  return {boxes,w,h};
}
async function main(){
  const atlas=JSON.parse(fs.readFileSync(atlasFile));
  const kits=JSON.parse(fs.readFileSync('data/league.json')).kits.slice(4);
  const writing=process.argv.includes('--write');
  let total=0;
  for(const [n,heads] of profiles.entries()){
    const stance='guardia'+(n+1);
    const {boxes,w,h}=await read(stance,heads.length);
    for(const [p,[x,y,s]] of heads.entries()){
      const name=kits[total++].id;
      const duel=boxes[p],profile=[x,y,s,s];
      const fields={stance,duel,profile,canvas:[w,h]};
      const [l,t,d,e]=duel;
      assert.ok(x>=0&&y>=0&&x+s<=w&&y+s<=h&&s>=150,name);
      assert.ok(x+s/2>l&&x+s/2<l+d&&y+s/2>t&&y+s/2<t+e/2,name);
      if(writing)Object.assign(atlas[name],fields);
      for(const [k,v] of Object.entries(fields))assert.deepEqual(atlas[name][k],v,name+' '+k);
    }
  }
  assert.equal(total,kits.length);
  if(writing)fs.writeFileSync(atlasFile,JSON.stringify(atlas,null,1)+'\n');
  console.log('Validated '+total+' static illustrations and profile windows.');
}
main().catch(e=>{console.error(e);process.exitCode=1});
