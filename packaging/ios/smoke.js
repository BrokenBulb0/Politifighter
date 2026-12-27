// Included in the simulator target only. Use the installed WKWebView and actual
// layout, with scripted PointerEvents. This does not assert physical touch input.
(async()=>{
  const report=word=>window.webkit.messageHandlers.pfSmoke.postMessage(word);
  const delay=ms=>new Promise(r=>setTimeout(r,ms));
  const canvas=document.getElementById('game');
  async function expect(name,extra=()=>true){
    const end=performance.now()+18000;
    while(performance.now()<end){
      if(typeof pfInspect==='function'&&canvas.dataset.screen===name&&extra(pfInspect()))return;
      await delay(50);
    }
    throw Error('expected '+name+' from '+canvas.dataset.screen+' '+innerWidth+'x'+innerHeight+' '+document.getElementById('status').textContent);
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
    report('home');await delay(1200);
    tap(498,201);await expect('select');
    tap(300,100);await delay(80);tap(490,100);await expect('stage');
    tap(130,140);await expect('fight',s=>s.mode==='training'&&s.tick>100);
    const margin=pfInspect().margin;
    const bounds=canvas.getBoundingClientRect();
    if(bounds.left>1||bounds.top>1||bounds.right<innerWidth-1||bounds.bottom<innerHeight-1)throw Error('uncovered screen edge');
    point('pointerdown',4,119-margin,273);point('pointerdown',8,531+margin,252);
    await expect('fight',s=>s.pressed===66&&s.held===66);
    report('fight');await delay(950);
    point('pointercancel',4,0,0);point('pointerup',8,0,0);
    await expect('fight',s=>!s.held&&!s.pressed);
    tap(320,69);await expect('pause');
    const tick=pfInspect().tick;
    report('pause');await delay(1000);
    if(tick!==pfInspect().tick)throw Error('continued while paused');
    tap(310,118);await expect('fight',s=>s.tick>tick+6);
    report('ok');
  }catch(error){report('error '+String(error))}
})();
