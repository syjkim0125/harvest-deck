"""Recover the native pixel grid of the HQ reference scene (AI-made pixel art, upscaled ~4.165x, not integer).

Fits pitch and phase per axis (colour-edge energy on grid lines), samples the median of each cell's inner
half, and snaps colours to a shared palette (k-means in CIELAB) so flat areas stay flat.
usage: python -I native_scene.py IMAGE OUT.png [--colors 96]
"""
import argparse

import cv2
import numpy as np
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("image"); ap.add_argument("out")
ap.add_argument("--colors", type=int, default=96)
ap.add_argument("--pitch", default="3.5,5.0", help="search range of the art-pixel size in image px")
a = ap.parse_args()
im = np.asarray(Image.open(a.image).convert("RGB")).astype(np.float32)
H, W = im.shape[:2]


LO, HI = map(float, a.pitch.split(","))


def fit(axis, lo=LO, hi=HI):
    s = np.abs(np.diff(im, axis=axis)).sum(2).sum(0 if axis == 1 else 1)
    idx = np.arange(len(s)) + 1.0
    best = (-1, 0, 0)
    for p in np.arange(lo, hi, 0.0025):
        z = (s * np.exp(2j * np.pi * idx / p)).sum() / s.sum()
        if abs(z) > best[0]:
            best = (abs(z), p, (np.angle(z) / (2 * np.pi) * p) % p)
    return best[1], best[2]


px, ox = fit(1)
py, oy = fit(0)
nx, ny = int((W - ox) // px), int((H - oy) // py)
out = np.zeros((ny, nx, 3), np.float32)
for j in range(ny):
    y0, y1 = oy + j * py, oy + (j + 1) * py
    ya, yb = int(round(y0 + 0.25 * py)), max(int(round(y1 - 0.25 * py)), int(round(y0 + 0.25 * py)) + 1)
    for i in range(nx):
        x0, x1 = ox + i * px, ox + (i + 1) * px
        xa, xb = int(round(x0 + 0.25 * px)), max(int(round(x1 - 0.25 * px)), int(round(x0 + 0.25 * px)) + 1)
        out[j, i] = np.median(im[ya:yb, xa:xb].reshape(-1, 3), 0)
if a.colors:
    lab = cv2.cvtColor(out.astype(np.uint8), cv2.COLOR_RGB2LAB).reshape(-1, 3).astype(np.float32)
    cv2.setRNGSeed(5)
    _, lbl, cent = cv2.kmeans(lab, a.colors, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 40, 0.3), 4,
                              cv2.KMEANS_PP_CENTERS)
    out = cv2.cvtColor(np.ascontiguousarray(cent.astype(np.uint8)[lbl.ravel()].reshape(ny, nx, 3)), cv2.COLOR_LAB2RGB)
Image.fromarray(out.astype(np.uint8)).save(a.out)
print(f"pitch {px:.4f} x {py:.4f}, phase {ox:.2f},{oy:.2f}, native {nx}x{ny}")
