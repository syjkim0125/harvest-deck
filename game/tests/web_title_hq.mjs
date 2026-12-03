import {chromium} from 'playwright';
import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
import {sampleCadence,resourceSnapshot} from './perf_sample.mjs';
const base=process.env.GAME_URL||'http://127.0.0.1:8765/';
const browser=await chromium.launch({headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
const out='build/title-hq-qa';await fs.mkdir(out,{recursive:true});
const records=[];
try{
 for(const [name,width,height,dpr,orientation,fail] of [
 ['desktop',1920,1080,1,'landscape',false],['retina',1280,720,2,'landscape',false],['4k',1920,1080,2,'landscape',false],
 ['mobile',390,844,3,'portrait',false],['mobile-fallback',480,854,1,'portrait',true]]){
  const mobile=name.startsWith('mobile');
  const context=await browser.newContext({viewport:{width,height},deviceScaleFactor:dpr,hasTouch:mobile,isMobile:mobile});
  const page=await context.newPage();const requests=[];const errors=[];const responses=[];const logs=[];
  page.on('console',m=>logs.push({type:m.type(),text:m.text()}));
  page.on('response',r=>{if(r.url().includes('/title-hq/'))responses.push({url:r.url(),status:r.status()})});
  page.on('pageerror',e=>errors.push(String(e)));
  page.on('request',r=>{if(r.url().includes('/title-hq/'))requests.push(r.url())});
  if(fail)await page.route('**/title-hq/*.webp',r=>r.abort());
  const start=Date.now();
  await page.goto(base+'?titleqa=1',{waitUntil:'domcontentloaded',timeout:60000});
  await page.waitForFunction(()=>document.documentElement.dataset.gameState?.startsWith('title:'),null,{timeout:60000});
  const first=Date.now()-start;
  const firstResources=await resourceSnapshot(page);
  // ResourceTiming can omit requests; assert the actual Playwright request/response instead.
  // All waits are covered by the failure snapshot below.
  try { await page.waitForFunction(()=>['ready','fallback'].includes(document.documentElement.dataset.titleHq)&&!['initial','manifest-request'].includes(document.documentElement.dataset.titleHqDetail),null,{timeout:45000}); } catch(e){const diag={requests,responses,errors,logs,state:await page.locator('html').getAttribute('data-title-hq'),detail:await page.locator('html').getAttribute('data-title-hq-detail'),jobs:await page.evaluate(()=>Object.entries(window.__vcAssets||{}).map(([id,j])=>({id,status:j.status,error:j.error,bytes:j.data?.byteLength||0})))};console.error(JSON.stringify(diag));await fs.writeFile(out+'/'+name+'-failure.json',JSON.stringify(diag,null,2));await page.screenshot({path:out+'/'+name+'-failure.png'}).catch(()=>{});throw e;}
  // Wait for an actual image request, not the initial fallback status.
  if(!fail){try{await page.waitForFunction(()=>document.documentElement.dataset.titleHq==='ready',null,{timeout:60000});}catch(e){const diag={requests,responses,errors,logs,state:await page.locator('html').getAttribute('data-title-hq'),detail:await page.locator('html').getAttribute('data-title-hq-detail')};console.error(JSON.stringify(diag));await fs.writeFile(out+'/'+name+'-failure.json',JSON.stringify(diag,null,2));await page.screenshot({path:out+'/'+name+'-failure.png'}).catch(()=>{});throw e;}}
  else {await page.waitForFunction(()=>document.documentElement.dataset.titleHq==='fallback'&&document.documentElement.dataset.titleHqDetail?.startsWith('image-error:'),null,{timeout:35000});}
  const asset=await page.locator('html').getAttribute('data-title-asset');
  const profile=await page.locator('html').getAttribute('data-mobile-profile');
  const fpsCap=Number(await page.locator('html').getAttribute('data-fps-cap'));
  if(mobile){assert.equal(profile,'mobile');assert(fpsCap>0&&fpsCap<=60,'mobile presentation cap');}
  else assert.equal(profile,'desktop');
  const info=await page.evaluate(()=>{const c=document.querySelector('canvas');return {width:c.width,height:c.height,dpr:devicePixelRatio,resources:performance.getEntriesByType('resource').filter(r=>r.name.includes('/title-hq/')||r.name.endsWith('.pck')).map(r=>({url:r.name,transfer:r.transferSize,encoded:r.encodedBodySize,duration:r.duration}))}});
  assert(responses.some(x=>x.url.endsWith('/title-hq/manifest.json')&&x.status===200),'manifest HTTP 200 required');
  assert(requests.some(x=>x.includes('title03-'+orientation+'-')));
  assert(!requests.some(x=>x.includes('title03-'+(orientation==='portrait'?'landscape':'portrait')+'-')));
  if(!fail)assert(asset.includes('title03-'+orientation+'-'));
  assert.equal(errors.length,0);
  const settled=Date.now()-start;
  const settledResources=await resourceSnapshot(page);
  const cadence=await sampleCadence(page);
  await page.screenshot({path:out+'/'+name+'.png'});
  records.push({name,first_ms:first,settled_ms:settled,asset,requests,profile,fpsCap,...info,firstResources,settledResources,cadence});
  if(name==='mobile'){
    await page.setViewportSize({width:844,height:390});
    await page.waitForFunction(()=>document.documentElement.dataset.titleAsset?.includes('landscape'),null,{timeout:60000});
    await page.screenshot({path:out+'/rotated.png'});
  }
  await context.close();
 }
}finally{await fs.writeFile(out+'/metrics.json',JSON.stringify(records,null,2));await browser.close();}
