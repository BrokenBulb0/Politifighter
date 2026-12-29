// Optional authoring step. Only reads alpha coverage, never rewrites the source PNGs.
const sharp = require('sharp');
const fs = require('node:fs');
const scenes={strokes:'assets/fx/strokes.png',impact:'assets/fx/impact.png','techniques':'assets/fx/techniques.png','finales':'assets/fx/finales.png','broadcast':'assets/stages/broadcast.png','sparks':'assets/fx/sparks.png','plaza-life':'assets/stages/plaza-life.png'};
const people=require('../data/league.json').kits;
const faces={
  bucaram:[112,0,607,607], milei:[255,0,594,594],
  correa:[164,0,544,544], moreno:[227,0,538,538]
};
const profiles={
  bucaram:[474,0,404,404],milei:[602,0,406,406],
  correa:[375,0,359,359],moreno:[408,0,432,432]
};
(async()=>{
  // Keep the regional plates and burst windows owned by the other tools.
  const out=JSON.parse(fs.readFileSync('data/atlas.json'));
  for (const {id,roster_id} of people.slice(0,4)){
    const {width,height}=await sharp('assets/fighters/'+roster_id+'/portrait.png').metadata();
    const face=faces[id];
    if(!face||face[0]+face[2]>width||face[1]+face[3]>height)throw Error('Review crop for '+id);
    const cutout=await sharp('assets/fighters/'+roster_id+'/duel.png').metadata();
    if(!cutout.hasAlpha||cutout.width!==cutout.height)throw Error('Invalid duel art '+id);
    const profile=profiles[id];
    if(!profile||profile[0]+profile[2]>cutout.width||profile[1]+profile[3]>cutout.height)throw Error('Review duel face '+id);
    out[id]={full:[0,0,width,height],face,duel:[0,0,cutout.width,cutout.height],profile};
  }
  for(const [id,path] of Object.entries(scenes)){
    const {data:alpha, info:{width:w,height:h}}=await sharp(path).extractChannel(3).raw().toBuffer({resolveWithObject:true});
    function cut(horizontal,index,from,to){
      const wide=horizontal?h:w;
      if(index===0||index===4)return index?wide:0;
      const center=wide*index/4;
      let best=Infinity,where;
      for(let v=Math.floor(center-wide/24);v<center+wide/24;v++){
        let cost=Math.abs(v-center)*.01;
        for(let j=from;j<to;j++)if(alpha[horizontal?v*w+j:j*w+v]>72)cost++;
        if(cost<best){best=cost;where=v}
      }
      return where;
    }
    const cells=[];
    for(let r=0;r<4;r++){
      const y0=cut(true,r,0,w),y1=cut(true,r+1,0,w);
      for(let c=0;c<4;c++){
        const x0=cut(false,c,y0,y1),x1=cut(false,c+1,y0,y1);
        let l=w,t=h,b=0,rr=0,count=0;
        for(let y=y0;y<y1;y++)for(let x=x0;x<x1;x++){
          if(alpha[y*w+x]<100)continue;
          count++;l=Math.min(l,x);rr=Math.max(rr,x);t=Math.min(t,y);b=Math.max(b,y);
        }
        if(count<1000) throw new Error('Missing pose '+id+' '+r+','+c);
        cells.push([l,t,rr-l+1,b-t+1,.5]);
      }
    }
    if(id==='finales'){
      // The large two-stage thrusters take extra room in the third cell.
      // Partition at the gaps between jets, not equal quarters.
      cells.splice(12,4,[1,979,221,164,.5],[235,962,283,198,.5],[519,939,386,251,.5],[906,950,348,231,.5]);
    }
    out[id]=cells;
    console.log(id,w,h,cells.map(c=>c.slice(2,4).join('x')).join(' '));
  }
  const plate=await sharp('assets/ui/ribbons.png').metadata();
  if(!plate.hasAlpha||plate.width!==1254||plate.height!==1254)throw Error('Review ribbon bounds');
  // Each UI strip is mirrored from its clean left half at draw time.
  out.ribbons=[[24,80,603,240],[7,394,620,191],[10,652,617,240],[10,946,617,236]];
  fs.writeFileSync('data/atlas.json',JSON.stringify(out,null,1)+'\n');
})().catch(e=>{console.error(e);process.exitCode=1});
