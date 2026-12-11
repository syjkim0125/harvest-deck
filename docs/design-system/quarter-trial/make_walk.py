"""Quarter-view Veyra trial: a 6-frame walk for the HQ hero, built by moving whole pixels of the crisp still.

No walk exists in the reference, so the walk is made like a hand-animated sprite: the legs are split at the
middle column; a lifted leg bends (shin rows removed, foot raised 1-2 px); the body drops 1 px on the contact
frames; the hand opposite the lifted leg swings up 1 px. Nothing is redrawn or invented.
usage: python3 make_walk.py HERO_STILL.png OUT.png [--scale N] [--hip 0.73]
--scale multiplies every pixel offset (for a sprite drawn with finer pixels, e.g. 2 for a half-grid sprite).
"""
import sys

import numpy as np
from PIL import Image

import argparse

ap = argparse.ArgumentParser()
ap.add_argument("still"); ap.add_argument("out")
ap.add_argument("--scale", type=int, default=1)
ap.add_argument("--hip", type=float, default=0.73)
args = ap.parse_args()
Z = args.scale
still = np.asarray(Image.open(args.still).convert("RGBA"))
H, W = still.shape[:2]
op = still[..., 3] > 0
rows = np.nonzero(op.any(1))[0]
top, bottom = rows.min(), rows.max()
HIP = top + int(round((bottom - top + 1) * args.hip))  # first leg row (below the shorts / coat)
SHIN = HIP + 4 * Z                                     # rows removed here when a leg bends
cols = np.nonzero(op[HIP:].any(0))[0]
MID = int(round((cols.min() + cols.max() + 1) / 2))  # split between the two legs
HAND = HIP - 6 * Z                                   # lower arm rows: HAND..HIP-1, outer columns only
body_cols = np.nonzero(op[top:HIP].any(0))[0]
ARM_W = 4 * Z


def leg(side, lift):
    out = np.zeros_like(still)
    part = still.copy()
    keep = np.zeros((H, W), bool)
    keep[HIP:] = True
    if side == "L":
        keep[:, MID:] = False
    else:
        keep[:, :MID] = False
    part[~keep] = 0
    if lift:
        part = np.concatenate([part[:SHIN], part[SHIN + lift:], np.zeros((lift, W, 4), np.uint8)], 0)
    out[:] = part
    return out


def body(drop, swing):
    part = still.copy()
    part[HIP:] = 0
    if swing:  # the hand on that side swings up one pixel
        a, b = (body_cols.min(), body_cols.min() + ARM_W) if swing == "L" else (body_cols.max() + 1 - ARM_W, body_cols.max() + 1)
        seg = part[HAND:HIP, a:b].copy()
        part[HAND:HIP, a:b] = 0
        part[HAND - Z:HIP - Z, a:b][seg[..., 3] > 0] = seg[seg[..., 3] > 0]
    if drop:
        part = np.concatenate([np.zeros((drop, W, 4), np.uint8), part[:-drop]], 0)
    return part


def over(dst, src):
    m = src[..., 3] > 0
    dst[m] = src[m]
    return dst


# (left lift, right lift, body drop, hand swing)
BEATS = [(2, 0, 1, "R"), (1, 0, 0, "R"), (0, 0, 0, None), (0, 2, 1, "L"), (0, 1, 0, "L"), (0, 0, 0, None)]
frames = []
BEATS = [(l * Z, r * Z, d * Z, w) for l, r, d, w in BEATS]
for ll, rl, drop, swing in BEATS:
    f = np.zeros_like(still)
    over(f, leg("L", ll))
    over(f, leg("R", rl))
    over(f, body(drop, swing))
    frames.append(f)
Image.fromarray(np.concatenate(frames, 1)).save(args.out)
print("walk", len(frames), "frames, hip", HIP, "mid", MID, "cell", W, H)
