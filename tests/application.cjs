const assert=require('node:assert/strict');
const {test}=require('node:test');
const path=require('node:path');
const vm=require('node:vm');
const fs=require('node:fs');
process.chdir(path.join(__dirname,'..'));
require('../builds/web/bundle.js');
const {app:A,bout:B,commands:C,touch:T,cpu:CPU}=PF;
function make(){return A.create(PF_ASSETS.league,PF_ASSETS.atlas,true)}
function draw(g){
  const ops=[];
  A.draw(new Proxy({},{get:(_,name)=>(...args)=>{
    for(const val of args.flat())assert.ok(val!==undefined&&(typeof val!=='number'||Number.isFinite(val)),name+' '+args.join(' '));
    if(name==='image')assert.ok(PF_ASSETS.images[args[0]]);
    ops.push([name,...args])
  }}),g);
  return ops;
}
function press(g,action,arg){
  draw(g);
  const b=g.hot.find(row=>row[4]===action&&(arg===undefined||JSON.stringify(row[5])===JSON.stringify(arg)));
  assert.ok(b,g.screen+' button '+action+' '+arg);
  A.pointer(g,1,42,b[0]+b[2]/2,b[1]+b[3]/2,true);
  A.pointer(g,0,42,b[0]+b[2]/2,b[1]+b[3]/2,true);
}
function wait(g,n,l=0,r=0){while(n-->0)A.tick(g,l,r)}
function fight(g,mode='cpu',p=0,q=1){
  if(mode==='cpu')press(g,'presidents');else press(g,'mode',mode);
  press(g,'fighter',p);
  if(mode!=='arcade')press(g,'fighter',q);
  press(g,'stage',1);
  if(g.screen==='story')press(g,'start');
  assert.equal(g.screen,'fight');
}
test('complete all seven interactive lessons using each play style',()=>{
  for(let i=0;i<25;i++)for(let profile=0;profile<=2;profile++){
    const g=make();g.cfg.pad.profile=profile;
    fight(g,'tutorial',i,g.db[i].kit.foe??(i^1));
    let steps=0;
    while(g.screen==='fight'&&steps++<1400){
      const t=g.elapsed;
      const input=[C.R,C.U,C.P,C.G,t===0?C.P:t===12?C.MP:0,C.S,C.X][g.lesson];
      A.tick(g,g.passed?0:input,0);
      if(steps%30===1)draw(g);
    }
    assert.equal(g.screen,'graduate',i+' profile '+profile+' lesson '+g.lesson);
    press(g,'home');
  }
});
test('real pause pathway, focus loss, training, transparent layout and remapping',()=>{
  const g=make();fight(g,'training',1,3);
  wait(g,92);A.pointer(g,1,0,122,273,true);A.pointer(g,1,4,588,292,true);wait(g,1);
  assert.equal(g.s.fighters[0].move,'mp');
  A.interrupt(g);const snapshot=JSON.stringify(g.s);wait(g,80);
  assert.equal(JSON.stringify(g.s),snapshot);assert.equal(T.read(g.touch),0);
  press(g,'boxes');assert.ok(g.boxes);
  press(g,'dummy');assert.equal(g.dummy,1);
  press(g,'settings');press(g,'section',1);
  press(g,'adjust',['dead',1]);press(g,'toggle','mirror');press(g,'toggle','floating');press(g,'edit');
  const pad=g.cfg.pad;
  assert.equal(pad.dead,28);assert.equal(pad.mirror,true);assert.equal(pad.floating,true);
  const p=T.layout(pad)[1];
  A.pointer(g,1,7,p[0],p[1],true);A.pointer(g,2,7,39,316,true);A.pointer(g,0,7,39,316,true);
  press(g,'adjust',['size',-1]);press(g,'adjust',['alpha',-1]);press(g,'save_layout');
  assert.equal(g.screen,'settings');assert.equal(pad.alpha.P,62);
  assert.deepEqual(T.layout(pad)[1],[39,316,26]);
  press(g,'section',0);press(g,'bind');press(g,'capture',4);
  A.remap(g,'K');assert.equal(g.cfg.keys[0][4],'K');assert.equal(g.cfg.keys[0][5],'J');
  press(g,'device');press(g,'device');press(g,'capture',4);A.remap(g,0);
  assert.equal(g.cfg.pads[0][5],2);
  press(g,'back');press(g,'back');press(g,'pause');wait(g,40);
  assert.equal(g.screen,'fight');assert.ok(g.s.ticks>93);
  A.pointer(g,1,11,320,69,true);assert.equal(g.screen,'pause');
  press(g,'retry');assert.equal(g.s.ticks,0);A.pause(g);press(g,'home');assert.equal(g.screen,'home');
});
test('arcade, local, CPU, rematch, story and history use actual menu hit targets',()=>{
  for(const mode of ['arcade','local','cpu']){
    const g=make();fight(g,mode);
    const bots=[CPU.init(),CPU.init()];
    function run(){
      for(let n=0;n<36000 && g.screen==='fight';n++){
        A.tick(g,CPU.choose(bots[0],g.s,g.db,0,2),CPU.choose(bots[1],g.s,g.db,1,0));
        if(n%80===0)draw(g)
      }
      assert.equal(g.screen,'result');draw(g);
    }
    run();
    if(mode==='arcade'&&g.s.winner===0){press(g,'continue');press(g,'start');run()}
    if(mode==='local'){press(g,'retry');run()}
    press(g,'home');press(g,'history');
    assert.ok(draw(g).some(item=>item[0]==='label'&&item[1]===g.db[0].kit.name));
    assert.equal(g.cfg.history[0].mode,mode);
  }
});
test('counter stances, range control, armor, hit placement and four supers',()=>{
  for(let i=0;i<4;i++){
    const g=make(),db=g.db;
    assert.equal(new Set(['s0','s1','s2','s3','super'].map(key=>db[i].book[key].tag)).size,5);
    for(const input of [C.S,C.R|C.S,C.L|C.S,C.D|C.S,C.X]){
      const s=B.create(i,1,false,false),[a,b]=s.fighters;
      a.x=1400;b.x=1640;a.meter=100;
      let contact=false,hold=false;
      for(let t=0;t<165;t++){
        const reply=input===(C.L|C.S)&&i!==1&&t===3?C.P:0;
        B.step(s,db,t===0?input:0,reply);
        contact ||= s.events.some(e=>e.kind==='hit'||e.kind==='parry');
        hold ||= b.hold>0 && b.y>0;
      }
      assert.ok(contact,[i,input]);
      if(input===C.X){
        assert.equal(a.meter,0);assert.ok(b.hp<800);
        if(i===2)assert.ok(hold);
        if(i===3)assert.ok(a.buff>0);
      }
      assert.equal(a.mode,'idle');assert.equal(b.mode,'idle');
    }
  }
});
test('shared scene graph emits valid draw calls on all views and surfaces',()=>{
  const g=make();
  for(const border of [0,40,80]){
    A.layout(g,border,border);
    for (const screen of ['home','select','stage','story','settings','credits','edit','bind','guide','blind','recognition','history','graduate','pause','fight']){
      g.screen=screen;
      for(const profile of [0,1,2]){
        g.cfg.pad.profile=profile;
        assert.ok(draw(g).length>10);
        for (const [x,y,w,h] of g.hot)assert.ok(x>=0&&x+w<=640&&y>=0&&y+h<=360);
        for(const [x,y,r] of T.layout(g.cfg.pad,border))assert.ok(x-r>=-border&&x+r<=640+border&&y-r>=0&&y+r<=360);
      }
    }
  }
});
test('offline file is self-contained and PWA cache lists every runtime resource',()=>{
  const html=fs.readFileSync('builds/Politifighter.html','utf8');
  const scripts=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)];
  assert.equal(scripts.length,2);for(const block of scripts)new vm.Script(block[1]);
  assert.doesNotMatch(html,/<script src=|<link rel=/);
  const sw=fs.readFileSync('builds/web/sw.js','utf8');new vm.Script(sw);
  const files=JSON.parse(sw.match(/const urls=(\[.+\]);/)[1]);
  for(const p of [PF_ASSETS.typeface,...Object.values(PF_ASSETS.tracks),...Object.values(PF_ASSETS.images),'runtime.js','index.html','bundle.js','app.webmanifest']) {
    assert.ok(files.includes(p));assert.ok(fs.statSync('builds/web/'+p).size>0);
  }
  assert.ok(Object.values(PF_ASSETS.effects).every(s=>Buffer.from(s,'base64').length>=1000));
});
test('per-layout touch positions, overlap rejection, interruptions and independent cancellation',()=>{
  const g=make(),pad=g.cfg.pad;
  press(g,'settings');press(g,'section',1);press(g,'edit');
  const drag=(i,x,y,finish=0)=>{
    const p=T.layout(pad,g.margin)[i];
    A.pointer(g,1,44,p[0],p[1],true);
    A.pointer(g,2,44,x,y,true);
    if(finish===-1) A.interrupt(g);
    else A.pointer(g,finish,44,x,y,true);
    assert.equal(g.drag,-1);
  };
  const prev=JSON.stringify(pad.coords);
  drag(1,526,311);assert.equal(JSON.stringify(pad.coords),prev);
  drag(1,300,255,3);assert.equal(JSON.stringify(pad.coords),prev);
  drag(1,288,256,-1);assert.equal(JSON.stringify(pad.coords),prev);
  drag(1,389,242);
  assert.deepEqual(T.layout(pad)[1],[389,242,28]);
  for(let i=0;i<7;i++)A.action(g,'adjust',['size',1]);
  assert.ok(!A.crowded(pad));
  const custom=T.layout(pad)[1];
  press(g,'save_layout');press(g,'section',0);
  press(g,'adjust',['profile',1]);assert.equal(T.layout(pad).length,11);
  assert.equal(T.layout(pad)[1][0],458);
  press(g,'toggle','assist');assert.equal(T.layout(pad).length,7);
  assert.deepEqual(T.layout(pad)[1],custom);
  for(let i=0;i<10;i++)A.action(g,'adjust',['space',-1]);
  assert.ok(!A.crowded(pad));
  const t=T.state(),p=T.layout(pad);
  T.pointer(t,pad,p,1,1,p[1][0],p[1][1]);
  T.pointer(t,pad,p,0,1,0,0);
  T.pointer(t,pad,p,1,2,p[4][0],p[4][1]);
  T.pointer(t,pad,p,3,2,0,0);
  assert.equal(T.read(t),C.P);
  assert.equal(T.read(t),0);
});

test('each layout and handedness can perform the four special commands and super via real touch masks',()=>{
  for(let id=0;id<4;id++)for(const profile of [0,1,2])for(const mirror of [false,true]){
    for(const [dx,dy,key] of [[0,0,'s0'],[28,0,'s1'],[-28,0,'s2'],[0,28,'s3'],[0,0,'super']]){
      const g=make(),pad=g.cfg.pad;
      pad.profile=profile;pad.mirror=mirror;
      A.layout(g,69,69);g.mode='training';g.pick=[id,(id+1)%4];A.start(g);wait(g,92);
      const p=T.layout(pad,69),button=p[key==='super'?5:3];
      A.pointer(g,1,49,p[0][0]+dx,p[0][1]+dy,true);
      A.pointer(g,1,54,button[0],button[1],true);
      A.pointer(g,0,54,button[0],button[1],true);
      wait(g,1);
      assert.equal(g.s.fighters[0].move,key);
      A.pointer(g,0,49,0,0,true);
      assert.equal(T.read(g.touch),0);
    }
  }
});

test('the public roster, fixed duel illustrations and hit data stay independent',()=>{
  const rows=require('../data/roster.json');
  const names=new Set();
  for(let i=0;i<4;i++){
    const g=make();const kit=g.db[i].kit;
    const entry=rows.find(row=>row.id===kit.roster_id);
    assert.equal(kit.name,entry.name.toUpperCase());
    assert.equal(kit.alias,entry.alias);names.add(entry.name);
    const {art}=JSON.parse(fs.readFileSync('builds/web/release.json','utf8'));
    assert.ok(['png','webp'].includes(art));
    assert.equal(PF_ASSETS.images[kit.id],'assets/fighters/'+entry.id+'/portrait.'+art);
    g.mode='training';g.pick=[i,(i+1)%4];A.start(g);
    assert.equal(PF_ASSETS.images['duel-'+kit.id],'assets/fighters/'+entry.id+'/duel.'+art);
    assert.equal(PF_ASSETS.images.relics,undefined);
    const portraits=ops=>ops.filter(op=>op[0]==='image'&&g.db.some(({kit:k})=>op[1]===k.id||op[1]==='duel-'+k.id));
    const initial=portraits(draw(g));
    assert.equal(initial.length,2);
    assert.deepEqual(initial.map(op=>op[1]),g.pick.map((_,s)=>PF.actors.fighter(g,s).id));
    const actors=ops=>ops.filter(op=>op[0]==='image'&&op[1].startsWith('actor-'));
    const start=actors(draw(g));
    assert.deepEqual(start.map(op=>op[1]).sort(),g.pick.map((_,s)=>'actor-'+PF.actors.fighter(g,s).id).sort());
    wait(g,91);wait(g,15,C.R);wait(g,1,C.U|C.R);wait(g,12);
    assert.ok(g.s.fighters[0].y>0);assert.deepEqual(portraits(draw(g)),initial);
    assert.notDeepEqual(actors(draw(g)),start);
    wait(g,55);wait(g,26,C.X);assert.deepEqual(portraits(draw(g)),initial);
  }
  assert.equal(names.size,4);
});

test('anonymous recognition starts without names, labels only after reveal, saves complete sessions only',()=>{
  const orders=new Set();
  for(let seed=0;seed<24;seed++){
    const g=make();
    press(g,'help');press(g,'book',1);
    assert.ok(draw(g).some(op=>op[0]==='label'&&op[1]===g.db[1].kit.name));
    g.time=seed;
    const before=JSON.stringify(g.s);
    A.action(g,'test_art');
    orders.add(g.order.join());
    assert.equal(new Set(g.order).size,4);
    for(const id of g.order){
      const ops=draw(g);
      const names=ops.filter(o=>o[0]==='label').map(o=>o[1]).join(' ').toUpperCase();
      for(const {kit} of g.db){
        for(const spoiler of [kit.short,kit.alias,kit.name,kit.country]) assert.ok(!names.includes(spoiler.toUpperCase()));
      }
      const portraits=ops.filter(op=>op[0]==='image');
      assert.deepEqual(portraits.map(op=>[op[1],op[2]]),[[g.db[id].kit.id,g.atlas[g.db[id].kit.id].face]]);
      assert.ok(!g.hot.some(o=>o[4]==='assess'));
      assert.ok(g.cfg.recognition.every(row=>row[1]===0));
      press(g,'reveal');
      assert.ok(draw(g).some(op=>op[0]==='label'&&op[1]===g.db[id].kit.name));
      press(g,'assess',id%2);
    }
    assert.equal(g.screen,'recognition');
    assert.deepEqual(g.cfg.recognition.slice(0,4),[[0,1],[1,1],[0,1],[1,1]]);
    assert.equal(JSON.stringify(g.s),before);assert.ok(g.dirty);
    press(g,'test_art');press(g,'reveal');press(g,'assess',1);press(g,'back');
    assert.equal(g.screen,'home');assert.deepEqual(g.cfg.recognition.slice(0,4),[[0,1],[1,1],[0,1],[1,1]]);
  }
  assert.equal(orders.size,24);
});

