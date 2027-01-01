'use strict';
// Exercise full campaign fights through the same inputs as a human player.
// No meter grants, skipped rounds, forced winners or edited checkpoints.
const assert=require('node:assert/strict');
require('../builds/web/bundle.js');
const {app:A,campaign:Campaign,commands:C,cpu:AI}=PF;

function controls(g,attempt){
  // Own seed for the player's sparring bot. Do not consume the rival's RNG.
  const bot=AI.init();
  let seed=2897+1237*attempt;
  return ()=>{
    const s=g.s,[a,b]=s.fighters;
    const view={...s,seed};
    const input=AI.choose(bot,view,g.db,0,2);
    seed=view.seed;
    if(s.phase!=='fight'||s.freeze||g.chapter.seal||a.stun||a.y!==0||a.move!=='')return input;
    const slot=g.chapter.slot;
    if(slot===4&&a.meter<100)return input;
    const front=a.face===1?C.R:C.L,back=a.face===1?C.L:C.R;
    const range=[105,113,85,73,113][slot]+attempt%5*10;
    if(attempt%3!==0&&Math.abs(a.x-b.x)>=range*4)return front;
    if(a.pad.held&(C.S|C.X))return 0;
    return [C.S,C.S|front,C.S|back,C.S|C.D,C.X][slot];
  };
}

const make=()=>A.create(PF_ASSETS.league,PF_ASSETS.atlas,false);
function run(level){
  let save=make().cfg;
  save.level=level;
  const stats={level,battles:0,ticks:0,seals:0,endings:0};
  for(let id=0;id<Campaign.NAMES.length;id++)for(let route=0;route<Campaign.PARTS[id].length;route++){
    const issue=Campaign.issue_id(id,route);
    for(let page=0;page<3;page++){
      for(let attempt=0;;attempt++){
        assert.ok(attempt<220,'Bot retry limit at '+[level,id,route,page].join('/'));
        const g=make();
        assert.ok(A.restore(g,JSON.parse(JSON.stringify(save))));
        A.action(g,'cover',id);A.action(g,'read',route);
        assert.equal(g.series,page);assert.equal(g.chapter.issue,issue);
        A.action(g,'start');
        const input=controls(g,attempt);
        let ticks=0;
        while(g.screen==='fight'&&ticks<33000){
          A.tick(g,input(),0);
          ticks++;
          g.sounds.length=0;
        }
        assert.equal(g.screen,'result');
        const won=g.s.winner===0,earned=won&&g.chapter.seal;
        stats.battles++;stats.ticks+=ticks;
        assert.deepEqual(g.cfg.books[issue],[page+Number(won),(1<<(page+Number(earned)))-1]);
        if(!earned)continue;
        stats.seals++;save=g.cfg;
        A.action(g,'chapter',page+1);
        assert.equal(g.screen,'chapter');
        if(page===2){assert.deepEqual(save.books[issue],[3,7]);stats.endings++}
        break;
      }
    }
  }
  assert.ok(save.books.every(([n,mask])=>n===3&&mask===7));
  assert.equal(stats.endings,Campaign.ROUTES.length);
  assert.equal(stats.seals,3*stats.endings);
  console.log(JSON.stringify(stats));
}
for(const level of process.argv.length>2?process.argv.slice(2).map(Number):[0,1,2]){
  assert.ok([0,1,2].includes(level),'Choose 0 (Suave), 1 (Media) or 2 (Intensa)');
  run(level);
}
