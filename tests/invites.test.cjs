'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
require('../builds/web/bundle.js');
const source=fs.readFileSync('web/rooms.js','utf8');
const api=vm.runInNewContext(source+';PFInvites',{atob,btoa});
const codec=api(PF_ASSETS.rules,PF_ASSETS.league.kits.length);
const sdp=['v=0','m=application 9 UDP/DTLS/SCTP webrtc-datachannel','a=fingerprint:QA',
  'a=ice-ufrag:local','a=ice-pwd:dummy','a=candidate:example',''].join('\r\n');
const offer={role:'offer',id:'23'.repeat(12),seat:0,stage:1,assist:true,stun:false,expires:Date.now()+900000,sdp};
const plain=x=>JSON.parse(JSON.stringify(x));
test('Private invite link, independent guest profile and reply tied to a specific room',()=>{
  const link='https://example.invalid/Politifighter/?sala#sala='+codec.pack(offer);
  assert.deepEqual(plain(codec.read(link,'offer')),offer);
  const guest={...offer,role:'answer',seat:24,assist:false};
  const answer=codec.pack(guest);
  assert.deepEqual(plain(codec.read(answer,'answer',offer)),guest);
  for(const changed of [{stage:0},{expires:Date.now() + 1000},{id:'cd'.repeat(12)}]){
    assert.throws(()=>codec.read(answer,'answer',{...offer,...changed}),/otra sala/);
  }
  assert.throws(()=>codec.read(answer,'offer'));
  assert.throws(()=>api('ab'.repeat(8)).read(answer,'answer'),/Versiones distintas/);
});

test('Reject broken, expired, overlong and audio/video offers before starting negotiation',()=>{
  const fields=[{expires:Date.now()-30},{expires:Date.now()+1e8},{seat:25},{assist:1},{stage:0.1},{stun:1},{sdp:sdp+'m=video 9 test\r\n'},
    {sdp:sdp.replace('application','audio')},{sdp:sdp.replace('a=candidate','no')},{sdp:sdp.repeat(999)},{sdp:sdp+'\u0000'}];
  for(const bad of fields)assert.throws(()=>codec.pack({...offer,...bad}));
  for(const bad of [null,false,{},'abc','PF1.%%%%','PF1.'+btoa('{}'),'PF1.'+'b'.repeat(29000)])assert.throws(()=>codec.read(bad,'offer'));
});

