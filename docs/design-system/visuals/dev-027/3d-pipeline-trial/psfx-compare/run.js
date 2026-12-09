// Drive https://pixelspritefx.com/3d-to-sprite-generator headlessly: load a GLB, set options, export a sheet.
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs');
const [,, glb, outPng, optsJson] = process.argv;
const o = Object.assign({ view: 'front', rotX: null, w: 48, h: 60, pad: 1, dirs: 8, frames: 8, fps: 12, shading: 'toon',
  bands: 3, outline: 1, colors: 'full', palette: null, anim: null, fit: true, layout: 'dirs', shot: null }, JSON.parse(optsJson || '{}'));
(async () => {
  const browser = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const ctx = await browser.newContext({ acceptDownloads: true, viewport: { width: 1400, height: 900 } });
  const page = await ctx.newPage();
  page.on('console', m => { if (m.type() === 'error') console.log('[console]', m.text().slice(0, 200)); });
  await page.route(/googlesyndication|googletagmanager|google-analytics|buymeacoffee|fonts\.g/, r => r.abort());
  await page.goto('https://pixelspritefx.com/3d-to-sprite-generator', { waitUntil: 'domcontentloaded', timeout: 60000 });
  const [fc] = await Promise.all([page.waitForEvent('filechooser', { timeout: 30000 }), page.click('#btn-3d-load')]);
  await fc.setFiles(glb);
  await page.waitForFunction(() => !document.querySelector('#btn-3d-capture').disabled, null, { timeout: 60000 });
  const anims = await page.$$eval('#threed-anim-list option', os => os.map(x => x.textContent));
  console.log('anims', JSON.stringify(anims), 'info', (await page.textContent('#threed-model-info')).trim().slice(0, 200));
  const seg = async (id, v) => { const b = await page.$(`#${id} button[data-v="${v}"]`); if (!b) throw new Error(id + ' ' + v); await b.click(); };
  const setNum = async (id, v) => { await page.fill('#' + id, String(v)); await page.press('#' + id, 'Enter'); await page.dispatchEvent('#' + id, 'change'); };
  if (o.anim !== null) await page.selectOption('#threed-anim-list', { index: o.anim });
  await seg('td-view', o.view);
  if (o.rotX !== null) await setNum('inp-3d-rot-x', o.rotX);
  await setNum('td-w', o.w); await setNum('td-h', o.h); await setNum('td-pad', o.pad);
  await seg('td-dirs', o.dirs);
  if (o.frames) { if (await page.isChecked('#td-frames-auto')) await page.uncheck('#td-frames-auto'); await setNum('threed-export-frames', o.frames); }
  await setNum('threed-export-fps', o.fps);
  await seg('td-shading', o.shading);
  if (o.shading === 'toon') await setNum('td-bands', o.bands);
  await seg('td-outline', o.outline);
  await seg('td-colors', o.colors);
  if (o.colors === 'palette' && o.palette) await page.selectOption('#td-palette', { label: o.palette });
  if (o.fit) await page.click('#btn-3d-fit');
  await seg('td-format', 'sheet'); await seg('td-layout', o.layout); await seg('td-scale', 1);
  await page.waitForTimeout(500);
  if (o.shot) await page.screenshot({ path: o.shot });
  const [dl] = await Promise.all([page.waitForEvent('download', { timeout: 120000 }), page.click('#btn-3d-capture')]);
  await dl.saveAs(outPng);
  console.log('saved', outPng, dl.suggestedFilename());
  const pals = await page.$$eval('#td-palette option', os => os.map(x => x.textContent));
  console.log('palettes', JSON.stringify(pals));
  await browser.close();
})().catch(e => { console.error('FAIL', e.message); process.exit(1); });
