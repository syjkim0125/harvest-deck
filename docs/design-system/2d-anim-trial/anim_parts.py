"""2D test: animate an existing pixel sprite by moving its own pixels (no redraw, no AI, no smoothing).

The sprite is split at a hip row into an upper body and two legs (connected pieces below the hip, or a split
at the emptiest column). Each frame pastes the parts with whole-pixel offsets:
  walk  : 4 frames  — contact / passing (body +1 up, leg A lifted & tucked) / contact / passing (leg B)
  idle  : 4 frames  — breathing (upper body 1 px down on 2 frames, head-only parts unchanged)
When the body rises, the hip row is repeated so no gap opens between body and legs.

usage: python -I anim_parts.py SPRITE.png OUT_PREFIX [--hip 0.74] [--anim walk|idle] [--lift 2] [--tuck 1]
"""
import argparse
import numpy as np
from PIL import Image
from scipy import ndimage

ap = argparse.ArgumentParser()
ap.add_argument("sprite"); ap.add_argument("out")
ap.add_argument("--hip", type=float, default=0.74, help="hip row as a fraction of the sprite height")
ap.add_argument("--anim", default="walk"); ap.add_argument("--lift", type=int, default=2)
ap.add_argument("--tuck", type=int, default=1, help="px the lifted leg moves toward the body centre")
ap.add_argument("--scale", type=int, default=4)
a = ap.parse_args()

S = np.asarray(Image.open(a.sprite).convert("RGBA"))
H, W = S.shape[:2]
op = S[..., 3] > 0
hip = int(round(a.hip * H))

# legs: connected opaque pieces below the hip; fall back to the emptiest column split
lab, n = ndimage.label(op[hip:], structure=np.ones((3, 3)))
sizes = ndimage.sum(op[hip:], lab, range(1, n + 1))
order = np.argsort(sizes)[::-1]
legs = []
if n >= 2 and sizes[order[1]] > 0.2 * sizes[order[0]]:
    for k in order[:2]:
        m = np.zeros_like(op); m[hip:] = lab == k + 1; legs.append(m)
    rest = np.zeros_like(op); rest[hip:] = (lab > 0) & ~legs[0][hip:] & ~legs[1][hip:]
    legs[0] |= rest & (np.arange(W)[None] < np.nonzero(legs[0].any(0))[0].mean() + 0)  # small bits join nearest side
else:
    cols = op[hip:].sum(0); xs = np.nonzero(cols)[0]
    mid = xs[len(xs) // 4: 3 * len(xs) // 4]
    cut = mid[np.argmin(cols[mid])] if len(mid) else W // 2
    L = np.zeros_like(op); L[hip:, :cut] = op[hip:, :cut]
    R = np.zeros_like(op); R[hip:, cut:] = op[hip:, cut:]
    legs = [L, R]
legs.sort(key=lambda m: np.nonzero(m.any(0))[0].mean())   # left-in-image first
upper = op.copy(); upper[hip:] = False
cx = [np.nonzero(m.any(0))[0].mean() for m in legs]
centre = (cx[0] + cx[1]) / 2

PAD = a.lift + 2


def paste(canvas, src_mask, dx, dy):
    ys, xs = np.nonzero(src_mask)
    canvas[ys + dy + PAD, xs + dx + PAD] = S[ys, xs]


def frame(body_dy, leg_moves):
    C = np.zeros((H + 2 * PAD, W + 2 * PAD, 4), np.uint8)
    # back leg first (the one farther from the viewer is the left one for a right-facing 3/4 sprite)
    for i in (0, 1):
        dx, dy = leg_moves[i]
        paste(C, legs[i], dx, dy)
    if body_dy < 0:  # body rises: repeat the hip-adjacent body rows so the waist stays closed
        for k in range(1, -body_dy + 1):
            row = np.zeros_like(op); row[hip - 1] = upper[hip - 1]
            paste(C, row, 0, -k + 1)
    paste(C, upper, 0, body_dy)
    return C


if a.anim == "walk":
    t = a.tuck
    d0 = 1 if cx[0] < centre else -1
    frames = [
        frame(0, [(0, 0), (0, 0)]),                               # contact
        frame(-1, [(d0 * t, -a.lift), (0, 0)]),                  # passing: leg A up
        frame(0, [(0, 0), (0, 0)]),                               # contact
        frame(-1, [(0, 0), (-d0 * t, -a.lift)]),                 # passing: leg B up
    ]
else:  # idle breathing: legs fixed, body sinks 1 px on two frames
    frames = [frame(0, [(0, 0), (0, 0)]), frame(0, [(0, 0), (0, 0)]),
              frame(1, [(0, 0), (0, 0)]), frame(1, [(0, 0), (0, 0)])]
    # body down 1 px overlaps the legs' top row: fine (body is drawn last)

sheet = np.concatenate(frames, 1)
Image.fromarray(sheet, "RGBA").save(a.out + ".png")
big = [Image.fromarray(f, "RGBA").resize((f.shape[1] * a.scale, f.shape[0] * a.scale), Image.NEAREST) for f in frames]
bg = (236, 235, 228, 255)
gif = []
for b in big:
    g = Image.new("RGBA", b.size, bg); g.alpha_composite(b); gif.append(g.convert("P", palette=Image.ADAPTIVE))
gif[0].save(a.out + ".gif", save_all=True, append_images=gif[1:], duration=150 if a.anim == "walk" else 300, loop=0, disposal=2)
sb = Image.fromarray(sheet, "RGBA").resize((sheet.shape[1] * a.scale, sheet.shape[0] * a.scale), Image.NEAREST)
g = Image.new("RGBA", sb.size, bg); g.alpha_composite(sb); g.convert("RGB").save(a.out + f"-x{a.scale}.png")
print("ok", a.out, "hip row", hip, "legs at x", [round(c, 1) for c in cx], "frames", len(frames))
