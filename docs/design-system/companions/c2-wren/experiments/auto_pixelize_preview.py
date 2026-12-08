"""COMPARISON PREVIEW ONLY. Automatic downsample + palette reduction of the concept-sheet SD chibi.
Under PIXEL-ART-01 / CHAR-PIXEL-02 (M01, M12) this is NOT a native sprite and must not be used as one.
It exists so the user can compare 'convert an existing drawing' against hand-placed pixels.
usage: python auto_pixelize_preview.py SHEET.png OUT.png [target_height]
"""
import sys

from PIL import Image

BOX = (34, 1122, 126, 1263)  # concept sheet SD chibi #1


def main(sheet, out, th="48"):
    th = int(th)
    src = Image.open(sheet).convert("RGB").crop(BOX)
    w = round(src.width * th / src.height)
    small = src.resize((w, th), Image.BOX)
    q = small.quantize(colors=16, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")
    px = q.load()
    for y in range(q.height):
        for x in range(q.width):
            r, g, b, _ = px[x, y]
            if r > 225 and g > 215 and b > 195:  # paper background -> transparent
                px[x, y] = (0, 0, 0, 0)
    q.save(out)


if __name__ == "__main__":
    main(*sys.argv[1:])
