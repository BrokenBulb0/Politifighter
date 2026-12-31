'use strict';

// No signaling server. An invite and a reply carry complete descriptions,
// exchanged by the two players. No message is sent on opening an invite.
function PFInvites(version,count=4){
  const prefix='PF1.';
  const validNumber=(n,end)=>Number.isSafeInteger(n)&&n>=0&&n<end;
  const invalid=()=>{throw new Error('Código de sala no válido. Copia el texto completo.')};
  function valid(row,type){
    if(!Array.isArray(row)||row.length!==9)invalid();
    const [rules,id,role,seat,stage,assist,stun,expires,sdp]=row;
    if(typeof rules!=='string'||!/^[0-9a-f]{16}$/.test(rules))invalid();
    if(rules!==version)throw new Error('Versiones distintas. Actualicen el juego y creen otra sala.');
    if(typeof id!=='string'||!/^[0-9a-f]{24}$/.test(id)||role!==type||!['offer','answer'].includes(role))invalid();
    if(!validNumber(seat,count)||!validNumber(stage,6)||typeof assist!=='boolean'||typeof stun!=='boolean')invalid();
    if(!Number.isSafeInteger(expires)||expires>Date.now()+30*60*1000)invalid();
    if(expires<Date.now())throw new Error('El código caducó. Crea otra invitación.');
    if(typeof sdp!=='string'||sdp.length>16384||!sdp.startsWith('v=0')||/[^\x20-\x7e\r\n]/.test(sdp))invalid();
    const media=sdp.split(/\r?\n/).filter(l=>l.startsWith('m='));
    if(media.length!==1||!/^m=application \d+ UDP\/DTLS\/SCTP webrtc-datachannel$/.test(media[0]))invalid();
    if(!/^a=fingerprint:/m.test(sdp)||!/^a=ice-ufrag:/m.test(sdp)||!/^a=ice-pwd:/m.test(sdp))invalid();
    if(!/^a=candidate:/m.test(sdp))throw new Error('Sin ruta directa. Comprueba la red o prueba la opción de Internet.');
    return {id,role,seat,stage,assist,stun,expires,sdp};
  }
  function pack(info){
    const row=[version,info.id,info.role,info.seat,info.stage,info.assist,info.stun,info.expires,info.sdp];
    valid(row,info.role);
    return prefix+btoa(JSON.stringify(row)).replaceAll('+','-').replaceAll('/','_').replace(/=+$/,'');
  }
  function read(value,kind,offer){
    if(typeof value!=='string'||value.length>25600)invalid();
    const code=value.trim().split('#sala=').at(-1);
    if(!code.startsWith(prefix)||!/^[\w-]+$/.test(code.slice(prefix.length)))invalid();
    let row;
    try{row=JSON.parse(atob(code.slice(prefix.length).replaceAll('-','+').replaceAll('_','/')))}catch{invalid()}
    const info=valid(row,kind);
    if(offer&&(info.id!==offer.id||info.stage!==offer.stage||info.expires!==offer.expires))
      throw new Error('La respuesta es de otra sala.');
    return info;
  }
  return {read,pack};
}

