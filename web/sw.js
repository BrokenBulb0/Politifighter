// Everything is relative to the deployment directory, including GitHub project Pages.
const base="politifighter-"+new URL(self.registration.scope).pathname+"-";
const current=base+"__BUILD__";
const urls=__FILES__;
const hashes=__HASHES__;
const resolve=path=>new URL(path,self.registration.scope).href;
const manifestURL=resolve('__pf_cache_manifest__');

async function previousCache(){
  for(const name of (await caches.keys()).reverse()){
    if(!name.startsWith(base)||name===current)continue;
    const cache=await caches.open(name);
    const info=await cache.match(manifestURL);
    if(info)return {cache,hashes:await info.json()};
  }
  return {hashes:{}};
}
async function installRelease(){
  const previous=await previousCache();
  const cache=await caches.open(current);
  const pending=urls.slice();
  async function storeNext(){
    while(pending.length){
      const file=pending.shift(),url=resolve(file);
      let response;
      if(hashes[file]===previous.hashes[file])response=await previous.cache.match(url);
      if(!response){
        // A first install can use the HTTP cache populated by the menu. Retry
        // stale bytes once, then leave the previous release running unchanged.
        for(const mode of ['default','reload']){
          const fresh=await fetch(url,{cache:mode});
          if(!fresh.ok)continue;
          const bytes=await fresh.arrayBuffer();
          const digest=await crypto.subtle.digest('SHA-256',bytes);
          const hex=Array.from(new Uint8Array(digest),n=>n.toString(16).padStart(2,'0')).join('');
          if(hex===hashes[file]){
            const headers=new Headers(fresh.headers);
            headers.delete('content-encoding');
            headers.set('content-length',String(bytes.byteLength));
            response=new Response(bytes,{headers});break;
          }
        }
      }
      if(!response)throw new Error('Incomplete release '+file);
      await cache.put(url,response);
    }
  }
  const results=await Promise.allSettled([storeNext(),storeNext(),storeNext()]);
  const failed=results.find(result=>result.status==='rejected');
  if(failed){await caches.delete(current);throw failed.reason}
  await cache.put(manifestURL,new Response(JSON.stringify(hashes)));
}
self.addEventListener("install",event=>event.waitUntil(installRelease()));
self.addEventListener("message",event=>{
  if(event.data==="install-at-menu")event.waitUntil(self.skipWaiting());
});
self.addEventListener("activate",event=>event.waitUntil((async()=>{
  for(const name of await caches.keys())if(name.startsWith(base)&&name!==current)await caches.delete(name);
  await self.clients.claim();
})()));
self.addEventListener("fetch",event=>{
  const req=event.request;
  if(req.method!=="GET"||!req.url.startsWith(self.registration.scope))return;
  const range=req.headers.get('range');
  if(range&&!new URL(req.url).pathname.endsWith('.mp3'))return;
  event.respondWith((async()=>{
    const cache=await caches.open(current);
    const match=await cache.match(req,{ignoreSearch:true});
    // Mobile media players ask for small ranges even while offline.
    if(match&&range){
      const part=/^bytes=(\d*)-(\d*)$/.exec(range);
      if(!part||!(part[1]||part[2]))return fetch(req);
      const bytes=await match.arrayBuffer(),size=bytes.byteLength;
      const start=part[1]?Number(part[1]):Math.max(0,size-Number(part[2]));
      const end=part[1]&&part[2]?Math.min(size-1,Number(part[2])):size-1;
      if(start>end)return new Response(null,{status:416,headers:{'Content-Range':'bytes */'+size}});
      return new Response(bytes.slice(start,end+1),{status:206,headers:{
        'Content-Type':'audio/mpeg','Content-Length':String(end-start+1),
        'Accept-Ranges':'bytes','Content-Range':'bytes '+start+'-'+end+'/'+size}});
    }
    if(match)return match;
    if(req.mode==="navigate"){
      const path=new URL(req.url).pathname.slice(new URL(self.registration.scope).pathname.length);
      if(path==='jugar/'||path==='jugar/index.html'){
        // Always prefer the fresh entry with the current program. If the
        // network is unavailable, boot our verified, installed revision.
        let network;
        try{
          network=await fetch(req,{cache:'no-cache'});
          if(network.ok)return network;
        }catch(error){/* Continue with the last complete install. */}
        const shell=await cache.match(resolve('index.html'));
        if(!shell)return network||Response.error();
        const html=(await shell.text()).replace('<head>','<head><base href="../">');
        return new Response(html,{headers:{'Content-Type':'text/html; charset=utf-8'}});
      }
      if(path===''||path==='referencias/')return (await cache.match(resolve(path+'index.html')))||fetch(req);
    }
    return fetch(req);
  })());
});
