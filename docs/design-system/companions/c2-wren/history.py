"""Before/after board: every Wren Gate A iteration at equal height, 1x and 4x (review aid).

usage: python history.py OUT.png wren-a-v1.txt wren-a-v2.txt ...
"""
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from render import load_map, render  # noqa: E402

BG = (244, 238, 226)


def main(out, *maps):
    ims = [(m.rsplit("/", 1)[-1].replace(".txt", ""), render(load_map(m))) for m in maps]
    w, h = ims[0][1].size
    col = w * 4 + 24
    board = Image.new("RGB", (20 + col * len(ims), 40 + h * 4 + 30 + h + 30), BG)
    d = ImageDraw.Draw(board)
    for i, (name, im) in enumerate(ims):
        x = 20 + i * col
        d.text((x, 12), name, fill=(20, 20, 20))
        z = im.resize((w * 4, h * 4), Image.NEAREST)
        board.paste(z, (x, 34), z)
        board.paste(im, (x, 34 + h * 4 + 24), im)
    d.text((20, board.height - 14), "top: 4x nearest  |  bottom: native 1x  |  same canvas and ground row for all versions",
           fill=(20, 20, 20))
    board.save(out)
    print(out, board.size)


if __name__ == "__main__":
    main(*sys.argv[1:])