test('training inspects startup, active contact, hitstop and actual recovery one frame at a time',()=>{
  const g=make();fight(g,'training');wait(g,100);
  A.pause(g);press(g,'lab');press(g,'boxes');press(g,'pause');
  press(g,'position');press(g,'frame');
  wait(g,100,C.MP);
  assert.equal(g.s.fighters[0].age,1);assert.equal(g.s.ticks,1);
  press(g,'position');
  const step=(mask=0)=>{press(g,'frame');wait(g,1,mask)};
  step(C.MP);for(let i=0;i<7;i++)step();
  assert.equal(g.s.ticks,8);assert.equal(g.s.fighters[0].mode,'startup');assert.equal(g.lab.total,0);
  step();
  assert.deepEqual([g.lab.age,g.lab.damage,g.lab.total,g.lab.combo,g.lab.gap,g.lab.key],[9,72,72,1,'+5F','mp']);
  assert.equal(g.s.fighters[1].hp,928);assert.ok(g.s.freeze>0);
  const frozen=JSON.stringify(g.s);
  wait(g,125);assert.equal(JSON.stringify(g.s),frozen);
  const freeze=g.s.freeze;
  for(let i=0;i<freeze;i++)step();
  assert.equal(g.lab.age,9);
  for(let i=0;i<15;i++)step();
  assert.equal(g.s.fighters[0].mode,'idle');assert.equal(g.s.fighters[1].stun,4);
  press(g,'speed');assert.equal(g.lab.rate,0);
  press(g,'speed');wait(g,30);assert.equal(g.s.ticks,9+freeze+15+15);
  press(g,'speed');press(g,'position');wait(g,1,C.P);wait(g,3);
  assert.equal(g.s.ticks,1);assert.equal(g.s.fighters[0].move,'lp');
  A.interrupt(g);press(g,'lab');press(g,'pause');
  assert.equal(g.lab.rate,0);assert.equal(g.lab.open,false);
});

test('the training overlay never steals a touch from a default control, static or mirrored',()=>{
  for(const profile of [0,1,2])for(const mirror of [true,false])for(const extra of [0,37,80]){
    const g=make();A.layout(g,extra,extra);g.cfg.pad.mirror=mirror;g.cfg.pad.profile=profile;
    fight(g,'training',3,2);A.action(g,'lab');draw(g);
    const pts=T.layout(g.cfg.pad,g.margin);
    for(const [x,y,w,h] of g.hot)for(const [px,py,r] of pts){
      const dx=Math.max(0,x-px,px-x-w),dy=Math.max(0,y-py,py-y-h);
      assert.ok(Math.hypot(dx,dy)>r+3);
    }
    press(g,'position');press(g,'frame');wait(g,1);
    const before=g.s.ticks;
    const p=pts[1];
    A.pointer(g,1,85,p[0],p[1],true);A.pointer(g,0,85,p[0],p[1],true);
    wait(g,40);assert.equal(g.s.ticks,before);press(g,'frame');wait(g,1);
    assert.equal(g.s.fighters[0].move,'lp');
  }
});

test('input replays reproduce every simulated frame, including pauses and device changes, without rewriting history',()=>{
  const g=make();
  for(const mode of ['local','cpu','arcade','cpu']){
    fight(g,mode,2,3);
    const bots=[CPU.init(),CPU.init()],states=[];
    while(g.screen==='fight'&&g.s.ticks<15000){
      if(g.s.ticks===187||g.s.ticks===449){
        A.interrupt(g);press(g,'settings');
        press(g,'adjust',['profile',1]);press(g,'back');press(g,'pause');
        wait(g,35);
      }
      A.tick(g,CPU.choose(bots[0],g.s,g.db,0,2),CPU.choose(bots[1],g.s,g.db,1,1));
      states.push(PF.journal.summary(g.s));
    }
    assert.equal(g.screen,'result');
    const index=g.cfg.history.length-1,record=g.cfg.history[index];
    assert.ok(PF.journal.valid(record.tape));assert.ok(record.tape.runs.length<g.s.ticks/2);
    assert.equal(record.tape.runs.filter(r=>r[3]&1).length,3);
    const saved=JSON.stringify(g.cfg.history),finalState=JSON.stringify(g.s);
    if(g.s.fighters.some(f=>f.hp===0)){
      assert.ok(g.highlights.length>0&&g.highlights.length<=5);
      press(g,'watch_ko',index);const first=g.s.ticks;
      assert.ok(first>0&&states.length-first<=PF.bout.OUTRO+225);
      assert.equal(g.replay.origin,first);
      assert.ok(draw(g).some(op=>op[1]==='ÚLTIMO K.O.'));
      for(let tick=first;tick<states.length;tick++){
        A.tick(g,C.G,C.L);assert.equal(PF.journal.summary(g.s),states[tick]);
      }
      assert.ok(g.replay.ended&&g.replay.ok);
      press(g,'playback');assert.equal(g.s.ticks,first);
      press(g,'play_step');wait(g,4);assert.equal(g.s.ticks,first+1);
      press(g,'back');assert.equal(JSON.stringify(g.cfg.history),saved);
      assert.equal(JSON.stringify(g.s),finalState);
    }
    press(g,'watch',index);
    assert.equal(g.screen,'replay');
    for(let tick=0;tick<states.length;tick++){
      if(tick===202){
        const snapshot=JSON.stringify(g.s);
        A.interrupt(g);wait(g,12);
        assert.equal(snapshot,JSON.stringify(g.s));
        press(g,'playback');
      }
      A.tick(g,C.HK|C.U,C.X);
      assert.equal(PF.journal.summary(g.s),states[tick]);
    }
    assert.ok(g.replay.ok);assert.ok(g.replay.ended);
    press(g,'playback');press(g,'play_speed');press(g,'play_speed');wait(g,5);
    assert.equal(g.s.ticks,20);
    press(g,'play_step');wait(g,3);assert.equal(g.s.ticks,21);
    press(g,'back');assert.equal(g.screen,'result');assert.equal(JSON.stringify(g.s),finalState);
    press(g,'home');press(g,'history');press(g,'watch',index);
    press(g,'back');assert.equal(g.screen,'history');
    assert.equal(JSON.stringify(g.cfg.history),saved);
    press(g,'back');
  }
  assert.ok(!g.cfg.history[0].tape);
  assert.equal(g.cfg.history.filter(row=>row.tape).length,3);
});

test('invalid and truncated replays are rejected or stop with a visible incompatibility',()=>{
  const g=make();fight(g,'local');
  const bots=[CPU.init(),CPU.init()];
  while(g.screen==='fight'&&g.s.ticks<15000)A.tick(g,...bots.map((bot,i)=>CPU.choose(bot,g.s,g.db,i,2)));
  const tape=g.cfg.history[0].tape;
  for(const v of [null,1,'bad',{},[],{...tape,ver:PF.journal.VERSION+1},{...tape,ticks:tape.ticks+1},{...tape,runs:[[5,-1,0,1,13]]}]){
    assert.equal(PF.journal.valid(v),false);
  }
  tape.summary='old ruleset';press(g,'watch',0);press(g,'play_speed');press(g,'play_speed');
  wait(g,tape.ticks);assert.ok(g.replay.ended&&!g.replay.ok);
  assert.ok(draw(g).some(z=>z[0]==='label'&&z[1].includes('INCOMPATIBLE')));
});

test('save decoder retains valid settings, counters and scores while isolating damaged controls and tapes',()=>{
  const g=make();
  assert.equal(A.restore(g,null),false);
  assert.equal(A.restore(g,{version:42}),false);
  const saved=JSON.parse(JSON.stringify(g.cfg));
  saved.keys[1]=[null];
  saved.pads[0][1]=saved.pads[0][0];
  saved.pad.alpha={P:41,K:205,unknown:63};
  saved.pad.coords={P:[526,311]};
  saved.pad.stored={six:{alpha:{MP:56},coords:{P:'bad'},space:105}};
  saved.pad.sense=101;saved.pad.dead=-2;saved.pad.size={P:4500};saved.pad.mirror=true;
  saved.level=8;saved.calm=true;saved.music=41;saved.quality={'value':3};
  saved.recognition=[[4,3],[1,3],{},[0,-1]];
  const record={a:0,b:2,arena:1,p:[1,2],mode:'cpu',win:1,seconds:36};
  saved.history=[null,0,{},'bad',{...record,a:50},{...record,win:0},{...record,tape:{ver:1,ticks:3,runs:['?']}}];
  assert.ok(A.restore(g,saved));
  assert.deepEqual(g.cfg.history,[record]);
  assert.deepEqual(g.cfg.recognition.slice(0,4),[[0,0],[1,3],[0,0],[0,0]]);
  assert.ok(g.cfg.recognition.slice(4).every(x=>x[0]===0&&x[1]===0));
  assert.equal(g.cfg.level,1);assert.equal(g.cfg.quality,1);assert.ok(g.cfg.calm);assert.equal(g.cfg.music,41);
  assert.equal(g.cfg.pad.dead,23);assert.equal(g.cfg.pad.sense,101);assert.ok(g.cfg.pad.mirror);
  assert.deepEqual(g.cfg.pad.coords,{});assert.deepEqual(g.cfg.pad.alpha,{P:41});
  assert.deepEqual(g.cfg.pads[0],A.DEFAULT_PAD);assert.deepEqual(g.cfg.keys[1],A.DEFAULT_KEYS[1]);
  T.use_profile(g.cfg.pad,1,false);assert.equal(g.cfg.pad.alpha.MP,56);
  assert.ok(!A.crowded(g.cfg.pad));press(g,'history');draw(g);
});

test('each arcade route and guide uses kit-specific tactics, powers, episodes and closing text',()=>{
  const g=make(),seen=new Set();
  press(g,'help');
  for(let i=0;i<4;i++){
    const k=g.db[i].kit;
    for(let j=0;j<3;j++){
      press(g,'guide_tab',j);const ops=draw(g);
      assert.ok(ops.some(o=>o[1]===k.name));
      if(j===2)assert.ok(ops.some(o=>o[1]===k.strategy[0]));
      seen.add(k.episodes[j]);
    }
    seen.add(k.closing);press(g,'book',1);
  }
  assert.equal(seen.size,16);
  press(g,'back');fight(g,'arcade');
  A.pause(g);press(g,'help');press(g,'guide_tab',1);press(g,'back');assert.equal(g.screen,'pause');
});

test('each super shows all four of its own illustrations through charge, contact and release',()=>{
  for(const id of [0,1,2,3]){
    const g=make();
    g.mode='training';g.pick=[id,(id+1)%4];A.start(g);
    wait(g,91);
    const [a,b]=g.s.fighters;
    a.x=1400;b.x=1640;a.meter=100;
    const frames=new Set();
    for(let t=0;t<130;t++){
      A.tick(g,t?0:C.X,0);
      A.draw(new Proxy({image(name,cell){
        if(name!=='finales')return;
        const index=g.atlas.finales.indexOf(cell);
        assert.equal(Math.floor(index/4),id);
        frames.add(index%4);
      }},{get:(v,key)=>v[key]||(()=>{})}),g);
    }
    assert.deepEqual([...frames].sort(),[0,1,2,3],g.db[id].kit.name);
  }
});

test('the identity markers remain in front of the discharge and clear of its caption',()=>{
  const g=make();g.mode='training';g.pick=[2,3];A.start(g);
  wait(g,100);wait(g,67,C.X);
  const ops=draw(g);
  const flare=ops.findLastIndex(o=>o[0]==='image'&&o[1]==='finales');
  assert.ok(flare>0);
  for(const side of ['J1','CPU']){
    const tag=ops.findIndex(o=>o[0]==='label'&&o[1]===side&&o[3]>60);
    assert.ok(tag>flare);assert.ok(ops[tag][3]>=130);
  }
  A.pause(g);press(g,'settings');press(g,'section',2);press(g,'credits');
  assert.ok(draw(g).some(o=>o[0]==='label'&&o[1].includes('godotengine.org/license')));
  press(g,'back');assert.equal(g.section,2);press(g,'back');assert.equal(g.screen,'pause');
});

test('all 16 specials use their own art from both sides at every graphics level',()=>{
  const distinct=new Set();
  for(const id of [0,1,2,3])for(const slot of [0,1,2,3]){
    for(const side of [0,1])for(const quality of [0,1,2,3]){
      const g=make();g.mode='local';g.pick=[id,id];g.cfg.quality=quality;
      A.start(g);wait(g,91);
      const attack=C.S|[0,side?C.L:C.R,side?C.R:C.L,C.D][slot];
      wait(g,1,side?0:attack,side?attack:0);
      const m=g.db[id].book['s'+slot];
      wait(g,m.start+1);
      assert.equal(g.s.fighters[side].move,'s'+slot);
      const icons=draw(g).filter(o=>o[0]==='image'&&o[1]==='techniques');
      assert.ok(icons.length,[id,slot,side,quality].join(','));
      const ix=id*4+slot;
      for(const icon of icons){
        assert.equal(icon[2],g.atlas.techniques[ix]);
        if(m.tag!=='spin')assert.equal(icon[7],side===1);
        assert.ok(icon[5]>=1&&icon[6]>=1);
        distinct.add(icon[2]);
      }
    }
  }
  assert.equal(distinct.size,16);
});

test('all 125 guided situations demonstrate the move, then require an actual player input and save per participant',()=>{
  const g=make();press(g,'help');
  for(let id=0;id<g.db.length;id++){
    assert.equal(g.guide,id);
    for(let slot=0;slot<5;slot++){
      const old=g.cfg.drills[id];
      press(g,'drill',slot);
      let demonstrated=false;
      for(let t=0;t<180&&g.drill.demo;t++){
        A.tick(g,C.X|C.P|C.R,C.G);
        if(g.drill.success)demonstrated=true;
        if(t===42)draw(g);
      }
      assert.ok(demonstrated,'missing example '+id+' '+slot);
      assert.equal(g.drill.demo,false);assert.equal(g.cfg.drills[id],old);
      assert.equal(g.s.ticks,0);assert.equal(g.s.fighters[1].hp,1000);
      wait(g,74);
      const margin=(id%2)*70;
      const pad=g.cfg.pad;pad.mirror=!!(slot%2);A.layout(g,margin,margin);
      T.use_profile(pad,(id+slot)%3,slot%2===0);
      const points=T.layout(pad,margin);
      if([1,2,3].includes(slot)){
        const [dx,dy]=[[0,0],[32,0],[-32,0],[0,32]][slot];
        A.pointer(g,1,18,points[0][0]+dx,points[0][1]+dy,true);
      }
      const btn=points[slot===4?5:3];
      A.pointer(g,1,25,btn[0],btn[1],true);A.tick(g,0,0);
      A.pointer(g,0,25,0,0,true);A.pointer(g,0,18,0,0,true);
      wait(g,118);assert.equal(g.screen,'mastered',id+' '+slot);
      assert.equal(g.cfg.drills[id],old|(1<<slot));
      press(g,'drill_back');assert.equal(g.screen,'guide');
    }
    press(g,'book',1);
  }
  assert.deepEqual(g.cfg.drills,Array(25).fill(31));assert.equal(g.cfg.history.length,0);
  const second=make();A.restore(second,JSON.parse(JSON.stringify(g.cfg)));
  assert.deepEqual(second.cfg.drills,g.cfg.drills);
  A.restore(second,{version:1,drills:[-1,256,8,'oops']});assert.deepEqual(second.cfg.drills,[0,0,8,0,...Array(21).fill(0)]);
});