function PFRooms(g,bundle,actions){
  const A=PF.app;
  const el=id=>document.querySelector('#'+id);
  const dialog=el('room');
  if(!dialog||typeof dialog.showModal!=='function')return null;
  const code=PFInvites(bundle.rules,g.db.length);
  const fragment=location.hash?.startsWith('#sala=')?location.hash.slice(6):'';
  if(fragment){
    try{history.replaceState(null,'',location.pathname+'?sala')}catch{}
  }
  const available=typeof RTCPeerConnection==='function'&&['https:','http:'].includes(location.protocol);
  g.can_link=available||location.protocol==='file:';
  const picked=el('myFighter'),place=el('myPlace'),useStun=el('useStun');
  const input=el('offerIn'),reply=el('answerIn'),output=el('shareOut');
  const create=el('makeCode'),connect=el('connectGuest'),ready=el('readyToFight');
  let guest=false,link=null;
  for(const [i,row] of g.db.entries()){
    picked.add(new Option(row.kit.country+' · '+row.kit.name,String(i)));
  }
  const mark=text=>{el('roomState').textContent=text};
  function panel(name){
    for(const id of ['setupRoom','exchangeRoom','confirmedRoom'])el(id).hidden=id!==name;
    dialog.scrollTop=0;
  }
  function controls(working){
    for(const field of [picked,place,input,reply,useStun,el('hosting'),el('joining'),create,connect,el('pasteReply')])field.disabled=working;
  }
  function setup(join,resetPick=true){
    guest=join;
    panel('setupRoom');
    controls(false);
    if(resetPick)picked.value=String(g.pick[guest?1:0]);
    preview();
    place.value=String(g.stage);
    el('hosting').setAttribute('aria-pressed',String(!guest));
    el('joining').setAttribute('aria-pressed',String(guest));
    el('placeChoice').hidden=guest;
    el('theirOffer').hidden=!guest;
    el('roomTitle').textContent=guest?'Aceptar desafío':'Invitar a un amigo';
    create.textContent=guest?'Crear mi respuesta':'Crear enlace privado';
    mark(guest?'Elige a tu luchador. Juegas a la derecha como J2.':'Elige a tu luchador y el escenario. Tu amigo recibirá un enlace y te devolverá un código.');
    if(guest&&input.value)describe();
    if(!available){
      mark('Este navegador necesita WebRTC. Abre el juego en un navegador compatible.');
      controls(true);
    }
  }
  function describe(){
    if(!guest)return;
    try{
      const invite=code.read(input.value,'offer');
      mark(g.db[invite.seat].kit.name+' · '+PF.arena.NAMES[invite.stage]+(invite.stun?' · Internet':' · Red local'));
      if(invite.stun&&!useStun.checked)mark(el('roomState').textContent+' · Activa Internet si estás en otra red.');
    }catch(error){mark(error.message)}
  }
  function forget(){
    input.value='';reply.value='';output.value='';
  }
  function closePeer(notify=false,drain=false){
    const old=link;
    link=null;
    if(!old)return;
    clearTimeout(old.expiry);
    clearTimeout(old.timeout);
    old.cancel?.();
    const ch=old.channel;
    if(notify&&ch?.readyState==='open'){try{ch.send('["bye"]')}catch{}}
    function finish(){
      try{ch?.close()}catch{}
      try{old.pc.close()}catch{}
    }
    if(drain||notify)setTimeout(finish,1200);else finish();
  }
  function leave(){
    closePeer(true);
    forget();
    dialog.close();
    g.invite=false;
    actions.reset();
    actions.focus();
    actions.wake();
  }
  function open(join=false){
    if(dialog.open)return;
    g.invite=false;
    actions.reset();
    if(location.protocol==='file:'){
      const bridge=window.webkit?.messageHandlers?.pfInvite;
      if(bridge)bridge.postMessage('open');
      else window.open('https://brokenbulb0.github.io/Politifighter/jugar/?sala','_blank','noopener,noreferrer');
      return;
    }
    setup(join);
    dialog.showModal();
    if(join)input.focus({preventScroll:true});
  }
  function cancel(message){
    closePeer(false);
    forget();
    if(g.live)A.drop(g,message);
    if(!dialog.open)open(guest);else setup(guest,false);
    mark(message);
  }
  function send(data){
    const ch=link?.channel;
    if(!ch||ch.readyState!=='open'||ch.bufferedAmount>32768)return false;
    try{ch.send(JSON.stringify(data));return true}catch{return false}
  }
  function begin(){
    if(!link||!link.me||!link.them)return;
    const [a,b]=link.sides;
    if(!A.join(g,link.seat,a.seat,b.seat,a.stage,a.assist,b.assist)){
      cancel('No se pudo iniciar esta sala.');return;
    }
    link.fighting=true;
    link.last=performance.now();
    forget();dialog.close();
    actions.reset();actions.focus();
    if(document.hidden||actions.blocked())A.interrupt(g);
  }
  function portrait(side,fighter,title){
    const sprite=g.atlas[fighter.id],im=el(side+'Face');
    const [x,y,w,h]=sprite.face;
    im.onload=()=>{
      im.style.width=100*im.naturalWidth/w+'%';
      im.style.height=100*im.naturalHeight/h+'%';
      im.style.left=-100*x/w+'%';
      im.style.top=-100*y/h+'%';
    };
    im.src=bundle.images[sprite.sheet||fighter.id];
    el(side+'Name').textContent=title;
    el(side+'Powers').textContent=fighter.titles[4];
  }
  function preview(){
    const fighter=g.db[+picked.value].kit;
    portrait('pick',fighter,(guest?'J2':'J1')+' · '+fighter.name);
  }
  function faceoff(){
    clearTimeout(link.expiry);clearTimeout(link.timeout);
    for(const [seat,side] of ['left','right'].entries()){
      const fighter=g.db[link.sides[seat].seat].kit;
      portrait(side,fighter,'J'+(seat+1)+' · '+fighter.short);
    }
    ready.disabled=false;
    panel('confirmedRoom');
    mark('Conexión directa · '+PF.arena.NAMES[link.sides[0].stage]);
    el('whoAmI').textContent='Eres J'+(1+link.seat)+'. Usa tus controles de J1.';
    forget();
    ready.focus({preventScroll:true});
  }
  function greet(peer){
    const [a,b]=peer.sides;
    return ['hello',bundle.rules,a.id,a.seat,b.seat,a.stage,a.assist,b.assist];
  }
  // Only an ordered, fully reliable, single data channel is supported.
  function attach(peer,ch){
    if(link!==peer||peer.channel||ch.label!=='pf-duel-1'||!ch.ordered||ch.maxRetransmits!=null||ch.maxPacketLifeTime!=null){
      ch.close();return;
    }
    peer.channel=ch;
    // J1 initiates. A remote data channel can already be open when it is
    // delivered to J2. Answer only after validating J1's greeting. This
    // also proves J1 has installed its message listener before J2 sends.
    const handshake=()=>{
      if(link!==peer||peer.sent||ch.readyState!=='open'||!peer.sides[1])return;
      if(peer.seat===1&&!peer.hello)return;
      peer.sent=true;
      if(!send(greet(peer)))cancel('No se pudo confirmar la sala.');
      else if(peer.hello)faceoff();
    };
    ch.onopen=handshake;
    ch.onclose=ch.onerror=()=>{
      if(link===peer)cancel('Conexión cerrada. No se asignó una victoria.');
    };
    ch.onmessage=({data})=>{
      if(link!==peer)return;
      let p;
      if(typeof data==='string'&&data.length<=512)try{p=JSON.parse(data)}catch{}
      if(!Array.isArray(p)||p.length<1){cancel('Mensaje de sala no válido.');return}
      peer.last=performance.now();
      if(p[0]==='bye'){cancel('El rival salió de la sala.');return}
      if(!peer.hello){
        if(JSON.stringify(p)!==JSON.stringify(greet(peer))){cancel('Los datos de la sala no coinciden.');return}
        peer.hello=true;
        if(peer.sent)faceoff();else handshake();
        return;
      }
      if(!peer.fighting){
        if(p.length!==1||p[0]!=='go'||peer.them){cancel('No se pudo confirmar el inicio.');return}
        peer.them=true;mark('El rival está listo. Confirma para empezar.');
        begin();return;
      }
      if(!A.receive(g,p)){cancel('Se perdió la sincronización. Combate descartado.');return}
      service();
    };
    handshake();
  }
  function gather(peer){
    const pc=peer.pc;
    if(pc.iceGatheringState==='complete')return Promise.resolve();
    return new Promise((resolve,reject)=>{
      const finish=()=>{
        clearTimeout(timer);pc.onicegatheringstatechange=null;peer.cancel=null;
        if(link===peer)resolve();else reject(new Error('Sala cerrada.'));
      };
      const timer=setTimeout(finish,9000);
      peer.cancel=finish;
      pc.onicegatheringstatechange=()=>{if(pc.iceGatheringState==='complete')finish()};
    });
  }
  function starting(peer){
    if(peer.hello)return;
    peer.timeout=setTimeout(()=>{
      if(link===peer&&!peer.hello)cancel('No se encontró ruta directa. Prueba la misma red Wi-Fi.');
    },30000);
  }
  function problem(err){
    return err.constructor===Error?err.message:'WebRTC no pudo conectar. Comprueba el código y la red.';
  }
  async function prepare(){
    if(link||!available)return;
    let offer;
    if(guest){
      try{offer=code.read(input.value,'offer')}catch(e){mark(e.message);return}
    }
    const pad=g.cfg.pad;
    const id=offer?.id||Array.from(crypto.getRandomValues(new Uint8Array(12)),n=>n.toString(16).padStart(2,'0')).join('');
    const own={id,role:guest?'answer':'offer',seat:+picked.value,stage:offer?.stage??+place.value,
      assist:pad.profile===0||(pad.profile===2&&!!pad.assist),stun:useStun.checked,expires:offer?.expires||Date.now()+900000};
    const peer={sides:guest?[offer,own]:[own,null],seat:+guest};
    controls(true);mark('Buscando rutas para conectar…');
    try{
      peer.pc=new RTCPeerConnection({iceServers:own.stun?[{urls:'stun:stun.l.google.com:19302'}]:[]});
      link=peer;
      const pc=peer.pc;
      pc.onconnectionstatechange=()=>{
        if(link===peer&&pc.connectionState==='failed')cancel('Sin conexión directa. Prueba otra red Wi-Fi.');
      };
      peer.expiry=setTimeout(()=>{if(link===peer)cancel('El código caducó. Crea otra sala.')},Math.max(1,own.expires-Date.now()));
      if(guest){
        pc.ondatachannel=e=>attach(peer,e.channel);
        await pc.setRemoteDescription({type:'offer',sdp:offer.sdp});
        await pc.setLocalDescription(await pc.createAnswer());
      }else{
        attach(peer,pc.createDataChannel('pf-duel-1',{ordered:true}));
        await pc.setLocalDescription(await pc.createOffer());
      }
      if(link!==peer)return;
      await gather(peer);
      if(link!==peer)return;
      own.sdp=pc.localDescription.sdp;
      const token=code.pack(own);
      const address=location.origin+location.pathname+'?sala#sala=';
      output.value=guest?token:address+token;
      controls(false);
      el('outTitle').textContent=guest?'Devuelve este código a tu amigo':'1 · Envía el enlace a tu amigo';
      el('pasteReply').hidden=guest||typeof navigator.clipboard?.readText!=='function';
      el('shareCode').hidden=typeof navigator.share!=='function';
      el('nextStep').textContent=guest?'J1 debe pegar este código y pulsar Conectar. Vuelve aquí para confirmar.':'J2 abre el enlace, elige su luchador y te devuelve un código. Mantén esta sala abierta.';
      el('returnStep').hidden=guest;
      panel('exchangeRoom');mark('Código de un solo uso · Válido hasta '+new Date(own.expires).toLocaleTimeString());
    }catch(e){
      if(link===peer||!peer.pc){closePeer();controls(false);mark(problem(e))}
    }
  }
  async function accept(){
    const peer=link;
    if(!peer||guest||peer.hello||peer.sides[1])return;
    let answer;
    try{answer=code.read(reply.value,'answer',peer.sides[0])}catch(e){mark(e.message);return}
    controls(true);mark('Comprobando la conexión…');peer.sides[1]=answer;
    try{
      await peer.pc.setRemoteDescription({type:'answer',sdp:answer.sdp});
      if(link===peer)starting(peer);
    }catch(e){if(link===peer)cancel(problem(e))}
  }
  function service(){
    if(g.invite)open();
    if(!link?.fighting)return;
    if(!g.live){
      if(g.screen==='result')closePeer(false,true);
      else closePeer(true);
      return;
    }
    for(const msg of g.room.out.splice(0)){
      if(!send(msg)){cancel('Se interrumpió el envío de órdenes.');return}
    }
    if(g.room.finished){
      A.link_state(g);
      closePeer(false,true);
      return;
    }
    if(g.room.paused)link.last=performance.now();
    if(performance.now()-link.last>20000)cancel('Tiempo de espera agotado. El combate no se guardó.');
  }
  el('roomExit').onclick=leave;
  dialog.addEventListener('cancel',e=>{e.preventDefault();leave()});
  el('hosting').onclick=()=>setup(false);
  el('joining').onclick=()=>setup(true);
  picked.onchange=preview;
  input.oninput=describe;useStun.onchange=describe;
  create.onclick=prepare;connect.onclick=accept;
  el('resetCode').onclick=()=>{closePeer();forget();setup(guest,false)};
  output.onclick=()=>output.select();
  el('copyOut').onclick=async()=>{
    try{await navigator.clipboard.writeText(output.value);mark('Copiado. Ahora compártelo en privado.')}
    catch{output.focus();output.select();mark('Seleccionado. Usa Copiar en el menú de tu dispositivo.')}
  };
  el('pasteReply').onclick=async()=>{
    const peer=link;
    if(!peer||guest||peer.hello||peer.sides[1])return;
    let value;
    try{value=await navigator.clipboard.readText()}
    catch{
      if(link===peer&&!peer.sides[1]){reply.focus();mark('Pega la respuesta en el campo y pulsa Conectar.')}
      return;
    }
    if(link!==peer||peer.sides[1])return;
    // Never display or persist unrelated clipboard contents.
    try{code.read(value,'answer',peer.sides[0])}catch(e){mark(e.message);return}
    reply.value=value;
    await accept();
  };
  el('shareCode').onclick=async()=>{
    if(!link||!output.value)return;
    try{await navigator.share(guest?{text:output.value}:{title:'POLITIFIGHTER',text:'¡Te reto a pelear en Politifighter! Elige a tu luchador y devuélveme el código.',url:output.value})}
    catch(e){if(e.name!=='AbortError')mark('Usa Copiar y comparte el código en privado.')}
  };
  ready.onclick=()=>{
    if(!link?.hello||link.me||document.hidden)return;
    if(actions.blocked()){mark('Gira tu dispositivo para jugar en horizontal.');return}
    actions.wake();
    if(!send(['go'])){cancel('Se perdió la conexión.');return}
    link.me=true;ready.disabled=true;
    mark('Esperando la confirmación del rival…');
    begin();
  };
  if(fragment||location.search==='?sala'){
    input.value=fragment.slice(0,25600);
    open(!!fragment);
  }
  return {service,open:()=>dialog.open};
}
