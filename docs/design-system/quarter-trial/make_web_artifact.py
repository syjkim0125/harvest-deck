"""Pack a Godot web export (no threads) as a private claude.ai artifact page for phone testing.

The artifact host takes binary files up to 15 MB, the engine .wasm is ~38 MB: it is split into parts and the
page joins them again inside a fetch() wrapper before the Godot loader sees them. Nothing else changes.
usage: python3 make_web_artifact.py EXPORT_DIR OUT_DIR
"""
import json
import os
import shutil
import sys

SRC, OUT = sys.argv[1], sys.argv[2]
PART = 12 * 1024 * 1024
os.makedirs(OUT, exist_ok=True)
for f in os.listdir(OUT):
    os.remove(os.path.join(OUT, f))
for f in ("index.js", "index.audio.worklet.js", "index.audio.position.worklet.js"):
    shutil.copy(os.path.join(SRC, f), OUT)
# the host serves only web types: the game data pack travels under a .wasm name and is renamed back in fetch()
shutil.copy(os.path.join(SRC, "index.pck"), os.path.join(OUT, "index-pck.wasm"))
wasm = open(os.path.join(SRC, "index.wasm"), "rb").read()
parts = []
for i in range(0, len(wasm), PART):
    name = f"index-{len(parts)}.wasm"
    open(os.path.join(OUT, name), "wb").write(wasm[i:i + PART])
    parts.append(name)
config = {"args": [], "canvasResizePolicy": 2, "emscriptenPoolSize": 8, "ensureCrossOriginIsolationHeaders": False,
          "executable": "index", "experimentalVK": False,
          "fileSizes": {"index.pck": os.path.getsize(os.path.join(SRC, "index.pck")), "index.wasm": len(wasm)},
          "focusCanvas": True, "gdextensionLibs": [], "godotPoolSize": 4}

page = """<title>Veyra Quarter Trial</title>
<meta name="claude:search" content="A playable web build of a pixel-art space exploration game, opened straight on the planet surface. Drag on the screen to walk the explorer through a glowing alien forest with crystals, a landed ship module and a lurking creature. Works on a phone in portrait.">
<meta name="claude:viewport-fit-sides" content="cover">
<style>
/* VOICE occasion: a game build to try on a phone
   IDEA the game itself, full screen, nothing around it
   PICTURE the Godot canvas filling the viewport
   COLOUR night ground #0b1020, pale ink, violet progress bar
   TYPE system sans for the loading line only
   LAYOUT one screen: canvas edge to edge; a loading card centred until the engine starts */
:root{color-scheme:dark;--bg:#0b1020;--ink:#e8ecf6;--accent:#b38cff}
html,body{height:100%;margin:0;padding:0;background:var(--bg);color:var(--ink);overflow:hidden;touch-action:none}
#canvas{display:block;margin:0;border:0}
#canvas:focus{outline:none}
#status{position:absolute;inset:0;display:flex;flex-direction:column;justify-content:center;align-items:center;gap:14px;background:var(--bg);font:16px/1.4 system-ui,sans-serif;padding-left:max(5vw,16px,env(safe-area-inset-left,0px));padding-right:max(5vw,16px,env(safe-area-inset-right,0px))}
#status h1{font-size:28px;line-height:1.1;margin:0;letter-spacing:-.02em}
#status p{margin:0;opacity:.8;text-align:center;max-width:30em}
#bar{width:min(320px,80%);height:8px;border-radius:4px;background:#232a40;overflow:hidden}
#fill{height:100%;width:0;background:var(--accent);transition:width .2s}
#notice{display:none;background:#5b3943;border:1px solid #9b3943;border-radius:8px;padding:12px 16px;max-width:30em;overflow-wrap:anywhere}
</style>
<script>(function(){var s=document.createElement('style');document.head.appendChild(s);function fit(){var r=window.devicePixelRatio||1,w=Math.floor(window.innerWidth*r),h=Math.floor(window.innerHeight*r);s.textContent='#canvas{width:'+(w/r)+'px!important;height:'+(h/r)+'px!important;image-rendering:pixelated}';}fit();window.addEventListener('resize',fit);})();</script>
<canvas id="canvas">Your browser does not support the canvas tag.</canvas>
<div id="status">
  <h1>Veyra surface trial</h1>
  <p id="line">Loading the game engine (about 44 MB, first time only)…</p>
  <div id="bar"><div id="fill"></div></div>
  <div id="notice"></div>
  <p>Drag anywhere to walk. Tap the button at the bottom to act.</p>
</div>
<script>
{
const PARTS = __PARTS__;
const realFetch = window.fetch.bind(window);
const fill = document.getElementById('fill');
const line = document.getElementById('line');
let got = 0;
const TOTAL = __TOTAL__;
function bump(n){ got += n; fill.style.width = Math.min(100, got / TOTAL * 100).toFixed(1) + '%'; line.textContent = 'Loading ' + (got / 1048576).toFixed(1) + ' / ' + (TOTAL / 1048576).toFixed(1) + ' MB'; }
async function readAll(url){
  const r = await realFetch(url);
  if (!r.ok) throw new Error(url + ': HTTP ' + r.status);
  const reader = r.body.getReader(); const chunks = []; let size = 0;
  for (;;) { const {done, value} = await reader.read(); if (done) break; chunks.push(value); size += value.length; bump(value.length); }
  const out = new Uint8Array(size); let o = 0; for (const c of chunks) { out.set(c, o); o += c.length; }
  return out;
}
window.fetch = async function(input, init){
  const url = typeof input === 'string' ? input : (input && input.url) || String(input);
  const name = url.split('?')[0].split('#')[0].split('/').pop();
  if (PARTS[name]) {
    const bufs = []; for (const p of PARTS[name]) bufs.push(await readAll(p));
    const total = bufs.reduce((a, b) => a + b.length, 0);
    const out = new Uint8Array(total); let o = 0; for (const b of bufs) { out.set(b, o); o += b.length; }
    return new Response(out, {status: 200, headers: {'Content-Type': 'application/wasm', 'Content-Length': String(total)}});
  }
  if (name === 'index.pck') { const b = await readAll('index-pck.wasm'); return new Response(b, {status: 200, headers: {'Content-Type': 'application/octet-stream', 'Content-Length': String(b.length)}}); }
  return realFetch(input, init);
};
}
</script>
<script src="index.js"></script>
<script>
{
const GODOT_CONFIG = __CONFIG__;
const engine = new Engine(GODOT_CONFIG);
const status = document.getElementById('status');
const notice = document.getElementById('notice');
const missing = Engine.getMissingFeatures({threads: false});
function fail(err){ console.error(err); notice.textContent = (err && err.message) ? err.message : String(err); notice.style.display = 'block'; }
if (missing.length) fail('This browser is missing: ' + missing.join(', '));
else engine.startGame({onProgress: function(){}}).then(function(){ status.remove(); }, fail);
}
</script>
"""
total = len(wasm) + config["fileSizes"]["index.pck"]
page = page.replace("__PARTS__", json.dumps({"index.wasm": parts})).replace("__CONFIG__", json.dumps(config)).replace("__TOTAL__", str(total))
open(os.path.join(OUT, "veyra-trial.html"), "w").write(page)
print("parts", parts, "pck", config["fileSizes"]["index.pck"], "wasm", len(wasm))
