"""Board: Gemini source crop | raw grid | cleanup steps, all at equal display height, plus 1x row on 3 grounds.
usage: python compare_cleanup.py SRC.png RAW.json OUT.png MAP1.txt PAL1.json [MAP2.txt PAL2.json ...]"""
import json
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, __file__.rsplit("/", 2)[0])
from render_b import load, render  # noqa: E402

BG = (244, 238, 226)


def main(src, rawj, out, *pairs):
    meta = json.load(open(rawj))
    P = meta["block"]; ox, oy = meta["offset"]; x0, y0, x1, y1 = meta["crop"]
    s = Image.open(src).convert("RGB").crop((int(ox + x0 * P), int(oy + y0 * P), int(ox + (x1 + 1) * P), int(oy + (y1 + 1) * P)))
    ims = [("Gemini source (crop)", s)]
    for i in range(0, len(pairs), 2):
        pal = {k: v for k, v in json.load(open(pairs[i + 1])).items() if not k.startswith("_")}
        ims.append((pairs[i].rsplit("/", 1)[-1], render(load(pairs[i]), pal)))
    h = ims[1][1].height; Z = 10
    D = h * Z
    tiles = [(n, im.resize((round(im.width * D / im.height), D), Image.NEAREST)) for n, im in ims]
    W = 20 + sum(t.width + 30 for _, t in tiles)
    board = Image.new("RGB", (max(W, 900), 40 + D + 40 + h * 3 + 40), BG)
    d = ImageDraw.Draw(board)
    x = 20
    for n, t in tiles:
        lay = Image.new("RGBA", t.size, BG + (255,)); lay.alpha_composite(t.convert("RGBA"))
        board.paste(lay.convert("RGB"), (x, 34)); d.text((x, 14), n, fill=(20, 20, 20)); x += t.width + 30
    y = 34 + D + 30; x = 20
    for bgc in [(236, 228, 210), (60, 110, 90), (28, 24, 44)]:
        tile = Image.new("RGB", (len(ims) * (ims[1][1].width * 3 + 20) + 20, h * 3 + 20), bgc); tx = 10
        for n, im in ims[1:]:
            for sc in (1, 2):
                z = im.resize((im.width * sc, im.height * sc), Image.NEAREST); tile.paste(z, (tx, h * 3 + 10 - z.height), z); tx += z.width + 6
        board.paste(tile, (x, y)); x += tile.width + 10
    board.save(out); print(out, board.size)


if __name__ == "__main__":
    main(*sys.argv[1:])
