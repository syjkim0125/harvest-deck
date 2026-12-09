"""1x sprite sheets (rows = directions, cols = frames) and integer-scaled GIF previews."""
import sys, json, os
from PIL import Image
D, clip, prefix, scale = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
man = json.load(open(os.path.join(D, "manifest_%s.json" % clip)))
names = man["names"]; dirs = []
for n in names:
    d = n.split("_")[-2]
    if d not in dirs: dirs.append(d)
nf = len(names) // len(dirs)
fr = man["frames"]; span = (man["clip_range"][1] - man["clip_range"][0] + 1)
ms = int(round(1000 * span / man["fps"] / nf))
ims = {n: Image.open(os.path.join(D, n + "_px.png")) for n in names}
w, h = ims[names[0]].size
sheet = Image.new("RGBA", (w * nf, h * len(dirs)), (0, 0, 0, 0))
for r, d in enumerate(dirs):
    for c in range(nf): sheet.alpha_composite(ims["%s_%s_%02d" % (prefix, d, c)], (w * c, h * r))
sheet.save(os.path.join(D, "%s_sheet_1x.png" % prefix))
bg = (58, 92, 78, 255)
frames = []
for c in range(nf):
    f = Image.new("RGBA", (w * len(dirs), h), bg)
    for r, d in enumerate(dirs): f.alpha_composite(ims["%s_%s_%02d" % (prefix, d, c)], (w * r, 0))
    frames.append(f.convert("RGB").resize((f.width * scale, f.height * scale), Image.NEAREST))
frames[0].save(os.path.join(D, "%s_%dx.gif" % (prefix, scale)), save_all=True, append_images=frames[1:], duration=ms, loop=0)
print(prefix, "dirs", dirs, "frames", nf, "ms/frame", ms, "cell", (w, h))
