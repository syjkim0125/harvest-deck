"""1x scene: ship + character + pet on one 640x360 ground at native pixels, next to the reference frame; plus a
grid/palette check of every sprite (binary alpha, palette-only colours)."""
import glob, sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import vc_common as C
pal = set(tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) for h in C.palette_spec()["colors"])
bad = 0; n = 0
for f in glob.glob("out/ace2/*_px.png") + glob.glob("out/pet/*_px.png") + glob.glob("out/ship/*_px.png"):
    a = np.array(Image.open(f)); n += 1
    al = set(np.unique(a[..., 3]).tolist()); cols = set(map(tuple, a[a[..., 3] > 0][:, :3].tolist()))
    if not al <= {0, 255} or not cols <= pal: bad += 1; print("BAD", f, al, len(cols - pal))
print("checked", n, "sprites, bad", bad, "palette size", len(pal))
bg = (52, 84, 70, 255)
frames = []
man_w = json.load(open("out/ace2/manifest_human_walk.json")); man_p = json.load(open("out/pet/manifest_fox_walk.json"))
for i in range(8):
    s = Image.new("RGBA", (640, 360), bg)
    s.alpha_composite(Image.open("out/ship/ship_SE_%02d_px.png" % (i % 4)), (60 - 0, 20))
    s.alpha_composite(Image.open("out/ace2/walk_SE_%02d_px.png" % i), (300, 170))
    s.alpha_composite(Image.open("out/pet/petwalk_SE_%02d_px.png" % i), (262, 190))
    s.alpha_composite(Image.open("out/ace2/jog_SW_%02d_px.png" % i), (420, 230))
    s.alpha_composite(Image.open("out/pet/petrun_S_%02d_px.png" % (i % 6)), (470, 250))
    frames.append(s)
ref = Image.open("ref/f0.png").convert("RGBA")
cmp_ = Image.new("RGBA", (1288, 360), (255, 255, 255, 255)); cmp_.paste(ref, (0, 0)); cmp_.alpha_composite(frames[0], (648, 0))
cmp_.save("out/scene_v2_compare_1x.png")
cmp_.resize((cmp_.width * 2, cmp_.height * 2), Image.NEAREST).save("out/scene_v2_compare_2x.png")
g = [f.convert("RGB").resize((1280, 720), Image.NEAREST) for f in frames]
g[0].save("out/scene_v2_2x.gif", save_all=True, append_images=g[1:], duration=170, loop=0)
