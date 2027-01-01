// Exercises the browser adapter without substituting this check for a real browser test.
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const bundle=fs.readFileSync('builds/web/bundle.js','utf8');
const runtime=fs.readFileSync('builds/web/runtime.js','utf8');

const flush=()=>new Promise(resolve=>setImmediate(resolve));
async function shell(w,h,mobile=true,saved={},insets={},resources={},onImage=null){
  const target=()=>({
    listeners:{},style:{},dataset:{},hidden:false,
    setAttribute(k,v){this[k]=v},
    addEventListener(type,fn){(this.listeners[type]??=[]).push(fn)},
    emit(type,params={}){for(const fn of this.listeners[type]??[])fn({type,cancelable:true,preventDefault(){},...params})},
  });
  const controls=[];
  const canvas=Object.assign(target(),{
    getContext(){return new Proxy({},{get:(o,key)=>o[key]||((...args)=>{
      if(key==='drawImage'){
        for(const num of args.slice(1))assert.ok(Number.isFinite(num));
        if(onImage)onImage(...args);
      }
      if(key==='fillText'&&controls.length<200)controls.push(args[0]);
    })})},
    getBoundingClientRect(){
      const width=parseFloat(this.style.width),height=parseFloat(this.style.height);
      return {left:parseFloat(this.style.left),top:parseFloat(this.style.top),width,height};
    },
    setPointerCapture(){},releasePointerCapture(){},focus(){},
  });
  const field={clientWidth:w,clientHeight:h};
  const nodes={'#field':field,'#game':canvas,'#progress':target(),'#boot':target(),'#turn':target(),'#status':target()};
  if(resources.RTCPeerConnection){
    for(const [,id] of fs.readFileSync('web/index.html','utf8').matchAll(/id="(\w+)"/g)){
      nodes['#'+id]??=Object.assign(target(),{value:'',focus(){},add(){},showModal(){this.open=true},close(){this.open=false}});
    }
  }
  const doc=Object.assign(target(),{querySelector:q=>nodes[q]});
  let raf=null;
  const gamepads=[];
  const window=target();
  const ctx=vm.createContext({window,document:doc,console,atob,performance,devicePixelRatio:2,getComputedStyle:()=>insets,
    matchMedia:query=>({matches:mobile&&query.includes('pointer')}),
    location:{protocol:'http:',hostname:'127.0.0.1',search:'?qa'},
    navigator:{maxTouchPoints:mobile?5:0,getGamepads:()=>gamepads,vibrate:()=>true},
    localStorage:{getItem:k=>saved[k]||null,setItem:(k,s)=>saved[k]=s},
    ResizeObserver:class{observe(){}},Image:class{async decode(){}},
    requestAnimationFrame:cb=>raf=cb,...resources});
  vm.runInContext(bundle,ctx);vm.runInContext(runtime,ctx);
  await new Promise(r=>setImmediate(r));
  assert.ok(nodes['#boot'].hidden,nodes['#status'].textContent);
  const state=()=>ctx.pfInspect();
  let now=0;
  const frames=(n,rate=60)=>{for(let i=0;i<n;i++){now+=1000/rate;raf(now)}};
  const point=(type,id,x,y)=>{
    const rect=canvas.getBoundingClientRect();
    canvas.emit(type,{pointerId:id,button:0,pointerType:mobile?'touch':'mouse',
      clientX:rect.left+(x+(state().w-640)/2)*rect.width/state().w,
      clientY:rect.top+(y+state().top)*rect.height/state().h});
  };
  const tap=(x,y)=>{point('pointerdown',3,x,y);point('pointerup',3,x,y)};
  const key=code=>{window.emit('keydown',{code});window.emit('keyup',{code})};
  return {state,window,doc,nodes,field,gamepads,frames,key,point,tap,controls,saved};
}

