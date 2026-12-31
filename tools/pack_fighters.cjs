// Compile the original, transparent drawings into one texture per actor.
// No artwork or animation is synthesized here. A cel can intrude into another
// cel's rectangular crop (a sleeve above a shoe, for example). Label connected
// components before packing. Keep antialiasing on the edges of each drawing.
'use strict';
const fs=require('node:fs');
const path=require('node:path');
const assert=require('node:assert/strict');
const sharp=require('sharp');
const root=path.resolve(__dirname,'..');
const sources=path.join(root,'references/cels');
const target=path.join(root,'assets/fighters');
const table=path.join(root,'data/actors.json');
const artists={bucaram:'ecu-1',milei:'arg-1'};
const check=process.argv.includes('--check'), report=process.argv.includes('--report');

async function bounds(file){
  const {data,info:{width:w,height:h,channels}}=await sharp(file).raw().toBuffer({resolveWithObject:true});
  assert.equal(channels,4,file);
  const total=w*h,mask=new Uint8Array(total),queue=new Int32Array(total);
  for(let i=0;i<total;i++)if(data[i*4+3]>=130)mask[i]=1;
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
      for(let i=0;i<tail;i++)label[queue[i]]=origin+1;
    }
  }
  groups.sort((a,b)=>b.n-a.n);
  const cells=groups.slice(0,9).sort((a,b)=>(a.y0+a.y1)-(b.y0+b.y1));
  const frames=[];
  for(let i=0;i<9;i+=3){
    for(const c of cells.slice(i,i+3).sort((a,b)=>a.x0+a.x1-b.x0-b.x1)){
      const left=Math.max(0,c.x0-1),top=Math.max(0,c.y0-1);
      const width=Math.min(c.x1+2,w)-left,height=Math.min(c.y1+2,h)-top;
      frames.push({left,top,width,height,id:c.id,n:c.n});
    }
  }
  if(report)console.log(path.basename(path.dirname(file)),path.basename(file),groups.length,frames.map(f=>f.width+'x'+f.height).join(' '));
  if(report)return;
  assert.equal(frames.length,9,file);
  for(const [i,c] of frames.entries()){
    const name=file+' #'+i;
    assert.ok(c.n>13500&&c.width<w*.47&&c.height<h*.44,name);
    assert.ok(Math.abs((c.left+c.width/2)*3/w-(i%3+.5))<.35,name);
    assert.ok(Math.abs((c.top+c.height/2)*3/h-(Math.floor(i/3)+.5))<.40,name);
    const rgba=Buffer.alloc(c.width*c.height*4);
    for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){
      const from=(c.top+y)*w+c.left+x;
      if(!data[4*from+3])continue;
      if(label[from]!==c.id){
        if(label[from])continue;
        let near=false;
        for(let dy=-2;dy<=2&&!near;dy++)for(let dx=-2;dx<=2;dx++)
          if(x+dx+c.left>=0&&x+dx+c.left<w&&label[from+dx+dy*w]===c.id){near=true;break}
        if(!near)continue;
      }
      data.copy(rgba,4*(y*c.width+x),4*from,4*from+4);
    }
    c.rgba=rgba;
  }
  return frames;
}

if(report)(async()=>{
  for(const dir of Object.values(artists)){
    const folder=fs.existsSync(path.join(sources,dir))?path.join(sources,dir):path.join(target,dir);
    for(const f of fs.readdirSync(folder))if(f.endsWith('.png')&&!['duel.png','portrait.png','combate.png','grito.png'].includes(f))await bounds(path.join(folder,f));
  }
})().catch(e=>{console.error(e);process.exitCode=1});

