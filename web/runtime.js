/* Browser shell. All combat, game flow and scene composition live in GDScript. */
(() => {
  'use strict';
  const {app:A, touch:T, pacing:Pace} = globalThis.PF;
  const micros=()=>Math.round(performance.now()*1000);
  const bundle = globalThis.PF_ASSETS;
  const canvas=document.querySelector('#game'), frame=document.querySelector('#field');
  const ctx=canvas.getContext('2d',{alpha:false});
  const mobile=matchMedia('(pointer:coarse)').matches || navigator.maxTouchPoints>0;
  const g=A.create(bundle.league,bundle.atlas,mobile);
  g.has_music=Object.keys(bundle.tracks).length>0;
  const key='politifighter.1';
  let volatileStorage=false,rooms=null;
  try {
    const old=JSON.parse(localStorage.getItem(key));
    if(!A.restore(g,old)&&matchMedia('(prefers-reduced-motion: reduce)').matches)g.cfg.calm=true;
  } catch(error){
    if(error instanceof SyntaxError)A.note(g,'Se usarán los ajustes iniciales');
    else volatileStorage=true;
  }
  const extras=new Set(Object.keys(bundle.images).filter(k=>k.startsWith('sur')||k.startsWith('guardia')||k.startsWith('ultimas')));
  for(const id of Object.keys(bundle.atlas.motions))extras.add('actor-'+id);
  // Keep the extra full-size plazas off the mobile heap between visits.
  for(const id of PF.arena.STAGES.slice(2,PF.tour.FIRST))extras.add(id);
  const textures=PFTextures(bundle.images,mobile,extras);
  const audio={}, keys=new Set(), held=new Set();
  const listen=document.querySelector('#listen');
  let promptDemo=false;
  function beginDemo(){
    if(!promptDemo||portrait||waiting)return false;
    promptDemo=false;listen.hidden=true;
    wake();reset();canvas.focus({preventScroll:true});
    return true;
  }
  const lastButtons=[0,0], latched=[0,0], locks=[0,0], menuAxes=[-1,-1];
  let gen=g.generation, ratio=1, logicalWidth=640, logicalHeight=360, offset=0, portrait=false;
  let musicUnlocked=false,scoreStamp=0;
  let last=0,elapsed=0,frames=0,fpsStart=0,quality=-1,started=false,ac=null,playing='';
  const fontStack='"Helvetica Neue", "Arial", sans-serif';
  let cabildo=false;
  async function loadFont(){
    if(typeof FontFace==='undefined'||!document.fonts)return;
    try{
      const face=await new FontFace('CabildoPF','url("'+bundle.typeface+'")').load();
      document.fonts.add(face);cabildo=true;
    }catch{ /* System fallback keeps the game readable in restricted web views. */ }
  }
  const titleStack='"HelveticaNeue-CondensedBlack","Impact","Arial Narrow","Helvetica Neue",sans-serif';
  const v={
    lens(scale,x,y){
      if(scale===1){ctx.restore();return}
      ctx.save();ctx.translate(x,y);ctx.scale(scale,scale);ctx.translate(-x,-y);
    },
    box(x,y,w,h,c,a=1){ctx.globalAlpha=a;ctx.fillStyle=c;ctx.fillRect(x,y,w,h)},
    edge(x,y,ex,ey,size,c,a=1){ctx.globalAlpha=a;ctx.strokeStyle=c;ctx.lineWidth=size;ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(ex,ey);ctx.stroke()},
    oval(x,y,rx,ry,c,a=1){ctx.globalAlpha=a;ctx.fillStyle=c;ctx.beginPath();ctx.ellipse(x,y,Math.max(0,rx),Math.max(0,ry),0,0,Math.PI*2);ctx.fill()},
    ring(x,y,r,w,c,a=1){ctx.globalAlpha=a;ctx.strokeStyle=c;ctx.lineWidth=w;ctx.beginPath();ctx.arc(x,y,r,0,Math.PI*2);ctx.stroke()},
    poly(points,c,a=1){ctx.globalAlpha=a;ctx.fillStyle=c;ctx.beginPath();ctx.moveTo(points[0],points[1]);for(let i=2;i<points.length;i+=2)ctx.lineTo(points[i],points[i+1]);ctx.closePath();ctx.fill()},
    image(id,src,x,y,w,h,flip=false,a=1) {
      // While cycling through the roster, never wait on one body sheet
      // before accepting another input. The portrait grid stays interactive.
      if(g.screen==='select'&&id.startsWith('actor-')&&!textures.has(id))return;
      const {image:im,sx,sy}=textures.get(id);ctx.globalAlpha=a;
      if(flip){ctx.save();ctx.translate(x+w,y);ctx.scale(-1,1);x=0;y=0}
      if(src.length)ctx.drawImage(im,src[0]*sx,src[1]*sy,src[2]*sx,src[3]*sy,x,y,w,h);
      else ctx.drawImage(im,x,y,w,h);
      if(flip)ctx.restore();
    },
    label(text,x,y,size,c,align=0,width=0,style=0){
      ctx.globalAlpha=1;
      const display=cabildo&&PF.arena.display_type(text,size,style);
      if(display)text=text.toUpperCase();
      ctx.font=display?size+'px CabildoPF':(style?'italic 900 ':'bold ')+size+'px '+(style?titleStack:fontStack);
      ctx.textBaseline=display?'alphabetic':'middle';ctx.textAlign=align<0?'left':align>0?'right':'center';
      ctx.lineJoin='round';ctx.fillStyle=c;
      const args=[String(text),x,y+size*(display ? 0.408 : 0.06),width||2000];
      if(style===2){ctx.strokeStyle='#0b0c21';ctx.lineWidth=Math.max(size*0.18,2.5);ctx.strokeText(...args)}
      ctx.fillText(...args);
    }
  };
  function reset(){
    Pace.disconnect_clock(g.metrics);
    keys.clear();latched.fill(0);
    for(let slot=0;slot<2;slot++)locks[slot]=lastButtons[slot];
    for(const id of held){try{canvas.releasePointerCapture(id)}catch{}}
    held.clear();T.reset(g.touch);A.cancel_drag(g);
    elapsed=0;last=0;
  }
  function interrupt(){
    if(started&&!promptDemo){A.interrupt(g);rooms?.service();gen=g.generation;draw()}
    reset();
    for(const voice of voices)voice.stop();
    voices.clear();
    if(ac?.state==='running')ac.suspend().catch(()=>{});
    for(const m of Object.values(audio))m.pause();
    playing='';musicUnlocked=false;scoreStamp=0;
  }
  function resize(){
    const w=frame.clientWidth,h=frame.clientHeight;
    if(!w||!h)return;
    const vertical=w<h && (mobile||w<550);
    if(vertical!==portrait){interrupt();portrait=vertical}
    document.querySelector('#turn').hidden=!vertical;
    showUpgrade();
    const style=typeof getComputedStyle==='function'?getComputedStyle(frame):{};
    const inset=side=>parseFloat(style['padding'+side])||0;
    const [x,y,scale]=A.fit(g,w,h,inset('Left'),inset('Top'),inset('Right'),inset('Bottom'));
    offset=g.border;logicalWidth=640+2*offset;logicalHeight=360+g.above+g.below;
    canvas.style.left=(x-offset*scale)+'px';canvas.style.top=(y-g.above*scale)+'px';
    canvas.style.width=(logicalWidth*scale)+'px';canvas.style.height=(logicalHeight*scale)+'px';
    quality=g.cfg.quality;
    ratio=Math.max(1,Math.min([1,2,3,4][quality],Math.ceil(scale*(devicePixelRatio||1))));
    canvas.width=logicalWidth*ratio;canvas.height=logicalHeight*ratio;
    ctx.imageSmoothingEnabled=false;
    ctx.setTransform(ratio,0,0,ratio,offset*ratio,g.above*ratio);
    reset();
    if(started)draw();
  }
  const upgrade=document.querySelector('#upgrade');
  let pendingWorker=null,acceptingUpdate=false;
  function showUpgrade(){
    if(upgrade)upgrade.hidden=!pendingWorker||g.screen!=='home'||portrait;
  }
  async function configureUpdates(){
    const sw=navigator.serviceWorker;
    if(!sw||location.protocol==='file:'||!upgrade)return;
    const registration=await sw.register('./sw.js',{updateViaCache:'none'});
    function checkWaiting(worker){
      if(!worker||!sw.controller)return;
      function inspect(){
        if(worker.state==='installed'){
          pendingWorker=worker;showUpgrade();
        }else if(pendingWorker===worker){
          pendingWorker=null;showUpgrade();
        }
      }
      worker.addEventListener('statechange',inspect);
      inspect();
    }
    sw.addEventListener('controllerchange',()=>{
      if(acceptingUpdate&&g.screen==='home')location.reload();
      else{pendingWorker=null;showUpgrade()}
    });
    registration.addEventListener('updatefound',()=>checkWaiting(registration.installing));
    checkWaiting(registration.waiting||registration.installing);
    document.querySelector('#refresh').addEventListener('click',()=>{
      if(pendingWorker&&g.screen==='home'){
        acceptingUpdate=true;
        pendingWorker.postMessage('install-at-menu');
      }
    });
    document.querySelector('#later').addEventListener('click',()=>{pendingWorker=null;showUpgrade()});
  }
  const boot=document.querySelector('#boot'),status=document.querySelector('#status');
  const navigable=new Set(['radio','events','fixture','select','stage','home','ready','blind','recognition','credits','voices','history','story','books','cover','chapter']);
  let entry='',tier=0,waiting=false,failed=false;
  const reading=()=>g.screen==='books'||g.screen==='cover'||g.screen==='chapter';
  let requestingCover=false;
  function canRead(){
    if(!reading()){
      if(textures.has('editions'))textures.drop('editions');
      g.covers=true;
      return true;
    }
    if(textures.has('editions')||!g.covers)return true;
    if(!requestingCover){
      requestingCover=true;
      textures.load(['editions'],quality).catch(()=>{g.covers=false}).finally(()=>{requestingCover=false});
    }
    return false;
  }
  // Resolve a scene transition before consuming a tick or an input. The
  // optional portrait and ability sheets are released together.
  const retained=new Set();
  let requestingArt=false,artKey='',previewInFlight='';
  function canIllustrate(){
    if(requestingArt)return false;
    const key=g.screen+'-'+(g.screen==='select'?g.focus+'-'+g.highlight:'')+'-'+g.generation+'-'+g.expanded+'-'+g.presidents+'-'+g.energy+'-'+g.region_page+'-'+g.book_id+'-'+g.stage+'-'+g.guide+'-'+g.listen_id+'-'+g.pick.join('-');
    if(artKey===key)return true;
    const needed=PF.screens.extra_art(g).filter(k=>extras.has(k));
    for(const key of retained)if(!needed.includes(key)){
      textures.drop(key);retained.delete(key);
    }
    for(const key of needed)retained.add(key);
    const missing=needed.filter(k=>!textures.has(k));
    if(!missing.length){artKey=key;return true}
    if(g.screen==='select'&&missing.length===1&&missing[0].startsWith('actor-')){
      if(!previewInFlight){
        const id=previewInFlight=missing[0];
        textures.load([id],quality).catch(()=>{if(retained.has(id))artKey=key}).finally(()=>{
          if(!retained.has(id))textures.drop(id);
          previewInFlight='';
        });
      }
      return true;
    }
    if(previewInFlight&&missing.includes(previewInFlight))return false;
    requestingArt=true;
    textures.load(missing,quality).catch(failBoot).finally(()=>{requestingArt=false});
    return false;
  }
  function canDraw(){
    return !failed&&canRead()&&canIllustrate()&&(tier===2||g.screen===entry||(tier===1&&navigable.has(g.screen)));
  }
  function loadingGate(){
    const block=!canDraw();
    if(block!==waiting){
      waiting=block;
      if(!failed)status.textContent=reading()?'Abriendo el libro…':'Preparando la plaza…';
      boot.hidden=!block;reset();
    }
    return block;
  }
  function draw(){
    if(loadingGate())return;
    if(canvas.dataset.screen!==g.screen||canvas.dataset.match!==[g.stage,...g.pick,g.mode].join("/")){
      canvas.dataset.match=[g.stage,...g.pick,g.mode].join("/");
      showUpgrade();
      canvas.dataset.screen=g.screen;
      if(g.screen==='fight'||g.screen==='ready'){
        const left=PF.actors.fighter(g,0).name,right=PF.actors.fighter(g,1).name;
        const intro=g.mode==='exhibition'?'Exhibición. Pulsa un botón de ataque para jugar o Escape para pausar.':g.screen==='ready'?'Pulsa Enter para combatir.':'Pulsa Escape para pausar.';
        canvas.setAttribute('aria-label',`Politifighter · ${left} contra ${right} en ${PF.arena.NAMES[g.stage]}. ${intro}`);
      }else{
        canvas.setAttribute('aria-label','Politifighter · '+g.screen+'. Usa flechas y Enter para elegir. Escape para volver o pausar.');
      }
    }
    ctx.globalAlpha=1;ctx.fillStyle='#0d1028';ctx.fillRect(-offset,-g.above,logicalWidth,logicalHeight);
    A.draw(v,g);
  }
  function wake(){
    if (!ac) {
      const Type=globalThis.AudioContext||globalThis.webkitAudioContext;
      if(Type)try{ac=new Type({latencyHint:'interactive'})}catch{}
    }
    if(ac?.state==='suspended')ac.resume().catch(()=>{});
    g.menu_music=true;
    musicUnlocked=true;
    syncMusic();
  }
  function syncMusic(){
    if(!musicUnlocked)return;
    const next=audio[A.track(g)],muted=A.quiet(g)||document.hidden||(portrait&&!rooms?.open());
    const now=performance.now(),step=Math.min(80,Math.max(0,now-scoreStamp))/220;
    scoreStamp=now;
    if(muted||!next){
      for(const m of Object.values(audio))if(!m.paused)m.pause();
      playing='';
      return;
    }
    const gain=g.cfg.music/100*(rooms?.open()?0.43:A.score_gain(g));
    if(playing!==next||next.paused){
      next.volume=Math.min(0.025,gain);
      playing=next;
      next.play().catch(()=>{if(playing===next){playing='';musicUnlocked=false}});
    }
    for(const m of Object.values(audio)){
      if(m===next)m.volume=Math.max(m.volume-step,Math.min(gain,m.volume+step));
      else if(!m.paused){
        m.volume=Math.max(0,m.volume-step);
        if(m.volume===0){m.pause();m.currentTime=0}
      }
    }
  }
  const sampleCache=new Map(),routes=new Map(),voices=new Set();
  let previewNode=null;
  function sound(name,speed,level,position=0){
    if(!ac||!bundle.effects[name])return;
    const gain=PF.cues.output_gain(name,level,g.cfg.sound);
    if(gain<=0)return;
    if(ac.state!=='running'){
      // A keyboard activation can arrive before resume() resolves.
      if(ac.state==='suspended'&&g.screen==='voices'&&g.listening&&name===g.db[g.listen_id].kit.voice){
        const active=g.listen_id;
        ac.resume().then(()=>{
          if(ac.state==='running'&&g.screen==='voices'&&g.listening&&g.listen_id===active)
            sound(name,speed,level,position);
        }).catch(()=>{});
      }
      return;
    }
    const idKey=name;
    if(!sampleCache.has(idKey)){
      const src=atob(bundle.effects[name]);
      const buffer=ac.createBuffer(1,src.length/2,22050);
      const channel=buffer.getChannelData(0);
      for(let n=0;n<channel.length;n++){
        const word=src.charCodeAt(2*n)|(src.charCodeAt(2*n+1)<<8);
        channel[n]=((word<<16)>>16)/32768;
      }
      sampleCache.set(idKey,buffer);
    }
    const node=ac.createBufferSource(),volume=ac.createGain();
    node.buffer=sampleCache.get(idKey);node.playbackRate.value=speed/100;
    if(!routes.has(position)){
      let output=ac.destination;
      if(typeof ac.createStereoPanner==='function'){
        const panner=ac.createStereoPanner();panner.pan.value=position/100;
        panner.connect(output);output=panner;
      }
      routes.set(position,output);
    }
    // Cap polyphony on mobile and unload temporary nodes when a voice ends.
    if(voices.size>=12){
      const old=voices.values().next().value;
      old.stop();voices.delete(old);
    }
    volume.gain.value=gain;
    node.connect(volume);volume.connect(routes.get(position));
    node.onended=()=>{voices.delete(node);node.disconnect();volume.disconnect()};
    if(g.screen==='voices'&&name===g.db[g.listen_id].kit.voice){
      if(previewNode)previewNode.stop();
      previewNode=node;
    }
    voices.add(node);node.start();
  }
  function service(){
    if(loadingGate())return;
    rooms?.service();
    if(gen!==g.generation){gen=g.generation;reset()}
    if(g.cfg.quality!==quality){
      resize();
      textures.quality(quality).catch(()=>A.note(g,'Se conservaron las texturas disponibles'));
    }
    if(previewNode&&(!g.listening||g.screen!=='voices')){previewNode.stop();previewNode=null}
    for(const [name,speed,level,pan] of g.sounds)sound(name,speed,level,pan);
    g.sounds.length=0;
    if(g.haptic){
      try {
        if(window.webkit?.messageHandlers?.pfHaptic)window.webkit.messageHandlers.pfHaptic.postMessage(g.haptic/100);
        else navigator.vibrate?.(Math.round(g.haptic/4));
      }catch{}
      g.haptic=0;
    }
    if(g.dirty && g.drag<0){
      g.dirty=false;
      try{localStorage.setItem(key,JSON.stringify(g.cfg))}catch{volatileStorage=true}
      if(volatileStorage)A.note(g,'Ajustes temporales en este dispositivo');
    }
    syncMusic();
  }
  const keyName=code=>code.replace(/^Key|^Digit|^Arrow/,'').replace('NumpadEnter','EnterPad').replace('Numpad','');
  function maskFor(list){
    let m=0;
    for(let i=0;i<A.BITS.length;i++)if(keys.has(list[i]))m|=A.BITS[i];
    return m;
  }
  function keyEvent(e){
    if(rooms?.open())return;
    const name=keyName(e.code);
    if(e.type==='keyup'){keys.delete(name);return}
    if(!started||waiting||portrait||e.altKey||e.metaKey||e.ctrlKey)return;
    if(e.repeat)return;
    e.preventDefault();
    if(promptDemo&&beginDemo())return;
    wake();
    if(name==='Escape'||(g.screen==='fight'&&name==='Enter'))A.back(g);
    else if(g.capture>=0){if(g.device<2)A.remap(g,name)}
    else if(g.screen==='fight'&&g.mode==='training'&&['F2','F3','F4','F6'].includes(name)){
      if(e.shiftKey&&(name==='F3'||name==='F4'))A.action(g,'rewind',name==='F4'?1:30);
      else A.action(g,{F2:'lab',F3:'speed',F4:'frame',F6:'position'}[name]);
    }else if(g.screen==='fight'){
      if(g.cfg.fps&&g.cfg.keys.some(row=>row.includes(name)))Pace.press(g,micros());
      keys.add(name);
      for(let i=0;i<2;i++)latched[i]|=maskFor(g.cfg.keys[i]);
    } else if(['Enter','EnterPad','Space'].includes(name))A.activate(g);
    else if(name==='Tab')A.navigate(g,e.shiftKey?-1:1);
    else if(['Left','Up','Right','Down'].includes(name))A.steer(g,{Up:12,Down:13,Left:14,Right:15}[name]);
    else if(name==='Backspace')A.back(g);
    service();draw();
  }
  function pointer(e){
    if(!started||waiting||portrait||rooms?.open())return;
    const rect=canvas.getBoundingClientRect();
    const x=(e.clientX-rect.left)*logicalWidth/rect.width-offset,y=(e.clientY-rect.top)*logicalHeight/rect.height-g.above;
    const id=e.pointerId;
    if(e.type==='pointermove'&&!held.has(id)){
      if(e.pointerType==='mouse'&&g.capture===-1){
        const idx=A.hit_index(g,x,y);
        canvas.style.cursor=g.screen==='fight'||idx>=0?'pointer':'default';
        if(idx>=0)g.focus=idx;
      }
      return;
    }
    const phase={pointerdown:1,pointermove:2,pointerup:0,pointercancel:3,lostpointercapture:3}[e.type];
    if(phase===1){
      if(e.button>0)return;
      if(promptDemo&&beginDemo())return;
      wake();canvas.focus({preventScroll:true});held.add(id);
      try{canvas.setPointerCapture(id)}catch{}
    }else if(!held.has(id))return;
    if(phase===0||phase===3)held.delete(id);
    if(e.cancelable)e.preventDefault();
    const was=g.touch.pressed;
    A.pointer(g,phase,id,x,y,e.pointerType!=='mouse');
    if(g.cfg.fps&&(g.touch.pressed&~was))Pace.press(g,micros());
    service();
    // Coalesce high-frequency motion events into the next display frame.
    if(phase!==2||g.screen!=='fight')draw();
  }
  function gamepadInput(){
    const out=[0,0];
    let available;
    try {available=Array.from(navigator.getGamepads?.()||[]).filter(Boolean);}
    catch {lastButtons.fill(0);locks.fill(0);return out}
    // A physical device keeps its edge history in menus as well as in a fight.
    // Only the target seat changes when a single mobile controller plays P2.
    const solo=available.length===1;
    const guest=solo&&g.mode==='local'&&g.screen==='fight'&&mobile&&g.cfg.pad.touch;
    const before=g.generation;
    for(let slot=0;slot<2;slot++){
      const pad=available[slot];
      if(!pad){lastButtons[slot]=0;locks[slot]=0;menuAxes[slot]=-1;continue}
      const [x=0,y=0]=pad.axes;
      const previous=menuAxes[slot];
      const stick=menuAxes[slot]=A.menu_stick(x,y,previous);
      const p=solo&&g.capture>=0&&g.device>=2?g.device-2:guest?1:slot;
      let buttons=0;
      for(let j=0;j<Math.min(31,pad.buttons.length);j++)if(pad.buttons[j].pressed)buttons|=1<<j;
      const edge=buttons&~lastButtons[slot];
      lastButtons[slot]=buttons;locks[slot]&=buttons;
      if(before!==g.generation||waiting)continue;
      if(promptDemo){if(edge)beginDemo();continue}
      if(edge)wake();
      if(edge&512)A.back(g);
      else if(g.capture>=0){
        if(g.device===2+p && edge)A.remap(g,31-Math.clz32(edge&-edge));
      }else if(g.screen!=='fight'){
        if(edge&(1<<0))A.activate(g);
        else if(edge&(1<<1))A.back(g);
        else if(edge&0xf000)A.steer(g,31-Math.clz32(edge&0xf000));
        else if(stick!==previous&&stick>=0)A.steer(g,stick);
      } else {
        const map=g.cfg.pads[p];
        const enabled=buttons&~locks[slot];
        if(g.cfg.fps&&(enabled&edge))Pace.press(g,micros());
        for(let i=0;i<map.length;i++){
          const bit=1<<map[i];
          if(enabled&bit)out[p]|=A.BITS[i];
          if(enabled&edge&bit)latched[p]|=A.BITS[i];
        }
        const dead=Math.max(0.15,g.cfg.pad.dead/100);
        if(Math.hypot(x,y)>dead){
          if(Math.abs(x)>=Math.abs(y)*.4142)out[p]|=x<0?1:2;
          if(Math.abs(y)>=Math.abs(x)*.4142)out[p]|=y<0?4:8;
        }
      }
    }
    return out;
  }
  function loop(now){
    if(document.hidden||portrait||rooms?.open()){last=0;syncMusic();requestAnimationFrame(loop);return}
    const pads=gamepadInput();
    if(loadingGate()||promptDemo){last=0;requestAnimationFrame(loop);return}
    const delta=last===0?0:Math.min(125,now-last);last=now;elapsed+=delta*A.cinema_rate(g);
    const a=maskFor(g.cfg.keys[0])|pads[0],b=maskFor(g.cfg.keys[1])|pads[1];
    let steps=0;
    while(elapsed>=1000/60 && steps<8){
      if(g.metrics.pending>=0)Pace.before_step(g,micros());
      A.tick(g,a|latched[0],b|latched[1]);latched.fill(0);
      elapsed-=1000/60;steps++;
    }
    if(now-fpsStart>=1000){g.frame_rate=Math.round(frames*1000/(now-fpsStart));frames=0;fpsStart=now}
    service();
    if(g.cfg.fps)Pace.frame(g,micros());
    draw();frames++;
    requestAnimationFrame(loop);
  }
  async function start(){
    resize();
    const testHost=['localhost','127.0.0.1'].includes(location.hostname)&&/^\?qa(?:&prueba=(?:combate|duelo))?$/.test(location.search);
    if(testHost||(location.protocol==='file:'&&window.webkit?.messageHandlers?.pfSmoke)){
      globalThis.pfInspect=()=>({screen:g.screen,mode:g.mode,track:A.track(g),music:!!playing&&!playing.paused,rate:A.cinema_rate(g),canLink:g.can_link,net:g.live?{seat:g.seat,tick:g.room.net.known.ticks,checked:g.room.checked,ready:g.room.ready,partner:g.room.partner,stalled:g.room.net.stalled}:null,art:textures.stats(),waiting,tier,expanded:g.expanded,presidents:g.presidents,region:g.region_page,stage:g.stage,guide:g.guide,metrics:g.report,trial:g.trial.task===undefined?null:{task:g.trial.task,directions:g.trial.directions,peak:g.trial.peak},focus:g.focus,pick:g.pick.slice(),tick:g.s.ticks,pressed:g.touch.pressed,held:g.s.fighters[0].pad.held,otherHeld:g.s.fighters[1].pad.held,hits:g.s.fighters.map(f=>f.hp),profile:g.cfg.pad.profile,lesson:g.lesson,demo:!!g.drill.demo,w:logicalWidth,h:logicalHeight,top:g.above,margin:g.margin});
    }
    const progress=document.querySelector('#progress');
    if(location.search==='?prueba=rostros')A.action(g,'test_art',Math.floor(Math.random()*24));
    if(location.search==='?prueba=combate'||testHost&&location.search==='?qa&prueba=combate')A.action(g,'test_body',Math.floor(Math.random()*2));
    if(location.search==='?prueba=duelo'||testHost&&location.search==='?qa&prueba=duelo')A.action(g,'test_duel',Math.floor(Math.random()*24));
    const studio=/^\?voces(?:=([a-z]+))?$/.exec(location.search);
    if(studio){
      const who=g.db.findIndex(entry=>entry.kit.id===studio[1]);
      if(who>=0&&!g.db[who].kit.voice){
        A.action(g,'help');g.guide=who;A.note(g,'Voz pendiente');
      }else{
        A.action(g,'voices');
        if(who>=0)g.listen_id=who;
      }
    }
    if(location.search==='?galeria')A.action(g,'help');
    if(['?presidentes','?sudamerica','?america','?energia'].includes(location.search)){
      A.action(g,'presidents');
      if(location.search==='?sudamerica')g.focus=4;
      if(location.search==='?energia')g.energy=true;
      if(location.search==='?america')A.action(g,'roster_page');
    }
    if(location.search==='?exhibicion')A.exhibit(g);
    const pair=/^\?(vs|practica|exhibicion)=([a-z]+)-([a-z]+)(?:-([a-z]+))?$/.exec(location.search);
    if(pair){
      const [left,right]=pair.slice(2,4).map(name=>g.db.findIndex(d=>d.kit.id===name));
      const plaza=PF.arena.STAGES.indexOf(pair[4]);
      if(left>=0&&right>=0&&(!pair[4]||plaza>=0)){
        if(pair[1]==='exhibicion')A.exhibit(g,left,right,plaza>=0?plaza:0);
        else A.matchup(g,left,pair[1]==='practica',plaza,right);
      }
    }
    if(location.search==='?copas')A.action(g,'events');
    const radio=/^\?musica(?:=([a-z]+))?$/.exec(location.search);
    if(radio){
      A.action(g,'radio');
      const index=PF.arena.MUSIC.indexOf(radio[1]);
      if(index>=0)g.track_id=index;
    }
    if(location.search==='?controles'){
      A.action(g,'settings');A.action(g,'section',1);A.action(g,'test_pad');
    }
    const story=/^\?historia(?:=([a-z0-9]+)(?:-([12]))?)?$/.exec(location.search);
    if(story){
      const hero=g.db.findIndex(d=>d.kit.id===story[1]);
      if(hero<0)A.action(g,'mode','campaign');
      else {
        A.action(g,'cover',hero);
        if(story[2])A.action(g,'read',Number(story[2])-1);
      }
    }
    const duel=/^\?(duelo|combate)=([a-z]+)(?:-([a-z]+))?$/.exec(location.search);
    if(duel){
      const lead=duel[2]==='quito'?0:duel[2]==='mayo'?1:g.db.findIndex(d=>d.kit.id===duel[2]);
      const stage=PF.arena.STAGES.indexOf(duel[3]||duel[2]);
      if(lead>=0&&(!duel[3]||stage>=0&&!PF.arena.STAGES.includes(duel[2]))){
        A.matchup(g,lead,duel[1]==='duelo',stage);
      }
    }
    const link=/^\?(ensayo|tecnicas|galeria)=([a-z]+)(?:-([1-8]))?$/.exec(location.search);
    if(link){
      const id=g.db.findIndex(d=>d.kit.id===link[2]);
      if(id>=0){
        A.action(g,'help');g.guide=id;
        if(link[1]==='ensayo'&&link[3]){
          const slot=Number(link[3])-1;
          if(slot>=PF.drill.THROW)g.guide_tab=1;
          A.action(g,'drill',slot);
        }
      }
    }
    entry=g.screen;
    // The title and matchup screens need the current stage and two stances.
    // Load portraits next so selecting fighters can overlap the final FX sheets.
    const title=entry==='home',preview=entry==='ready';
    const first=title||preview?[...(g.stage<PF.tour.FIRST?[PF.arena.STAGES[g.stage]]:[]),'plaza-life','broadcast',
      'actor-bucaram','actor-milei',...(title?['logo']:PF.actors.duel(g)?g.pick.filter(n=>n<4).map(n=>'duel-'+g.db[n].kit.id):[])]:reading()?[...g.db.slice(0,4).map(d=>d.kit.id),
      ...(entry==='books'?[]:['actor-bucaram','actor-milei','techniques','finales'])]:textures.keys;
    const optional=PF.screens.extra_art(g).filter(k=>extras.has(k));
    for(const k of optional)retained.add(k);
    const initial=[...new Set([...first,...optional])];
    progress.max=initial.length;
    const cover=reading()?textures.load(['editions'],quality).catch(()=>{g.covers=false}):null;
    await Promise.all([loadFont(),textures.load(initial,quality,progress),cover]);
    if(first===textures.keys)tier=2;
    for(const [k,url] of Object.entries(bundle.tracks)){
      if(typeof Audio==='undefined')continue;
      const track=new Audio(url);track.preload='none';track.loop=true;audio[k]=track;
    }
    for(const type of ['pointerdown','pointermove','pointerup','pointercancel','lostpointercapture'])
      canvas.addEventListener(type,pointer,{passive:false});
    canvas.addEventListener('contextmenu',e=>e.preventDefault());
    window.addEventListener('keydown',keyEvent);
    window.addEventListener('keyup',keyEvent);
    window.addEventListener('blur',interrupt);
    window.addEventListener('gamepaddisconnected',interrupt);
    window.addEventListener('pagehide',interrupt);
    document.addEventListener('visibilitychange',()=>{if(document.hidden)interrupt()});
    window.addEventListener('orientationchange',()=>{interrupt();resize()});
    window.addEventListener('resize',resize);
    new ResizeObserver(resize).observe(frame);
    boot.hidden=true;
    // A shared link can open before the browser allows Web Audio. Start the
    // voiced demonstration only after a gesture, without consuming the hit.
    if(listen&&g.mode==='drill'&&g.drill.slot===4&&g.db[g.guide].kit.voice&&g.cfg.voice){
      listen.textContent='OÍR «'+g.db[g.guide].kit.phrase.toUpperCase()+'»';
      promptDemo=true;listen.hidden=false;
      listen.addEventListener('click',beginDemo);
    }
    // Register the room with the first interactive frame, before loading fight effects.
    rooms=PFRooms(g,bundle,{wake,reset,blocked:()=>portrait,focus:()=>canvas.focus({preventScroll:true})});
    started=true;draw();requestAnimationFrame(loop);
    if(tier!==2){
      progress.max=textures.keys.length;
      const fighters=g.db.slice(0,4).flatMap(d=>[d.kit.id,'duel-'+d.kit.id]);
      const remaining=[...fighters,'actor-bucaram','actor-milei','logo',...PF.arena.STAGES.slice(0,2),'plaza-life','broadcast'].filter(key=>!textures.has(key));
      await textures.load(remaining,quality,progress);tier=1;
      await textures.load(textures.keys.filter(key=>!textures.has(key)),quality,progress);
      tier=2;
    }
    configureUpdates().catch(()=>{});
  }
  function failBoot(err){
    failed=true;loadingGate();boot.hidden=false;
    status.textContent='No se pudo abrir la plaza. Recarga el juego.';
    const retry=document.querySelector('#retry');
    if(retry){retry.hidden=false;retry.addEventListener('click',()=>location.reload())}
    console.error(err);
  }
  start().catch(failBoot);
})();
