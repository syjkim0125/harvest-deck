"""2D test: a run from walk frames by whole-pixel moves only — forward lean (rows above the waist shift toward
the facing side), 2 px bounce on passing frames, shorter frame time.
usage: python -I make_run.py WALK_SHEET.png OUT_PREFIX --frames 4 --waist ROW [--lean 2] [--bounce 2] [--facing right]"""
import argparse
import numpy as np
from PIL import Image
ap = argparse.ArgumentParser()
ap.add_argument("sheet"); ap.add_argument("out"); ap.add_argument("--frames", type=int, default=4)
ap.add_argument("--waist", type=int, required=True); ap.add_argument("--lean", type=int, default=2)
ap.add_argument("--bounce", type=int, default=2); ap.add_argument("--facing", default="right")
a = ap.parse_args()
S = np.asarray(Image.open(a.sheet).convert("RGBA")); W = S.shape[1] // a.frames; H = S.shape[0]
d = 1 if a.facing == "right" else -1
out = []
for i in range(a.frames):
    f = S[:, i * W:(i + 1) * W]
    C = np.zeros((H + a.bounce + 2, W + abs(a.lean) + 2, 4), np.uint8)
    up = a.bounce if i % 2 == 1 else 0
    ox = 1 + (0 if d > 0 else abs(a.lean))
    C[1 + a.bounce - up + a.waist:1 + a.bounce - up + H, ox:ox + W] = f[a.waist:]          # legs
    lean = a.lean * d
    for k in range(1, a.waist + 1):                                                   # upper body, drawn over
        y = a.waist - k
        dx = round(lean * min(1.0, k / 12))                                           # lean grows up the body
        row = f[y]; m = row[:, 3] > 0; xs = np.nonzero(m)[0]
        C[1 + a.bounce - up + y, xs + ox + dx] = row[m]
    out.append(C)
sheet = np.concatenate(out, 1)
Image.fromarray(sheet, "RGBA").save(a.out + ".png")
bg = (236, 235, 228, 255); gif = []
for c in out:
    im = Image.fromarray(c, "RGBA").resize((c.shape[1] * 4, c.shape[0] * 4), Image.NEAREST)
    g = Image.new("RGBA", im.size, bg); g.alpha_composite(im); gif.append(g.convert("P", palette=Image.ADAPTIVE))
gif[0].save(a.out + ".gif", save_all=True, append_images=gif[1:], duration=95, loop=0, disposal=2)
big = Image.fromarray(sheet, "RGBA").resize((sheet.shape[1] * 4, sheet.shape[0] * 4), Image.NEAREST)
g = Image.new("RGBA", big.size, bg); g.alpha_composite(big); g.convert("RGB").save(a.out + "-x4.png")
print("ok", a.out)
