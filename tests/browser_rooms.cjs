'use strict';
const path=require('node:path');
const assert=require('node:assert/strict');

// Capture only the lobby and ready screen. Never print, screenshot or upload
// the transient connection descriptions, even when a connection times out.
module.exports=async function testRooms(browser,base,capture){
  const pages=[],errors=[];
  const wait=(p,fn)=>p.waitForFunction(fn,null,{timeout:30000});
  const game=(p,screen)=>p.locator('#game[data-screen="'+screen+'"]').waitFor({timeout:15000});
  async function page(width,height){
    const ctx=await browser.newContext({viewport:{width,height},hasTouch:true,serviceWorkers:'block'});
    const p=await ctx.newPage();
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
    await host.goto(base+'?qa');
    await wait(host,()=>typeof pfInspect==='function'&&pfInspect().canLink);
    await press(host,174,169);
    await host.locator('#makeCode').waitFor();
    assert.equal(await host.locator('#myFighter option').count(),25);
    assert.equal(await host.locator('#roomTitle').innerText().then(t=>t.toLowerCase()),'invitar a un amigo');
    await host.locator('#myFighter').selectOption('24');
    assert.match(await host.locator('#pickName').innerText(),/maduro/i);
    await wait(host,()=>document.querySelector('#pickFace').naturalWidth>0);
    await host.locator('#myFighter').selectOption('2');
    await host.locator('#myPlace').selectOption('2');
    assert.ok(await host.locator('#useStun').evaluate(e=>!e.checked));
    await host.screenshot({path:path.join(capture,'chromium-lobby.png')});
    await host.locator('#makeCode').click();
    await host.locator('#shareOut').waitFor();
    const url=await host.locator('#shareOut').inputValue();
    assert.ok(url.startsWith(base+'?sala#sala=PF1.'));
    // The only difference from opening the link directly is that localhost
    // ?qa allows inspection of simulation progress, also after removing the hash.
    await guest.goto(base+'?qa'+new URL(url).hash);
    await guest.locator('#offerIn').waitFor();
    assert.ok(await guest.evaluate(()=>location.hash===''&&document.querySelector('#offerIn').value.startsWith('PF1.')));
    await guest.locator('#myFighter').selectOption('3');
    await guest.locator('#makeCode').click();
    await guest.locator('#shareOut').waitFor();
    const reply=await guest.locator('#shareOut').inputValue();
    assert.ok(reply.startsWith('PF1.'));
    await host.locator('#answerIn').fill(reply);
    await host.locator('#connectGuest').click();
    await Promise.all(pages.map(p=>p.locator('#readyToFight').waitFor({timeout:35000})));
    for(const p of pages){
      assert.ok(await p.evaluate(()=>Array.from(document.querySelectorAll('#room input[type=text]')).every(el=>!el.value)));
      await wait(p,()=>Array.from(document.querySelectorAll('#confirmedRoom img')).every(i=>i.naturalWidth>0));
      assert.match(await p.locator('#leftName').innerText(),/correa/i);
      assert.match(await p.locator('#rightName').innerText(),/moreno/i);
      assert.match(await p.locator('#leftPowers').innerText(),/influjo/i);
      assert.match(await p.locator('#rightPowers').innerText(),/protocolo/i);
      assert.ok(await p.locator('#room').evaluate(el=>el.scrollWidth<=el.clientWidth+1));
    }
    await guest.screenshot({path:path.join(capture,'chromium-room.png')});
    await host.locator('#readyToFight').click();
    assert.equal(await host.evaluate(()=>pfInspect().net),null);
    await guest.locator('#readyToFight').click();
    await Promise.all(pages.map(p=>wait(p,()=>pfInspect().net?.checked>=120)));
    for(const [seat,p] of pages.entries()){
      const snapshot=await p.evaluate(()=>pfInspect());
      assert.equal(snapshot.mode,'online');assert.deepEqual(snapshot.pick,[2,3]);
      assert.equal(snapshot.net.seat,seat);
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
    console.log('PF_WEBRTC Chromium two contexts, local invite, input J2, two-party resume, 240 confirmed steps and clean leave OK');
  }catch(e){
    for(const p of pages){
      console.log('PF_WEBRTC',await p.evaluate(()=>({
        status:document.querySelector('#roomState')?.textContent.slice(0,140),
        screen:document.querySelector('#game')?.dataset.screen,
        state:globalThis.pfInspect?.().net
      })).catch(()=>({})));
    }
    // Avoid logging Playwright traces containing an entered ticket.
    throw new Error('WebRTC smoke '+e.name+' '+(e.stack.match(/browser_rooms\.cjs:\d+/)?.[0]||'')+' '+errors.join(','));
  }finally{
    for(const p of pages)await p.context().close();
  }
};
