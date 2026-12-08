import {chromium} from 'playwright';
import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
import {sampleCadence,resourceSnapshot} from './perf_sample.mjs';
async function passProfile(page,state,shot){
  // STEP 03/04: answer five questions, sign the record, pick the first companion, pick a module, launch — all by touch.
  const tapTarget=async i=>{
    const hits=JSON.parse(await page.locator('html').getAttribute('data-profile-taps')||'[]');
    const n=i<0?hits.length+i:i; assert(hits[n],'missing profile tap target '+i+' in '+JSON.stringify(hits));
    const r=await page.locator('canvas').boundingBox();
    await page.touchscreen.tap(r.x+hits[n][0]*r.width/480,r.y+hits[n][1]*r.height/854);
  };
  // DEV-019/020 pixel screens: the first tap selects, the second confirms; the record is signed by holding.
  const holdTarget=async(i,ms)=>{
    const hits=JSON.parse(await page.locator('html').getAttribute('data-profile-taps')||'[]');
    const n=i<0?hits.length+i:i; assert(hits[n],'missing profile hold target '+i);
    const r=await page.locator('canvas').boundingBox();
    const cdp=await page.context().newCDPSession(page);
    const point={x:r.x+hits[n][0]*r.width/480,y:r.y+hits[n][1]*r.height/854};
    await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[point]});
    await page.waitForTimeout(ms);
    await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
    await cdp.detach();
  };
  await state('profile:question:1');
  const picks=[3,1,0,2,0];
  for(let i=0;i<picks.length;i++){
    await page.waitForFunction(n=>document.documentElement.dataset.gameState==='profile:question:'+n,i+1);
    await page.waitForTimeout(150);
    await tapTarget(picks[i]);
    await page.waitForTimeout(120);
    if(shot&&i===0)await page.locator('canvas').screenshot({path:shot+'-question.png'});
    await tapTarget(picks[i]);
  }
  await state('profile:summary:envoy');
  await page.waitForTimeout(1000);
  if(shot)await page.locator('canvas').screenshot({path:shot+'-summary.png'});
  await holdTarget(-1,1400);
  // DEV-023: the first companion. Card 1 is on screen at the start: tap to select, tap again to sign on.
  await state('profile:companion:');
  await page.waitForTimeout(700);
  if(shot)await page.locator('canvas').screenshot({path:shot+'-companion.png'});
  await tapTarget(1);await page.waitForTimeout(900);await tapTarget(1);
  await state('profile:ship:');
  await page.waitForTimeout(150);
  await tapTarget(3);
  await page.waitForTimeout(150);
  if(shot)await page.locator('canvas').screenshot({path:shot+'-ship.png'});
  await tapTarget(-1);
}
const base=process.env.GAME_URL || 'http://127.0.0.1:8765/';
const out='build/opening-qa'; await fs.mkdir(out,{recursive:true});
const browser=await chromium.launch({headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
const context=await browser.newContext({viewport:{width:480,height:854},hasTouch:true,isMobile:true});
const page=await context.newPage();const errors=[],logs=[],responses=[],metrics=[];
let resources=[];
page.on('pageerror',e=>errors.push(String(e)));
page.on('console',m=>{logs.push({type:m.type(),text:m.text()});if(m.type()==='error'&&!/favicon/.test(m.text()))errors.push(m.text())});
page.on('response',r=>{if(r.url().includes('/opening/'))responses.push({url:r.url(),status:r.status()});if(r.status()>=400&&!/favicon/.test(r.url()))errors.push(r.url()+': '+r.status())});
const state=prefix=>page.waitForFunction(p=>document.documentElement.dataset.gameState?.startsWith(p),prefix,{timeout:20000});
async function tap(x,y){const r=await page.locator('canvas').boundingBox();await page.touchscreen.tap(r.x+x*r.width/480,r.y+y*r.height/854);}
async function titleTap(label){
  const taps=JSON.parse(await page.locator('html').getAttribute('data-title-taps')||'[]');
  const t=taps.find(x=>x[0]===label); assert(t,'missing title row '+label+' in '+JSON.stringify(taps));
  await tap(t[1],t[2]);
}
try{
  await page.goto(base+'?titleqa=1',{waitUntil:'domcontentloaded',timeout:60000});
  await state('title:empty:main');
  // Disable narration using the real settings menu, so the six-scene timing is deterministic.
  await titleTap('Settings');await state('title:empty:settings');
  await tap(240,480);
  await page.keyboard.press('Escape');await state('title:empty:main');
  await titleTap('New Journey');
  for(let i=1;i<=6;i++){
    await page.waitForFunction(n=>{const d=document.documentElement.dataset;return d.gameState?.startsWith('opening:'+n+':')&&d.gameState.endsWith(':playing')&&d.openingArt==='ready';},i,{timeout:20000});
    const sample=await page.evaluate(()=>({at_ms:performance.now(),textures:Number(document.documentElement.dataset.openingTextures),jobs:Number(document.documentElement.dataset.openingJobs),state:document.documentElement.dataset.gameState}));
    assert(sample.textures>=1&&sample.textures<=2,'opening texture window exceeded: '+JSON.stringify(sample));
    assert(sample.jobs<=2,'opening request window exceeded');
    const cadence=await sampleCadence(page,750);
    metrics.push({scene:i,...sample,cadence});
    await page.locator('canvas').screenshot({path:out+'/op-'+i+'.png'});
  }
  await passProfile(page,state,out+'/profile');
  await state('flight:');
  resources=await resourceSnapshot(page);
  for(let i=1;i<=6;i++)assert(responses.some(r=>r.url.endsWith('/op-0'+i+'.webp')&&r.status===200),'missing successful plate '+i);
  assert.equal(errors.length,0,errors.join('\n'));
  console.log('WEB OPENING PASS: six real plates, natural completion, flight entry');
}catch(e){await page.screenshot({path:out+'/failure.png'}).catch(()=>{});console.error(JSON.stringify({state:await page.locator('html').getAttribute('data-game-state'),art:await page.locator('html').getAttribute('data-opening-art'),errors,logs,responses}));throw e;}
finally{await fs.writeFile(out+'/diagnostics.json',JSON.stringify({errors,logs,responses,metrics,resources},null,2));await browser.close();}