test('sandboxed drills retain CPU decisions, live scores and all previous recording frames in a paused duel',()=>{
  const g=make();fight(g,'cpu',3,1);wait(g,359,C.L);
  A.pause(g);press(g,'help');
  const original=JSON.stringify([g.s,g.tape,g.cpu,g.pick,g.stage,g.mode,g.cfg.history]);
  press(g,'drill',2);wait(g,45);
  A.interrupt(g);assert.equal(g.screen,'pause');
  press(g,'practice');wait(g,24);A.tick(g,C.P,0);wait(g,101);
  assert.equal(g.cfg.drills[3],0);assert.equal(g.screen,'fight');
  A.pause(g);press(g,'demo');wait(g,28);A.pause(g);press(g,'settings');press(g,'back');press(g,'drill_back');
  assert.equal(g.screen,'guide');assert.equal(g.guide,3);
  press(g,'back');assert.equal(g.screen,'pause');
  assert.equal(JSON.stringify([g.s,g.tape,g.cpu,g.pick,g.stage,g.mode,g.cfg.history]),original);
  const tick=g.s.ticks;press(g,'pause');wait(g,36);assert.equal(g.s.ticks,tick+1);
});

test('the first and last highlighted training inputs match the engine for all timed drills at 60 Hz',()=>{
  for(let id=0;id<25;id++)for(const slot of [2,3]){
    if(slot===2&&!B.counters(make().db[id].book.s2))continue;
    const g=make();press(g,'help');g.guide=id;press(g,'drill',slot);
    for(let frame=1;frame<=132;frame++){
      A.action(g,'practice');wait(g,frame-1);
      const expected=g.drill.first<=frame&&frame<=g.drill.last;
      if([g.drill.first-1,g.drill.first,g.drill.last,g.drill.last+1].includes(frame))
        assert.equal(draw(g).some(o=>o[0]==='label'&&o[1].includes('¡Ahora!')),expected);
      A.tick(g,C.S|(slot===2?C.L:C.D),0);
      for(let n=0;n<25&&!g.drill.success;n++)A.tick(g,0,0);
      assert.equal(g.drill.success>0,expected,[id,slot,frame].join('/'));
    }
  }
});

test('reduced motion removes ambient movement and rapid sweeps without changing combat or its cues',()=>{
  const g=make();g.cfg.calm=true;
  const home=draw(g);
  wait(g,97);assert.deepEqual(draw(g),home);
  for(let id=0;id<4;id++){
    const normal=make();normal.mode='training';normal.pick=[id,(id+1)%4];A.start(normal);wait(normal,91);
    normal.s.fighters[0].x=1400;normal.s.fighters[1].x=1640;
    const calm=structuredClone(normal);calm.cfg.calm=true;
    const frozen=draw(calm);calm.motion+=94;
    assert.deepEqual(draw(calm),frozen);
    let light=0,full=0,called=false,illustrated=false;
    for(let i=0;i<120;i++){
      for(const v of [calm,normal])A.tick(v,i===0?C.X:0,0);
      assert.deepEqual(calm.s,normal.s);
      const ops=draw(calm);
      light+=ops.length;full+=draw(normal).length;
      if(ops.some(o=>o[0]==='label'&&o[1]===calm.db[id].kit.titles[4]))called=true;
      if(ops.some(o=>o[0]==='image'&&o[1]==='finales'))illustrated=true;
    }
    assert.ok(called&&illustrated);
    assert.ok(light<full*0.9,'reduced motion still rendering too many effects');
  }
});

test('optional throw and taunt controls work with one thumb, movement and either handedness',()=>{
  for(const profile of [0,1,2])for(const mirror of [false,true])for(const margin of [0,20,37,60,80]){
    const g=make(),pad=g.cfg.pad;A.layout(g,margin,margin);
    pad.profile=profile;pad.mirror=mirror;
    const n=profile===1?11:7;
    assert.equal(T.layout(pad,margin).length,n);
    press(g,'settings');press(g,'toggle','extras');assert.equal(pad.extras,true);
    assert.equal(A.placement_issue(pad),'');
    const pts=T.layout(pad,margin);
    assert.equal(pts.length,n+2);
    for(let i=0;i<pts.length;i++){
      const [x,y,r]=pts[i];assert.equal(T.nearest(pts,x,y),i);
      assert.ok(x-r>=-margin&&x+r<=640+margin&&y-r>=0&&y+r<=360);
    }
    press(g,'back');fight(g,'training',0,2);A.action(g,'lab');draw(g);
    for(const [x,y,w,h] of g.hot)for(const [px,py,r] of pts){
      assert.ok(Math.hypot(Math.max(0,x-px,px-x-w),Math.max(0,y-py,py-y-h))>r+3);
    }
    for(const [idx,move,mask] of [[n,'throw',C.THROW],[n+1,'show',C.SHOW]]){
      A.action(g,'position');draw(g);
      A.pointer(g,1,21,pts[0][0]+32,pts[0][1],true);
      A.pointer(g,1,39,pts[idx][0],pts[idx][1],true);
      assert.equal(g.touch.pressed,C.R|mask);
      A.tick(g,0,0);assert.equal(g.s.fighters[0].move,move);
      A.pointer(g,0,39,-100,-100,true);assert.equal(g.touch.pressed,C.R);
      A.pointer(g,3,21,-100,-100,true);assert.equal(g.touch.pressed,0);
    }
    const clone=make();assert.equal(A.restore(clone,structuredClone(g.cfg)),true);
    assert.deepEqual(T.layout(clone.cfg.pad,margin),pts);
  }
});

test('touch shortcuts keep a distinct saved layout per style, reject conflicts and preserve the normal controls',()=>{
  const g=make(),p=g.cfg.pad;
  press(g,'settings');press(g,'toggle','extras');press(g,'edit');
  const at=T.layout(p)[7];
  A.pointer(g,1,19,at[0],at[1],true);A.pointer(g,2,19,365,249,true);A.pointer(g,0,19,365,249,true);
  press(g,'adjust',['alpha',-1]);press(g,'adjust',['size',1]);press(g,'save_layout');
  assert.equal(p.alpha.A,62);assert.equal(p.size.A,105);assert.deepEqual(p.coords.A,[365,249]);
  press(g,'adjust',['profile',1]);assert.equal(T.layout(p).length,11);
  press(g,'toggle','extras');assert.equal(T.layout(p).length,13);
  press(g,'adjust',['profile',-1]);assert.deepEqual(T.layout(p)[7].slice(0,2),[365,249]);
  press(g,'toggle','extras');assert.equal(T.layout(p).length,7);
  p.coords.P=[365,249];press(g,'toggle','extras');
  assert.equal(p.extras,false);assert.ok(g.notice>0);assert.deepEqual(p.coords.P,[365,249]);
  assert.equal(A.placement_issue(p),'');
});

test('two-sided contact, parry, block and takeoff expose four distinct timing cells at any quality',()=>{
  for(const quality of [0,1,2,3])for(const [row,kind] of ['hit','block','parry','jump'].entries())for(const side of [0,1]){
    const g=make();g.mode='local';g.cfg.quality=quality;A.start(g);
    wait(g,91);wait(g,29,C.R,C.L);
    const seen=new Set();
    for(let tick=0;tick<26;tick++){
      const inputs=[kind==='jump'?C.U:C.MP,kind==='block'||(kind==='parry'&&tick>=7)?C.G:0];
      A.tick(g,...(side?inputs.reverse():inputs));
      const fx=g.fx.find(e=>e.kind===kind);
      if(!fx||![0,2,6,11,15].includes(fx.age))continue;
      const cells=draw(g).filter(op=>op[1]==='impact');
      assert.equal(cells.length,1);
      const [, ,cut,,top,width,height,flipped,opacity]=cells[0];
      assert.equal(flipped,kind==='parry'?!side:!!side);
      assert.ok(width>0&&height>0&&opacity>0&&opacity<=1);
      if(kind==='jump')assert.equal(top+height,PF.arena.BASELINE+1);
      const frame=[0,2,6,11].filter(t=>t<=fx.age).length-1;
      seen.add(frame);
      assert.deepEqual(cut,PF_ASSETS.atlas.impact[row*4+frame]);
      if(quality===1){
        g.cfg.calm=true;
        const stills=draw(g).filter(op=>op[1]==='impact');
        assert.equal(stills.length,row===3?0:1);
        if(row!==3){
          assert.deepEqual(stills[0][2],PF_ASSETS.atlas.impact[row*4]);
          assert.ok(Math.max(stills[0][5],stills[0][6])<=33);
        }
        g.cfg.calm=false;
      }
    }
    assert.equal(seen.size,4);
    assert.equal(draw(g).filter(op=>op[1]==='impact').length,0);
  }
});

test('the 125 real inputs each release a distinct two-stage sound at the active tick',()=>{
  assert.deepEqual(Object.keys(PF_ASSETS.effects).sort(),[...PF.cues.SAMPLES].sort());
  const unique=new Set();
  for(let actor=0;actor<25;actor++)for(const [slot,input] of [C.S,C.S|C.R,C.S|C.L,C.S|C.D,C.X].entries()){
    const g=make();g.mode='training';g.pick=[actor,(actor+1)%4];A.start(g);
    wait(g,92);
    g.sounds.length=0;
    const m=g.db[actor].book[slot===4?'super':'s'+slot];
    A.tick(g,input,0);
    assert.equal(g.sounds[0][0],slot===4?'super':'power');
    wait(g,m.start-1);
    const call=slot===4&&g.db[actor].kit.voice;
    assert.equal(g.sounds.length,call?2:1,m.tag);
    if(call){
      assert.deepEqual(g.sounds[1],[call,100,100,g.sounds[0][3]]);
      if(call==='ahora')assert.equal(m.start,24);
    }
    A.tick(g,0,0);
    const release=g.sounds[call?2:1];
    const recipe=PF.cues.TECHNIQUES[m.tag].slice(1);
    if(slot===4)recipe[2]=call?29:96;
    assert.deepEqual(release.slice(0,3),recipe);
    assert.equal(release[0],m.tag);assert.ok(Math.abs(release[3])<=50);
    assert.ok(g.s.events.some(e=>e.kind==='active'&&e.detail===m.tag));
    unique.add(JSON.stringify(g.sounds.slice(0,2)));
    wait(g,120);
    const voices=g.sounds.filter(c=>g.db.some(d=>d.kit.voice===c[0]));
    assert.deepEqual(voices.map(v=>v[0]),call?[call]:[]);
    for(const [id,pitch,level] of g.sounds){
      assert.ok(PF_ASSETS.effects[id],id);
      assert.ok(pitch>=50&&pitch<=190&&level>0&&level<=100);
    }
  }
  assert.equal(unique.size,125);
});

test('the leading pixel of each regular attack follows the collision data from either side, including a deployed platform',()=>{
  for(let id=0;id<4;id++)for(let seat=0;seat<2;seat++)for(const move of ['lp','mp','hp','lk','mk','hk','cp','ck','ap','ak'])for(const buff of id===3?[0,60]:[0]){
    const g=make();g.mode='local';g.pick=[id,id];A.start(g);
    const f=g.s.fighters[seat],m=g.db[id].book[move];
    f.move=move;f.age=m.start+1;f.mode='active';f.buff=buff;
    if(move[0]==='a')f.y=112;
    g.pan=seat?13.4:-23.1;
    const box=B.strike(g.db,f);
    const cut=PF_ASSETS.atlas.strokes[id*4+(move[1]==='k'?1:0)];
    const layers=draw(g);
    const shots=layers.filter(op=>op[1]==='strokes'&&op[2]===cut);
    assert.equal(shots.length,1,id+'/'+seat+'/'+move);
    const [, , ,x,y,w,h,flip,opacity]=shots[0];
    assert.equal(flip,seat===1);assert.equal(opacity,.72);
    const cel=PF.actors.pose(g,f);
    const [bx,by,bw,bh]=PF.actors.position(g,f,Math.round(g.pan),cel);
    assert.equal(flip?bx:bx+bw,box[flip?0:2]/4-64-Math.round(g.pan),[id,seat,move,buff].join('/'));
    assert.equal(by+bh,PF.arena.BASELINE-f.y/4);
    assert.equal((flip?x:x+w),box[flip?0:2]/4-64-Math.round(g.pan));
    const actor=PF.actors.STARS[PF.actors.index(g,f)];
    const height=g.atlas.actors[actor][cel][3];
    assert.ok(Number.isInteger(height));
    assert.ok(Math.abs(y+h/2-(by+bh-height))<=.5);
    assert.ok(layers.indexOf(shots[0])<layers.findIndex(op=>op[1]==='actor-'+actor));
  }
  for(let id=0;id<4;id++){
    const g=make();g.mode='local';g.pick=[id,0];A.start(g);wait(g,91);
    wait(g,6,C.U);
    const eye=draw(g).find(op=>op[1]==='strokes'&&op[2]===PF_ASSETS.atlas.strokes[4*id+2]);
    assert.equal(eye,undefined);
    assert.equal(PF.actors.pose(g,g.s.fighters[0]),29);
    wait(g,60);
    wait(g,1,C.G);
    assert.equal(PF.actors.pose(g,g.s.fighters[0]),7);
    assert.ok(draw(g).some(op=>op[1]==='strokes'&&op[2]===PF_ASSETS.atlas.strokes[4*id+2]&&op[8]>.25));
    A.tick(g,C.R,0);A.tick(g,0,0);A.tick(g,C.R,0);
    assert.ok(draw(g).some(op=>op[1]==='strokes'&&op[2]===PF_ASSETS.atlas.strokes[4*id+3]));
  }
});

test('duel profiles have a separate anonymous test with independent saved results and no identity hints',()=>{
  const orders=new Set();
  for(let seed=0;seed<24;seed++){
    const g=make();
    g.cfg.recognition.splice(0,4,[1,2],[1,1],[0,1],[1,1]);
    const prior=structuredClone(g.cfg.recognition);
    g.time=seed;A.action(g,'test_duel');
    orders.add(g.order.join());
    assert.equal(g.duel_test,true);
    for(const id of g.order){
      const {kit}=g.db[id];
      const ops=draw(g);
      const words=ops.filter(op=>op[0]==='label').map(op=>op[1]).join(' ').toUpperCase();
      for(const {kit:k} of g.db)for(const clue of [k.name,k.short,k.alias,k.country])assert.ok(!words.includes(clue.toUpperCase()));
      const imgs=ops.filter(op=>op[0]==='image');
      assert.equal(imgs.length,1);
      const [,key,crop]=imgs[0];
      assert.equal(key,'duel-'+kit.id);
      assert.deepEqual(crop,g.atlas[kit.id].profile);
      assert.equal(crop[2],crop[3]);
      assert.ok(crop[0]+crop[2]<=g.atlas[kit.id].duel[2]);
      assert.ok(crop[1]+crop[3]<=g.atlas[kit.id].duel[3]);
      assert.ok(g.cfg.profiles.every(row=>row[1]===0));
      press(g,'reveal');
      assert.ok(draw(g).some(row=>row[1]===kit.name));
      press(g,'assess',id===0?1:0);
    }
    assert.equal(g.screen,'recognition');
    assert.deepEqual(g.cfg.profiles.slice(0,4),[[1,1],[0,1],[0,1],[0,1]]);
    assert.deepEqual(g.cfg.recognition,prior);
    press(g,'test_duel');press(g,'reveal');press(g,'assess',1);press(g,'back');
    const copy=make();
    assert.ok(A.restore(copy,JSON.parse(JSON.stringify(g.cfg))));
    assert.deepEqual(copy.cfg.profiles.slice(0,4),[[1,1],[0,1],[0,1],[0,1]]);
    assert.deepEqual(copy.cfg.recognition,prior);
    A.action(g,'test_art');
    assert.equal(g.duel_test,false);
  }
  assert.equal(orders.size,24);
  const g=make();
  assert.ok(A.restore(g,{version:1,profiles:[[1,0],[-1,2],[0,1000001],[2,2]]}));
  assert.deepEqual(g.cfg.profiles.slice(0,4),[[0,0],[0,0],[0,0],[2,2]]);
});

