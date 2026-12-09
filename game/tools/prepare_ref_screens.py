#!/usr/bin/env python3
"""DEV-023: turn the user's reference pictures 1-4 into game screen art (user exception to PIXEL-ART-01, 2026-12-08:
"1번 예외 허용"). The pictures are shrunk by area average to a 900 px tall master; the game shrinks that master to the
stage's native size at run time, so every device gets whole native pixels.

What this script changes in the pictures: it empties the boxes whose text or values change in play (and records the
box colour so the game can also cover fixed Korean labels in other languages), empties the VOID CARAVAN signs of the
question and registry screens (the game writes the registration steps there), paints the question screen's confirm
bar out (one tap answers, 2026-12-08), takes the baked selection frame off the first companion card, and writes light
masks used by the motion overlays. Box coordinates are measured on the
picture shrunk to 633 px tall (the 390x844 phone): see docs/design-system/visuals/bg-direction/README.md.

Output: game/art/ref-screens/<screen>.webp (lossless) and <screen>-warm.webp / <screen>-cyan.webp (white with the
mask as alpha), and src/ui/ref_screen_spec.gd (box fractions and colours). The folder holds a .gdignore: the pictures
are not imported or packed; the web build copies them next to index.html and the game fetches them (src/ui/ref_screen.gd).

python3 game/tools/prepare_ref_screens.py   (from the repository root)
"""
from PIL import Image, ImageDraw, ImageFilter
from collections import Counter
import json, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "docs/design-system/visuals/bg-direction/refs")
OUT = os.path.join(ROOT, "game/art/ref-screens")
SPEC = os.path.join(ROOT, "game/src/ui/ref_screen_spec.gd")
MASTER_H = 900
MEASURE_H = 633

def master(name):
    im = Image.open(os.path.join(SRC, name)).convert("RGB")
    w = round(im.width * MASTER_H / im.height)
    return im.resize((w, MASTER_H), Image.BOX)

def to_master(box, mw):
    # measured box (inclusive, at 633 tall) -> master pixels
    f = MASTER_H / MEASURE_H
    x0, y0, x1, y1 = box
    return (round(x0 * f), round(y0 * f), round((x1 + 1) * f) - 1, round((y1 + 1) * f) - 1)

def norm(box, mw):
    f = MASTER_H / MEASURE_H
    x0, y0, x1, y1 = box
    return [round(x0 * f / mw, 5), round(y0 * f / MASTER_H, 5), round((x1 + 1) * f / mw, 5), round((y1 + 1) * f / MASTER_H, 5)]

def fill_of(im, b):
    return Counter(im.crop((b[0], b[1], b[2] + 1, b[3] + 1)).getdata()).most_common(1)[0][0]

def hexc(c):
    return "#%02x%02x%02x" % c

def masks(im):
    w, h = im.size
    warm = Image.new("L", (w, h), 0)
    cyan = Image.new("L", (w, h), 0)
    src = im.load(); wp = warm.load(); cp = cyan.load()
    for y in range(h):
        for x in range(w):
            r, g, b = src[x, y]
            if r > 200 and g > 130 and b < 150:
                wp[x, y] = 255
            elif b > r + 25 and g > r and b > 110:
                cp[x, y] = 255
    return warm, cyan

def build(name, out, clear, labels, extra):
    im = master(name)
    mw = im.width
    d = ImageDraw.Draw(im)
    spec = {"w": mw, "h": MASTER_H, "boxes": {}, "labels": {}}
    original = im.copy()
    for key, box in clear.items():
        m = to_master(box, mw)
        col = fill_of(original, m)
        d.rectangle(m, fill=col)
        spec["boxes"][key] = {"r": norm(box, mw), "fill": hexc(col)}
    for key, (box, text_key) in labels.items():
        m = to_master(box, mw)
        spec["labels"][key] = {"r": norm(box, mw), "fill": hexc(fill_of(original, m)), "text": text_key}
    for key, box in extra.items():
        spec["boxes"][key] = {"r": norm(box, mw)}
    return im, spec

