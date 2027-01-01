'use strict';
const path=require('node:path');
const assert=require('node:assert/strict');

// Capture only the lobby and ready screen. Never print, screenshot or upload
// the transient connection descriptions, even when a connection times out.
module.exports=async function testRooms(browser,base,capture,name){
  const pages=[],errors=[];
  const origin='https://brokenbulb0.github.io';
  const api='https://politifighter-salas.bloomingcurio3.chatgpt.site/api/room';
  const live=name==='chromium'&&process.env.PF_LOCAL_ROOMS!=='1';
  const fixture=live?null:await require('./room_fixture.cjs')();
  let successful=0;
  const gameURL=live?origin+'/Politifighter/':base;
  const wait=(p,fn)=>p.waitForFunction(fn,null,{timeout:30000});
  const game=(p,screen)=>p.locator('#game[data-screen="'+screen+'"]').waitFor({timeout:15000});
  async function page(width,height){
    const ctx=await browser.newContext({viewport:{width,height},hasTouch:true,serviceWorkers:'block'});
    // Serve the exact build under the Pages origin for real CORS. The only
    // instrumentation is enabling our localhost read-only inspection hook.
    if(live){
      await ctx.route(gameURL+'**',async route=>{
        const file=route.request().url().slice(gameURL.length);
        const response=await ctx.request.get(base+file);
        if(file==='runtime.js'){
          const body=(await response.text()).replace("['localhost','127.0.0.1'].includes(location.hostname)","true");
          await route.fulfill({response,body});
        }else await route.fulfill({response});
      });
    }else{
      await ctx.route(api,async route=>{
        const req=route.request();
        const response=await fixture.fetch(api,{method:'POST',body:req.postData()});
        await route.fulfill({status:response.status,headers:{'Access-Control-Allow-Origin':new URL(base).origin,'Content-Type':'application/json'},body:await response.text()});
      });
      await ctx.addInitScript(()=>Object.defineProperty(window,'RTCPeerConnection',{value:undefined}));
    }
    await ctx.addInitScript(()=>Object.defineProperty(navigator,'share',{value:async data=>{window.shared=data.url}}));
    const p=await ctx.newPage();
    p.on('response',r=>{
      if(r.url()===api){
        if(r.ok())successful++;
        else console.log('PF_ROOMS status',r.status());
      }
    });
    p.on('requestfailed',r=>{if(r.url()===api)console.log('PF_ROOMS transport',r.failure()?.errorText?.slice(0,65))});
    p.on('pageerror',e=>errors.push(e.name));
    p.setDefaultTimeout(18000);
    pages.push(p);
    return p;
  }
  async function press(p,x,y){
    const b=await p.locator('#game').boundingBox();
    const [w,h,top]=await p.evaluate(()=>[pfInspect().w,pfInspect().h,pfInspect().top]);
    await p.touchscreen.tap(b.x+(x+(w-640)/2)*b.width/w,b.y+(y+top)*b.height/h);
  }
  const [host,guest]=[await page(844,390),await page(667,375)];
  try{
    await host.goto(gameURL+'?qa');
    await wait(host,()=>typeof pfInspect==='function'&&pfInspect().canLink);
    await press(host,174,169);
    await host.locator('#enterRoom').waitFor();
    assert.equal(await host.locator('#myFighter option').count(),25);
    assert.equal(await host.locator('#roomTitle').innerText().then(t=>t.toLowerCase()),'invitar a un amigo');
    await host.locator('#myFighter').selectOption('24');
    assert.match(await host.locator('#pickName').innerText(),/maduro/i);
    await wait(host,()=>document.querySelector('#pickFace').naturalWidth>0);
    await host.locator('#myFighter').selectOption('2');
    assert.equal(await host.locator('#myPlace option').count(),70);
    await host.locator('#myPlace').selectOption('23');
    assert.equal(await host.locator('#answerIn,#offerIn,#pasteReply').count(),0);
    await host.screenshot({path:path.join(capture,name+'-lobby.png')});
    await host.locator('#enterRoom').click();
    await host.locator('#shareLink').click();
    const url=await host.evaluate(()=>window.shared);
    assert.ok(url.startsWith(gameURL+'jugar/?sala#duelo='));
    // Open the same invitation with localhost inspection enabled. J2 starts
    // vertically in a chat browser. No manual exchange or shared storage.
    await guest.setViewportSize({width:375,height:667});
    await guest.goto(gameURL+'?qa'+new URL(url).hash);
    await guest.locator('#enterRoom').waitFor();
    assert.ok(await guest.evaluate(()=>location.hash===''));
    assert.equal(await guest.locator('#enterRoom').innerText(),'Unirme');
    await guest.locator('#myFighter').selectOption('3');
    await guest.locator('#enterRoom').click();
    await Promise.all(pages.map(p=>p.locator('#readyToFight').waitFor({timeout:30000})));
    await guest.setViewportSize({width:667,height:375});
    await guest.locator('#turn').waitFor({state:'hidden'});
    for(const p of pages){
      assert.ok(await p.evaluate(()=>Array.from(document.querySelectorAll('#room input[type=text]')).every(el=>!el.value)));
      await wait(p,()=>Array.from(document.querySelectorAll('#confirmedRoom img')).every(i=>i.naturalWidth>0));
      assert.match(await p.locator('#leftName').innerText(),/correa/i);
      assert.match(await p.locator('#rightName').innerText(),/moreno/i);
      assert.match(await p.locator('#leftPowers').innerText(),/influjo/i);
      assert.match(await p.locator('#rightPowers').innerText(),/protocolo/i);
      assert.ok(await p.locator('#room').evaluate(el=>el.scrollWidth<=el.clientWidth+1));
    }
    await guest.screenshot({path:path.join(capture,name+'-room.png')});
    await host.locator('#readyToFight').click();
    assert.equal(await host.evaluate(()=>pfInspect().net),null);
    await guest.locator('#readyToFight').click();
    await Promise.all(pages.map(p=>wait(p,()=>pfInspect().net?.checked>=120)));
    for(const [seat,p] of pages.entries()){
      const snapshot=await p.evaluate(()=>pfInspect());
      assert.equal(snapshot.mode,'online');assert.deepEqual(snapshot.pick,[2,3]);
      assert.equal(snapshot.net.seat,seat);assert.equal(snapshot.track,'kawina');
    }
    await guest.keyboard.down('a');
    await wait(host,()=>pfInspect().otherHeld===1);
    await guest.keyboard.up('a');
    await wait(host,()=>pfInspect().otherHeld===0);
    await press(guest,320,68);
    await Promise.all(pages.map(p=>game(p,'pause')));
    await press(host,320,165);
    await wait(guest,()=>pfInspect().net.partner);
    assert.equal(await host.evaluate(()=>pfInspect().screen),'pause');
    await press(guest,320,165);
    await Promise.all(pages.map(p=>game(p,'fight')));
    await Promise.all(pages.map(p=>wait(p,()=>pfInspect().net?.checked>=240)));
    await host.keyboard.press('Escape');
    await Promise.all(pages.map(p=>game(p,'pause')));
    await press(host,320,225);
    await game(host,'home');
    await guest.locator('#room').waitFor();
    assert.ok(await guest.evaluate(()=>!pfInspect().net&&pfInspect().screen==='home'));
    assert.deepEqual(errors,[]);
    assert.ok(successful>=4);console.log('PF_ROOMS',name,live?'hosted service':'SQLite, WebRTC disabled',successful,'responses, one link, both ready, J2 controls, resume, 240 steps, leave OK');
  }catch(e){
    for(const p of pages){
      console.log('PF_ROOMS',await p.evaluate(()=>({
        status:document.querySelector('#roomState')?.textContent.slice(0,140),
        screen:document.querySelector('#game')?.dataset.screen,
        state:globalThis.pfInspect?.().net
      })).catch(()=>({})));
    }
    // Avoid logging Playwright traces containing an entered ticket.
    throw new Error('Room smoke '+e.name+' '+(e.stack.match(/browser_rooms\.cjs:\d+/)?.[0]||'')+' '+errors.join(','));
  }finally{
    for(const p of pages)await p.context().close();
    fixture?.sql.close();
  }
};