test('DOM adapter handles landscape, captures, releases, blur, resize and gamepad disconnect',async()=>{
  for(const [w,h] of [[568,320],[667,375],[844,390],[932,430],[1024,768],[1920,1080]]){
    const {state,window,doc,nodes,field,frames,point,tap,saved}=await shell(w,h);
    tap(481,199);assert.equal(state().screen,'select');
    await flush();frames(1);tap(300,90);tap(370,90);await flush();frames(1);tap(168,144);
    assert.equal(state().mode,'training');frames(122);
    const offset=state().margin;
    point('pointerdown',77,120-offset,273);point('pointerdown',44,588+offset,292);
    assert.equal(state().pressed,18);frames(3);assert.equal(state().held,18);
    point('pointerup',44,-999,-999);frames(2);assert.equal(state().pressed,2);
    point('pointercancel',77,0,0);frames(2);assert.equal(state().held,0);
    doc.hidden=true;doc.emit('visibilitychange');assert.equal(state().screen,'pause');
    const before=state().tick;frames(80);assert.equal(state().tick,before);
    doc.hidden=false;tap(310,122);frames(52);assert.equal(state().screen,'fight');
    point('pointerdown',66,468+offset,288);assert.equal(state().pressed,128);
    window.emit('gamepaddisconnected');assert.equal(state().pressed,0);assert.equal(state().screen,'pause');
    field.clientWidth=375;field.clientHeight=800;window.emit('resize');assert.equal(nodes['#turn'].hidden,false);
    field.clientWidth=w;field.clientHeight=h;window.emit('resize');assert.equal(nodes['#turn'].hidden,true);
    assert.ok(Object.keys(saved).length);
  }
});
test('keyboard preserves sub-frame taps, pause clears inputs and preferences persist across loads',async()=>{
  const a=await shell(1280,720,false);
  a.tap(488,278);assert.equal(a.state().screen,'settings');
  a.tap(286,130);
  assert.equal(a.state().profile,1);
  const b=await shell(1280,720,false,a.saved);
  assert.equal(b.state().profile,1);
  for(let i=0;i<3;i++)b.key('ArrowDown');
  b.key('Enter');await flush();b.frames(1);b.key('Enter');b.key('Enter');await flush();b.frames(1);b.key('Enter');
  assert.equal(b.state().mode,'training');b.frames(110);
  b.key('KeyJ');b.frames(1);assert.equal(b.state().held,16);b.frames(2);assert.equal(b.state().held,0);
  b.window.emit('keydown',{code:'KeyD'});b.frames(3);assert.equal(b.state().held,2);
  b.window.emit('blur');assert.equal(b.state().screen,'pause');b.key('Escape');b.frames(45);assert.equal(b.state().held,0);
  const pad={buttons:Array.from({length:16},()=>({pressed:false})),axes:[0.85,-0.86]};
  b.gamepads.push(pad);b.frames(5);assert.equal(b.state().held,6);
  pad.axes=[0,0];pad.buttons[2].pressed=true;b.frames(3);assert.equal(b.state().held,16);
  b.gamepads.pop();b.window.emit('gamepaddisconnected');b.frames(2);assert.equal(b.state().screen,'pause');
});

test('a damaged localStorage entry cannot trap the player on the splash screen',async()=>{
  for(const value of ['{bad',JSON.stringify({version:1,pad:{profile:9},keys:[null,0],pads:[true,null],history:12})]){
    const ui=await shell(667,375,true,{'politifighter.1':value});
    assert.equal(ui.state().screen,'home');assert.equal(ui.state().profile,0);
    ui.frames(2);ui.tap(488,278);assert.equal(ui.state().screen,'settings');
  }
});

