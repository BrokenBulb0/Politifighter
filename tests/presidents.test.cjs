'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
require('../builds/web/bundle.js');
const {app:Game,commands:C,cpu,actors,screens}=PF;
const make=()=>Game.create(PF_ASSETS.league,PF_ASSETS.atlas,true);
function frame(g){
  const images=[],words=[];
  const nothing=()=>{};
  Game.draw(new Proxy({
    image:(...args)=>{assert.ok(PF_ASSETS.images[args[0]],args[0]);images.push(args)},
    label:text=>words.push(text)
  },{get:(obj,name)=>obj[name]||nothing}),g);
  return {images,words};
}
function choose(g,act,arg){
  frame(g);
  const b=g.hot.find(row=>row[4]===act&&(arg===undefined||row[5]===arg));
  assert.ok(b,[g.screen,act,arg].join(' '));
  const [x,y,w,h]=b;
  Game.pointer(g,1,32,x+w/2,y+h/2,true);
  Game.pointer(g,0,32,x+w/2,y+h/2,true);
}
function pick(g,id){
  if(Math.trunc(id/25)!==g.region_page)choose(g,'roster_page');
  choose(g,'fighter',id);
}
function art(g){
  const {images,words}=frame(g);
  const needed=screens.extra_art(g);
  const pieces=[];
  for(const seat of [0,1]){
    const idx=g.pick[seat],kit=g.db[idx].kit;
    assert.equal(g.s.fighters[seat].id,idx);
    assert.equal(actors.fighter(g,seat).name,kit.name);
    assert.ok(words.includes(kit.name));
    assert.ok(!words.some(label=>String(label).startsWith('Poderes de ')));
    const info=g.atlas[kit.id];
    const key=info.stance||'duel-'+kit.id;
    if(g.energy){
      const piece=images.find(image=>image[0]==='actor-'+kit.id&&image[6]===(seat===1));
      assert.ok(piece,kit.id+' seat '+seat);
      pieces.push(piece);
      const cell=actors.pose(g,g.s.fighters[seat]);
      assert.deepEqual(piece[1],idx<2?g.atlas.actors[kit.id][cell][0]:actors.region(cell));
      assert.equal(images.filter(image=>image[0].startsWith('actor-')).length,2);
      if(idx>=2)assert.ok(needed.includes('actor-'+kit.id));
      if(idx>=4)for(const k of [info.sheet,PF.arena.burst_name(idx)])assert.ok(needed.includes(k),k);
    }else{
      const f=g.s.fighters[seat],id='actor-'+kit.id;
      const cell=actors.pose(g,f);
      const piece=images.find(im=>im[0]===id&&im[6]===(f.face<0));
      assert.ok(piece,kit.id+' seat '+seat);
      assert.deepEqual(piece[1],idx<2?g.atlas.actors[kit.id][cell][0]:actors.region(cell));
      if(idx>=2)assert.ok(needed.includes(id));
      if(idx>=4)for(const k of [info.sheet,PF.arena.burst_name(idx)])assert.ok(needed.includes(k),k);
      assert.equal(images.filter(im=>im[0].startsWith('actor-')).length,2);
    }
  }
  return pieces;
}
for(const energy of [false,true])test('Every ordered pair picks and launches its own super in '+(energy?'energy':'animated')+' mode',()=>{
  const g=make();
  let checked=0;
  for(let left=0;left<g.db.length;left++)for(let right=0;right<g.db.length;right++){
    Game.go(g,'home');choose(g,'presidents');
    assert.equal(g.energy,false);if(energy)choose(g,'style');
    pick(g,left);pick(g,right);assert.equal(actors.duel(g),energy);
    assert.equal(g.screen,'stage');choose(g,'stage',(left+right)%2);
    assert.deepEqual(g.pick,[left,right]);
    g.mode='local';
    for(let i=0;i<98;i++)Game.tick(g,0,0);
    const before=art(g),standing=actors.pose(g,g.s.fighters[0]);
    g.sounds.length=0;
    g.s.fighters[0].meter=100;
    for(let t=0;t<g.db[left].book.super.start+2;t++)Game.tick(g,C.X,0);
    assert.equal(g.s.fighters[0].move,'super');
    const after=art(g);
    if(energy)assert.notDeepEqual(after[0][1],before[0][1]);
    assert.notEqual(actors.pose(g,g.s.fighters[0]),standing);
    const kit=g.db[left].kit;
    assert.ok(g.sounds.some(cue=>cue[0]===kit.specials.super[12]),kit.id);
    if(kit.voice)assert.ok(g.sounds.some(cue=>cue[0]===kit.voice));
    checked++;
  }
  assert.equal(checked,625);console.log('PF_PAIRS',energy?'energy':'animated',checked);
});
test('The record, save, replay and private room preserve the identity of both presidents',()=>{
  const g=make();Game.matchup(g,2,false,0,3);choose(g,'challenge');
  const bot=cpu.init();
  for(let n=0;n<23000&&g.screen==='fight';n++)Game.tick(g,cpu.choose(bot,g.s,g.db,0,2),0);
  assert.equal(g.screen,'result');
  assert.ok(g.cfg.history[0].presidents);
  const again=make();assert.ok(Game.restore(again,JSON.parse(JSON.stringify(g.cfg))));
  choose(again,'history');
  const saved=frame(again).words;
  for(const i of [2,3])assert.ok(saved.includes(again.db[i].kit.name));
  choose(again,'watch',0);art(again);
  for(let n=0;n<23000&&!again.replay.ended;n++)Game.tick(again,0,0);
  assert.ok(again.replay.ok);art(again);
  for(const seat of [0,1]){
    const room=make();assert.ok(Game.join(room,seat,7,8,0,true,true));
    art(room);
  }
});

