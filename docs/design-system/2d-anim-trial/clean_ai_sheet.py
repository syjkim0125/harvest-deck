"""Clean an external-AI "pixel art" sheet into a game-ready native pixel sheet (research; not CHAR-PIXEL-02 native).

AI image models output a large picture whose "pixels" are blocks of ~9 or ~24 screen px on a drifting grid,
on a painted (non-transparent) background, often with a watermark. Steps, all reproducible:
 1. cut the subject out with rembg birefnet-general-lite (mask only), split the sheet into ROWS x COLS cells,
    keep the main body per cell (drops the watermark and background specks);
 2. per frame, fit the pixel grid: pitch and phase per axis that put the most colour-edge energy on grid lines;
 3. sample each grid cell's centre (median of the inner 50 %) -> one native px; opaque if mask coverage >= 0.5;
 4. one shared palette for every frame (k-means in CIELAB), so frames do not flicker in colour;
 5. place every frame in one fixed cell: feet (lowest opaque row) on a common baseline, head centre on the
    cell's centre line, so the character stays in place while animating.
usage: python -I clean_ai_sheet.py SHEET OUT_PREFIX --rows 3 --cols 8 [--colors 24] [--pitch 8.2,9.6]
"""
import argparse
import json
import os

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

ap = argparse.ArgumentParser()
ap.add_argument("sheet"); ap.add_argument("out")
ap.add_argument("--rows", type=int, required=True); ap.add_argument("--cols", type=int, required=True)
ap.add_argument("--colors", type=int, default=24)
ap.add_argument("--pitch", default="8.2,9.6", help="search range of the AI block size in sheet px")
ap.add_argument("--cell", default="", help="output cell WxH in native px (default: fit all frames + 2px)")
ap.add_argument("--mask_cache", default="")
ap.add_argument("--ms", type=int, default=120, help="GIF frame time")
ap.add_argument("--wm", default="2910,1162,2970,1222", help="watermark box x0,y0,x1,y1 (near-white px inpainted) or none")
ap.add_argument("--bg_tol", type=float, default=75, help="native px this close to the painted background and "
                "connected to the outside are made transparent")
a = ap.parse_args()

img = Image.open(a.sheet).convert("RGB")
rgb0 = np.asarray(img)
if a.wm != "none":  # the image model's sparkle watermark: inpaint its near-white px from the surroundings
    x0, y0, x1, y1 = map(int, a.wm.split(","))
    wm = np.zeros(rgb0.shape[:2], np.uint8)
    wm[y0:y1, x0:x1] = (rgb0[y0:y1, x0:x1].min(2) > 225)
    wm = cv2.dilate(wm, np.ones((5, 5), np.uint8))
    rgb0 = cv2.inpaint(np.ascontiguousarray(rgb0), wm, 6, cv2.INPAINT_TELEA)
    img = Image.fromarray(rgb0)
rgb = rgb0.astype(np.float32)
H, W = rgb.shape[:2]

# 1. mask
cache = a.mask_cache or a.out + "-mask.png"
if os.path.exists(cache):
    soft = np.asarray(Image.open(cache).convert("L")) / 255.0
    mask = soft > 0.5
else:
    from rembg import new_session, remove
    m = remove(img, session=new_session("birefnet-general-lite"), only_mask=True)
    m.save(cache)
    soft = np.asarray(m.convert("L")) / 255.0
    mask = soft > 0.5


def keep_main(m):
    lab, n = ndimage.label(m, structure=np.ones((3, 3)))
    if n == 0:
        return m
    sizes = ndimage.sum(m, lab, range(1, n + 1))
    main = int(np.argmax(sizes)) + 1
    keep = lab == main
    reach = ndimage.binary_dilation(keep, iterations=12)
    for k in range(1, n + 1):
        if k != main and sizes[k - 1] >= 0.02 * sizes[main - 1] and (reach & (lab == k)).any():
            keep |= lab == k
    return keep


