"""Reproduce a hand-authored Wren silhouette map (ASCII grid) as a native RGBA PNG.

The ASCII grid is the source of truth (pixel-map-first, code-reproduced).
This script only copies '#' cells to opaque pixels; it does not draw shapes,
resample, trace or generate anything.

usage: python render.py wren-a-v3.txt out.png
"""
import json
import sys

from PIL import Image

INK = (24, 20, 32, 255)  # silhouette colour (near-black, Gate A only)


def load_map(path):
    rows = [ln.rstrip("\n") for ln in open(path, encoding="utf-8") if not ln.startswith("#")]
    rows = [r for r in rows if r]
    w = len(rows[0])
    bad = [i for i, r in enumerate(rows) if len(r) != w or set(r) - {"#", "."}]
    if bad:
        raise SystemExit(f"malformed rows: {bad}")
    return rows


def render(rows):
    h, w = len(rows), len(rows[0])
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c == "#":
                px[x, y] = INK
    return im


if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]
    rows = load_map(src)
    im = render(rows)
    im.save(out, optimize=False)
    opaque = sum(r.count("#") for r in rows)
    ys = [y for y, r in enumerate(rows) if "#" in r]
    xs = [x for r in rows for x, c in enumerate(r) if c == "#"]
    print(json.dumps({"size": im.size, "opaque": opaque,
                      "bbox_inclusive": [min(xs), min(ys), max(xs), max(ys)],
                      "occupied_h": max(ys) - min(ys) + 1, "occupied_w": max(xs) - min(xs) + 1}))