test('The 23 extra atlases register contact on both sides and keep the floor pivot',()=>{
  const g=make(),{bout:B}=PF;
  for(let id=2;id<g.db.length;id++){
    Game.matchup(g,id,true,0,id);
    g.s.phase='fight';
    const kit=g.db[id].kit, sheet=g.atlas.motions[kit.id];
    for(const f of g.s.fighters){
      const center=Math.round(f.x/4)-64;
      for(const name of Object.keys(actors.IMPACT)){
        const m=g.db[id].book[name];
        for(const buff of [0,60]){
          Object.assign(f,{mode:'active',move:name,age:m.start+1,buff});
          const cell=actors.pose(g,f);
          const [x,y,w]=actors.position(g,f,0,cell);
          const scale=(kit.height+16)/224;
          const reach=Math.round(178*scale)+Math.round(sheet.tips[cell][0]*scale);
          const tip=f.face>0?x+reach:x+w-reach;
          assert.equal(tip,center+f.face*B.reach(f,m),kit.id+'/'+name);
          assert.equal(y+Math.round(296*scale),282);
          assert.equal(actors.contact_height(g,f),Math.round(sheet.tips[cell][1]*scale));
        }
      }
      for(const [n,name] of ['s0','s1','s2','s3','super'].entries()){
        const m=g.db[id].book[name];
        Object.assign(f,{mode:'active',move:name,age:m.start+1,buff:0});
        assert.equal(actors.pose(g,f),n===4?17:sheet.poses[n],kit.id+'/'+name);
        assert.ok(actors.socket(g,f,0).every(Number.isFinite));
      }
    }
  }
});

test('Loading a legacy energy replay or previewing a drill does not change the selected style',()=>{
  const g=make();
  Game.matchup(g,2,false,0,3);choose(g,'challenge');
  const bot=cpu.init();
  for(let n=0;n<23000&&g.screen==='fight';n++)Game.tick(g,cpu.choose(bot,g.s,g.db,0,2),0);
  assert.equal(g.cfg.history[0].energy,false);
  for(const value of [undefined,false,true]){
    const cfg=structuredClone(g.cfg),again=make();
    if(value===undefined)delete cfg.history[0].energy;else cfg.history[0].energy=value;
    assert.ok(Game.restore(again,cfg));
    choose(again,'history');choose(again,'watch',0);
    assert.equal(actors.duel(again),value!==false);art(again);
    Game.end_review(again);assert.equal(again.energy,false);
  }
  Game.go(g,'home');choose(g,'presidents');choose(g,'style');
  Game.action(g,'card',3);Game.action(g,'drill',0);
  assert.equal(g.energy,false);assert.ok(screens.extra_art(g).includes('actor-moreno'));
  Game.action(g,'drill_back');assert.equal(g.energy,true);
});

test('Selectors and both combat styles cycle authored poses for every fighter and respect reduced motion',()=>{
  for(let id=0;id<25;id++){
    const g=make();Game.go(g,'select',id);
    const key='actor-'+g.db[id].kit.id;
    for(const calm of [false,true]){
      g.cfg.calm=calm;
      const seen=new Set();
      for(let i=0;i<192;i+=3){
        g.time=g.motion=i;
        const op=frame(g).images.find(a=>a[0]===key);
        assert.ok(op,key);
        seen.add(JSON.stringify(op[1]));
      }
      if(calm)assert.equal(seen.size,1);else assert.ok(seen.size>=5,key+' '+seen.size);
    }
    g.cfg.calm=false;
    for(const energy of [true,false]){
      Game.matchup(g,id,true,0,(id+1)%25);g.presidents=true;g.energy=energy;
      g.mode='local';g.s.phase='fight';g.s.fighters[0].meter=100;
      const frames=new Set();
      for(let i=0;i<95;i++){
        Game.tick(g,i===0?C.X:0,0);
        const im=frame(g).images.find(a=>a[0]===key);
        assert.ok(im);frames.add(JSON.stringify(im[1]));
      }
      assert.ok(frames.size>=5,key+' '+energy+' '+frames.size);
    }
  }
});
