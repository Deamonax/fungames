import test from "node:test";
import assert from "node:assert/strict";
import {GameModel,TOWERS,PADS,ROUTES,FOES,wavePlan,towerStats,MAX_WAVE,dist} from "../src/model.mjs";
test("road geometry and bosses",()=>{
 for(const r of ROUTES){assert.ok(r.length>100);assert.ok(r.at(-1).d>1100);assert.ok(r.every(p=>Number.isFinite(p.x)&&Number.isFinite(p.y)&&Number.isFinite(p.d)));}
 assert.equal(PADS.length,36);for(const p of PADS){assert.ok(Math.min(...ROUTES.flat().map(q=>dist(p,q)))>=40,"pad overlaps road");}for(let n=1;n<=MAX_WAVE;n++)assert.ok(wavePlan(n).length>=13);
 assert.equal(wavePlan(8).filter(x=>x.kind===8).length,1);assert.equal(wavePlan(24).filter(x=>x.kind===9).length,1);
});
test("economy and mutually exclusive tower paths",()=>{
 const g=new GameModel(7);assert.equal(g.build(0,0),true);assert.equal(g.gold,315);assert.equal(g.build(0,1),false);
 assert.equal(g.upgrade(0),true);assert.equal(g.upgrade(0,-1),false);g.gold=200;assert.equal(g.upgrade(0,0),true);assert.equal(g.towers[0].spec,0);
 assert.equal(g.upgrade(0,1),false);assert.ok(towerStats(g.towers[0],[]).range>200);assert.equal(g.sell(0),true);assert.equal(g.towers[0],null);
});
test("elemental reactions",()=>{
 let events=[];const g=new GameModel(8,1,e=>events.push(e));g.wave=5;
 let e=g.spawn(2,0,500);e.chill=2;g.impact({kind:1,t:{spec:0},target:e.id,damage:45,x:e.x,y:e.y});
 assert.ok(events.some(e=>e.name==="SHATTER"));assert.equal(e.chill,0);
 e.burn=2;g.impact({kind:1,t:{spec:0},target:e.id,damage:10,x:e.x,y:e.y});assert.ok(events.some(e=>e.name==="IGNITION"));
 let v=g.spawn(2,0,500);v.chill=2;g.impact({kind:3,t:{spec:-1},target:v.id,damage:10,x:v.x,y:v.y});
 assert.ok(events.some(e=>e.name==="STEAM"));assert.ok(v.weaken>0);assert.equal(g.reactions,3);
});
test("Storm chains to distinct enemies and Arcane breaks shields",()=>{
 const events=[],g=new GameModel(42,1,e=>events.push(e));g.wave=7;g.gold=1000;
 assert.ok(g.build(0,4));assert.ok(g.build(1,5));assert.ok(g.upgrade(0));assert.ok(g.upgrade(0,0));
 const a=g.spawn(2,0,500),b=g.spawn(2,0,520),c=g.spawn(2,0,540);a.chill=1;
 const bh=b.hp,ch=c.hp;g.impact({kind:4,t:{spec:0},target:a.id,damage:25,x:a.x,y:a.y});
 assert.ok(b.hp<bh&&c.hp<ch);assert.ok(events.some(e=>e.name==="FROST STORM"));assert.ok(events.some(e=>e.type==="chain"));
 const shield=g.spawn(5,0,570);g.impact({kind:5,t:{spec:0},target:shield.id,damage:30,x:shield.x,y:shield.y});assert.equal(shield.shield,0);assert.ok(shield.weaken>0);
});
test("boss telegraph, interrupt, shield phases and gate loss",()=>{
 const g=new GameModel(9);g.wave=24;g.state="wave";g.gold=500;g.build(1,0);
 let e=g.spawn(9,0,460);e.x=PADS[1].x;e.y=PADS[1].y;e.ability=0;
 g.boss(e,.1);assert.ok(g.hazards.length===1);assert.equal(g.castLightning(e.x,e.y),true);assert.equal(g.hazards[0].cancel,true);
 e.hp=e.maxHp*.6;g.boss(e,.1);assert.equal(e.phase,1);assert.equal(e.shield,4);
 g.lightning=0;g.castLightning(e.x,e.y);assert.equal(e.shield,3);
 e.d=ROUTES[0].at(-1).d-1;g.step(.1);assert.equal(g.state,"lost");
});
test("relic choices and wave checkpoint restore",()=>{
 const g=new GameModel(9);g.build(0,0);g.wave=4;g.state="wave";g.queue=[];g.enemies=[];g.step(.01);
 assert.equal(g.state,"relic");assert.equal(g.offers.length,3);assert.equal(g.chooseRelic(g.offers[0]),true);assert.equal(g.state,"ready");
 const h=GameModel.restore(JSON.parse(JSON.stringify(g.snapshot())));assert.equal(h.wave,4);assert.equal(h.gold,g.gold);assert.deepEqual(h.relics,g.relics);assert.equal(h.towers[0].kind,0);
});
function simulate(mode,style,active=true){
 const g=new GameModel(5381,mode),order=[0,1,2,3,4,5,10,11,12,13,14,15,20,21,23,24,27,6,7,8,9,16,17,18,19,22,25,26,28,29,30,31,32,33,34,35],kinds=order.map((_,i)=>(i+(style===0?0:1))%6);
 let ticks=0;
 while(!["won","lost"].includes(g.state)&&ticks<85000){
  if(g.state==="ready"){
   for(let j=0;j<order.length;j++){
    const i=order[j];if(j>3+g.wave*2&&g.wave<16)break;
    if(!g.towers[i])g.build(i,kinds[j]);
   }
   for(const i of order){const t=g.towers[i];if(t&&t.level<3)g.upgrade(i,t.kind===1?0:t.kind===2?0:1);}
   g.startWave();
  }else if(g.state==="relic")g.chooseRelic(g.offers.includes(2)?2:g.offers.includes(4)?4:g.offers[0]);
  else{
   let lead=g.enemies.find(e=>e.alive&&e.kind>=8)||g.enemies.filter(e=>e.alive).sort((a,b)=>b.d-a.d)[0];
   if(lead&&active){g.moveHero(lead.x,lead.y);if(g.lightning<=0&&(g.enemies.filter(e=>e.alive&&dist(e,lead)<100).length>=3||lead.kind>=8))g.castLightning(lead.x,lead.y);if(g.charge>=99.99&&(g.enemies.length>=6||lead.kind>=8))g.castStorm();}
   g.step(.075);
  }ticks++;
 }
 return {mode,style,active,state:g.state,wave:g.wave,lives:g.lives,kills:g.kills,reactions:g.reactions,gold:g.gold,ticks};
}
test("campaign simulations terminate and permit a successful tactical build",()=>{
 const results=[simulate(0,0),simulate(1,0),simulate(1,1),simulate(2,1),simulate(1,1,false)];
 console.log("BALANCE_RESULTS",JSON.stringify(results));
 assert.ok(results.every(r=>["won","lost"].includes(r.state)));
 assert.ok(results.some(r=>r.state==="won"),"At least one tactical build should win.");
 assert.ok(results[0].wave>=8);
 assert.ok(results[3].lives>=results[4].lives||results[4].state==="lost"||results[3].wave>=results[4].wave);
});
