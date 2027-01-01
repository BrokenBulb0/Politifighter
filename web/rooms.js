'use strict';

// Only the invitation is shared. Each browser generates its own seat secret.
// Nothing is requested on a preview or before the player taps the button.
const PFRoomURL='https://politifighter-salas.bloomingcurio3.chatgpt.site/api/room';
function PFRooms(g,bundle,actions){
  const A=PF.app,el=id=>document.querySelector('#'+id),dialog=el('room');
  if(!dialog||typeof dialog.showModal!=='function')return null;
  const picked=el('myFighter'),place=el('myPlace'),enter=el('enterRoom'),ready=el('readyToFight');
  const share=el('shareLink'),copy=el('copyLink'),fallback=el('fallbackLink');
  const random=()=>Array.from(crypto.getRandomValues(new Uint8Array(16)),n=>n.toString(16).padStart(2,'0')).join('');
  // Six server slots per page. Bind the page to the rules for both peers.
  const invitation=/^#duelo=([a-f0-9]{32})(?:[.]([1-9]|1[01]))?$/.exec(location.hash||'');
  const pageSize=6,guestPage=Number(invitation?.[2]||0);
  for(const [i,name] of PF.arena.NAMES.entries()){
    place.add(new Option(name+' · '+PF.arena.CITIES[i].split('/')[0].trim(),String(i)));
  }
  const obsolete=location.hash?.startsWith('#sala=')||(!invitation&&location.hash?.startsWith('#duelo='));
  let guestId=invitation?.[1]||'',link=null,retry=null;
  if(guestId||obsolete)try{history.replaceState(null,'',location.pathname+'?sala')}catch{}
  g.can_link=['http:','https:','file:'].includes(location.protocol);
  for(const [i,row] of g.db.entries())picked.add(new Option(row.kit.country+' · '+row.kit.name,String(i)));
  const t=key=>PF.words.lookup(g.cfg.language,key);
  function localize(){
    dialog.lang=['es','en','pt','fr','nl'][g.cfg.language]||'es';
    const labels={
      roomExit:'Salir',fighterLabel:'Elige a tu luchador',stageLabel:'Escenario',
      readyToFight:'Estoy listo',shareLink:'Compartir enlace',copyLink:'Copiar enlace',
      roomPrivacy:'Solo dos jugadores. La sala sincroniza los controles. La conexión directa puede mostrar tu dirección IP a tu rival y usa STUN de Google. No se usa cámara ni micrófono.',
      sendHelp:'Envía el enlace a tu amigo y vuelve a esta pantalla. Cuando se una, verás a los dos luchadores.'
    };
    for(const [id,label] of Object.entries(labels))el(id).textContent=t(label);
    fallback.setAttribute('aria-label',t('Enlace de invitación'));
  }
  const mark=(text,error=false)=>{
    el('roomState').textContent=t(text);
    el('roomState').className=error?'error':'';
  };
  function panel(name){
    for(const id of ['setupRoom','exchangeRoom','confirmedRoom'])el(id).hidden=id!==name;
    dialog.scrollTop=0;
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
    portrait('pick',fighter,t(guestId?'J2':'J1')+' · '+fighter.name);
  }
  function setup(){
    localize();panel('setupRoom');
    el('roomTitle').textContent=t(guestId?'Aceptar desafío':'Invitar a un amigo');
    el('placeChoice').hidden=!!guestId;
    el('roomChoices').className=guestId?'choice solo':'choice';
    enter.textContent=t(guestId?'Unirme':'Crear invitación');
    picked.disabled=place.disabled=enter.disabled=false;
    picked.value=String(g.screen==='select'&&!guestId?g.highlight:g.pick[guestId?1:0]);
    place.value=String(PF.arena.STAGES[g.stage]?g.stage:0);
    preview();
    fallback.hidden=true;fallback.value='';
    mark(guestId?'Juegas como J2. Elige a tu luchador.':'Elige a tu luchador y la sede. Comparte un solo enlace.');
  }
  function open(){
    g.invite=false;
    if(dialog.open)return;
    actions.reset();
    if(location.protocol==='file:'){
      const bridge=window.webkit?.messageHandlers?.pfInvite;
      if(bridge)bridge.postMessage('open');
      else window.open('https://brokenbulb0.github.io/Politifighter/jugar/?sala','_blank','noopener,noreferrer');
      return;
    }
    setup();dialog.showModal();
  }
  const reasons={gone:'La sala caducó o tu amigo salió. Crea una invitación nueva.',full:'La sala ya tiene dos jugadores.',
    version:'Están usando versiones distintas. Actualicen el juego y creen otra invitación.',input:'La invitación no es válida.'};
  async function request(p,action,fields={}){
    const control=new AbortController();
    const timeout=setTimeout(()=>control.abort(),6500);
    try{
      const response=await fetch(PFRoomURL,{method:'POST',credentials:'omit',cache:'no-store',referrerPolicy:'no-referrer',
        signal:control.signal,keepalive:action==='leave',headers:{'Content-Type':'text/plain;charset=UTF-8'},
        body:JSON.stringify({...p.auth,action,...fields})});
      const data=await response.json();
      if(!response.ok){
        const error=new Error('room');
        error.reason=reasons[data.error];
        throw error;
      }
      return data;
    }finally{clearTimeout(timeout)}
  }
  function closePeer(remove){
    const p=link;
    link=null;
    if(!p)return;
    clearTimeout(p.timer);clearTimeout(p.iceTimer);
    if(remove)request(p,'leave').catch(()=>{});
    try{p.pc?.close()}catch{}
    p.url='';p.tail=[];
  }
  function leave(){
    closePeer(true);retry=null;guestId='';fallback.value='';dialog.close();
    actions.reset();actions.focus();actions.wake();
  }
  function cancel(text,remove=false){
    closePeer(remove);retry=null;guestId='';
    if(g.live)A.drop(g,text);
    if(!dialog.open)open();else setup();
    mark(text,true);
  }
  function waiting(p){
    panel('exchangeRoom');
    el('matchInfo').textContent=g.db[p.pick].kit.short+' · '+PF.arena.NAMES[p.stage];
    el('expires').textContent=t('Invitación válida hasta')+' '+new Date(p.until).toLocaleTimeString(dialog.lang,{hour:'2-digit',minute:'2-digit'});
    share.hidden=typeof navigator.share!=='function';
    copy.className=share.hidden?'gold':'';
    mark('Esperando a tu amigo…');
  }
  function faceoff(p,row){
    if(!Number.isInteger(row.stage)||row.stage<0||row.stage>=pageSize||
       !Array.isArray(row.players)||row.players.length!==2||!PF.arena.STAGES[p.page*pageSize+row.stage]||
      !row.players.every(x=>Array.isArray(x)&&Number.isInteger(x[0])&&g.db[x[0]]&&typeof x[1]==='boolean'))return cancel(reasons.input);
    p.sides=row.players;p.stage=p.page*pageSize+row.stage;p.until=row.until;
    p.url='';fallback.value='';
    for(const [seat,side] of ['left','right'].entries()){
      const fighter=g.db[p.sides[seat][0]].kit;
      portrait(side,fighter,t('J'+(seat+1))+' · '+fighter.short);
    }
    el('roomTitle').textContent=PF.arena.NAMES[p.stage];
    el('whoAmI').textContent=t('Eres J{n}. Usa tus controles habituales.').replace('{n}',1+p.auth.side);
    ready.disabled=false;
    panel('confirmedRoom');
    mark(actions.blocked()?'Gira tu celular para confirmar.':'Sala lista. Confirmen los dos para pelear.');
    if(!p.auth.side)direct(p,'').catch(()=>{});
  }
  function begin(p){
    if(link!==p||!p.me||!p.them||p.fighting)return;
    const [a,b]=p.sides;
    if(!A.join(g,p.auth.side,a[0],b[0],p.stage,a[1],b[1]))return cancel('No se pudo iniciar esta sala.',true);
    p.fighting=true;p.last=performance.now();
    dialog.close();actions.reset();actions.focus();
    if(document.hidden||actions.blocked())A.interrupt(g);
    service();
  }

  // Use one ordered sequence for both transports. An HTTP retry, an out-of-order
  // response or a late direct packet may repeat a window, never a punch.
  function receive(p,seq,tail){
    if(link!==p||!p.sides||!Number.isSafeInteger(seq)||seq<=p.seen)return;
    if(!Array.isArray(tail)||tail.length>32||seq-p.seen>tail.length)return cancel('Se perdió la conexión con tu rival.',true);
    for(const msg of tail.slice(tail.length-(seq-p.seen))){
      if(link!==p)return;
      if(!Array.isArray(msg))return cancel(reasons.input,true);
      p.seen++;p.last=performance.now();
      if(msg[0]==='bye')return cancel('Tu rival salió de la sala.');
      if(!p.fighting){
        if(msg.length!==1||msg[0]!=='go'||p.them)return cancel(reasons.input,true);
        p.them=true;mark('Tu rival ya está listo. Confirma para empezar.');
        begin(p);
      }else{
        if(!A.receive(g,msg))return cancel('Se perdió la sincronización. Combate descartado.',true);
        service();
      }
    }
  }
  function fast(p){
    return p.channel?.readyState==='open'&&p.directAt&&performance.now()-p.directAt<1300;
  }
  function transmit(p,items){
    if(!items.length)return;
    p.seq+=items.length;
    p.tail=p.tail.concat(items).slice(-32);
    if(p.channel?.readyState==='open'&&p.channel.bufferedAmount<32768){
      try{p.channel.send(JSON.stringify([p.seq,p.tail]))}catch{p.directAt=0}
    }
    if(!fast(p)||!p.fighting||items.some(m=>m[0]!=='i'))schedule(p,0);
  }
  function attach(p,ch){
    if(link!==p||ch.label!=='pf-duel-2'||p.channel||!ch.ordered||ch.maxRetransmits!=null||ch.maxPacketLifeTime!=null){
      ch.close();return;
    }
    p.channel=ch;
    const opened=()=>{
      if(link===p&&ch.readyState==='open')try{ch.send(JSON.stringify([p.seq,p.tail]))}catch{}
    };
    ch.onopen=opened;
    ch.onerror=ch.onclose=()=>{p.directAt=0;schedule(p,0)};
    ch.onmessage=({data})=>{
      if(link!==p||typeof data!=='string'||data.length>12000)return;
      let pair;
      try{pair=JSON.parse(data)}catch{return}
      if(Array.isArray(pair)&&pair.length===2){
        p.directAt=performance.now();receive(p,pair[0],pair[1]);
      }
    };
    opened();
  }
  // ICE is only a latency optimization. The guest can join, confirm and play
  // over HTTPS even if no candidate is available or the browser lacks WebRTC.
  async function direct(p,remote){
    if(typeof RTCPeerConnection!=='function'||link!==p)return;
    const side=p.auth.side;
    if(remote){
      if(p.got||remote.length>16384||!/^v=0/.test(remote))return;
      const lines=remote.split(/\r?\n/).filter(l=>l.startsWith('m='));
      if(lines.length!==1||!/^m=application \d+ UDP\/DTLS\/SCTP webrtc-datachannel$/.test(lines[0]))return;
      p.got=true;
      if(!side){
        await p.pc?.setRemoteDescription({type:'answer',sdp:remote});return;
      }
    }
    const pc=p.pc=new RTCPeerConnection({iceServers:[{urls:'stun:stun.l.google.com:19302'}]});
    if(side){
      pc.ondatachannel=e=>attach(p,e.channel);
      await pc.setRemoteDescription({type:'offer',sdp:remote});
    }else attach(p,pc.createDataChannel('pf-duel-2',{ordered:true}));
    if(link!==p)return;
    await pc.setLocalDescription(side?await pc.createAnswer():await pc.createOffer());
    if(pc.iceGatheringState!=='complete')await new Promise(resolve=>{
      p.iceTimer=setTimeout(resolve,2800);
      pc.onicegatheringstatechange=()=>{if(pc.iceGatheringState==='complete')resolve()};
    });
    if(link!==p)return;
    clearTimeout(p.iceTimer);pc.onicegatheringstatechange=null;
    const s=pc.localDescription?.sdp||'';
    if(s.length<=16384&&/^a=candidate:/m.test(s)&&/^a=ice-ufrag:/m.test(s)&&/^a=ice-pwd:/m.test(s)&&/^a=fingerprint:/m.test(s)){
      p.signal=s;schedule(p,0);
    }
  }
  function schedule(p,ms){
    if(link!==p||p.busy)return;
    const due=performance.now()+ms;
    if(p.timer&&p.due<=due)return;
    clearTimeout(p.timer);p.due=due;
    p.timer=setTimeout(()=>{p.timer=null;poll(p)},ms);
  }
  async function poll(p){
    if(link!==p||p.busy)return;
    p.busy=true;
    const seq=p.seq,signal=p.signal,write=seq>p.uploaded;
    const before=performance.now();
    let delay=500;
    try{
      const row=await request(p,'sync',{seq,tail:p.tail,write,signal});
      if(link!==p)return;
      if(signal!==undefined&&signal===p.signal)p.signal=undefined;
      p.uploaded=seq;
      if(p.failures&&!p.fighting)mark(p.sides?'Conexión recuperada.':'Esperando a tu amigo…');
      p.failures=0;p.offlineSince=null;
      if(row.players&&!p.sides)faceoff(p,row);
      if(link!==p)return;
      if(row.signal&&!p.got)direct(p,row.signal).catch(()=>{});
      if(p.sides)receive(p,row.seq,row.tail);
      if(link!==p)return;
      if(p.finished&&p.uploaded>=p.seq){closePeer(false);return}
      const fighting=p.fighting&&!g.room.paused;
      if(p.signal!==undefined||p.seq>p.uploaded&&(!fast(p)||!fighting||p.finished))delay=0;
      else if(!p.sides)delay=document.hidden?2500:1050;
      else if(!fighting)delay=350;
      else if(fast(p))delay=850;
      else delay=Math.max(0,48-(performance.now()-before));
    }catch(error){
      if(link!==p)return;
      if(error.reason){
        if(p.finished)closePeer(false);
        else cancel(error.reason);
        return;
      }
      if(p.signal!==undefined&&error.name==='TypeError')p.signal=undefined;
      p.failures++;
      if(!fast(p)&&p.fighting&&!p.finished&&g.live){
        p.offlineSince??=performance.now();
        if(p.failures>=2&&!g.room.paused){
          A.interrupt(g);service();
          A.note(g,'Reconectando a la sala…');
        }
      }
      if(!fast(p)&&(p.offlineSince!=null?performance.now()-p.offlineSince>=60000:p.failures>=6)){
        if(p.finished)closePeer(false);
        else cancel('No se pudo recuperar la conexión con la sala.');
        return;
      }
      if(!p.fighting)mark('Reconectando a la sala…');
      delay=Math.min(2000,p.failures*350);
    }finally{p.busy=false;schedule(p,delay)}
  }
  function service(){
    if(g.invite)open();
    const p=link;
    if(!p?.fighting||p.finished)return;
    if(g.room?.out?.length)transmit(p,g.room.out.splice(0));
    if(g.live&&g.room.finished)A.link_state(g);
    if(!g.live){
      if(g.screen==='result'){
        // The remote peer may still need the final ack. Publish before closing.
        p.finished=true;schedule(p,0);
      }else closePeer(true);
      return;
    }
    // A transient network loss freezes the simulation and requires both
    // players to confirm. Idle expiry still applies to an unresponsive rival.
    if(document.hidden)p.last=performance.now();
    if(performance.now()-p.last>60000&&!g.room.paused)cancel('Se agotó la espera. El combate no se guardó.',true);
  }
  async function enterRoom(){
    if(link||enter.disabled)return;
    actions.wake();
    const side=guestId?1:0,pad=g.cfg.pad;
    const page=side?guestPage:Math.floor(Number(place.value)/pageSize);
    const rules=bundle.roomRules[page];
    if(!rules)return mark(reasons.input,true);
    const auth=retry||{id:guestId||random(),side,key:random(),rules};
    const p=link={auth,page,pick:+picked.value,stage:+place.value,seq:0,seen:0,uploaded:0,tail:[],busy:true,failures:0};
    picked.disabled=place.disabled=enter.disabled=true;
    mark(side?'Entrando a la sala…':'Creando la invitación…');
    try{
      const row=await request(p,side?'join':'create',{stage:p.stage%pageSize,pick:p.pick,assist:pad.profile===0||(pad.profile===2&&!!pad.assist)});
      if(link!==p){request(p,'leave').catch(()=>{});return}
      p.until=row.until;p.busy=false;retry=null;
      if(row.players)faceoff(p,row);
      else{
        if(side)return cancel('No se pudo reservar tu puesto.');
        p.url=new URL('jugar/?sala#duelo='+auth.id+(p.page?'.'+p.page:''),document.baseURI).href;
        waiting(p);
      }
      schedule(p,0);
    }catch(e){
      if(link!==p)return;
      if(e.reason)return cancel(e.reason);
      retry=auth;closePeer(false);enter.disabled=false;
      enter.textContent=t('Reintentar');
      mark('No se pudo contactar con la sala. Revisa Internet y vuelve a intentarlo.',true);
    }
  }
  el('roomExit').onclick=leave;
  dialog.addEventListener('cancel',e=>{e.preventDefault();leave()});
  dialog.addEventListener('pointerdown',actions.wake);
  dialog.addEventListener('keydown',actions.wake);
  if(typeof document.addEventListener==='function')document.addEventListener('visibilitychange',()=>{
    if(!document.hidden&&link)schedule(link,0);
  });
  if(typeof window!=='undefined'&&typeof window.addEventListener==='function'){
    window.addEventListener('online',()=>{if(link)schedule(link,0)});
  }
  picked.onchange=preview;
  enter.onclick=enterRoom;
  fallback.onclick=()=>fallback.select();
  copy.onclick=async()=>{
    const p=link;
    if(!p?.url)return;
    try{
      await navigator.clipboard.writeText(p.url);
      if(link===p&&!p.sides)mark('Enlace copiado. Envíalo por privado.');
    }catch{
      if(link!==p||p.sides)return;
      fallback.value=p.url;fallback.hidden=false;fallback.focus();fallback.select();
      mark('Usa Copiar en el menú de tu celular.');
    }
  };
  share.onclick=async()=>{
    const p=link;
    if(!p?.url)return;
    try{await navigator.share({title:'POLITIFIGHTER',text:t('¡Te reto a pelear en Politifighter!'),url:p.url})}
    catch(e){if(e.name!=='AbortError'&&link===p&&!p.sides)mark('Usa Copiar enlace para compartirlo.')}
  };
  ready.onclick=()=>{
    const p=link;
    if(!p?.sides||p.me||document.hidden)return;
    if(actions.blocked()){mark('Gira tu celular para jugar en horizontal.');return}
    actions.wake();p.me=true;ready.disabled=true;
    mark('Esperando que tu rival confirme…');
    transmit(p,[['go']]);begin(p);
  };
  if(guestId||obsolete||location.search==='?sala'){
    open();
    if(obsolete)mark('Este enlace es de la sala anterior. Pide una invitación nueva.',true);
  }
  return {service,open:()=>dialog.open};
}