test('training rewind restores the last 120 ticks, then branches without stale effects, buttons or sounds',()=>{
  const state=g=>JSON.parse(JSON.stringify([g.s,g.cpu,g.fx,g.lab.inputs,g.lab.total,g.lab.damage,g.lab.gap,g.lab.combo,g.lab.key,g.lab.age,g.motion,g.pan,g.shake,g.film,g.caster]));
  for(let actor=0;actor<4;actor++)for(const dummy of [0,4]){
    const g=make();g.mode='training';g.pick=[actor,(actor+1)%4];A.start(g);
    g.dummy=dummy;A.action(g,'position');wait(g,12);
    assert.equal(g.rewind.length,0);
    A.action(g,'lab');
    const input=Array.from({length:165},(_,i)=>[C.X,C.R,C.P,C.HK,C.G,C.L,C.D,C.S,C.MP,0][Math.floor(i/7)%10]);
    const past=[state(g)],events=[];
    for(const mask of input){
      g.sounds.length=0;A.tick(g,mask,0);
      past.push(state(g));events.push(structuredClone(g.sounds));
    }
    assert.equal(g.rewind.length,120);
    const [x,y]=T.layout(g.cfg.pad,g.margin)[1];
    A.pointer(g,1,45,x,y,true);
    assert.equal(g.touch.pressed,C.P);
    press(g,'rewind',1);
    assert.equal(g.touch.pressed,0);assert.equal(g.haptic,0);
    assert.deepEqual(state(g),past[164]);
    assert.deepEqual(g.sounds.map(s=>s[0]),['menu']);
    wait(g,35);assert.equal(g.s.ticks,past[164][0].ticks);
    for(const step of [134,104,74,45]){
      press(g,'rewind',30);
      assert.deepEqual(state(g),past[step]);
      assert.equal(g.lab.rate,3);
    }
    assert.equal(g.rewind.length,0);
    press(g,'rewind',30);
    assert.deepEqual(state(g),past[45]);
    for(let i=45;i<input.length;i++){
      A.action(g,'frame');g.sounds.length=0;A.tick(g,input[i],0);
      assert.deepEqual(state(g),past[i+1]);
      assert.deepEqual(g.sounds,events[i]);
    }
    press(g,'position');assert.equal(g.rewind.length,0);
    press(g,'frame');wait(g,1,C.P);assert.equal(g.s.fighters[0].move,'lp');
    press(g,'rewind',1);press(g,'frame');wait(g,1,C.K);
    assert.equal(g.s.fighters[0].move,'lk');
    press(g,'rewind',1);assert.equal(g.s.fighters[0].move,'');
    press(g,'frame');wait(g,1,C.S);assert.equal(g.rewind.length,1);
    A.action(g,'lab');assert.equal(g.rewind.length,0);
    assert.deepEqual(g.cfg.history,[]);
  }
});

test('psychic suspension and discharge keep the large vortex behind both faces and the contact in front',()=>{
  for(const seat of [0,1])for(const other of [0,1,2,3])for(const calm of [false,true]){
    const g=make();g.mode='local';g.cfg.calm=calm;g.pick=seat?[other,2]:[2,other];
    A.start(g);wait(g,99);g.s.fighters[seat].meter=100;
    const ids=g.pick.map((_,s)=>'actor-'+PF.actors.fighter(g,s).id);
    for(let frame=1;frame<=70;frame++){
      A.tick(g,seat?0:C.X,seat?C.X:0);
      if(![42,67].includes(frame))continue;
      const ops=draw(g),layers=ops.map((op,i)=>[op,i]).filter(([op])=>op[0]==='image');
      const bodies=layers.filter(([op])=>ids.includes(op[1])).map(([,i])=>i);
      const back=layers.filter(([op])=>op[1]==='finales'&&op[5]>=130);
      assert.equal(bodies.length,2);
      assert.ok(back.length>0&&back.every(([,i])=>i<bodies[0]));
      const front=layers.filter(([op,i])=>i>bodies[1]&&op[1]==='sparks'&&op[5]>=40);
      assert.ok(front.length>0);
      assert.ok(front.every(([op])=>op[5]<=55));
    }
  }
});

test('sky and pavement cover new safe-area margins through both camera extremes',()=>{
  for(const screen of [[874,402,62,0,62,21],[844,390,48,0,19,20],[1024,768,0,24,0,20],[667,375,22,0,22,12],[960,420,0,0,40,15]])for(const stage of [0,1])for(const pan of [-60,60]){
    const g=make();g.mode='local';g.stage=stage;A.start(g);A.fit(g,...screen);g.pan=pan;
    const ops=draw(g);
    const layers=ops.filter(op=>op[0]==='image'&&op[1]===['quito','mayo'][stage]);
    assert.equal(layers.length,2);
    const [sky,street]=layers;
    assert.equal(sky[4],-g.above);
    assert.equal(sky[4]+sky[6],street[4]);assert.equal(street[4]+street[6],360+g.below);
    for(const [, ,crop,x,,width] of layers){
      assert.ok(crop[1]>=0&&crop[1]+crop[3]<=887);
      assert.ok(x<=-g.border&&x+width>=640+g.border);
    }
    for(const op of ops.filter(op=>op[0]==='image'&&op[1].startsWith('duel-')))assert.equal(op[5],op[6]);
  }
});

test('all menu targets can be reached with directional navigation from any other target',()=>{
  const g=make();
  for(const screen of ['home','ready','select','stage','settings','guide','bind','pause','edit','history']){
    for(let page=0;page<(['settings','guide'].includes(screen)?3:screen==='bind'?2:1);page++){
      A.go(g,screen);
      g.section=g.guide_tab=g.bind_page=page;draw(g);
      const graph=g.hot.map((b,i)=>[12,13,14,15].map(code=>{
        g.focus=i;A.steer(g,code);
        return g.focus;
      }));
      for(let i=0;i<graph.length;i++){
        const visited=new Set([i]);
        for(const start of visited)graph[start].forEach(n=>visited.add(n));
        assert.equal(visited.size,graph.length,screen+' page '+page+' origin '+i);
      }
    }
  }
  A.go(g,'select',1);draw(g);A.steer(g,12);assert.equal(g.focus,21);
  A.steer(g,12);assert.equal(g.focus,16);
  g.capture=3;A.steer(g,14);assert.equal(g.focus,16);
});

test('one shared keyboard never fires both players after remapping or loading an old layout',()=>{
  const g=make();
  g.capture=4;A.remap(g,'1');assert.equal(g.cfg.keys[1][4],'J');
  g.device=1;g.capture=10;A.remap(g,'N');assert.equal(g.cfg.keys[0][12],'7');
  assert.equal(new Set(g.cfg.keys.flat()).size,30);
  const saved=structuredClone(g.cfg);
  assert.ok(A.restore(g,saved));assert.deepEqual(g.cfg.keys,saved.keys);
  const layout=structuredClone(A.DEFAULT_KEYS);
  layout[0][4]='1';layout[0][5]='3';layout[0][7]='0';
  assert.ok(A.restore(g,{version:1,keys:layout}));
  assert.deepEqual(g.cfg.keys[0],layout[0]);assert.equal(new Set(g.cfg.keys.flat()).size,30);
  assert.deepEqual(g.cfg.pads[0],g.cfg.pads[1]);
  assert.ok(A.restore(g,{version:1,keys:[layout[0],layout[0]]}));
  assert.equal(new Set(g.cfg.keys.flat()).size,30);
});

test('quick match waits for confirmation, permits practice and challenges the same CPU on request',()=>{
  for(let id=0;id<4;id++){
    const g=make();A.matchup(g,id);
    assert.equal(g.screen,'ready');assert.deepEqual(g.pick,[id,id^1]);assert.equal(g.stage,id>>1);
    const opening=JSON.stringify(g.s);wait(g,200);assert.equal(JSON.stringify(g.s),opening);
    const cover=draw(g);assert.equal(cover.filter(x=>x[0]==='image'&&x[1].startsWith('actor-')).length,2);
    press(g,'warmup');assert.ok(g.s.practice);wait(g,121);
    assert.equal(g.mode,'training');A.pause(g);press(g,'challenge');
    assert.equal(g.screen,'fight');assert.equal(g.mode,'cpu');assert.equal(g.s.practice,false);
    assert.deepEqual(g.s.fighters.map(f=>f.id),[id,id^1]);assert.equal(g.s.ticks,0);
    wait(g,210);assert.equal(g.s.clock<5940,true);
    A.matchup(g,id);press(g,'challenge');assert.equal(g.mode,'cpu');
    A.matchup(g,id);press(g,'mode','cpu');assert.equal(g.screen,'select');assert.equal(g.focus,id);
    A.matchup(g,id);press(g,'home');assert.equal(g.screen,'home');
    A.matchup(g,-1);assert.equal(g.screen,'home');
  }
});

test('jab range advice matches the strict collision boundary for 16 pairings in both directions',()=>{
  const g=make(),Lab=PF.training;
  for(let id=0;id<4;id++)for(let vs=0;vs<4;vs++)for(const facing of [1,-1]){
    for(const boost of id===3?[0,80]:[0]) for(const mode of ['idle','guard','crouch']){
      const [a,b]=B.create(id,vs,false,false).fighters;
      a.face=facing;a.x=1536;a.buff=boost;b.face=-facing;b.mode=mode;
      let last=-1;
      for(let distance=208;distance<=490;distance++){
        b.x=a.x+facing*distance;
        const gap=Lab.jab_gap(g.db,a,b);
        const forecast={...a,mode:'active',move:'lp'};
        assert.equal(gap===0,B.candidate(g.db,forecast,b)==='lp',[id,vs,facing,mode,distance,boost].join('/'));
        if(gap===-1){
          assert.ok(mode==='crouch'&&id!==3&&vs===3);
          forecast.x=b.x-facing*208;
          assert.equal(B.candidate(g.db,forecast,b),'');
          continue;
        }
        assert.ok(gap>=last);last=gap;
        forecast.x+=gap*4*facing;
        assert.equal(B.candidate(g.db,forecast,b),'lp');
        if(gap>0){
          forecast.x-=4*facing;assert.equal(B.candidate(g.db,forecast,b),'');
        }
      }
      b.inv=1;assert.equal(Lab.jab_gap(g.db,a,b),-1);
    }
  }
});

test('training prompt follows bindings, confirmed hits and full move names with no extra prompts in the lab',()=>{
  const g=make();g.cfg.pad.touch=false;
  g.cfg.keys[0][4]='Z';g.cfg.keys[0][1]='V';A.matchup(g,0,true);wait(g,105);
  const labels=()=>draw(g).filter(x=>x[0]==='label').map(x=>x[1]);
  assert.ok(labels().includes('AVANZA   /   V'));wait(g,60,C.R);wait(g,1);
  assert.ok(labels().includes('Pulsa Z para golpear'));wait(g,6,C.P);
  assert.ok(labels().includes('Repite Z para encadenar'));
  A.action(g,'lab');assert.ok(!labels().includes('Repite Z para encadenar'));
  A.matchup(g,2,true);wait(g,101);wait(g,2,C.S);
  assert.ok(labels().includes('ONDA SABATINA'));
});

test('physical touch check covers every profile, handedness, joystick type and shortcut set',()=>{
  for(const profile of [0,1,2])for(const mirror of [false,true])for(const extra of [0,70]){
    for(const floating of [false,true])for(const extras of [false,true]){
      const g=make();Object.assign(g.cfg.pad,{profile,mirror,floating,extras,touch:false});
      A.layout(g,extra,extra);
      press(g,'settings');press(g,'section',1);press(g,'test_pad');
      const st=g.trial,points=T.layout(g.cfg.pad,extra);
      const pressSlot=(i,id=i+99)=>A.pointer(g,1,id,points[i][0],points[i][1],true);
      const release=i=>A.pointer(g,0,i+99,-60,-60,true);
      const stick=(x,y)=>A.pointer(g,2,99,points[0][0]+x*38,points[0][1]+y*38,true);
      const saved=JSON.stringify(g.cfg);
      pressSlot(0);
      for(let i=0;i<8;i++)stick(Math.cos(i*Math.PI/4),Math.sin(i*Math.PI/4));
      assert.equal(st.directions,8);assert.ok(st.rest);release(0);
      assert.equal(st.seen,255);assert.equal(st.rest,false);
      for(let i=1;i<points.length;i++){
        if(i===6)continue;
        pressSlot(i);release(i);
      }
      const done=st.task;
      assert.equal(done,points.length-2);
      // Rolling a finger over the two buttons cannot qualify.
      pressSlot(1);release(1);pressSlot(2);release(2);
      assert.equal(st.task,done);
      pressSlot(1);pressSlot(2);release(2);release(1);
      pressSlot(4);pressSlot(0);stick(0,1);release(0);release(4);
      pressSlot(0);stick(1,0);pressSlot(3);release(3);release(0);
      pressSlot(0);stick(0,-1);pressSlot(2);release(2);release(0);
      assert.equal(st.task,st.tasks.length);assert.equal(st.peak,2);
      assert.equal(st.misses,0);assert.equal(st.other,0);
      assert.ok(draw(g).some(op=>op[0]==='label'&&op[1]==='Pulsa pausa para terminar'));
      pressSlot(6);assert.equal(g.screen,'pad_report');assert.equal(g.touch.pressed,0);
      assert.ok(draw(g).some(op=>op[0]==='label'&&op[1]==='Prueba completa'));
      assert.equal(JSON.stringify(g.cfg),saved);
      press(g,'test_pad');assert.equal(g.trial.peak,0);pressSlot(1);release(1);
      A.pointer(g,1,39,319,131,true);A.interrupt(g);
      assert.equal(g.trial.other,1);assert.equal(g.trial.misses,1);assert.equal(g.trial.interruptions,1);
      press(g,'pad_report');press(g,'edit');assert.equal(g.screen,'edit');assert.deepEqual(g.trial,{});
    }
  }
});

test('a paused match survives touch calibration, including the layout editor',()=>{
  const g=make();fight(g,'cpu');wait(g,159);A.pause(g);
  const frozen=structuredClone(g.s);
  press(g,'settings');press(g,'section',1);press(g,'test_pad');
  A.pointer(g,1,92,120,273,true);A.pointer(g,1,94,588,292,true);
  A.pointer(g,3,92,100,265,true);assert.equal(g.touch.pressed,C.P);
  wait(g,180);A.interrupt(g);press(g,'pad_report');press(g,'back');press(g,'back');
  assert.equal(g.screen,'pause');assert.deepEqual(g.s,frozen);
  press(g,'pause');wait(g,42);assert.ok(g.s.ticks>frozen.ticks);assert.equal(g.s.fighters[0].pad.held,0);
});

