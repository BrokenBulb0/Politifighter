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
      return {async match(path){return files.get(path)?.clone()},async put(path,res){files.set(path,res)}};
    },
  };
  function launch(index,broken='',retry=false){
    const events={};
    const self={registration:{scope},addEventListener:(kind,fn)=>events[kind]=fn,clients:{claim:()=>{}}};
    const fetch=async(url,options)=>{
      assert.ok(url.startsWith(scope));
      const file=url.slice(scope.length);
      fetches.push(file);
      if(broken===file&&(!retry||options.cache!=='reload'))return new Response('stale');
      return new Response(fs.readFileSync('builds/web/'+file));
    };
    vm.runInNewContext(sw.replace(/(const current=base\+"[^"]+)/,'$1-v'+index),{
      self,caches,fetch,crypto:webcrypto,Response,Headers,URL
    });
    return async kind=>{
      let completion;
      events[kind]({waitUntil:p=>completion=p});
      await completion;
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
