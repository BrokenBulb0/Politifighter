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
  if(req.method!=="GET"||!req.url.startsWith(self.registration.scope)||req.headers.has('range'))return;
  event.respondWith((async()=>{
    const cache=await caches.open(current);
    const match=await cache.match(req,{ignoreSearch:true});
    if(match)return match;
    if(req.mode==="navigate"){
      const path=new URL(req.url).pathname.slice(new URL(self.registration.scope).pathname.length);
      if(path===''||path==='referencias/')return (await cache.match('./'+path+'index.html'))||fetch(req);
    }
    return fetch(req);
  })());
});