# The first card's gold selection frame, measured on the 900 px master (left edge x 462, 7 px thick; top y 643, 5 px,
# with a tab at x 524-572 reaching y 639; bottom y 820; the right edge leans from x 656 to 639). Outer outline and
# the outline just inside the frame, both with the card's cut corners.
FRAME_OUT = [(462, 651), (470, 643), (648, 643), (656, 651), (639, 812), (631, 820), (470, 820), (462, 812)]
FRAME_IN = [(470, 657), (475, 650), (643, 650), (648, 656), (632, 808), (627, 813), (475, 813), (470, 808)]

def card_frame_off(im, plain):
    # The game draws the selection itself, so the first card gets the plain border the other cards have: the frame
    # band takes the colour just inside it (the picture continues to the border, as on the other cards), the yellow
    # glow and tab outside it take the colour just beyond them, and a 2 px border in the other cards' colour is drawn
    # on the outer outline. Pixels are only replaced, never invented: every new colour is one already beside it.
    from PIL import ImageChops
    W, H = im.size
    outer = Image.new("L", (W, H), 0); ImageDraw.Draw(outer).polygon(FRAME_OUT, fill=255)
    inner = Image.new("L", (W, H), 0); ImageDraw.Draw(inner).polygon(FRAME_IN, fill=255)
    near = Image.new("L", (W, H), 0); ImageDraw.Draw(near).polygon(FRAME_OUT, fill=255, outline=255, width=1)
    near = near.filter(ImageFilter.MaxFilter(13))
    band = ImageChops.subtract(outer, inner)
    src = im.copy(); s = src.load(); px = im.load(); o = outer.load(); n = inner.load(); b = band.load(); nr = near.load()
    cx = sum(p[0] for p in FRAME_OUT) / len(FRAME_OUT); cy = sum(p[1] for p in FRAME_OUT) / len(FRAME_OUT)
    def glow(c):
        r, g, bl = c
        return r > 90 and g >= 0.62 * r and bl <= 0.74 * r
    def step(x, y):
        # one step toward the card centre along the nearest axis
        dx, dy = cx - x, cy - y
        ax = abs(dx) / (FRAME_OUT[3][0] - FRAME_OUT[0][0]); ay = abs(dy) / (FRAME_OUT[5][1] - FRAME_OUT[1][1])
        return ((1 if dx > 0 else -1), 0) if ax > ay else (0, (1 if dy > 0 else -1))
    for y in range(600, 860):
        for x in range(430, 690):
            if b[x, y]:
                sx, sy = step(x, y); qx, qy = x, y
                for _ in range(20):
                    qx += sx; qy += sy
                    if n[qx, qy] and not glow(s[qx, qy]):
                        break
                px[x, y] = s[qx, qy]
            elif nr[x, y] and not o[x, y] and glow(s[x, y]):
                sx, sy = step(x, y); qx, qy = x, y
                for _ in range(14):
                    qx -= sx; qy -= sy
                    if not glow(s[qx, qy]):
                        break
                px[x, y] = s[qx, qy]
    ImageDraw.Draw(im).line(FRAME_OUT + [FRAME_OUT[0]], fill=plain, width=2)

