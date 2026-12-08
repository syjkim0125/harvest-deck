"""Sparrow 4-view sheet for the sprite-stacking trial (combo C).

Input: 3d-trial/input/sparrow-3view.png (concept: side nose-right | front | side nose-left).
The concept has NO top view, so TOP is synthesized (documented assumption):
  - fuselage: per-column width from the front view's body span, length from the side view
  - wings:    the columns where the side view shows wing panels, full span from the front view
  - mast/sail: 2-px strip on the centre line over the mast columns
  - colour:   the topmost opaque side-view pixel of each column (what you'd see from above)
Views are reduced to native pixels by block-majority (no smoothing), then upscaled x8 NEAREST.

usage: python make_sheet.py IN_3VIEW OUT_SHEET [--px 64] [--cache DIR]
"""
import argparse, os
import numpy as np
from PIL import Image


def mask(crop, cache):
    """rembg mask UNION paper-distance mask (rembg alone drops thin rigging/sail parts on this sheet)."""
    if os.path.exists(cache):
        m = np.asarray(Image.open(cache).convert("L")) > 127
    else:
        from rembg import new_session, remove
        mi = remove(crop, session=new_session("birefnet-general-lite"), only_mask=True)
        mi.save(cache)
        m = np.asarray(mi) > 127
    rgb = np.asarray(crop).astype(int)
    edge = np.concatenate([rgb[:8].reshape(-1, 3), rgb[-8:].reshape(-1, 3)])
    paper = np.median(edge, 0)
    d = np.sqrt(((rgb - paper) ** 2).sum(-1))
    from scipy import ndimage as ndi
    cm = ndi.binary_opening(d > 38, iterations=1)
    lab, n = ndi.label(cm)
    if n:
        sizes = ndi.sum(cm, lab, range(1, n + 1))
        cm = np.isin(lab, 1 + np.nonzero(sizes >= 400)[0])
    # cream wing panels are ~paper colour: rembg leaves holes in them -> fill enclosed holes
    return ndi.binary_fill_holes(ndi.binary_closing(m | cm, iterations=2))


def bbox(m):
    ys, xs = np.nonzero(m)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def reduce(rgb, m, cell):
    """block majority: a native pixel is opaque if >=45% of its block is, colour = median of opaque."""
    H, W = m.shape
    h, w = H // cell, W // cell
    out = np.zeros((h, w, 4), np.uint8)
    for y in range(h):
        for x in range(w):
            mm = m[y * cell:(y + 1) * cell, x * cell:(x + 1) * cell]
            if mm.mean() >= 0.45:
                px = rgb[y * cell:(y + 1) * cell, x * cell:(x + 1) * cell][mm]
                out[y, x, :3] = np.median(px, 0)
                out[y, x, 3] = 255
    return out


