"""E2b: re-colour an image->3D mesh by projecting the ORIGINAL concept image onto its camera-facing surface.

TripoSR's vertex colours are blurred guesses. The input image is the only sharp truth we have, so for every
vertex that is visible from the input camera (front, z-buffer test, normal facing) take the concept pixel colour.
Hidden vertices keep the TripoSR colour. Camera is approximated as orthographic and fitted by matching the
projected mesh bounding box to the concept's alpha bounding box.

usage: python -I project_colors.py MESH.obj CONCEPT_INPUT.png OUT.ply --up z --yaw0 270
       (CONCEPT_INPUT.png = the *-input.png TripoSR saved: grey bg 0.5)
"""
import argparse, math
import numpy as np, trimesh
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("mesh"); ap.add_argument("img"); ap.add_argument("out")
ap.add_argument("--up", default="z"); ap.add_argument("--yaw0", type=float, default=270)
a = ap.parse_args()

m = trimesh.load(a.mesh, force="mesh", process=False)
v = np.asarray(m.vertices, float)
if a.up == "z":
    v = v[:, [0, 2, 1]] * [1, 1, -1]
f = np.asarray(m.faces)
vc = np.asarray(m.visual.vertex_colors)[:, :3].astype(float)
y = math.radians(a.yaw0)
R = np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]])
p = v @ R.T                                   # camera space, looking down -z
im = np.asarray(Image.open(a.img).convert("RGB")).astype(float)
grey = np.abs(im - 127.5).sum(-1) > 12        # TripoSR input: subject on 0.5 grey
ys, xs = np.nonzero(grey)
bx0, bx1, by0, by1 = xs.min(), xs.max(), ys.min(), ys.max()
sx = (p[:, 0] - p[:, 0].min()) / np.ptp(p[:, 0]) * (bx1 - bx0) + bx0
sy = (p[:, 1].max() - p[:, 1]) / np.ptp(p[:, 1]) * (by1 - by0) + by0
# visibility: coarse z-buffer at image resolution / 2
H, W = im.shape[:2]; k = 2
zb = np.full((H // k + 1, W // k + 1), -1e9)
ix, iy = (sx / k).astype(int), (sy / k).astype(int)
tri_c = p[f].mean(1)
# rasterize triangle centroids + vertices into the buffer (dense meshes: good enough)
np.maximum.at(zb, (iy, ix), p[:, 2])
n = np.asarray(trimesh.Trimesh(v @ R.T, f, process=False).vertex_normals)
vis = (p[:, 2] >= zb[iy, ix] - 0.02) & (n[:, 2] > 0.15)
cx = np.clip(sx.round().astype(int), 0, W - 1); cy = np.clip(sy.round().astype(int), 0, H - 1)
col = im[cy, cx]
ok = vis & grey[cy, cx]
w = np.clip((n[:, 2] - 0.15) / 0.35, 0, 1)[:, None]   # blend at grazing angles
vc[ok] = (w[ok] * col[ok] + (1 - w[ok]) * vc[ok])
print("projected", int(ok.sum()), "of", len(v), "vertices")
out = trimesh.Trimesh(np.asarray(m.vertices), f, vertex_colors=np.c_[vc.astype(np.uint8), np.full(len(v), 255, np.uint8)], process=False)
out.export(a.out)