function gamepad(){
  return {buttons:Array.from({length:16},()=>({pressed:false})),axes:[0,0]};
}
test('mobile versus keeps one controller on P2 and one Start edge through a seat change',async()=>{
  const ui=await shell(844,390);
  const pad=gamepad();
  ui.gamepads.push(pad);ui.frames(2);
  ui.tap(555,76);await flush();ui.frames(1);ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(1);ui.tap(168,144);
  assert.equal(ui.state().mode,'local');ui.frames(104);
  pad.buttons[2].pressed=true;ui.frames(3);
  assert.equal(ui.state().held,0);assert.equal(ui.state().otherHeld,16);
  pad.buttons[2].pressed=false;ui.frames(2);
  pad.buttons[9].pressed=true;ui.frames(1);assert.equal(ui.state().screen,'pause');
  const stop=ui.state().tick;
  for(let i=0;i<18;i++){
    ui.frames(1);assert.equal(ui.state().screen,'pause','holding Start must not toggle the pause repeatedly');
  }
  assert.equal(ui.state().tick,stop);
  pad.buttons[9].pressed=false;ui.frames(1);
  pad.buttons[9].pressed=true;
  for(let i=0;i<48;i++){ui.frames(1);assert.equal(ui.state().screen,'fight')}
  assert.ok(ui.state().tick>stop);
  assert.equal(ui.state().otherHeld,0);
});

test('gamepad taps between simulation ticks are sampled once at high refresh rates',async()=>{
  const ui=await shell(1280,720,false);
  const pad=gamepad();ui.gamepads.push(pad);
  ui.tap(481,199);await flush();ui.frames(1);ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(1);ui.tap(168,144);
  ui.frames(253,144);
  // Locate the first render after a tick for a deterministic sub-frame press.
  const start=ui.state().tick;
  for(let i=0;ui.state().tick===start&&i<4;i++)ui.frames(1,144);
  assert.ok(ui.state().tick>start);
  const t=ui.state().tick;
  pad.buttons[2].pressed=true;ui.frames(1,144);
  assert.equal(ui.state().tick,t);
  pad.buttons[2].pressed=false;
  for(let i=0;ui.state().tick===t&&i<4;i++)ui.frames(1,144);
  assert.equal(ui.state().held,16);
  ui.frames(3,144);assert.equal(ui.state().held,0);
});

test('training accepts touch and shift shortcuts to revisit and replace a frame',async()=>{
  const {state,window,frames,tap,key}=await shell(844,390);
  tap(481,199);await flush();frames(1);tap(300,90);tap(370,90);await flush();frames(1);tap(168,144);
  frames(130);key('F2');frames(42);
  const tick=state().tick;
  const shift=code=>{window.emit('keydown',{code,shiftKey:true});window.emit('keyup',{code,shiftKey:true})};
  shift('F3');frames(3);assert.equal(state().tick,tick-30);
  shift('F4');frames(3);assert.equal(state().tick,tick-31);
  key('F4');frames(3);assert.equal(state().tick,tick-30);
  tap(260,72);frames(3);assert.equal(state().tick,tick-31);
  tap(375,72);frames(3);assert.equal(state().tick,tick-30);
});

test('notched landscape fills the screen while the touch deck stays inside each safe inset',async()=>{
  for(const [w,h,l,t,r,b] of [[874,402,62,0,62,21],[844,390,48,0,19,20],[844,390,19,0,48,20],[915,412,0,0,52,22],[1024,768,0,24,0,20],[667,375,22,0,22,12]]){
    const insets={paddingLeft:l+'px',paddingRight:r+'px',paddingTop:t+'px',paddingBottom:b+'px'};
    const {state,nodes,point,frames,tap}=await shell(w,h,true,{},insets);
    const rect=nodes['#game'].getBoundingClientRect();
    const {w:width,h:height,margin,top}=state(),scale=rect.width/width;
    const x=rect.left+(width-640)*.5*scale,y=rect.top+top*scale;
    assert.ok(Math.abs(rect.height/height-scale)<1e-7);
    assert.ok(rect.left<.001&&rect.top<.001&&rect.left+rect.width>=w-.001&&rect.top+rect.height>=h-.001);
    assert.ok(x-margin*scale>=l-.001&&x+(640+margin)*scale<=w-r+.001);
    assert.ok(y>=t-.001&&y+360*scale<=h-b+.001);
    tap(481,199);await flush();frames(1);tap(300,90);tap(370,90);await flush();frames(1);tap(168,144);frames(115);
    point('pointerdown',12,120-margin,273);point('pointerdown',24,531+margin,252);
    frames(2);assert.equal(state().held,66);
    point('pointercancel',24,0,0);point('pointerup',12,0,0);
    frames(2);assert.equal(state().held,0);
  }
});