def erase_rows(im, box, rows, alt):
    # Paints a measured box (633 px space) over with the panel just outside it: each column takes the median of that
    # column over the given rows (633 px space). The wall and panel seams run vertically, so they continue through the
    # box; the median drops the single-pixel noise a copied row would stretch into streaks. Where something else stands
    # in those rows (the mug's rim at the left), the column takes the median of the alt rows instead. Only colours
    # already in the column are used, never invented ones.
    f = MASTER_H / MEASURE_H
    x0, y0, x1, y1 = round(box[0] * f), round(box[1] * f), round((box[2] + 1) * f), round((box[3] + 1) * f)
    px = im.load()
    def median(x, rr):
        col = sorted((px[x, y] for y in range(round(rr[0] * f), round((rr[1] + 1) * f))), key=sum)
        return col[len(col) // 2]
    for x in range(x0, x1):
        c, a = median(x, rows), median(x, alt)
        if abs(sum(c) - sum(a)) > 60:
            c = a
        for y in range(y0, y1):
            px[x, y] = c

def save(im, stem):
    im.save(os.path.join(OUT, stem + ".webp"), "WEBP", lossless=True, quality=100, method=6)

def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith((".png", ".webp", ".json")):
            os.remove(os.path.join(OUT, f))
    specs = {}
    # Question screen (reference 2). Option rows: y0 = 342 + 29 i, text box from x 77.
    # "sign": the VOID CARAVAN plate's face; the game writes the registration steps on it.
    q_clear = {"progress": (120, 89, 194, 102), "caption": (95, 252, 180, 267), "text": (53, 297, 290, 329),
               "sign": (93, 17, 255, 35)}
    for i in range(4):
        q_clear["opt%d" % i] = (77, 345 + 29 * i, 290, 362 + 29 * i)
    # the SIGNAL plate becomes the back button after the first question
    q_labels = {"title": ((114, 60, 194, 84), "px_register"), "signal": ((237, 85, 291, 99), "px_prev")}
    q_extra = {"signal": (235, 83, 293, 101), "screen": (71, 131, 273, 248), "target": (198, 182, 204, 188), "steam": (14, 478, 30, 482),
               "ui": (44, 56, 298, 488)}
    for i in range(4):
        q_extra["optbox%d" % i] = (48, 342 + 29 * i, 294, 365 + 29 * i)
    im, spec = build("ref2.png", "q", q_clear, q_labels, q_extra)
    # The confirm bar (x 48-295, y 461-485) goes: one tap answers. The panel strip just below it continues up (the
    # strip just above it where the mug stands below).
    erase_rows(im, (48, 460, 295, 486), (487, 496), (455, 459))
    specs["question"] = spec
    save(im, "question")
    # Registry (reference 1). Skill rows y = 255 + 14 i, faction rows y = 380 + 13.8 i.
    r_clear = {}
    for i, k in enumerate(["name", "main", "support", "origin"]):
        y0 = 142 + 20 * i
        r_clear["v_" + k] = (187, y0 + 1, 288, y0 + 16)
    for i in range(7):
        y = 255 + round(i * 13.8)
        r_clear["skill%d" % i] = (100, y - 6, 292, y + 6)
    for i in range(6):
        y = 380 + round(i * 13.8)
        r_clear["fac%d" % i] = (140, y - 6, 292, y + 6)
    r_clear["stamp"] = (224, 473, 284, 501)
    # The VOID CARAVAN / INTAKE TERMINAL plate's face; the game writes the registration steps on it.
    r_clear["sign"] = (97, 34, 259, 58)
    r_labels = {"head": ((136, 110, 232, 130), "px_registry"), "portrait": ((84, 174, 116, 190), "px_portrait"),
                "l_name": ((139, 144, 182, 156), "px_name"), "l_main": ((139, 164, 182, 176), "px_main"),
                "l_support": ((139, 184, 182, 196), "px_support"), "l_origin": ((139, 204, 182, 216), "px_origin"),
                "skills": ((70, 230, 98, 244), "skills"), "factions": ((70, 355, 124, 369), "factions"),
                "sign_line": ((70, 484, 102, 498), "px_sign_line"), "again": ((60, 538, 126, 554), "px_again_short"),
                "hold": ((170, 537, 282, 555), "px_hold_sign")}
    for i in range(7):
        y = 255 + round(i * 13.8)
        r_labels["sk%d" % i] = ((70, y - 6, 99, y + 6), "")
    r_extra = {"again_btn": (50, 533, 133, 558), "sign_btn": (143, 532, 306, 560), "line": (105, 494, 181, 497),
               "steam": (24, 545, 40, 549), "ui": (44, 86, 310, 562)}
    im, spec = build("ref1.png", "r", r_clear, r_labels, r_extra)
    specs["record"] = spec
    save(im, "record")
    # First companion (reference 3): five cards and the two arrows, measured at 1125 x 633.
    cards = [(325, 452, 464, 579), (460, 455, 574, 573), (585, 455, 700, 573), (710, 455, 821, 573), (831, 455, 945, 573)]
    c_extra = {"card%d" % i: c for i, c in enumerate(cards)}
    c_extra.update({"prev": (285, 500, 310, 540), "next": (960, 500, 990, 540)})
    # DEV-026 hologram job picker: the panel covering the silhouette, the area where a swipe changes the class, and the
    # ring's stations (icon + disc for taps, disc for the light) for the classes that have an icon in the picture:
    # drone = scout, radio = pilot, wrench = engineer, medkit = medic, coins = envoy. The vanguard has no icon there,
    # so the game draws a disc and shield in the ring's gap between the medkit and the coins (st_vanguard). The book
    # and the crystal stay free for companion-only classes (later).
    c_extra.update({"holo": (546, 90, 736, 294), "holozone": (380, 40, 905, 445),
                    "st_scout": (442, 84, 522, 154), "d_scout": (447, 136, 520, 152),
                    "st_pilot": (778, 84, 870, 172), "d_pilot": (780, 143, 862, 170),
                    "st_engineer": (388, 168, 468, 226), "d_engineer": (390, 198, 465, 225),
                    "st_medic": (450, 243, 539, 302), "d_medic": (452, 266, 537, 300),
                    "st_envoy": (588, 295, 674, 344), "d_envoy": (590, 318, 672, 342),
                    "st_vanguard": (534, 296, 588, 345), "d_vanguard": (536, 326, 586, 343)})
    # The clerk at the desk (DEV-026 idle, stage 1): head and shoulders that breathe (above where her elbow meets the
    # desk), the sleeping cat's back, and the top of her mug for steam.
    c_extra.update({"breath": (55, 200, 250, 368), "cat": (8, 395, 128, 428), "steam": (268, 398, 284, 401)})
    im, spec = build("ref3.png", "c", {}, {}, c_extra)
    # the second card's own border colour: the lightest pixel across its left edge, right of the first card's frame
    yy = round(514 * MASTER_H / MEASURE_H)
    plain = max((im.getpixel((x, yy)) for x in range(652, 667)), key=sum)
    card_frame_off(im, plain)
    specs["companion"] = spec
    save(im, "companion")
    # Meeting the white-haired companion (reference 4): the forward button.
    im, spec = build("ref4.png", "m", {}, {}, {"go": (770, 472, 1027, 540)})
    specs["meet"] = spec
    save(im, "meet")
    for key in specs:
        im = Image.open(os.path.join(OUT, key + ".webp")).convert("RGB")
        for layer, mask in zip(("warm", "cyan"), masks(im)):
            white = Image.new("RGBA", im.size, (255, 255, 255, 0))
            white.putalpha(mask)
            save(white, key + "-" + layer)
    with open(os.path.join(OUT, ".gdignore"), "w") as f:
        f.write("")
    with open(SPEC, "w") as f:
        f.write("extends RefCounted\n## Generated by tools/prepare_ref_screens.py (DEV-023): do not edit by hand.\n")
        f.write("## Per screen: master size, and boxes as fractions of it [x0, y0, x1, y1] (x1, y1 exclusive).\n")
        f.write("## 'fill' is the colour a box was cleared to (boxes) or covers a baked Korean label with (labels).\n")
        f.write("const SCREENS := " + json.dumps(specs, ensure_ascii=False) + "\n")
    print("wrote", OUT, "and", SPEC)

if __name__ == "__main__":
    main()
