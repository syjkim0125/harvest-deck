"""DEV-024/025 pixel roster: concept art -> crisp native pixel sprite, one shared pipeline for all 62 subjects.

Per subject (subjects.json):
 1. crop the concept sheet box; cut the subject out with rembg (birefnet-general-lite: beat isnet-general-use and isnet-anime on
    light-on-light and dark-on-dark subjects in a side-by-side test; segmentation mask only,
    no pixels are generated); keep the main 8-connected body and pieces close to it.
 2. resize to 6x the target, flatten the painting into colour clusters (OpenCV mean shift), so the reduction
    keeps shapes instead of brush texture.
 3. palette with pixelcore's refkit (`refkit palette`: Oklab k-means with reserved accents) on the subject's px and
    `refkit quantize --dither none` at the work size; then each native px takes the majority palette colour of
    its 6x6 cell (a dark colour wins at >= DARK_FRAC so eyes and lines survive); coverage >= ALPHA_CUT -> opaque.
    Alpha is only 0 or 255 and every px is a flat palette colour: no soft or blurry edges.
 4. selective outline: silhouette edge px take a darker palette colour of their own hue; lone px (no same-colour
    4-neighbour, >= 3 neighbours agree) are merged.
 5. checks: alpha set {0,255}, colour count, lone-px share, mask touching the crop edge (subject cut off).
usage: python build.py [--only id,id] [--cache DIR]
This is concept-art conversion (an automatic reduction + cleanup), NOT a hand-authored native pixel map under
CHAR-PIXEL-02 M01; every sprite is a review candidate.
"""
import argparse
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REFS = os.path.join(HERE, "..", "visuals", "crew-pet-ship-concepts", "refs")
SKILL = os.path.join(HERE, "..", "..", "..", ".claude", "skills", "pixelcore", "scripts", "refkit.mjs")
ALPHA_CUT = 0.5
WORK_K, SP, SR, DARK_FRAC, DARK_LUM = 6, 7, 34, 0.38, 62
FEAT_FRAC, FEAT_DL = 0.25, 48
BG_DARK, BG_TOL = 90, 60
SPECK_MAX = 3  # detached pieces this small are removed  # background-gap removal on dark sheets (bg luminance < BG_DARK)  # a contrasting minority colour covering >= 28% of a cell is kept (lum difference >= 55)
# work scale, mean-shift radii, dark-feature share; only near-black (eyes, lines) wins


_SESSIONS = {}


def mask_for(crop, cache_png, model="birefnet-general-lite"):
    if os.path.exists(cache_png):
        return Image.open(cache_png).convert("L")
    from rembg import new_session, remove  # imported lazily: only needed when the cache is cold
    if model not in _SESSIONS:
        _SESSIONS[model] = new_session(model)
    m = remove(crop, session=_SESSIONS[model], only_mask=True)
    m.save(cache_png)
    return m


def keep_main(mask):
    """mask: bool HxW. Keep the largest 8-connected component and components >= 6% of it within 6% of the
    crop size of it (detached scene props such as mushrooms or rocks far away drop out)."""
    from scipy import ndimage
    lab, n = ndimage.label(mask, structure=np.ones((3, 3)))
    if n == 0:
        return mask
    sizes = ndimage.sum(mask, lab, range(1, n + 1))
    main = int(np.argmax(sizes)) + 1
    keep = lab == main
    reach = ndimage.binary_dilation(keep, iterations=max(4, int(0.06 * max(mask.shape))))
    for k in range(1, n + 1):
        if k != main and sizes[k - 1] >= 0.06 * sizes[main - 1] and (reach & (lab == k)).any():
            keep |= lab == k
    return keep


def drop_bg_gaps(rgb, m, force=False, tol=None):
    """Dark sheets only: px inside the mask that match the sheet background colour and either connect to the outside
    through such px or form a large blob (sky seen between sails, masts and inside rings) are removed."""
    from scipy import ndimage
    out = m < 0.5
    if out.sum() < 50:
        return m
    bg = np.median(rgb[out], 0)
    if not force and (0.299 * bg[0] + 0.587 * bg[1] + 0.114 * bg[2]) > BG_DARK:
        return m
    near = np.abs(rgb - bg).sum(2) < (tol or BG_TOL)
    cand = near & ~out
    lab, n = ndimage.label(cand)
    touch = np.unique(lab[ndimage.binary_dilation(out) & cand])
    sizes = ndimage.sum(cand, lab, range(1, n + 1)) if n else []
    big = [k + 1 for k, v in enumerate(sizes) if v >= 0.004 * m.size]  # large sky blobs inside rings, even if enclosed
    gone = np.isin(lab, [t for t in touch if t > 0] + big)
    m = m.copy(); m[gone] = 0
    return m


