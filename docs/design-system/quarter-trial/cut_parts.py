"""Quarter-view Veyra trial, step 1: cut props and the idle hero out of the reference scene GIF.

The GIF (640x360, 30 frames, 100 ms) is an AI-made pixel-style scene. Static parts come from the per-pixel
median of all frames (removes GIF dither flicker); the hero comes from every frame (its idle motion).
Masks: rembg birefnet-general-lite on a 4x nearest enlargement (segmentation only, no pixels generated),
then the main body, binary alpha; the two consoles use OpenCV GrabCut instead (rembg kept their ground).
Low plants and pebbles do not cut cleanly from the busy ground: they become DECALS (rectangles with feathered
edges) that build_map.py paints into the ground. The hero keeps only its largest piece (drops a ground cable).
Output: OUT/props/<name>.png, OUT/decals/<name>.png, OUT/hero-idle.png (30-frame strip), OUT/base.png.
usage: python -I cut_parts.py GIF OUT
"""
import json
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

GIF, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT + "/props", exist_ok=True)
os.makedirs(OUT + "/decals", exist_ok=True)

# name: (x0, y0, x1, y1) in GIF px
PROPS = {
    "module": (72, 0, 334, 128),
    "crystals_a": (370, 40, 528, 156),
    "crystals_b": (122, 182, 244, 282),
    "console_a": (503, 126, 582, 192),
    "console_b": (222, 244, 294, 308),
    "boulder": (418, 192, 462, 224),
    "spire": (338, 212, 392, 276),
}
GRABCUT = {"console_a", "console_b"}
DECALS = {
    "mushrooms": (74, 218, 124, 266),
    "eye_plants": (56, 276, 164, 336),
    "pink_stalks": (508, 244, 566, 316),
    "blue_sprouts": (444, 280, 510, 350),
    "boulders_top": (436, 6, 528, 62),
}
HERO = (292, 142, 348, 214)

g = Image.open(GIF)
frames = []
for i in range(g.n_frames):
    g.seek(i)
    frames.append(np.asarray(g.convert("RGB")))
F = np.stack(frames)
base = np.median(F, 0).astype(np.uint8)
Image.fromarray(base).save(OUT + "/base.png")

from rembg import new_session, remove
S = new_session("birefnet-general-lite")


def grabcut(x0, y0, x1, y1, pad=12, k=4):
    import cv2
    X0, Y0, X1, Y1 = x0 - pad, max(0, y0 - pad), min(base.shape[1], x1 + pad), min(base.shape[0], y1 + pad)
    img = np.ascontiguousarray(base[Y0:Y1, X0:X1])
    big = cv2.resize(img, None, fx=k, fy=k, interpolation=cv2.INTER_NEAREST)
    m = np.zeros(big.shape[:2], np.uint8)
    cv2.setRNGSeed(3)
    cv2.grabCut(cv2.cvtColor(big, cv2.COLOR_RGB2BGR), m, ((x0 - X0) * k, (y0 - Y0) * k, (x1 - x0) * k, (y1 - y0) * k),
                np.zeros((1, 65)), np.zeros((1, 65)), 6, cv2.GC_INIT_WITH_RECT)
    mm = ((m == 1) | (m == 3)).astype(float).reshape(img.shape[0], k, img.shape[1], k).mean((1, 3)) > 0.5
    lab, n = ndimage.label(mm, structure=np.ones((3, 3)))
    sizes = ndimage.sum(mm, lab, range(1, n + 1))
    mm = ndimage.binary_fill_holes(lab == int(np.argmax(sizes)) + 1)
    return np.dstack([img, (mm * 255).astype(np.uint8)]), X0, Y0


def largest(rgba):
    lab, n = ndimage.label(rgba[..., 3] > 0, structure=np.ones((3, 3)))
    if n > 1:
        sizes = ndimage.sum(rgba[..., 3] > 0, lab, range(1, n + 1))
        rgba[..., 3] = np.where(lab == int(np.argmax(sizes)) + 1, 255, 0)
    return rgba


def cut(rgb, k=4):
    h, w = rgb.shape[:2]
    big = Image.fromarray(rgb).resize((w * k, h * k), Image.NEAREST)
    m = np.asarray(remove(big, session=S, only_mask=True)).astype(float) / 255
    m = m.reshape(h, k, w, k).mean((1, 3)) > 0.5
    lab, n = ndimage.label(m, structure=np.ones((3, 3)))
    if n:
        sizes = ndimage.sum(m, lab, range(1, n + 1))
        keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 0.08 * sizes.max()])
        m = ndimage.binary_fill_holes(keep) if n else m
    rgba = np.dstack([rgb, (m * 255).astype(np.uint8)])
    return rgba


meta = {}
for name, (x0, y0, x1, y1) in PROPS.items():
    if name in GRABCUT:
        rgba, x0, y0 = grabcut(x0, y0, x1, y1)
    else:
        rgba = cut(base[y0:y1, x0:x1])
    if name == "module":  # a bush behind the cab's roof comes along with the module: drop it
        yy, xx = np.mgrid[y0:y0 + rgba.shape[0], x0:x0 + rgba.shape[1]]
        rgba[(xx < 150) & (yy < 55), 3] = 0
        rgba = largest(rgba)
    ys, xs = np.nonzero(rgba[..., 3])
    rgba = rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    Image.fromarray(rgba).save(f"{OUT}/props/{name}.png")
    meta[name] = dict(src=[x0 + int(xs.min()), y0 + int(ys.min())], size=[rgba.shape[1], rgba.shape[0]])

for name, (x0, y0, x1, y1) in DECALS.items():
    Image.fromarray(base[y0:y1, x0:x1]).save(f"{OUT}/decals/{name}.png")
    meta[name] = dict(src=[x0, y0], size=[x1 - x0, y1 - y0], decal=True)

x0, y0, x1, y1 = HERO
cells = [largest(cut(f[y0:y1, x0:x1])) for f in frames]
strip = np.concatenate(cells, 1)
Image.fromarray(strip).save(OUT + "/hero-idle.png")
meta["hero"] = dict(src=[x0, y0], cell=[x1 - x0, y1 - y0], frames=len(cells), ms=100)
json.dump(meta, open(OUT + "/parts.json", "w"), indent=1)
print(json.dumps(meta))
