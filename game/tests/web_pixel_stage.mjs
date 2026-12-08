// DEV-019: the pixel screens must show every native pixel as an exact k x k block of physical pixels.
// Opens the profile questions directly (?profileqa=1) at several phone/desktop sizes and device pixel ratios,
// reads the stage report (k, native size, offset), checks the question and record screenshots block by block,
// and walks the flow by touch (one tap answers, hold to sign, then the first companion of DEV-023:
// half the cases take card 1 straight to the ship, half take the white-haired card 0 through its meeting screen).
// DEV-023 screens are the user's reference pictures shrunk to native size: they are checked block by block too.
// Body text (dialogue, answers) is smooth by design (DEV-019 option C): blocks inside the stage's reported
// "smooth" rectangles are skipped and counted separately.
// Fractional ratios use sizes whose device pixels are whole numbers, as on real screens; Chromium's emulation
// of a fractional device size (e.g. 412 x 2.625 = 1081.5) resamples the whole page and is not a real-device case.
import {chromium} from 'playwright';
import {PNG} from 'pngjs';
import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
const base=process.env.GAME_URL||'http://127.0.0.1:8765/';
const out='build/pixel-stage-qa';await fs.mkdir(out,{recursive:true});
const cases=[
  {name:'phone-480x854-dpr1-en',width:480,height:854,dpr:1,locale:'en-US'},
  {name:'phone-390x844-dpr3-ko',width:390,height:844,dpr:3,locale:'ko-KR'},
  {name:'phone-360x780-dpr2-ko',width:360,height:780,dpr:2,locale:'ko-KR'},
  {name:'wide-1518x854-dpr1-ko',width:1518,height:854,dpr:1,locale:'ko-KR'},
  {name:'phone-408x912-dpr2.625-ko',width:408,height:912,dpr:2.625,locale:'ko-KR'},
  {name:'phone-392x872-dpr2.75-ko',width:392,height:872,dpr:2.75,locale:'ko-KR'},
];
function uneven(png,report){
  const k=report.k,[ox,oy]=report.offset,[nw,nh]=report.native;
  const smooth=report.smooth||[];
  let blocks=0,bad=0,skipped=0;
  for(let ny=0;ny<nh;ny++)for(let nx=0;nx<nw;nx++){
    if(smooth.some(([x,y,w,h])=>nx>=x&&nx<x+w&&ny>=y&&ny<y+h)){skipped++;continue;}
    const x0=ox+nx*k,y0=oy+ny*k;
    if(x0+k>png.width||y0+k>png.height)continue;
    const i0=(y0*png.width+x0)*4;let same=true;
    for(let dy=0;dy<k&&same;dy++)for(let dx=0;dx<k;dx++){
      const i=((y0+dy)*png.width+x0+dx)*4;
      if(Math.abs(png.data[i]-png.data[i0])>2||Math.abs(png.data[i+1]-png.data[i0+1])>2||Math.abs(png.data[i+2]-png.data[i0+2])>2){same=false;break;}
    }
    blocks++;if(!same)bad++;
  }
  return {blocks,bad,skipped,coverage:(blocks+skipped)/(nw*nh)};
}
const browser=await chromium.launch({headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
const results=[];let failed=0;
for(const c of cases){
  const ctx=await browser.newContext({viewport:{width:c.width,height:c.height},deviceScaleFactor:c.dpr,hasTouch:true,isMobile:c.width<900,locale:c.locale});
  const page=await ctx.newPage();const errors=[];
  page.on('pageerror',e=>errors.push(String(e)));
  const state=p=>page.waitForFunction(x=>document.documentElement.dataset.gameState?.startsWith(x),p,{timeout:60000});
  const hits=async()=>JSON.parse(await page.locator('html').getAttribute('data-profile-taps')||'[]');
  const at=async i=>{const h=await hits();const n=i<0?h.length+i:i;assert(h[n],'missing target '+i);const r=await page.locator('canvas').boundingBox();const s=Math.min(r.width/480,r.height/854);return {x:r.x+h[n][0]*s,y:r.y+h[n][1]*s};};
  const tap=async i=>{const p=await at(i);await page.touchscreen.tap(p.x,p.y);};
  await page.goto(base+'?profileqa=1',{waitUntil:'domcontentloaded'});
  await state('profile:question:1');
  await page.waitForTimeout(600);
  const report=JSON.parse(await page.locator('html').getAttribute('data-pixel-stage'));
  const q=uneven(PNG.sync.read(await page.screenshot({path:`${out}/${c.name}-question.png`,scale:'device'})),report);
  for(let i=0;i<5;i++){await state('profile:question:'+(i+1));await page.waitForTimeout(120);await tap(i%4);}
  await state('profile:summary:');
  await page.waitForTimeout(1000);
  const recReport=JSON.parse(await page.locator('html').getAttribute('data-pixel-stage'));
  const rec=uneven(PNG.sync.read(await page.screenshot({path:`${out}/${c.name}-record.png`,scale:'device'})),recReport);
  const p=await at(-1);const cdp=await ctx.newCDPSession(page);
  await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[p]});
  await page.waitForTimeout(1400);
  await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await state('profile:companion:');
  await page.waitForTimeout(2800);
  const cpReport=JSON.parse(await page.locator('html').getAttribute('data-pixel-stage'));
  const cp=uneven(PNG.sync.read(await page.screenshot({path:`${out}/${c.name}-companion.png`,scale:'device'})),cpReport);
  const card=cases.indexOf(c)%2===0?1:0;
  await tap(card);await page.waitForTimeout(1000);
  const holoReport=JSON.parse(await page.locator('html').getAttribute('data-pixel-stage'));
  const holo=uneven(PNG.sync.read(await page.screenshot({path:`${out}/${c.name}-hologram.png`,scale:'device'})),holoReport);
  await tap(-1);
  let meet={blocks:0,bad:0,skipped:0};
  if(card===0){
    await state('profile:meet:');
    await page.waitForTimeout(4500);
    const mReport=JSON.parse(await page.locator('html').getAttribute('data-pixel-stage'));
    meet=uneven(PNG.sync.read(await page.screenshot({path:`${out}/${c.name}-meet.png`,scale:'device'})),mReport);
    await tap(0);
  }
  await state('profile:ship:');
  const expectK=Math.max(1,Math.floor(Math.min(c.width*c.dpr/240,c.height*c.dpr/427)));
  const ok=errors.length===0&&q.bad===0&&rec.bad===0&&cp.bad===0&&holo.bad===0&&meet.bad===0&&q.coverage>0.95&&report.k===expectK&&q.skipped>0&&q.skipped<(q.blocks+q.skipped)*0.35&&rec.skipped===0;
  if(!ok)failed++;
  results.push({...c,report,question:q,record:rec,companion:cp,hologram:holo,meet,errors});
  console.log(`${ok?'PASS':'FAIL'} ${c.name} k=${report.k} native=${report.native.join('x')} question uneven=${q.bad}/${q.blocks} smooth=${q.skipped} record uneven=${rec.bad}/${rec.blocks} companion uneven=${cp.bad}/${cp.blocks} hologram uneven=${holo.bad}/${holo.blocks}${card===0?` meet uneven=${meet.bad}/${meet.blocks}`:''} card${card}->ship`);
  await ctx.close();
}
await browser.close();
await fs.writeFile(`${out}/results.json`,JSON.stringify(results,null,1));
assert.equal(failed,0,'pixel stage check failed');