test('the pause panel measures irregular frame intervals and inputs separately without changing combat',()=>{
  const g=make(),reference=make(),M=PF.pacing;
  g.cfg.fps=true;A.matchup(g,2,true);A.matchup(reference,2,true);
  wait(g,91);wait(reference,91);
  let now=1e6;M.frame(g,now);
  for(let n=0;n<250;n++){
    const key=n%10===0?C.S:0;
    if(key){M.press(g,now);M.press(g,now+500)}
    now+=n%10===0?39000:14000;
    M.before_step(g,now);
    wait(g,1,key);wait(reference,1,key);
    M.frame(g,now);
  }
  assert.deepEqual(g.s,reference.s);
  A.pause(g);
  const rate=Math.round(240e6/(24*39000+216*14000));
  assert.deepEqual(g.report[0],[240,140,390,24,rate,rate]);
  assert.deepEqual(g.report[1].slice(0,4),[25,390,390,25]);
  assert.ok(draw(g).some(op=>op[0]==='label'&&op[1]==='P95   39.0 ms'));
  M.frame(g,now+10e6);assert.equal(g.metrics.clock,-1);
  A.pause(g);wait(g,45);M.frame(g,now+13e6);
  assert.deepEqual(M.summary(g.metrics.frames),g.report[0]);
  A.action(g,'lab');A.action(g,'speed');M.press(g,now+14e6);
  M.frame(g,now+16e6);assert.equal(g.metrics.clock,-1);assert.equal(g.metrics.pending,-1);
  A.action(g,'adjust',['quality',1]);assert.equal(g.metrics.frames.length,0);
  assert.equal(M.summary([[10000,1],[7000,1],[20000,1]])[1],100);
});

test('round cues remain behind the duel, follow the timer and honour reduced motion',()=>{
  const g=make();g.mode='local';A.start(g);
  const capture=(line,row)=>{
    const ops=draw(g),strips=ops.filter(o=>o[1]==='ribbons');
    assert.equal(strips.length,2);assert.deepEqual(strips.map(o=>!!o[7]),[false,true]);
    assert.equal(strips[0][3]+strips[0][5],320);assert.equal(strips[1][3],320);
    assert.ok(strips.every(o=>o[2]===g.atlas.ribbons[row]));
    assert.ok(ops.findIndex(o=>o[0]==='label'&&o[1]===line)>-1,line);
    assert.ok(ops.indexOf(strips[1])<ops.findIndex(o=>o[0]==='image'&&o[1].startsWith('actor-')));
    return strips[0][5];
  };
  const small=capture('RONDA 1',0);wait(g,4);assert.ok(capture('RONDA 1',0)>small);
  g.cfg.calm=true;const fixed=capture('RONDA 1',0);wait(g,19);assert.equal(capture('RONDA 1',0),fixed);
  wait(g,42);capture('¡ACCIÓN!',1);
  wait(g,30);assert.ok(!draw(g).some(o=>o[1]==='ribbons'));
  g.s.fighters[1].hp=0;wait(g,1);capture('K.O.',2);
  wait(g,52);capture('GANA J1',3);wait(g,65);capture('RONDA 2',0);
  wait(g,82);g.s.clock=1;wait(g,1);capture('EMPATE',2);
  wait(g,60);capture('EMPATE',2);
  wait(g,139);g.s.clock=1;g.s.fighters[0].hp=999;wait(g,1);capture('TIEMPO',2);
  wait(g,52);capture('GANA J2',3);
});

test('Each lasso only closes on contact, follows the victim and releases after the freeze',()=>{
  const info=PF_ASSETS.atlas.grapples;
  assert.equal(new Set(info.map(r=>r.join(','))).size,16);
  const asset=fs.readFileSync('assets/fx/grapples.png');
  const width=asset.readUInt32BE(16),height=asset.readUInt32BE(20);
  for(const [x,y,w,h] of info)assert.ok(x>=0&&y>=0&&w>=160&&h>=160&&x+w<=width&&y+h<=height);
  for(let id=0;id<4;id++)for(const side of [0,1]){
    const start=(gap=52)=>{
      const g=make();g.mode='local';g.pick=[id,id];A.start(g);
      g.s.phase='fight';g.s.fighters[0].x=1360;g.s.fighters[1].x=1360+gap*4;
      return g;
    };
    const cuts=g=>draw(g).filter(op=>op[1]==='grapples');
    const stills=g=>draw(g).filter(op=>op[0]==='image'&&g.db.some(d=>d.kit.id===op[1]));
    const check=(g,phase)=>{
      const parts=cuts(g);assert.equal(parts.length,1);
      assert.equal(parts[0][2],info[id*4+phase]);assert.equal(parts[0][7],side===1);
      return parts[0];
    };
    const p=side?[0,C.THROW|C.R]:[C.THROW|C.L,0];
    const g=start(),initial=stills(g);
    A.tick(g,...p);check(g,0);
    wait(g,2);check(g,1);
    wait(g,2);check(g,2);
    assert.ok(g.s.freeze>0);
    const frames=[];
    while(g.s.freeze){A.tick(g,0,0);check(g,2)}
    for(let i=0;i<14;i++){
      A.tick(g,0,0);
      if(i>=1&&i<11)frames.push(check(g,3)[4]);
      assert.deepEqual(stills(g),initial);
    }
    assert.ok(frames[0]>frames[6]);assert.equal(cuts(g).length,0);
    const miss=start(116);A.tick(miss,...p);
    for(let i=0;i<22;i++){
      for(const op of cuts(miss))assert.ok(info.indexOf(op[2])%4<2);
      A.tick(miss,0,0);
    }
    const br=start();A.tick(br,C.THROW,C.THROW);wait(br,4);
    assert.equal(cuts(br).length,0);
    assert.ok(br.fx.some(e=>e.kind==='tech'));
  }
});

test('Replay format 1 keeps the original trajectory and format 2 keeps a queued reverse throw',()=>{
  const J=PF.journal;
  for(const version of [1,2,J.VERSION]){
    const g=make(),s=B.create(2,1,false,false);
    s.rules=version;s.fighters[0].x=1400;s.fighters[1].x=1600;
    s.freeze=3;
    const tape=J.empty(),initial=B.snapshot(s);
    for(let i=0;i<64;i++){
      const buttons=i===0?C.L|C.P|C.K:0;
      J.sample(tape,s,buttons,0);B.step(s,g.db,buttons,0);
    }
    assert.equal(tape.ver,version);assert.ok(J.valid(tape));
    assert.equal(s.fighters[0].x===1600,version>=2);
    initial.rules=J.VERSION;
    const replay=J.start({tape});while(J.resume_round(replay,initial,g.db)){}
    assert.deepEqual(initial,s);
  }
});

test('All three grapple exercises run from the basics tab with chords, optional A, mirrored and classic pads',()=>{
  for(const profile of [0,1,2])for(const mirror of [false,true])for(const extras of [false,true]){
    const g=make();
    const pad=g.cfg.pad;
    T.use_profile(pad,profile,true);pad.mirror=mirror;pad.extras=extras;
    A.layout(g,66,66);
    press(g,'help');press(g,'guide_tab',1);
    for(let id=0;id<g.db.length;id++){
      assert.equal(g.guide,id);
      for(let slot=5;slot<8;slot++){
        press(g,'drill',slot);
        let seen=false;
        for(let frame=0;frame<150&&g.drill.demo;frame++){
          A.tick(g,C.X,0);seen ||= g.drill.success>0;
          if(frame===37)draw(g);
        }
        assert.ok(seen&&!g.drill.demo);
        assert.equal(g.cfg.drills[id]&(1<<slot),0);
        wait(g,74);
        const pts=T.layout(pad,g.margin);
        if(slot===6)A.pointer(g,1,100,pts[0][0]-38,pts[0][1],true);
        for(const finger of extras?[pts.length-2]:[1,2]){
          A.pointer(g,1,finger,pts[finger][0],pts[finger][1],true);
        }
        A.tick(g,0,0);
        for(const finger of [1,2,100,pts.length-2])A.pointer(g,0,finger,0,0,true);
        wait(g,82);assert.equal(g.screen,'mastered');
        assert.ok(draw(g).some(op=>op[0]==='label'&&op[1]===PF.drill.title(g,slot)));
        press(g,'drill_back');assert.equal(g.guide_tab,1);
      }
      press(g,'book',1);
    }
    const restored=make();
    A.restore(restored,JSON.parse(JSON.stringify(g.cfg)));
    assert.deepEqual(restored.cfg.drills,Array(25).fill(224));
  }
});

test('The escape timing meter accepts only the nine real contact steps, including both edges',()=>{
  for(let id=0;id<4;id++)for(const extras of [false,true]){
    const g=make();g.cfg.pad.extras=extras;
    press(g,'help');g.guide=id;press(g,'guide_tab',1);press(g,'drill',7);
    const positions=T.layout(g.cfg.pad,0);
    const numbers=extras?[positions.length-2]:[1,2];
    const window=[];
    for(let frame=1;frame<=132;frame++){
      A.action(g,'practice');wait(g,frame-1);
      const expected=frame>=g.drill.first&&frame<=g.drill.last;
      if([70,71,79,80].includes(frame))assert.equal(draw(g).some(row=>row[0]==='label'&&row[1].includes('¡Ahora!')),expected);
      for(const j of numbers)A.pointer(g,1,j,positions[j][0],positions[j][1],true);
      A.tick(g,0,0);
      for(const j of numbers)A.pointer(g,0,j,0,0,true);
      wait(g,9);
      if(g.drill.success>0)window.push(frame);
    }
    assert.deepEqual(window,[71,72,73,74,75,76,77,78,79]);
  }
});

test('Eight story routes with distinct endings, victory checkpoints, actual power releases and chapter select',()=>{
  const panels=new Set(),targets=new Set();
  for(let hero=0;hero<4;hero++)for(let route=0;route<2;route++){
    const id=hero*2+route;
    let g=make();
    const foes=new Set();
    press(g,'mode','campaign');press(g,'fighter',hero);
    assert.equal(draw(g).filter(x=>x[1]==='editions').length,4);
    press(g,'cover',hero);press(g,'read',route);
    for(let i=0;i<3;i++){
      assert.equal(g.screen,'chapter');assert.equal(g.series,i);
      assert.equal(g.stage,PF.campaign.SCENES[id][i]);assert.ok((hero===1?[1,3]:[0,2]).includes(g.stage));assert.equal(g.pick[0],hero);
      assert.notEqual(g.pick[1],hero);foes.add(g.pick[1]);
      A.action(g,'chapter',3);assert.equal(g.series,i);
      const chapter=PF.campaign.ROUTES[id][i];
      assert.ok(draw(g).some(x=>x[1]===chapter[0]));panels.add(chapter[1]);
      press(g,'start');wait(g,90);
      const slot=g.chapter.slot;targets.add(hero+'-'+slot);
      g.s.fighters[0].meter=100;
      const cmd=[C.S,C.S|C.R,C.S|C.L,C.S|C.D,C.X][slot];
      A.tick(g,cmd,0);assert.equal(g.chapter.seal,false);
      wait(g,45);
      assert.ok(g.chapter.seal,hero+'/'+slot);
      const finish=win=>{
        Object.assign(g.s,{phase:'round_end',pause_ticks:1,winner:win,points:win===0?[2,0]:[0,2]});
        A.tick(g,0,0);assert.equal(g.screen,'result');
      };
      if(i===0){
        finish(1);assert.deepEqual(g.cfg.books[id],[0,0]);
        press(g,'retry');assert.equal(g.chapter.seal,false);
        wait(g,91);A.tick(g,cmd,0);wait(g,45);assert.ok(g.chapter.seal);
      }
      finish(0);
      assert.deepEqual(g.cfg.books[id],[i+1,(2<<i)-1]);
      assert.equal(g.cfg.history.at(-1).mode,'campaign');
      press(g,'chapter',i+1);
      const copy=make();assert.ok(A.restore(copy,JSON.parse(JSON.stringify(g.cfg))));
      assert.deepEqual(copy.cfg.books,g.cfg.books);assert.equal(copy.cfg.history.at(-1).mode,'campaign');
      press(copy,'mode','campaign');press(copy,'fighter',hero);press(copy,'cover',hero);press(copy,'read',route);
      assert.deepEqual(copy.chapter,g.chapter);assert.equal(copy.series,i+1);g=copy;
    }
    assert.equal(foes.size,3);
    for(const row of PF.campaign.ROUTES[id].slice(3))panels.add(row[1]);
    assert.ok(draw(g).some(x=>x[1]==='EDICIÓN EXTRA'));
    press(g,'chapter',1);assert.equal(g.series,1);
    press(g,'back');press(g,'back');press(g,'back');press(g,'back');
    assert.equal(g.screen,'home');
  }
  assert.equal(panels.size,40);assert.equal(targets.size,20);
  const cfg=make().cfg;
  cfg.books=[[0,1],[2,7],[3,7],[2,1],false,[1,1],[1,2],[4,0]];
  const g=make();assert.ok(A.restore(g,cfg));
  assert.equal(g.cfg.books.length,50);assert.deepEqual(g.cfg.books.slice(8),Array.from({length:42},()=>[0,0]));
  assert.deepEqual(g.cfg.books.slice(0,8),[[0,0],[0,0],[3,7],[2,1],[0,0],[1,1],[0,0],[0,0]]);
});

test('Both presidents use disjoint cels, brace, land, react, fall and stay still throughout hitstop',()=>{
  const hero=PF.actors;
  assert.deepEqual(Object.keys(PF_ASSETS.atlas.actors),['bucaram','milei']);
  assert.ok(!Object.entries(PF_ASSETS.images).some(([key,path])=>key.startsWith('bot-')||path.includes('constructs/')));
  for(let id=0;id<2;id++){
    const g=make();g.mode='local';g.pick=[id,id^1];A.start(g);wait(g,91);
    const f=g.s.fighters[0],kit=g.db[id].kit,key='actor-'+kit.id;
    const body=()=>draw(g).filter(o=>o[0]==='image'&&o[1]===key);
    const rows=g.atlas.actors[kit.id],frame=()=>hero.pose(g,f);
    assert.equal(rows.length,90);
    const png=fs.readFileSync('assets/fighters/'+kit.roster_id+'/combate.png');
    const width=png.readUInt32BE(16),height=png.readUInt32BE(20);
    assert.ok(width<=2048&&height<=2048);
    for(const [i,[[x,y,w,h],size,anchor]] of rows.entries()){
      assert.ok(x>=0&&y>=0&&w>50&&h>50&&x+w<=width&&y+h<=height);
      assert.ok(size>=55&&size<=190&&anchor>0&&anchor<100);
      for(const [[u,v,a,b]] of rows.slice(0,i))
        assert.ok(u+a<x||v+b<y||x+w<u||y+h<v,'overlapping cels');
    }
    const breath=new Set();
    for(let i=0;i<80;i++){A.tick(g,0,0);breath.add(frame())}
    assert.equal(breath.size,9);
    const poses=new Set(),before=f.x;
    for(let step=0;step<24;step++){
      A.tick(g,C.R,0);poses.add(frame());
      const [x,y,w,h]=hero.position(g,f,0,frame());assert.equal(y+h,282);
      assert.ok(f.x/4-64>=x&&f.x/4-64<=x+w);
    }
    assert.equal(poses.size,3);assert.ok(f.x>before);
    A.tick(g,C.G,0);assert.equal(frame(),7);A.tick(g,C.D|C.G,0);assert.equal(frame(),8);
    A.tick(g,C.U,0);wait(g,8);assert.equal(frame(),29);
    A.tick(g,C.K,0);wait(g,7);assert.equal(frame(),34);
    wait(g,65);f.x=1330;g.s.fighters[1].x=1538;A.tick(g,C.P,0);
    assert.ok([0,9].includes(frame()));
    wait(g,g.db[id].book.lp.start);assert.equal(frame(),10);assert.equal(hero.pose(g,g.s.fighters[1]),36);
    assert.ok(g.s.freeze>1);const pose=body().map(o=>o[2]);
    wait(g,2);assert.deepEqual(body().map(o=>o[2]),pose);
    wait(g,55);f.mode='ko';g.s.freeze=0;g.s.pause_ticks=66;f.y=0;assert.equal(frame(),42);
    assert.equal(body().length,1);
  }
});