test('keyboard, stick and D-pad retain selection columns and suppress repeated deflections',async()=>{
  const ui=await shell(1280,720,false);
  const pad=gamepad();ui.gamepads.push(pad);
  const press=i=>{pad.buttons[i].pressed=true;ui.frames(2);pad.buttons[i].pressed=false;ui.frames(2)};
  const axis=(x,y,n=3)=>{pad.axes=[x,y];ui.frames(n)};
  axis(0.3,0.45);assert.equal(ui.state().focus,0);
  axis(0.3,0.81,20);assert.equal(ui.state().focus,2);
  axis(0.1,0.39);axis(0,0.91,15);assert.equal(ui.state().focus,2);
  axis(0,0);press(12);assert.equal(ui.state().focus,0);
  press(0);assert.equal(ui.state().screen,'select');
  await new Promise(r=>setImmediate(r));ui.frames(2);
  assert.ok(ui.state().presidents);ui.key('ArrowDown');assert.equal(ui.state().focus,5);
  press(15);assert.equal(ui.state().focus,6);
  axis(0,-0.98);assert.equal(ui.state().focus,1);
  press(0);ui.frames(6);assert.equal(ui.state().focus,0);
  axis(0,0);axis(0,0.94);assert.equal(ui.state().focus,5);
  axis(0,0);axis(0,-0.99);assert.equal(ui.state().focus,0);
  axis(0,0);ui.key('NumpadEnter');assert.equal(ui.state().screen,'stage');
  assert.deepEqual([...ui.state().pick],[1,0]);
  await flush();ui.frames(1);ui.key('Tab');assert.equal(ui.state().focus,1);
  ui.window.emit('keydown',{code:'Tab',shiftKey:true});assert.equal(ui.state().focus,0);
});

test('a remapped key remains unique in a real versus input sample after reload',async()=>{
  const edit=await shell(1280,720,false);
  edit.tap(488,278);edit.tap(398,129);assert.equal(edit.state().screen,'bind');
  edit.tap(504,130);edit.key('Digit1');edit.frames(2);
  const ui=await shell(1280,720,false,edit.saved);
  ui.tap(555,76);await flush();ui.frames(1);ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(1);ui.tap(168,144);
  ui.frames(110);ui.key('Digit1');ui.frames(1);
  assert.equal(ui.state().held,16);assert.equal(ui.state().otherHeld,0);
  ui.frames(3);ui.key('KeyJ');ui.frames(1);
  assert.equal(ui.state().held,0);assert.equal(ui.state().otherHeld,16);
});

test('a slow network displays the title, then the selector, without running a hidden round',async()=>{
  let releaseCards,releaseFX,calls=0;
  const cards=new Promise(resolve=>releaseCards=resolve);
  const fx=new Promise(resolve=>releaseFX=resolve);
  class SlowImage{
    async decode(){
      calls++;
      if(calls>6)await cards;
      if(this.src.includes('/fx/'))await fx;
    }
  }
  const ui=await shell(1280,720,false,{}, {},{Image:SlowImage});
  assert.equal(ui.state().art.ready,6);assert.equal(ui.state().tier,0);
  assert.equal(ui.state().screen,'home');assert.equal(ui.nodes['#boot'].hidden,true);
  ui.key('Enter');ui.frames(50);
  assert.ok(ui.state().waiting);assert.equal(ui.nodes['#boot'].hidden,false);
  ui.key('Enter');assert.equal(ui.state().pick[0],0);
  releaseCards();await new Promise(r=>setImmediate(r));ui.frames(2);
  assert.equal(ui.state().tier,1);assert.equal(ui.state().screen,'select');assert.equal(ui.state().waiting,false);
  ui.key('ArrowRight');ui.key('Enter');ui.key('Enter');
  assert.equal(ui.state().screen,'stage');
  await flush();ui.frames(1);ui.key('Enter');assert.equal(ui.state().screen,'fight');assert.equal(ui.nodes['#boot'].hidden,false);
  ui.key('KeyJ');ui.frames(300);assert.equal(ui.state().tick,0);
  releaseFX();await new Promise(r=>setImmediate(r));ui.frames(4);
  assert.equal(ui.state().art.ready,23);assert.equal(calls,33);assert.equal(ui.state().waiting,false);
  assert.ok(ui.state().tick<5);assert.equal(ui.state().held,0);
  ui.frames(110);assert.ok(ui.state().tick>100);
});

