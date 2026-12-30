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
    if(Math.max(...g.pick)>1){
      const piece=images.find(image=>image[0]===key&&image[1]===info.duel&&image[6]===(seat===1));
      assert.ok(piece,kit.id+' seat '+seat);
      pieces.push(piece);
      assert.ok(!images.some(image=>image[0].startsWith('actor-')));
      if(idx>=4)for(const k of [key,info.sheet,PF.arena.burst_name(idx)])assert.ok(needed.includes(k),k);
    }else assert.ok(images.some(image=>image[0]==='actor-'+kit.id));
  }
  return pieces;
}
test('Every ordered pair including mirror matches can be picked on screen and launch its actual super',()=>{
  const g=make();
  let checked=0;
  for(let left=0;left<g.db.length;left++)for(let right=0;right<g.db.length;right++){
    Game.go(g,'home');choose(g,'presidents');pick(g,left);pick(g,right);
    assert.equal(g.screen,'stage');choose(g,'stage',(left+right)%2);
    assert.deepEqual(g.pick,[left,right]);
    g.mode='local';
    for(let i=0;i<98;i++)Game.tick(g,0,0);
    const before=art(g);
    g.sounds.length=0;
    g.s.fighters[0].meter=100;
    for(let t=0;t<g.db[left].book.super.start+2;t++)Game.tick(g,C.X,0);
    assert.equal(g.s.fighters[0].move,'super');
    assert.deepEqual(art(g),before);
    const kit=g.db[left].kit;
    assert.ok(g.sounds.some(cue=>cue[0]===kit.specials.super[12]),kit.id);
    if(kit.voice)assert.ok(g.sounds.some(cue=>cue[0]===kit.voice));
    checked++;
  }
  console.log('PF_PAIRS',checked);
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
