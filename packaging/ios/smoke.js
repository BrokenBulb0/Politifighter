// Included in the simulator target only. Use the installed WKWebView and actual
// layout, with scripted PointerEvents. This does not assert physical touch input.
(async()=>{
  const report=word=>window.webkit.messageHandlers.pfSmoke.postMessage(word);
  report("webview");
  const delay=ms=>new Promise(r=>setTimeout(r,ms));
  const canvas=document.getElementById('game');
  async function expect(name,extra=()=>true){
    const end=performance.now()+(name==='home'?70000:45000);
    // Always sample once after a slow wake-up, even when the deadline passed
    // while WebKit was busy decoding or the simulator had no CPU time.
    for(;;){
      const data=typeof pfInspect==='function'?pfInspect():null;
      const visible=document.querySelector('#boot').hidden&&!data?.waiting;
      if(data&&visible&&canvas.dataset.screen===name&&extra(data))return;
      if(performance.now()>=end){
        const status={expected:name,current:canvas.dataset.screen,w:innerWidth,h:innerHeight,
          landscape:document.querySelector('#turn').hidden,visible,art:data?.art,tick:data?.tick,
          status:document.getElementById('status').textContent};
        throw Error(JSON.stringify(status));
      }
      await delay(75);
    }
  }
  async function snapshot(name){
    report('drawing '+name);
    await new Promise((resolve,reject)=>{
      const timer=setTimeout(()=>reject(Error('No animation frame for '+name)),40000);
      requestAnimationFrame(()=>requestAnimationFrame(()=>{clearTimeout(timer);resolve()}));
    });
    window.pfShotStatus='pending';
    report(name);
    const until=performance.now()+40000;
    while(window.pfShotStatus==='pending'&&performance.now()<until)await delay(75);
    if(window.pfShotStatus!==name)throw Error('Snapshot '+name+' '+window.pfShotStatus);
  }
  function point(type,id,x,y){
    const b=canvas.getBoundingClientRect(),{w,h,top}=pfInspect();
    canvas.dispatchEvent(new PointerEvent(type,{pointerType:'touch',pointerId:id,
      clientX:b.left+(x+(w-640)/2)*b.width/w,clientY:b.top+(y+top)*b.height/h,
      bubbles:true,cancelable:true}));
  }
  function tap(x,y){
    point('pointerdown',1,x,y);point('pointerup',1,x,y);
  }
  try{
    await expect('home',()=>innerWidth>innerHeight&&document.querySelector('#turn').hidden);
    await snapshot('home');
    tap(498,201);await expect('select');
    tap(300,100);await delay(80);tap(490,100);await expect('stage');
    tap(130,140);await expect('fight',s=>s.mode==='training'&&s.tick>100);
    const margin=pfInspect().margin;
    const bounds=canvas.getBoundingClientRect();
    if(bounds.left>1||bounds.top>1||bounds.right<innerWidth-1||bounds.bottom<innerHeight-1)throw Error('uncovered screen edge');
    point('pointerdown',4,119-margin,273);point('pointerdown',8,531+margin,252);
    await expect('fight',s=>s.pressed===66&&s.held===66);
    await snapshot('fight');
    point('pointercancel',4,0,0);point('pointerup',8,0,0);
    await expect('fight',s=>!s.held&&!s.pressed);
    tap(320,69);await expect('pause');
    const tick=pfInspect().tick;
    await snapshot('pause');await delay(100);
    if(tick!==pfInspect().tick)throw Error('continued while paused');
    tap(310,118);await expect('fight',s=>s.tick>tick+6);
    report('ok');
  }catch(error){report('error '+String(error))}
})();
