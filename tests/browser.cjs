// Run against our own ephemeral loopback server, including a project Pages subpath.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const http=require('node:http');
const path=require('node:path');
const playwright=require('playwright-core');
const root=path.resolve(__dirname,'../builds/web');
const capture=path.resolve(__dirname,'../builds/browser');
fs.mkdirSync(capture,{recursive:true});
const mime={'.ttf':'font/ttf','.png':'image/png','.js':'text/javascript','.webmanifest':'application/manifest+json','.html':'text/html','.mp3':'audio/mpeg','.wav':'audio/wav'};
let updateSerial=0;
const server=http.createServer((req,res)=>{
  const url=new URL(req.url,'http://127.0.0.1');
  const prefix='/Politifighter/';
  const local=path.resolve(root,url.pathname.slice(prefix.length)||'index.html');
  if (!url.pathname.startsWith(prefix)||!local.startsWith(root+path.sep)||!fs.existsSync(local)||!fs.statSync(local).isFile()){
    res.writeHead(404).end();return;
  }
  res.writeHead(200,{'Content-Type':mime[path.extname(local)]||'application/octet-stream'});
  if(local.endsWith('/sw.js')&&updateSerial){
    res.end(fs.readFileSync(local,'utf8').replace(/(const current=base\+"[^"]+)/,'$1-v'+updateSerial));
  }else fs.createReadStream(local).pipe(res);
});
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
        const width=(await state()).w;
        const xx=b.x+(x+(width-640)/2)*b.width/width,yy=b.y+y*b.height/360;
        if(phone)await page.touchscreen.tap(xx,yy);else await page.mouse.click(xx,yy);
      };
      if(w===667){
        await tap(476,319);await wait('gallery');
        await tap(324,320);await tap(422,320);await wait('blind');
        for(let i=0;i<4;i++){await tap(466,198);await tap(464,240)}
        await wait('recognition');await tap(544,312);await wait('gallery');
        await tap(557,321);await wait('home');
      }
      if(phone){
        await tap(498,201);await wait('select');
        await tap(300,100);await tap(490,100);
        await wait('stage');await tap(130,140);
      }else{
        await page.keyboard.press('ArrowDown');await page.keyboard.press('ArrowDown');await page.keyboard.press('ArrowDown');
        for(let n=0;n<4;n++)await page.keyboard.press('Enter');
      }
      await wait('fight');
      assert.equal((await state()).mode,'training');
      await page.waitForFunction(()=>pfInspect().tick>99);
      if(phone){
        await page.evaluate(()=>{
          const cvs=document.querySelector('#game');
          const b=cvs.getBoundingClientRect(),w=pfInspect().w;
          window.pfTap=(type,id,x,y)=>cvs.dispatchEvent(new PointerEvent(type,{pointerId:id,pointerType:'touch',clientX:b.x+(x+(w-640)/2)*b.width/w,clientY:b.y+y*b.height/360,bubbles:true}));
          const edge=(w-640)/2;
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
      await page.evaluate(()=>window.dispatchEvent(new Event('blur')));await wait('pause');
      const t=(await state()).tick;
      await page.waitForTimeout(80);assert.equal((await state()).tick,t);
      await tap(308,118);await wait('fight');
      await page.evaluate(()=>window.dispatchEvent(new Event('gamepaddisconnected')));await wait('pause');
      await page.setViewportSize({width:390,height:844});await page.locator('#turn').waitFor({state:'visible'});
      await page.setViewportSize({width:w,height:h});await page.locator('#turn').waitFor({state:'hidden'});
      if(name==='chromium'&&w===844){
        await page.evaluate(()=>navigator.serviceWorker.ready.then(()=>true));
        updateSerial++;
        await page.evaluate(async()=>{const reg=await navigator.serviceWorker.ready;await reg.update()});
        await page.waitForFunction(async()=>!!(await navigator.serviceWorker.ready).waiting);
        assert.ok(await page.locator('#upgrade').isHidden(),'update must not overlay pause');
        await tap(310,326);await wait('home');
        await page.locator('#upgrade').waitFor({state:'visible'});
        await Promise.all([page.waitForEvent('load'),page.locator('#refresh').click()]);
        await wait('home');
        await context.setOffline(true);await page.reload();await wait('home');
        assert.ok(await page.evaluate(()=>Array.from(document.fonts).some(face=>face.family==='CabildoPF'&&face.status==='loaded')));
        await page.goto('http://127.0.0.1:'+server.address().port+'/Politifighter/?prueba=rostros');
        await page.waitForSelector('#game[data-screen="blind"]');
        assert.equal(await page.evaluate(()=>typeof pfInspect),'undefined');
      }
      await context.close();
      console.log(name,w,h,'OK');
    }
    assert.deepEqual(errors,[]);
  }finally{await browser.close()}
}
server.listen(0,'127.0.0.1',async()=>{
  try{for(const browser of (process.env.PF_ENGINES||'chromium,webkit').split(','))await verify(browser)}
  catch(err){console.error(err);process.exitCode=1}
  finally{server.close()}
});
server.on('error',e=>{console.error(e.message);process.exitCode=1});
