"""Gate A comparison board, v2 (quarter-view candidates, WREN-A-V6+). Review aid only.

Panel A shows the Wren concept sheet crop (identity, repo file). An optional style
reference crop (user-provided screenshot, NOT stored in the public repo) can be added
for a local/scratch board only. Dashed lines = proportion ratios read by eye from the
style reference (numbers only, stored in the ratio JSON). Nothing is traced or
downsampled into the sprite.

usage: python board2.py WREN_SHEET.png MAP.txt LANDMARKS.json RATIOS.json OUT.png [STYLE_REF x0 y0 x1 y1]
"""
import json
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from render import load_map, render  # noqa: E402

ID_BOX = (560, 30, 760, 450)  # concept sheet: front turnaround figure (identity/costume)
S = 8
BG = (244, 238, 226)
COL = [(230, 60, 60), (240, 150, 30), (200, 60, 200), (60, 180, 90), (120, 90, 220),
       (220, 90, 140), (90, 140, 140), (30, 30, 30)]


def fit_h(im, h):
    return im.resize((max(1, round(im.width * h / im.height)), h), Image.LANCZOS)


def main(sheet, map_path, lm_path, ratio_path, out, style=None, *box):
    rows = load_map(map_path)
    cand = render(rows)
    lm = json.load(open(lm_path))
    ratios = json.load(open(ratio_path))["ratios"]
    occ = [y for y, r in enumerate(rows) if "#" in r]
    top, bot = min(occ), max(occ)
    ch = bot - top + 1
    disp = ch * S
    candz = cand.resize((cand.width * S, cand.height * S), Image.NEAREST)
    panels = [("A identity: concept sheet turnaround (view only)",
               fit_h(Image.open(sheet).convert("RGB").crop(ID_BOX), disp))]
    if style:
        panels.append(("A2 style/proportion ref (scratch only, not in repo)",
                       fit_h(Image.open(style).convert("RGB").crop(tuple(map(int, box))), disp)))
    W = 40 + sum(p.width + 30 for _, p in panels) + 2 * (candz.width + 30) + 20
    tile_h = 60 + cand.height * 4
    H = 70 + candz.height + 50 + tile_h + 30
    board = Image.new("RGB", (max(W, 3 * (cand.width * 8 + 60) + 40), H), BG)
    d = ImageDraw.Draw(board)
    d.text((20, 10), f"WREN Gate A {map_path.rsplit('/', 1)[-1]}  canvas {cand.width}x{cand.height}, occupied h {ch}px, "
                     f"equal display height {disp}px. dashed = ratio lines read from style ref", fill=(20, 20, 20))
    x = 40
    y0 = 60 + top * S
    for label, p in panels:
        board.paste(p, (x, y0))
        d.text((x, 40), label, fill=(20, 20, 20))
        x += p.width + 30
    # candidate with own landmarks (solid) and style ratios (dashed)
    layer = Image.new("RGBA", candz.size, BG + (255,))
    layer.alpha_composite(candz)
    board.paste(layer.convert("RGB"), (x, 60))
    for i, (k, v) in enumerate(lm.items()):
        yy = 60 + v * S + S // 2
        d.line([(x, yy), (x + candz.width, yy)], fill=COL[i % len(COL)])
        d.text((x + candz.width + 2, yy - 5), k, fill=COL[i % len(COL)])
    for i, (k, r) in enumerate(ratios.items()):
        yy = y0 + round(r * disp)
        for xx in range(x, x + candz.width, 10):
            d.line([(xx, yy), (xx + 5, yy)], fill=COL[i % len(COL)])
    d.text((x, 40), "B candidate 8x", fill=(20, 20, 20))
    x += candz.width + 70
    g = Image.new("RGBA", candz.size, (255, 255, 255, 255))
    gd = ImageDraw.Draw(g)
    for gx in range(0, candz.width, S):
        gd.line([(gx, 0), (gx, candz.height)], fill=(150, 150, 230, 255) if gx // S % 5 == 0 else (205, 205, 205, 255))
    for gy in range(0, candz.height, S):
        gd.line([(0, gy), (candz.width, gy)], fill=(150, 150, 230, 255) if gy // S % 5 == 0 else (205, 205, 205, 255))
    g.alpha_composite(candz)
    board.paste(g.convert("RGB"), (x, 60))
    d.text((x, 40), "C 8x grid", fill=(20, 20, 20))
    # native strip
    ty = 70 + candz.height + 40
    d.text((20, ty - 16), "D native 1x / 2x / 3x / 4x on light, mid, dark (light ink on dark)", fill=(20, 20, 20))
    tx = 20
    for bgc in [(236, 228, 210), (60, 110, 90), (28, 24, 44)]:
        src = cand
        if sum(bgc) < 300:
            src = Image.new("RGBA", cand.size, (236, 228, 210, 255))
            src.putalpha(cand.getchannel("A"))
        tw = 20 + cand.width * 10 + 40
        tile = Image.new("RGB", (tw, tile_h), bgc)
        sx = 10
        for sc in (1, 2, 3, 4):
            z = src.resize((cand.width * sc, cand.height * sc), Image.NEAREST)
            tile.paste(z, (sx, tile_h - 10 - z.height), z)
            sx += z.width + 8
        board.paste(tile, (tx, ty))
        tx += tw + 10
    if tx > board.width:
        nb = Image.new("RGB", (tx, H), BG)
        nb.paste(board, (0, 0))
        board = nb
    board.save(out)
    print(out, board.size)


if __name__ == "__main__":
    main(*sys.argv[1:])
