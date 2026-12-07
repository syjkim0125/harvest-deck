import {chromium} from 'playwright';
import {PNG} from 'pngjs';
import fs from 'node:fs/promises';
async function passProfile(page,state,shot){
  // STEP 03/04: answer five questions, accept the profile, pick a module, launch.
  await state('profile:question:1');
  for(const k of ['4','2','1','3','1'])await page.keyboard.press(k);
  await state('profile:summary:envoy');
  if(shot)await page.locator('canvas').screenshot({path:shot+'-summary.png'});
  await page.keyboard.press('Enter');await state('profile:ship:');
  await page.keyboard.press('4');
  if(shot)await page.locator('canvas').screenshot({path:shot+'-ship.png'});
  await page.keyboard.press('Enter');
}
const base=process.env.GAME_URL || 'http://127.0.0.1:8765/';
const browser=await chromium.launch({headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
const errors=[];
const diagnostics=[];
const context=await browser.newContext({viewport:{width:480,height:854},deviceScaleFactor:1,hasTouch:true,isMobile:true});
const page=await context.newPage();
page.on('pageerror',e=>errors.push(String(e)));
page.on('console',m=>{diagnostics.push({type:m.type(),text:m.text()});if(m.type()==='error' && !/favicon/.test(m.text()))errors.push(m.text());});
page.on('response',r=>{if(r.status()>=400)diagnostics.push({status:r.status(),url:r.url()});});
page.on('crash',()=>errors.push('Page crashed'));
page.on('requestfailed',r=>{if(!/favicon/.test(r.url()))errors.push(r.url()+': '+r.failure()?.errorText)});
await fs.mkdir('build/web-smoke',{recursive:true});
async function state(prefix){
  try { await page.waitForFunction(p=>document.documentElement.dataset.gameState?.startsWith(p),prefix,{timeout:60000}); }
  catch(e) { console.error('Expected game state:',prefix,'diagnostics:',JSON.stringify(diagnostics.slice(-40)),'errors:',JSON.stringify(errors)); throw e; }
}
async function pixels(name){
  await page.waitForTimeout(500);
  const b=await page.locator('canvas').screenshot({path:'build/web-smoke/'+name+'.png'});
  const im=PNG.sync.read(b);
  const colors=new Set();let light=0,total=0;
  for(let y=Math.floor(im.height*.24);y<im.height*.75;y+=5)for(let x=0;x<im.width;x+=5){
    let i=(y*im.width+x)*4;let r=im.data[i],g=im.data[i+1],bl=im.data[i+2];colors.add((r>>3)*1024+(g>>3)*32+(bl>>3));if(Math.max(r,g,bl)>45)light++;total++;
  }
  if(light/total<.25||colors.size<25)throw Error(name+' black/blank canvas '+JSON.stringify({colors:colors.size,light:light/total}));
  console.log(name,colors.size,light/total);
}
const cdp=await context.newCDPSession(page);
async function touch(type,x,y){
  const r=await page.locator('canvas').boundingBox();
  const points=type==='touchEnd'?[]:[{x:r.x+x*r.width/480,y:r.y+y*r.height/854,id:1}];
  await cdp.send('Input.dispatchTouchEvent',{type,touchPoints:points});
}
async function tap(x,y){await touch('touchStart',x,y);await touch('touchEnd',x,y);}
try{
  await page.goto(base+'?titleqa=1',{waitUntil:'domcontentloaded',timeout:60000});
  await state('title:empty:main');
  await pixels('title-portrait');
  await tap(240,685); await state('title:empty:settings');
  await page.keyboard.press('Escape'); await state('title:empty:main');
  await tap(240,618);
  await state('opening:1:');
  await page.waitForFunction(()=>document.documentElement.dataset.gameState?.endsWith(':playing')&&document.documentElement.dataset.openingArt==='ready',null,{timeout:15000});
  await pixels('opening-01');
  await tap(240,400); // reveal controls
  await touch('touchStart',360,35);await page.waitForTimeout(1300);await touch('touchEnd',360,35);
  await passProfile(page,state,'build/web-smoke/profile');
  await state('flight:');
  if((await page.locator('html').getAttribute('data-game-state')).includes(':true:'))await tap(440,40);
  await touch('touchStart',205,420);await touch('touchMove',270,358);await page.waitForTimeout(800);await touch('touchEnd',270,358);
  await page.waitForTimeout(1100);
  await state('flight:false:moon');
  await tap(240,741);await state('moon:false:');
  await pixels('landing');
  // Persist landed state and test reload rather than just headless model state.
  await page.waitForTimeout(10000);
  await page.reload({waitUntil:'domcontentloaded'}); await state('title:valid:main');
  await tap(240,662); await state('title:valid:confirm');
  await page.keyboard.press('Escape'); await state('title:valid:main');
  await tap(240,596); await state('moon:');
  await pixels('saved-landing');
  if(!(await page.locator('html').getAttribute('data-game-state')).includes(':true:'))await tap(440,40);
  await state('moon:true:');
  await tap(240,525);await state('practice:false:');await pixels('practice');
  await tap(440,40);await state('practice:true:');
  await tap(240,576);await state('moon:false:');await pixels('return');
  // Existing save: explicit confirmation restarts opening, then enters a fresh flight.
  await page.waitForTimeout(10000);
  await page.reload({waitUntil:'domcontentloaded'}); await state('title:valid:main');
  await tap(240,662); await state('title:valid:confirm');
  await tap(240,583); await state('opening:1:');
  await page.waitForFunction(()=>document.documentElement.dataset.gameState?.endsWith(':playing')&&document.documentElement.dataset.openingArt==='ready',null,{timeout:15000});
  await pixels('new-journey-opening');
  await tap(240,400);
  await touch('touchStart',360,35);await page.waitForTimeout(1300);await touch('touchEnd',360,35);
  await passProfile(page,state,'');
  await state('flight:');
  await page.waitForTimeout(10000);
  await page.reload({waitUntil:'domcontentloaded'}); await state('title:valid:main');
  await tap(240,596); await state('flight:');
  if(errors.length)throw Error(errors.join('\n'));
  console.log('WEB LANDING SMOKE PASS: landing, reload, practice, original voyage restored');
}catch(e){
  await page.screenshot({path:'build/web-smoke/failure.png',timeout:5000}).catch(()=>{});
  const snapshot=await page.evaluate(()=>({url:location.href,state:document.documentElement.dataset.gameState,body:document.body.innerText.slice(0,3000),canvas:[...document.querySelectorAll('canvas')].map(c=>({width:c.width,height:c.height})),scripts:[...document.scripts].map(s=>s.src).filter(Boolean)})).catch(e=>({error:String(e)}));
  await fs.writeFile('build/web-smoke/failure.json',JSON.stringify(snapshot,null,2));
  console.error('Browser failure snapshot:',JSON.stringify(snapshot));
  throw e;
}finally{
  await fs.writeFile('build/web-smoke/console.json',JSON.stringify({errors,diagnostics},null,2));
  await browser.close();
}