def refkit(*args):
    r = subprocess.run(["node", SKILL, *args], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(r.stderr or r.stdout)
    return r.stdout


def lum(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def build_one(s, kind, outdir, cache):
    sheet = Image.open(os.path.join(REFS, s["sheet"])).convert("RGB")
    x0, y0, x1, y1 = s["box"]
    crop = sheet.crop((x0, y0, x1, y1))
    m = np.asarray(mask_for(crop, os.path.join(cache, s["id"] + "-mask.png"), s.get("model", "birefnet-general-lite"))).astype(float) / 255
    rgb_full = np.asarray(crop).astype(float)
    for x0i, y0i, x1i, y1i, tl in s.get("include", []):  # translucent parts the model dropped (glow bubbles):
        reg = rgb_full[y0i:y1i, x0i:x1i]; mr = m[y0i:y1i, x0i:x1i]  # keep px that differ from the local sky
        if tl == "cyan":  # glowing cyan glass: bright, blue/green over red
            add = (reg[..., 2] > 170) & (reg[..., 1] > 150) & (reg[..., 2] - reg[..., 0] > 35)
            m[y0i:y1i, x0i:x1i] = np.maximum(mr, add.astype(float))
        elif (mr < 0.5).any():
            bgl = np.median(reg[mr < 0.5], 0)
            add = np.abs(reg - bgl).sum(2) > tl
            m[y0i:y1i, x0i:x1i] = np.maximum(mr, add.astype(float))
    for ex in s.get("exclude", []):  # per-subject rectangles (crop px) of background the model kept
        m[ex[1]:ex[3], ex[0]:ex[2]] = 0
    from scipy import ndimage
    k0 = keep_main(m >= 0.5)
    holes = (ndimage.binary_fill_holes(k0) & ~k0) if not s.get("no_fill") else np.zeros_like(k0)  # white helmets/coats must not become holes ...
    rgbc = np.asarray(crop).astype(float)
    bgc = np.median(rgbc[m < 0.5], 0)
    gaps = s.get("gaps_any") or ((kind == "ships" or s.get("gaps")) and not s.get("keep_gaps") and (0.299 * bgc[0] + 0.587 * bgc[1] + 0.114 * bgc[2]) < BG_DARK)
    tol = s.get("gap_tol", BG_TOL) if gaps else 0
    keep = k0 | (holes & (np.abs(rgbc - bgc).sum(2) >= tol))  # ... but sky seen between sails stays empty
    m = np.maximum(m, keep.astype(float) * 0.999) * keep
    if gaps:  # sky between sails/rings; on pets and dark hulls it ate real parts (Moston, Volt Caravan tests)
        m = drop_bg_gaps(np.asarray(crop).astype(float), m, force=bool(s.get("gaps_any")), tol=s.get("gap_tol"))
    ys, xs = np.where(m >= 0.5)
    touch = [n for n, t in (("left", xs.min() <= 1), ("top", ys.min() <= 1), ("right", xs.max() >= m.shape[1] - 2),
                            ("bottom", ys.max() >= m.shape[0] - 2)) if t]
    by0, by1, bx0, bx1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    rgb = np.asarray(crop).astype(float)[by0:by1, bx0:bx1]
    a = m[by0:by1, bx0:bx1]
    h0, w0 = a.shape
    if "h" in s:
        th = s["h"]; tw = max(1, round(w0 * th / h0))
    else:
        tw = s["w"]; th = max(1, round(h0 * tw / w0))
    # v2: flatten painterly texture into clusters at 6x the target size, palette and quantize at that size,
    # then take the majority palette colour per cell (averaging first made mixed tones -> speckle in v1)
    import cv2
    K = WORK_K
    wimg = cv2.resize(rgb.astype(np.uint8), (tw * K, th * K), interpolation=cv2.INTER_AREA)
    wa = cv2.resize(a.astype(np.float32), (tw * K, th * K), interpolation=cv2.INTER_AREA)
    sp, sr = s.get("ms", {"companions": (4, 18), "pets": (5, 22)}.get(kind, (SP, SR)))  # flat-shaded anime chibis keep small coloured eyes
    wimg = cv2.pyrMeanShiftFiltering(np.ascontiguousarray(wimg[..., ::-1]), sp, sr)[..., ::-1]
    inside = wa >= s.get("mask_cut", 0.5)
    px = wimg[inside]
    side = int(np.ceil(np.sqrt(len(px))))
    pack = np.zeros((side * side, 3), np.uint8); pack[:len(px)] = px; pack[len(px):] = px[0]
    tmp = os.path.join(cache, s["id"] + "-pack.png")
    Image.fromarray(pack.reshape(side, side, 3)).save(tmp)
    n = s.get("n", 16 if kind != "pets" else 12)
    pal_json = os.path.join(cache, s["id"] + "-pal.json")
    refkit("palette", tmp, "--n", str(n), "--accents", str(s.get("accents", 5 if kind == "companions" else 3)), "--out", pal_json, "--seed", "1")
    wpng = os.path.join(cache, s["id"] + "-work.png"); Image.fromarray(wimg).save(wpng)
    if s.get("keep_colors"):  # signature colours k-means drops (e.g. a small red bandana) are forced into the palette
        pj = json.load(open(pal_json))
        for c in s["keep_colors"]:
            pj["colors"].append({"hex": "#%02x%02x%02x" % tuple(c), "rgb": list(c)})
        json.dump(pj, open(pal_json, "w"))
    qpng = os.path.join(cache, s["id"] + "-q.png")
    refkit("quantize", wpng, qpng, "--palette", pal_json, "--dither", "none")
    q = np.asarray(Image.open(qpng).convert("RGB")).astype(int)
    pal = np.array(sorted({tuple(v) for v in q[inside]}))
    qi = np.full(q.shape[:2], -1)
    for k, c in enumerate(pal):
        qi[(q == c).all(2) & inside] = k
    lums = np.array([lum(c) for c in pal]); darkset = {int(k) for k in np.argsort(lums)[:max(2, len(pal) // 4)] if lums[k] < DARK_LUM}
    idx = np.full((th, tw), -1); feat = np.zeros((th, tw), bool)
    for y in range(th):
        for x in range(tw):
            blk = qi[y * K:(y + 1) * K, x * K:(x + 1) * K].ravel()
            if (blk >= 0).mean() < s.get("cut", ALPHA_CUT):
                continue
            v = blk[blk >= 0]
            vals, cnts = np.unique(v, return_counts=True)
            dk = [(c, k) for k, c in zip(vals, cnts) if k in darkset]
            if dk and sum(c for c, _ in dk) >= s.get("dark_frac", DARK_FRAC) * len(v):
                idx[y, x] = max(dk)[1]
            else:
                mj = vals[cnts.argmax()]
                idx[y, x] = mj
                # small high-contrast features (eyes, mouths, emblems) win over the majority and are protected
                cand = [(abs(lums[k] - lums[mj]), k) for k, c in zip(vals, cnts)
                        if k != mj and c >= s.get("feat_frac", FEAT_FRAC) * len(v) and abs(lums[k] - lums[mj]) >= FEAT_DL]
                if cand and kind != "ships":
                    idx[y, x] = max(cand)[1]; feat[y, x] = True
    opaque = idx >= 0
    # cluster filter (before the outline): a px whose colour appears <= 2 times in its 3x3 block, where one
    # colour holds >= 4 of the 9, takes that colour. Near-black px (eyes, lines) are protected.
    for _pass in range(2):
        src = idx.copy()
        for y in range(1, th - 1):
            for x in range(1, tw - 1):
                c = src[y, x]
                if c < 0 or c in darkset or feat[y, x]:
                    continue
                blk = src[y - 1:y + 2, x - 1:x + 2].ravel()
                if (blk < 0).any() or (blk == c).sum() > 2:
                    continue
                vals, cnts = np.unique(blk, return_counts=True)
                if cnts.max() >= 4:
                    idx[y, x] = vals[cnts.argmax()]
    # bridge 1 px breaks: a transparent px with opaque px on both sides (left/right or up/down) inside the body's
    # reach takes the darker of the two (thin masts, ring arcs, tails cut by the reduction)
    for _b in range(s.get("bridge", 1)):
        src = idx.copy()
        for y in range(1, th - 1):
            for x in range(1, tw - 1):
                if src[y, x] >= 0:
                    continue
                for (a, b) in (((y, x - 1), (y, x + 1)), ((y - 1, x), (y + 1, x))):
                    ca, cb = src[a], src[b]
                    if ca >= 0 and cb >= 0:
                        idx[y, x] = ca if lums[ca] <= lums[cb] else cb
                        break
    # selective outline: edge px -> the palette colour nearest to 45% of their own colour
    edge = np.zeros_like(opaque)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        sh = np.zeros_like(opaque)
        ys2 = slice(max(0, -dy), th - max(0, dy)); yd = slice(max(0, dy), th - max(0, -dy))
        xs2 = slice(max(0, -dx), tw - max(0, dx)); xd = slice(max(0, dx), tw - max(0, -dx))
        sh[yd, xd] = opaque[ys2, xs2]
        edge |= opaque & ~sh
    dark_of = {k: int(np.abs(pal - pal[k] * 0.45).sum(1).argmin()) for k in range(len(pal))}
    for y, x in zip(*np.where(edge)):
        if lum(pal[idx[y, x]]) > 70:
            idx[y, x] = dark_of[idx[y, x]]
    # lone px clean-up (two passes)
    fixed = 0
    for _pass in range(2):
     src = idx.copy()
     for y in range(th):
        for x in range(tw):
            c = src[y, x]
            if c < 0 or feat[y, x]:
                continue
            nb = [src[y + dy, x + dx] for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= y + dy < th and 0 <= x + dx < tw]
            if c not in nb:
                vals, cnts = np.unique([v for v in nb if v >= 0], return_counts=True)
                if len(cnts) and cnts.max() >= 3:
                    idx[y, x] = vals[cnts.argmax()]; fixed += 1
    # optional: fill small enclosed holes (see-through pin holes inside a solid body) with the darkest neighbour colour
    if s.get("fill_holes_max"):
        from scipy import ndimage as _nd2
        empty = idx < 0
        lab, nl = _nd2.label(empty)
        border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
        for k3 in range(1, nl + 1):
            reg = lab == k3
            if k3 in border or reg.sum() > s["fill_holes_max"] or np.where(reg)[0].min() < s.get("fill_holes_ymin", 0):
                continue
            ring = _nd2.binary_dilation(reg) & ~reg
            vals = idx[ring]; vals = vals[vals >= 0]
            if len(vals):
                idx[reg] = vals[np.argmin([lums[v] for v in vals])]
    # drop detached specks: 8-connected pieces of <= SPECK_MAX px that are not the body (broken-looking dust)
    from scipy import ndimage as _nd
    lab, nlab = _nd.label(idx >= 0, structure=np.ones((3, 3)))
    if nlab > 1:
        sizes = _nd.sum(idx >= 0, lab, range(1, nlab + 1))
        for k2, v in enumerate(sizes, start=1):
            if v <= SPECK_MAX:
                idx[lab == k2] = -1
    out = np.zeros((th, tw, 4), np.uint8)
    out[idx >= 0, :3] = pal[idx[idx >= 0]]
    out[idx >= 0, 3] = 255
    for ex0, ey0, ex1, ey1, rgb_, tl_ in s.get("erase", []):  # native-px rects: clear leftover sheet-colour px
        blk = out[ey0:ey1, ex0:ex1]
        hit = (np.abs(blk[..., :3].astype(int) - np.array(rgb_)).sum(2) <= tl_) & (blk[..., 3] > 0)
        blk[hit] = 0
    if s.get("erase"):  # erasing can leave tiny islands: drop pieces of <= SPECK_MAX px again
        from scipy import ndimage as _nd3
        al = out[..., 3] > 0
        lab3, n3 = _nd3.label(al, structure=np.ones((3, 3)))
        for k4, v in enumerate(_nd3.sum(al, lab3, range(1, n3 + 1)), start=1):
            if v <= SPECK_MAX:
                out[lab3 == k4] = 0
    for px_, py_, rgb_ in s.get("paint", []):  # hand-placed face/feature px read from the concept (recorded per subject)
        out[py_, px_, :3] = rgb_; out[py_, px_, 3] = 255
    path = os.path.join(outdir, s["id"] + ".png")
    Image.fromarray(out).save(path)
    lone = 0
    for y in range(th):
        for x in range(tw):
            c = idx[y, x]
            if c >= 0 and not any(0 <= y + dy < th and 0 <= x + dx < tw and idx[y + dy, x + dx] == c for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                lone += 1
    return {"id": s["id"], "size": [tw, th], "colours": int(len({tuple(v) for v in out[out[..., 3] > 0][:, :3]})),
            "alpha": sorted({int(v) for v in np.unique(out[..., 3])}), "lone_px_pct": round(100 * lone / max(1, (idx >= 0).sum()), 2),
            "speck_fixes": fixed, "mask_touches_crop": touch}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--cache", default=os.path.join(HERE, ".cache"))
    args = ap.parse_args()
    os.makedirs(args.cache, exist_ok=True)
    subj = json.load(open(os.path.join(HERE, "subjects.json")))
    only = set(filter(None, args.only.split(",")))
    report = {}
    rp = os.path.join(HERE, "report.json")
    if os.path.exists(rp):
        report = json.load(open(rp))
    for kind in ("companions", "pets", "ships"):
        outdir = os.path.join(HERE, "native", kind)
        os.makedirs(outdir, exist_ok=True)
        for s in subj[kind]:
            if only and s["id"] not in only:
                continue
            r = build_one(s, kind, outdir, args.cache)
            report[s["id"]] = r
            print(json.dumps(r, ensure_ascii=False), flush=True)
    json.dump(report, open(rp, "w"), indent=1, ensure_ascii=False)


if __name__ == "__main__":
    sys.exit(main())
