// Everything is relative to the deployment directory, including GitHub project Pages.
const base="politifighter-"+new URL(self.registration.scope).pathname+"-";
const current=base+"__BUILD__";
const urls=__FILES__;
self.addEventListener("install",event=>event.waitUntil(caches.open(current).then(cache=>
  cache.addAll(urls.map(path=>new Request(new URL(path,self.registration.scope),{cache:"reload"})))
)));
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
    if(req.mode==="navigate"&&new URL(req.url).pathname===new URL(self.registration.scope).pathname)return (await cache.match("./index.html"))||fetch(req);
    return fetch(req);
  })());
});