test('medium and low textures restore original dimensions after a rapid graphics change',async()=>{
  let closes=0;
  const originalPixels=new Map();
  class Atlas{
    async decode(){
      const bytes=fs.readFileSync(this.src.replace(/\.webp$/,'.png'));
      this.width=bytes.readUInt32BE(16);this.height=bytes.readUInt32BE(20);
      originalPixels.set(this.src,this.width*this.height);
    }
  }
  const resize=async(im,opts)=>({width:opts.resizeWidth,height:opts.resizeHeight,close:()=>closes++});
  const ui=await shell(844,390,true,{}, {},{Image:Atlas,createImageBitmap:resize});
  const settle=async()=>{await new Promise(resolve=>setImmediate(resolve));ui.frames(3)};
  const memory=()=>ui.state().art.pixels*4/1048576;
  assert.equal(ui.state().art.scaled,19);
  assert.ok(memory()<57&&memory()>56);
  ui.tap(475,278);ui.tap(551,79); // graphics
  ui.tap(183,128);await settle();
  assert.equal(ui.state().art.scaled,23);assert.ok(memory()<39&&memory()>38);
  ui.tap(280,128);ui.tap(280,128);ui.tap(280,128);await settle();
  assert.equal(ui.state().art.scaled,0);assert.equal(originalPixels.size,23);
  assert.equal(ui.state().art.pixels,[...originalPixels.values()].reduce((a,b)=>a+b));
  assert.equal(ui.state().art.retuning,false);assert.ok(closes>=23);
});

test('unsupported resize options retain playable full-size originals',async()=>{
  for(const fn of [undefined,async()=>{throw Error('unsupported')},async im=>({width:im.width,height:im.height,close(){}})]){
    const ui=await shell(844,390,true,{}, {},{
      Image:class{async decode(){this.width=1024;this.height=1024}},createImageBitmap:fn});
    assert.equal(ui.state().art.ready,23);assert.equal(ui.state().art.scaled,0);
    ui.tap(481,199);await flush();ui.frames(1);ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(1);ui.tap(168,144);
    ui.frames(111);assert.equal(ui.state().mode,'training');
  }
});

test('a first touch is measured up to the next step and a focus interruption never bridges intervals',async()=>{
  let us=0;
  const ui=await shell(1280,720,true,{'politifighter.1':JSON.stringify({version:1,fps:true})},{},{performance:{now:()=>us/1000}});
  const simulate=n=>{while(n-->0){us+=16667;ui.frames(1)}};
  ui.tap(481,199);await flush();ui.frames(1);ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(1);ui.tap(168,144);
  simulate(161);us+=10000;ui.point('pointerdown',43,588,292);
  us+=4000;ui.point('pointerdown',44,526,311);us-=10000;simulate(2);
  ui.window.emit('blur');
  const [render,press]=ui.state().metrics;
  assert.ok(render[0]>=60);assert.ok(render[4]>=59&&render[4]<=61);
  assert.equal(press[0],1);assert.equal(press[2],107);
  us+=6e6;ui.tap(310,122);simulate(70);ui.key('Escape');
  assert.equal(ui.state().metrics[0][3],0);
});

