"""Quarter-view Veyra trial v2: props, decals and idle hero at the NATIVE pixel size of the HQ reference.

Input: the native scene from native_scene.py (478x266, palette-snapped) and the 30-frame GIF (only source of the
idle motion). Props are cut from the native scene (mask: rembg on a 6x nearest enlargement; GrabCut for the two
consoles), so every prop pixel is a real art pixel. Hero frames: the GIF crop is reduced to native size (area
average) and every pixel snapped to the HQ hero's own colours, so the motion is the GIF's and the colours are the
clean HQ ones. (Tried first: GIF frames reduced to native size; too soft. Now: idle rebuilt from the HQ still,
see the hero section.) Output layout matches cut_parts.py (props/, decals/, hero-idle.png, base.png, parts.json).
usage: python -I cut_parts_hq.py NATIVE.png GIF OUT
"""
import json
import os
import sys

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

NATIVE, GIF, OUT = sys.argv[1:4]
os.makedirs(OUT + "/props", exist_ok=True)
os.makedirs(OUT + "/decals", exist_ok=True)
base = np.asarray(Image.open(NATIVE).convert("RGB"))
Image.fromarray(base).save(OUT + "/base.png")

PROPS = {  # native px (x0, y0, x1, y1)
    "module": (58, 0, 246, 106),
    "crystals_a": (276, 30, 386, 122),
    "crystals_b": (96, 128, 174, 206),
    "console_a": (372, 96, 432, 142),
    "console_b": (170, 178, 236, 242),
    "boulder": (308, 138, 347, 165),
    "spire": (250, 155, 292, 205),
}
GRABCUT = {"console_a", "console_b", "module"}
CRYSTAL = {"crystals_a", "crystals_b"}  # bright cyan / magenta crystals: a colour mask, not a learned one
DECALS = {
    "mushrooms": (62, 158, 90, 192),
    "eye_plants": (40, 205, 130, 252),
    "pink_stalks": (380, 185, 422, 242),
    "blue_sprouts": (330, 205, 378, 252),
    "boulders_top": (322, 8, 388, 47),
}
HERO_NATIVE = (222, 108, 256, 156)  # where the hero stands in the native scene (palette source)
HERO_GIF = (292, 142, 348, 214)     # the same box in the GIF (motion source)

from rembg import new_session, remove
S = new_session("birefnet-general-lite")


def keep_big(m, frac=0.08):
    lab, n = ndimage.label(m, structure=np.ones((3, 3)))
    if not n:
        return m
    sizes = ndimage.sum(m, lab, range(1, n + 1))
    return ndimage.binary_fill_holes(np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= frac * sizes.max()]))


def rembg_mask(rgb, k=6):
    h, w = rgb.shape[:2]
    big = Image.fromarray(rgb).resize((w * k, h * k), Image.NEAREST)
    m = np.asarray(remove(big, session=S, only_mask=True)).astype(float) / 255
    return m.reshape(h, k, w, k).mean((1, 3)) > 0.5


def grabcut_mask(x0, y0, x1, y1, pad=8, k=6):
    X0, Y0, X1, Y1 = max(0, x0 - pad), max(0, y0 - pad), min(base.shape[1], x1 + pad), min(base.shape[0], y1 + pad)
    img = np.ascontiguousarray(base[Y0:Y1, X0:X1])
    big = cv2.resize(img, None, fx=k, fy=k, interpolation=cv2.INTER_NEAREST)
    m = np.zeros(big.shape[:2], np.uint8)
    cv2.setRNGSeed(3)
    cv2.grabCut(cv2.cvtColor(big, cv2.COLOR_RGB2BGR), m, ((x0 - X0) * k, (y0 - Y0) * k, (x1 - x0) * k, (y1 - y0) * k),
                np.zeros((1, 65)), np.zeros((1, 65)), 6, cv2.GC_INIT_WITH_RECT)
    mm = ((m == 1) | (m == 3)).astype(float).reshape(img.shape[0], k, img.shape[1], k).mean((1, 3)) > 0.5
    return keep_big(mm, 1.0), img, X0, Y0


