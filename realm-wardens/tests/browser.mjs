import {chromium,webkit} from "playwright";
import {createServer} from "node:http";
import {readFile,mkdir} from "node:fs/promises";
import {resolve,extname,sep} from "node:path";
import assert from "node:assert/strict";
const root=resolve("dist"),types={".html":"text/html",".css":"text/css",".js":"text/javascript",".mjs":"text/javascript",".svg":"image/svg+xml"};
const server=createServer(async(req,res)=>{try{
 const path=resolve(root,"."+decodeURIComponent(new URL(req.url,"http://127.0.0.1").pathname==="/" ? "/index.html":new URL(req.url,"http://127.0.0.1").pathname));
 if(!path.startsWith(root+sep)){res.writeHead(403);res.end();return;}
 const data=await readFile(path);res.writeHead(200,{"Content-Type":types[extname(path)]||"application/octet-stream","Cache-Control":"no-store"});res.end(data);
 }catch{res.writeHead(404);res.end();}});
await new Promise(r=>server.listen(0,"127.0.0.1",r));
const url="http://127.0.0.1:"+server.address().port+"/?qa=1";
await mkdir("preview",{recursive:true});
async function check(browserType,name,options){
 const browser=await browserType.launch({headless:true});
 const context=await browser.newContext(options);
 const page=await context.newPage(),errors=[];
 page.on("pageerror",e=>errors.push(String(e)));
 page.on("console",m=>{if(m.type()==="error"&&!m.text().includes("favicon"))errors.push(m.text());});
 try{
  await page.goto(url);await page.waitForFunction(()=>window.__realmReady===true,null,{timeout:30000});
  await page.getByRole("button",{name:/Veteran/}).click();
  await page.waitForFunction(()=>window.__realmQA.state?.gold===400);
  const canvas=page.locator("#board canvas");
  async function tap(x,y){
   const b=await canvas.boundingBox();const px=b.x+x/1200*b.width,py=b.y+y/680*b.height;
   if(options.hasTouch)await page.touchscreen.tap(px,py);else await page.mouse.click(px,py);
  }
  async function build(pad,kind){
   const p=await page.evaluate(i=>window.__realmQA.pads[i],pad);await tap(p.x,p.y);
   await page.locator('[data-tower="'+kind+'"]').click();
   await page.waitForFunction(([p,k])=>window.__realmQA.state.towers[p]?.kind===k,[pad,kind]);
  }
  await build(0,0);await build(1,1);await build(2,2);
  assert.equal(await page.evaluate(()=>window.__realmQA.state.gold),105);
  await page.locator("#start-wave").click();
  await page.waitForFunction(()=>window.__realmQA.state.wave===1);
  await page.locator("#speed").click();await page.locator("#speed").click();
  await page.locator("#move").click();await tap(510,290);
  await page.locator("#lightning").click();await tap(210,160);
  await page.waitForTimeout(3800);
  await page.screenshot({path:"preview/"+name+"-gameplay.png"});
  await page.locator("#pause").click();await page.getByRole("button",{name:"Resume",exact:true}).click();
  await page.waitForFunction(()=>window.__realmQA.state.state==="ready"||window.__realmQA.state.state==="lost",null,{timeout:65000});
  const state=await page.evaluate(()=>window.__realmQA.state);
  assert.equal(state.state,"ready","Wave one should be survivable");
  assert.ok(state.kills>0);
  let p=await page.evaluate(()=>window.__realmQA.pads[0]);await tap(p.x,p.y);
  await page.getByRole("button",{name:/Upgrade to II/}).click();
  await page.waitForFunction(()=>window.__realmQA.state.towers[0]?.level===2);
  await page.screenshot({path:"preview/"+name+"-upgrade.png"});
  await page.reload();await page.waitForFunction(()=>window.__realmReady===true);
  await page.getByRole("button",{name:"Continue saved battle"}).click();
  await page.waitForFunction(()=>window.__realmQA.state.towers[0]?.level===2);
  assert.equal(await page.evaluate(()=>window.__realmQA.state.wave),1);
  assert.deepEqual(errors,[]);
  console.log("BROWSER_OK",name,JSON.stringify(state));
 }finally{await browser.close();}
}
try{
 await check(chromium,"desktop",{viewport:{width:1280,height:800}});
 await check(webkit,"mobile-webkit",{viewport:{width:844,height:390},isMobile:true,hasTouch:true,deviceScaleFactor:2,userAgent:"Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"});
}finally{server.close();}