test('Web Audio decodes actual PCM16, reuses stereo routes, caps voices and stops on blur',async()=>{
  for(const stereo of [true,false]){
    const nodes=[],routes=[],speakers={};
    let playing=0,suspended=0;
    class Context {
      constructor(){this.state='running';this.destination=speakers;if(!stereo)this.createStereoPanner=undefined}
      createBuffer(channels,size,frequency){
        assert.equal(channels,1);assert.equal(frequency,22050);
        const samples=new Float32Array(size);
        return {getChannelData:k=>{assert.equal(k,0);return samples}};
      }
      createGain(){return {gain:{},connect(to){this.route=to},disconnect(){this.detached=true}}}
      createStereoPanner(){
        const p={pan:{},connect(to){assert.equal(to,speakers)}};routes.push(p);return p;
      }
      createBufferSource(){
        return {playbackRate:{},connect(to){this.volume=to},disconnect(){this.detached=true},
          start(){nodes.push(this);assert.ok(++playing<=12)},
          stop(){assert.ok(!this.stopped);this.stopped=true;playing--;this.onended()}};
      }
      suspend(){suspended++;this.state='suspended';return Promise.resolve()}
      resume(){this.state='running';return Promise.resolve()}
    }
    const ui=await shell(1280,720,false,{}, {},{AudioContext:Context});
    ui.tap(481,199);await flush();ui.frames(1);ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(1);ui.tap(168,144);ui.frames(110);
    for(let k=0;k<7;k++){ui.key('KeyL');ui.frames(68)}
    const dance=nodes.filter(s=>s.playbackRate.value===1.01);
    assert.ok(dance.length>=2,'missing special cue, rates '+nodes.map(s=>s.playbackRate.value));
    const wav=fs.readFileSync('assets/audio/sfx/dance.wav');
    const pcm=wav.subarray(wav.indexOf('data')+8);
    const samples=dance[0].buffer.getChannelData(0);
    assert.equal(samples.length,pcm.length/2);
    for(let i=0;i<samples.length;i++)if(samples[i]!==pcm.readInt16LE(2*i)/32768)assert.fail('PCM sample '+i);
    assert.equal(dance[0].buffer,dance[1].buffer);
    assert.equal(dance[0].volume.gain.value,0.36*72*80/10000);
    if(stereo){
      assert.ok(dance[0].volume.route.pan.value<0);
      assert.equal(new Set(routes.map(r=>r.pan.value)).size,routes.length);assert.ok(routes.length<=5);
    }else assert.equal(dance[0].volume.route,speakers);
    assert.equal(playing,12);assert.ok(nodes[0].stopped);
    ui.window.emit('blur');assert.equal(playing,0);assert.equal(suspended,1);
    assert.ok(nodes.every(v=>v.detached&&v.volume.detached));
  }
});

test('Story art is loaded only for the books and released on entering combat, including a failed optional download',async()=>{
  for(const missing of [true,false]){
    let count=0;
    class Image{
      async decode(){
        if(this.src.includes('editions')){count++;if(missing)throw Error('test unavailable art')}
        this.width=this.height=1254;
      }
    }
    const ui=await shell(844,390,true,{}, {},{Image});
    const next=async()=>{await new Promise(r=>setImmediate(r));ui.frames(2)};
    assert.equal(count,0);ui.tap(490,118);await next();ui.tap(438,90);
    await next();assert.equal(ui.state().screen,'books');assert.equal(count,1);
    assert.equal(ui.state().art.ready,missing?29:30);
    ui.tap(438,90);await next();ui.tap(470,249);await next();assert.equal(ui.state().screen,'chapter');
    ui.tap(364,309);await next();assert.equal(ui.state().screen,'fight');
    assert.equal(ui.state().mode,'campaign');assert.equal(ui.state().art.ready,25);
    assert.equal(count,1);
  }
});

