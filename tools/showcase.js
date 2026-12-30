// Reproducible, real frames emitted by the shared renderer. Runs under JSCore or Node.
const {app:Game,commands:Buttons,cpu:Opponent} = PF;
const displayList=[];
const canvasOps=new Proxy({}, {get:(_,op)=>(...args)=>{
  if(op==='label'&&PF.arena.display_type(args[0],args[3],args[7]||0)){
    args[0]=String(args[0]).toUpperCase();args[7]+=2;
  }
  displayList.push([op,...args]);
}});
function demoState(){
  const g=Game.create(PF_ASSETS.league,PF_ASSETS.atlas,true);
  g.cfg.quality=3;
  return g;
}
function scene(name){
  const g=demoState();
  let extra=0;
  if(/^(agarre|remate|estela)-/.test(name)){
    const [part,who,move,tick,reduced]=name.split('-'),id=+who,side=move.endsWith('R')?1:0;
    const moveKey=move.replace(/R$/,'');
    g.cfg.pad.touch=false;g.cfg.calm=reduced==='calm';
    g.presidents=true;g.mode='local';g.pick=side?[id^1,id]:[id,id^1];g.stage=1;
    Game.start(g);g.s.phase='fight';g.s.ticks=450;
    const [l,r]=g.s.fighters;
    l.x=1426;r.x=1646;g.s.fighters[side].meter=100;
    if(part==='remate')g.s.fighters[1-side].hp=1;
    const moveButton={normal:Buttons.THROW,atras:Buttons.THROW|(side?Buttons.R:Buttons.L),especial:Buttons.S,gancho:Buttons.HP,super:Buttons.X,patada:Buttons.HK}[moveKey];
    for(let n=0;n<+tick;n++)Game.tick(g,!n&&!side?moveButton:0,!n&&side?moveButton:0);
  }
  else if(/^presidentes-/.test(name)){
    const [,i,j,s,action,tick,screen]=name.split('-');
    extra=screen==='wide'?78:0;
    g.cfg.pad.touch=screen!=='desktop';
    if(action==='select'){
      Game.action(g,'presidents');Game.go(g,'select',+i);
    }else{
      Game.matchup(g,+i,action!=='ready',+s,+j);
      if(g.screen==='fight'){
        for(let t=0;t<112;t++)Game.tick(g,0,0);
        if(!['neutral','ready'].includes(action))for(let t=0;t<33;t++)Game.tick(g,Buttons.R,0);
        for(let t=0;t<+tick;t++)Game.tick(g,({guard:Buttons.G,super:Buttons.X,punch:Buttons.MP,jump:Buttons.U,special:Buttons.S,low:Buttons.S|Buttons.D})[action]||0,0);
      }
    }
  }
  else if(name.startsWith('mayo-real')){
    extra=93;
    g.cfg.pad.touch=false;
    Game.matchup(g,0,true,1);
    for(let i=0;i<133;i++)Game.tick(g,0,0);
    if(name.endsWith('golpe')){
      for(let i=0;i<57;i++)Game.tick(g,Buttons.R,0);
      for(let i=0;i<12;i++)Game.tick(g,Buttons.MP,0);
    }else if(name.endsWith('grito')){
      for(let i=0;i<24;i++)Game.tick(g,Buttons.X,0);
    }else if(name.endsWith('super')){
      for(let i=0;i<28;i++)Game.tick(g,Buttons.X,0);
    }else if(name.endsWith('mando')){
      for(let i=0;i<9;i++)Game.tick(g,Buttons.G,0);
    }
  }
  else if(name==='home'){g.motion=29}
  else if(/^body[01]-[0-9]+$/.test(name)){
    const [id,steps]=name.slice(4).split('-').map(Number);
    Game.action(g,'test_body',id^1);
    for(let j=0;j<steps;j++)Game.tick(g,0,0);
  }
  else if(name==='sur'||name==='duplex'){
    Game.action(g,'mode','cpu');Game.action(g,'region');
    if(name==='duplex')Game.action(g,'fighter',9);
    g.focus=name==='duplex'?13:4;
  }
  else if(/^(face|foto|perfil|libro|poder|voz)[0-9]+(-[0-9]+)?$/.test(name)){
    const [,kind,id,when]=/([a-z]+)([0-9]+)(?:-([0-9]+))?/.exec(name);
    const n=Number(id),kit=g.db[n].kit;
    if(kind==='face')Game.matchup(g,n);
    else if(kind==='foto'){
      Game.action(g,'gallery');g.guide=n;
    }else if(kind==='libro'){
      Game.action(g,'help');g.guide=n;
    }else if(kind==='voz'){
      Game.action(g,'voices');g.listen_id=n;Game.action(g,'listen');
      for(let t=0;t<22;t++)Game.tick(g,0,0);
    }else{
      g.mode='training';g.pick=[n,kit.foe??(n^1)];g.stage=kit.stage??(n>>1);
      Game.start(g);
      for(let i=0;i<95;i++)Game.tick(g,0,0);
      if(kind==='poder'){
        const dist=Math.min(165,kit.specials.super[4]+7);
        g.s.fighters[0].x=1536-dist*2;g.s.fighters[1].x=1536+dist*2;
        for(let t=0;t<Number(when??(kit.specials.super[0]+9));t++)Game.tick(g,t?0:Buttons.X,0);
      }
    }
  }
  else if(name==='voices'||name==='listen'){
    Game.action(g,'voices');
    if(name==='listen'){
      Game.action(g,'record',1);Game.action(g,'listen');
      for(let i=0;i<37;i++)Game.tick(g,0,0);
    }
  }
  else if(['books','circuits','cover','chapter','ending','quest'].includes(name)){
    Game.action(g,'circuits');
    if(name!=='circuits')Game.action(g,'books');
    if(['cover','chapter','ending','quest'].includes(name)){
      Game.action(g,'cover',name==='cover'?0:(name==='ending'?3:2));
      if(name==='ending')g.cfg.books[7]=[3,7];
      if(name!=='cover')Game.action(g,'read',1);
      if(name==='quest'){Game.action(g,'start');for(let n=0;n<110;n++)Game.tick(g,0,0)}
    }
  }
  else if(['escape','grapple','switch','clinch'].includes(name)){
    Game.action(g,'help');g.guide=3;Game.action(g,'guide_tab',1);
    if(name!=='clinch'){
      Game.action(g,'drill',{grapple:5,switch:6,escape:7}[name]);
      if(name==='escape')Game.action(g,'practice');
      for(let n=0;n<({escape:74,grapple:43,switch:53}[name]);n++)Game.tick(g,0,0);
    }
  }
  else if(/^grip[0-3]-[0-9]+$/.test(name)){
    const [id,when]=name.slice(4).split('-').map(Number);
    g.mode='local';g.pick=[id,id^1];g.stage=id>>1;Game.start(g);
    for(let n=0;n<98;n++)Game.tick(g,0,0);
    for(let i=0;i<50;i++)Game.tick(g,Buttons.R,Buttons.L);
    for(let n=0;n<when;n++)Game.tick(g,n===0?Buttons.L|Buttons.THROW:0,0);
  }
  else if(name==='calibrate'||name==='pad_report'){
    Game.action(g,'test_pad');
    for(let j=0;j<8;j++){
      const angle=j*Math.PI/4;
      Game.pointer(g,j===0?1:2,7,86+41*Math.cos(angle),273+41*Math.sin(angle),true);
    }
    Game.pointer(g,0,7,86,273,true);
    for(let i=1;i<=5;i++){
      const [x,y]=PF.touch.CASUAL[i];Game.pointer(g,1,7,x,y,true);Game.pointer(g,0,7,x,y,true);
    }
    if(name==='pad_report')Game.action(g,'pad_report');
  }
  else if(/^ready[0-3]$/.test(name))Game.matchup(g,Number(name.at(-1)));
  else if(['coach','near','chain'].includes(name)){
    Game.matchup(g,0,true);
    for(let n=0;n<100;n++)Game.tick(g,0,0);
    if(name!=='coach'){
      for(let n=0;n<60;n++)Game.tick(g,Buttons.R,0);
      Game.tick(g,0,0);
      if(name==='chain')for(let n=0;n<6;n++)Game.tick(g,Buttons.P,0);
    }
  }
  else if(name==='fight'||name==='mayo'||name==='wide'||name==='narrow'||name==='guard'){
    g.mode='local';
    if(name==='mayo'||name==='wide') {g.pick=[2,3];g.stage=1}
    if(name==='wide')extra=80;
    Game.start(g);
    for(let i=0;i<130;i++)Game.tick(g,0,0);
    if(name==='wide')g.motion=204;
    if(name==='guard'){
      for(let i=0;i<29;i++) Game.tick(g,Buttons.R,Buttons.L);
      for(let i=0;i<10;i++) Game.tick(g,Buttons.MP,Buttons.G);
    }
  }else if(['mindright','mindcalm','mindrightburst','mindcalmburst'].includes(name)){
    g.mode='local';g.stage=1;g.cfg.calm=name.includes('calm');
    g.pick=[0,2];Game.start(g);
    for(let i=0;i<100;i++)Game.tick(g,0,0);
    g.s.fighters[1].meter=100;
    for(let i=0;i<(name.endsWith('burst')?67:42);i++)Game.tick(g,0,Buttons.X);
  }else if(['wave','mind','discharge','storm','platform','boxes','touch'].includes(name)){
    g.mode='training';g.stage=['storm','platform','touch'].includes(name)?0:1;
    g.pick={wave:[0,1],mind:[2,3],discharge:[2,3],storm:[1,0],platform:[3,0],boxes:[3,1],touch:[1,0]}[name];
    Game.start(g);
    for(let i=0;i<100;i++)Game.tick(g,0,0);
    if(name==='touch'){
      Game.pointer(g,1,1,115,274,true);Game.pointer(g,1,2,531,252,true);
      for(let i=0;i<13;i++)Game.tick(g,0,0);
    } else if(name==='boxes'){
      g.boxes=true;
      for(let i=0;i<57;i++)Game.tick(g,Buttons.R,0);
      for(let i=0;i<9;i++)Game.tick(g,Buttons.MP,0);
    } else {
      if(name==='platform')for(let i=0;i<31;i++)Game.tick(g,Buttons.R,0);
      for(let i=0;i<({mind:42,discharge:67,wave:27,platform:31,storm:28})[name];i++)Game.tick(g,Buttons.X,0);
    }
  }else if(/^tech_[0-3]_[0-3]$/.test(name)){
    const [,id,slot]=name.split('_').map(Number);
    g.mode='training';g.stage=id%2;g.pick=[id,id^1];
    Game.start(g);
    for(let i=0;i<92;i++)Game.tick(g,0,0);
    const m=g.db[id].book['s'+slot];
    const command=Buttons.S|[0,Buttons.R,Buttons.L,Buttons.D][slot];
    for(let i=0;i<m.start+(m.tag==='orb'?15:Math.ceil(m.active/2));i++)Game.tick(g,i?0:command,0);
  }else if(['impact','perfect','jumpdust','impactmirror'].includes(name)){
    g.mode='local';Game.start(g);
    for(let i=0;i<91;i++)Game.tick(g,0,0);
    if(name==='jumpdust'){
      for(let i=0;i<6;i++)Game.tick(g,Buttons.U,0);
    }else{
      for(let i=0;i<29;i++)Game.tick(g,Buttons.R,Buttons.L);
      for(let i=0;i<13;i++)Game.tick(g,name==='impactmirror'?0:Buttons.MP,name==='impactmirror'?Buttons.MP:name==='perfect'&&i>=7?Buttons.G:0);
    }
  }else if(name==='thumbs'||name==='southpaw'){
    g.mode='training';g.cfg.pad.profile=name==='southpaw'?1:0;
    g.cfg.pad.extras=true;g.cfg.pad.mirror=name==='southpaw';Game.start(g);
    for(let i=0;i<100;i++)Game.tick(g,0,0);
  }else if(name==='lab'||name==='labmirror'||name==='labclassic'){
    g.mode='training';g.cfg.pad.profile=name==='lab'?0:1;g.cfg.pad.mirror=name==='labmirror';
    Game.start(g);
    Game.action(g,'lab');Game.action(g,'position');g.boxes=true;
    for(let i=0;i<9;i++)Game.tick(g,Buttons.MP,0);
    Game.action(g,'frame');Game.tick(g,0,0);
  }else if(['practice','example','mastered'].includes(name)){
    Game.action(g,'help');g.guide=0;
    Game.action(g,'drill',2);
    if(name!=='example')Game.action(g,'practice');
    const n={example:41,practice:73,mastered:170}[name];
    for(let i=0;i<n;i++)Game.tick(g,i===74?Buttons.L|Buttons.S:0,0);
  }else if(['intro','signal','ko','takes'].includes(name)){
    Game.start(g);
    const target={intro:24,signal:74,ko:111,takes:164}[name];
    for(let i=0;i<target;i++){
      if(i===90){g.s.fighters[1].hp=25;g.s.fighters[0].x=g.s.fighters[1].x-255}
      Game.tick(g,i===90?Buttons.P:0,0);
    }
  }else if(name==='tutorial'){
    g.mode='tutorial';Game.start(g);
  }else if(name==='result'||name==='replay'){
    Game.start(g);
    const challenger=Opponent.init();
    for(let i=0;i<10000&&g.screen==='fight';i++) Game.tick(g,Opponent.choose(challenger,g.s,g.db,0,1),0);
    if(name==='replay'){
      Game.action(g,'watch',0);
      for(let n=0;n<243;n++)Game.tick(g,0,0);
    }
  }else{
    g.screen=name;
    if(name==='classic'){g.screen='edit';g.cfg.pad.profile=1}
    if(['bucaram','milei','correa','moreno'].includes(name)){
      g.guide=g.db.findIndex(c=>c.kit.id===name);g.screen='gallery';
    }
    if(name==='blind')g.order=[2,0,1,3];
    if(/^profile_[0-3]$/.test(name)){
      g.screen='blind';g.duel_test=true;g.blind=Number(name.at(-1));
    }
    if(name==='settings')g.section=1;
    if(name==='select')g.focus=0;
    if(name==='guide')g.guide=1;
    if(name==='tactics'){g.screen='guide';g.guide_tab=2;g.guide=2}
    if(name==='basics'){g.screen='guide';g.guide_tab=1;g.guide=3}
    if(name==='history')g.cfg.history=[{a:0,b:1,arena:1,mode:"cpu",p:[2,1],win:0}];
    if(name==='pause'){Game.start(g);for(let i=0;i<124;i++)Game.tick(g,0,0);Game.pause(g)}
  }
  Game.layout(g,extra,extra);
  return drawList(g);
}
function drawList(g){
  displayList.length=0;
  Game.draw(canvasOps,g);
  g.sounds.length=0;
  return [g.border,...displayList];
}
const duel=demoState();
duel.mode='local';duel.pick=[0,1];duel.stage=0;
Game.start(duel);
let bots=[Opponent.init(),Opponent.init()];
function videoFrame(index,onSound){
  if(index===450){
    duel.pick=[1,0];duel.stage=1;
    Game.start(duel);bots=[Opponent.init(),Opponent.init()];
  }
  for(let i=0;i<2;i++){
    const left=Opponent.choose(bots[0],duel.s,duel.db,0,1);
    const right=Opponent.choose(bots[1],duel.s,duel.db,1,2);
    // Record actual matches. Player 1 waits a single tick at the second opening.
    Game.tick(duel,duel.stage===1&&duel.s.ticks===90?0:left,right);
    if(onSound){
      for(const [cue,speed,level,pan] of duel.sounds)onSound(index*2+i,cue,speed,level,pan);
      duel.sounds.length=0;
    }
  }
  return drawList(duel);
}
if(typeof module!=='undefined')module.exports={scene,videoFrame};
