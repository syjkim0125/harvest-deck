"""Clerk hair-tuck key stills, draft 5 (draft 2 with the drawn lock removed and no cushion colour in the fill). Native height 427 of the companion reference screen.
Method change after draft 1 failed: the arm is not redrawn; her own hand, cuff and forearm pixels are moved
(translate + row skew, no rotation or resampling), and the uncovered body is filled from her own clothing texture.
Only the far jaw line and two hair locks are hand-placed pixels."""
import sys
from PIL import Image, ImageDraw
SRC, OUT = sys.argv[1], sys.argv[2]
P = {"O": (9, 9, 26), "k": (34, 22, 40), "m": (245, 160, 138), "d": (222, 132, 118), "D": (190, 108, 102),
     "r": (120, 64, 80), "H": (248, 186, 160), "h": (199, 141, 128), "N": (70, 38, 60)}
def put(im, x0, y0, rows):
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch != ".":
                im.putpixel((x0+i, y0+j), P[ch])
def mask(size, *polys):
    m = Image.new("L", size, 0); d = ImageDraw.Draw(m)
    for p in polys:
        d.polygon(p, fill=255, outline=255)
    return m
base = Image.open(SRC).convert("RGB")
W, H = base.size
FIST = [(140,200),(152,199),(158,204),(158,214),(150,218),(149,229),(134,229),(134,215),(140,213)]
CUFF = [(134,228),(152,228),(153,237),(136,237)]
ARM = [(138,236),(155,236),(154,242),(156,247),(158,251),(158,259),(150,261),(141,258),(138,248)]  # stops short of the cushion's lit edge
arm = mask(base.size, FIST, CUFF, ARM)
LIFT = 29
def skew(y):            # extra x shift per source row: +10 at the hand, +6 at the elbow
    return round(10 - 4*(y-199)/62)

s2 = base.copy()
# 1) uncovered body: dark top texture from just below the old elbow, moved up (rows 259-274 tiled).
for y in range(214, 262):
    sy = 259 + (y-214) % 16
    for x in range(133, 162):
        if arm.getpixel((x, y)) or (y >= 229 and x >= 150):
            s2.putpixel((x, y), base.getpixel((x if x < 150 else x-12, sy)))
# 2) neck in shadow under the chin: deep shadow like the original under her chin, one lit sliver, then the collar line.
for y in range(214, 229):
    for x in range(133, 150):
        if arm.getpixel((x, y)) or (y >= 214 and x >= 140):
            s2.putpixel((x, y), P["r"] if (134 <= x <= 136 and 219 <= y <= 226) else P["N"])   # neck in deep shadow, a sliver of lit neck
for x in range(133, 150):
    s2.putpixel((x, 229), P["O"])
# 3) far cheek and jaw where her fingers were.
put(s2, 139, 199, [
 "mmmmmmmmmmmdO",   # 199
 "mmmmmmmmmmmdO",   # 200
 "mmmmmmmmmmdDO",   # 201
 "mmmmmmmmmmdO.",   # 202
 "mmmmmmmmmddO.",   # 203
 "mmmmmmmmmdO..",   # 204
 "mmmmmmmmddO..",   # 205
 "mmmmmmmddO...",   # 206
 "mmmmmmddO....",   # 207
 "mmmmmdDO.....",   # 208
 "mmmmdDO......",   # 209
 "mmmddOO......",   # 210
 "mmdDO........",   # 211
 "ddDO.........",   # 212
 "OOO..........",   # 213
])
# 4) her hand, cuff and forearm, lifted to the side of her head.
for y in range(196, 263):
    for x in range(130, 162):
        if arm.getpixel((x, y)):
            nx, ny = x + skew(y), y - LIFT
            s2.putpixel((nx, ny), base.getpixel((x, y)))
# 5) the upper arm runs back from the raised elbow into her shoulder: sleeve from the dark top.
for y in range(231, 238):
    for x in range(146, 166):
        if s2.getpixel((x, y)) == base.getpixel((x, y)):
            s2.putpixel((x, y), base.getpixel((x-4, y+30)))
# 6) two locks of hair caught over her knuckles, drawn toward the back of her head.
LOCK = ([
 "..hHHO.....",
 ".hHHHHHO...",
 "..OhhHHHHO.",
 "....OOhHHHO",
 ".......OOO.",
])
s2.save(OUT + "/still2.png")

s3 = base.copy()   # hand back at the chin; the loose lock off her cheek is gone (tucked behind the far ear, unseen in 3/4)
for y in range(194, 201):
    for x in range(152, 159):
        s3.putpixel((x, y), base.getpixel((x, 191)))
s3.save(OUT + "/still3.png")
base.save(OUT + "/still1.png")
