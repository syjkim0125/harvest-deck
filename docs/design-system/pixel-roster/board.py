"""Review boards: for every subject, the concept crop (view only, rescaled) beside the native sprite at an
integer zoom and at 1x/2x, so each sprite is always judged against its original art.
usage: python board.py KIND OUT.png [--zoom 4] [--ids a,b]
"""
import argparse
import json
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
REFS = os.path.join(HERE, "..", "visuals", "crew-pet-ship-concepts", "refs")
BG = (236, 228, 210)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("kind"); ap.add_argument("out")
    ap.add_argument("--zoom", type=int, default=4); ap.add_argument("--ids", default="")
    ap.add_argument("--cols", type=int, default=3)
    a = ap.parse_args()
    subj = json.load(open(os.path.join(HERE, "subjects.json")))[a.kind]
    ids = set(filter(None, a.ids.split(",")))
    subj = [s for s in subj if not ids or s["id"] in ids]
    Z = a.zoom
    tiles = []
    for s in subj:
        sp = Image.open(os.path.join(HERE, "native", a.kind, s["id"] + ".png")).convert("RGBA")
        z = sp.resize((sp.width * Z, sp.height * Z), Image.NEAREST)
        ref = Image.open(os.path.join(REFS, s["sheet"])).convert("RGB").crop(tuple(s["box"]))
        ref = ref.resize((max(1, round(ref.width * z.height / ref.height)), z.height), Image.LANCZOS)
        w = ref.width + 12 + z.width + 12 + sp.width * 3 + 8
        t = Image.new("RGB", (w, z.height + 30), BG)
        d = ImageDraw.Draw(t)
        d.text((4, 2), f"{s['id']}  {sp.width}x{sp.height}", fill=(20, 20, 20))
        t.paste(ref, (0, 24))
        lay = Image.new("RGBA", z.size, BG + (255,)); lay.alpha_composite(z)
        t.paste(lay.convert("RGB"), (ref.width + 12, 24))
        x = ref.width + 12 + z.width + 12
        dark = Image.new("RGB", (sp.width * 3 + 8, z.height), (28, 24, 44))
        dark.paste(sp, (4, z.height - sp.height - sp.height * 2 - 12), sp)
        s2 = sp.resize((sp.width * 2, sp.height * 2), Image.NEAREST)
        dark.paste(s2, (4, z.height - s2.height - 4), s2)
        t.paste(dark, (x, 24))
        tiles.append(t)
    cols = a.cols
    rows = [tiles[i:i + cols] for i in range(0, len(tiles), cols)]
    W = max(sum(t.width + 16 for t in r) for r in rows) + 16
    H = sum(max(t.height for t in r) + 16 for r in rows) + 16
    b = Image.new("RGB", (W, H), (250, 246, 238))
    y = 16
    for r in rows:
        x = 16
        for t in r:
            b.paste(t, (x, y)); x += t.width + 16
        y += max(t.height for t in r) + 16
    b.save(a.out)
    print(a.out, b.size)


if __name__ == "__main__":
    main()
