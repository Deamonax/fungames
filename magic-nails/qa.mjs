import {chromium,webkit} from "../realm-wardens/node_modules/playwright/index.mjs";
import {createServer} from "node:http";
import {readFile,mkdir} from "node:fs/promises";
import {fileURLToPath} from "node:url";
import assert from "node:assert/strict";
const html=await readFile(new URL("./index.html",import.meta.url));
const server=createServer((req,res)=>{if(req.url==="/favicon.ico"){res.writeHead(204);res.end();return;}res.writeHead(200,{"Content-Type":"text/html; charset=utf-8"});res.end(html)});
await new Promise(r=>server.listen(0,"127.0.0.1",r));
const url="http://127.0.0.1:"+server.address().port;
const out=fileURLToPath(new URL("./preview/",import.meta.url));await mkdir(out,{recursive:true});
async function run(engine,name,options){
 const browser=await engine.launch({headless:true});const context=await browser.newContext(options);const page=await context.newPage();let errors=[];page.on("pageerror",e=>errors.push(String(e)));
 try{
 await page.goto(url);await page.waitForFunction(()=>window.MagicNails);
 const results=await page.evaluate(()=>{
 let count=0;for(const [topic] of MagicNails.TOPICS.slice(1))for(let l=0;l<3;l++)for(let i=0;i<100;i++){
 const q=MagicNails.makeQuestion(topic,l);if(typeof q.answer==="number"&&!Number.isFinite(q.answer))throw Error("Nonfinite answer "+topic);
 if(!MagicNails.checkAnswer(String(q.answer),q.answer))throw Error("Answer rejected "+topic+" "+q.answer);
 if(q.options&&!q.options.some(a=>MagicNails.checkAnswer(a,q.answer)))throw Error("Missing correct option "+topic);
 if(MagicNails.checkAnswer("",q.answer))throw Error("Empty answer");
 count++;
 }
 return {count,polishes:MagicNails.POLISH.length,decor:MagicNails.DECOR.length};
 });assert.equal(results.count,4800);assert.equal(results.polishes,42);assert.equal(results.decor,112);
 await page.locator('[data-tab="math"]').click();await page.locator('[data-topic="table"]').click();
 for(let i=0;i<5;i++){
 const q=await page.evaluate(()=>MagicNails.session.q);await page.locator("#answer").fill(String(q.answer));await page.locator("#answerForm button").click();await page.locator("#next").click();
 }
 assert.equal(await page.evaluate(()=>MagicNails.state.coins),210);
 await page.locator('[data-tab="shop"]').click();await page.locator('[data-buy="p7"]').click();assert.ok(await page.evaluate(()=>MagicNails.state.owned.includes("p7")));
 await page.locator('[data-tab="studio"]').click();await page.locator('[data-tool="fill"]').click();await page.locator('[data-polish="p7"]').click();
 const can=page.locator("#canvas");
 async function tap(x,y){await can.scrollIntoViewIfNeeded();const b=await can.boundingBox(),px=b.x+x/700*b.width,py=b.y+y/490*b.height;if(options.hasTouch)await page.touchscreen.tap(px,py);else await page.mouse.click(px,py);}
 await page.waitForFunction(()=>MagicNails.photoReady);await page.screenshot({path:out+name+"-hand.png",fullPage:true});
 await tap(223,230);assert.equal(await page.evaluate(()=>MagicNails.view),"detail");
 await tap(335,170);assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].base),"p7");
 await page.locator('[data-tool="paint"]').click();await page.locator('[data-polish="p0"]').click();await tap(330,185);assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].strokes.length),1);
 await page.locator('[data-tool="decor"]').click();await page.locator('[data-decor="d2"]').click();await tap(330,210);
 assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].stickers.length),1);
 await page.locator("#undo").click();assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].stickers.length),0);await page.locator("#redo").click();assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].stickers.length),1);
 await page.locator('[data-nail="9"]').click();await page.locator('[data-tool="fill"]').click();await tap(335,175);assert.equal(await page.evaluate(()=>MagicNails.state.nails[9].base),"p0");
 await page.locator('[data-nail="0"]').click();await page.locator('[data-tool="decor"]').click();await page.waitForFunction(()=>MagicNails.photoReady);await page.screenshot({path:out+name+"-studio.png",fullPage:true});
 await page.locator("#view").click();await page.screenshot({path:out+name+"-painted-hand.png",fullPage:true});
 await page.locator("#saveDesign").click();await page.locator("#modalInput").fill("Test manicure");await page.locator("#okModal").click();
 await page.reload();assert.equal(await page.evaluate(()=>MagicNails.state.gallery.length),1);assert.equal(await page.evaluate(()=>MagicNails.state.nails[9].base),"p0");
 await page.locator('[data-tab="gallery"]').click();await page.locator('[data-open="0"]').click();assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].stickers.length),1);
 // Verify old collection data, finite bottles, empty-bottle blocking, and math replenishment.
 assert.equal(await page.evaluate(()=>MagicNails.stock("p7")),7);
 assert.equal(await page.evaluate(()=>MagicNails.stock("p0")),10);
 await page.locator('[data-nail="0"]').click();await page.locator('[data-tool="fill"]').click();await page.locator('[data-polish="p1"]').click();
 const geometry=await page.evaluate(()=>{let n=MagicNails.state.nails[0];return {shape:n.shape,finish:n.finish,stickers:JSON.stringify(n.stickers)}});
 await tap(335,170);assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].base),"p1");
 assert.deepEqual(await page.evaluate(()=>{let n=MagicNails.state.nails[0];return {shape:n.shape,finish:n.finish,stickers:JSON.stringify(n.stickers)}}),geometry);
 await page.locator('[data-tool="paint"]').click();await page.locator('[data-polish="p0"]').click();
 await page.evaluate(()=>{MagicNails.state.polishStock.p0=1});
 let old=await page.evaluate(()=>MagicNails.state.nails[0].strokes.length);await tap(330,185);
 assert.equal(await page.evaluate(()=>MagicNails.stock("p0")),0);
 assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].strokes.length),old+1);
 await tap(330,185);assert.equal(await page.evaluate(()=>MagicNails.state.nails[0].strokes.length),old+1);
 await page.screenshot({path:out+name+"-empty-bottle.png",fullPage:true});
 await page.locator("#refillMath").click();await page.locator('[data-topic="table"]').click();
 const rq=await page.evaluate(()=>MagicNails.session.q);const balance=await page.evaluate(()=>MagicNails.state.coins);
 await page.locator("#answer").fill(String(rq.answer+1));await page.locator("#answerForm button").click();
 assert.equal(await page.evaluate(()=>MagicNails.stock("p0")),0);
 await page.locator("#answer").fill(String(rq.answer));await page.locator("#answerForm button").click();
 assert.equal(await page.evaluate(()=>MagicNails.stock("p0")),2);assert.equal(await page.evaluate(()=>MagicNails.state.coins),balance+10);
 await page.reload();assert.equal(await page.evaluate(()=>MagicNails.stock("p0")),2);
 await page.locator('[data-tab="studio"]').click();await page.waitForFunction(()=>MagicNails.photoReady);await page.screenshot({path:out+name+"-v3.png",fullPage:true});
 // New hand models really have distinct geometries, rather than a tint of one image.
 await page.locator('[data-tool="style"]').click();
 const geometrySet=await page.evaluate(()=>MagicNails.MODELS.map(m=>JSON.stringify(m.fingers)));
 assert.equal(new Set(geometrySet).size,3);
 await page.locator('[data-model="1"]').click();assert.equal(await page.evaluate(()=>MagicNails.state.handModel),1);
 await page.locator('[data-model="2"]').click();assert.equal(await page.evaluate(()=>MagicNails.state.handModel),2);
 await page.screenshot({path:out+name+"-models.png",fullPage:true});
 // Existing companion purchase is restored and visible after reloading.
 await page.evaluate(()=>{let s=MagicNails.state;s.furniture.push("cat");s.pet="Pip";localStorage.setItem("magic-nails-v1",JSON.stringify(s))});
 await page.reload();await page.locator("#petFriend").click();assert.match(await page.locator("#petMood").innerText(),/Prrr/);
 await page.screenshot({path:out+name+"-salon-pip.png",fullPage:true});
 // The test code awards coins exclusively in the test profile.
 const normal=await page.evaluate(()=>MagicNails.state.coins);
 assert.equal(await page.locator("#testModeButton").count(),0);
 await page.goto(url+"/?test=1");await page.waitForFunction(()=>window.MagicNails?.testMode);
 await page.locator("#testModeButton").click();await page.locator("#modalInput").fill("WRONG");await page.locator("#okModal").click();
 assert.equal(await page.evaluate(()=>MagicNails.state.coins),normal);
 await page.locator("#testModeButton").click();await page.locator("#modalInput").fill("MAGIC5000");await page.locator("#okModal").click();
 assert.equal(await page.evaluate(()=>MagicNails.state.coins),normal+5000);
 await page.reload();assert.equal(await page.evaluate(()=>MagicNails.state.coins),normal+5000);
 await page.goto(url);await page.waitForFunction(()=>window.MagicNails&&!MagicNails.testMode);assert.equal(await page.evaluate(()=>MagicNails.state.coins),normal);
 await page.locator('[data-tab="math"]').click();await page.locator('[data-topic="fraction"]').click();await page.screenshot({path:out+name+"-math.png",fullPage:true});assert.deepEqual(errors,[]);
 console.log("MAGIC_NAILS_QA_OK",name,JSON.stringify(results));
 }finally{await browser.close()}
}
try{await run(chromium,"desktop",{viewport:{width:1366,height:900}});await run(webkit,"mobile",{viewport:{width:390,height:844},isMobile:true,hasTouch:true,deviceScaleFactor:2});}finally{server.close()}
