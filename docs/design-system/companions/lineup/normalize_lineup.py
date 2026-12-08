"""Normalise a Gemini party line-up to ONE shared pixel grid and ONE shared palette.

Why: Gemini drew the six companions at different internal pixel sizes (proper-pixel-art
auto-detect found cell sizes from ~9.5 to ~19 source px). Every character is re-sampled on the
same fixed grid (CELL source px per native pixel) so all share an identical pixel size.
Per cell: dominant colour (mode of the centre area after 5-bit rounding). Shared palette:
greedy merge of colours closer than MERGE (sum of |dRGB|) across all six. Isolated single
cells (0 same-colour 4-neighbours, >=3 neighbours agree, not outline) are replaced.
Inside skin-dominant cells, eye/mouth pixels (lum < EYE_LUM) covering >= EYE_FRAC of the cell win, so faces survive downsampling.
Detached islands (not 8-connected to the main body) are dropped.
This is a cleanup starting point; faces/details still need hand review.
usage: python normalize_lineup.py LINEUP.png OUTDIR [CELL] [MERGE]
"""
import json
import sys
from collections import Counter

import numpy as np
from PIL import Image

SEGS = [("c2-wren", 30, 410), ("c1-riko", 459, 877), ("c3-dax", 901, 1331),
        ("c4-mio", 1364, 1774), ("c5-haru", 1804, 2192), ("c6-sage", 2199, 2710)]
Y0, Y1 = 300, 1260
DARK_LUM, DARK_FRAC = 60, 2.0  # global dark rule disabled (2.0 > 1): it muddied hair/clothes in trials
EYE_LUM, EYE_FRAC = 120, 0.25  # inside skin cells only: keep eye/mouth colour when it covers >=25% of the cell


def sample(a, cell, ox, oy):
    h, w = a.shape[:2]
    ny, nx = int((h - oy) // cell), int((w - ox) // cell)
    q = max(2, int(cell * 0.3))
    r = int(cell / 2)
    out = np.zeros((ny, nx, 3), int)
    alpha = np.zeros((ny, nx), bool)
    for j in range(ny):
        for i in range(nx):
            cx, cy = int(ox + (i + .5) * cell), int(oy + (j + .5) * cell)
            full = a[cy - r:cy + r, cx - r:cx + r].reshape(-1, 3)
            lum = full.mean(1)
            darkf = (lum < DARK_LUM).mean()
            if darkf >= DARK_FRAC and not (full.min(1) > 232).mean() > 0.5:
                out[j, i] = full[lum < DARK_LUM].mean(0).round().astype(int)
                alpha[j, i] = True
                continue
            blk = a[cy - q:cy + q, cx - q:cx + q].reshape(-1, 3)
            keys = [tuple(v) for v in (blk >> 3)]
            k, n = Counter(keys).most_common(1)[0]
            mem = blk[[kk == k for kk in keys]]
            col = mem.mean(0).round().astype(int)
            r_, g_, b_ = col
            if r_ > 200 and g_ > 150 and b_ > 110 and r_ - b_ > 40:  # skin-dominant cell
                featm = lum < EYE_LUM
                if featm.mean() >= EYE_FRAC:
                    col = full[featm].mean(0).round().astype(int)
            out[j, i] = col
            alpha[j, i] = not (col.min() > 232)  # white paper -> transparent
    return out, alpha


def best_offset(a, cell):
    best = None
    for ox in np.arange(0, cell, cell / 6):
        for oy in np.arange(0, cell, cell / 6):
            xs = (np.arange(ox + cell / 2, a.shape[1], cell)).astype(int)
            ys = (np.arange(oy + cell / 2, a.shape[0], cell)).astype(int)
            c = a[np.ix_(ys, xs)]
            xr = np.clip(xs + int(cell / 3), 0, a.shape[1] - 1)
            e = np.abs(a[np.ix_(ys, xr)] - c).sum()
            if best is None or e < best[0]:
                best = (e, ox, oy)
    return best[1], best[2]


def main(src, outdir, cell="15", merge="30"):
    cell, merge = float(cell), int(merge)
    im = np.asarray(Image.open(src).convert("RGB")).astype(int)
    sprites = {}
    for name, x0, x1 in SEGS:
        a = im[Y0:Y1, max(0, x0 - 20):x1 + 20]
        ox, oy = best_offset(a, cell)
        col, al = sample(a, cell, ox, oy)
        sprites[name] = [col, al, (float(ox), float(oy))]
    cnt = Counter()
    for col, al, _ in sprites.values():
        cnt.update(tuple(v) for v in col[al])
    pal = []
    for c, _ in cnt.most_common():
        c = np.array(c)
        if not any(np.abs(c - p).sum() < merge for p in pal):
            pal.append(c)
    pal = np.array(pal)
    meta = {"cell_source_px": cell, "merge": merge, "palette": pal.tolist(), "sprites": {}}
    for name, (col, al, off) in sprites.items():
        idx = np.abs(col[:, :, None, :] - pal[None, None]).sum(3).argmin(2)
        idx[~al] = -1
        H, W = idx.shape
        src_idx = idx.copy()
        dark = int(np.argmin(pal.sum(1)))
        fixes = 0
        for y in range(H):
            for x in range(W):
                c = src_idx[y, x]
                if c < 0 or c == dark:
                    continue
                n = [src_idx[y + dy, x + dx] for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= y + dy < H and 0 <= x + dx < W]
                if c not in n:
                    m, k = Counter(n).most_common(1)[0]
                    if k >= 3 and m >= 0:
                        idx[y, x] = m
                        fixes += 1
        lab = np.zeros(idx.shape, int); comp = 0; sizes = {}
        for y in range(H):
            for x in range(W):
                if idx[y, x] >= 0 and not lab[y, x]:
                    comp += 1; st = [(y, x)]; lab[y, x] = comp; n = 0
                    while st:
                        yy, xx = st.pop(); n += 1
                        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
                            a2, b2 = yy + dy, xx + dx
                            if 0 <= a2 < H and 0 <= b2 < W and idx[a2, b2] >= 0 and not lab[a2, b2]:
                                lab[a2, b2] = comp; st.append((a2, b2))
                    sizes[comp] = n
        main_c = max(sizes, key=sizes.get)
        idx[(lab != main_c) & (idx >= 0)] = -1
        ys, xs = np.where(idx >= 0)
        idx = idx[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        rgba = np.zeros(idx.shape + (4,), np.uint8)
        rgba[idx >= 0, :3] = pal[idx[idx >= 0]]
        rgba[idx >= 0, 3] = 255
        Image.fromarray(rgba).save(f"{outdir}/{name}.png")
        meta["sprites"][name] = {"offset": off, "size": [int(idx.shape[1]), int(idx.shape[0])], "speck_fixes": fixes}
    json.dump(meta, open(f"{outdir}/normalize-meta.json", "w"), indent=1)
    print(len(pal), "shared colours;", {k: v["size"] for k, v in meta["sprites"].items()})


if __name__ == "__main__":
    main(*sys.argv[1:])
