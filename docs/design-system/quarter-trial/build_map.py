"""Quarter-view Veyra trial, step 2: build the wide Veyra surface from the parts cut by cut_parts.py.

World (game units) is widened to x -800..800, y -1410..390 (old: x -390..390). One map px = 2 world units;
the map covers y -1910..890 (scenery beyond the walkable rows), 800 x 1400 px, drawn in game at a fixed zoom. The map keeps every gameplay point of the old surface
(ship START, Luma GROVE, prism CRYSTAL, Thornback NEST, rocks, the ridge with its one passage, the northern
Lantern Hollow with RELIC and LUMEN) and adds decorated ground east and west.
 1. ground: patch quilting (24 px patches, 8 px feathered overlap) sampled from clean ground in the reference
    scene; low-frequency value noise chooses green / teal / purple moss in Mistwood and blue / purple in the Hollow;
 2. a darker ridge band with the passage left open; decals (plants, pebbles) painted in with feathered edges and
    soft glow pools under crystals;
 3. props are NOT baked: they are listed in game/src/veyra_q_layout.gd (texture, world foot point) so the game
    y-sorts them with the hero;
 4. collision circles for prop footprints (BLOCKERS in the same layout file).
Deterministic (seeded). usage: python -I build_map.py PARTS_DIR GAME_DIR
"""
import json
import os
import sys

import numpy as np
from PIL import Image

PARTS, GAME = sys.argv[1], sys.argv[2]
HQ = len(sys.argv) > 3 and sys.argv[3] == "hq"  # v2: parts from cut_parts_hq.py (native px of the HQ reference)
ART = os.path.join(GAME, "art/trial/veyra-q")
os.makedirs(ART + "/props", exist_ok=True)
rng = np.random.default_rng(20261210)

ORIGIN = np.array([-800.0, -1910.0])  # 500 world units of scenery above and below the walkable area,
SCALE = 0.375 if HQ else 0.5          # so the camera can keep the hero centred at the edges
MW, MH = int(1600 * SCALE), int(2800 * SCALE)
K = SCALE / 0.5                       # map-px sizes below were tuned at 0.5
base = np.asarray(Image.open(PARTS + "/base.png").convert("RGB")).astype(np.float32)
meta = json.load(open(PARTS + "/parts.json"))


def to_map(w):
    return (np.asarray(w, float) - ORIGIN) * SCALE


# 1. ground quilting ------------------------------------------------------------------------------
POOLS = {
    "green": [(350, 150, 420, 212), (380, 192, 432, 216), (296, 214, 340, 240)],
    "teal": [(240, 216, 300, 246), (420, 222, 470, 262)],
    "purple": [(426, 158, 502, 196), (460, 176, 520, 214)],
    "blue": [(410, 262, 470, 288), (520, 196, 560, 240)],
}
P, O = 24, 8
if HQ:  # clean ground in the native HQ scene (478 x 266)
    POOLS = {
        "green": [(256, 110, 308, 140), (180, 140, 226, 172), (288, 164, 332, 196)],
        "teal": [(178, 158, 228, 190), (314, 166, 354, 198)],
        "purple": [(340, 124, 392, 154), (118, 98, 178, 128)],
        "blue": [(300, 192, 356, 222), (388, 146, 420, 180)],
    }
    P, O = 28, 6  # large patches keep the moss shapes whole; small ones read as noise
step = P - O


