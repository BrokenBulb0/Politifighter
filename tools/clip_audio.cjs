// Re-run showcase inputs, mix the same PCM16 cues and discrete stereo routes.
const fs=require('node:fs');
require('../builds/web/bundle.js');
const {videoFrame}=require('./showcase.js');
const cache={},rate=44100;
for(const [id,data] of Object.entries(PF_ASSETS.effects))cache[id]=Buffer.from(data,'base64');
const duration=30;
const mix=[new Float32Array(rate*duration),new Float32Array(rate*duration)];
let cues=0;
function add(tick,id,speed,level,position=0){
  const input=cache[id];
  if(!input)throw Error('Unknown cue '+id);
  const ratio=speed/100*22050/rate;
  const angle=(1+position/100)*Math.PI/4;
  const gains=[Math.cos(angle),Math.sin(angle)].map(v=>v*.36*.72*level/100);
  for(let j=0,k=tick*735;j<input.length/2-1&&k<mix[0].length;j+=ratio,k++){
    const p=Math.floor(j);
    const v=input.readInt16LE(2*p)*(1-j+p)+input.readInt16LE(2*p+2)*(j-p);
    for(let side=0;side<2;side++)mix[side][k]+=(v/32768)*gains[side];
  }
  cues++;
}
for(let n=0;n<900;n++)videoFrame(n,add);
const pcm=Buffer.alloc(mix[0].length*4);
let peak=0,over=0,sq=0,difference=0;
for(let i=0;i<mix[0].length;i++){
  difference+=Math.abs(mix[0][i]-mix[1][i]);
  for(const side of [0,1]){
    const s=mix[side][i];
    peak=Math.max(peak,Math.abs(s));sq+=s*s;if(Math.abs(s)>1)over++;
    pcm.writeInt16LE(Math.round(Math.max(-1,Math.min(s,1))*32767),i*4+side*2);
  }
}
if(!cues||peak===0||over>0||difference===0)throw Error('Invalid mix '+JSON.stringify({cues,peak,over,difference}));
fs.writeFileSync(process.argv[2],pcm);
console.log('Game audio',cues,'events',rate,'Hz stereo',peak.toFixed(3),'peak',Math.sqrt(sq/(2*mix[0].length)).toFixed(3),'RMS');
