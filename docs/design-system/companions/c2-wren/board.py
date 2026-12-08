"""Comparison board for Wren Gate A candidates (review aid, not a sprite generator).

The reference crop is only rescaled for side-by-side viewing at equal display
height. Nothing from the reference is traced, thresholded or downsampled into
the sprite; the sprite comes only from the hand-authored ASCII map.

usage: python board.py REF.png CANDIDATE_MAP.txt LANDMARKS.json OUT.png [PREV_MAP.txt]
"""
import json
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from render import load_map, render  # noqa: E402

# Reference: concept sheet SD row, first standing chibi (manual crop box, sheet px).
REF_BOX = (34, 1122, 126, 1263)
# Landmarks read by eye from the enlarged reference grid (sheet y px). Manual readings.
REF_LM = {"top": 1126, "goggle_bottom": 1157, "eye": 1173, "chin": 1187, "shoulder": 1195,
          "scarf_bottom": 1205, "belt_hand": 1222, "crotch": 1232, "boot_top": 1240, "ground": 1259}
COLORS = {"top": (230, 60, 60), "goggle_bottom": (240, 150, 30), "eye": (40, 170, 220),
          "chin": (200, 60, 200), "shoulder": (60, 180, 90), "scarf_bottom": (240, 200, 0),
          "belt_hand": (120, 90, 220), "crotch": (220, 90, 140), "boot_top": (90, 140, 140),
          "ground": (30, 30, 30)}
S = 8  # nearest integer zoom for the candidate
BG = (244, 238, 226)


def lm_lines(img, ys, x0, x1, dash=False):
    d = ImageDraw.Draw(img)
    for k, y in ys.items():
        c = COLORS[k]
        if dash:
            for x in range(x0, x1, 10):
                d.line([(x, y), (min(x + 5, x1), y)], fill=c, width=1)
        else:
            d.line([(x0, y), (x1, y)], fill=c, width=1)


def main(ref_path, map_path, lm_path, out, prev_path=None):
    rows = load_map(map_path)
    cand = render(rows)
    lm = json.load(open(lm_path))  # candidate landmark rows (manual), pixel row index
    occ = [y for y, r in enumerate(rows) if "#" in r]
    top, bot = min(occ), max(occ)
    ch = bot - top + 1
    disp_h = ch * S

    ref = Image.open(ref_path).convert("RGB").crop(REF_BOX)
    ref_ch = REF_LM["ground"] - REF_LM["top"] + 1
    k = disp_h / ref_ch
    refz = ref.resize((round(ref.width * k), round(ref.height * k)), Image.LANCZOS)
    ref_off = round((REF_LM["top"] - REF_BOX[1]) * k)

    candz = cand.resize((cand.width * S, cand.height * S), Image.NEAREST)
    W = 40 + refz.width + 30 + candz.width + 30 + candz.width + 40
    H = 60 + max(refz.height, candz.height) + 40 + 360
    board = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(board)
    d.text((20, 10), f"WREN Gate A  {map_path.rsplit('/', 1)[-1]}  canvas {cand.width}x{cand.height}, "
                     f"occupied h {ch}px  |  equal display height {disp_h}px  |  ref = sheet SD chibi #1 (view only)",
           fill=(20, 20, 20))
    # Panel A: reference + landmarks
    ax, ay = 40, 60 + (top * S) - ref_off
    board.paste(refz, (ax, ay))
    lm_lines(board, {kk: ay + ref_off + round((v - REF_LM["top"]) * k) for kk, v in REF_LM.items()},
             ax, ax + refz.width)
    d.text((ax, 40), "A  reference (rescaled for viewing)", fill=(20, 20, 20))
    # Panel B: candidate + own landmarks (solid) + reference ratio lines (dashed)
    bx, by = ax + refz.width + 30, 60
    layer = Image.new("RGBA", candz.size, BG + (255,))
    layer.alpha_composite(candz)
    board.paste(layer.convert("RGB"), (bx, by))
    lm_lines(board, {kk: by + v * S + S // 2 for kk, v in lm.items() if kk in COLORS}, bx, bx + candz.width)
    ratio = {kk: by + top * S + round((v - REF_LM["top"]) / ref_ch * disp_h) for kk, v in REF_LM.items()}
    lm_lines(board, ratio, bx, bx + candz.width, dash=True)
    d.text((bx, 40), "B  candidate 8x: solid=own landmarks, dashed=ref ratio", fill=(20, 20, 20))
    # Panel C: candidate 8x with pixel grid (contour/stair rhythm review)
    cx = bx + candz.width + 30
    g = Image.new("RGBA", candz.size, (255, 255, 255, 255))
    g.alpha_composite(candz)
    gd = ImageDraw.Draw(g)
    for x in range(0, candz.width, S):
        gd.line([(x, 0), (x, candz.height)], fill=(200, 200, 200, 255) if (x // S) % 5 else (150, 150, 230, 255))
    for y in range(0, candz.height, S):
        gd.line([(0, y), (candz.width, y)], fill=(200, 200, 200, 255) if (y // S) % 5 else (150, 150, 230, 255))
    board.paste(g.convert("RGB"), (cx, 60))
    d.text((cx, 40), "C  8x pixel grid (every 5th line blue)", fill=(20, 20, 20))

    # Bottom strip: native 1x / 2x / 3x on light, mid, dark backgrounds + ref at same small height
    y0 = 60 + max(refz.height, candz.height) + 40
    d.text((20, y0 - 18), "D  native 1x, 2x, 3x (nearest) on light / mid / dark  +  reference shrunk to same height (view only)",
           fill=(20, 20, 20))
    bgs = [(236, 228, 210), (120, 110, 130), (28, 24, 44)]
    small_ref = ref.resize((max(1, round(ref.width * ch / ref_ch)), max(1, round(ref.height * ch / ref_ch))), Image.LANCZOS)
    tiles_w = 20 + 3 * (20 + cand.width * 6 + 36 + small_ref.width * 3 + 20 + 10)
    if tiles_w > board.width:
        nb = Image.new("RGB", (tiles_w, H), BG)
        nb.paste(board, (0, 0))
        board = nb
    x = 20
    for bgc in bgs:
        tile_w = 20 + cand.width + 12 + cand.width * 2 + 12 + cand.width * 3 + 12 + small_ref.width * 3 + 20
        tile = Image.new("RGB", (tile_w, 340), bgc)
        tx = 20
        src = cand
        if sum(bgc) < 200:  # dark ground: show the same mask in a light ink so it stays visible
            src = Image.new("RGBA", cand.size, (236, 228, 210, 255))
            src.putalpha(cand.getchannel("A"))
        for sc in (1, 2, 3):
            z = src.resize((cand.width * sc, cand.height * sc), Image.NEAREST)
            tile.paste(z, (tx, 330 - z.height), z)
            tx += z.width + 12
        sr = small_ref.resize((small_ref.width * 3, small_ref.height * 3), Image.NEAREST)
        tile.paste(sr, (tx, 330 - sr.height))
        board.paste(tile, (x, y0))
        x += tile_w + 10
    if x > board.width:
        nb = Image.new("RGB", (x + 10, H), BG)
        nb.paste(board, (0, 0))
        board = nb
    board.save(out)
    print(out, board.size)


if __name__ == "__main__":
    main(*sys.argv[1:])