test('Guest techniques preserve the chosen president and attribution through practice, replay and save',()=>{
  const g=make();
  press(g,'mode','local');assert.deepEqual(g.hot,[]);
  draw(g);
  assert.deepEqual(g.hot.filter(b=>b[4]==='fighter').map(b=>b[5]),Array.from(g.db.keys()));
  g.focus=1;press(g,'card',1);assert.equal(g.guide,1);press(g,'back');assert.equal(g.focus,1);
  press(g,'borrow');press(g,'partner');press(g,'fighter',2);press(g,'fighter',3);
  press(g,'stage',1);
  const cast=()=>g.s.fighters.map(f=>PF.actors.index(g,f));
  assert.deepEqual(cast(),[1,0]);
  const names=draw(g).filter(o=>o[0]==='label').map(o=>o[1]);
  for(const word of ['JAVIER MILEI','ABDALÁ BUCARAM','Poderes de CORREA','Poderes de MORENO'])assert.ok(names.includes(word),word);
  A.pause(g);press(g,'help');press(g,'drill',4);
  assert.deepEqual(cast(),[1,0]);
  A.pause(g);press(g,'drill_back');press(g,'back');press(g,'pause');
  const actors=[CPU.init(),CPU.init()];
  for(let tick=0;tick<9000&&g.screen==='fight';tick++)
    A.tick(g,...actors.map((ai,i)=>CPU.choose(ai,g.s,g.db,i,2)));
  assert.equal(g.screen,'result');
  const fresh=make();assert.ok(A.restore(fresh,structuredClone(g.cfg)));
  press(fresh,'history');press(fresh,'watch',0);
  assert.deepEqual(fresh.s.fighters.map(f=>PF.actors.index(fresh,f)),[1,0]);
  for(let k=0;k<9000&&!fresh.replay.ended;k++)A.tick(fresh,0,0);
  assert.ok(fresh.replay.ok);
  const invalid=structuredClone(g.cfg);invalid.history[0].players=[-1,25];
  assert.ok(A.restore(fresh,invalid));assert.equal(fresh.cfg.history[0].players,undefined);
});

test('The voice archive previews, stops, saves its origin and practices every recorded super',()=>{
  const clips=require('../references/voice.json');
  const g=make();
  A.action(g,'voices');
  assert.equal(g.screen,'voices');
  const visited=new Set();
  for(let i=0;i<Object.keys(clips).length;i++){
    const id=g.listen_id,k=g.db[id].kit,rec=clips[k.id];
    const ops=draw(g);
    assert.ok(ops.some(o=>o[0]==='label'&&o[1]===rec.credit));
    assert.ok(ops.some(o=>o[0]==='label'&&o[1]===rec.rights));
    assert.ok(ops.some(o=>o[0]==='label'&&o[1]==='«'+rec.phrase+'»'));
    g.sounds=[];press(g,'listen');
    assert.deepEqual(g.sounds,[[rec.sample,100,100,0]]);
    assert.equal(g.listening,k.phrase_frames);
    wait(g,4);
    assert.equal(g.listening,k.phrase_frames-4);
    press(g,'listen');assert.equal(g.listening,0);
    press(g,'listen');A.interrupt(g);assert.equal(g.listening,0);
    press(g,'listen_drill');assert.equal(g.screen,'fight');
    assert.deepEqual([g.drill.slot,g.pick[0]],[4,id]);g.sounds=[];
    wait(g,45);assert.ok(g.sounds.some(x=>x[0]===rec.sample));
    const caption=(id>=2?k.short+'  ':'')+'«'+rec.phrase+'»';
    assert.ok(draw(g).some(o=>o[0]==='label'&&o[1]===caption));
    g.cfg.subtitles=false;
    assert.ok(!draw(g).some(o=>o[0]==='label'&&o[1]===caption));
    g.cfg.subtitles=true;
    A.pause(g);press(g,'drill_back');assert.equal(g.screen,'voices');
    visited.add(k.id);
    press(g,'record',1);
  }
  assert.deepEqual(visited,new Set(Object.keys(clips)));
  assert.equal(g.listen_id,0);
  g.cfg.voice=0;g.sounds=[];press(g,'listen');assert.equal(g.listening,0);assert.deepEqual(g.sounds,[]);
  A.back(g);assert.equal(g.screen,'home');
  A.back(g);press(g,'settings');press(g,'credits');press(g,'voices');A.back(g);
  assert.equal(g.screen,'credits');
});

test('all 25 South American entries render independently and have two anonymous recognition tests',()=>{
  const roster=require('../data/roster.json');
  const g=make(),countries=new Map(),poses=new Set(),cuts=new Set();
  assert.equal(g.db.length,25);
  for(let i=0;i<g.db.length;i++){
    const {kit}=g.db[i];
    const row=roster.find(p=>p.id===kit.roster_id);
    assert.equal(kit.name,row.name.toUpperCase());
    countries.set(row.iso3,1+(countries.get(row.iso3)||0));
    const info=g.atlas[kit.id],key=info.stance||'duel-'+kit.id;
    poses.add(key+info.duel.join());cuts.add(key+info.profile.join());
    A.matchup(g,i);const fixed=draw(g);
    assert.equal(g.screen,'ready');assert.notEqual(...g.pick);
    assert.equal(PF.actors.fighter(g,0).id,kit.id);
    assert.ok(fixed.some(a=>a[0]==='image'&&a[1]==='actor-'+kit.id));
    if(i>=2)assert.ok(!fixed.some(a=>a[0]==='label'&&a[1].includes('Poderes de ')));
    A.go(g,'guide');g.guide=i;
    assert.ok(draw(g).some(a=>a[0]==='image'&&a[1]==='actor-'+kit.id));
    A.matchup(g,i);
    const overlays=ops=>ops.filter(a=>a[0]==='image'&&/^(?:sur|guardia|ultimas)/.test(a[1]));
    function allLoaded(){
      const needed=PF.screens.extra_art(g);
      for(const op of overlays(draw(g))){
        assert.ok(needed.includes(op[1]),g.screen+' missing '+op[1]+' for '+kit.id);
      }
    }
    allLoaded();
    for(const screen of ['guide','story']){
      A.go(g,screen);g.guide=i;allLoaded();
    }
    for(const type of ['test_duel','test_art']){
      A.go(g,'home');g.guide=i;A.action(g,type);
      assert.ok(g.order.includes(i));
      for(let j=0;j<4;j++){
        const actual=g.db[g.order[j]].kit;
        const ops=draw(g);allLoaded();
        const clues=ops.filter(a=>a[0]==='label').map(a=>a[1].toUpperCase()).join(' ');
        assert.ok(!clues.includes(actual.name)&&!clues.includes(actual.country.toUpperCase()));
        press(g,'reveal');press(g,'assess',1);
      }
      assert.equal(g.screen,'recognition');
      allLoaded();
    }
    A.matchup(g,i,true);wait(g,95);allLoaded();
    const photos=()=>draw(g).filter(a=>a[0]==='image'&&[info.sheet||kit.id,key].includes(a[1]));
    const before=photos();wait(g,13,C.R);wait(g,15,C.U|C.R);
    assert.deepEqual(photos(),before);
  }
  assert.equal(countries.size,12);assert.equal(countries.get('ECU'),3);
  assert.equal(Math.min(...countries.values()),2);
  assert.equal(poses.size,25);assert.equal(cuts.size,25);
  for(const group of [g.cfg.recognition,g.cfg.profiles])assert.ok(group.every(([score,n])=>score===n&&n>0));
});

test('every regional fighter is reachable by stick and tap, with results kept separate for each seat',()=>{
  const g=make();press(g,'presidents');
  assert.equal(g.expanded,true);
  const open=[0],visited=new Set();
  draw(g);
  while(open.length){
    const next=open.shift();
    if(visited.has(next))continue;
    visited.add(next);
    for(const k of [12,13,14,15]){
      g.focus=next;A.steer(g,k);open.push(g.focus);
    }
  }
  for(let i=0;i<25;i++)assert.ok(visited.has(i),'cannot select '+i);
  press(g,'fighter',23);press(g,'fighter',24);assert.deepEqual(g.pick,[23,24]);
  press(g,'stage',0);assert.equal(g.screen,'fight');assert.deepEqual(g.s.fighters.map(f=>f.id),[23,24]);
});

test('public reference edition has no third-party photo payloads, and matches the searchable catalog',()=>{
  const release=JSON.parse(fs.readFileSync('builds/web/release.json'));
  const index='referencias/index.html';
  assert.ok(release.files[index]);
  assert.equal(Object.keys(release.files).filter(n=>n.startsWith('referencias/')).length,1);
  const html=fs.readFileSync('builds/web/'+index,'utf8');
  const script=html.split('<script>')[1].split('</script>')[0];
  new vm.Script(script);
  const records=JSON.parse(script.match(/const records=(\[.*\]), localFiles=false;/)[1]);
  const sources=require('../references/PORTRAITS.json');
  assert.equal(records.length,71);assert.equal(new Set(records.map(p=>p.country)).size,35);
  assert.equal(records.filter(p=>p.game).length,25);
  for(const [i,p]of records.entries()){
    assert.equal(p.id,sources[i].id);
    assert.deepEqual(p.views.map(v=>v.page),sources[i].views.map(v=>v.page));
    assert.ok(p.views.every(v=>!v.file&&v.page.startsWith('https://')));
    if(p.art)assert.ok(release.files[p.art.src.slice(3)]);
  }
});

test('both human supers show four close-ups facing the rival, clear of the HUD, with optional reduced motion',()=>{
  for(const id of [0,1])for(const seat of [0,1])for(const calm of [false,true]){
    const g=make(),first=id^seat;
    g.mode='local';g.pick=[first,first^1];g.cfg.calm=calm;A.start(g);
    wait(g,100);
    const f=g.s.fighters[seat];f.meter=100;
    const seen=new Set();
    for(let t=0;t<75;t++){
      A.tick(g,seat===0&&!t?C.X:0,seat&&!t?C.X:0);
      if(t===0){assert.equal(f.meter,0);assert.equal(f.move,'super')}
      for(const [op,key,rect,x,y,w,h,flip] of draw(g)){
        if(op!=='image'||key!=='gritos')continue;
        assert.equal(f.move,'super');assert.equal(x,seat?351:31);assert.equal(w,258);
        assert.equal(flip,Boolean(seat));
        assert.ok(y>=62&&y+h<=124&&h>=1&&h<=62);
        assert.equal(rect[3],2*h);
        const row=Math.floor(rect[1]/128);
        assert.equal(Math.floor(row/4),id);
        assert.ok(rect[1]+rect[3]<=(row+1)*128);
        seen.add(row%4);
      }
    }
    assert.deepEqual([...seen],calm?[]:[0,1,2,3]);
  }
});

test('the Plaza de Mayo deep link initializes the same match as manual stage selection',()=>{
  const direct=make(),manual=make();
  A.matchup(direct,1,true,1);
  manual.mode='training';manual.stage=1;manual.pick=[1,0];A.start(manual);
  assert.equal(direct.stage,1);assert.deepEqual(direct.pick,[1,0]);
  assert.deepEqual(direct.s,manual.s);
});

test('anonymous body previews use a separate live bout, save complete rounds and honor reduced motion',()=>{
  for (const id of PF_ASSETS.league.kits.keys()){
    const g=make();g.guide=id;g.time=0;g.cfg.calm=id%2===1;
    const foe=g.db[id].kit.foe??(id^1);
    const before=structuredClone(g.s);
    A.action(g,'test_body',1);
    assert.deepEqual(g.order,[id,foe]);
    if(id>=2)assert.deepEqual(PF.screens.extra_art(g),['actor-'+g.db[id].kit.id]);
    const f=g.study.s.fighters[0];
    wait(g,5);assert.equal(g.study.s.ticks,g.cfg.calm?0:5);
    press(g,'study_frame');
    const t=g.study.s.ticks;wait(g,5);assert.equal(g.study.s.ticks,t);
    press(g,'study_pause');
    const seen=new Set();
    for(let i=0;i<240;i++){
      const ops=draw(g),figures=ops.filter(o=>o[0]==='image'&&o[1].startsWith('actor-'));
      assert.equal(figures.length,1);const [,key,cell,x,y,w,h]=figures[0];
      assert.equal(key,'actor-'+g.db[id].kit.id);
      assert.ok(x>=18&&x+w<=309&&y>=68&&y+h<=320);
      assert.ok(!ops.some(o=>o[0]==='label'&&o[1].toUpperCase().includes(g.db[id].kit.short.toUpperCase())));
      seen.add(cell.join());A.tick(g,C.P|C.X,C.K);
    }
    assert.equal(f.id,id);if(id<2)assert.equal(seen.size,g.cfg.calm?16:25);else assert.ok(seen.size>=7);assert.deepEqual(g.s,before);
    press(g,'reveal');press(g,'assess',1);assert.ok(g.cfg.bodies.every(row=>row[1]===0));
    press(g,'reveal');press(g,'assess',0);assert.equal(g.screen,'recognition');
    const copy=make();assert.ok(A.restore(copy,structuredClone(g.cfg)));
    assert.deepEqual(copy.cfg.bodies[id],[1,1]);assert.deepEqual(copy.cfg.bodies[foe],[0,1]);
    assert.ok(copy.cfg.profiles.every(q=>q[1]===0));
    press(g,'challenge_body',id);assert.equal(g.screen,'ready');assert.equal(g.pick[0],id);
  }
});

test('the new /jugar/ route carries its own program even when a previous installation caches root scripts',()=>{
  const entry=fs.readFileSync('builds/web/jugar/index.html','utf8');
  assert.ok(entry.includes('<base href="../">'));
  assert.ok(!entry.includes('<script src='));
  for(const name of ['bundle','runtime']){
    const program=fs.readFileSync('builds/web/'+name+'.js','utf8');
    assert.ok(entry.includes(program.replaceAll('</script','<\\/script')));
  }
  assert.ok(entry.includes('actor-milei')&&entry.includes('actor-bucaram')&&!entry.includes('assets/constructs/'));
});

