"""Reproduce a hand-authored Gate B region map (letters) with a palette JSON as native RGBA PNG.
Copies cells only; no drawing, resampling or tracing.  usage: python render_b.py MAP.txt PALETTE.json OUT.png
"""
import json
import sys

from PIL import Image


def load(path):
    rows = [l.rstrip("\n") for l in open(path, encoding="utf-8") if not l.startswith("#")]
    return [r for r in rows if r]


def render(rows, pal):
    im = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
    px = im.load()
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c != ".":
                px[x, y] = tuple(pal[c]) + (255,)
    return im


if __name__ == "__main__":
    rows = load(sys.argv[1])
    pal = {k: v for k, v in json.load(open(sys.argv[2])).items() if not k.startswith("_")}
    render(rows, pal).save(sys.argv[3])
