// Deterministic gameplay simulation. Rendering, input and persistence are adapters.
export const WIDTH=1200, HEIGHT=680, MAX_WAVE=24;
export const TOWERS=[
 {name:"Ranger",title:"Ranger Lodge",cost:85,range:168,damage:23,rate:.58,color:"#edc479",role:"Fast precision",paths:["Deadeye","Multishot"],tips:["Pierces armor, longer range","A second arrow at another foe"]},
 {name:"Cannon",title:"Iron Foundry",cost:115,range:151,damage:47,rate:1.28,color:"#ffac6e",role:"Blast & shatter",paths:["Siege Engine","Cluster Bombs"],tips:["Breaks armor and shields","Wider, stronger splash"]},
 {name:"Frost",title:"Winter Shrine",cost:95,range:150,damage:12,rate:.82,color:"#8de8ff",role:"Slow & shatter",paths:["Permafrost","Ice Lance"],tips:["Slows groups of enemies","Bonus damage on chilled foes"]},
 {name:"Flame",title:"Ember Keep",cost:100,range:134,damage:17,rate:.66,color:"#ff8d65",role:"Burn & ignite",paths:["Wildfire","Dragon Breath"],tips:["Spreads fire to nearby foes","Powerful focused burn"]},
 {name:"Storm",title:"Thunder Spire",cost:130,range:145,damage:26,rate:1.04,color:"#c9b0ff",role:"Chain lightning",paths:["Tempest","Overcharge"],tips:["Chains to five foes","More damage to chilled foes"]},
 {name:"Arcane",title:"Astral Observatory",cost:145,range:180,damage:52,rate:1.45,color:"#7bdec9",role:"Armor breaker",paths:["Disintegrator","Astral Lance"],tips:["Destroys shields, weakens armor","Long-range magical burst"]}
];
export const FOES=[
 {name:"Goblin",hp:55,speed:57,gold:8,armor:0,size:36,leak:1},
 {name:"Warg",hp:39,speed:100,gold:8,armor:0,size:40,leak:1},
 {name:"Iron Brute",hp:165,speed:43,gold:15,armor:.56,size:52,leak:2},
 {name:"Wisp",hp:72,speed:76,gold:10,armor:.08,size:39,leak:1,fly:true},
 {name:"Shaman",hp:110,speed:49,gold:14,armor:.08,size:44,leak:2},
 {name:"Shield Guard",hp:155,speed:48,gold:16,armor:.34,size:47,leak:2},
 {name:"Spiderling",hp:33,speed:87,gold:5,armor:0,size:31,leak:1},
 {name:"Ash Fiend",hp:160,speed:65,gold:17,armor:.16,size:49,leak:2},
 {name:"Gorehorn",hp:1550,speed:34,gold:95,armor:.25,size:94,leak:5,boss:true},
 {name:"The Hollow King",hp:3650,speed:29,gold:180,armor:.22,size:116,leak:20,boss:true}
];
export const RELICS=[
 {name:"Hawkeye",icon:"ranger",desc:"Rangers gain 18% range and 20% damage."},
 {name:"Black Powder",icon:"cannon",desc:"Cannon splash radius grows by 35%."},
 {name:"Winter Crown",icon:"frost",desc:"Chill slows more, and shatter deals 35% extra."},
 {name:"Phoenix Heart",icon:"flame",desc:"Burn damage increases by 45%."},
 {name:"Storm Sigil",icon:"storm",desc:"Lightning recovers 30% faster; storm charges faster."},
 {name:"Alchemist",icon:"flame",desc:"Elemental reactions deal 35% more damage."},
 {name:"Golden Oath",icon:"coin",desc:"Kills grant 15% more gold."},
 {name:"Wardstone",icon:"heart",desc:"Restore 5 hearts and gain 65 gold."}
];
export const WAVE_NAMES=["The first raid","Warg pack","Iron advance","The fork opens","Spirits & shields","Spider tide","Shaman convoy","GOREHORN","The burning legion","Armored column","Twin assaults","Winged terror","The iron tide","Dark enchantment","The endless swarm","GOREHORN'S RETURN","The ash horde","Shielded shamans","Night of spirits","The great invasion","The last legion","Relentless darkness","The royal guard","THE HOLLOW KING"];
const WAVE_PLAN=[
 [0],[0,1],[0,2],[0,1,6],[3,5,0],[6,6,1,0],[4,2,1],[8,0,2,6],
 [7,2,3,1],[2,5,0],[1,6,4,0],[3,7,3,1],[2,2,5,0],[4,5,3],[6,6,7,1],[8,5,4,7],
 [7,6,2,1],[5,4,2,5],[3,3,7,4],[6,1,2,3,4],[2,5,7,2],[7,4,5,3,6],[5,2,4,7,3],[9,7,5,4,3,6]
];
export const ROAD_POINTS=[
 [[-55,170],[145,170],[245,226],[245,387],[168,470],[350,495],[430,410],[430,173],[540,116],[675,158],[710,300],[645,420],[710,505],[880,505],[970,410],[945,225],[1055,180],[1165,270],[1245,270]],
 [[-55,170],[145,170],[245,226],[245,387],[168,470],[350,495],[430,410],[525,358],[560,474],[710,505],[880,505],[970,410],[945,225],[1055,180],[1165,270],[1245,270]]
];
const CANDIDATES=[
 [100,233],[179,270],[308,245],[310,360],[365,176],[365,320],[264,546],[104,404],[106,529],
 [315,100],[485,230],[490,305],[555,198],[618,237],[615,327],[585,415],[499,526],[605,553],
 [750,170],[798,262],[756,357],[810,435],[865,555],[889,341],[1033,339],[1062,448],
 [1092,116],[1102,348],[1140,440],[904,125],[860,190],[78,105],[435,95],[842,108],[352,550],[1030,550]
];
export const PADS=CANDIDATES.map(([x,y])=>({x,y}));
export function pathSamples(points){
 const out=[];
 for(let i=0;i<points.length-1;i++){
  const p0=points[Math.max(0,i-1)],p1=points[i],p2=points[i+1],p3=points[Math.min(points.length-1,i+2)];
  const n=Math.max(8,Math.ceil(Math.hypot(p2[0]-p1[0],p2[1]-p1[1])/8));
  for(let j=0;j<n;j++){
   const t=j/n,t2=t*t,t3=t2*t;
   const a=[0,1].map(k=>.5*((2*p1[k])+(-p0[k]+p2[k])*t+(2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t2+(-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t3));
   out.push({x:a[0],y:a[1]});
  }
 }
 const last=points.at(-1);out.push({x:last[0],y:last[1]});
 let length=0;out[0].d=0;
 for(let i=1;i<out.length;i++){length+=dist(out[i-1],out[i]);out[i].d=length;}
 return out;
}
export const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
export const ROUTES=ROAD_POINTS.map(pathSamples);
export function posAt(route,d){
 const p=ROUTES[route],end=p.at(-1);
 if(d>=end.d)return {x:end.x,y:end.y,angle:0};
 let lo=0,hi=p.length-1;
 while(lo+1<hi){const m=(lo+hi)>>1;if(p[m].d<d)lo=m;else hi=m;}
 const a=p[lo],b=p[hi],t=Math.max(0,(d-a.d)/Math.max(.001,b.d-a.d));
 return {x:a.x+(b.x-a.x)*t,y:a.y+(b.y-a.y)*t,angle:Math.atan2(b.y-a.y,b.x-a.x)};
}
export function wavePlan(n){
 const roster=WAVE_PLAN[n-1], count=Math.min(68,18+n*2+(n>=9?6:0)),out=[];
 for(let i=0;i<count;i++){
  let kind=roster[i%roster.length];if(kind>=8&&i!==0)kind=roster[1+i%(roster.length-1)];
  out.push({kind,route:n<4?0:i%2});
 }
 return out;
}
export const upCost=(t)=>Math.round(TOWERS[t.kind].cost*(t.level===1?1.12:2.05));
export function towerStats(t,relics){
 const d=TOWERS[t.kind],factor=[1,1.65,2.4][t.level-1];
 let range=d.range+8*(t.level-1),damage=d.damage*factor,rate=d.rate/(1+.08*(t.level-1));
 if(t.kind===0){if(t.spec===0){range+=36;damage*=1.22;}if(relics.includes(0)){range*=1.18;damage*=1.20;}}
 if(t.kind===3&&t.spec===1)damage*=1.38;
 if(t.kind===5&&t.spec===1)range+=35;
 return {range,damage,rate};
}
export function seeded(seed){let s=seed>>>0;return()=>{s=(Math.imul(s,1664525)+1013904223)>>>0;return s/4294967296;};}
const clamp=(v,l,h)=>Math.max(l,Math.min(h,v));
export class GameModel{
 constructor(seed=2026,mode=1,onEvent=()=>{}){
  this.seed=seed;this.random=seeded(seed);this.mode=clamp(mode,0,2);this.emit=onEvent;
  this.gold=400;this.lives=20;this.wave=0;this.kills=0;this.reactions=0;this.state="ready";this.time=0;
  this.towers=Array(PADS.length).fill(null);this.enemies=[];this.projectiles=[];this.hazards=[];this.relics=[];this.offers=[];this.queue=[];this.spawnTimer=0;this.nextId=1;
  this.hero={x:300,y:290,tx:300,ty:290,cd:0};this.lightning=0;this.charge=0;
 }
 event(type,data={}){this.emit({type,...data});}
 build(i,k){
  if(!this.playable()||!PADS[i]||!TOWERS[k]||this.towers[i]||this.gold<TOWERS[k].cost)return false;
  const cost=TOWERS[k].cost;this.gold-=cost;this.towers[i]={pad:i,kind:k,level:1,spec:-1,spent:cost,cd:0,target:0,stun:0};
  this.event("build",{pad:i});return true;
 }
 upgrade(i,spec=-1){
  const t=this.towers[i];if(!this.playable()||!t||t.level>=3||this.gold<upCost(t)||(t.level===2&&![0,1].includes(spec)))return false;
  const cost=upCost(t);this.gold-=cost;t.spent+=cost;t.level++;t.spec=t.level===3?spec:-1;this.event("build",{pad:i});return true;
 }
 sell(i){const t=this.towers[i];if(!this.playable()||!t)return false;this.gold+=Math.floor(t.spent*.65);this.towers[i]=null;this.event("sell",{pad:i});return true;}
 target(i){if(this.towers[i])this.towers[i].target=(this.towers[i].target+1)%3;}
 playable(){return this.state==="ready"||this.state==="wave";}
 startWave(){
  if(this.state!=="ready"||this.wave>=MAX_WAVE)return false;
  this.wave++;this.queue=wavePlan(this.wave);this.spawnTimer=.22;this.state="wave";this.event("wave",{wave:this.wave});return true;
 }
 spawn(kind,route,d=0){
  const f=FOES[kind],late=Math.max(0,this.wave-8),scale=(1+.075*(this.wave-1)+.0042*(this.wave-1)**2)*[.85,1.20,1.65][this.mode]*(1+late*[.003,.048,.072][this.mode])*(kind===9?[.85,.85,1][this.mode]:1);
  const e={id:this.nextId++,kind,route,d,hp:f.hp*scale,maxHp:f.hp*scale,alive:true,chill:0,burn:0,weaken:0,reactCd:0,shield:kind===5?1:0,phase:0,ability:kind>=8?4.5:2,angle:0,...posAt(route,d)};
  this.enemies.push(e);this.event("spawn",{id:e.id,kind});return e;
 }
 pick(p,r,priority,kind,exclude=[]){
  let best=null,score=-Infinity;
  for(const e of this.enemies){
   if(!e.alive||exclude.includes(e.id)||dist(e,p)>r||(kind===1&&FOES[e.kind].fly))continue;
   const v=priority===1?e.hp:priority===2?-dist(e,p):e.d/ROUTES[e.route].at(-1).d;
   if(v>score){best=e;score=v;}
  }return best;
 }
 shoot(t,e,p,damage,kind){
  const from={x:p.x,y:p.y-(kind===-1?28:34+5*(t.level-1))},to={x:e.x,y:e.y-14};
  const travel=kind===1?.24:kind===0?.12:.09;
  this.projectiles.push({kind,t:{...t},target:e.id,damage,x:e.x,y:e.y,delay:travel});
  this.event("shot",{kind,from,to,travel,pad:t.pad});
 }
 react(name,e,amount){
  if(!e.alive)return;
  this.reactions++;this.charge=Math.min(100,this.charge+3);this.event("reaction",{name,x:e.x,y:e.y});
  this.damage(e,amount*(this.relics.includes(5)?1.35:1),true,true);
 }
 damage(e,amount,magic=false,breakShield=false){
  if(!e?.alive)return;
  let armor=FOES[e.kind].armor;
  if(e.kind!==5&&this.enemies.some(v=>v.alive&&v.kind===5&&dist(v,e)<74))armor=Math.min(.75,armor+.14);
  if(e.weaken>0)armor*=.38;
  let shield=e.shield>0?(breakShield?1:.43):1;
  if(breakShield&&e.shield>0){e.shield=Math.max(0,e.shield-1);if(e.shield===0)this.event("reaction",{name:"SHIELD BROKEN",x:e.x,y:e.y});}
  const hit=amount*(magic?1:1-armor)*shield*(e.weaken>0?1.12:1);
  e.hp-=hit;
  if(e.hp<=0){
   e.alive=false;this.kills++;
   const gain=Math.round(FOES[e.kind].gold*(this.relics.includes(6)?1.15:1)*(1-Math.min(.44,Math.max(0,this.wave-4)*.027)));
   this.gold+=gain;this.charge=Math.min(100,this.charge+(FOES[e.kind].boss?20:1.65)*(this.relics.includes(4)?1.25:1));
   this.event("death",{id:e.id,kind:e.kind,x:e.x,y:e.y,gold:gain});
   if(e.kind===9)this.event("bossDown",{x:e.x,y:e.y});
  }
 }
 impact(pr){
  let e=this.enemies.find(v=>v.id===pr.target&&v.alive);
  const k=pr.kind,t=pr.t,d=pr.damage,p=e||pr;
  if(k===1){
   const radius=(t.spec===1?88:65)*(this.relics.includes(1)?1.35:1);
   this.event("impact",{kind:k,x:p.x,y:p.y,radius});
   for(const v of this.enemies.slice()){
    if(!v.alive||FOES[v.kind].fly||dist(v,p)>radius)continue;
    let power=d*(v===e?1:.67);
    if(v.chill>0){this.react("SHATTER",v,power*.65*(this.relics.includes(2)?1.35:1));v.chill=0;}
    if(v.alive&&v.burn>0){
     this.react("IGNITION",v,power*.36);v.burn=0;
     for(const other of this.enemies.slice())if(other.alive&&other!==v&&dist(other,v)<52)this.damage(other,power*.27,true);
    }
    this.damage(v,power,t.spec===0,t.spec===0);
   }return;
  }
  if(!e)return;
  this.event("impact",{kind:k,x:e.x,y:e.y,radius:k===3?32:17});
  if(k===0){
   this.damage(e,d,t.spec===0,t.spec===0&&e.shield>0);
  }else if(k===2){
   const chilled=e.chill>0;
   if(e.burn>0&&e.reactCd<=0){e.weaken=3; e.reactCd=1.6; this.react("STEAM",e,d*.8);e.burn=0;
    for(const v of this.enemies)if(v.alive&&dist(v,e)<65)v.weaken=2.5;
   }
   if(e.alive){e.chill=t.spec===0?3.5:2.1;this.damage(e,d*(t.spec===1&&chilled?1.65:1),true);}
   if(t.spec===0)for(const v of this.enemies)if(v.alive&&dist(v,e)<55)v.chill=Math.max(v.chill,1.8);
  }else if(k===3){
   if(e.chill>0&&e.reactCd<=0){e.weaken=3;e.reactCd=1.6;this.react("STEAM",e,d*.8);e.chill=0;for(const v of this.enemies)if(v.alive&&dist(v,e)<65)v.weaken=2.5;}
   if(e.alive){e.burn=Math.max(e.burn,t.spec===1?4.5:3.4);this.damage(e,d*(e.kind===7?.52:1),true);}
   if(t.spec===0)for(const v of this.enemies)if(v.alive&&dist(v,e)<63)v.burn=Math.max(v.burn,2.8);
  }else if(k===4){
   let chain=[e],last=e;for(let i=0;i<(t.spec===0?5:3);i++){let next=this.pick(last,94,2,-1,chain.map(v=>v.id));if(!next)break;chain.push(next);this.event('chain',{from:{x:last.x,y:last.y-12},to:{x:next.x,y:next.y-12}});last=next;}
   for(const v of chain){if(v.chill>0){this.react('FROST STORM',v,d*(t.spec===1?.7:.35));}this.damage(v,d*(v===e?1:.64),true);}
  }else if(k===5){if(t.spec===0)e.weaken=3;this.damage(e,d*(t.spec===1?1.38:1),true,true);}
  else this.damage(e,d,true);
 }
 moveHero(x,y){if(!this.playable())return;this.hero.tx=clamp(x,35,1160);this.hero.ty=clamp(y,92,540);}
 castLightning(x,y){
  if(!this.playable()||this.lightning>0)return false;this.lightning=18*(this.relics.includes(4)?.7:1);
  const p={x,y};this.event("lightning",{x,y,radius:100});
  for(const e of this.enemies.slice())if(e.alive&&dist(e,p)<100){
   this.damage(e,86+this.wave*5,true,true);e.chill=Math.max(e.chill,1.3);
   for(const h of this.hazards)if(h.bossId===e.id){h.cancel=true;this.event("reaction",{name:"INTERRUPTED",x:e.x,y:e.y});}
  }
  return true;
 }
 castStorm(){
  if(!this.playable()||this.charge<99.99)return false;this.charge=0;
  this.event("storm",{});
  for(const e of this.enemies.slice())if(e.alive){this.event("bolt",{x:e.x,y:e.y});this.damage(e,110+this.wave*7,true,true);e.chill=Math.max(e.chill,2);}
  for(const h of this.hazards)h.cancel=true;
  return true;
 }
 boss(e,dt){
  if(e.kind===9&&e.phase<2&&e.hp/e.maxHp<[.68,.34][e.phase]){
   e.phase++;e.shield=2+this.mode*2;this.event("reaction",{name:"VOID ARMOR",x:e.x,y:e.y});
   for(let j=0;j<3;j++)this.spawn(j===1?4:7,e.route,Math.max(0,e.d-j*45));
  }else if(e.kind===8&&e.phase===0&&e.hp<e.maxHp*.52){
   e.phase=1;this.event("reaction",{name:"ENRAGED",x:e.x,y:e.y});
   for(let j=0;j<4;j++)this.spawn(6,e.route,Math.max(0,e.d-j*35));
  }
  e.ability-=dt;
  if(e.ability<=0){
   const options=this.towers.filter(t=>t&&dist(PADS[t.pad],e)<270).sort((a,b)=>towerStats(b,this.relics).damage/towerStats(b,this.relics).rate-towerStats(a,this.relics).damage/towerStats(a,this.relics).rate);
   if(options.length){
    const t=options[Math.floor(this.random()*Math.min(3,options.length))],p=PADS[t.pad];
    this.hazards.push({id:this.nextId++,bossId:e.id,x:p.x,y:p.y,radius:85+this.mode*7,delay:2.5,duration:2.5,cancel:false});
    this.event("hazard",{x:p.x,y:p.y});
   }
   e.ability=(e.kind===9?5.8:7)-this.mode*.55;
  }
 }
 step(dt){
  if(!this.playable())return;
  this.time+=dt;this.lightning=Math.max(0,this.lightning-dt);
  const h=this.hero,dd=dist(h,{x:h.tx,y:h.ty});if(dd>1){let f=Math.min(1,dt*260/dd);h.x+=(h.tx-h.x)*f;h.y+=(h.ty-h.y)*f;}
  if(this.state==="ready")return;
  this.spawnTimer-=dt;
  while(this.spawnTimer<=0&&this.queue.length){let item=this.queue.shift();this.spawn(item.kind,item.route);this.spawnTimer+=Math.max(.42,1.07-this.wave*.021)+(this.queue.length%12===0?1.4:0);}
  for(const e of this.enemies.slice()){
   if(!e.alive)continue;
   e.chill=Math.max(0,e.chill-dt);e.weaken=Math.max(0,e.weaken-dt);e.reactCd=Math.max(0,e.reactCd-dt);
   if(e.burn>0){e.burn-=dt;this.damage(e,dt*(10+this.wave*1.1)*(this.relics.includes(3)?1.45:1)*(e.kind===7?.40:1),true);}
   if(!e.alive)continue;
   if(e.kind===4){e.ability-=dt;if(e.ability<=0){e.ability=1.5;for(const v of this.enemies)if(v.alive&&v!==e&&dist(v,e)<95)v.hp=Math.min(v.maxHp,v.hp+v.maxHp*.055);}}
   if(FOES[e.kind].boss)this.boss(e,dt);
   let speed=FOES[e.kind].speed*([0,2,4,6].includes(e.kind)&&this.wave%5===0?1.15:1)*(1+Math.max(0,this.wave-4)*[.003,.014,.028][this.mode])*(e.chill>0?(this.relics.includes(2)?.37:.53):1)*(e.phase>0&&e.kind===8?1.18:1);
   e.d+=speed*dt;
   Object.assign(e,posAt(e.route,e.d));
   if(e.d>=ROUTES[e.route].at(-1).d){e.alive=false;this.lives=Math.max(0,this.lives-FOES[e.kind].leak);this.event("leak",{x:e.x,y:e.y,kind:e.kind});}
  }
  for(const z of this.hazards){
   if(z.cancel){z.delay=0;continue;}
   z.delay-=dt;if(z.delay<=0){
    for(const t of this.towers)if(t&&dist(PADS[t.pad],z)<z.radius)t.stun=Math.max(t.stun,2.7+this.mode*.9);
    this.event("impact",{kind:4,x:z.x,y:z.y,radius:z.radius});
   }
  }
  this.hazards=this.hazards.filter(z=>z.delay>0&&!z.cancel);
  for(const t of this.towers){
   if(!t)continue;t.stun=Math.max(0,t.stun-dt);t.cd-=dt;if(t.cd>0||t.stun>0)continue;
   const s=towerStats(t,this.relics),p=PADS[t.pad],e=this.pick(p,s.range,t.target,t.kind);
   if(!e)continue;t.cd=s.rate;this.shoot(t,e,p,s.damage,t.kind);
   if(t.kind===0&&t.spec===1){const extra=this.pick(p,s.range,0,0,[e.id]);if(extra)this.shoot(t,extra,p,s.damage*.75,0);}
  }
  h.cd-=dt;if(h.cd<=0){const e=this.pick(h,160,0,-1);if(e){h.cd=.78;this.shoot({level:1,spec:-1},e,h,16+this.wave*1.1,-1);}}
  for(const pr of this.projectiles){pr.delay-=dt;if(pr.delay<=0)this.impact(pr);}
  this.projectiles=this.projectiles.filter(pr=>pr.delay>0);this.enemies=this.enemies.filter(e=>e.alive);
  if(this.lives<=0){this.state="lost";this.event("end",{won:false});return;}
  if(this.queue.length===0&&this.enemies.length===0){
   this.projectiles=[];this.hazards=[];
   if(this.wave===MAX_WAVE){this.state="won";this.event("end",{won:true});return;}
   this.gold+=32+this.wave*3;this.charge=Math.min(100,this.charge+12);
   if(this.wave%4===0){this.state="relic";let pool=RELICS.map((_,i)=>i).filter(i=>i===7||!this.relics.includes(i));
    for(let i=pool.length-1;i>0;i--){let j=Math.floor(this.random()*(i+1));[pool[i],pool[j]]=[pool[j],pool[i]];}this.offers=pool.slice(0,3);
   }else this.state="ready";
   this.event("clear",{wave:this.wave});
  }
 }
 chooseRelic(id){
  if(this.state!=="relic"||!this.offers.includes(id))return false;
  if(id===7){this.lives=Math.min(20,this.lives+5);this.gold+=65;}else this.relics.push(id);
  this.offers=[];this.state="ready";this.event("relic",{id});return true;
 }
 snapshot(){return {version:2,seed:this.seed,mode:this.mode,gold:this.gold,lives:this.lives,wave:this.wave,kills:this.kills,reactions:this.reactions,relics:[...this.relics],charge:this.charge,towers:this.towers.map(t=>t?{kind:t.kind,level:t.level,spec:t.spec,spent:t.spent,target:t.target}:null)};}
 static restore(data,fn=()=>{}){
  if(!data||data.version!==2||!Array.isArray(data.towers))return null;
  const g=new GameModel(data.seed,data.mode,fn);
  for(const k of ["gold","lives","wave","kills","reactions","charge"])if(Number.isFinite(data[k]))g[k]=Math.max(0,data[k]);
  g.wave=clamp(Math.floor(g.wave),0,MAX_WAVE-1);g.lives=clamp(g.lives,1,20);g.charge=clamp(g.charge,0,100);
  g.relics=Array.isArray(data.relics)?data.relics.filter(i=>Number.isInteger(i)&&i>=0&&i<7):[];
  g.towers=data.towers.slice(0,PADS.length).map((t,pad)=>t&&TOWERS[t.kind]?{...t,pad,level:clamp(t.level,1,3),spec:clamp(t.spec,-1,1),cd:0,stun:0}:null);
  while(g.towers.length<PADS.length)g.towers.push(null);
  return g;
 }
}