test('every normal locks hit, guard and parry flashes to the attacking drawing, including borrowed techniques',()=>{
  for(const [id,actor] of [[0,0],[1,1],[2,1],[3,0]])for(const seat of [0,1]){
    for(const move of Object.keys(PF.actors.IMPACT))for(const kind of ['hit','block','parry']){
      const g=make();g.mode='local';g.pick[seat]=id;g.pick[1-seat]=actor^1;
      A.start(g);wait(g,100);
      const a=g.s.fighters[seat],b=g.s.fighters[1-seat],m=g.db[id].book[move];
      const label=[id,actor,seat,move,kind].join('/');
      const guard=kind==='hit'?0:C.G|(m.level==='low'?C.D:0);
      if(kind==='block')wait(g,4,seat?guard:0,seat?0:guard);
      const distance=m.reach+10;
      a.x=1536-a.face*distance*2;b.x=1536+a.face*distance*2;
      if(move[0]==='a'){a.y=150;a.vy=-24}
      a.move=move;a.age=m.start;a.mode='startup';
      if(id===3)a.buff=90;
      A.tick(g,seat?guard:0,seat?0:guard);
      const flash=g.fx.find(e=>e.kind===kind);
      assert.ok(flash,label+' '+g.fx.map(e=>e.kind).join(','));
      const cells=g.atlas.actors[PF.actors.STARS[actor]];
      const height=cells[PF.actors.IMPACT[move]][3];
      const y=Math.min(a.y+height*4,B.hurt(g.db,b)[0][3]);
      assert.equal(flash.y,y,label);
      const tip=a.x+a.face*4*(B.reach(a,m)-3);
      const limit=b.x-a.face*(kind==='hit'?0:g.db[b.id].kit.wide*4);
      assert.equal(flash.x,a.face>0?Math.min(tip,limit):Math.max(tip,limit),label);
      const saved=[flash.x,flash.y];
      wait(g,3);
      assert.deepEqual([flash.x,flash.y],saved,label);
    }
  }
});

test('All modes open the 25 individual cards and preserve each actual fighter and their techniques',()=>{
  const ids=Array.from(make().db.keys());
  for(const mode of ['cpu','local','training','arcade','tutorial','campaign']){
    for(const i of ids){
      const g=make(),rival=(i+11)%25;
      const roster=()=>{
        draw(g);
        assert.equal(g.screen,'select');
        assert.deepEqual(g.hot.filter(it=>it[4]==='fighter').map(it=>it[5]),ids);
        assert.ok(g.presidents&&!g.energy);
      };
      if(mode==='cpu')press(g,'presidents');else press(g,'mode',mode);
      roster();press(g,'fighter',i);
      if(mode==='campaign'){
        press(g,'cover',i%4);press(g,'read',i%2);
        const info=draw(g);
        assert.ok(info.some(it=>it[1]===g.db[i].kit.titles[g.chapter.slot]));
        assert.ok(info.some(it=>String(it[1]).includes('DUELO FICTICIO')));
        assert.notEqual(g.pick[0],g.pick[1]);
        press(g,'start');
      }else{
        if(mode!=='arcade'){
          roster();press(g,'fighter',rival);assert.equal(g.pick[1],rival);
        }else assert.equal(new Set([i,...g.ladder]).size,4);
        draw(g);assert.deepEqual(g.hot.filter(b=>b[4]==='stage').map(b=>b[5]),[0,1,2,3,4,5]);
        press(g,'stage',i%6);
        if(mode==='arcade')press(g,'start');
        assert.equal(g.stage,i%6);
      }
      assert.equal(g.screen,'fight');assert.equal(g.mode,mode);
      assert.equal(PF.actors.index(g,g.s.fighters[0]),i);
      assert.equal(g.s.fighters[0].id,i);
      assert.ok(draw(g).some(b=>b[1]==='actor-'+g.db[i].kit.id));
    }
  }
  for(const i of ids){
    const g=make();
    assert.ok(A.join(g,i%2,i,(i+15)%25,i%6,true,true));
    assert.deepEqual(g.s.fighters.map(f=>PF.actors.index(g,f)),[i,(i+15)%25]);
  }
});

test('Every pair hears the music of the venue in either order, including round changes, pause and replay',()=>{
  const venues=['quito','mayo','guayaquil','obelisco','lima','brasilia'],g=make();
  assert.deepEqual(PF.arena.STAGES.slice(0,6),venues);
  assert.deepEqual(Object.keys(PF_ASSETS.tracks).sort(),[...PF.arena.MUSIC].sort());
  for(const [i,venue] of venues.entries()){
    g.stage=i;g.screen='fight';
    for(let a=0;a<25;a++)for(let b=0;b<25;b++){
      g.pick=[a,b];g.s.round=1;assert.equal(A.track(g),venue);
      g.s.round=2;assert.equal(A.track(g),['andes','arrabal','rio','villera','selva','samba'][i]);
    }
    for(const mode of ['training','campaign','cpu','tutorial','drill','online','local','arcade']){
      g.mode=mode;g.back_to='pause';
      for(const screen of ['fight','pause','settings','guide','result','replay']){
        g.screen=screen;g.s.round=3;assert.equal(A.track(g),['andes','arrabal','rio','villera','selva','samba'][i]);
        g.s.round=1;assert.equal(A.track(g),venue);
      }
    }
  }
  g.back_to='home';
  for(const screen of ['stage','select','chapter','story','history','guide','settings','voices','cover']){
    g.screen=screen;assert.equal(A.track(g),'menu');assert.ok(!A.quiet(g));
  }
  g.screen="voices";g.listening=10;assert.ok(A.score_gain(g)<0.2);
});

test('Menu, arena and celebration cues, visual transitions and slow KO run independently of simulation',()=>{
  const g=make();
  assert.equal(Object.keys(PF_ASSETS.tracks).length,97);
  assert.equal(A.track(g),'title');assert.ok(!draw(g).some(o=>/galería/i.test(o[1])));
  press(g,'mode','local');assert.equal(A.track(g),'menu');assert.ok(g.wipe>0);
  wait(g,16);assert.equal(g.wipe,0);
  press(g,'fighter',7);press(g,'fighter',8);press(g,'stage',5);wait(g,96);
  assert.equal(A.track(g),'brasilia');
  A.pause(g);assert.equal(A.quiet(g),false);assert.ok(A.score_gain(g)<.4);A.pause(g);wait(g,40);
  g.s.fighters[1].hp=0;wait(g,1);
  assert.ok(A.cinema_rate(g)<0.6);
  const ops=draw(g),lens=ops.filter(op=>op[0]==='lens');
  assert.ok(lens[0][1]>1);assert.equal(lens[1][1],1);
  g.live=true;assert.equal(A.cinema_rate(g),1);g.live=false;
  g.cfg.calm=true;assert.equal(A.cinema_rate(g),1);assert.ok(!draw(g).some(op=>op[0]==='lens'));
  g.cfg.calm=false;wait(g,59);assert.equal(A.cinema_rate(g),1);
  g.s.fighters[1].hp=97;g.s.pause_ticks=110;
  assert.equal(A.cinema_rate(g),1);assert.ok(!draw(g).some(op=>op[0]==='lens'));
  g.mode='arcade';g.series=2;g.screen='result';g.s.winner=0;
  assert.equal(A.track(g),'victory');
});

test('The twelve Arcade rivalries work in either order and reward only the local player in this fight',()=>{
  const M=PF.campaign;
  assert.equal(M.DUELS.length,12);
  for(const duel of M.DUELS)for(const slot of [0,1]){
    const g=make(),id=duel[slot],foe=duel[1-slot];
    press(g,'mode','arcade');press(g,'fighter',id);
    assert.equal(g.ladder[0],foe);assert.equal(new Set([id,...g.ladder]).size,4);
    press(g,'stage',0);
    const labels=draw(g).map(op=>op[1]);
    assert.ok(labels.includes(duel[2])&&labels.includes('RETO   /   '+duel[4]));
    press(g,'start');
    assert.ok(draw(g).some(op=>op[1]===duel[2].toUpperCase()));
    const key=duel[5],skill=['s0','s3'].includes(key);
    const sound=skill?g.db[id].book[key].tag:'';
    const kind=key==='s0'?'hit':key==='s3'?'active':key;
    const goal=(side,move)=>{
      g.s.events=[];B.emit(g.s,kind,side,0,0,move);
      M.challenge(g);
    };
    goal(1,sound);assert.equal(g.goal_hits,0);
    if(skill){goal(0,'other');assert.equal(g.goal_hits,0)}
    for(let i=0;i<duel[6]+1;i++)goal(0,sound);
    assert.equal(g.goal_hits,duel[6]);
    Object.assign(g.s,{phase:'round_end',pause_ticks:1,winner:0,points:[2,0]});A.tick(g,0,0);
    assert.ok(draw(g).some(op=>String(op[1]).includes('RETO CUMPLIDO')));
    press(g,'continue');press(g,'start');assert.equal(g.goal_hits,0);
  }
});

test('All regional campaigns bind dated panels, independent fighter, saved progress and a labelled fictional ending',()=>{
  const M=PF.campaign,seen=new Set();
  assert.equal(M.NAMES.length,25);assert.equal(M.ROUTES.length,50);
  for(let id=4;id<25;id++)for(const route of [0,1]){
    const issue=route===0?id+4:id+25;
    const g=make();
    press(g,'mode','campaign');press(g,'fighter',id);
    assert.equal(g.focus,id);
    draw(g);assert.equal(g.hot.filter(b=>b[4]==='cover').length,25);
    press(g,'cover',id);
    assert.equal(g.hot.length,0);
    A.action(g,'read',2);assert.equal(g.screen,'cover','invalid route must not open an adjacent book');
    press(g,'read',route);
    assert.equal(g.chapter.issue,issue);
    const rows=M.ROUTES[issue];
    assert.equal(rows.length,5);assert.match(rows[3][0],/^Ficción/);
    const rivals=new Set();
    for(let page=0;page<3;page++){
      assert.equal(g.series,page);assert.equal(g.pick[0],id);assert.notEqual(g.pick[1],id);
      rivals.add(g.pick[1]);
      assert.match(rows[page][0],/^\d{4}/);seen.add(rows[page][1]);
      assert.ok(draw(g).some(op=>op[1]===rows[page][0]));
      press(g,'start');wait(g,90);g.s.fighters[0].meter=100;
      A.tick(g,[C.S,C.S|C.R,C.S|C.L,C.S|C.D,C.X][g.chapter.slot],0);wait(g,48);
      assert.ok(g.chapter.seal);
      Object.assign(g.s,{phase:'round_end',pause_ticks:1,winner:0,points:[2,0]});A.tick(g,0,0);
      press(g,'chapter',page+1);
    }
    assert.equal(rivals.size,3);
    assert.ok(draw(g).some(o=>o[1]===rows[3][0]));
    const saved=make();assert.ok(A.restore(saved,JSON.parse(JSON.stringify(g.cfg))));
    assert.deepEqual(saved.cfg.books[issue],[3,7]);
    assert.equal(saved.cfg.books.filter(([n])=>n>0).length,1);
    press(saved,'mode','campaign');press(saved,'fighter',(id+7)%25);
    press(saved,'cover',id);press(saved,'read',route);press(saved,'chapter',0);
    assert.equal(saved.pick[0],(id+7)%25);
    assert.notEqual(saved.pick[0],saved.pick[1]);
  }
  assert.equal(seen.size,126);
});

test('Home offers a private invite, keeps navigation reachable and switches the score on return and on KO',()=>{
  const g=make();g.can_link=true;
  assert.ok(draw(g).some(o=>o[1]==='INVITAR A UN AMIGO'));
  const graph=g.hot.map((b,i)=>[12,13,14,15].map(dir=>{g.focus=i;A.steer(g,dir);return g.focus}));
  for(const from of graph.keys()){
    const seen=new Set([from]);
    for(const node of seen)for(const target of graph[node])seen.add(target);
    assert.equal(seen.size,graph.length);
  }
  press(g,'invite');assert.equal(g.invite,true);assert.equal(g.live,false);
  g.invite=false;fight(g,'local');
  g.s.phase='fight';const normal=A.score_gain(g);
  g.s.fighters[0].hp=250;assert.ok(A.score_gain(g)>normal);
  g.s.fighters[0].hp=0;g.s.phase='round_end';assert.ok(A.score_gain(g)<normal);
  A.go(g,'home');assert.equal(A.track(g),'menu');
  g.cfg.music=0;assert.ok(A.quiet(g));
});

test('Every history panel fits between its heading and the next control at the real line breaks',()=>{
  const M=PF.campaign;
  function lines(text){
    const rows=[];
    PF.screens.paragraph({label:value=>rows.push(value)},text,317,113,288,38,'#fff');
    return rows.length;
  }
  for(const line of M.LEADS)assert.ok(lines(line)<=4,line);
  for(const [book,panels] of M.ROUTES.entries())for(const [i,[headline,body]] of panels.entries()){
    const limit=i===4?2:i===3&&book<M.EXTRA.length?3:4;
    assert.ok(lines(body)<=limit,headline+' '+body);
  }
});

test('A timeout offers the full replay and never labels it a KO',()=>{
  const g=make();fight(g,'local');
  wait(g,105);assert.ok(g.highlights.length);
  g.s.fighters[0].hp=850;g.s.clock=1;g.s.points=[0,1];wait(g,128);
  assert.equal(g.screen,'result');draw(g);
  assert.ok(g.hot.some(b=>b[4]==='watch'));
  assert.ok(!g.hot.some(b=>b[4]==='watch_ko'));
  A.action(g,'watch_ko',0);assert.equal(g.screen,'result');
  press(g,'home');assert.equal(g.highlights.length,0);
});

test('The twelve venue pages cover two stages per country, each with the right score',()=>{
  const counts={};
  assert.equal(new Set(PF.arena.TRACKS).size,70);
  for(let i=0;i<70;i++){
    const g=make();
    press(g,'mode','local');press(g,'fighter',7);press(g,'fighter',24);
    for(let p=0;p<Math.floor(i/6);p++)press(g,'next_plaza');
    press(g,'stage',i);assert.equal(g.screen,'fight');assert.equal(g.stage,i);draw(g);
    const country=PF.arena.CITIES[i].split('/').pop().trim();
    counts[country]=(counts[country]||0)+1;
    for(const n of [1,2,3]){
      g.s.round=n;
      const track=A.track(g);assert.ok(PF_ASSETS.tracks[track]);
      assert.equal(track,n===1?PF.arena.TRACKS[i]:PF.arena.SECOND[i]);
      if(n>1)assert.notEqual(track,PF.arena.TRACKS[i]);
      assert.equal(PF.screens.SONGS[track][1].split('/')[0].trim().toUpperCase(),country);
    }
  }
  assert.equal(Object.keys(counts).length,35);
  assert.ok(Object.values(counts).every(n=>n===2));
});

test('The radio covers every track and remembers the menu choice without overriding mute',()=>{
  const g=make();press(g,'radio');assert.equal(A.track(g),'menu');
  const order=new Set();
  for(const track of PF.arena.MUSIC){order.add(A.track(g));press(g,'tune',1)}
  assert.deepEqual([...order].sort(),Object.keys(PF_ASSETS.tracks).sort());
  press(g,'waltz');assert.equal(A.track(g),'vals');
  for(let i=0;i<10;i++)press(g,'adjust',['music',-1]);
  press(g,'voices');press(g,'back');assert.equal(g.screen,'radio');
  press(g,'back');assert.equal(g.screen,'home');assert.ok(A.quiet(g));
  const h=make();assert.ok(A.restore(h,g.cfg));A.go(h,'home');assert.ok(A.quiet(h));
  assert.equal(A.track(h),'vals');
});

