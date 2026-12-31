// Register the 4 x 5 sheets against a single floor and pelvis. The visible
// tip is measured on each sheet, never inferred from a transparent cell edge.
'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path');
const sharp=require('sharp');
const root=path.join(__dirname,'..'),table=path.join(root,'data/motions.json');
const {kits}=require('../data/league.json');
const [W,H,X,Y]=[416,336,178,296];
const signatures={
  orb:17,pull:16,reflect:13,megaphone:7,
  turbo:18,spin:10,shield:16,hydro:9,
  toque:5,gala:18,tacon:10,ala:7,
  raiz:17,surco:10,corteza:13,brote:7,
  hoja:17,pagina:11,pliegue:13,margen:7,
  martillo:6,torno:9,yunque:13,chispa:7,
  sonar:17,rasante:18,retirada:10,batir:7,
  resaca:6,rompeolas:18,quilla:10,aleta:7,
  cuarzo:6,ronda:18,cupula:17,espina:7,
  cable:17,debate:6,frente:13,rayo:7,
  trote:5,valla:11,riendas:13,coz:9,
  pinza:6,carro:18,tapa:13,vapor:7,
  muro:17,cimiento:10,puerta:13,torre:7,
  llamada:17,queda:18,contracanto:13,mediodia:7,
  ficha:17,pase:9,saldo:13,canto:7,
  recta:6,diagonal:18,cota:10,eje:7,
  mando:17,atril:18,bronce:13,octava:7,
  masa:17,radio:9,tangente:10,cenit:7,
  hilo:17,prismas:18,sensor:13,faro:7,
  bombilla:5,mate:18,cebada:13,silbido:7,
  latido:5,visita:18,reinicio:13,impulso:7,
  linea:17,cadena:18,cortar:10,antena:7,
  parada:17,express:18,freno:10,paso:7
};

async function measure(kit){
  const {data,info}=await sharp(path.join(root,'assets/fighters',kit.roster_id,'combate.png')).ensureAlpha().raw().toBuffer({resolveWithObject:true});
  assert.deepEqual([info.width,info.height,info.channels],[4*W,5*H,4],kit.id);
  const tips=[];
  for(let i=0;i<20;i++){
    const ox=i%4*W,oy=Math.floor(i/4)*H;
    const band=({5:[77,203],6:[77,188],7:[152,265],9:kit.id==='moreno'?[9,94]:[66,184],10:[6,66],12:[45,126],13:[71,190],18:[45,162],17:[53,174]})[i]||[1,250];
    let count=0,edge=-W,section=[];
    for(let y=1;y<H-1;y++){
      for(let x=W-2;x>=1;x--){
        if(data[((oy+y)*info.width+ox+x)*4+3]<168)continue;
        count++;
        const dy=Y-y;
        if(dy>=band[0]&&dy<=band[1]){edge=Math.max(edge,x-X);section.push([x-X,dy]);}
        break;
      }
    }
    assert.ok(count>35&&edge>-W,kit.id+' cel '+i);
    const tip=section.filter(([x])=>x>=edge-5);
    tips.push([edge,Math.round(tip.reduce((sum,p)=>sum+p[1],0)/tip.length)]);
  }
  const poses=['s0','s1','s2','s3'].map(k=>signatures[kit.specials[k][12]]);
  assert.ok(poses.every(Number.isInteger),kit.id+' missing special');
  return {code:kit.roster_id,poses,tips};
}
(async()=>{
  const lines=[];
  for(const kit of kits.slice(2))lines.push('  "'+kit.id+'": '+JSON.stringify(await measure(kit)));
  const out='{\n'+lines.join(',\n')+'\n}\n';
  if(process.argv.includes('--check'))assert.equal(fs.readFileSync(table,'utf8'),out);
  else fs.writeFileSync(table,out);
  console.log(lines.length+' sheets · '+lines.length*20+' registered cels');
})().catch(e=>{console.error(e);process.exitCode=1});