for(const timing of ['open','already open','delayed event'])test('Room handshake, pause and leave with remote channel '+timing,async()=>{
  // Only mock the transport and DOM. The full browser smoke uses real RTCPeerConnections.
  const calls=[];
  class PC{
    constructor(opt){this.iceGatheringState='complete';calls.push(this);assert.equal(opt.iceServers.length,0)}
    createDataChannel(label){
      return this.channel={label,ordered:true,readyState:'open',bufferedAmount:0,close(){},send(data){setImmediate(()=>this.peer.onmessage({data}))}};
    }
    async createOffer(){return {type:'offer',sdp}}
    async createAnswer(){return {type:'answer',sdp}}
    async setLocalDescription(desc){this.localDescription=desc}
    async setRemoteDescription(desc){
      if(desc.type==='answer'){
        const joined=calls[1],ch=joined.createDataChannel('pf-duel-1');
        joined.ondatachannel({channel:ch});ch.peer=this.channel;this.channel.peer=ch;
        if(timing==='open')ch.onopen();
        this.channel.onopen();
        if(timing==='delayed event')setImmediate(()=>ch.onopen());
      }
    }
    close(){this.closed=true}
  }
  function page(hash=''){
    const g=PF.app.create(PF_ASSETS.league,PF_ASSETS.atlas,true);
    const nodes=new Map();
    function el(id){
      if(!nodes.has(id))nodes.set(id,{
        value:'',hidden:false,disabled:false,checked:false,open:false,focus(){},select(){},
        add(){},setAttribute(){},addEventListener(){},showModal(){this.open=true},close(){this.open=false}
      });
      return nodes.get(id);
    }
    const location={hash,protocol:'https:',origin:'https://example.invalid',pathname:'/Politifighter/',search:'?sala'};
    const ctx=vm.createContext({setTimeout,clearTimeout,performance,crypto:require('node:crypto').webcrypto,atob,btoa,
      PF,Option:function(){},navigator:{},RTCPeerConnection:PC,location,history:{replaceState(){location.hash=''}},
      document:{querySelector:s=>el(s.slice(1)),hidden:false}});
    const make=vm.runInContext(source+';PFRooms',ctx);
    const room=make(g,PF_ASSETS,{reset(){},focus(){},wake(){},blocked:()=>false});
    assert.equal(location.hash,'');
    return {g,room,el,nav:ctx.navigator};
  }
  const flush=()=>new Promise(r=>setImmediate(r));
  const host=page();
  assert.equal(calls.length,0);
  host.el('myFighter').value='2';host.el('myPlace').value='1';
  await host.el('makeCode').onclick();
  const url=host.el('shareOut').value;
  assert.ok(url.startsWith('https://example.invalid/Politifighter/?sala#sala=PF1.'));
  const guest=page(new URL(url).hash);
  assert.equal(calls.length,1,'An invitation must never connect automatically');
  guest.el('myFighter').value='3';
  await guest.el('makeCode').onclick();
  const answer=guest.el('shareOut').value;
  host.nav.share=async payload=>{assert.equal(payload.url,url);assert.match(payload.text,/reto/)};
  guest.nav.share=async payload=>assert.deepEqual(plain(payload),{text:answer});
  await host.el('shareCode').onclick();await guest.el('shareCode').onclick();
  if(timing==='open'){
    host.nav.clipboard={readText:async()=>{throw Error('denied')}};
    await host.el('pasteReply').onclick();
    assert.match(host.el('roomState').textContent,/Pega la respuesta/);
    host.nav.clipboard.readText=async()=>'unrelated';
    await host.el('pasteReply').onclick();
    assert.equal(host.el('answerIn').value,'');
    host.nav.clipboard.readText=async()=>answer;
    await host.el('pasteReply').onclick();
  }else{
    host.el('answerIn').value=answer;
    await host.el('connectGuest').onclick();
  }
  await flush();await flush();
  for(const {el} of [host,guest]){
    assert.equal(el('confirmedRoom').hidden,false);
    assert.equal(el('leftFace').src,PF_ASSETS.images.correa);
    assert.equal(el('rightFace').src,PF_ASSETS.images.moreno);
    assert.equal(el('leftPowers').textContent,host.g.db[2].kit.titles[4]);
    assert.equal(el('rightPowers').textContent,host.g.db[3].kit.titles[4]);
    for(const id of ['shareOut','offerIn','answerIn'])assert.equal(el(id).value,'');
  }
  host.el('readyToFight').onclick();await flush();
  assert.equal(host.g.live,false);assert.equal(guest.g.live,false);
  guest.el('readyToFight').onclick();await flush();
  for(const page of [host,guest]){
    assert.ok(page.g.live);assert.equal(page.room.open(),false);
    assert.deepEqual(plain(page.g.pick),[2,3]);
    assert.equal(page.g.stage,1);
  }
  for(let k=0;k<128;k++){
    for(const {g,room} of [host,guest]){PF.app.tick(g,g.seat?1:2,0);room.service()}
    await flush();
  }
  assert.equal(host.g.room.checked,120);
  PF.app.pause(guest.g);guest.room.service();await flush();
  assert.equal(host.g.screen,'pause');
  for(const {g,room} of [host,guest]){PF.app.pause(g);room.service()}
  await flush();assert.equal(host.g.screen,'fight');assert.equal(guest.g.screen,'fight');
  PF.app.action(host.g,'home');host.room.service();await flush();
  assert.equal(guest.g.live,false);assert.equal(guest.g.cfg.history.length,0);
  assert.ok(guest.room.open());guest.el('roomExit').onclick();assert.equal(guest.room.open(),false);
});