test('Cups and survival preserve separate runs and terminate on defeat or the final victory',()=>{
  function begin(g,mode){
    A.go(g,'home');press(g,'events');press(g,'mode',mode);press(g,'fighter',21);
    for(let i=0;i<12&&g.stage_page!==0;i++)press(g,'next_plaza');
    press(g,'stage',0);assert.equal(g.screen,'fixture');
  }
  function finish(g,winner){
    press(g,'start');A.tick(g,0,0);
    g.s.phase='done';g.s.points=winner?[0,2]:[2,0];g.s.winner=winner;A.tick(g,0,0);
    assert.equal(g.screen,'result');draw(g);
  }
  let g=make();begin(g,'cup');begin(g,'survival');
  finish(g,1);assert.deepEqual(g.cfg.survival,[]);assert.equal(g.cfg.cup.length,5);
  for(const [mode,n] of [['cup',3],['survival',24]]){
    begin(g,mode);
    const rivals=new Set();
    for(let i=0;i<n;i++){
      const h=make();assert.ok(A.restore(h,JSON.parse(JSON.stringify(g.cfg))));
      press(h,'events');press(h,'resume_run',mode);
      assert.equal(h.series,i);assert.equal(h.pick[0],21);
      assert.notEqual(h.pick[1],21);rivals.add(h.pick[1]);
      finish(h,0);g=h;
    }
    assert.equal(rivals.size,n);assert.deepEqual(g.cfg[mode],[]);
    assert.equal(A.track(g),'victory');
  }
  assert.equal(g.cfg.crowns,1);assert.equal(g.cfg.best,24);
  const h=make();A.restore(h,{...g.cfg,cup:[0,1000,0,1,false],survival:[0,0,24,1,true]});
  assert.deepEqual(h.cfg.cup,[]);assert.deepEqual(h.cfg.survival,[]);
});

test('Menu language round-trips in five languages without rewriting the archive',()=>{
  const g=make();press(g,'settings');
  assert.ok(Object.keys(PF.words.TERMS).length>=100);
  assert.ok(Object.values(PF.words.TERMS).every(row=>row.length===4&&row.every(x=>x.length)));
  for(const [index,label] of ['Settings','Configurações','Réglages','Instellingen','Ajustes'].entries()){
    press(g,'language');assert.equal(g.cfg.language,(index+1)%5);
    assert.ok(draw(g).some(o=>o[0]==='label'&&o[1]===label));
    const h=make();assert.ok(A.restore(h,g.cfg));
    assert.ok(draw(h).some(o=>o[0]==='label'&&o[1]===label));
    press(h,'radio');press(h,'voices');
    assert.ok(draw(h).some(o=>o[0]==='label'&&o[1]==='«¡Y ahora!»'));
    press(h,'back');press(h,'back');press(h,'events');press(h,'mode','cup');press(h,'fighter',7);
    press(h,'stage',4);draw(h);press(h,'start');A.pause(h);draw(h);
  }
});

test('CPU cup bracket runs the combat engine and restores the exact winners and scores',()=>{
  const g=make(),row=[0,5,0,1,false];
  A.prepare_run(g,'cup',row);A.cup_step(g,1);
  assert.equal(g.parallel_bout.state.ticks,1);
  for(let i=0;i<3;i++){
    const s=B.create(g.bracket[2+2*i],g.bracket[3+2*i],false,false);
    s.seed=1009+5*711+i*1447;
    const a=PF.cpu.init(),b=PF.cpu.init();
    while(s.phase!=='done'&&s.ticks<42000)B.step(s,g.db,PF.cpu.choose(a,s,g.db,0,1),PF.cpu.choose(b,s,g.db,1,1));
    assert.equal(s.phase,'done');
    A.cup_step(g,s.ticks-(i===0?1:0));
    assert.equal(g.cup_scores[i],s.winner*2+s.points[1-s.winner]);
  }
  g.s.winner=0;A.advance_run(g);
  const h=make();A.restore(h,JSON.parse(JSON.stringify(g.cfg)));press(h,'events');press(h,'resume_run','cup');
  assert.deepEqual(h.cup_scores,g.cup_scores);
  assert.equal(h.pick[1],h.bracket[2+Math.floor(h.cup_scores[0]/2)]);
  h.s.winner=0;A.advance_run(h);
  assert.equal(h.cfg.cup_scores.length,4);
  const final=make();A.restore(final,h.cfg);press(final,'events');press(final,'resume_run','cup');
  assert.equal(final.pick[1],A.qualifiers(h)[1+Math.floor(h.cup_scores[3]/2)]);
  assert.notEqual(final.pick[1],h.pick[1]);draw(final);
});

test('Exhibition uses real inputs, pauses and lets J1 start the matchup without polluting history',()=>{
  const g=make(),cfg=structuredClone(g.cfg);press(g,'exhibit');
  assert.equal(g.screen,'fight');assert.equal(g.mode,'exhibition');
  const poses=new Set(),cues=new Set();
  for(let t=0;t<340;t++){
    A.tick(g,0,0);const f=g.s.fighters[0];
    poses.add(PF.actors.pose(g,f));
    for(const [name] of g.sounds.splice(0))cues.add(name);
    if(t%23===0)draw(g);
  }
  assert.ok(cues.has('ahora')&&poses.size>10);
  assert.ok(g.s.fighters.some(f=>f.hp<1000));
  A.back(g);assert.equal(g.screen,'pause');
  const frame=g.s.ticks;A.tick(g,0,0);assert.equal(g.s.ticks,frame);
  press(g,'show_next');assert.equal(g.screen,'fight');assert.equal(g.stage,13);
  const seen=new Set();
  for(let i=0;i<25;i++){
    seen.add(g.pick[0]);g.s.phase='done';A.tick(g,0,0);
    draw(g);assert.ok(PF_ASSETS.tracks[A.track(g)]);
  }
  assert.equal(seen.size,25);
  assert.equal(g.tape.ticks,0);assert.deepEqual(g.cfg,cfg);
  const ids=[...g.pick],stage=g.stage;
  A.pointer(g,1,8,527,331,true);
  assert.equal(g.mode,'cpu');assert.deepEqual(g.pick,ids);assert.equal(g.stage,stage);
  assert.deepEqual(g.s.fighters.map(f=>f.meter),[0,0]);assert.equal(g.cfg.history.length,0);
});

test('Continental stages animate on the game clock, keep thumbnails inside cards and respect calm mode',()=>{
  const g=make(),country=new Set(require('../data/roster.json').map(r=>r.country.toUpperCase()));
  assert.deepEqual(new Set(PF.arena.CITIES.map(k=>k.split('/')[1].trim())),country);
  A.go(g,'stage');press(g,'prev_plaza');
  assert.equal(g.stage_page,11);draw(g);
  assert.equal(g.hot.filter(b=>b[4]==='stage').length,4);
  press(g,'next_plaza');assert.equal(g.stage_page,0);
  function paint(i,time,small){
    g.motion=time;
    let out=[];
    PF.tour.paint(new Proxy({},{get:(_,key)=>(...args)=>out.push([key,...args])}),g,i,0,0,0,small);
    return out;
  }
  for(let i=24;i<70;i++){
    g.cfg.calm=false;
    assert.notDeepEqual(paint(i,0,false),paint(i,68,false));
    for(const [op,...args] of paint(i,77,true)){
      let bounds=[];
      if(op==='poly')bounds=args[0];
      if(op==='oval')bounds=[args[0]-args[2],args[1]-args[3],args[0]+args[2],args[1]+args[3]];
      if(op==='box')bounds=[args[0],args[1],args[0]+args[2],args[1]+args[3]];
      assert.ok(bounds.every((n,j)=>n>=0&&n<=(j%2?100:193)),i+' '+op+' '+bounds);
    }
    g.cfg.calm=true;
    assert.deepEqual(paint(i,0,false),paint(i,88,false));
    A.matchup(g,0,true,i,1);
    assert.ok(g.sounds.every(([,pitch])=>Number.isFinite(pitch)));
  }
});

test('Exhibition controls leave the spoken quote and the signature readable on touch layouts',()=>{
  for(const classic of [true,false])for(const mirror of [true,false]){
    const g=make();g.cfg.pad.profile=classic?1:0;g.cfg.pad.mirror=mirror;
    A.exhibit(g,11,12,28);
    for(let t=0;t<75;t++)A.tick(g,0,0);
    const lines=draw(g).filter(op=>op[0]==='label'&&(op[1].includes('«')||op[1]===g.db[11].kit.titles[4]));
    assert.equal(lines.length,2);assert.equal(g.hot.length,4);
    for(const [,,x,,,,,w] of lines)for(const [bx,,bw] of g.hot)
      assert.ok(bx+bw<x-w/2-3||bx>x+w/2+3);
    A.pointer(g,1,9,596,330,true);assert.equal(g.stage,41);
  }
});

test('All 25 exhibition openers use combat cels, connect and credit the correct speaker',()=>{
  let voices=0;
  for(let i=0;i<25;i++){
    const g=make(),kit=g.db[i].kit,frames=new Set(),calls=[];
    A.exhibit(g,i,(i+1)%25,(17*i)%70);
    let contact=false,quote=false;
    for(let t=0;t<169;t++){
      A.tick(g,0,0);
      frames.add(PF.actors.pose(g,g.s.fighters[0]));
      if(g.s.events.some(e=>e.side===0&&e.kind==='hit'&&e.detail===g.db[i].book.super.tag))contact=true;
      for(const [name] of g.sounds.splice(0))if(t<106&&PF.cues.VOICE_GAIN[name])calls.push(name);
      if(t===94){
        const text=draw(g).filter(row=>row[0]==='label').map(row=>row[1]);
        quote=kit.voice&&text.some(label=>label.includes(kit.phrase))||kit.id==='bucaram'&&text.includes(kit.titles[4]);
      }
    }
    assert.ok(frames.size>=5,kit.id+' needs a moving opening');
    assert.ok(contact,kit.id+' missed');
    assert.deepEqual(calls,kit.voice?[kit.voice]:[],kit.id);
    if(kit.voice){assert.ok(quote,kit.id+' lacks its caption');voices++}
  }
  assert.equal(voices,21);
});


test('All 29 legacy campaign checkpoints retain their slots alongside the 21 new routes',()=>{
  const g=make(),M=PF.campaign;
  const original=Array.from({length:29},(_,i)=>[i%4,(1<<(i%4))-1]);
  assert.ok(A.restore(g,{version:1,books:original}));
  assert.deepEqual(g.cfg.books.slice(0,29),original);
  assert.ok(g.cfg.books.slice(29).every(([n,seals])=>n===0&&seals===0));
  const indices=new Set();
  for(let id=0;id<25;id++){
    assert.equal(M.PARTS[id].length,2);
    for(let route=0;route<2;route++){
      const slot=M.issue_id(id,route);
      assert.equal(slot,id<4?id*2+route:route?id+25:id+4);
      indices.add(slot);
      for(const scene of M.SCENES[slot])assert.ok(PF.arena.STAGES[scene]);
      assert.equal(new Set(M.RIVALS[slot]).size,3);
      assert.ok(!M.RIVALS[slot].includes(id));
    }
  }
  assert.equal(indices.size,50);
});

test('Seal previews use the chosen player and the combat timing for all 125 powers without awarding progress',()=>{
  for(let hero=0;hero<25;hero++){
    const g=make(),book=(hero+8)%25;
    A.action(g,'mode','campaign');A.action(g,'fighter',hero);A.action(g,'cover',book);
    const sheet='actor-'+g.db[hero].kit.id;
    assert.ok(draw(g).some(op=>op[1]==='actor-'+g.db[book].kit.id));
    for(let slot=0;slot<5;slot++){
      const route=slot===1||slot===2?1:0;
      const index=PF.campaign.issue_id(book,route);
      g.cfg.books[index][0]=3;
      A.page(g,route,PF.campaign.SLOTS[route].indexOf(slot));
      const m=g.db[hero].book[B.KEYS[slot]],frames=new Set();
      const fx=hero>=4?PF.arena.burst_name(hero):slot===4?'finales':'techniques';
      if(hero>=2)assert.ok(PF.screens.extra_art(g).includes(sheet));
      if(hero>=4)assert.ok(PF.screens.extra_art(g).includes(fx));
      for(const age of [0,1,m.start,m.start+1,m.start+m.active,m.start+m.active+1]){
        g.motion=20+age;
        const ops=draw(g);
        frames.add(String(ops.find(o=>o[1]===sheet)[2]));
        assert.equal(ops.some(o=>o[1]===fx),age>m.start&&age<=m.start+m.active);
      }
      assert.ok(frames.size>=2,sheet+' slot '+slot);
      assert.equal(g.chapter.seal,false);assert.equal(g.cfg.books[index][1],0);
      g.cfg.calm=true;g.motion=21+m.start;
      const still=draw(g);
      assert.ok(!still.some(o=>o[1]===fx));
      g.motion+=35;assert.deepEqual(draw(g).find(o=>o[1]===sheet),still.find(o=>o[1]===sheet));
      g.cfg.calm=false;
    }
  }
});

test('All tutorial prompts respect the menu language, assigned keys and touch profile',()=>{
  const g=make();fight(g,'tutorial',0,1);
  for(let lang=0;lang<5;lang++){
    g.cfg.language=lang;
    const t=key=>PF.words.lookup(lang,key);
    for(let i=0;i<7;i++){
      g.lesson=i;g.passed=0;g.cfg.pad.touch=true;g.cfg.pad.profile=0;
      const lines=draw(g).filter(o=>o[0]==='label').map(o=>o[1]);
      assert.ok(lines.includes((i+1)+'/7    '+t(PF.screens.LESSONS[i])));
      assert.ok(lines.includes(t(PF.screens.HINTS[i])));
      if(lang>0)assert.notEqual(t(PF.screens.HINTS[i]),PF.screens.HINTS[i]);
      g.cfg.pad.profile=1;
      if(i===4)assert.ok(draw(g).some(o=>o[1]===t('Pulsa P y luego MP al conectar')));
      g.cfg.pad.touch=false;g.cfg.keys[0][7]='Z';
      if(i===3)assert.ok(draw(g).some(o=>o[1]===t('Mantén')+' Z'));
      g.passed=1;assert.ok(draw(g).some(o=>o[1]===t('¡HECHO!')));
    }
  }
});

test('Mujica and Correa trade lines in order and campaign seals clear the subtitles after a super',()=>{
  const g=make();A.action(g,'cover',21);A.action(g,'read',1);A.action(g,'start');
  wait(g,94);g.sounds=[];
  const call=(id,side)=>PF.cues.event(g,{kind:'super',detail:'super',side,x:1400},id,6);
  call(21,0);wait(g,10);call(2,1);
  const captions=()=>draw(g).filter(o=>o[0]==='label'&&o[1].includes('«'));
  assert.equal(captions().length,1);
  assert.match(captions()[0][1],/MUJICA/);
  const badge=draw(g).find(o=>o[0]==='label'&&o[1].includes('SELLO'));
  assert.ok(badge[3]-captions()[0][3]>=22);
  const t=g.db[21].kit.phrase_frames+3;
  wait(g,t-11);
  assert.ok(!g.sounds.some(s=>s[0]==='olvidar'));
  wait(g,1);
  assert.equal(g.sounds.filter(s=>s[0]==='olvidar').length,1);
  assert.ok(captions().some(o=>o[1].includes(g.db[2].kit.phrase)));
  A.start(g);assert.equal(captions().length,0);
  g.cfg.voice=0;g.sounds=[];call(21,0);call(2,1);wait(g,t);
  assert.ok(captions().some(o=>o[1].includes(g.db[2].kit.phrase)));
  assert.ok(!g.sounds.some(s=>PF.cues.VOICE_GAIN[s[0]]));
});
