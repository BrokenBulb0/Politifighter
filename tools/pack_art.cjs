// Re-encode the distribution copy only. Check every decoded pixel, including
// the RGB channels of pixels with partial alpha used by the energy effects.
'use strict';
const fs=require('node:fs');
const path=require('node:path');
const assert=require('node:assert/strict');
const sharp=require('sharp');
const root=path.resolve(__dirname,'..');
const assets=JSON.parse(fs.readFileSync(0,'utf8'));
const target=path.join(root,'builds/packed');

async function rgba(content){
  return sharp(content).ensureAlpha().raw().toBuffer({resolveWithObject:true});
}
async function run(){
  let source=0,output=0,pixels=0;
  for(const file of assets){
    assert.match(file,/^assets\/(?:[a-z0-9-]+\/)+[a-z0-9-]+\.png$/);
    const input=fs.readFileSync(path.join(root,file));
    const webp=await sharp(input).webp({lossless:true,effort:6}).toBuffer();
    const a=await rgba(input),b=await rgba(webp);
    for(const key of ['width','height','channels'])assert.equal(b.info[key],a.info[key],file);
    assert.equal(b.info.channels,4);
    for(let n=0;n<a.data.length;n+=4){
      // WebP may canonicalize fully transparent RGB, which never reaches the canvas.
      if(a.data[n+3]!==b.data[n+3]||(a.data[n+3]&&a.data.readUInt32LE(n)!==b.data.readUInt32LE(n))){
        throw new Error(file+' visible pixel mismatch at '+(n/4));
      }
    }
    pixels+=a.data.length/4;
    const name=path.join(target,file.replace(/\.png$/,'.webp'));
    fs.mkdirSync(path.dirname(name),{recursive:true});
    fs.writeFileSync(name,webp);
    source+=input.length;output+=webp.length;
  }
  console.log(assets.length+' images · '+pixels+' pixels verified · '+source+' → '+output+' bytes ('+((1-output/source)*100).toFixed(1)+'% saved)');
}
run().catch(err=>{console.error(err);process.exitCode=1});
