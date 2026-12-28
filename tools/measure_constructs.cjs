'use strict';
// Read-only sprite registration. Every cel is a separate original drawing.
// Measure connected opaque silhouettes on the unmodified transparent PNGs.
// Use their individual bounds, since contact frames often extend beyond an
// even grid and should not pick up a sliver of a neighbouring boot.
const fs=require('node:fs');
const path=require('node:path');
const assert=require('node:assert/strict');
const sharp=require('sharp');
const ROOT=path.resolve(__dirname,'..'),DIR=path.join(ROOT,'assets/constructs');
const file=path.join(ROOT,'data/constructs.json');
async function bounds(name){
  const {data,info:{width:w,height:h}}=await sharp(path.join(DIR,name+'.png')).ensureAlpha().raw().toBuffer({resolveWithObject:true});
  const total=w*h,mask=Buffer.alloc(total),queue=new Int32Array(total);
  for(let i=0;i<total;i++)if(data[i*4+3]>=118)mask[i]=1;
  const groups=[],label=new Int32Array(total);
  for(let origin=0;origin<total;origin++){
    if(!mask[origin])continue;
    let head=0,tail=1,x0=w,x1=0,y0=h,y1=0;
    queue[0]=origin;mask[origin]=0;
    while(head<tail){
      const addr=queue[head++],x=addr%w,y=Math.floor(addr/w);
      x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y);
      for(let dy=-1;dy<=1;dy++)for(let dx=-1;dx<=1;dx++){
        if(x+dx<0||x+dx>=w)continue;
        const next=addr+dy*w+dx;
        if(mask[next]){mask[next]=0;queue[tail++]=next}
      }
    }
    if(tail>500){
      groups.push({x0,x1,y0,y1,n:tail,id:origin+1});
      for(let a=0;a<tail;a++)label[queue[a]]=origin+1;
    }
  }
  groups.sort((a,b)=>b.n-a.n);
  const cels=groups.slice(0,16).sort((a,b)=>(a.y0+a.y1)-(b.y0+b.y1));
  const frames=[];
  for(let row=0;row<4;row++){
    const current=cels.slice(4*row,4*row+4).sort((a,b)=>a.x0-b.x0);
    for(const {x0,x1,y0,y1,n,id} of current){
      const x=Math.max(0,x0-1),y=Math.max(0,y0-1);
      const frame=[x,y,Math.min(x1+2,w)-x,Math.min(y1+2,h)-y];
      // A kick and a sweep often share a corner of their bounding boxes.
      // Split the crop at clear horizontal seams. The sprite is drawn using
      // a handful of contiguous subregions of the same untouched texture.
      const pieces=[];
      let band=null;
      for(let y2=y;y2<y+frame[3];y2++){
        let mineX=w, mineR=-1;
        for(let x2=x;x2<x+frame[2];x2++)if(label[y2*w+x2]===id){
          mineX=Math.min(mineX,x2);mineR=Math.max(mineR,x2);
        }
        let start=x, end=x+frame[2];
        for(let x2=x;x2<x+frame[2];x2++){
          const mark=label[y2*w+x2];
          if(!mark||mark===id)continue;
          if(x2<mineX)start=x2+1;
          else if(x2>mineR)end=Math.min(end,x2);
          else throw Error(name+' neighbouring silhouettes cross at '+x2+','+y2);
        }
        if(mineR<0)continue;
        if(!band||Math.max(band.start,start)>Math.min(band.left,mineX)||Math.min(band.end,end)<=Math.max(band.right,mineR)){
          band={start,end,top:y2,bottom:y2,left:mineX,right:mineR};
          pieces.push(band);
        }else{
          band.start=Math.max(start,band.start);band.end=Math.min(end,band.end);
          band.bottom=y2;band.left=Math.min(band.left,mineX);band.right=Math.max(band.right,mineR);
        }
      }
      if(pieces.length>1||pieces[0].start!==x||pieces[0].end!==x+frame[2]){
        frame.push(pieces.map(b=>[b.start,b.top,b.end-b.start,1+b.bottom-b.top]));
      }
      frames.push(frame);
      if(n<5000||x1-x0>w*.32||y1-y0>h*.31)console.error('Check',name,frames.length-1,n);
    }
  }
  if(process.argv.includes('--report')){
    console.log(name,groups.length,frames.map(([x,y,ww,hh])=>ww+'x'+hh).join(' '));
    for(const [i,[x,y,ww,hh]] of frames.entries()){
      let other=0;
      for(let yy=y;yy<y+hh;yy++)for(let xx=x;xx<x+ww;xx++)
        if(data[4*(yy*w+xx)+3]>=118)other++;
      const target=cels.slice(4*(i>>2),4*(i>>2)+4).sort((a,b)=>a.x0-b.x0)[i%4].n;
      if(other-target>50)console.log(name,i,'extra pixels',other-target);
    }
  }
  assert.equal(frames.length,16,name+' cell count');
  return frames;
}
(async()=>{
  const entries={};
  const selected=JSON.parse(fs.readFileSync(path.join(ROOT,'data/league.json'))).kits.map(k=>k.machine);
  for(const path of fs.readdirSync(DIR).sort()){
    if(!path.endsWith('.png'))continue;
    const id=path.slice(0,-4);
    if(selected.includes(id)||process.argv.includes('--report'))entries[id]=await bounds(id);
  }
  for(const id of selected)assert.ok(entries[id],id+' is missing');
  const body='{\n'+Object.keys(entries).map(k=>' "'+k+'": '+JSON.stringify(entries[k])).join(',\n')+'\n}\n';
  if(process.argv.includes('--check'))assert.equal(body,fs.readFileSync(file,'utf8'));
  else if(!process.argv.includes('--report'))fs.writeFileSync(file,body);
  console.log('Registered',Object.keys(entries).length,'sheets');
})().catch(error=>{console.error(error.message);process.exitCode=1});