test('mobile regional menu releases the six portrait sheets and loads exactly the selected duel resources', async()=>{
  const ui=await shell(667,375);
  const settle=async()=>{
    for(let i=0;i<8;i++){
      await new Promise(done=>setImmediate(done));ui.frames(2);
      if(!ui.state().waiting)break;
    }
    assert.equal(ui.state().waiting,false);
  };
  ui.tap(498,201);
  await settle();
  assert.ok(ui.state().expanded);
  assert.equal(ui.state().art.ready,29);
  ui.tap(438,144);ui.tap(582,314);await settle();
  assert.equal(ui.state().screen,'stage');assert.deepEqual([...ui.state().pick],[7,24]);
  assert.equal(ui.state().art.ready,27);
  ui.tap(128,160);await settle();ui.frames(114);
  assert.equal(ui.state().screen,'fight');assert.equal(ui.state().art.ready,29);
  assert.match(ui.nodes['#game']['aria-label'],/LUIZ INÁCIO LULA DA SILVA contra NICOLÁS MADURO/);
  assert.ok(ui.state().tick>=100);
  ui.tap(320,69);await settle();assert.equal(ui.state().screen,'pause');
  ui.tap(310,326);await settle();assert.equal(ui.state().screen,'home');
  assert.equal(ui.state().art.ready,23);
});

test('the Plaza de Mayo links paint human combat sheets in the requested order and change poses during play',async()=>{
  for(const [search,lead,rival,city] of [
    ['?duelo=bucaram-mayo','ecu-1','arg-1','PLAZA DE MAYO'],
    ['?combate=bucaram-mayo','ecu-1','arg-1','PLAZA DE MAYO'],
    ['?duelo=mayo','arg-1','ecu-1','PLAZA DE MAYO'],
    ['?duelo=milei-quito','arg-1','ecu-1','PLAZA GRANDE'],
    ['?combate=quito','ecu-1','arg-1','PLAZA GRANDE'],
    ['?vs=correa-moreno-quito','ecu-2','ecu-3','PLAZA GRANDE'],
    ['?vs=lula-maduro-mayo','bra-1','ven-2','PLAZA DE MAYO']
  ]){
    const images=[];
    const location={protocol:'https:',hostname:'example.test',search,pathname:'/Politifighter/jugar/'};
    const ui=await shell(844,390,true,{},{},{location},(im,...rect)=>{
      assert.doesNotMatch(im.src,/constructs/);
      const actor=/fighters\/([a-z]{3}-[123])\/combate\./.exec(im.src);
      if(actor)images.push([actor[1],...rect]);
    });
    const panel=ui.nodes['#game'];
    if(search.includes('combate')||search.includes('?vs=')){
      assert.equal(panel.dataset.screen,'ready',search);
      ui.key('Enter');
      for(let n=0;n<3;n++){await new Promise(done=>setImmediate(done));ui.frames(1)}
    }
    ui.frames(3);
    assert.equal(panel.dataset.screen,'fight',search);
    assert.ok(panel['aria-label'].includes(city));
    images.length=0;
    ui.frames(60);
    for(const id of [lead,rival]){
      const poses=images.filter(e=>e[0]===id);
      assert.equal(poses.length,60,search);
      assert.ok(new Set(poses.map(e=>e.slice(1,5).join())).size>=4);
      // The right sprite uses a mirrored canvas transform. Both are full bodies.
      assert.ok(poses.every(e=>e[8]>100&&(id===lead?e[5]>0:e[5]===0)),search);
    }
  }
});