lo, hi = map(float, a.pitch.split(","))


def fit_axis(crop, axis):
    """best (pitch, offset) so grid lines k*pitch+offset sit on colour edges."""
    d = np.abs(np.diff(crop, axis=axis)).sum(2)
    s = d.sum(0 if axis == 1 else 1)
    idx = np.arange(len(s)) + 1.0
    best = (-1, 0, 0)
    for p in np.arange(lo, hi, 0.01):
        z = (s * np.exp(2j * np.pi * idx / p)).sum() / (s.sum() + 1e-9)
        if abs(z) > best[0]:
            best = (abs(z), p, (np.angle(z) / (2 * np.pi) * p) % p)
    return best[1], best[2]


BG = np.median(rgb[~mask], 0)
frames = []  # (rgb native, alpha native)
fits = []
ch, cw = H / a.rows, W / a.cols
for r in range(a.rows):
    for c in range(a.cols):
        y0, y1, x0, x1 = int(r * ch), int((r + 1) * ch), int(c * cw), int((c + 1) * cw)
        m = keep_main(mask[y0:y1, x0:x1])
        ys, xs = np.nonzero(m)
        by0, by1, bx0, bx1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        crop = rgb[y0 + by0:y0 + by1, x0 + bx0:x0 + bx1]
        px, ox = fit_axis(crop, 1)
        py, oy = fit_axis(crop, 0)
        fits.append(dict(row=r, col=c, pitch_x=round(px, 3), pitch_y=round(py, 3)))
        # grid lines in crop coords: offset + k*pitch; extend one cell outward
        gx = np.arange(ox - px, crop.shape[1] + px, px)
        gy = np.arange(oy - py, crop.shape[0] + py, py)
        nx, ny = len(gx) - 1, len(gy) - 1
        out = np.zeros((ny, nx, 3), np.float32); al = np.zeros((ny, nx), bool); conf = np.zeros((ny, nx))
        sc = soft[y0 + by0:y0 + by1, x0 + bx0:x0 + bx1]
        mc = m[by0:by1, bx0:bx1]
        for j in range(ny):
            for i in range(nx):
                ya, yb, xa, xb = gy[j], gy[j + 1], gx[i], gx[i + 1]
                cy0, cy1 = int(round(ya + 0.25 * py)), int(round(yb - 0.25 * py))
                cx0, cx1 = int(round(xa + 0.25 * px)), int(round(xb - 0.25 * px))
                cy0, cx0 = max(cy0, 0), max(cx0, 0)
                cy1, cx1 = min(cy1, crop.shape[0]), min(cx1, crop.shape[1])
                if cy1 <= cy0 or cx1 <= cx0:
                    continue
                cov = mc[max(int(ya), 0):max(int(yb), 0), max(int(xa), 0):max(int(xb), 0)]
                if cov.size and cov.mean() >= 0.5:
                    al[j, i] = True
                    out[j, i] = np.median(crop[cy0:cy1, cx0:cx1].reshape(-1, 3), 0)
                    conf[j, i] = sc[cy0:cy1, cx0:cx1].mean()
        # painted background that the mask let through (halo, gaps between rows): bg-coloured px reachable
        # from outside the sprite become transparent; the dark outline stops the fill
        lum = out @ np.array([0.299, 0.587, 0.114])
        grey = (out.max(2) - out.min(2) <= 28) & (lum >= 60) & (lum <= 180)
        # the grey halo bleeds in where rows of the sheet touch: above the head and under the feet. Only there, so
        # grey shading on gloves and trousers with a broken outline is not eaten
        rows_ = np.nonzero(al.any(1))[0]; ht = rows_[-1] - rows_[0] + 1
        band = np.zeros_like(al); band[:rows_[0] + int(0.2 * ht)] = True; band[rows_[-1] - int(0.06 * ht):] = True
        grey &= band
        near = ((np.abs(out - BG).sum(2) < a.bg_tol) | grey) & al
        while True:
            outside = ~al
            pad = np.pad(outside, 1, constant_values=True)
            touch = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
            kill = near & touch
            if not kill.any():
                break
            al &= ~kill; near &= ~kill
        # trim
        ys2, xs2 = np.nonzero(al)
        out = out[ys2.min():ys2.max() + 1, xs2.min():xs2.max() + 1]
        al = al[ys2.min():ys2.max() + 1, xs2.min():xs2.max() + 1]
        frames.append((out, al))

