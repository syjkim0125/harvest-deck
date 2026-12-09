"""FormFrame `sheet` PNGs (one per direction, magenta background, frame labels on top) -> pixel sprite sheet.
rows = directions (input order), columns = animation frames. Same reduction as mesh2pixel 'cleaned':
block majority (no averaging), one shared k-means palette for the whole sheet, despeckle, 1px outline.

usage: python -I ffsheet2pixel.py OUT_PREFIX SHEET.png [SHEET.png ...] [--cell 256] [--cols 8] [--k 3] [--colors 24]
"""
import argparse, os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mesh2pixel import block_majority, palette_fit, apply_palette, despeckle, outline

ap = argparse.ArgumentParser()
ap.add_argument("out"); ap.add_argument("sheets", nargs="+")
ap.add_argument("--cell", type=int, default=256); ap.add_argument("--cols", type=int, default=8)
ap.add_argument("--k", type=int, default=3, help="block size: render px per art px")
ap.add_argument("--colors", type=int, default=24); ap.add_argument("--label", type=int, default=16)
ap.add_argument("--key", default="255,0,255")
a = ap.parse_args()
key = np.array([int(x) for x in a.key.split(",")])
cells = []   # [dir][frame] -> (rgb, mask)
for p in a.sheets:
    im = np.asarray(Image.open(p).convert("RGB")).astype(int)
    row = []
    for c in range(a.cols):
        cell = im[:a.cell, c * a.cell:(c + 1) * a.cell]
        m = np.sqrt(((cell - key) ** 2).sum(-1)) > 90
        m[:a.label] = False                      # frame label text
        row.append((cell.astype(np.uint8), m))
    cells.append(row)
U = np.any([m for row in cells for _, m in row], 0)   # one box for all -> stable pivot across frames/directions
ys, xs = np.nonzero(U)
k = a.k
y0, x0 = ys.min() // k * k, xs.min() // k * k
y1, x1 = -(-(ys.max() + 1) // k) * k, -(-(xs.max() + 1) // k) * k
rows = []
for row in cells:
    out = []
    for rgb, m in row:
        c, ca = block_majority(rgb[y0:y1, x0:x1], m[y0:y1, x0:x1], k)
        out.append(np.pad(np.dstack([c, ca.astype(np.uint8) * 255]), ((2, 2), (2, 2), (0, 0))))
    rows.append(np.concatenate(out, 1))
sheet = np.concatenate(rows, 0)
sheet = despeckle(apply_palette(sheet, palette_fit([sheet], a.colors)))
sheet = outline(sheet[..., :3], sheet[..., 3] > 0)
Image.fromarray(sheet, "RGBA").save(a.out + ".png")
Image.fromarray(sheet, "RGBA").resize((sheet.shape[1] * 3, sheet.shape[0] * 3), Image.NEAREST).save(a.out + "-x3.png")
print("ok", a.out, "frame", (y1 - y0) // k + 4, "x", (x1 - x0) // k + 4, "px")