def outline(v):
    a = v[..., 3] > 0
    o = v.copy()
    pad = np.pad(a, 1)
    edge = a & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    o[edge, :3] = (40, 26, 22)
    return o


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("out")
    ap.add_argument("--px", type=int, default=64, help="native length of the side view")
    ap.add_argument("--cache", default=".")
    ap.add_argument("--wing", type=float, nargs=2, default=(0.58, 0.95),
                    help="wing span columns as fractions of side length from the nose (read off the concept)")
    a = ap.parse_args()
    img = Image.open(a.src).convert("RGB")
    W, H = img.size
    crops = {"side": (650, 0, W, H), "front": (405, 0, 650, H)}
    full = {}
    for k, box in crops.items():
        c = img.crop(box)
        m = mask(c, os.path.join(a.cache, f"sparrow-{k}-mask.png"))
        full[k] = (np.asarray(c), m)
    # common vertical extent so SIDE height == FRONT height
    sx0, sy0, sx1, sy1 = bbox(full["side"][1])
    fx0, fy0, fx1, fy1 = bbox(full["front"][1])
    y0, y1 = min(sy0, fy0), max(sy1, fy1)
    cell = max(1, round((sx1 - sx0) / a.px))
    def native(k, x0, x1):
        rgb, m = full[k]
        # pad to a whole number of cells
        ww = ((x1 - x0 + cell - 1) // cell) * cell
        hh = ((y1 - y0 + cell - 1) // cell) * cell
        R = np.zeros((hh, ww, 3), np.uint8); M = np.zeros((hh, ww), bool)
        r = rgb[y0:y1, x0:x1]; mm = m[y0:y1, x0:x1]
        R[:r.shape[0], :r.shape[1]] = r; M[:mm.shape[0], :mm.shape[1]] = mm
        return reduce(R, M, cell)
    side = native("side", sx0, sx1)          # nose LEFT already
    front = native("front", fx0, fx1)
    back = front[:, ::-1].copy()             # assumption: concept shows one end only
    L, Hn = side.shape[1], side.shape[0]
    Wd = front.shape[1]
    # --- synthesized TOP (rows = length, nose DOWN; cols = width) ---
    sa = side[..., 3] > 0
    fa = front[..., 3] > 0
    cx = (Wd - 1) / 2
    # body half-width: front-view span at the fuselage centre row (the row with the widest *central* run)
    rows = np.nonzero(fa.any(1))[0]
    def run_at(r):
        xs = np.nonzero(fa[r])[0]
        c = int(round(cx))
        if not fa[r, c]:
            return 0
        lo = c
        while lo > 0 and fa[r, lo - 1]: lo -= 1
        hi = c
        while hi < Wd - 1 and fa[r, hi + 1]: hi += 1
        return hi - lo + 1
    spans = np.array([run_at(r) for r in range(Hn)])
    body_rows = [r for r in rows if spans[r] < 0.6 * Wd]
    body_w = int(np.percentile(spans[body_rows], 80)) if body_rows else Wd // 3
    # side columns: fuselage where side has >= 25% height filled in the lower 60%
    lower = sa[int(Hn * 0.4):]
    col_fill = lower.mean(0)
    hull_cols = col_fill > 0.18
    # wing columns: the side rows where the front is at full span
    full_rows = [r for r in rows if fa[r].sum() > 0.8 * Wd]
    wing_cols = np.zeros(L, bool)
    wing_cols[int(a.wing[0] * L):int(a.wing[1] * L)] = True
    wing_cols &= sa.any(0)
    # mast/sail columns: side occupancy in the upper 40%
    upper = sa[:int(Hn * 0.4)].any(0)
    top = np.zeros((L, Wd, 4), np.uint8)
    hull_idx = np.nonzero(hull_cols)[0]
    h0, h1 = (hull_idx.min(), hull_idx.max()) if len(hull_idx) else (0, L - 1)
    for i in range(L):              # i = side column (0 = nose)
        y = L - 1 - i               # nose DOWN in the top view
        col = sa[:, i]
        if not col.any():
            continue
        c = side[np.argmax(col), i, :3]
        half = 0.0
        if hull_cols[i]:
            t = (i - h0) / max(1, h1 - h0)
            taper = min(1.0, 0.45 + 1.6 * min(t, 1 - t))  # rounded nose and tail
            half = max(half, body_w / 2 * taper)
        if wing_cols[i]:
            half = max(half, Wd / 2)
            c = side[full_rows[0], i, :3] if side[full_rows[0], i, 3] else c
        if upper[i]:
            half = max(half, 1.0)
        for x in range(Wd):
            if abs(x - cx) <= half:
                top[y, x, :3] = c
                top[y, x, 3] = 255
    views = [outline(v) for v in (top, side, front, back)]
    S = 8; gap = 48
    ups = [np.asarray(Image.fromarray(v, "RGBA").resize((v.shape[1] * S, v.shape[0] * S), Image.NEAREST)) for v in views]
    HH = max(u.shape[0] for u in ups) + 2 * gap
    WW = sum(u.shape[1] for u in ups) + gap * (len(ups) + 1)
    sheet = Image.new("RGBA", (WW, HH), (255, 255, 255, 255))
    x = gap
    for u in ups:
        sheet.alpha_composite(Image.fromarray(u, "RGBA"), (x, gap)); x += u.shape[1] + gap
    sheet.convert("RGB").save(a.out)
    print("native side", side.shape[:2], "front", front.shape[:2], "top", top.shape[:2], "cell", cell, "slices(native H)", Hn)


if __name__ == "__main__":
    main()
