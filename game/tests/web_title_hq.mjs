import {chromium} from 'playwright';
import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
import {PNG} from 'pngjs';
const base=process.env.GAME_URL||'http://127.0.0.1:8765/';
const manifest=JSON.parse(await fs.readFile('build/title-hq/manifest.json','utf8'));
const dir='build/title-hq-qa';await fs.mkdir(dir,{recursive:true});
const browser=await chromium.launch({headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
const metrics=[];
async function ready(page){await page.waitForFunction(()=>document.documentElement.hasAttribute('data-title-first-ms'),null,{timeout:60000});}
async function capture(page,name){const buf=await page.locator('canvas').screenshot({path:dir+'/'+name+'.png',timeout:30000,scale:'device'});const p=PNG.sync.read(buf);let light=0,total=0;for(let y=Math.floor(p.height*.2);y<p.height*.7;y+=15)for(let x=0;x<p.width;x+=15){let i=(y*p.width+x)*4;if(Math.max(p.data[i],p.data[i+1],p.data[i+2])>40)light++;total++;}assert(light/total>.15,'blank render '+name);}
async function sample(page,label,expected,mode){
  const url=base+'?titleqa=1'+(mode==='off'?'&hq=off':'');
  await page.goto(url,{waitUntil:'domcontentloaded',timeout:60000});await ready(page);
  if(mode!=='off')await page.waitForFunction(()=>document.documentElement.dataset.titleHq==='ready',null,{timeout:90000});
  const s=await page.evaluate(()=>({firstMs:Number(document.documentElement.dataset.titleFirstMs),hqMs:performance.now(),tier:document.documentElement.dataset.titleTier,hq:document.documentElement.dataset.titleHq,canvas:[document.querySelector('canvas').width,document.querySelector('canvas').height],dpr:devicePixelRatio,resources:performance.getEntriesByType('resource').filter(r=>r.name.includes('/title-hq/')||r.name.endsWith('.pck')).map(r=>({url:r.name,transfer:r.transferSize,encoded:r.encodedBodySize,start:r.startTime,duration:r.duration}))}));
  metrics.push({label,mode,...s});console.log(label,mode,s.canvas,s.firstMs,s.hqMs,s.tier);
  if(mode!=='off'){
    assert(s.tier.includes(expected),'wrong resolution '+JSON.stringify(s));
    const images=s.resources.filter(r=>r.url.endsWith('.webp'));
    assert.equal(images.length,1,'both orientations or redundant HQ fetched');
    const m=manifest.tiers.find(t=>t.file===s.tier);assert(m,'unknown asset');
    assert.equal(images[0].encoded,m.bytes,'encoded body mismatch');
  }else assert.equal(s.resources.filter(r=>r.url.includes('/title-hq/')).length,0);
  return s;
}
try{
  for(const [label,width,height,dpr,expected] of [
    ['fhd',1920,1080,1,'landscape-1920x1080'],
    ['retina',1280,720,2,'landscape-2560x1440'],
    ['4k',1920,1080,2,'landscape-3840x2160'],
    ['mobile',390,844,3,'portrait-1440x2560'],
    ['small',480,854,1,'portrait-1080x1920']
  ]){
    const context=await browser.newContext({viewport:{width,height},deviceScaleFactor:dpr});
    const page=await context.newPage(); const errors=[];page.on('pageerror',e=>errors.push(String(e)));page.on('console',m=>{if(m.type()==='error'&&!/favicon/.test(m.text()))errors.push(m.text());});
    const s=await sample(page,label,expected,'cold');
    assert(s.canvas[0]>=width*dpr-2&&s.canvas[1]>=height*dpr-2,'backing store is not HiDPI '+label);
    await capture(page,label+'-hq');
    await sample(page,label,expected,'warm');await sample(page,label,expected,'off');await capture(page,label+'-fallback');
    assert.equal(errors.length,0,errors.join('\n'));await context.close();
  }
  // Additional controlled cold/warm observations at the common desktop resolution.
  for(let i=0;i<2;i++){
    const c=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:2});const p=await c.newPage();
    await sample(p,'retina-repeat-'+i,'landscape-2560x1440','cold');await sample(p,'retina-repeat-'+i,'landscape-2560x1440','warm');await sample(p,'retina-repeat-'+i,'landscape-2560x1440','off');await c.close();
  }
  const rot=await browser.newContext({viewport:{width:480,height:854},deviceScaleFactor:1});const page=await rot.newPage();
  await sample(page,'rotate-before','portrait-1080x1920','cold');
  await page.setViewportSize({width:1280,height:720});
  await page.waitForFunction(()=>document.documentElement.dataset.titleHq==='ready'&&document.documentElement.dataset.titleTier.includes('landscape'),null,{timeout:90000});
  await capture(page,'rotate-after');await rot.close();
  const bad=await browser.newContext({viewport:{width:480,height:854}});const fail=await bad.newPage();
  await fail.route('**/title-hq/*.webp',r=>r.fulfill({status:503,body:'unavailable'}));
  await fail.goto(base+'?titleqa=1',{waitUntil:'domcontentloaded'});await ready(fail);
  await fail.waitForFunction(()=>document.documentElement.dataset.titleHq==='failed',null,{timeout:90000});await capture(fail,'failure-fallback');
  await fail.keyboard.press('ArrowDown');await fail.keyboard.press('Enter');
  await fail.waitForFunction(()=>document.documentElement.dataset.gameState==='title:empty:settings');await bad.close();
}finally{await fs.writeFile(dir+'/metrics.json',JSON.stringify(metrics,null,2));await browser.close();}
