'use strict';
const fs=require('node:fs');
const path=require('node:path');

// Run exactly the published worker against a new in-memory database in each test.
module.exports=async function server(){
  const {DatabaseSync}=require('node:sqlite');
  const {default:app}=await import('../service/rooms.mjs');
  const sql=new DatabaseSync(':memory:');
  sql.exec(fs.readFileSync(path.resolve(__dirname,'../service/0000_salas.sql'),'utf8'));
  const DB={prepare(query){return {bind(...items){
    const stm=sql.prepare(query);
    return {first:()=>stm.get(...items),run:()=>stm.run(...items),all:()=>({results:stm.all(...items)})};
  }}},batch(stms){return stms.map(s=>s.all())}};
  const requests=[];
  return {sql,requests,async fetch(url,init){
    requests.push(JSON.parse(init.body).action);
    const req=new Request(url,{...init,headers:{...init.headers,origin:'https://brokenbulb0.github.io'}});
    return app.fetch(req,{DB});
  }};
};