def value_noise(h, w, cell, seed):
    r = np.random.default_rng(seed)
    gh, gw = h // cell + 2, w // cell + 2
    g = r.random((gh, gw))
    ys, xs = np.mgrid[0:h, 0:w] / cell
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = ys - y0, xs - x0
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a, b = g[y0, x0], g[y0, x0 + 1]
    c, d = g[y0 + 1, x0], g[y0 + 1, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


n1 = value_noise(MH, MW, int(90 * K), 1) * 0.7 + value_noise(MH, MW, int(35 * K), 2) * 0.3
hollow_y = int(to_map([0, -680])[1])


def pick_pool(x, y):
    v = n1[min(y, MH - 1), min(x, MW - 1)]
    if y < hollow_y:
        return "blue" if v < 0.55 else "purple"
    return "green" if v < 0.52 else ("teal" if v < 0.7 else "purple")


win = np.ones(P)
win[:O] = np.linspace(0.05, 1, O)
win[-O:] = np.linspace(1, 0.05, O)
W2 = np.outer(win, win)[..., None]
acc = np.zeros((MH + P, MW + P, 3), np.float32)
wsum = np.zeros((MH + P, MW + P, 1), np.float32)
for y in range(0, MH, step):
    for x in range(0, MW, step):
        rects = POOLS[pick_pool(x + P // 2, y + P // 2)]
        x0, y0, x1, y1 = rects[rng.integers(len(rects))]
        sx = rng.integers(x0, x1 - P + 1)
        sy = rng.integers(y0, y1 - P + 1)
        patch = base[sy:sy + P, sx:sx + P]
        if rng.random() < 0.5:
            patch = patch[:, ::-1]
        acc[y:y + P, x:x + P] += patch * W2
        wsum[y:y + P, x:x + P] += W2
ground = (acc / np.maximum(wsum, 1e-6))[:MH, :MW]

# 2. ridge band, glow pools, decals -----------------------------------------------------------------
WALLS = [(-800, -680, -278, -590), (-102, -680, 800, -590)]
yy, xx = np.mgrid[0:MH, 0:MW]
for x0, y0, x1, y1 in WALLS:
    a, b = to_map([x0, y0]), to_map([x1, y1])
    wob = (value_noise(MH, MW, int(14 * K), 5) - 0.5) * 10 * K
    top, bot = a[1] - 4 + wob, b[1] + 2 + wob
    inside = (xx >= a[0] - 6) & (xx < b[0] + 6) & (yy >= top) & (yy < bot)
    edge = np.clip(np.minimum(yy - top, bot - yy) / 10.0, 0, 1) * np.clip(np.minimum(xx - (a[0] - 6), (b[0] + 6) - xx) / 8.0, 0, 1)
    shade = np.where(inside, 1 - 0.45 * edge, 1.0)[..., None]
    ground *= shade


def glow(cx, cy, r, color, strength):
    d = np.sqrt(((xx - cx) / r) ** 2 + ((yy - cy) / (r * 0.6)) ** 2)
    k = np.clip(1 - d, 0, 1) ** 2 * strength
    ground[:] = ground * (1 - k[..., None]) + np.array(color, np.float32) * k[..., None]


def stamp(name, cx, cy, flip=False):
    """paint a decal centred at map (cx, cy) with feathered edges."""
    d = np.asarray(Image.open(f"{PARTS}/decals/{name}.png").convert("RGB")).astype(np.float32)
    if flip:
        d = d[:, ::-1]
    h, w = d.shape[:2]
    ry, rx = np.mgrid[0:h, 0:w]
    rr = np.sqrt(((rx - (w - 1) / 2) / (w / 2)) ** 2 + ((ry - (h - 1) / 2) / (h / 2)) ** 2)
    a = np.clip((1 - rr) / 0.45, 0, 1)[..., None]  # round, soft-edged: no rectangles on the ground
    x0, y0 = int(cx - w / 2), int(cy - h / 2)
    xa, ya, xb, yb = max(x0, 0), max(y0, 0), min(x0 + w, MW), min(y0 + h, MH)
    if xb <= xa or yb <= ya:
        return
    sub = (slice(ya - y0, yb - y0), slice(xa - x0, xb - x0))
    ground[ya:yb, xa:xb] = ground[ya:yb, xa:xb] * (1 - a[sub]) + d[sub] * a[sub]


KEEP_CLEAR = [(0, 220), (-220, -240), (245, -330), (200, -145), (-190, -635), (48, -1100), (-265, -1215)]


def clear(m, r=55 * K):
    return all(np.hypot(*(to_map(k) - m)) > r for k in KEEP_CLEAR)


decal_names = ["mushrooms", "eye_plants", "pink_stalks", "blue_sprouts", "boulders_top"]
placed = 0
tries = 0
while placed < 40 and tries < 3000:
    tries += 1
    m = np.array([rng.uniform(20 * K, MW - 20 * K), rng.uniform(20 * K, MH - 20 * K)])
    if not clear(m):
        continue
    if any(to_map([x0, y0])[1] - 30 * K < m[1] < to_map([x1, y1])[1] + 30 * K for x0, y0, x1, y1 in WALLS) and \
            not (to_map([-278, 0])[0] < m[0] < to_map([-102, 0])[0]):
        continue
    name = decal_names[rng.integers(len(decal_names))]
    if m[1] < hollow_y and name in ("eye_plants", "mushrooms"):
        name = "blue_sprouts"
    stamp(name, m[0], m[1], flip=bool(rng.integers(2)))
    placed += 1

# lantern posts of the old surface become glowing pink stalks
LANTERNS = [(-280, -500), (-203, -555), (-173, -755), (-155, -865), (-40, -955), (225, -1240), (280, -820), (-330, -1000)]
for p in LANTERNS:
    m = to_map(p)
    glow(m[0], m[1], 26 * K, (214, 92, 210), 0.35)
    stamp("pink_stalks", m[0], m[1] - 14 * K)

# 3. props: (texture, world foot x, world foot y, flip) ---------------------------------------------
PROPS = [
    ("module", -280, 176, False),            # the landed ship west of START (0,220): north and east paths stay free
    ("crystals_a", 245, -312, False),       # PRISM BLOOM
    ("spire", 10, -62, False), ("boulder", -52, -70, False),       # rock (0,-80,r72)
    ("boulder", -310, -12, True),           # rock (-310,-20,r38)
    ("boulder", 307, -110, False),          # rock (307,-120,r44)
    ("spire", -75, -404, True),             # rock (-75,-420,r44)
    ("console_b", 360, -190, False),        # old survey post near the Thornback nest
    ("crystals_b", -420, -230, True),       # glow near Luma's grove
    ("console_a", 48, -1086, False),        # ANCIENT OBSERVATORY
    ("console_b", 118, -1060, True),
    ("crystals_b", 330, -1150, False), ("crystals_a", -520, -1250, True),
    # widened Mistwood: east and west fields
    ("crystals_a", 600, -40, False), ("crystals_b", 520, 180, True), ("console_a", 680, -400, True),
    ("spire", 470, -480, False), ("boulder", 700, 120, True),
    ("crystals_b", -600, 60, False), ("crystals_a", -650, -420, True), ("console_b", -520, 250, False),
    ("spire", -700, -150, True), ("boulder", -470, -520, False),
]
RIDGE = set()  # indices of ridge / edge props: the walls and the world limit already block there
# the ridge: spires and boulders along the wall rows, the passage stays open; the same rows mark the
# north and south edges of the walkable area
for x0, y0, x1, y1 in WALLS + [(-800, -1500, 800, -1420), (-800, 400, 800, 470)]:
    x = x0 + 30
    k = 0
    while x < x1 - 20:
        PROPS.append(("spire" if k % 3 == 1 else "boulder", x, y1 - 4 + (k % 2) * 10, bool(k % 2)))
        RIDGE.add(len(PROPS) - 1)
        x += 58 if k % 3 == 1 else 46
        k += 1
for name, fx, fy, flip in PROPS:
    if name.startswith("crystals"):
        m = to_map([fx, fy])
        glow(m[0], m[1] - 10 * K, 46 * K, (90, 150, 255) if name == "crystals_b" else (220, 100, 230), 0.32)

# 4. collision: ground footprints of props as circles (world x, y, radius), like the old rocks (OBSTACLES).
# Not for ridge/edge rows (walls block), props on an old rock, or props next to a place the player must reach.
FOOT = {"boulder": (12, 0.40), "spire": (14, 0.30), "console_a": (24, 0.30), "console_b": (24, 0.30),
        "crystals_a": (50, 0.22), "crystals_b": (44, 0.25)}
REACH = [(0, 220), (245, -330), (48, -1100), (-265, -1215), (-220, -240)]
OLD_ROCKS = [(0, -80), (-310, -20), (307, -120), (-75, -420)]
BLOCKERS = []
for i, (name, fx, fy, flip) in enumerate(PROPS):
    if i in RIDGE:
        continue
    if name == "module":  # cab, door section, rear unit (module px -> world), door steps face START
        mw_, mh_ = meta["module"]["size"]
        for fxr, fyr, r in ((0.33, 0.86, 80), (0.72, 0.74, 80), (0.91, 0.55, 45)):  # fractions of the module sprite
            lx, ly = fxr * mw_, fyr * mh_
            if flip:
                lx = mw_ - lx
            BLOCKERS.append((round(fx + (lx - meta["module"]["size"][0] / 2) / SCALE), round(fy + (ly - meta["module"]["size"][1]) / SCALE), r))
        continue
    if any(np.hypot(fx - a, fy - b) < 110 for a, b in REACH) or any(np.hypot(fx - a, fy - b) < 70 for a, b in OLD_ROCKS):
        continue
    up, k = FOOT[name]
    BLOCKERS.append((fx, fy - up, round(k * meta[name]["size"][0] / SCALE)))

if HQ:  # blends and glows made in-between colours: snap the ground back onto the scene's own palette
    import cv2
    pal = np.unique(base.reshape(-1, 3), axis=0).astype(np.uint8)
    pl = cv2.cvtColor(pal[None], cv2.COLOR_RGB2LAB)[0].astype(np.float32)
    gl = cv2.cvtColor(np.clip(ground, 0, 255).astype(np.uint8), cv2.COLOR_RGB2LAB).astype(np.float32).reshape(-1, 3)
    idx = np.concatenate([np.argmin(((gl[i:i + 20000, None] - pl[None]) ** 2).sum(-1), 1) for i in range(0, len(gl), 20000)])
    ground = pal[idx].reshape(MH, MW, 3).astype(np.float32)
Image.fromarray(np.clip(ground, 0, 255).astype(np.uint8)).save(ART + "/ground.png")
used = sorted({p[0] for p in PROPS})
for name in used:
    Image.open(f"{PARTS}/props/{name}.png").save(f"{ART}/props/{name}.png")
hero = Image.open(PARTS + "/hero-idle.png")
hero.save(ART + "/hero-idle.png")
WALK = os.path.exists(PARTS + "/hero-walk.png")  # from make_walk.py (HQ hero only)
if WALK:
    Image.open(PARTS + "/hero-walk.png").save(ART + "/hero-walk.png")
ha = np.asarray(hero)[..., 3] > 0
cw, ch = meta["hero"]["cell"]
cells_a = [ha[:, i * cw:(i + 1) * cw] for i in range(meta["hero"]["frames"])]
# lowest row with a real foot (>= 3 opaque px), median over frames: stray ground px do not lift the shadow
foot = int(np.median([np.nonzero(c.sum(1) >= 3)[0].max() for c in cells_a]))
cols = [np.nonzero(c.any(0))[0] for c in cells_a]
lowest = [np.nonzero(c[max(0, foot - 3):foot + 1].any(0))[0] for c in cells_a]  # boots / feet width for the shadow
foot_w = int(np.median([l.max() - l.min() + 1 for l in lowest if len(l)]))
hx = float(np.median([(c.min() + c.max()) / 2 for c in cols]))
# walk sheet: its own cell and foot point (a drawn walk from the user, or make_walk.py's 6 frames in the idle cell)
wk = meta["hero"].get("walk", dict(cell=[cw, ch], frames=6, ms=110))
wfx, wfoot = hx, foot
if WALK:
    wa = np.asarray(Image.open(PARTS + "/hero-walk.png"))[..., 3] > 0
    wcells = [wa[:, i * wk["cell"][0]:(i + 1) * wk["cell"][0]] for i in range(wk["frames"])]
    wfoot = int(np.median([np.nonzero(c.sum(1) >= 3)[0].max() for c in wcells]))
    # centre on the upper body (hat and head), which stays put while legs swing
    wfx = float(np.median([np.nonzero(c[: c.shape[0] // 2].any(0))[0].mean() for c in wcells]))

L = ["# GENERATED by docs/design-system/quarter-trial/build_map.py - do not edit by hand.",
     "# Quarter-view Veyra trial layout: world rect, map scale, props (texture, world foot point, flip).",
     "extends RefCounted",
     f"const WORLD := Rect2({ORIGIN[0]:.0f},{ORIGIN[1]:.0f},{MW / SCALE:.0f},{MH / SCALE:.0f})",
     f"const MAP_SCALE := {SCALE}",
     'const GROUND := preload("res://art/trial/veyra-q/ground.png")',
     'const HERO := preload("res://art/trial/veyra-q/hero-idle.png")',
     f"const HERO_CELL := Vector2({cw},{ch})",
     f"const HERO_FRAMES := {meta['hero']['frames']}",
     f"const HERO_FOOT := Vector2({hx:.1f},{foot})",
     f"const HERO_FOOT_W := {foot_w}",
     f"const HERO_MS := {meta['hero']['ms']}",
     f"const HERO_ZOOM := {float(meta['hero'].get('zoom', 0))} # screen px per hero px; 0 = same as the map",
     ('const HERO_WALK := preload("res://art/trial/veyra-q/hero-walk.png")' if WALK else "const HERO_WALK = null"),
     f"const HERO_WALK_FRAMES := {wk['frames']}",
     f"const HERO_WALK_MS := {wk['ms']}",
     f"const HERO_WALK_CELL := Vector2({wk['cell'][0]},{wk['cell'][1]})",
     f"const HERO_WALK_FOOT := Vector2({wfx:.1f},{wfoot})",
     "const TEX := {"]
L += [f'\t"{n}": preload("res://art/trial/veyra-q/props/{n}.png"),' for n in used]
L += ["}", "const PROPS := ["]
L += [f'\t["{n}",Vector2({x},{y}),{str(f).lower()}],' for n, x, y, f in PROPS]
L += ["]", "const LANTERNS := [" + ",".join(f"Vector2({x},{y})" for x, y in LANTERNS) + "]"]
L += ["# ground footprints that block walking: Vector3(world x, world y, radius)",
      "const BLOCKERS := [" + ",".join(f"Vector3({x},{y},{r})" for x, y, r in BLOCKERS) + "]"]
open(os.path.join(GAME, "src/veyra_q_layout.gd"), "w").write("\n".join(L) + "\n")
print("ground", ground.shape, "props", len(PROPS), "decals", placed, "hero foot", hx, foot, "blockers", len(BLOCKERS))
