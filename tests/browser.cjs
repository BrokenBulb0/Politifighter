// Run against our own ephemeral loopback server, including a project Pages subpath.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const http=require('node:http');
const path=require('node:path');
const playwright=require('playwright-core');
const root=path.resolve(__dirname,'../builds/web');
const capture=path.resolve(__dirname,'../builds/browser');
fs.mkdirSync(capture,{recursive:true});
const mime={'.webp':'image/webp','.ttf':'font/ttf','.png':'image/png','.js':'text/javascript','.webmanifest':'application/manifest+json','.html':'text/html','.mp3':'audio/mpeg','.wav':'audio/wav'};
let updateSerial=0,artRequests=0,entryUnavailable=false;
const timings=[];
const server=http.createServer((req,res)=>{
  const url=new URL(req.url,'http://127.0.0.1');
  const prefix='/Politifighter/';
  if(entryUnavailable&&url.pathname===prefix+'jugar/'){
    res.writeHead(503,{'Cache-Control':'no-store'}).end();return;
  }
  const local=path.resolve(root,url.pathname.slice(prefix.length)+(url.pathname.endsWith('/')?'index.html':''));
  if (!url.pathname.startsWith(prefix)||!local.startsWith(root+path.sep)||!fs.existsSync(local)||!fs.statSync(local).isFile()){
    res.writeHead(404).end();return;
  }
  if(local.endsWith('.webp')||local.endsWith('/portrait.png'))artRequests++;
  res.writeHead(200,{'Content-Type':mime[path.extname(local)]||'application/octet-stream'});
  if(local.endsWith('/sw.js')&&updateSerial){
    res.end(fs.readFileSync(local,'utf8').replace(/(const current=base\+"[^"]+)/,'$1-v'+updateSerial));
  }else fs.createReadStream(local).pipe(res);
});
async function multiTouch(context,page,state){
  // Trusted touch streams go through Chromium's input stack, hit testing and capture.
  const cdp=await context.newCDPSession(page);
  const b=await page.locator('#game').boundingBox();
  const {w,h,top,margin}=await state();
  const bleed=(w-640)/2-margin;
  const contact=(id,x,y)=>({id,x:b.x+(x+(x<w/2?bleed:-bleed))*b.width/w,y:b.y+(y+top)*b.height/h,radiusX:6,radiusY:6,force:.55});
  const stick=contact(7,119,273),punch=contact(9,w-52,292),kick=contact(10,w-114,311);
  const push=(type,...touchPoints)=>cdp.send('Input.dispatchTouchEvent',{type,touchPoints});
  await page.evaluate(()=>{
    globalThis.pfTrusted=new Set();
    document.querySelector('#game').addEventListener('pointerdown',ev=>{
      if(ev.pointerType==='touch'&&ev.isTrusted)pfTrusted.add(ev.pointerId);
    });
  });
  await push('touchStart',stick);
  await push('touchStart',stick,punch);
  await page.waitForFunction(()=>pfInspect().pressed===18&&pfInspect().held===18);
  await push('touchStart',stick,punch,kick);
  await page.waitForFunction(()=>pfInspect().pressed===50);
  assert.equal(await page.evaluate(()=>pfTrusted.size),3);
  await push('touchMove',contact(7,86,312),punch,kick);
  await page.waitForFunction(()=>pfInspect().pressed===56);
  await push('touchCancel');
  await page.waitForFunction(()=>pfInspect().pressed===0&&pfInspect().held===0);
  await push('touchStart',contact(8,w-172,288));
  await page.waitForFunction(()=>pfInspect().pressed===128);
  await push('touchEnd');
  await page.waitForFunction(()=>pfInspect().pressed===0&&pfInspect().held===0);
  await cdp.detach();
}
async function calibration(context,page,state,wait,tap){
  await tap(483,279);await wait('settings');
  await tap(302,79);await tap(307,321);await wait('calibrate');
  const cdp=await context.newCDPSession(page),b=await page.locator('#game').boundingBox();
  const {w,h,top,margin}=await state();
  const at=(id,x,y)=>({id,x:b.x+(x+(w-640)/2)*b.width/w,y:b.y+(y+top)*b.height/h,radiusX:5,radiusY:5,force:.6});
  const send=(type,...touchPoints)=>cdp.send('Input.dispatchTouchEvent',{type,touchPoints});
  for(let i=0;i<8;i++){
    const angle=i*Math.PI/4;
    await send(i?'touchMove':'touchStart',at(11,86-margin+44*Math.cos(angle),273+44*Math.sin(angle)));
    await page.waitForFunction(n=>pfInspect().trial.directions===n,i+1,{timeout:3500});
  }
  await send('touchEnd');
  for(const [x,y] of [[588,292],[526,311],[531,252],[468,288],[592,226]])await tap(x+margin,y);
  assert.equal((await state()).trial.task,5);
  const a=at(2,588+margin,292),k=at(6,526+margin,311);
  await send('touchStart',a);await send('touchStart',a,k);
  await page.waitForFunction(()=>pfInspect().trial.task===6&&pfInspect().trial.peak===2);
  await send('touchEnd');await cdp.detach();
  await tap(320,69);await wait('pad_report');
  await tap(514,321);await wait('settings');
  await tap(524,321);await wait('home');
  console.log('PF_TOUCH_CHECK 8 directions, five buttons and trusted two-finger throw OK');
}
async function samplePacing(page,name,w,h){
  // This measures callbacks on a hosted runner, never a physical display.
  const metric=await page.evaluate(async()=>{
    const next=()=>new Promise(resolve=>requestAnimationFrame(resolve));
    const start=await next(),first=pfInspect().tick,intervals=[];
    let t=start;
    for(let n=0;n<45;n++){
      const now=await next();
      intervals.push(now-t);t=now;
    }
    intervals.sort((a,b)=>a-b);
    return {samples:intervals.length,ms:Math.round(t-start),steps:pfInspect().tick-first,
      medianMs:+intervals[22].toFixed(2),p95Ms:+intervals[42].toFixed(2)};
  });
  assert.ok(metric.steps>0&&metric.ms>0);
  timings.push({engine:name,width:w,height:h,...metric});
  console.log('PF_FRAME_TIMING',name,w,JSON.stringify(metric));
}
async function verify(name){
  const browser=await playwright[name].launch({
    headless:true,...(process.env.PF_BROWSER?{executablePath:process.env.PF_BROWSER}:{})
  });
  try{
    const errors=[];
    for(const [w,h] of [[844,390],[667,375],[1280,720]]){
      const phone=w!==1280;
      const context=await browser.newContext({viewport:{width:w,height:h},hasTouch:phone,deviceScaleFactor:1});
      const page=await context.newPage();
      page.on('pageerror',e=>errors.push(String(e)));
      await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/?qa');
      const state=()=>page.evaluate(()=>pfInspect());
      const wait=screen=>page.waitForFunction(v=>typeof pfInspect==='function'&&pfInspect().screen===v&&document.querySelector('#boot').hidden,screen,{timeout:15000});
      await wait('home');
      assert.ok(await page.evaluate(()=>Array.from(document.fonts).some(face=>face.family==='CabildoPF'&&face.status==='loaded')));
      const tap=async(x,y)=>{
        const b=await page.locator('#game').boundingBox();
        const {w:width,h:height,top}=await state();
        const xx=b.x+(x+(width-640)/2)*b.width/width,yy=b.y+(y+top)*b.height/height;
        if(phone)await page.touchscreen.tap(xx,yy);else await page.mouse.click(xx,yy);
      };
      if(name==='chromium'&&w===844)await calibration(context,page,state,wait,tap);
      if(w===1280){
        await tap(483,279);await wait('settings');
        await tap(512,81);await tap(226,221);await tap(539,322);await wait('home');
      }
      if(w===667){
        await tap(490,118);await wait('select');await tap(438,90);await wait('books');
        await page.waitForFunction(()=>pfInspect().tier===2);assert.equal((await state()).art.ready,30);
        await tap(438,90);await wait('cover');await tap(470,249);await wait('chapter');
        await tap(364,309);await wait('fight');
        assert.equal((await state()).mode,'campaign');assert.equal((await state()).art.ready,25);
        await page.keyboard.press('Escape');await wait('pause');
        await tap(308,241);await wait('home');
        await tap(410,242);await wait('guide');
        await tap(431,111);await wait('fight');
        await page.waitForFunction(()=>pfInspect().mode==='drill'&&!pfInspect().demo&&pfInspect().tick>3);
        assert.equal((await state()).pick[0],2,'Técnicas must keep the selected story lead');
        assert.equal(await page.evaluate(()=>JSON.parse(localStorage.getItem('politifighter.1')||'{}').drills?.[2]||0),0);
        await tap(531+(await state()).w/2-320,252);await wait('mastered');
        assert.deepEqual(await page.evaluate(()=>JSON.parse(localStorage.getItem('politifighter.1')).drills.slice(0,4)),[0,0,1,0]);
        await tap(389,302);await wait('guide');await tap(553,325);await wait('home');
        const qa='http://127.0.0.1:'+server.address().port+'/Politifighter/?qa';
        await page.goto(qa+'&prueba=duelo');await wait('blind');
        for(let i=0;i<4;i++){await tap(466,198);await tap(464,240)}
        await wait('recognition');await tap(544,312);await wait('home');
        const who=(await state()).guide;
        const foe=await page.evaluate(i=>PF_ASSETS.league.kits[i].foe??(i^1),who);
        await page.goto(qa+'&prueba=combate');await wait('blind');
        await tap(376,314);await tap(470,314);
        for(let i=0;i<2;i++){
          await wait('blind');await tap(456,193);await tap(475,192);
        }
        await wait('recognition');
        const results=await page.evaluate(()=>JSON.parse(localStorage.getItem('politifighter.1')).bodies);
        assert.deepEqual([results[who],results[foe]],[[1,1],[1,1]]);
        await tap(544,312);await wait('home');
      }
      if(phone){
        await tap(498,201);await wait('select');
        await tap(300,90);await tap(370,90);
        await wait('stage');await tap(130,140);
      }else{
        await page.keyboard.press('ArrowDown');await page.keyboard.press('ArrowDown');await page.keyboard.press('ArrowDown');
        await page.keyboard.press('Enter');await wait('select');
        await page.keyboard.press('Enter');await page.keyboard.press('Enter');await wait('stage');
        await page.keyboard.press('Enter');
      }
      await wait('fight');
      const active=await state();
      assert.equal(active.mode,'training');
      assert.equal(active.tier,2);assert.equal(active.art.ready,23);
      assert.ok(active.art.pixels>0&&active.art.pixels<=40011368);
      if(!phone)assert.equal(active.art.scaled,0);
      console.log('PF_ATLAS',name,w,JSON.stringify(active.art));
      await page.waitForFunction(()=>pfInspect().tick>99);
      if(phone){
        await page.evaluate(()=>{
          const cvs=document.querySelector('#game');
          const b=cvs.getBoundingClientRect(),{w,h,top,margin}=pfInspect();
          window.pfTap=(type,id,x,y)=>cvs.dispatchEvent(new PointerEvent(type,{pointerId:id,pointerType:'touch',clientX:b.x+(x+(w-640)/2)*b.width/w,clientY:b.y+(y+top)*b.height/h,bubbles:true}));
          const edge=margin;
          pfTap('pointerdown',101,123-edge,273);
          pfTap('pointerdown',102,588+edge,292);
        });
        assert.equal((await state()).pressed,18);
        await page.evaluate(()=>pfTap('pointercancel',102,0,0));
        assert.equal((await state()).pressed,2);
        await page.evaluate(()=>pfTap('pointerup',101,0,0));
        assert.equal((await state()).pressed,0);
      }else{
        await page.keyboard.down('d');await page.waitForFunction(()=>pfInspect().held===2);
        await page.keyboard.up('d');
      }
      await page.screenshot({path:path.join(capture,name+'-'+w+'.png')});
      if(phone&&name==='chromium')await multiTouch(context,page,state);
      if(w===844){
        // Emulate an asymmetric camera cutout and bottom gesture bar.
        const cover=await page.evaluate(()=>{
          document.querySelector('#field').style.padding='0 19px 20px 48px';
          dispatchEvent(new Event('resize'));
          const {w,h,top,margin}=pfInspect();
          const b=document.querySelector('#game').getBoundingClientRect(),scale=b.width/w;
          return [b.left,b.top,b.right,b.bottom,b.left+((w-640)/2-margin)*scale,
            b.left+((w+640)/2+margin)*scale,b.top+(top+360)*b.height/h];
        });
        assert.ok(cover[0]<=1&&cover[1]<=1&&cover[2]>=w-1&&cover[3]>=h-1);
        assert.ok(cover[4]>=47&&cover[5]<=w-18&&cover[6]<=h-19);
        if(name==='chromium')await multiTouch(context,page,state);
        await page.evaluate(()=>{
          document.querySelector('#field').style.padding='';
          dispatchEvent(new Event('resize'));
        });
      }
      await samplePacing(page,name,w,h);
      await page.evaluate(()=>window.dispatchEvent(new Event('blur')));await wait('pause');
      if(w===1280){
        const [frames,inputs]=(await state()).metrics;
        assert.ok(frames[0]>=40&&frames[2]>=frames[1]&&frames[5]>0);
        assert.ok(inputs[0]>=1&&inputs[2]>=0);
        console.log('PF_PLAYER_TIMING',name,JSON.stringify({frames,inputs}));
      }
      const t=(await state()).tick;
      await page.waitForTimeout(80);assert.equal((await state()).tick,t);
      await tap(308,118);await wait('fight');
      await page.evaluate(()=>window.dispatchEvent(new Event('gamepaddisconnected')));await wait('pause');
      await page.setViewportSize({width:390,height:844});await page.locator('#turn').waitFor({state:'visible'});
      await page.setViewportSize({width:w,height:h});await page.locator('#turn').waitFor({state:'hidden'});
      if(name==='chromium'&&w===844){
        await page.evaluate(()=>navigator.serviceWorker.ready.then(()=>true));
        const previousCount=artRequests;
        updateSerial++;
        await page.evaluate(async()=>{const reg=await navigator.serviceWorker.ready;await reg.update()});
        await page.waitForFunction(async()=>!!(await navigator.serviceWorker.ready).waiting);
        assert.equal(artRequests,previousCount,'unchanged art must not be downloaded again');
        assert.ok(await page.locator('#upgrade').isHidden(),'update must not overlay pause');
        await tap(310,326);await wait('home');
        await page.locator('#upgrade').waitFor({state:'visible'});
        await Promise.all([page.waitForEvent('load'),page.locator('#refresh').click()]);
        await wait('home');
        await context.setOffline(true);await page.reload();await wait('home');
        assert.ok(await page.evaluate(()=>Array.from(document.fonts).some(face=>face.family==='CabildoPF'&&face.status==='loaded')));
        // Some Chromium versions keep the worker online when its tab goes
        // offline. Reject this single navigation from the test origin too.
        entryUnavailable=true;
        try{await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/jugar/?duelo=bucaram-mayo')}
        finally{entryUnavailable=false}
        await page.waitForSelector('#game[data-screen="fight"]');
        assert.match(await page.locator('#game').getAttribute('aria-label'),/ABDALÁ BUCARAM contra JAVIER MILEI en PLAZA DE MAYO/);
        assert.equal(await page.evaluate(()=>document.querySelectorAll('script[src]').length),2);
        await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/?prueba=rostros');
        await page.waitForSelector('#game[data-screen="blind"]');
        assert.equal(await page.evaluate(()=>typeof pfInspect),'undefined');
        await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/?ensayo=bucaram-5');
        await page.locator('#listen').waitFor({state:'visible'});
        await page.evaluate(()=>{
          const proto=AudioBufferSourceNode.prototype,original=proto.start;
          window.heard=[];
          proto.start=function(...args){
            if(this.buffer?.length===31091)window.heard.push([this.buffer.sampleRate,this.playbackRate.value]);
            return original.apply(this,args);
          };
        });
        await page.locator('#listen').tap();
        await page.locator('#listen').waitFor({state:'hidden'});
        await page.waitForFunction(()=>window.heard.length>0);
        assert.deepEqual(await page.evaluate(()=>window.heard),[[22050,1]]);
        await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/?voces=milei');
        await page.waitForSelector('#game[data-screen="voices"]');
        await page.screenshot({path:path.join(capture,'archivo-sonoro.png')});
        await page.keyboard.press('Enter');
        await page.keyboard.press('Escape');
        await page.waitForSelector('#game[data-screen="home"]');
        for(const [query,screen] of [['?musica=villera','radio'],['?musica=ipanema','radio'],['?copas','events'],['?prueba=combate','blind'],['?sudamerica','select'],['?galeria=chavez','guide'],['?voces=maduro','voices'],['?tecnicas=venetiaan','guide'],['?ensayo=petro-5','fight'],['?combate=mujica','ready'],['?historia','select'],['?historia=moreno','cover'],['?historia=chavez','cover'],['?prueba=duelo','blind'],['?galeria=moreno','guide'],['?tecnicas=milei','guide'],['?ensayo=correa-5','fight'],['?ensayo=bucaram-6','fight'],['?ensayo=milei-7','fight'],['?ensayo=moreno-8','fight'],['?duelo=quito','fight'],['?duelo=mayo','fight'],['?combate=quito','ready'],['?combate=mayo','ready'],['?combate=milei','ready'],['?combate=moreno','ready'],['?combate=demo','home'],['?controles','calibrate'],['?ensayo=nobody-0','home']]){
          await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/'+query);
          await page.waitForSelector('#game[data-screen="'+screen+'"]');
          if(screen==='ready'){
            await page.keyboard.press('Enter');
            await page.waitForSelector('#game[data-screen="fight"]');
          }
        }
      }
      const base='http://127.0.0.1:'+server.address().port+'/Politifighter/';
      if(w===1280){
        for(const [query,match] of [
          ['duelo=bucaram-mayo',/ABDALÁ BUCARAM contra JAVIER MILEI en PLAZA DE MAYO/],
          ['duelo=milei-quito',/JAVIER MILEI contra ABDALÁ BUCARAM en PLAZA GRANDE/],
          ['duelo=mayo',/JAVIER MILEI contra ABDALÁ BUCARAM en PLAZA DE MAYO/],
          ['practica=correa-moreno-quito',/RAFAEL CORREA contra LENÍN MORENO en PLAZA GRANDE/],
          ['practica=lula-bolsonaro-brasilia',/LUIZ INÁCIO LULA DA SILVA contra JAIR BOLSONARO en CONGRESO NACIONAL/],
          ['practica=bucaram-correa-guayaquil',/MALECÓN/],
          ['practica=milei-peron-obelisco',/OBELISCO/],
          ['practica=garcia-fujimori-lima',/PLAZA MAYOR/],
          ['practica=lula-bolsonaro-mayo',/LUIZ INÁCIO LULA DA SILVA contra JAIR BOLSONARO en PLAZA DE MAYO/]
        ]){
          await page.goto(base+'jugar/?'+query);
          await page.waitForSelector('#game[data-screen="fight"]');
          assert.match(await page.locator('#game').getAttribute('aria-label'),match);
          assert.equal(await page.evaluate(()=>document.querySelectorAll('script[src]').length),0);
        }
        await page.goto(base+'jugar/?combate=bucaram-mayo');
        await page.waitForSelector('#game[data-screen="ready"]');
        assert.match(await page.locator('#game').getAttribute('aria-label'),/ABDALÁ BUCARAM contra JAVIER MILEI en PLAZA DE MAYO/);
        assert.deepEqual(await page.evaluate(()=>Object.keys(PF_ASSETS.images).filter(k=>k.startsWith('actor-')).sort()),
          await page.evaluate(()=>PF_ASSETS.league.kits.map(k=>'actor-'+k.id).sort()));
        await page.keyboard.press('Enter');
        await page.waitForSelector('#game[data-screen="fight"]');
      }
      if(w===667){
        await page.goto(base+'?qa');await wait('home');
        await tap(498,201);await wait('select');
        await page.waitForFunction(()=>pfInspect().expanded&&pfInspect().art.ready===35&&!pfInspect().waiting);
        // Lula and Maduro occupy different sheets. Neither should keep the
        // twelve menu sheets resident through the fight.
        await tap(438,144);
        await page.waitForFunction(()=>pfInspect().pick[0]===7);
        await page.screenshot({path:path.join(capture,name+'-region.png')});
        await tap(582,314);await wait('stage');
        assert.deepEqual((await state()).pick,[7,24]);
        await tap(128,160);await wait('fight');
        await page.waitForFunction(()=>pfInspect().tick>100);
        assert.equal((await state()).art.ready,29);
        assert.match(await page.locator('#game').getAttribute('aria-label'),/LUIZ INÁCIO LULA DA SILVA contra NICOLÁS MADURO/);
        await page.screenshot({path:path.join(capture,name+'-presidentes.png')});
        await tap(320,69);await wait('pause');await tap(310,326);await wait('home');
        assert.equal((await state()).art.ready,23);
      }
      if(w===1280||w===844){
        await page.goto(base+'referencias/#ecu-1');
        await page.waitForFunction(()=>document.querySelector('#person')?.textContent==='Abdalá Bucaram');
        assert.equal(await page.locator('#list a').count(),71);
        assert.equal(await page.locator('#country option').count(),36);
        assert.equal(await page.locator('#gallery a').count(),5);
        await page.waitForFunction(()=>document.querySelector('#portrait').getContext('2d').getImageData(200,200,1,1).data[3]>0);
        if(w===1280)await page.screenshot({path:path.join(capture,name+'-archivo.png')});
        await page.locator('#query').fill('vazquez');
        assert.equal(await page.locator('#person').textContent(),'Tabaré Vázquez');
        await page.locator('#query').fill('');
        await page.locator('#country').selectOption({label:'Ecuador'});
        assert.equal(await page.locator('#list a').count(),3);
        await page.locator('#next').click();
        assert.equal(await page.locator('#person').textContent(),'Rafael Correa');
        await page.keyboard.press('ArrowRight');
        assert.equal(await page.locator('#person').textContent(),'Lenín Moreno');
        await page.locator('#query').fill('guatemala');
        assert.ok(await page.locator('#empty').isVisible());
        await page.locator('#reset').click();
        assert.equal(await page.locator('#list a').count(),71);
        await page.setViewportSize({width:375,height:667});
        assert.ok(await page.evaluate(()=>document.body.scrollWidth<=innerWidth+1));
      }
      await context.close();
      console.log(name,w,h,'OK');
    }
    await require('./browser_rooms.cjs')(browser,'http://127.0.0.1:'+server.address().port+'/Politifighter/',capture,name);
    // Chromium navigates to file:. The Linux WebKit runner refuses that
    // navigation, so load the identical document from disk into about:blank.
    // Both engines must reach selection without any network requests.
    const standalone=await browser.newContext({viewport:{width:960,height:540},offline:true,serviceWorkers:'block'});
    await standalone.route(/^https?:/,route=>route.abort('internetdisconnected'));
    const tab=await standalone.newPage();
    tab.on('pageerror',e=>errors.push(String(e)));
    tab.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('External request from offline build')});
    const url=require('node:url').pathToFileURL(path.resolve(root,'../Politifighter.html'));
    const navigation={timeout:45000,waitUntil:'domcontentloaded'};
    if(name==='webkit')await tab.setContent(fs.readFileSync(url,'utf8'),navigation);
    else await tab.goto(url.href,navigation);
    await tab.waitForSelector('#game[data-screen="home"]');
    assert.ok(await tab.evaluate(()=>Array.from(document.fonts).some(f=>f.family==='CabildoPF'&&f.status==='loaded')));
    await tab.keyboard.press('Enter');
    await tab.waitForSelector('#game[data-screen="select"]');
    await standalone.close();
    console.log(name,'standalone HTML without network OK');
    assert.deepEqual(errors,[]);
  }finally{await browser.close()}
}
server.listen(0,'127.0.0.1',async()=>{
  try{for(const browser of (process.env.PF_ENGINES||'chromium,webkit').split(','))await verify(browser)}
  catch(err){console.error(err);process.exitCode=1}
  finally{fs.writeFileSync(path.join(capture,'timing.json'),JSON.stringify(timings,null,2)+'\n');server.close()}
});
server.on('error',e=>{console.error(e.message);process.exitCode=1});
