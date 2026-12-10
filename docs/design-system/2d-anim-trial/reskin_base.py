"""2D test: re-skin a free CC0 walking base with Wren — motion from the base, identity from our pixel sprite.

Base: "Hand-Drawn Chibi Walking Bases" (CC0, OpenGameArt) male.png — 12 frames: front x4, side x4, back x4.
Steps per frame (all reproducible, no AI):
 1. slice the frame; find the neck (narrowest row in the upper body) and drop the base head above it;
 2. paint Wren's clothes by height bands below the neck (scarf / jacket / belt / pants / boot trim / boots),
    keeping the base's own shading (new = colour x luminance ratio) and its dark line art;
 3. reduce to the native scale of pixel-roster c2-wren (body height = Wren's neck-to-feet height) with
    INTER_AREA at 4x then a 4x4 majority, colours snapped to Wren's own palette (dark wins at >= 35 %);
 4. paste Wren's native pixel head (rows 0..HEAD_ROWS of c2-wren.png) on the neck, and the backpack behind.
usage: python -I reskin_base.py BASE_PNG WREN_PNG OUT_PREFIX [--frames 4,5,6,7]
"""
import argparse
import numpy as np, cv2
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("base"); ap.add_argument("wren"); ap.add_argument("out")
ap.add_argument("--frames", default="4,5,6,7"); ap.add_argument("--head_rows", type=int, default=45)
ap.add_argument("--neck_x", type=int, default=35, help="x of Wren's neck in the head crop")
ap.add_argument("--pack", default="0,46,20,84", help="backpack box in the Wren sprite (x0,y0,x1,y1)")
ap.add_argument("--flip", action="store_true", help="mirror the base frames (if the base faces left)")
ap.add_argument("--stretch", type=float, default=1.5, help="widen the base body (chibi Wren is chunkier)")
ap.add_argument("--bands", default="", help="override clothes bands: 'f0:f1:#rrggbb,...' (fractions of neck->ground)")
a = ap.parse_args()

B = np.asarray(Image.open(a.base).convert("RGBA")).astype(float)
Wn = np.asarray(Image.open(a.wren).convert("RGBA"))
HR = a.head_rows
# Wren's palette (opaque colours of the sprite)
pal = np.unique(Wn[Wn[..., 3] > 0][:, :3], axis=0).astype(float)
lum = lambda c: c @ np.array([0.299, 0.587, 0.114])
darkest = pal[np.argmin(lum(pal))]
body_h_native = Wn.shape[0] - HR            # neck to feet in native px

# frame spans
op = B[..., 3] > 0
xs = np.nonzero(op.any(0))[0]
spans, s, p = [], xs[0], xs[0]
for x in xs[1:]:
    if x > p + 3: spans.append((s, p)); s = x
    p = x
spans.append((s, p))

BANDS = [  # (from, to) as a fraction of neck->ground; colours sampled from Wren's own sprite regions
    (0.00, 0.10, (0xf3, 0xb4, 0x51)),   # scarf
    (0.10, 0.45, (0x3d, 0x32, 0x3d)),   # jacket (arms included)
    (0.45, 0.50, (0xf3, 0xb4, 0x51)),   # belt / straps
    (0.50, 0.80, (0xf2, 0xce, 0xaf)),   # cargo pants
    (0.80, 0.85, (0xf3, 0xb4, 0x51)),   # boot trim
    (0.85, 1.01, (0x50, 0x41, 0x49)),   # boots
]
hex_ = lambda c: np.array(c, float)
if a.bands:
    BANDS = []
    for item in a.bands.split(","):
        f0, f1, hx = item.split(":")
        BANDS.append((float(f0), float(f1), tuple(int(hx[i:i + 2], 16) for i in (1, 3, 5))))
    BANDS[-1] = (BANDS[-1][0], 1.01, BANDS[-1][2])


def snap(rgb):
    d = ((rgb[:, None, :] - pal[None]) ** 2).sum(-1)
    return pal[d.argmin(1)]


