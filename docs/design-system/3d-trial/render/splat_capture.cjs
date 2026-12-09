// Capture pixel-art splat frames: 8 directions x N frames of one clip, from the local vite preview.
// usage: node splat_capture.mjs OUT_DIR CLIP FRAMES ELEV PX [SIZE]
const { chromium } = require("playwright");
const fs = require("fs");
const [out, clip, frames, elev, px, size = "384", fit = "1.12"] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
(async () => {
const browser = await chromium.launch({ args: ["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"] });
const page = await browser.newPage({ viewport: { width: +size, height: +size }, deviceScaleFactor: 1 });
page.on("console", (m) => { if (m.type() === "error") console.log("console:", m.text()); });
for (const yaw of [0, 45, 90, 135, 180, 225, 270, 315]) {
  const url = `http://localhost:4799/?m=wren&island=0&capture=1&yaw=${yaw}&elev=${elev}&anim=${clip}&px=${px}&fit=${fit}`;
  await page.goto(url);
  await page.waitForFunction(() => window.viewer && window.viewer.renderAt, null, { timeout: 180000 });
  await page.evaluate((c) => window.viewer.play(c), clip);
  for (let w = 0; w < 3; w++) { await page.evaluate(async () => { await window.viewer.renderAt(0.5); }); await page.waitForTimeout(300); }  // warm-up: let Spark sort
  for (let f = 0; f < +frames; f++) {
    const t = 1 + f * (1.0 / +frames);   // ~1 s cycle (Walking_A is 1.07 s)
    await page.evaluate(async (tt) => { await window.viewer.renderAt(tt); }, t);
    await page.waitForTimeout(150);
    const canvas = await page.$("canvas");
    await canvas.screenshot({ path: `${out}/y${String(yaw).padStart(3, "0")}-f${f}.png` });
  }
  console.log("yaw", yaw, "done");
}
await browser.close();
})();
