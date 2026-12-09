"""Comparison board: one row per subject.
concept (reference) | current pixel-roster sprite | each experiment's best frame, all at the same integer scale.

usage: python -I compare_board.py OUT.png --scale 3 --row NAME CONCEPT ROSTER [LABEL=PNG[@x0,y0,x1,y1]] ...
       (a PNG with @box is cropped to that native box first, e.g. one cell of a sheet)
"""
import argparse
from PIL import Image, ImageDraw

ap = argparse.ArgumentParser()
ap.add_argument("out"); ap.add_argument("--scale", type=int, default=3)
ap.add_argument("--row", nargs="+", action="append", required=True)
a = ap.parse_args()
BG = (236, 235, 228, 255); S = a.scale; PAD = 16; TH = 220
rows = []
for r in a.row:
    name, concept, roster, *rest = r
    cells = [("concept", Image.open(concept).convert("RGBA"), True), ("pixel-roster (now)", Image.open(roster).convert("RGBA"), False)]
    for item in rest:
        lab, path = item.split("=", 1)
        box = None
        if "@" in path:
            path, b = path.split("@"); box = tuple(int(x) for x in b.split(","))
        im = Image.open(path).convert("RGBA")
        if box:
            im = im.crop(box)
        cells.append((lab, im, False))
    out = []
    for lab, im, is_concept in cells:
        if is_concept:
            im = im.copy(); im.thumbnail((TH, TH))       # reference only: smooth thumbnail is fine here
        else:
            bb = im.getbbox() or (0, 0, 1, 1); im = im.crop(bb)
            im = im.resize((im.width * S, im.height * S), Image.NEAREST)
        out.append((lab, im))
    rows.append((name, out))
W = max(sum(im.width + PAD for _, im in out) + PAD for _, out in rows)
H = sum(max(im.height for _, im in out) + 40 for _, out in rows) + PAD
board = Image.new("RGBA", (W, H), BG); d = ImageDraw.Draw(board)
y = PAD
for name, out in rows:
    h = max(im.height for _, im in out); x = PAD
    for lab, im in out:
        board.alpha_composite(im, (x, y + 18 + h - im.height))
        d.text((x, y), (name + " | " if x == PAD else "") + lab, fill=(40, 40, 40, 255))
        x += im.width + PAD
    y += h + 40
board.convert("RGB").save(a.out)
print("board", board.size)
