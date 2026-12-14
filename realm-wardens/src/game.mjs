import {GameModel,TOWERS,FOES,RELICS,PADS,WIDTH,HEIGHT,MAX_WAVE,WAVE_NAMES,wavePlan,towerStats,upCost,dist} from "./model.mjs";
const $=id=>document.getElementById(id);
const colors=[0xf7d18c,0xffa66b,0x9beaff,0xff7954,0xcab1ff,0x8be4c8];
const asset=(k,l=1,s=-1)=>"assets/tower-"+k+"-"+l+"-"+s+".svg";
const key=(t)=>"tower-"+t.kind+"-"+t.level+"-"+t.spec;
const store="realm-wardens-checkpoint-v2";
let scene=null,model=null,selected=-1,mode="",paused=false,speed=1,muted=false,menu=true,uiKey="",toastTimer=0;
let saved=readSave(),audio=null,lastSound=0;
function readSave(){try{return JSON.parse(localStorage.getItem(store)||"null");}catch{return null;}}
function save(){if(model?.state==="ready"){saved=model.snapshot();try{localStorage.setItem(store,JSON.stringify(saved));}catch{}}}
function clearSave(){saved=null;try{localStorage.removeItem(store);}catch{}}
function unlockSound(){try{if(!audio){let C=window.AudioContext||window.webkitAudioContext;if(C)audio=new C();}if(audio?.state==="suspended")audio.resume().catch(()=>{});}catch{}}
function sound(kind){if(muted||!audio||audio.state!=="running")return;const now=audio.currentTime;if(kind==="shot"&&now-lastSound<.09)return;lastSound=now;
 try{const osc=audio.createOscillator(),gain=audio.createGain();let t=.10;
  osc.type=kind==="shot"?"triangle":kind==="boom"?"sawtooth":"sine";let f={shot:360,boom:85,magic:690,build:520,win:780,click:460}[kind]||440;
  if(kind==="boom")t=.25;else if(kind==="build"||kind==="win")t=.25;
  osc.frequency.setValueAtTime(f,now);osc.frequency.exponentialRampToValueAtTime(Math.max(28,f*(kind==="magic"||kind==="build"||kind==="win"?1.5:.28)),now+t);
  gain.gain.setValueAtTime(.0001,now);gain.gain.exponentialRampToValueAtTime(kind==="boom"?.045:.025,now+.012);gain.gain.exponentialRampToValueAtTime(.0001,now+t);
  osc.connect(gain);gain.connect(audio.destination);osc.start(now);osc.stop(now+t+.01);
 }catch{}
}
function toast(text,ms=2300){$("toast").textContent=text;$("toast").classList.add("visible");clearTimeout(toastTimer);toastTimer=setTimeout(()=>$("toast").classList.remove("visible"),ms);}
function btn(label,fn,cls="",disabled=false){const b=document.createElement("button");b.type="button";b.className=cls;b.innerHTML=label;b.disabled=disabled;b.addEventListener("click",()=>{unlockSound();sound("click");fn();});return b;}
function modal(content){$("modal-card").innerHTML=content;$("modal").hidden=false;uiKey="";}
function hideModal(){$("modal").hidden=true;}
function showMenu(){menu=true;paused=false;mode="";$("hud").hidden=true;$("dock").hidden=true;$("boss").hidden=true;
 modal('<span class="crest">✦</span><div class="kicker">The Emerald Pass · Chapter I</div><h1>Realm Wardens</h1><p>Defend the gate, combine elemental towers and command the Storm Mage. Defeat the Hollow King in a 24-wave siege.</p><div id="continue-slot"></div><div class="modal-buttons" id="difficulty"></div><p style="font-size:11px;margin:12px 0 0">Tap a stone foundation to build · Tap a tower to upgrade · Cast spells during battle</p>');
 if(saved)$("continue-slot").append(btn("Continue saved battle",()=>begin(1,true),"primary continue"));
 ["Adventurer","Veteran","Nightmare"].forEach((n,i)=>$("difficulty").append(btn(n+"<small>"+["Learn the realm","Tactical challenge","Merciless siege"][i]+"</small>",()=>begin(i),"")));
}
function begin(difficulty,restore=false){
 if(!scene)return;scene.resetVisuals();menu=false;selected=-1;mode="";paused=false;speed=1;uiKey="";$("hud").hidden=false;$("dock").hidden=false;hideModal();
 model=restore?GameModel.restore(saved,handleEvent):null;
 if(!model)model=new GameModel(Date.now()>>>0,difficulty,handleEvent);
 scene.sync();save();refresh(true);toast("Build your first defenses, then start the wave.",3500);
}
function handleEvent(e){
 scene?.visualEvent(e);
 if(e.type==="build"){sound("build");save();}
 if(e.type==="sell"){sound("click");save();}
 if(e.type==="hazard")toast("Boss attack incoming! Strike the boss to interrupt.",2200);
 if(e.type==="wave"){toast("WAVE "+e.wave+" · "+WAVE_NAMES[e.wave-1],2700);sound("build");}
 if(e.type==="reaction"){if(["SHIELD BROKEN","INTERRUPTED","VOID ARMOR","ENRAGED"].includes(e.name))toast(e.name,1800);}
 if(e.type==="clear"){sound("win");if(model.state==="relic")showRelics();else{save();toast("Wave cleared · build or upgrade before the next assault.",2800);}refresh(true);}
 if(e.type==="relic"){hideModal();save();toast(RELICS[e.id].name+" acquired!");}
 if(e.type==="end"){clearSave();showEnd(e.won);}
}
function showRelics(){mode="";modal('<div class="kicker">Ancient reward · choose one</div><h2>A relic awakens</h2><p>Shape the rest of this battle with a powerful blessing.</p><div id="relic-grid" class="relic-grid"></div>');
 for(const i of model.offers){const r=RELICS[i];const k={ranger:0,cannon:1,frost:2,flame:3,storm:4,coin:0,heart:5}[r.icon];$("relic-grid").append(btn('<img src="'+asset(k,3,0)+'" alt=""><b>'+r.name+'</b><small>'+r.desc+'</small>',()=>{model.chooseRelic(i);refresh(true);},"relic-card"));}
}
function showEnd(won){mode="";$("boss").hidden=true;sound(won?"win":"boom");modal('<div class="kicker">The Emerald Pass</div><h1>'+(won?"Victory":"The gate has fallen")+'</h1><p>'+(won?"The Hollow King is defeated. Your wardens have held the realm.":"Your wardens fought bravely. Try a different tower combination or spend gold earlier.")+'</p><div class="summary"><div><strong>'+model.wave+'</strong><small>WAVE</small></div><div><strong>'+model.kills+'</strong><small>DEFEATED</small></div><div><strong>'+model.reactions+'</strong><small>REACTIONS</small></div></div><div id="end-buttons" class="modal-buttons"></div>');
 $("end-buttons").append(btn("Retry",()=>begin(model.mode),"primary"),btn("Change difficulty",showMenu),btn("View battlefield",()=>{hideModal();refresh(true);}));
}
function setMode(m){mode=mode===m?"":m;if(mode==="move")toast("Tap a destination for your mage.");if(mode==="lightning")toast("Tap enemies to unleash lightning.");refresh(true);}
function select(i){selected=i;mode="";refresh(true);}
function startWave(){if(!model||paused)return;save();if(model.startWave()){selected=-1;mode="";refresh(true);}}
function openPause(){if(!model?.playable()||menu)return;if(paused){paused=false;hideModal();refresh(true);return;}paused=true;mode="";modal('<div class="kicker">Battle suspended</div><h2>Paused</h2><p>Your defenses are safe while paused. Progress is saved at the beginning of each wave.</p><div id="pause-buttons" class="modal-buttons"></div>');
 $("pause-buttons").append(btn("Resume",()=>{paused=false;hideModal();refresh(true);},"primary"),btn("Restart",()=>begin(model.mode)),btn("Main menu",showMenu));refresh(true);}