frames = []
for fi in [int(v) for v in a.frames.split(",")]:
    x0, x1 = spans[fi]
    F = B[:, x0 - 4:x1 + 5].copy()
    if a.flip: F = F[:, ::-1]
    al = F[..., 3] > 0
    rows = np.nonzero(al.any(1))[0]; top, ground = rows.min(), rows.max()
    width = al.sum(1)
    upper = np.arange(top + int(0.15 * (ground - top)), top + int(0.5 * (ground - top)))
    neck = upper[np.argmin(width[upper])]
    L = ground - neck
    rgb = F[..., :3]; lu = lum(rgb)
    line = lu < 70
    ref = np.median(lu[al & ~line & (np.arange(F.shape[0])[:, None] > neck)])
    out = np.zeros_like(F)
    for y in range(neck, ground + 1):
        t = (y - neck) / L
        col = next(c for (f0, f1, c) in BANDS if f0 <= t < f1)
        m = al[y] & ~line[y]
        out[y, m, :3] = np.clip(hex_(col) * np.clip(lu[y, m] / ref, 0.6, 1.25)[:, None], 0, 255)
        out[y, line[y] & al[y], :3] = darkest
        out[y, al[y], 3] = 255
    # reduce to native: body height L -> body_h_native
    k = 4
    sc = body_h_native / L
    body = out[neck:ground + 1]
    Wd = max(1, round(body.shape[1] * sc * a.stretch)); Hd = body_h_native
    big = cv2.resize(body.astype(np.float32), (Wd * k, Hd * k), interpolation=cv2.INTER_AREA)
    nat = np.zeros((Hd, Wd, 4), np.uint8)
    for yy in range(Hd):
        for xx in range(Wd):
            c = big[yy * k:(yy + 1) * k, xx * k:(xx + 1) * k].reshape(-1, 4)
            cov = c[:, 3] > 127
            if cov.mean() < 0.5: continue
            cs = snap(c[cov][:, :3] if False else c[cov][:, :3] * 255 / np.maximum(c[cov][:, 3:4], 1))
            dk = lum(cs) < 35          # only true line colour; Wren's dark jacket (lum ~53) is fill, not line
            if dk.mean() >= 0.35:
                nat[yy, xx, :3] = darkest
            else:
                u, cnt = np.unique(cs[~dk], axis=0, return_counts=True)
                nat[yy, xx, :3] = u[cnt.argmax()]
            nat[yy, xx, 3] = 255
    # compose: head on the neck, backpack behind
    CW, CH = max(72, 2 * max(a.neck_x, Wn.shape[1] - a.neck_x) + 8), Wn.shape[0] + 6
    C = np.zeros((CH, CW, 4), np.uint8)
    nx = np.nonzero(nat[0, :, 3])[0]; neck_cx = int(round(nx.mean())) if len(nx) else Wd // 2
    ox = CW // 2 - a.neck_x            # head left edge so that Wren's neck sits at canvas centre
    bx = CW // 2 - neck_cx              # body left edge so that the base neck sits at canvas centre
    by = CH - Hd - 1                    # feet on the floor
    hy = by - HR + 2                    # head overlaps the neck by 2 px
    px0, py0, px1, py1 = [int(v) for v in a.pack.split(",")] if a.pack != "none" else (0, 0, 1, 1)
    pack = Wn[py0:py1, px0:px1] if a.pack != "none" else np.zeros((1, 1, 4), np.uint8)
    def put(img, X, Y):
        m = img[..., 3] > 0; ys, xs_ = np.nonzero(m)
        ok = (ys + Y >= 0) & (ys + Y < CH) & (xs_ + X >= 0) & (xs_ + X < CW)
        C[ys[ok] + Y, xs_[ok] + X] = img[ys[ok], xs_[ok]]
    jr = min(Hd - 1, int(0.2 * Hd))     # a jacket row: the pack hangs on the back there
    back_x = bx + int(np.nonzero(nat[jr, :, 3])[0].min())
    put(pack, back_x - pack.shape[1] + 5, by + 2 - 4)   # pack overlaps the back by 5 px, top near the shoulders
    put(nat, bx, by)
    put(Wn[:HR], ox, hy)
    frames.append(C)

sheet = np.concatenate(frames, 1)
Image.fromarray(sheet, "RGBA").save(a.out + ".png")
bg = (236, 235, 228, 255); S = 4
gif = []
for f in frames:
    im = Image.fromarray(f, "RGBA").resize((f.shape[1] * S, f.shape[0] * S), Image.NEAREST)
    g = Image.new("RGBA", im.size, bg); g.alpha_composite(im); gif.append(g.convert("P", palette=Image.ADAPTIVE))
gif[0].save(a.out + ".gif", save_all=True, append_images=gif[1:], duration=160, loop=0, disposal=2)
big = Image.fromarray(sheet, "RGBA").resize((sheet.shape[1] * S, sheet.shape[0] * S), Image.NEAREST)
g = Image.new("RGBA", big.size, bg); g.alpha_composite(big); g.convert("RGB").save(a.out + "-x4.png")
print("ok", a.out, len(frames), "frames")
