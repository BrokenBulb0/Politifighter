const assert=require('node:assert/strict');
const {test}=require('node:test');
const {webcrypto}=require('node:crypto');
const fs=require('node:fs');
const vm=require('node:vm');
const sw=fs.readFileSync('builds/web/sw.js','utf8');
const scope='https://example.test/Politifighter/';

function fixture(){
  const stores=new Map(),fetches=[];
  const caches={
    async keys(){return [...stores.keys()]},
    async delete(k){stores.delete(k)},
    async open(k){
      if(!stores.has(k))stores.set(k,new Map());
      const files=stores.get(k);
      return {async match(path){return files.get(path.url||path)?.clone()},async put(path,res){files.set(path,res)}};
    },
  };
  function launch(index,broken='',retry=false,navigate){
    const events={};
    const self={registration:{scope},addEventListener:(kind,fn)=>events[kind]=fn,clients:{claim:()=>{}}};
    const fetch=async(url,options)=>{
      if(typeof url!=='string')return navigate(url,options);
      assert.ok(url.startsWith(scope));
      const file=url.slice(scope.length);
      fetches.push(file);
      if(broken===file&&(!retry||options.cache!=='reload'))return new Response('stale');
      return new Response(fs.readFileSync('builds/web/'+file));
    };
    vm.runInNewContext(sw.replace(/(const current=base\+"[^"]+)/,'$1-v'+index),{
      self,caches,fetch,crypto:webcrypto,Response,Headers,URL
    });
    return async (kind,path,headers={})=>{
      let completion;
      const request={method:'GET',mode:'navigate',url:scope+path,headers:new Headers(headers)};
      events[kind]({request,respondWith:p=>completion=p,waitUntil:p=>completion=p});
      return completion;
    };
  }
  return {stores,fetches,launch};
}

test('PWA first install retries stale bytes, then a full update reuses all verified files',async()=>{
  const {stores,fetches,launch}=fixture();
  stores.set('other-site',new Map());
  const fresh=launch(1,'bundle.js',true);
  await fresh('install');await fresh('activate');
  assert.equal(fetches.filter(p=>p==='bundle.js').length,2);
  const count=fetches.length;
  const update=launch(2);
  await update('install');
  assert.equal(fetches.length,count);assert.equal(stores.size,3);
  await update('activate');assert.equal(stores.size,2);assert.ok(stores.has('other-site'));
});

test('a partial or corrupt release cannot erase the last playable cache',async()=>{
  const {stores,launch}=fixture();
  const first=launch(1);
  await first('install');await first('activate');
  const previous=[...stores.keys()][0];
  stores.get(previous).delete(scope+'runtime.js');
  const bad=launch(2,'runtime.js');
  await assert.rejects(bad('install'),/Incomplete release/);
  assert.deepEqual([...stores.keys()],[previous]);
  assert.ok(stores.get(previous).has(scope+'bundle.js'));
});

test('direct play prefers fresh code and can start from the installed release without network',async()=>{
  const {stores,launch}=fixture();
  let mode='online',requests=0;
  const app=launch(1,'',false,async(req,options)=>{
    requests++;
    assert.ok(req.url.startsWith(scope+'jugar/'));
    assert.equal(options.cache,'no-cache');
    if(mode==='offline')throw new Error('no connection');
    if(mode==='unavailable')return new Response('retry later',{status:503});
    return new Response('new build');
  });
  await app('install');await app('activate');
  for(const path of ['jugar/?duelo=bucaram-mayo','jugar/index.html?combate=milei-quito']){
    mode='online';
    assert.equal(await (await app('fetch',path)).text(),'new build');
    for(mode of ['offline','unavailable']){
      const res=await app('fetch',path);
      assert.equal(res.ok,true);
      assert.match(res.headers.get('Content-Type'),/^text\/html/);
      const page=await res.text();
      const base=new URL(page.match(/<base href="([^"]+)"/)[1],scope+path);
      assert.equal(base.href,scope);
      const scripts=[...page.matchAll(/<script src="([^"]+)"/g)].map(m=>m[1]);
      assert.deepEqual(scripts,['bundle.js','runtime.js']);
      for(const script of scripts)assert.ok([...stores.values()][0].has(new URL(script,base).href));
    }
  }
  assert.equal(requests,6);
  assert.ok((await (await app('fetch','?duelo=mayo')).text()).includes('<script src="bundle.js">'));
  assert.equal(requests,6);
});

test('Offline sound supports bounded, open and tail requests from mobile players',async()=>{
  const {launch}=fixture();
  const app=launch(3,'',false,()=>{throw Error('music left cache')});
  await app('install');await app('activate');
  const path='assets/audio/music/mayo.mp3',bytes=fs.readFileSync('builds/web/'+path);
  for(const [range,expected] of [['0-1',bytes.subarray(0,2)],['117-',bytes.subarray(117)],['-22',bytes.subarray(-22)]]){
    const res=await app('fetch',path,{range:'bytes='+range});
    assert.equal(res.status,206);assert.equal(res.headers.get('Content-Type'),'audio/mpeg');
    assert.deepEqual(Buffer.from(await res.arrayBuffer()),expected);
  }
  assert.equal((await app('fetch',path,{range:'bytes='+bytes.length+'-'})).status,416);
});
