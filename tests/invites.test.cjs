'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const server=require('./room_fixture.cjs');
require('../builds/web/bundle.js');
const source=fs.readFileSync('web/rooms.js','utf8');
const events=()=>new Promise(resolve=>setImmediate(resolve));
function device(api,hash='',opts={}){
  const g=PF.app.create(PF_ASSETS.league,PF_ASSETS.atlas,true);
  g.cfg.language=opts.language??0;
  const nodes=new Map(),timers=new Map();
  let id=0,url='',portrait=false;
  function el(id){
    if(!nodes.has(id))nodes.set(id,{value:'',hidden:false,disabled:false,open:false,focus(){},select(){},
      add(){},setAttribute(){},addEventListener(){},showModal(){this.open=true},close(){this.open=false}});
    return nodes.get(id);
  }
  const location={hash,protocol:'https:',origin:'https://brokenbulb0.github.io',pathname:'/Politifighter/jugar/',search:'?sala'};
  const ctx=vm.createContext({setTimeout(fn,ms){timers.set(++id,[fn,ms]);return id},clearTimeout:id=>timers.delete(id),
    performance,crypto:require('node:crypto').webcrypto,PF,Option:function(){},URL,AbortController,
    fetch:api.fetch,navigator:{share:async body=>{url=body.url},clipboard:{writeText:async value=>{url=value}}},
    location,history:{replaceState(){location.hash=''}},...opts,
    document:{querySelector:s=>el(s.slice(1)),hidden:false,baseURI:location.origin+'/Politifighter/'}});
  const make=vm.runInContext(source+';PFRooms',ctx);
  const room=make(g,PF_ASSETS,{reset(){},focus(){},wake(){},blocked:()=>portrait});
  assert.equal(location.hash,'');
  const poll=async()=>{
    for(const [n,[fn,ms]] of [...timers])if(ms!==6500){timers.delete(n);await fn()}
    await events();
  };
  return {g,room,el,poll,url:()=>url,rotate:value=>portrait=value,enter:()=>el('enterRoom').onclick(),ready:()=>el('readyToFight').onclick()};
}
async function makeHost(api,opts){
  const h=device(api,'',opts);
  h.el('myFighter').value='2';h.el('myPlace').value='5';
  await Promise.all([h.enter(),h.enter()]);
  assert.equal(api.requests.filter(x=>x==='create').length,1);
  await h.el('shareLink').onclick();
  const link=h.url();
  assert.ok(/^https:\/\/brokenbulb0\.github\.io\/Politifighter\/jugar\/\?sala#duelo=[a-f0-9]{32}$/.test(link));
  await h.el('copyLink').onclick();assert.ok(h.url()===link);
  return h;
}
test('One private link, no response field or WebRTC. An unfetched preview cannot take the seat. Two phones pause and resume.',async()=>{
  const api=await server(),host=await makeHost(api);
  const hash=new URL(host.url()).hash;
  const guest=device(api,hash),other=device(api,hash);
  assert.deepEqual(api.requests,['create']);
  assert.equal(guest.el('enterRoom').textContent,'Unirme');
  guest.el('myFighter').value='24';
  await Promise.all([guest.enter(),guest.enter()]);
  assert.deepEqual(api.requests,['create','join']);
  await other.enter();assert.match(other.el('roomState').textContent,/dos jugadores/);
  await host.poll();
  for(const {el} of [host,guest]){
    assert.equal(el('confirmedRoom').hidden,false);
    assert.equal(el('leftFace').src,PF_ASSETS.images.correa);
    assert.equal(el('rightFace').src,PF_ASSETS.images[PF_ASSETS.atlas.maduro.sheet]);
    assert.equal(el('fallbackLink').value,'');
  }
  const both=async()=>{await host.poll();await guest.poll()};
  host.ready();await both();assert.ok(!host.g.live&&!guest.g.live);
  guest.rotate(true);guest.ready();assert.match(guest.el('roomState').textContent,/Gira/);
  guest.rotate(false);guest.ready();await both();await both();
  for(const who of [host,guest]){
    assert.ok(who.g.live&&!who.room.open());
    assert.deepEqual(who.g.pick,[2,24]);assert.equal(who.g.stage,5);
    assert.equal(PF.app.track(who.g),'brasilia');
  }
  const advance=async ticks=>{
    for(let i=0;i<ticks;i++){
      for(const {g,room} of [host,guest]){PF.app.tick(g,g.seat?1:2,0);room.service()}
      if(i%5===4)await both();
    }
  };
  await advance(150);
  assert.equal(host.g.room.checked,120);
  PF.app.pause(guest.g);guest.room.service();await both();await both();
  assert.equal(host.g.screen,'pause');
  for(const {g,room} of [host,guest]){PF.app.pause(g);room.service()}
  await both();await both();assert.equal(host.g.screen,'fight');assert.equal(guest.g.screen,'fight');
  await advance(185);
  for(const {g} of [host,guest])assert.equal(g.room.checked,240);
  PF.app.action(host.g,'home');host.room.service();await events();await guest.poll();
  assert.equal(guest.g.live,false);assert.equal(guest.g.cfg.history.length,0);
  assert.ok(guest.room.open());guest.el('roomExit').onclick();assert.equal(guest.room.open(),false);
  assert.equal(api.sql.prepare('SELECT count(*) AS n FROM matches').get().n,0);
  api.sql.close();
});
test('Lost join reply reuses the same seat, obsolete and expired links never trigger negotiations',async()=>{
  const api=await server(),host=await makeHost(api);
  let lost=true;
  const guest=device(api,new URL(host.url()).hash,{fetch:async(...args)=>{
    const reply=await api.fetch(...args);
    if(lost){lost=false;throw Error('offline')}
    return reply;
  }});
  await guest.enter();assert.equal(guest.el('enterRoom').textContent,'Reintentar');
  await guest.enter();assert.equal(guest.el('confirmedRoom').hidden,false);
  const old=device(api,'#sala=PF1.older');
  assert.match(old.el('roomState').textContent,/anterior/);
  api.sql.exec('UPDATE matches SET until_ms=0');
  await host.poll();assert.match(host.el('roomState').textContent,/caducó/);
  api.sql.close();
});
test('Room version mismatch and interruption before the guest joins',async()=>{
  const api=await server(),host=await makeHost(api);
  const guest=device(api,new URL(host.url()).hash);
  api.sql.exec("UPDATE matches SET rules='abcdef0123456789'");
  await guest.enter();assert.match(guest.el('roomState').textContent,/versiones distintas/);
  api.sql.close();
});

test('Every arena works on the six-slot relay, and the wrong page cannot claim a seat',async()=>{
  const api=await server();
  for(let i=0;i<70;i++){
    const host=device(api);
    host.el('myPlace').value=String(i);
    await host.enter();await host.el('copyLink').onclick();
    const hash=new URL(host.url()).hash;
    const altered=device(api,hash.split('.')[0]+(i<6?'.1':''));
    await altered.enter();assert.match(altered.el('roomState').textContent,/versiones distintas/);
    const guest=device(api,hash);
    await guest.enter();await host.poll();
    host.ready();guest.ready();
    for(let j=0;j<3;j++){await host.poll();await guest.poll()}
    for(const who of [host,guest]){
      assert.ok(who.g.live);assert.equal(who.g.stage,i);
      assert.equal(PF.app.track(who.g),PF.arena.TRACKS[i]);
    }
    host.el('roomExit').onclick();await events();
  }
  api.sql.close();
});
test('A mobile data outage freezes both players and resumes after mutual consent',async()=>{
  const api=await server();let online=true;
  const host=await makeHost(api,{fetch:(...args)=>online?api.fetch(...args):Promise.reject(new TypeError('offline'))});
  const guest=device(api,new URL(host.url()).hash);
  await guest.enter();await host.poll();host.ready();guest.ready();
  const sync=async()=>{await host.poll();await guest.poll()};
  await sync();await sync();online=false;
  for(let i=0;i<9;i++)await sync();
  assert.ok(host.g.live&&host.g.room.paused);online=true;
  await sync();await sync();
  assert.ok(guest.g.room.paused);
  for(const who of [host,guest]){PF.app.pause(who.g);who.room.service()}
  await sync();await sync();
  for(const who of [host,guest])assert.ok(who.g.live&&!who.g.room.paused);
  api.sql.close();
});


test('Invitations keep the local language for both players through join, confirmation, and pause',async()=>{
  for(const [language,create,join,seat,exit] of [[1,'Create invite','Join','P2','Leave room'],[2,'Criar convite','Entrar','J2','Sair da sala'],[3,'Créer une invitation','Rejoindre','J2','Quitter le salon'],[4,'Uitnodiging maken','Meedoen','S2','Kamer verlaten']]){
    const api=await server(),host=device(api,'',{language}),hint=host.el('roomPrivacy').textContent;
    assert.equal(host.el('enterRoom').textContent,create);assert.match(hint,/STUN/);assert.match(hint,/IP/);
    await host.enter();await host.el('copyLink').onclick();
    const hash=new URL(host.url()).hash,guest=device(api,hash),spectator=device(api,hash,{language});
    assert.equal(guest.el('enterRoom').textContent,'Unirme');assert.equal(spectator.el('enterRoom').textContent,join);
    assert.ok(spectator.el('pickName').textContent.startsWith(seat));
    await guest.enter();await host.poll();await spectator.enter();
    assert.equal(spectator.el('roomState').textContent,PF.words.lookup(language,'La sala ya tiene dos jugadores.'));
    assert.equal(guest.el('whoAmI').textContent,'Eres J2. Usa tus controles habituales.');
    assert.ok(host.el('whoAmI').textContent.includes(seat[0]+'1'));
    assert.equal(host.el('readyToFight').textContent,PF.words.lookup(language,'Estoy listo'));
    host.ready();guest.ready();
    for(let i=0;i<5;i++){await host.poll();await guest.poll()}
    assert.ok(host.g.live&&guest.g.live);
    PF.app.pause(host.g);
    for(let i=0;i<6;i++){host.room.service();guest.room.service();await host.poll();await guest.poll()}
    assert.equal(host.g.screen,'pause');assert.equal(guest.g.screen,'pause');
    assert.equal(PF.screens.word(host.g,'Abandonar sala'),exit);
    assert.equal(PF.screens.word(guest.g,'Abandonar sala'),'Abandonar sala');
    PF.app.action(host.g,'home');host.room.service();await events();await guest.poll();
    api.sql.close();
  }
});