def crystal_mask(rgb):
    hsv = cv2.cvtColor(np.ascontiguousarray(rgb), cv2.COLOR_RGB2HSV_FULL).astype(float)
    h, sat, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    core = (v > 0.5) & (sat > 0.3) & (((h > 165) & (h < 215)) | ((h > 270) & (h < 335))) | ((v > 0.85) & (sat < 0.3))
    core = ndimage.binary_opening(core, np.ones((2, 2)))
    lab, n = ndimage.label(core, structure=np.ones((3, 3)))
    sizes = ndimage.sum(core, lab, range(1, n + 1)) if n else []
    core = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 25])
    lum = rgb.astype(float) @ [0.299, 0.587, 0.114]
    ring = ndimage.binary_dilation(core, np.ones((3, 3))) & ~core & (lum < 110)  # their dark outline
    m = ndimage.binary_fill_holes(core | ring)
    lab, n = ndimage.label(m, structure=np.ones((3, 3)))  # drop stray moss / glow specks around the cluster
    sizes = ndimage.sum(m, lab, range(1, n + 1)) if n else []
    return np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 60])


meta = {}
for name, (x0, y0, x1, y1) in PROPS.items():
    if name in CRYSTAL:
        img = base[y0:y1, x0:x1]
        m = crystal_mask(img)
    elif name in GRABCUT:
        m, img, x0, y0 = grabcut_mask(x0, y0, x1, y1)
    else:
        img = base[y0:y1, x0:x1]
        m = keep_big(rembg_mask(img))
    if name == "module":  # bush behind the cab roof
        yy, xx = np.mgrid[y0:y0 + m.shape[0], x0:x0 + m.shape[1]]
        m &= ~((xx < 100) & (yy < 36))
        m = keep_big(m, 1.0)
    rgba = np.dstack([img, (m * 255).astype(np.uint8)])
    ys, xs = np.nonzero(m)
    rgba = rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    Image.fromarray(rgba).save(f"{OUT}/props/{name}.png")
    meta[name] = dict(src=[x0 + int(xs.min()), y0 + int(ys.min())], size=[rgba.shape[1], rgba.shape[0]])

for name, (x0, y0, x1, y1) in DECALS.items():
    Image.fromarray(base[y0:y1, x0:x1]).save(f"{OUT}/decals/{name}.png")
    meta[name] = dict(src=[x0, y0], size=[x1 - x0, y1 - y0], decal=True)

# hero: palette from the HQ hero, motion from the GIF
hx0, hy0, hx1, hy1 = HERO_NATIVE
hq = base[hy0:hy1, hx0:hx1]
hq_mask = keep_big(rembg_mask(hq), 1.0)
pal = np.unique(hq[hq_mask].reshape(-1, 3), axis=0).astype(np.float32)
pal_lab = cv2.cvtColor(pal.astype(np.uint8)[None], cv2.COLOR_RGB2LAB)[0].astype(np.float32)
cw, ch = hx1 - hx0, hy1 - hy0
# The GIF frames reduced to native size were too soft to use (outline lost). The idle is rebuilt from the crisp HQ
# still instead, following the GIF's motion beats: breathing (head and torso 1 px down) and the head turning away
# and back (head rows mirrored about the head's own centre), 30 frames x 100 ms like the GIF.
still = np.dstack([hq, (hq_mask * 255).astype(np.uint8)])
rows = np.nonzero(hq_mask.any(1))[0]
top, bottom = rows.min(), rows.max()
HEAD = top + int(round((bottom - top + 1) * 0.40))   # head and hair: the chibi head is ~40 % of the height
WAIST = top + int(round((bottom - top + 1) * 0.70))  # above this the body breathes; legs stay planted
hcols = np.nonzero(hq_mask[top:HEAD].any(0))[0]


def pose(breathe, turned):
    f = still.copy()
    if turned:
        a, b = hcols.min(), hcols.max() + 1
        head = f[top:HEAD, a:b][:, ::-1].copy()
        f[top:HEAD] = 0
        f[top:HEAD, a:b] = head
    if breathe:
        up = f[:WAIST].copy()
        f[:WAIST] = 0
        f[1:WAIST + 1][up[:WAIST][..., 3] > 0] = up[:WAIST][up[:WAIST][..., 3] > 0]
    return f


beats = [(0, 0)] * 4 + [(1, 0)] * 4 + [(0, 0)] * 4 + [(0, 1)] * 3 + [(1, 1)] * 4 + [(0, 1)] * 3 + [(1, 0)] * 4 + [(0, 0)] * 4
cells = [pose(b, t) for b, t in beats]
Image.fromarray(np.concatenate(cells, 1)).save(OUT + "/hero-idle.png")
hq_rgba = np.dstack([hq, (hq_mask * 255).astype(np.uint8)])
Image.fromarray(hq_rgba).save(OUT + "/hero-hq-still.png")
meta["hero"] = dict(src=[hx0, hy0], cell=[cw, ch], frames=len(cells), ms=100, palette=len(pal), idle="hq-still breathe+head-turn")
json.dump(meta, open(OUT + "/parts.json", "w"), indent=1)
print(json.dumps(meta))
