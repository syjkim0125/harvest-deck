"""2D test: the pilot character's SD-chibi poses (sheet 2026-12-10) -> pixel sprites, same pipeline/settings as Wren.
usage: python -I build_pilot_poses.py OUT_DIR CACHE_DIR"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "pixel-roster"))
import numpy as np
from PIL import Image
import build
out, cache = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True); os.makedirs(cache, exist_ok=True)
SHEET = os.path.join(HERE, "input", "pilot-sheet-20261210.png")   # absolute: build.py joins REFS + sheet
BASE = dict(sheet=SHEET, palette="warm", ms=[3, 12], n=20, dark_frac=0.6, feat_frac=0.4)
POSES = [dict(id="pilot-stand", box=[42, 1152, 146, 1290]),
         dict(id="pilot-walk", box=[182, 1155, 284, 1290]),
         dict(id="pilot-cheer", box=[310, 1150, 424, 1290], exclude=[[52, 0, 114, 45]])]
H = {}
for p in POSES:
    build.build_one(dict(BASE, **p, h=96), "companions", out, cache)
    m = np.asarray(Image.open(os.path.join(cache, p["id"] + "-mask.png"))) >= 128
    for ex in p.get("exclude", []): m[ex[1]:ex[3], ex[0]:ex[2]] = False
    ys = np.nonzero(m.any(1))[0]; H[p["id"]] = int(ys.max() - ys.min() + 1)
sc = 96 / H["pilot-stand"]
for p in POSES:
    h = round(H[p["id"]] * sc)
    build.build_one(dict(BASE, **p, h=h), "companions", out, cache)
    print(p["id"], "mask", H[p["id"]], "-> h", h)
