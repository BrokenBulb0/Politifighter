// Optional authoring step. Only reads alpha coverage, never rewrites the source PNGs.
const sharp = require('sharp');
const fs = require('node:fs');
const data = require('../data/league.json');
const anchors={
  'sparks':Array(16).fill(.5),
  'plaza-life':Array(16).fill(.5),
  'fanfarria-plus':[.38,.48,.5,.5,.5,.53,.5,.52,.45,.39,.39,.43,.54,.5,.5,.4],
  'filo-plus':[.43,.48,.55,.55,.54,.55,.51,.5,.46,.4,.45,.4,.5,.5,.51,.36],
  'quorum-plus':[.46,.52,.51,.54,.55,.6,.54,.53,.46,.46,.49,.5,.55,.54,.54,.46],
  'bastion-plus':[.43,.5,.5,.5,.5,.48,.5,.5,.48,.41,.42,.44,.5,.5,.5,.47],
  fanfarria:[.46,.53,.47,.58,.48,.52,.5,.54,.54,.39,.47,.42,.33,.51,.38,.50],
  filo:[.54,.58,.50,.55,.51,.5,.55,.52,.5,.42,.5,.40,.30,.54,.47,.50],
  quorum:[.59,.59,.58,.6,.57,.55,.58,.54,.52,.47,.52,.43,.36,.55,.48,.54],
  bastion:[.48,.48,.48,.52,.5,.5,.49,.5,.5,.38,.5,.4,.38,.5,.39,.5]
};
(async()=>{
  const out={};
  for(const id of Object.keys(anchors)){
    const {data:alpha, info:{width:w,height:h}}=await sharp(id==='sparks'?'assets/fx/sparks.png':id==='plaza-life'?'assets/stages/plaza-life.png':'assets/automata/'+id+'.png').extractChannel(3).raw().toBuffer({resolveWithObject:true});
    function cut(horizontal,index,from,to){
      const wide=horizontal?h:w;
      if(index===0||index===4)return index?wide:0;
      const center=id==="filo-plus" && !horizontal && from>h*.7 && index===3 ? 856 : wide*index/4;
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
        cells.push([l,t,rr-l+1,b-t+1,anchors[id][4*r+c]]);
      }
    }
    out[id]=cells;
    console.log(id,w,h,cells.map(c=>c.slice(2,4).join('x')).join(' '));
  }
  fs.writeFileSync('data/atlas.json',JSON.stringify(out,null,1)+'\n');
})().catch(e=>{console.error(e);process.exitCode=1});
