"""Clerk hair-tuck key stills (draft). Pixel edits at native height 427 of the companion reference screen.
Every changed pixel is written here by hand: palette letters in maps, or explicit polygons for flat fills."""
import sys
from PIL import Image, ImageDraw
SRC = sys.argv[1]; OUT = sys.argv[2]
P = {
 "O": (9, 9, 26), "k": (34, 22, 40),            # outline, soft outline
 "S": (250, 190, 158), "m": (245, 160, 138),    # skin light, skin
 "n": (236, 148, 130), "d": (222, 132, 118),    # skin mid, skin shade
 "D": (190, 108, 102), "r": (150, 86, 90),      # deep shade, shadow red
 "H": (248, 178, 156), "h": (199, 141, 128),    # hair, hair shade
 "T": (62, 48, 72), "t": (48, 36, 58),          # top, top shade
 "C": (56, 46, 72), "c": (104, 66, 84),         # cuff, cuff light
 "N": (122, 70, 82), "B": (22, 26, 49),         # neck shadow, background
}
def put(im, x0, y0, rows):
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch != ".":
                im.putpixel((x0+i, y0+j), P[ch])
def poly(im, pts, ch):
    ImageDraw.Draw(im).polygon(pts, fill=P[ch])

base = Image.open(SRC).convert("RGB")

# ---- still 2: hand up behind the ear ----
s2 = base.copy()
# 1) what the hand and forearm covered: far jaw, neck in shadow, dark top.
poly(s2, [(128,228),(160,228),(160,262),(128,262)], "T")       # top under the old forearm (left part re-put below)
s2.paste(base.crop((120,228,134,262)), (120,228))               # keep the cloak edge left of x 134
poly(s2, [(132,214),(142,213),(143,228),(131,229)], "N")        # neck in shadow under the chin
put(s2, 136, 199, [
 # x136 ............ x153
 "mmmmmmmmmmmmmmdO..",   # 199
 "mmmmmmmmmmmmmmdO..",   # 200
 "mmmmmmmmmmmmmdDO..",   # 201
 "mmmmmmmmmmmmmdO...",   # 202
 "mmmmmmmmmmmmddO...",   # 203
 "mmmmmmmmmmmmdO....",   # 204
 "mmmmmmmmmmmddO....",   # 205
 "mmmmmmmmmmddO.....",   # 206
 "mmmmmmmmmddO......",   # 207
 "mmmmmmmmddDO......",   # 208
 "mmmmmmmdDOO.......",   # 209
 "mmmmmmdDO.........",   # 210
 "mmmmmdDOO.........",   # 211
 "mmmddDOO..........",   # 212
 "kOOOOOO...........",   # 213
 "rrrrrr............",   # 214
 "rrrrr.............",   # 215
])
put(s2, 132, 228, ["kkkkkkkkkkkk"])                              # collar line
# 2) the raised forearm, elbow forward on the right.
poly(s2, [(151,204),(159,202),(168,234),(167,241),(160,243),(156,238)], "n")
poly(s2, [(159,202),(161,203),(169,234),(167,236)], "d")          # far edge in shade
poly(s2, [(151,204),(153,204),(158,238),(156,238)], "m")          # lit edge (lamp upper left)
ImageDraw.Draw(s2).line([(150,204),(155,238),(159,244),(167,242),(170,234),(161,201)], fill=P["O"])
put(s2, 149, 198, [                                               # cuff (dark band) at the wrist
 "..OOOOOOOOO..",
 ".OccCCCCCCO..",
 ".OCCCCCCCCO..",
 "..OCCCCCCCCO.",
 "..OOOOOOOOOO.",
])
# 3) hand: back of the left hand, fingers into the hair above the ear, thumb toward the cheek.
put(s2, 143, 179, [
 # x143 ............ x158
 "....HO.OHO......",   # 179 hair falls over the finger tips
 "...hHOmOHhO.O...",   # 180
 "..OHhOmmOhmOmO..",   # 181
 "..OmOmmmOmmOmmO.",   # 182
 "..OmmOmmmOmmOmO.",   # 183
 "..OmmmOmmmOmmmO.",   # 184
 "...OmmmmmmmmmdO.",   # 185
 "...OmmmmmmmmmdO.",   # 186
 "..OmOmmmmmmmmdO.",   # 187 thumb starts on the cheek side
 "..OmmOmmmmmmddO.",   # 188
 "..OmmOnmmmmmddO.",   # 189
 "...OmmOnmmmmdO..",   # 190
 "...OmmOnnmmmdO..",   # 191
 "....OmOnnnndO...",   # 192
 "....OOOnnnddO...",   # 193
 "......OnnnddO...",   # 194
 "......OnnddDO...",   # 195
 "......OnnddDO...",   # 196
 ".......OnndDO...",   # 197
])
s2.save(OUT + "/still2.png")

# ---- still 3: hand back at the chin, the side lock now tucked ----
s3 = base.copy()
for y in range(194, 201):                                         # the loose curl off the cheek goes
    for x in range(151, 159):
        s3.putpixel((x, y), s3.getpixel((x, 192)) if x > 152 else s3.getpixel((x, y)))
put(s3, 147, 190, [                                               # small ear showing where the hair was tucked
 ".hhO..",
 "hOmdO.",
 "hOmdO.",
 "hOndO.",
 ".OOO..",
])
s3.save(OUT + "/still3.png")
base.save(OUT + "/still1.png")
