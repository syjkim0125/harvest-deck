"""Line-up board: all sprites at the same integer zoom on one baseline + native 1x/2x on three grounds.
usage: python lineup_board.py DIR OUT.png [zoom]"""
import sys

from PIL import Image, ImageDraw

NAMES = ["c2-wren", "c1-riko", "c3-dax", "c4-mio", "c5-haru", "c6-sage"]


def main(d, out, k="7"):
    k = int(k)
    ims = [Image.open(f"{d}/{n}.png").convert("RGBA") for n in NAMES]
    H = max(i.height for i in ims)
    W = sum(i.width * k + 16 for i in ims) + 16
    tile_w = sum(i.width * 3 + 12 for i in ims) + 20
    b = Image.new("RGB", (max(W, 3 * (tile_w + 10) + 20), 30 + H * k + 30 + H * 2 + 40), (236, 228, 210))
    dr = ImageDraw.Draw(b)
    x = 16
    for n, i in zip(NAMES, ims):
        z = i.resize((i.width * k, i.height * k), Image.NEAREST)
        b.paste(z, (x, 24 + (H - i.height) * k), z)
        dr.text((x, 6), f"{n} {i.width}x{i.height}", fill=(30, 30, 30))
        x += z.width + 16
    y = 30 + H * k + 20
    x = 16
    for bgc in [(236, 228, 210), (60, 110, 90), (28, 24, 44)]:
        t = Image.new("RGB", (tile_w, H * 2 + 16), bgc)
        tx = 8
        for i in ims:
            t.paste(i, (tx, H * 2 + 8 - i.height), i)
            tx += i.width + 4
        for i in ims:
            z = i.resize((i.width * 2, i.height * 2), Image.NEAREST)
            t.paste(z, (tx, H * 2 + 8 - z.height), z)
            tx += z.width + 4
        b.paste(t, (x, y))
        x += tile_w + 10
    b.save(out)
    print(out, b.size)


if __name__ == "__main__":
    main(*sys.argv[1:])