function refresh(force=false){
 if(!model||menu)return;
 $("gold").textContent=model.gold;$("lives").textContent=model.lives;$("wave").textContent=model.wave+" / "+MAX_WAVE;$("progress").style.width=(model.wave/MAX_WAVE*100)+"%";
 $("speed").textContent=speed+"×";$("pause").textContent=paused?"▶":"Ⅱ";$("sound").textContent=muted?"×♫":"♫";
 const next=Math.min(MAX_WAVE,model.wave+1);
 $("start-wave").disabled=model.state!=="ready"||paused;
 $("start-wave").querySelector("b").textContent=model.state==="wave"?"WAVE "+model.wave:model.state==="won"?"VICTORY":model.state==="lost"?"DEFEAT":"START "+next;
 $("wave-next").textContent=model.state==="wave"?model.queue.length+model.enemies.length+" remaining":WAVE_NAMES[next-1];
 $("move").disabled=!model.playable()||paused;$("lightning").disabled=model.lightning>.01||!model.playable()||paused;$("lightning").querySelector("small").textContent=model.lightning>.01?Math.ceil(model.lightning)+"s":"Strike";
 $("storm").disabled=model.charge<99.99||!model.playable()||paused;$("storm").querySelector("small").textContent=model.charge<99.99?Math.floor(model.charge)+"%":"Storm";$("charge").style.width=model.charge+"%";
 $("move").classList.toggle("selected",mode==="move");$("lightning").classList.toggle("selected",mode==="lightning");
 const boss=model.enemies.find(e=>e.alive&&e.kind>=8);
 $("boss").hidden=!boss;if(boss){$("boss-name").textContent=FOES[boss.kind].name.toUpperCase();$("boss-phase").textContent=boss.shield?"SHIELDED":boss.phase?"ENRAGED":"";$("boss-hp").style.width=Math.max(0,boss.hp/boss.maxHp*100)+"%";}
 const t=model.towers[selected],afford=t?(t.level<3&&model.gold>=upCost(t)):TOWERS.map(v=>model.gold>=v.cost).join(","),fingerprint=[selected,t?.kind,t?.level,t?.spec,t?.target,afford,model.state,paused].join("|");
 if(!force&&uiKey===fingerprint)return;uiKey=fingerprint;
 const choices=$("choices");choices.replaceChildren();
 const can=model.playable()&&!paused;
 if(selected<0){
  $("selection-title").textContent=model.state==="ready"?"NEXT: "+WAVE_NAMES[next-1].toUpperCase():"SELECT A FOUNDATION OR TOWER";
  const kinds=[...new Set(wavePlan(next).map(x=>x.kind))].slice(0,5);
  const el=document.createElement("div");el.className="quiet";
  el.innerHTML=kinds.map(k=>'<img class="mini" src="assets/enemy-'+k+'.svg" alt="'+FOES[k].name+'" title="'+FOES[k].name+'">').join("")+'<span>Tap a stone pad to build. Build along the road, cover the bends and save gold for upgrades.</span>';
  choices.append(el);return;
 }
 if(!t){
  $("selection-title").textContent="BUILD A TOWER · "+(selected+1)+" / "+PADS.length;
  TOWERS.forEach((v,k)=>{let b=btn('<img src="'+asset(k)+'" alt=""><div><b>'+v.name+'</b><small>'+v.cost+' gold</small><small class="role">'+v.role+'</small></div>',()=>{if(model.build(selected,k)){refresh(true);}},"tower-card",!can||model.gold<v.cost);b.dataset.tower=String(k);b.style.setProperty("--accent",v.color);choices.append(b);});
 }else{
  const v=TOWERS[t.kind],s=towerStats(t,model.relics);
  $("selection-title").textContent=v.title.toUpperCase()+" · "+(t.level===3?v.paths[t.spec]:"LEVEL "+t.level)+" · "+Math.round(s.damage)+" DMG";
  if(t.level===1){const c=upCost(t);choices.append(btn("Upgrade to II<small>"+c+" gold</small>",()=>{model.upgrade(selected);refresh(true);},"tower-action",!can||model.gold<c));}
  else if(t.level===2){const c=upCost(t);v.paths.forEach((n,i)=>choices.append(btn(n+"<small>"+c+" gold · "+v.tips[i]+"</small>",()=>{model.upgrade(selected,i);refresh(true);},"tower-action",!can||model.gold<c)));}
  else{const el=document.createElement("div");el.className="quiet";el.textContent=v.tips[t.spec];choices.append(el);}
  choices.append(btn("Target<small>"+["First","Strong","Nearest"][t.target]+"</small>",()=>{model.target(selected);refresh(true);},"tower-action",!can));
  choices.append(btn("Sell<small>"+Math.floor(t.spent*.65)+" gold</small>",()=>{model.sell(selected);refresh(true);},"tower-action",!can));
  choices.append(btn("×",()=>select(-1),"tower-action"));
 }
}
class Wardens extends Phaser.Scene{
 constructor(){super("wardens");this.enemySprites=new Map();this.towerSprites=new Map();this.fx=[];this.labels=[];this.recoil=new Map();this.acc=0;this.ui=0;this.visualClock=0;}
 preload(){
  this.load.svg("land","assets/map.svg",{width:1200,height:680});this.load.svg("pad","assets/pad.svg",{width:112,height:60});this.load.svg("hero","assets/hero.svg",{width:120,height:130});
  for(let k=0;k<TOWERS.length;k++)for(let l=1;l<=3;l++)for(const sp of l===3?[0,1]:[-1])this.load.svg("tower-"+k+"-"+l+"-"+sp,asset(k,l,sp),{width:140,height:160});
  for(let k=0;k<10;k++)this.load.svg("enemy-"+k,"assets/enemy-"+k+".svg",{width:128,height:128});
  this.load.on("loaderror",file=>{$("boot-error").textContent="Could not load "+file.key+". Refresh the page.";});
 }
 create(){
  scene=this;this.add.image(0,0,"land").setOrigin(0).setDepth(-20);
  this.padSprites=PADS.map(p=>this.add.image(p.x,p.y,"pad").setDisplaySize(60,32).setDepth(-10));
  this.range=this.add.graphics().setDepth(-8);this.statusGraphics=this.add.graphics().setDepth(2000);this.fxGraphics=this.add.graphics().setDepth(2001);
  this.heroSprite=this.add.image(300,290,"hero").setDisplaySize(67,73).setOrigin(.5,.90).setDepth(380).setVisible(false);
  this.zoomed=false;this.dragStart=null;
  this.input.on("pointerdown",p=>{this.dragStart={x:p.x,y:p.y,sx:this.cameras.main.scrollX,sy:this.cameras.main.scrollY};});
  this.input.on("pointermove",p=>{if(!this.zoomed||!p.isDown||!this.dragStart)return;const d=this.dragStart,c=this.cameras.main;c.scrollX=d.sx-(p.x-d.x)/c.zoom;c.scrollY=d.sy-(p.y-d.y)/c.zoom;});
  this.input.on("pointerup",p=>{if(!this.dragStart)return;const d=this.dragStart;this.dragStart=null;if(Math.hypot(p.x-d.x,p.y-d.y)>12)return;const q=this.cameras.main.getWorldPoint(p.x,p.y);this.tap(q.x,q.y);});
  const zoomButton=document.createElement("button");zoomButton.id="zoom";zoomButton.textContent="＋";zoomButton.title="Zoom battlefield; drag to pan";zoomButton.setAttribute("aria-label","Zoom battlefield");$("speed").parentElement.insertBefore(zoomButton,$("speed"));
  zoomButton.onclick=()=>{this.zoomed=!this.zoomed;const c=this.cameras.main;c.setBounds(0,0,WIDTH,HEIGHT);c.setZoom(this.zoomed?1.45:1);c.centerOn(selected>=0?PADS[selected].x:WIDTH/2,selected>=0?PADS[selected].y:HEIGHT/2);if(!this.zoomed)c.setScroll(0,0);zoomButton.textContent=this.zoomed?"−":"＋";if(this.zoomed)toast("Drag the battlefield to explore. Tap − for the full map.");};
  $("boot").hidden=true;showMenu();window.__realmReady=true;
 }
 tap(x,y){
  unlockSound();if(menu||paused||!model?.playable())return;
  if(mode==="move"){model.moveHero(x,y);mode="";refresh(true);return;}
  if(mode==="lightning"){model.castLightning(x,y);mode="";refresh(true);return;}
  let near=-1,best=40;
  PADS.forEach((p,i)=>{
   const d=Math.min(Math.hypot(p.x-x,p.y-y),model.towers[i]?Math.hypot(p.x-x,p.y-31-y):Infinity);
   if(d<best){best=d;near=i;}
  });
  select(near);
 }
 resetVisuals(){
  for(const s of this.enemySprites.values())s.destroy();for(const s of this.towerSprites.values())s.destroy();
  this.enemySprites.clear();this.towerSprites.clear();this.recoil.clear();this.fx=[];for(const l of this.labels){this.tweens.killTweensOf(l);l.destroy();}this.labels=[];this.fxGraphics?.clear();this.statusGraphics?.clear();this.range?.clear();this.acc=0;if(this.zoomed){this.zoomed=false;this.cameras.main.setZoom(1).setScroll(0,0);if($("zoom"))$("zoom").textContent="＋";}
 }
 update(_,delta){
  if(!model||menu)return;
  const dt=Math.min(.09,delta/1000);this.visualClock+=dt;
  if(!paused&&model.playable()){
   this.acc+=dt*speed;
   while(this.acc>=1/60){model.step(1/60);this.acc-=1/60;}
  }
  this.sync();this.drawEffects(paused?0:dt);
  this.ui+=dt;if(this.ui>.09){this.ui=0;refresh();}
 }
 sync(){
  if(!model)return;
  for(let i=0;i<PADS.length;i++){
   const t=model.towers[i],p=PADS[i];let s=this.towerSprites.get(i);
   if(!t){if(s){s.destroy();this.towerSprites.delete(i);}this.padSprites[i].setAlpha(i===selected?1:.86);continue;}
   const k=key(t);
   if(!s||s.texture.key!==k){
    if(s)s.destroy();
    s=this.add.image(p.x,p.y,k).setOrigin(.5,.88).setDisplaySize(77+4*(t.level-1),88+4*(t.level-1)).setDepth(p.y);
    this.towerSprites.set(i,s);
   }
   s.setTint(t.stun>0?0xaf8b9b:0xffffff);
   const kick=this.recoil.get(i)||-100,age=this.visualClock-kick;
   s.setAngle(age>=0&&age<.20?Math.sin(age/.20*Math.PI)*(t.kind===1?-5:t.kind===0?-2:1.8):0);
   this.padSprites[i].setAlpha(.65);
  }
  const living=new Set();
  for(const e of model.enemies){
   if(!e.alive)continue;living.add(e.id);let s=this.enemySprites.get(e.id),size=FOES[e.kind].size;
   if(!s){s=this.add.image(e.x,e.y,"enemy-"+e.kind).setDisplaySize(size*1.12,size*1.12).setOrigin(.5,.87);this.enemySprites.set(e.id,s);}
   const bob=Math.sin(this.visualClock*(e.kind===3?5:12)+e.id*.85)*(e.kind===3?4:1.9);
   s.setPosition(e.x,e.y+bob-(FOES[e.kind].fly?10:0)).setDepth(e.y+.1);
   s.setFlipX(Math.cos(e.angle)<-.1);
   s.setAngle(e.kind>=8?0:Math.sin(this.visualClock*9+e.id)*3);
   s.setTint(e.chill>0?0xa9d9ff:e.burn>0?0xffbe87:0xffffff);
  }
  for(const [id,s] of this.enemySprites)if(!living.has(id)){s.destroy();this.enemySprites.delete(id);}
  const h=model.hero;this.heroSprite.setVisible(true).setPosition(h.x,h.y+Math.sin(this.visualClock*8)*1.4).setDepth(h.y+.2);
  this.range.clear();
  if(selected>=0){const p=PADS[selected],t=model.towers[selected],r=t?towerStats(t,model.relics).range:38;
   this.range.fillStyle(0xffe6a3,t?.kind===2?.065:.045).fillCircle(p.x,p.y,r);this.range.lineStyle(2,0xf6d88c,.8).strokeCircle(p.x,p.y,r);this.range.lineStyle(3,0xffe5a5,1).strokeEllipse(p.x,p.y,65,35);
  }
  this.statusGraphics.clear();
  for(const e of model.enemies){if(!e.alive||e.x<0||e.x>WIDTH)continue;let size=FOES[e.kind].size,bw=e.kind>=8?70:Math.min(32,size*.72),y=e.y-size*.89-5;
   if(e.hp<e.maxHp||e.kind>=8){this.statusGraphics.fillStyle(0x20332c,.88).fillRoundedRect(e.x-bw/2,y,bw,5,2);this.statusGraphics.fillStyle(e.hp/e.maxHp<.3?0xf08c70:0x9cd48b,1).fillRoundedRect(e.x-bw/2+1,y+1,Math.max(1,(bw-2)*e.hp/e.maxHp),3,1);}
   if(e.shield>0){this.statusGraphics.lineStyle(2,0xc1b3f5,.75).strokeEllipse(e.x,e.y-size*.35,size*.95,size*.95);}
   if(e.burn>0){this.statusGraphics.fillStyle(0xffb05b,.8).fillTriangle(e.x-7,e.y-5,e.x,e.y-21,e.x+6,e.y-5);}
  }
  for(const z of model.hazards){this.statusGraphics.fillStyle(0xed715e,.16).fillCircle(z.x,z.y,z.radius);this.statusGraphics.lineStyle(3,0xff9f7d,.95).strokeCircle(z.x,z.y,z.radius);this.statusGraphics.fillStyle(0xff9979,.28).fillCircle(z.x,z.y,z.radius*(1-z.delay/z.duration));}
  if(mode==="move"){this.range.lineStyle(2,0xabead6,.8).strokeCircle(h.x,h.y,160);}
 }
 visualEvent(e){
  if(!this.fxGraphics)return;
  if(e.type==="chain"){this.fx.push({...e,type:"shot",kind:4,life:.17,duration:.17,travel:.17});}
  if(e.type==="shot"){if(Number.isInteger(e.pad))this.recoil.set(e.pad,this.visualClock);this.fx.push({...e,life:e.travel,duration:e.travel});sound(e.kind===1?"boom":e.kind===-1||e.kind===2?"magic":"shot");}
  if(e.type==="impact"){this.fx.push({...e,life:.30,duration:.30});}
  if(e.type==="reaction"){this.fx.push({type:"impact",kind:e.name==="SHATTER"?2:3,x:e.x,y:e.y,radius:55,life:.46,duration:.46});this.floatText(e.name,e.x,e.y-28,e.name==="SHATTER"?"#c9f5ff":"#ffdc9b",18);sound("magic");}
  if(e.type==="death"){this.fx.push({type:"death",x:e.x,y:e.y,kind:e.kind,life:.38,duration:.38});if(e.kind>=8||e.id%3===0)this.floatText("+"+e.gold,e.x,e.y-15,"#f7d58b",14);}
  if(e.type==="build"){const p=PADS[e.pad];this.fx.push({type:"impact",kind:4,x:p.x,y:p.y,radius:52,life:.38,duration:.38});}
  if(e.type==="lightning"||e.type==="bolt"){this.fx.push({...e,type:"bolt",life:.35,duration:.35});if(e.type==="lightning"){this.cameras.main.shake(100,.0025);sound("magic");}}
  if(e.type==="storm"){this.cameras.main.flash(250,170,219,238,false);sound("magic");}
  if(e.type==="leak"){this.cameras.main.shake(120,.002);toast("The gate takes damage!");}
  if(e.type==="bossDown"){this.cameras.main.shake(320,.004);this.floatText("KING DEFEATED",e.x,e.y-35,"#ffe5a7",24);}
  if(this.fx.length>180)this.fx.splice(0,this.fx.length-180);
 }
 floatText(text,x,y,color,size){if(this.labels.length>=28)return;const l=this.add.text(x,y,text,{fontFamily:"Georgia",fontSize:size+"px",fontStyle:"bold",color,stroke:"#20382f",strokeThickness:4}).setOrigin(.5).setDepth(2100);this.labels.push(l);this.tweens.add({targets:l,y:y-30,alpha:0,duration:950,ease:"Cubic.out",onComplete:()=>{this.labels=this.labels.filter(v=>v!==l);l.destroy();}});}
 drawEffects(dt){
  const g=this.fxGraphics;g.clear();
  for(const f of this.fx){
   f.life-=dt;const t=1-Math.max(0,f.life/f.duration),alpha=Math.max(0,1-t);
   if(f.type==="shot"){
    const x=Phaser.Math.Linear(f.from.x,f.to.x,t),y=Phaser.Math.Linear(f.from.y,f.to.y,t)-(f.kind===1?Math.sin(t*Math.PI)*56:0),c=f.kind===-1?0xc1f5ff:colors[f.kind];
    if(f.kind===0){g.lineStyle(3,c,.95).lineBetween(x,y,x-(f.to.x-f.from.x)*.09,y-(f.to.y-f.from.y)*.09);g.fillStyle(0xffffd6,1).fillCircle(x,y,2);}
    else if(f.kind===1){g.fillStyle(0x293d41,1).fillCircle(x,y,7);g.fillStyle(0xffce88,.7).fillCircle(x-2,y-2,3);}
    else{g.lineStyle(f.kind===3?6:3,c,.65).lineBetween(x,y,Phaser.Math.Linear(f.from.x,f.to.x,Math.max(0,t-.18)),Phaser.Math.Linear(f.from.y,f.to.y,Math.max(0,t-.18)));g.fillStyle(c,1).fillCircle(x,y,f.kind===3?5:4);}
   }else if(f.type==="impact"||f.type==="death"){
    const radius=f.radius||24,c=f.type==="death"?0xe6cc8b:colors[f.kind]||0xd5eab0,r=radius*(.18+.82*t);
    if(f.kind===1&&f.type==="impact"){g.fillStyle(0x302f2a,alpha*.24).fillEllipse(f.x,f.y,r*1.9,r*1.18);g.fillStyle(0xffe6af,alpha*.7).fillCircle(f.x,f.y,r*.40);}
    if(f.kind===2&&f.type==="impact"){for(let j=0;j<6;j++){const a=j*Math.PI/3+f.x*.01,xx=f.x+Math.cos(a)*r*.75,yy=f.y+Math.sin(a)*r*.75;g.fillStyle(0xc5f4ff,alpha*.85).fillTriangle(xx-3,yy+3,xx+4,yy+2,xx,yy-9);}}
    if(f.kind===3&&f.type==="impact"){g.fillStyle(0xffe6a3,alpha*.55).fillCircle(f.x,f.y,r*.37);g.fillStyle(0xfa754d,alpha*.30).fillCircle(f.x,f.y,r*.78);}
    g.fillStyle(c,alpha*.19).fillCircle(f.x,f.y,r);g.lineStyle(f.kind===1?4:2,c,alpha*.85).strokeCircle(f.x,f.y,r);
    for(let i=0;i<8;i++){const a=i*Math.PI/4+f.x*.01;const d=r*(.45+.32*(i%3));g.fillStyle(c,alpha).fillCircle(f.x+Math.cos(a)*d,f.y+Math.sin(a)*d-10*t,Math.max(1,3*alpha));}
   }else if(f.type==="bolt"){
    g.lineStyle(7,0x79d4fa,alpha*.45);let px=f.x-8,py=f.y-140;
    for(let j=1;j<=6;j++){let nx=f.x+(j===6?0:Math.sin(j*8.6+f.x)*14),ny=f.y-140+j*140/6;g.lineBetween(px,py,nx,ny);px=nx;py=ny;}
    g.lineStyle(2,0xf1ffff,alpha).lineBetween(f.x,f.y-125,f.x,f.y);g.fillStyle(0xc5efff,alpha*.15).fillCircle(f.x,f.y,(f.radius||45)*(.2+t*.8));
   }
  }this.fx=this.fx.filter(f=>f.life>0);
 }
}
$("start-wave").addEventListener("click",()=>{unlockSound();startWave();});
$("speed").addEventListener("click",()=>{speed=speed===1?2:speed===2?3:1;refresh(true);});
$("pause").addEventListener("click",openPause);
$("sound").addEventListener("click",()=>{unlockSound();muted=!muted;refresh(true);});
$("move").addEventListener("click",()=>setMode("move"));
$("lightning").addEventListener("click",()=>setMode("lightning"));
$("storm").addEventListener("click",()=>{unlockSound();if(model?.castStorm())refresh(true);});
$("dismiss-hint").addEventListener("click",()=>{$("portrait-hint").style.display="none";});
document.addEventListener("keydown",e=>{if(e.code==="Escape"&&!menu)openPause();if(e.code==="Space"&&!menu){e.preventDefault();startWave();}});
document.addEventListener("visibilitychange",()=>{if(document.hidden&&model?.state==="wave"&&!paused&&!menu)openPause();});
const config={type:Phaser.CANVAS,parent:"board",width:WIDTH,height:HEIGHT,backgroundColor:"#24443d",render:{antialias:true,pixelArt:false},scale:{mode:Phaser.Scale.FIT,autoCenter:Phaser.Scale.CENTER_BOTH},input:{touch:{capture:true}},scene:[Wardens],fps:{target:60,forceSetTimeOut:false},audio:{noAudio:true},banner:false};
window.__realmGame=new Phaser.Game(config);
// Read-only test inspection is intentionally limited to the browser automation environment.
if(new URLSearchParams(location.search).has("qa"))window.__realmQA={get state(){return model?{wave:model.wave,state:model.state,gold:model.gold,lives:model.lives,towers:model.towers.map(t=>t&&{kind:t.kind,level:t.level,spec:t.spec}),kills:model.kills,reactions:model.reactions}:null;},get pads(){return PADS;},get width(){return WIDTH;},get height(){return HEIGHT;}};
