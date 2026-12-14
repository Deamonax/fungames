import {WIDTH,HEIGHT,ROUTES,PADS,seeded} from "../src/model.mjs";
const svg=(w,h,defs,body)=>'<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'"><defs>'+defs+'</defs>'+body+'</svg>';
const L=(id,a,b,x="0%",y="100%")=>'<linearGradient id="'+id+'" x1="0%" y1="0%" x2="'+x+'" y2="'+y+'"><stop stop-color="'+a+'"/><stop offset="1" stop-color="'+b+'"/></linearGradient>';
const R=(id,a,b)=>'<radialGradient id="'+id+'" cx=".35" cy=".25" r=".8"><stop stop-color="'+a+'"/><stop offset="1" stop-color="'+b+'"/></radialGradient>';
const path=(d,fill,stroke="none",width=1,extra="")=>'<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+width+'" stroke-linecap="round" stroke-linejoin="round" '+extra+'/>';
const ellipse=(x,y,rx,ry,fill,extra="")=>'<ellipse cx="'+x+'" cy="'+y+'" rx="'+rx+'" ry="'+ry+'" fill="'+fill+'" '+extra+'/>';
const rect=(x,y,w,h,fill,stroke="none",r=0)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+fill+'" stroke="'+stroke+'"/>';
const g=(x,y,s,body)=>'<g transform="translate('+x+' '+y+') scale('+s+')">'+body+'</g>';
const shade='<filter id="shadow" x="-35%" y="-30%" width="170%" height="180%"><feDropShadow dx="0" dy="4" stdDeviation="3" flood-color="#102925" flood-opacity=".58"/></filter>';
function map(){
 const rand=seeded(70031);
 const defs=L("land","#617d4d","#254d42")+L("sky","#345d65","#152e39")+L("cliff","#7a775c","#35433e")+L("road","#e1bd83","#a78b63")+L("river","#55a7a5","#22576b")+R("oak","#a3bd6e","#355d46")+R("pine","#82a96b","#285348")+R("rock","#aeb6a1","#4b625b")+L("stone","#cbd0af","#657e76")+L("roof","#6da0a0","#2c5261")+shade;
 let body=rect(0,0,WIDTH,HEIGHT,"url(#sky)");
 const land="M-25 46 Q100 23 203 48 T460 49 Q567 31 668 40 T920 45 Q1040 8 1225 45 L1230 568 Q1150 612 1000 594 T752 623 Q650 597 510 614 T250 594 Q88 637 -25 601 Z";
 body+=path(land,"url(#cliff)","#223d39",7,'transform="translate(0 28)"');
 body+=path(land,"url(#land)","#9a9d6d",3);
 // Discrete meadow patches and tapered grass strokes, avoiding the two roads.
 const close=(x,y,r)=>ROUTES.some(road=>road.some(p=>Math.hypot(p.x-x,p.y-y)<r))||PADS.some(p=>Math.hypot(p.x-x,p.y-y)<r+18);
 for(let i=0;i<330;i++){
  const x=rand()*1200,y=44+rand()*540;
  if(close(x,y,40))continue;
  const rx=7+rand()*42,ry=3+rand()*12;
  body+=ellipse(x.toFixed(1),y.toFixed(1),rx.toFixed(1),ry.toFixed(1),["#8b9f61","#527a54","#355d4b","#b1b178"][i%4],'opacity=".13"');
 }
 // River and banks. Its bridge shares the real route at x=680.
 const river="M668 -30 C615 90 748 120 683 224 C655 274 655 312 698 365 C765 440 640 504 692 710";
 body+=path(river,"none","#284c49",107,'opacity=".65"')+path(river,"none","#9a9f75",91)+path(river,"none","url(#river)",77)+path(river,"none","#bce3d0",58,'opacity=".09"');
 for(let i=0;i<65;i++){const y=rand()*690,x=675+Math.sin(y/75)*34;body+=path("M"+(x-12).toFixed(1)+" "+y.toFixed(1)+" q 12 -5 25 0","none","#c0e8d8",1.3,'opacity=".19"');}
 // Layered roads, with hand-placed chipped stones and wheel tracks.
 for(const route of [ROUTES[1],ROUTES[0]]){
  const d="M"+route.map(p=>p.x.toFixed(1)+" "+p.y.toFixed(1)).join(" L");
  body+=path(d,"none","#253e36",57,'opacity=".42" transform="translate(0 4)"');
  body+=path(d,"none","#6d7355",52)+path(d,"none","#9b946d",46)+path(d,"none","url(#road)",39);
  body+=path(d,"none","#f2d6a1",22,'opacity=".20"');
  for(let i=4;i<route.length-4;i+=2){
   const p=route[i],a=route[i-1],b=route[i+1],ang=Math.atan2(b.y-a.y,b.x-a.x)+Math.PI/2;
   let off=(rand()-.5)*29;
   body+=ellipse((p.x+Math.cos(ang)*off).toFixed(1),(p.y+Math.sin(ang)*off).toFixed(1),1.5+rand()*3,1+rand()*1.6,"#7f785f",'opacity=".29"');
  }
 }
 // The central bridge: timber deck, masonry piers, carved rail posts.
 let bridge='<g transform="translate(680 263) rotate(-23)">';
 bridge+=rect(-57,-30,114,64,"#48554c","#233c39",6)+rect(-53,-24,106,48,"#907750","#554b38",2);
 for(let i=-49;i<50;i+=9)bridge+=rect(i,-23,7,46,"#bca171","#6f6248",1);
 for(const side of [-1,1]){
  bridge+=path("M-58 "+side*27+" L58 "+side*27,"none","#d6c9a0",6);
  for(const x of [-55,-27,0,27,55])bridge+=rect(x-3,side*27-5,6,10,"#6e7468","#364c47",1);
 }
 body+=bridge+"</g>";
 function tree(x,y,s,pine){
  let a=ellipse(1,8,19,9,"#143c34",'opacity=".52"')+path("M-4 9 L-3 -18 L5 -18 L5 9 Z","#67543d","#324b39",1.6);
  if(pine){
   a+=path("M-22 -8 Q-9 -18 -3 -48 Q4 -25 21 -9 L12 -8 24 6 Q0 16 -24 6 Z","url(#pine)","#24473d",2);
   a+=path("M-19 -22 Q-7 -32 -3 -52 Q4 -34 17 -22 L12 -21 20 -11 Q0 -3 -20 -11 Z","url(#pine)","#315a46",1.3);
   a+=path("M-12 -32 Q-4 -46 -3 -59 Q3 -45 11 -32 Z","#94b57a","#426b54",1);
   a+=path("M-15 -11 Q-2 -4 13 -11 M-11 -25 Q-2 -20 9 -25","none","#9abd83",1.6,'opacity=".55"');
  }else{
   a+=path("M-25 -14 Q-34 -28 -20 -37 Q-18 -51 -3 -48 Q10 -57 21 -44 Q37 -41 34 -24 Q44 -12 30 -3 Q24 10 5 5 Q-12 13 -23 2 Z","url(#oak)","#315542",2);
   a+=path("M-22 -25 Q-10 -42 4 -36 Q13 -42 21 -34 M-16 -15 Q-8 -24 2 -19 M8 -30 Q20 -25 25 -15","none","#c0ce83",2.4,'opacity=".48"');
   a+=ellipse(-9,-32,7,4,"#c0ce83",'opacity=".22"')+ellipse(12,-10,8,4,"#294d3f",'opacity=".4"');
  }
  return g(x,y,s,a);
 }
 function rock(x,y,s){return g(x,y,s,ellipse(0,3,13,6,"#244c40",'opacity=".45"')+path("M-13 3 L-10 -9 -1 -15 12 -10 17 2 7 6 -8 7 Z","url(#rock)","#3a544b",1.3)+path("M-10 -9 L-1 -15 8 -11 1 -6 -9 -3 Z","#b5bea3","none")+path("M1 -6 L12 -10 17 2 7 6 Z","#667b70","none"));}
 // Carefully spaced scenery behind and around the build pads.
 const props=[];
 for(let i=0;i<220;i++){
  const x=rand()*1210-5,y=54+rand()*500;
  if(close(x,y,47)||Math.abs(x-680)<62||x>1100&&Math.abs(y-310)<150)continue;
  const edge=y<112||y>500||x<44||x>1140;
  if(i<110&&edge)props.push({x,y,type:"tree",s:.55+rand()*.65,pine:i%3===0});
  else if(i<158)props.push({x,y,type:"rock",s:.45+rand()*.7});
  else props.push({x,y,type:"grass",s:.6+rand()*.6});
 }
 // Dense deliberate forest borders; not on the road.
 for(let i=0;i<33;i++){const x=18+i*36,y=80+rand()*20;if(!close(x,y,52)&&Math.abs(x-680)>55)props.push({x,y,type:"tree",s:.8+rand()*.5,pine:i%2===0});}
 for(let i=0;i<37;i++){const x=10+i*33,y=530+rand()*22;if(!close(x,y,49)&&Math.abs(x-690)>55)props.push({x,y,type:"tree",s:.8+rand()*.48,pine:i%3!==0});}
 props.sort((a,b)=>a.y-b.y);
 for(const p of props){
  if(p.type==="tree")body+=tree(p.x,p.y,p.s,p.pine);
  else if(p.type==="rock")body+=rock(p.x,p.y,p.s);
  else body+=g(p.x,p.y,p.s,path("M-6 3 Q-8 -5 -12 -9 M-2 2 Q-2 -8 1 -13 M3 3 Q8 -5 12 -7","none","#b5bf81",2,'opacity=".55"')+ellipse(8,-7,2.1,2.1,"#e8c690",'opacity=".75"'));
 }
 // Ancient ruin and banners at each entrance.
 body+=g(35,282,.95,path("M-26 15 L-26 -34 -19 -44 -12 -44 -12 15 Z M12 15 L12 -44 19 -44 26 -34 26 15 Z","url(#stone)","#405e58",2)+path("M-30 -30 Q0 -63 30 -30 L25 -21 Q0 -51 -25 -21 Z","url(#stone)","#405e58",2)+path("M-13 -23 Q0 -44 13 -23","none","#c8b779",4));
 // Ruined chapel on an island of grass at the lower fork.
 body+=g(245,515,.78,ellipse(0,4,43,16,"#244b42",'opacity=".45"')+path("M-30 3 L-30 -34 -16 -34 -16 -44 -6 -44 -6 -30 16 -30 16 -15 30 -15 30 3 Z","url(#stone)","#425c55",2)+path("M-10 3 L-10 -14 Q0 -26 10 -14 L10 3 Z","#35534b")+path("M-27 -25 L-17 -25 M-25 -14 L-14 -14 M12 -22 L25 -22","none","#718a75",1.4));
 // Defensive gate, with layered slate roofs, golden banners and an arch.
 let castle=ellipse(0,26,72,23,"#213a36",'opacity=".6"');
 castle+=path("M-49 14 L-49 -29 -35 -33 -35 -49 -20 -49 -20 -32 20 -32 20 -49 35 -49 35 -33 49 -29 49 14 Z","url(#stone)","#385653",2.5);
 castle+=path("M-21 14 L-21 -10 Q0 -40 21 -10 L21 14 Z","#263c43","#8b9d88",3);
 castle+=path("M-15 13 L-15 -10 Q0 -31 15 -10 L15 13","none","#bca575",2);
 for(const x of [-46,46]){
  castle+=g(x,-15,1,path("M-20 27 L-18 -33 -23 -40 -23 -45 23 -45 23 -40 18 -33 20 27 Z","url(#stone)","#385653",2.4)+path("M-27 -44 L0 -87 27 -44 19 -39 -19 -39 Z","url(#roof)","#294c56",2)+path("M0 -87 L0 -104 M0 -102 L24 -96 0 -89 Z","#e4bf70","#6d6c51",1.5)+path("M-5 -12 L-5 -22 Q0 -27 5 -22 L5 -12 Z","#365153")+path("M-13 8 H13 M-13 17 H13","none","#829486",1.4));
 }
 body+=g(1165,292,1.05,castle);
 // Dark vignette at the top and bottom is baked in, keeping the battlefield readable.
 body+=rect(0,0,1200,38,"#183c3b",'none',0);
 return svg(WIDTH,HEIGHT,defs,body);
}
const towerDefs=L("stone","#d7cdb0","#778c80")+L("side","#8ea99a","#4b6964")+L("wood","#c79c63","#755b42")+L("roof","#8cad8a","#325d59")+L("iron","#91a3a6","#35464c")+L("gold","#f8d38c","#a67c44")+L("frost","#e5fcff","#449fcf")+L("fire","#fff5b4","#e95737")+L("violet","#dcbeff","#7962ad")+shade;
function plinth(){return ellipse(70,143,50,12,"#163b34",'opacity=".55"')+path("M27 126 Q70 114 113 126 L113 137 Q70 152 27 137 Z","url(#side)","#334f48",2.2)+ellipse(70,126,43,15,"url(#stone)",'stroke="#3c5953" stroke-width="2"')+ellipse(70,125,34,10,"#7d9781");}
function stoneBase(l){let s=path("M41 126 L43 65 96 65 100 126 Q70 143 41 126 Z","url(#stone)","#405b56",2.3)+path("M77 69 L96 65 100 126 78 132 Z","url(#side)","none");for(let y=78;y<124;y+=12)s+=path("M45 "+y+" Q70 "+(y+6)+" 98 "+y,"none","#657e75",1.6,'opacity=".75"');s+=path("M56 126 L56 105 Q65 94 74 105 L74 132 Z","#354c4c","#b4b99b",1.8);if(l>1)s+=path("M37 69 Q70 60 104 69 L103 76 Q70 85 38 76 Z","url(#gold)","#746849",1.5);return s;}
function tower(k,l,spec){
 let b=plinth();
 if(k===0){
  b+=path("M44 130 L45 69 95 69 98 130 74 137 Z","url(#wood)","#4d4a38",2.4)+path("M75 71 L95 69 98 130 74 137 Z","#786245");
  b+=path("M42 126 L45 71 M58 132 L60 70 M90 132 L88 71 M46 84 L91 123 M90 84 L46 123","none","#4c5546",5);
  b+=path("M32 65 L108 65 108 79 Q71 91 32 79 Z","url(#wood)","#4e523e",2.2)+path("M35 64 L40 42 100 42 105 64","url(#wood)","#4e523e",2);
  b+=path("M23 45 L70 10 117 45 105 56 70 30 35 56 Z","url(#roof)","#2f514e",2.8)+path("M70 10 L117 45 105 56 70 30 Z","#416b60");
  b+=path("M37 42 L69 20 101 43 M46 43 L70 27 94 44","none","#b0b88b",1.9);
  b+=ellipse(69,54,10,10,"#e4b98b",'stroke="#594c40" stroke-width="1.5"')+path("M56 68 Q69 49 82 68 L84 78 54 78 Z","#506f53","#3c4f43",1.5)+path("M87 49 Q112 67 86 82 M87 49 L91 65 86 82","none","#e4bb78",2.5)+path("M63 65 L107 65","none","#e9ce95",1.7);
  if(l>1)b+=path("M27 78 L27 70 40 70 40 79 M51 85 L51 74 63 74 63 85 M77 85 L77 74 89 74 89 84 M99 79 L99 70 112 70 112 79","none","#c7a77b",6);
  if(l===3)b+=path("M71 10 V0 L104 8 71 19 Z",spec===0?"#f1cb79":"#89cbb1","#526a57",1.5)+path("M28 103 L42 91 42 118 Z M112 103 L98 91 98 118 Z","url(#gold)","#675a40",1.6);
 }else if(k===1){
  b+=stoneBase(l)+path("M32 59 Q70 45 110 59 L113 79 Q70 96 29 79 Z","url(#stone)","#415c58",2.5);
  for(let x=34;x<108;x+=19)b+=rect(x,49,12,16,"url(#stone)","#50665f",2);
  b+=ellipse(72,58,27,12,"url(#iron)",'stroke="#3b4e52" stroke-width="2"');
  b+=path("M47 48 Q37 30 54 22 L100 43 112 59 100 72 56 62 Z","url(#iron)","#36494e",2.6)+ellipse(102,58,15,12,"url(#gold)",'stroke="#52615b" stroke-width="2"')+ellipse(106,58,8,6,"#243e45")+path("M58 25 L49 45 M78 34 L69 55","none","#d1b785",5);
  b+=ellipse(45,76,15,15,"url(#iron)",'stroke="#3e5554" stroke-width="2"')+ellipse(45,76,6,6,"#c0a376");
  if(l>1)b+=path("M32 93 L48 87 48 110 32 113 Z M107 93 L94 87 94 110 107 113 Z","url(#gold)","#6d6c4d",1.5);
  if(l===3){b+=path("M41 21 L48 8 91 17 95 34 Z","url(#iron)","#3b4d51",2)+ellipse(91,25,11,8,"url(#gold)") +ellipse(93,25,6,5,"#293a42");if(spec===1)b+=path("M35 110 H105","none","#d98964",6);}
 }else if(k===2){
  b+=stoneBase(l)+path("M30 74 L40 56 100 56 110 74 100 89 70 97 40 89 Z","url(#side)","#385a5b",2);
  b+=path("M29 79 L40 40 52 67 47 91 Z M111 79 L100 40 88 67 93 91 Z","url(#frost)","#4f8291",2);
  b+=path("M70 10 L91 41 80 75 70 88 55 74 48 41 Z","url(#frost)","#497b99",2.3)+path("M70 10 L70 88 48 41 Z","#d5faff",'none')+path("M70 10 L91 41 70 51 Z","#8bd9f4")+path("M70 51 L91 41 80 75 70 88 Z","#5699c1")+path("M48 41 L70 51 70 88 Z","#98ddec");
  b+=path("M70 23 L62 39 70 48 77 39 Z","#ffffff",'none',1,'opacity=".7"');
  if(l>1)b+=path("M27 120 L35 90 45 120 37 130 Z M113 120 L105 90 95 120 103 130 Z","url(#frost)","#538b9b",1.6);
  if(l===3)b+=ellipse(70,47,37,8,"none",'stroke="#c1f5ff" stroke-width="2" opacity=".8"')+path("M21 57 L31 28 40 56 32 69 Z M119 57 L109 28 100 56 108 69 Z","url(#frost)","#497f99",1.5)+(spec===1?path("M70 0 L78 19 70 29 62 19 Z","#fff2b0","#7abac6",1):"");
 }else{
  b+=stoneBase(l)+path("M36 58 L104 58 111 78 70 94 29 78 Z","url(#gold)","#6e5f4b",2);
  b+=path("M36 64 L40 41 53 53 54 32 69 51 86 32 87 53 100 41 104 64 Q70 91 36 64 Z","#805c47","#4d4b3b",2);
  b+=path("M48 62 C25 36 64 26 59 5 C83 16 77 29 91 40 C110 57 84 78 69 75 C54 76 41 69 48 62 Z","url(#fire)","#ba6548",2);
  b+=path("M57 64 Q47 48 68 39 Q68 27 75 23 Q72 42 84 51 Q93 69 69 71 Z","#ffed9d");
  b+=path("M44 86 L54 115 86 115 96 86 Z","#7e5747","#544c3e",1.9)+path("M54 97 Q70 111 86 97 L81 109 59 109 Z","#f5a46c","#ba6e4b",1.5);
  if(l>1)b+=path("M28 124 L28 91 44 79 44 124 Z M112 124 L112 91 96 79 96 124 Z","url(#gold)","#665d48",1.6);
  if(l===3)b+=path("M29 57 L18 27 43 46 43 22 59 46 M111 57 L122 27 97 46 97 22 81 46","url(#gold)","#855c46",2)+ellipse(70,25,7,7,spec===0?"#f9d078":"#ff8b67",'stroke="#ffefd1" stroke-width="2"');
 }
 return svg(140,160,towerDefs,'<g filter="url(#shadow)">'+b+'</g>');
}
const enemyDefs=L("skin","#b9d67d","#526c47")+L("fur","#c79d77","#76504c")+L("iron","#aeb9af","#52646b")+L("dark","#5f7771","#263d42")+L("violet","#d2a4ed","#725788")+L("red","#f5a06f","#8d494e")+L("gold","#ffdb91","#ad7b4e")+L("bone","#f2e4b6","#a49d83")+L("eye","#faffb8","#eeb855")+L("blue","#c1f4ef","#4c9dba")+shade;
function enemy(k){
 let b=ellipse(64,109,33,10,"#163c36",'opacity=".44"'),o="#35464a";
 if(k===0||k===4){
  b+=path("M42 96 L38 69 48 55 81 54 91 69 86 96 Z",k===4?"url(#violet)":"url(#skin)",o,2.8);
  b+=path("M48 94 L45 110 58 110 64 98 70 110 83 110 80 94 Z","url(#dark)",o,2);
  b+=path("M39 54 L24 34 48 38 Q64 23 82 38 L104 34 91 55 Q91 72 64 73 Q37 71 39 54 Z","url(#skin)",o,2.7);
  b+=path("M39 45 L28 39 45 58 M90 45 L99 39 83 58","none","#668753",2);
  b+=path("M48 53 L60 56 52 61 Z M80 53 L68 56 76 61 Z","#fff0a0",o,1.2)+path("M54 67 Q64 61 74 67","none","#314c42",2.5);
  b+=path("M41 76 L24 92 32 101 51 87 M87 76 L103 91 98 100 80 89","url(#skin)",o,2);
  if(k===4)b+=path("M31 43 Q64 4 97 43 L84 45 64 23 44 45 Z","url(#violet)",o,2.3)+path("M100 48 L100 111","none","#9a865b",5)+ellipse(100,40,9,10,"url(#violet)",'stroke="#e9c9ff" stroke-width="2"');
  else b+=path("M99 91 L109 75 114 76 112 96 103 103 Z","url(#iron)",o,2);
 }else if(k===1){
  b+=path("M29 73 Q42 49 72 59 L93 64 108 83 92 95 53 92 39 103 23 95 Z","url(#fur)",o,2.5)+path("M24 78 L11 48 30 60 44 62 29 79 Z","url(#fur)",o,2);
  b+=path("M75 64 L82 45 89 62 100 47 103 70 116 84 104 94 90 91 Z","url(#fur)",o,2.4)+path("M98 73 L107 76 101 80 Z","url(#eye)",o,1.4);
  b+=path("M36 91 L33 111 47 110 54 90 M79 90 L77 111 90 110 94 91","url(#dark)",o,2.5)+path("M106 87 L116 85 112 94 104 96 Z","url(#bone)",o,1);
 }else if(k===2||k===5||k===8){
  b+=path("M36 90 L34 57 48 43 83 42 97 59 96 92 77 105 55 105 Z","url(#iron)",o,3);
  b+=path("M40 89 L34 111 55 112 63 96 72 112 94 111 89 89 Z","url(#dark)",o,2.5);
  b+=path("M41 50 L40 34 50 21 79 21 91 34 91 50 77 65 53 65 Z","url(#iron)",o,2.7);
  b+=path("M45 31 L33 10 54 24 M84 24 L103 10 91 34","url(#bone)",o,2.2);
  b+=path("M49 42 L82 42 79 51 51 51 Z","#293e45",o,2)+ellipse(58,46,3,2.5,"#ffc872")+ellipse(73,46,3,2.5,"#ffc872");
  b+=path("M29 56 Q37 43 51 59 L45 79 22 79 Z M80 59 Q96 43 107 57 L112 79 89 80 Z","url(#iron)",o,2.7);
  b+=path("M44 70 L64 62 84 70 78 91 64 98 50 91 Z","url(#dark)",o,2.3)+path("M54 75 L64 69 74 75 70 85 64 90 58 85 Z","url(#gold)",o,1.4);
  if(k===5)b+=path("M16 68 L41 56 59 68 55 95 38 109 20 95 Z","url(#gold)",o,2.5)+path("M26 73 L39 66 49 73 47 90 38 100 28 91 Z","url(#dark)",o,1.8)+path("M38 71 V94 M28 81 H48","none","#d9be86",3);
  else b+=path("M105 78 L109 49 122 42 125 64 117 83 116 112 105 112 Z","url(#iron)",o,2.4);
  if(k===8)b+=path("M33 59 L12 31 40 43 40 23 58 42 M96 59 L117 31 90 43 90 23 73 42","url(#red)",o,2.3)+path("M49 51 L65 60 82 51 77 64 65 68 54 64 Z","url(#bone)",o,1.5)+ellipse(64,78,8,8,"#ef9b65",'stroke="#ffda91" stroke-width="2"');
 }else if(k===3){
  b+=path("M62 15 Q83 26 94 49 Q108 76 80 92 L64 107 50 92 Q23 77 33 49 Q45 22 62 15 Z","url(#blue)","#4e8096",2.7)+path("M64 24 Q77 50 68 75 L57 95 Q83 83 88 60 Q89 45 64 24 Z","#b7e9ef",'none',1,'opacity=".45"')+ellipse(64,57,23,19,"#477c9d",'opacity=".74"')+ellipse(55,56,5,7,"#f7f5c2")+ellipse(73,56,5,7,"#f7f5c2")+path("M43 72 Q24 83 19 64 M85 72 Q104 83 109 64","none","#9ce5df",4);
 }else if(k===6){
  b+=ellipse(63,80,31,23,"url(#fur)",'stroke="#3b4f48" stroke-width="2.5"');
  b+=path("M39 76 L19 62 6 76 M42 82 L13 84 8 101 M45 91 L26 101 23 115 M85 76 L108 62 122 76 M83 82 L114 84 120 101 M80 91 L102 102 105 115","none","#4c4a43",6);
  b+=ellipse(64,52,24,20,"url(#red)",'stroke="#3b4f48" stroke-width="2.4"')+path("M54 65 L46 79 58 74 M74 65 L82 79 70 74","url(#bone)",o,2)+ellipse(53,52,5,4,"#fff1a0")+ellipse(75,52,5,4,"#fff1a0");
 }else if(k===7){
  b+=path("M43 65 L12 39 20 74 7 94 46 83 M86 65 L116 39 108 74 121 94 83 83","url(#red)",o,2.6)+path("M42 94 L50 59 78 59 89 94 72 106 54 104 Z","url(#red)",o,2.8)+path("M46 48 L35 18 57 34 71 32 94 18 83 48 81 66 65 75 48 66 Z","url(#red)",o,2.4)+path("M49 47 L59 51 53 56 M81 47 L71 51 77 56","url(#eye)",o,1.3)+path("M58 72 L65 82 72 72 Z","url(#gold)",o,1.6)+path("M45 93 L40 111 56 112 64 99 72 112 89 111 85 93","url(#dark)",o,2);
 }else{
  b+=path("M21 92 L29 46 45 24 85 24 100 46 107 92 90 113 65 103 39 113 Z","url(#dark)",o,2.9);
  b+=path("M34 55 L6 24 15 68 1 88 39 78 M95 55 L122 24 113 68 127 88 90 78","url(#violet)",o,3);
  b+=path("M42 52 L29 9 50 22 65 7 81 22 101 9 87 52 82 72 65 85 47 72 Z","url(#bone)",o,2.8);
  b+=path("M48 43 L61 49 53 55 Z M83 43 L70 49 78 55 Z","#bce5ff","#675789",2)+path("M53 62 L65 71 78 62 72 78 58 78 Z","#374951",o,1.5);
  b+=path("M42 80 L65 72 87 80 79 101 65 111 51 101 Z","url(#violet)",o,2.7)+ellipse(65,92,8,10,"#d4c7ff",'stroke="#9ce6ff" stroke-width="2"')+path("M16 100 L17 46 M16 46 L7 25 16 9 27 25 17 46 Z","url(#violet)",o,2.6);
 }
 return svg(128,128,enemyDefs,'<g filter="url(#shadow)">'+b+'</g>');
}
function hero(){
 return svg(120,130,enemyDefs,ellipse(60,115,31,9,"#173e36",'opacity=".5"')+path("M33 112 L42 63 79 63 91 112 Q62 124 33 112 Z","url(#blue)","#365669",2.7)+path("M43 107 L48 77 72 77 80 107 Z","url(#violet)","#50657a",1.7)+path("M48 110 L45 122 58 122 60 113 65 122 78 122 76 110 Z","url(#dark)","#354a51",2.2)+ellipse(60,52,17,20,"#d9b48f",'stroke="#63564b" stroke-width="1.7"')+path("M31 45 Q49 34 63 8 L87 44 95 51 Q62 65 26 51 Z","url(#blue)","#35566c",2.3)+path("M43 48 L78 48","none","#dfc48d",4)+path("M51 58 L54 60 M69 58 L66 60","none","#3f4a45",2)+path("M42 71 L25 90 32 96 51 84 M78 70 L95 82 91 91 73 85","url(#blue)","#365669",2)+path("M98 109 L97 29","none","#d9bc82",5)+path("M97 5 L108 19 97 34 86 19 Z","url(#blue)","#d6f5f2",2)+path("M97 12 L97 27","none","#fff9d1",2));
}
function pad(){return svg(112,60,L("s","#b5b79a","#6f8b79"),ellipse(56,37,48,20,"#274f43",'opacity=".56"')+ellipse(56,31,47,19,"url(#s)",'stroke="#4f6b60" stroke-width="2.5"')+ellipse(56,29,37,13,"#687f6b",'stroke="#c4c6a5" stroke-width="2"')+path("M44 29 H68 M56 21 V37","none","#e1d3a1",3));}
export function generateAssets(){
 const a={"map.svg":map(),"pad.svg":pad(),"hero.svg":hero()};
 for(let k=0;k<4;k++)for(let l=1;l<=3;l++)for(const spec of l===3?[0,1]:[-1])a["tower-"+k+"-"+l+"-"+spec+".svg"]=tower(k,l,spec);
 for(let k=0;k<10;k++)a["enemy-"+k+".svg"]=enemy(k);
 return a;
}
