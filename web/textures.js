/* Atlas coordinates always refer to the originals, including blind portrait
   crops and the two stage layers. Only the resident surfaces change size. */
function PFTextures(paths,mobile,optional){
  'use strict';
  optional??=new Set();
  const surfaces=new Map();
  const keys=Object.keys(paths).filter(key=>key!=='editions'&&!optional.has(key));
  const keepMedium=new Set(['quito','mayo','guayaquil','obelisco','lima','brasilia',...["santiago","valparaiso","montevideo","colonia","lapaz","sucre","rio","cusco","bogota","cartagena","caracas","maracaibo","asuncion","encarnacion","georgetown","newamsterdam","paramaribo","nickerie"],'finales','techniques']);
  let wanted=2,retuning=null;
  const reduced=(key,level)=>level===0||(level===1&&!keepMedium.has(key));
  const close=image=>image?.close?.();
  async function original(key){
    const im=new Image();
    im.decoding='async';im.src=paths[key];await im.decode();
    return im;
  }
  async function prepare(key,level){
    const reduce=reduced(key,level),old=surfaces.get(key);
    if(old?.reduced===reduce)return;
    // On a downgrade a full-sized source is already here. On an upgrade the
    // original URL (or embedded image) remains available to decode again.
    const source=old&&old.sx===1?old.image:await original(key);
    const w=source.naturalWidth||source.width,h=source.naturalHeight||source.height;
    let image=source;
    if(reduce&&typeof createImageBitmap==='function'&&w>1&&h>1){
      const resizeWidth=Math.ceil(w/2),resizeHeight=Math.ceil(h/2);
      try {
        const im=await createImageBitmap(source,{resizeWidth,resizeHeight,resizeQuality:'high'});
        if(im.width===resizeWidth&&im.height===resizeHeight)image=im;
        else close(im);
      }catch{/* Missing resize options in a web view must not block play. */}
    }
    const chosen={image,reduced:reduce,sx:image===source?1:image.width/w,sy:image===source?1:image.height/h};
    if(old&&surfaces.get(key)!==old){if(chosen.image!==old.image)close(chosen.image);return}
    surfaces.set(key,chosen);
    if(old&&old.image!==image)close(old.image);
  }
  async function load(list,level,progress){
    const pending=list.slice();
    async function next(){
      while(pending.length){
        const key=pending.shift();
        await prepare(key,level);
        if(progress)progress.value++;
      }
    }
    await Promise.all(Array.from({length:mobile?2:4},next));
  }
  function quality(level){
    wanted=level;
    // Serialize changes. A fast series of button presses should leave the
    // last requested quality active without decoding several sets at once.
    if(!retuning)retuning=(async()=>{
      let target;
      do{
        target=wanted;
        for(const key of [...surfaces.keys()]){
          if(wanted!==target)break;
          if(surfaces.has(key))await prepare(key,target);
        }
      }while(wanted!==target);
    })().finally(()=>{retuning=null});
    return retuning;
  }
  function stats(){
    let pixels=0,scaled=0;
    for(const t of surfaces.values()){
      pixels+=(t.image.width||0)*(t.image.height||0);
      if(t.sx!==1)scaled++;
    }
    return {ready:surfaces.size,scaled,pixels,retuning:!!retuning};
  }
  function drop(key){
    const entry=surfaces.get(key);if(entry)close(entry.image);
    surfaces.delete(key);
  }
  return {keys,load,drop,quality,stats,get:key=>surfaces.get(key),has:key=>surfaces.has(key)};
}
