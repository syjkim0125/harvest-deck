"""Restyle a KayKit (palette-atlas) character .glb: recolour atlas swatches and hide mesh nodes. Pure Python.

KayKit textures are 8x4 swatches (128x256 px each, vertical light->dark ramps). A swatch is recoloured by
new = target_rgb * (orig_luminance / swatch_mean_luminance), so its gradient and side stripe are kept.
Hidden nodes simply lose their `mesh` reference (skeleton and animations untouched).

usage: python -I kaykit_restyle.py IN.glb OUT.glb --hide Knife,Rogue_Cape --swatch 0,1=#eeeae2 --swatch 1,0=#4b4a6e
"""
import argparse, io, json, struct
import numpy as np
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("src"); ap.add_argument("out")
ap.add_argument("--hide", default="")
ap.add_argument("--swatch", action="append", default=[], help="row,col=#rrggbb")
ap.add_argument("--cols", type=int, default=8); ap.add_argument("--rows", type=int, default=4)
ap.add_argument("--atlas_out", default=None, help="also save the recoloured atlas PNG")
a = ap.parse_args()

b = open(a.src, "rb").read()
jlen = struct.unpack("<I", b[12:16])[0]
J = json.loads(b[20:20 + jlen])
off = 20 + jlen
blen = struct.unpack("<I", b[off:off + 4])[0]
BIN = bytearray(b[off + 8: off + 8 + blen])

hide = set(x for x in a.hide.split(",") if x)
for nd in J["nodes"]:
    if nd.get("name") in hide and "mesh" in nd:
        del nd["mesh"]; nd.pop("skin", None)

img = J["images"][0]; bv = J["bufferViews"][img["bufferView"]]
raw = bytes(BIN[bv.get("byteOffset", 0): bv.get("byteOffset", 0) + bv["byteLength"]])
im = np.asarray(Image.open(io.BytesIO(raw)).convert("RGBA")).astype(float)
H, W = im.shape[:2]; sw, sh = W // a.cols, H // a.rows
for s in a.swatch:
    rc, hexc = s.split("=")
    r, c = (int(x) for x in rc.split(","))
    t = np.array([int(hexc[i:i + 2], 16) for i in (1, 3, 5)], float)
    reg = im[r * sh:(r + 1) * sh, c * sw:(c + 1) * sw, :3]
    lum = reg @ [0.299, 0.587, 0.114]
    ratio = (lum / max(lum.mean(), 1e-3))[..., None]
    im[r * sh:(r + 1) * sh, c * sw:(c + 1) * sw, :3] = np.clip(t * ratio, 0, 255)
buf = io.BytesIO(); Image.fromarray(im.astype(np.uint8), "RGBA").save(buf, "PNG"); png = buf.getvalue()
if a.atlas_out:
    open(a.atlas_out, "wb").write(png)
# append the new image as a new bufferView (old bytes stay, unused)
while len(BIN) % 4: BIN.append(0)
J["bufferViews"].append({"buffer": 0, "byteOffset": len(BIN), "byteLength": len(png)})
BIN += png
while len(BIN) % 4: BIN.append(0)
img["bufferView"] = len(J["bufferViews"]) - 1
J["buffers"][0]["byteLength"] = len(BIN)
js = json.dumps(J, separators=(",", ":")).encode()
while len(js) % 4: js += b" "
total = 12 + 8 + len(js) + 8 + len(BIN)
out = struct.pack("<III", 0x46546C67, 2, total) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(BIN), b"BIN\x00") + bytes(BIN)
open(a.out, "wb").write(out)
print("ok", a.out, "hidden", sorted(hide), "swatches", len(a.swatch))
