"""E9: assemble Godot-captured frames into sheets (rows = 8 directions, cols = frames) and a
comparison board. Nearest-neighbour integer upscale only. Usage:
  python3 -I e9_sheets.py sheet <frames_dir> <view> <clip> <scale> <out.png>
  python3 -I e9_sheets.py board <out.png> <scale> <img1> <label1> <img2> <label2> ...
"""
import sys, os
from PIL import Image, ImageDraw

BG = (236, 234, 228, 255)
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]

def sheet(d, view, clip, scale, out):
    names = sorted(f for f in os.listdir(d) if f.startswith(f"{view}_{clip}_"))
    nf = len({n.rsplit("_", 1)[1] for n in names})
    first = Image.open(os.path.join(d, names[0]))
    w, h = first.size
    pad = 2
    S = Image.new("RGBA", ((w + pad) * nf + pad, (h + pad) * 8 + pad), BG)
    for r, dr in enumerate(DIRS):
        for c in range(nf):
            p = os.path.join(d, f"{view}_{clip}_{dr}_{c:02d}.png")
            if os.path.exists(p):
                im = Image.open(p).convert("RGBA")
                S.alpha_composite(im, (pad + c * (w + pad), pad + r * (h + pad)))
    S = S.resize((S.width * scale, S.height * scale), Image.NEAREST)
    S.convert("RGB").save(out)

def board(out, scale, items):
    ims = []
    for path, label in items:
        im = Image.open(path).convert("RGBA")
        bb = im.getchannel("A").getbbox() if im.mode == "RGBA" else None
        ims.append((im, label))
    gap = 12 * scale
    H = max(im.height for im, _ in ims) * scale
    W = sum(im.width * scale for im, _ in ims) + gap * (len(ims) + 1)
    B = Image.new("RGBA", (W, H + gap * 2 + 14), BG)
    dr = ImageDraw.Draw(B)
    x = gap
    for im, label in ims:
        big = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
        B.alpha_composite(big, (x, gap + (H - big.height)))
        dr.text((x, H + gap + 4), label, fill=(30, 30, 40, 255))
        x += big.width + gap
    B.convert("RGB").save(out)

if __name__ == "__main__":
    if sys.argv[1] == "sheet":
        sheet(sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5]), sys.argv[6])
    else:
        a = sys.argv[4:]
        board(sys.argv[2], int(sys.argv[3]), list(zip(a[0::2], a[1::2])))
