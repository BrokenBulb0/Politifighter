// Replay the exact inputs from showcase.js and mix the existing in-game cues.
const fs=require('node:fs');
require('../builds/web/bundle.js');
const {videoFrame}=require('./showcase.js');
const cache={},rate=44100;
for(const [id,data] of Object.entries(PF_ASSETS.effects))cache[id]=Buffer.from(data,'base64');
const sounds=new Float32Array(rate*30);
let cues=0;
function add(tick,id,speed,level){
  const input=cache[id];
  if(!input)throw Error("Unknown cue "+id);
  const ratio=speed/100*22050/rate;
  for(let j=0,k=tick*735;j<input.length-1&&k<sounds.length;j+=ratio,k++){
    const p=Math.floor(j);
    const v=input[p]+(input[p+1]-input[p])*(j-p);
    sounds[k]+=(v/128-1)*.42*.72*level/100;
  }
  cues++;
}
for(let n=0;n<900;n++)videoFrame(n,add);
const pcm=Buffer.alloc(sounds.length*2);
let peak=0,over=0,sq=0;
for(let i=0;i<sounds.length;i++){
  const s=sounds[i];
  peak=Math.max(peak,Math.abs(s));sq+=s*s;if(Math.abs(s)>1)over++;
  pcm.writeInt16LE(Math.round(Math.max(-1,Math.min(s,1))*32767),2*i);
}
if(!cues||peak===0||over>0)throw Error('Unexpected audio peak '+peak);
fs.writeFileSync(process.argv[2],pcm);
console.log('Game audio',cues,'events',rate,'Hz',peak.toFixed(3),'peak',Math.sqrt(sq/sounds.length).toFixed(3),'RMS');