# 4. shared palette in CIELAB
allpx = np.concatenate([f[0][f[1]] for f in frames]).astype(np.uint8)
lab = cv2.cvtColor(allpx[None], cv2.COLOR_RGB2LAB)[0].astype(np.float32)
crit = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 60, 0.2)
cv2.setRNGSeed(7)
_, _, cent = cv2.kmeans(lab, a.colors, None, crit, 6, cv2.KMEANS_PP_CENTERS)
pal = cv2.cvtColor(cent.astype(np.uint8)[None], cv2.COLOR_LAB2RGB)[0]
q = []
for out, al in frames:
    L = cv2.cvtColor(out.astype(np.uint8), cv2.COLOR_RGB2LAB).astype(np.float32)
    k = np.argmin(((L[..., None, :] - cent[None, None]) ** 2).sum(-1), -1)
    rgba = np.zeros(out.shape[:2] + (4,), np.uint8)
    rgba[..., :3] = pal[k]; rgba[..., 3] = al * 255
    q.append(rgba)

# 5. fixed cell: feet on baseline, head centre on centre line
def head_cx(rgba):
    al = rgba[..., 3] > 0
    top = al[: max(3, int(al.shape[0] * 0.3))]
    return np.nonzero(top)[1].mean()

hcs = [head_cx(f) for f in q]
left = max(hc for hc in hcs); right = max(f.shape[1] - hc for f, hc in zip(q, hcs))
CW = int(np.ceil(2 * max(left, right))) + 4
CH = max(f.shape[0] for f in q) + 2
if a.cell:
    CW, CH = map(int, a.cell.split("x"))
sheet = np.zeros((CH * a.rows, CW * a.cols, 4), np.uint8)
for n, (f, hc) in enumerate(zip(q, hcs)):
    r, c = divmod(n, a.cols)
    x = int(round(CW / 2 - hc)); y = CH - 1 - f.shape[0]
    sheet[r * CH + y:r * CH + y + f.shape[0], c * CW + x:c * CW + x + f.shape[1]] = f

Image.fromarray(sheet).save(a.out + "-native.png")
big = Image.fromarray(sheet).resize((sheet.shape[1] * 6, sheet.shape[0] * 6), Image.NEAREST)
bg = Image.new("RGBA", big.size, (58, 62, 74, 255)); bg.alpha_composite(big)
bg.convert("RGB").save(a.out + "-x6.png")
for r in range(a.rows):
    fr = []
    for c in range(a.cols):
        cell = Image.fromarray(sheet[r * CH:(r + 1) * CH, c * CW:(c + 1) * CW]).resize((CW * 6, CH * 6), Image.NEAREST)
        b = Image.new("RGBA", cell.size, (58, 62, 74, 255)); b.alpha_composite(cell)
        fr.append(b.convert("P", palette=Image.ADAPTIVE))
    if a.cols > 1:
        fr[0].save(f"{a.out}-row{r}.gif", save_all=True, append_images=fr[1:], duration=a.ms, loop=0, disposal=2)
json.dump(dict(cell=[CW, CH], rows=a.rows, cols=a.cols, colors=int(len(np.unique(sheet[sheet[..., 3] > 0][:, :3], axis=0))),
               frame_sizes=[list(f.shape[:2]) for f in q], fits=fits), open(a.out + "-meta.json", "w"), indent=1)
print("cell", CW, CH, "frames", [f.shape[:2] for f in q])
