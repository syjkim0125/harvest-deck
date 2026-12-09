"""2D test: Wren's SD-chibi poses from the concept sheet -> pixel sprites with the SAME pipeline and SAME pixel
scale as the approved-candidate roster sprite (pixel-roster/native/companions/c2-wren.png).

Two passes: pass 1 caches the masks, pass 2 sets each pose's native height from its mask height x (96 / standing
mask height), so one concept px maps to the same native px size in every pose.
usage: python -I build_poses.py OUT_DIR CACHE_DIR
"""
import os, sys, json
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "pixel-roster"))
import numpy as np
from PIL import Image
import build  # pixel-roster/build.py

out, cache = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True); os.makedirs(cache, exist_ok=True)
BASE = dict(sheet="c2-scout-wren.png", palette="warm", ms=[3, 12], n=20, dark_frac=0.6, feat_frac=0.4)
POSES = [  # box = sheet px; exclude = crop px rectangles (effects drawn around the chibi, not the character)
    dict(id="wren-stand", box=[30, 1115, 130, 1268]),
    dict(id="wren-tablet", box=[160, 1118, 272, 1268], exclude=[[0, 20, 16, 60]]),
    dict(id="wren-scan", box=[303, 1118, 412, 1268], exclude=[[80, 0, 109, 38]]),
    dict(id="wren-run", box=[440, 1122, 556, 1250], exclude=[[8, 14, 36, 34]]),
]
heights = {}
for p in POSES:  # pass 1: masks
    s = dict(BASE, **p, h=96)
    build.build_one(s, "companions", out, cache)
    m = np.asarray(Image.open(os.path.join(cache, p["id"] + "-mask.png"))) >= 128
    for ex in p.get("exclude", []):
        m[ex[1]:ex[3], ex[0]:ex[2]] = False
    ys = np.nonzero(m.any(1))[0]
    heights[p["id"]] = int(ys.max() - ys.min() + 1)
scale = 96 / heights["wren-stand"]
for p in POSES:  # pass 2: same scale
    h = max(8, round(heights[p["id"]] * scale))
    build.build_one(dict(BASE, **p, h=h), "companions", out, cache)
    print(p["id"], "mask h", heights[p["id"]], "-> native h", h)
json.dump({"scale": scale, "heights": heights}, open(os.path.join(out, "scale.json"), "w"), indent=1)
