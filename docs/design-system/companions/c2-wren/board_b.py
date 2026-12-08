"""Gate B board: concept identity crop | flat 8x | grayscale 8x | silhouette-equality check | native 1x-4x on three grounds.
usage: python board_b.py SHEET.png MAP_B.txt PALETTE.json SILHOUETTE_A.txt OUT.png
"""
import json
import sys

from PIL import Image, ImageDraw, ImageOps

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from render_b import load, render  # noqa: E402

BG = (244, 238, 226)
ID_BOX = (560, 30, 760, 450)


def main(sheet, mp, palp, silp, out):
    rows = load(mp)
    pal = {k: v for k, v in json.load(open(palp)).items() if not k.startswith("_")}
    sil = load(silp)
    same = all((a != ".") == (b == "#") for ra, rb in zip(rows, sil) for a, b in zip(ra, rb))
    im = render(rows, pal)
    w, h = im.size
    S = 8
    z = im.resize((w * S, h * S), Image.NEAREST)
    gray = ImageOps.grayscale(im.convert("RGB")).convert("RGBA")
    gray.putalpha(im.getchannel("A"))
    gz = gray.resize((w * S, h * S), Image.NEAREST)
    ref = Image.open(sheet).convert("RGB").crop(ID_BOX)
    ref = ref.resize((round(ref.width * h * S / ref.height), h * S), Image.LANCZOS)
    tile_h = h * 4 + 40
    W = 40 + ref.width + 30 + (w * S + 30) * 2 + 20
    board = Image.new("RGB", (max(W, 3 * (w * 10 + 70) + 40), 60 + h * S + 50 + tile_h + 20), BG)
    d = ImageDraw.Draw(board)
    d.text((20, 10), f"WREN Gate B {mp.rsplit('/',1)[-1]}  flat masses, no shading. silhouette identical to {silp.rsplit('/',1)[-1]}: {same}", fill=(20, 20, 20))
    x = 40
    for label, p in [("A identity: concept turnaround (view only)", ref), ("B flat colour 8x", z), ("C grayscale 8x (value separation)", gz)]:
        lay = Image.new("RGBA", p.size, BG + (255,))
        lay.alpha_composite(p.convert("RGBA"))
        board.paste(lay.convert("RGB"), (x, 60))
        d.text((x, 40), label, fill=(20, 20, 20))
        x += p.width + 30
    ty = 60 + h * S + 40
    d.text((20, ty - 16), "D native 1x / 2x / 3x / 4x nearest on light, green, dark", fill=(20, 20, 20))
    tx = 20
    for bgc in [(236, 228, 210), (60, 110, 90), (28, 24, 44)]:
        tw = 20 + w * 10 + 50
        tile = Image.new("RGB", (tw, tile_h), bgc)
        sx = 10
        for sc in (1, 2, 3, 4):
            zz = im.resize((w * sc, h * sc), Image.NEAREST)
            tile.paste(zz, (sx, tile_h - 10 - zz.height), zz)
            sx += zz.width + 10
        board.paste(tile, (tx, ty))
        tx += tw + 10
    board.save(out)
    print(out, board.size, "silhouette_identical", same)


if __name__ == "__main__":
    main(*sys.argv[1:])
