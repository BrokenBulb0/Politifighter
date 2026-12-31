// Two seats only. Room and seat capabilities are independent, supplied in POST
// bodies and never reflected back. The simulation and results stay on devices.
const origin='https://brokenbulb0.github.io';
const landing=origin+'/Politifighter/jugar/?sala';
const headers={'Content-Type':'application/json','Cache-Control':'private, no-store',
  'Referrer-Policy':'no-referrer','X-Content-Type-Options':'nosniff',
  'Access-Control-Allow-Origin':origin,'Access-Control-Allow-Methods':'POST, OPTIONS',
  'Access-Control-Allow-Headers':'content-type','Access-Control-Max-Age':'86400','Vary':'Origin'};
const answer=(status,body)=>new Response(body?JSON.stringify(body):null,{status,headers});
const bad=()=>answer(400,{error:'input'});
const hex=(v,n)=>typeof v==='string'&&v.length===n&&/^[a-f0-9]+$/.test(v);
const num=(v,n)=>Number.isInteger(v)&&v>=0&&v<n;
function message(p){
  if(!Array.isArray(p)||p.length<1||p.length>3)return false;
  if(p.length===1)return p[0]==='go'||p[0]==='bye';
  if(!num(p[1],2147483648)||!p[1])return false;
  if(p.length===2)return ['pause','hold','ready','ack'].includes(p[0]);
  if(p[0]==='i')return num(p[2],32768);
  return ['check','end'].includes(p[0])&&typeof p[2]==='string'&&/^[a-zA-Z0-9_./ -]{1,320}$/.test(p[2]);
}
function validSignal(s){
  if(s===undefined||s==='')return true;
  if(typeof s!=='string'||s.length>16384||!s.startsWith('v=0')||/[^\x20-\x7e\r\n]/.test(s))return false;
  const media=s.split(/\r?\n/).filter(l=>l.startsWith('m='));
  return media.length===1&&/^m=application \d+ UDP\/DTLS\/SCTP webrtc-datachannel$/.test(media[0])
    &&/^a=fingerprint:/m.test(s)&&/^a=ice-ufrag:/m.test(s)&&/^a=ice-pwd:/m.test(s)&&/^a=candidate:/m.test(s);
}
async function exchange(db,b,now){
  if(!b||!hex(b.id,32)||!hex(b.key,32)||b.key===b.id||!hex(b.rules,16)||!num(b.side,2))return bad();
  const {id,key,rules,side:s,action,pick,assist,stage,signal}=b;
  const o=1-s;
  const params=[id,key,rules,now];
  const auth='id=? AND key'+s+'=? AND rules=? AND until_ms>?';
  const fields='stage,until_ms,pick0,pick1,assist0,assist1,n'+o+' AS seq,tail'+o+' AS tail,signal'+o+' AS rtc';
  const read=db.prepare('SELECT '+fields+' FROM matches WHERE '+auth).bind(...params);
  let row;
  if(action==='create'||action==='join'){
    if(!num(pick,25)||typeof assist!=='boolean')return bad();
    if(action==='create'){
      if(s!==0||!num(stage,6))return bad();
      const issued=await db.batch([
        db.prepare('DELETE FROM matches WHERE until_ms<=?').bind(now),
        db.prepare('INSERT OR IGNORE INTO matches (id,rules,until_ms,stage,key0,pick0,assist0) SELECT ?,?,?,?,?,?,? WHERE (SELECT count(*) FROM matches)<1500')
          .bind(id,rules,now+900000,stage,key,pick,+assist),read
      ]);
      row=issued[2].results[0];
      if(!row)return answer(503,{error:'busy'});
    }else{
      if(s!==1)return bad();
      // The first tap claims J2. Retrying the same tap after a lost reply is safe.
      row=await db.prepare('UPDATE matches SET key1=?,pick1=?,assist1=?,until_ms=? WHERE id=? AND rules=? AND until_ms>? AND key1 IS NULL AND key0<>? RETURNING '+fields)
        .bind(key,pick,+assist,now+3600000,id,rules,now,key).first();
      if(!row)row=await read.first();
      if(!row){
        const info=await db.prepare('SELECT rules FROM matches WHERE id=? AND until_ms>?').bind(id,now).first();
        if(info)return answer(409,{error:info.rules===rules?'full':'version'});
      }
    }
  }else if(action==='leave'){
    await db.prepare('DELETE FROM matches WHERE '+auth).bind(...params).run();
    return answer(200,{closed:true});
  }else if(action==='sync'){
    const {seq,tail}=b;
    if(!num(seq,2000000)||!Array.isArray(tail)||tail.length!==Math.min(32,seq)||!tail.every(message)||!validSignal(signal))return bad();
    // Monotone per-seat snapshots. A stale HTTP retry cannot overwrite a newer
    // input window. The other phone skips repeats by sequence, never by time.
    if(b.write===true||signal!==undefined){
      const sets=['n'+s+'=?','tail'+s+'=?'];
      const values=[seq,JSON.stringify(tail)];
      if(signal!==undefined){sets.push('signal'+s+'=?');values.push(signal||null)}
      row=await db.prepare('UPDATE matches SET '+sets.join(',')+' WHERE '+auth+' AND key1 IS NOT NULL AND n'+s+'<=? RETURNING '+fields)
        .bind(...values,...params,seq).first();
      if(!row)row=await read.first();
    }else row=await read.first();
  }else return bad();
  if(!row)return answer(410,{error:'gone'});
  return answer(200,{stage:row.stage,until:row.until_ms,players:row.pick1===null?null:[
    [row.pick0,!!row.assist0],[row.pick1,!!row.assist1]],seq:row.seq,tail:JSON.parse(row.tail),signal:row.rtc});
}
export default {
  async fetch(req,env){
    const url=new URL(req.url);
    if(url.pathname==='/'&&req.method==='GET')return Response.redirect(landing,302);
    if(url.pathname!=='/api/room'||url.search)return answer(404);
    if(req.headers.get('origin')!==origin)return answer(403);
    if(req.method==='OPTIONS')return answer(204);
    if(req.method!=='POST')return answer(405);
    if(!/^text\/plain\b/i.test(req.headers.get('content-type')||''))return answer(415);
    if(Number(req.headers.get('content-length'))>26000)return answer(413);
    let body;
    try{
      const reader=req.body.getReader(),decoder=new TextDecoder();
      let size=0,text='';
      for(;;){
        const {done,value}=await reader.read();
        if(done)break;
        size+=value.byteLength;
        if(size>26000){await reader.cancel();return answer(413)}
        text+=decoder.decode(value,{stream:true});
      }
      body=JSON.parse(text+decoder.decode());
    }catch{return bad()}
    try{return await exchange(env.DB,body,Date.now())}
    catch{return answer(503,{error:'busy'})}
  }
};