test('Soundtrack starts on gesture, changes cues, pauses on blur and resumes only on interaction',async()=>{
  const songs=[];
  class Audio{
    constructor(src){this.src=src;this.paused=true;this.volume=1;songs.push(this)}
    play(){this.paused=false;return Promise.resolve()}
    pause(){this.paused=true}
  }
  let now=40;
  const ui=await shell(840,390,true,{}, {},{Audio,performance:{now:()=>now+=17}});
  assert.equal(songs.length,97);assert.ok(songs.every(m=>m.paused&&m.loop));
  ui.tap(12,15);ui.frames(25);assert.equal(ui.state().music,true);
  assert.equal(ui.state().track,'menu');assert.ok(songs.find(m=>m.src.endsWith('/menu.mp3')).volume>0.25);
  ui.tap(488,199);await flush();ui.frames(28);
  assert.equal(ui.state().track,'menu');assert.equal(songs.filter(m=>!m.paused).length,1);
  ui.tap(300,90);ui.tap(370,90);await flush();ui.frames(2);ui.tap(145,137);ui.frames(124);
  assert.equal(ui.state().track,'quito');assert.ok(songs.find(m=>m.src.endsWith('/quito.mp3')).volume>0.3);
  ui.window.emit('blur');ui.frames(8);assert.ok(songs.every(m=>m.paused));
  ui.tap(310,122);ui.frames(47);assert.equal(ui.state().music,true);
});


test('Invites open on the first interactive frame, before secondary sheets finish loading',async()=>{
  let release;
  const pending=new Promise(resolve=>release=resolve),songs=[];
  class Image{async decode(){if(this.src.includes('/fx/')&&!this.src.includes('/broadcast'))await pending}}
  class Audio{
    constructor(src){this.src=src;this.paused=true;this.volume=1;songs.push(this)}
    play(){this.paused=false;return Promise.resolve()}
    pause(){this.paused=true}
  }
  const ui=await shell(844,390,true,{}, {},{Image,Audio,Option:class{},RTCPeerConnection:class{}});
  assert.ok(ui.state().canLink);assert.ok(ui.state().tier<2);
  ui.tap(174,169);
  assert.ok(ui.nodes['#room'].open);
  assert.equal(ui.nodes['#roomTitle'].textContent,'Invitar a un amigo');
  assert.equal(ui.state().net,null);
  assert.equal(songs.filter(s=>!s.paused).length,1);
  ui.nodes['#roomExit'].onclick();
  release();await flush();ui.frames(3);
  assert.equal(ui.state().track,'menu');assert.ok(ui.state().music);
  assert.equal(ui.state().tier,2);
});

test('Exhibition link loads the requested cast and takes over on the last continent page',async()=>{
  const location={protocol:'https:',hostname:'example.test',search:'?exhibicion=correa-moreno-scarborough',pathname:'/Politifighter/jugar/'};
  const ui=await shell(844,390,true,{},{},{location});
  ui.frames(115);
  const panel=ui.nodes['#game'];
  assert.equal(panel.dataset.screen,'fight');assert.equal(panel.dataset.match,'69/2/3/exhibition');
  assert.match(panel['aria-label'],/FORT KING GEORGE.*Exhibición/);
  ui.key('Escape');ui.frames(2);assert.equal(panel.dataset.screen,'pause');
  ui.key('ArrowDown');ui.frames(2);ui.key('Enter');ui.frames(2);
  assert.equal(panel.dataset.match,'69/2/3/cpu');
});

test('Chapter links load the right stage, rival and moving body before navigating elsewhere',async()=>{
  for(const [id,match,hero] of [['bucaram-1','2/0/14/campaign','ecu-1'],['mujica-2','9/21/4/campaign','ury-1']]){
    const frames=new Set();
    const location={protocol:'https:',hostname:'example.test',search:'?historia='+id,pathname:'/Politifighter/jugar/'};
    const ui=await shell(844,390,true,{},{},{location},(im,...rect)=>{
      if(im.src.includes('fighters/'+hero+'/combate.'))frames.add(rect.slice(0,4).join('/'));
    });
    ui.frames(120);
    const panel=ui.nodes['#game'];
    assert.equal(panel.dataset.screen,'chapter');assert.equal(panel.dataset.match,match);
    assert.ok(frames.size>=3,id+' frames '+frames.size);
  }
});