// The heights and anchor points are expressed on the 640 x 360 logical
// stage. They are independent of texture resolution, export and facing.
const placement=JSON.parse(fs.readFileSync(path.join(sources,'anchors.json')));
const size=2048,pad=3;
function shelves(cells,density){
  const slots=cells.map((c,i)=>({i,w:Math.round(c.width*density*c.h/c.height),h:Math.round(c.h*density)}));
  let x=pad,y=pad,bottom=0;
  slots.sort((a,b)=>b.h-a.h||b.w-a.w);
  for(const slot of slots){
    if(x+slot.w+pad>size){x=pad;y=bottom+2*pad}
    if(y+slot.h+pad>size)return null;
    slot.x=x;slot.y=y;
    bottom=Math.max(bottom,y+slot.h);
    x+=slot.w+2*pad;
  }
  return {slots:slots.sort((a,b)=>a.i-b.i),height:bottom+pad};
}
async function pack(id,dir){
  const cells=[];
  for(const [page,points] of Object.entries(placement[id])){
    const file=path.join(sources,dir,page+'.png');
    const cels=await bounds(file);
    assert.equal(points.length,9);
    for(const [i,cel] of cels.entries()){
      const [h,pivot,contact]=points[i];
      cells.push({...cel,h,pivot,contact});
    }
  }
  assert.equal(cells.filter(c=>c.contact!==undefined).length,10,id+' normal attacks');
  let layout;
  for(let pct=200;pct>=120;pct-=5){
    layout=shelves(cells,pct/100);
    if(layout)break;
  }
  assert.ok(layout,'atlas overflow');
  const {slots,height}=layout;
  const images=[],result=[];
  const file=path.join(target,dir,'combate.png');
  let original;
  if(check){
    original=await sharp(file).raw().toBuffer({resolveWithObject:true});
    assert.equal(original.info.width,size);
    assert.equal(original.info.height,height);
  }
  for(const [i,cell] of cells.entries()){
    const {x,y,w,h}=slots[i];
    const raw={width:cell.width,height:cell.height,channels:4};
    const pixels=await sharp(cell.rgba,{raw}).resize(w,h,{fit:'fill'}).raw().toBuffer();
    if(check){
      // libvips may use different SIMD paths. Check orientation and visible
      // pixels without binding the archive to a CPU-specific PNG encoder.
      let err=0;
      for(let j=0;j<h;j++)for(let k=0;k<w;k++){
        const from=4*(j*w+k),to=4*((y+j)*size+x+k);
        if(pixels[from+3]<128&&original.data[to+3]<128)continue;
        for(let t=0;t<4;t++)err+=Math.abs(original.data[to+t]-pixels[from+t]);
      }
      assert.ok(err<2*w*h,id+' stale art #'+i);
    }else{
      images.push({input:pixels,raw:{width:w,height:h,channels:4},left:x,top:y});
    }
    const entry=[[x,y,w,h],cell.h,cell.pivot];
    if(cell.contact!==undefined){
      // In logical units above the feet. Check the actual silhouette at the
      // leading edge of this fist or foot, even when the sheet is repacked.
      const scale=h/cell.h;
      const row=Math.round(h-cell.contact*scale);
      let visible=false;
      for(let j=row-2;j<=row+2;j++)for(let k=w-Math.ceil(7*scale);k<w;k++){
        if(j>=0&&j<h&&pixels[4*(j*w+k)+3]>=130)visible=true;
      }
      assert.ok(visible,id+' misplaced contact #'+i);
      entry.push(cell.contact);
    }
    result.push(entry);
  }
  if(!check){
    const create={width:size,height,channels:4,background:{r:0,g:0,b:0,alpha:0}};
    await sharp({create}).composite(images).png({compressionLevel:9}).toFile(file);
  }
  console.log(id,result.length+' cels',size+' x '+height);
  return result;
}

async function faces(){
  const file=path.join(root,'assets/fx/gritos.png');
  const strips=[];
  for(const dir of Object.values(artists)){
    const data=await sharp(path.join(sources,dir,'grito.png')).resize(512,512).png().toBuffer();
    strips.push({input:data,top:512*strips.length,left:0});
  }
  const pic=sharp({create:{width:512,height:1024,channels:4,background:'black'}}).composite(strips);
  if(check){
    const img=await sharp(file).raw().toBuffer(),expected=await pic.raw().toBuffer();
    assert.equal(img.length,expected.length);
    let change=0;
    for(let i=0;i<img.length;i++)change+=Math.abs(img[i]-expected[i]);
    assert.ok(change<img.length,'stale expressions');
  }else await pic.png().toFile(file);
}
if(!report)(async()=>{
  require("node:child_process").execFileSync(process.execPath,
    [path.join(__dirname,"measure_motion.cjs"),...(check?["--check"]:[])],{stdio:"inherit"});
  await faces();
  const result={};
  for(const [id,dir] of Object.entries(artists))result[id]=await pack(id,dir);
  const body='{\n'+Object.entries(result).map(([id,cells])=>'  "'+id+'": '+JSON.stringify(cells)).join(',\n')+'\n}\n';
  if(check)assert.equal(body,fs.readFileSync(table,'utf8'));
  else fs.writeFileSync(table,body);
})().catch(e=>{console.error(e);process.exitCode=1});
