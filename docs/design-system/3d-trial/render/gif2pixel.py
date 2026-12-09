"""E6: AnimatedDrawings GIF -> N pixel frames (same reduction as mesh2pixel 'cleaned': block majority,
shared k-means palette, despeckle, 1px outline). No smoothing filters.

usage: python -I gif2pixel.py IN.gif OUT_PREFIX [--frames 8] [--h 96] [--colors 20] [--start 0] [--end -1]
"""
import argparse, os, sys
import numpy as np
from PIL import Image, ImageSequence
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mesh2pixel import block_majority, palette_fit, apply_palette, despeckle, outline

ap = argparse.ArgumentParser()
ap.add_argument("gif"); ap.add_argument("out")
ap.add_argument("--frames", type=int, default=8); ap.add_argument("--h", type=int, default=96)
ap.add_argument("--colors", type=int, default=20)
ap.add_argument("--start", type=int, default=0); ap.add_argument("--end", type=int, default=-1)
a = ap.parse_args()
fr = [np.asarray(f.convert("RGBA")) for f in ImageSequence.Iterator(Image.open(a.gif))]
fr = fr[a.start:(a.end if a.end > 0 else len(fr))]
pick = [fr[int(i * len(fr) / a.frames)] for i in range(a.frames)]
alpha = [(p[..., 3] > 128) & ~((p[..., :3] > 245).all(-1)) for p in pick]
U = np.any(alpha, 0)
ys, xs = np.nonzero(U)
y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
k = max(1, int(np.ceil((y1 - y0) / a.h)))
cells = []
for p, m in zip(pick, alpha):
    H = ((y1 - y0 + k - 1) // k) * k; W = ((x1 - x0 + k - 1) // k) * k
    rgb = np.zeros((H, W, 3), np.uint8); A = np.zeros((H, W), bool)
    rgb[:y1 - y0, :x1 - x0] = p[y0:y1, x0:x1, :3]; A[:y1 - y0, :x1 - x0] = m[y0:y1, x0:x1]
    c, ca = block_majority(rgb, A, k)
    cells.append(np.dstack([c, ca.astype(np.uint8) * 255]))
pad = 4
cells = [np.pad(c, ((pad, pad), (pad, pad), (0, 0))) for c in cells]
sheet = np.concatenate(cells, 1)
sheet = despeckle(apply_palette(sheet, palette_fit([sheet], a.colors)))
sheet = outline(sheet[..., :3], sheet[..., 3] > 0)
Image.fromarray(sheet, "RGBA").save(a.out + ".png")
Image.fromarray(sheet, "RGBA").resize((sheet.shape[1] * 4, sheet.shape[0] * 4), Image.NEAREST).save(a.out + "-x4.png")
print("ok", a.out, "cell", k, "px ->", cells[0].shape[:2])
