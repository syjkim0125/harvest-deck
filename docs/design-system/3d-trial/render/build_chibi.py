"""E11: Wren (렌) as a code-built chibi 3D model — primitives only, no AI, no downloaded mesh.

Every part is a trimesh primitive with a flat colour, rigidly attached to one joint of a tiny skeleton.
A procedural walk / punch / idle is computed per frame and the posed meshes are written as an .npz that
mesh2pixel.py renders (frames v{k}, f{k}, c{k}; y-up, +z = front).

Colours are read off the concept (docs/design-system/3d-trial/input/wren-front.png).
usage: python -I build_chibi.py OUT.npz [--anim walk|punch|idle] [--frames 6] [--glb OUT.glb]
"""
import argparse, math
import numpy as np
import trimesh
from trimesh.transformations import rotation_matrix, translation_matrix

C = {  # sRGB
    "skin": "#f5d2b6", "hair": "#e9e6e0", "hair_d": "#c9c4bf", "eye": "#2a2430", "brow": "#8f8a90",
    "gog": "#9a6a34", "lens": "#f4a63c", "glint": "#ffe9b0", "scarf": "#f5b72e", "fur": "#d8cdbd",
    "navy": "#4a466e", "olive": "#8c8a58", "cuff": "#e6dcc4", "glove": "#36344e", "belt": "#e6dcc4",
    "buckle": "#c99a3a", "pants": "#e6dcc4", "pouch": "#7d7a4e", "boot": "#3a3852", "trim": "#f0b23a",
    "sole": "#26243a",
}
rgb = {k: np.array([int(v[i:i + 2], 16) for i in (1, 3, 5)], float) for k, v in C.items()}

# skeleton: name -> (parent, rest offset from parent)
JOINTS = {
    "root": (None, (0, 0, 0)), "hips": ("root", (0, 0.80, 0)), "chest": ("hips", (0, 0.28, 0)),
    "head": ("chest", (0, 0.36, 0)),
    "arm.l": ("chest", (0.36, 0.22, 0)), "fore.l": ("arm.l", (0, -0.30, 0)),
    "arm.r": ("chest", (-0.36, 0.22, 0)), "fore.r": ("arm.r", (0, -0.30, 0)),
    "leg.l": ("hips", (0.14, -0.05, 0)), "shin.l": ("leg.l", (0, -0.33, 0)),
    "leg.r": ("hips", (-0.15, -0.05, 0)), "shin.r": ("leg.r", (0, -0.33, 0)),
}
PARTS = []  # (joint, mesh in joint-local space, colour)


def part(joint, mesh, col, T=None):
    if T is not None:
        mesh.apply_transform(T)
    PARTS.append((joint, mesh, rgb[col]))


def ell(r, s=(1, 1, 1), sub=2):
    m = trimesh.creation.icosphere(subdivisions=sub, radius=r)
    m.apply_scale(s)
    return m


def at(x, y, z):
    return translation_matrix((x, y, z))


def rot(a, axis):
    return rotation_matrix(math.radians(a), axis)


# ---- head (big chibi head) ----
part("head", ell(0.56, (1.0, 0.93, 0.92)), "skin", at(0, 0.44, 0.02))
for sx in (-1, 1):                                       # eyes: tall dark ovals + tiny highlight
    part("head", ell(0.075, (0.8, 1.3, 0.5), 1), "eye", at(sx * 0.19, 0.40, 0.50))
    part("head", ell(0.025, (1, 1, 0.5), 1), "glint", at(sx * 0.19 + 0.025, 0.45, 0.535))
part("head", ell(0.58, (1.04, 0.70, 0.95)), "hair", at(0, 0.70, -0.12))   # hair cap (top/back)
part("head", ell(0.54, (1.02, 0.9, 0.8)), "hair_d", at(0, 0.42, -0.18))  # back of head
rng = np.random.default_rng(7)
spikes = [(-30, 20), (0, 25), (30, 20), (-60, 5), (60, 5), (-15, 45), (15, 45), (-45, 35), (45, 35),
          (-80, -10), (80, -10), (180, 10), (150, 15), (-150, 15), (120, 0), (-120, 0)]
for az, el in spikes:                                     # short spiky tufts radiating from the cap
    cone = trimesh.creation.cone(radius=0.15, height=0.36, sections=6)
    cone.apply_transform(rot(-90, (1, 0, 0)))            # point along +z
    a, e = math.radians(az), math.radians(el)
    d = np.array([math.sin(a) * math.cos(e), math.sin(e) + 0.25, math.cos(a) * math.cos(e)])
    d /= np.linalg.norm(d)
    z = np.array([0, 0, 1.0]); ax = np.cross(z, d); ang = math.acos(np.clip(z @ d, -1, 1))
    R = rotation_matrix(ang, ax) if np.linalg.norm(ax) > 1e-6 else np.eye(4)
    part("head", cone, "hair", at(*(np.array([0, 0.62, -0.03]) + d * 0.44)) @ R)
# fringe over the forehead (keeps the face open)
for x in (-0.28, -0.1, 0.1, 0.28):
    c = trimesh.creation.cone(radius=0.12, height=0.24, sections=6)
    c.apply_transform(rot(180, (1, 0, 0)))
    part("head", c, "hair", at(x, 0.78, 0.42) @ rot(-35, (1, 0, 0)))
# goggles pushed up on the forehead
for sx in (-1, 1):
    rim = trimesh.creation.torus(major_radius=0.14, minor_radius=0.035, major_sections=16, minor_sections=6)
    part("head", rim, "gog", at(sx * 0.18, 0.80, 0.44) @ rot(-30, (1, 0, 0)))
    lens = trimesh.creation.cylinder(radius=0.13, height=0.04, sections=16)
    part("head", lens, "lens", at(sx * 0.18, 0.80, 0.45) @ rot(-30, (1, 0, 0)))
    part("head", ell(0.035, (1, 1, 0.4), 1), "glint", at(sx * 0.18 - 0.05, 0.86, 0.49))
strap = trimesh.creation.torus(major_radius=0.53, minor_radius=0.03, major_sections=32, minor_sections=5)
part("head", strap, "gog", at(0, 0.80, -0.03) @ rot(90, (1, 0, 0)) @ rot(-15, (1, 0, 0)))

# ---- torso ----
torso = trimesh.creation.capsule(height=0.22, radius=0.27, count=[12, 8])
torso.apply_scale((1.0, 0.85, 1.0))                      # a little flatter front-to-back
part("chest", torso, "navy", at(0, -0.02, 0) @ rot(90, (1, 0, 0)))
part("chest", trimesh.creation.torus(major_radius=0.27, minor_radius=0.11, major_sections=20, minor_sections=6),
     "fur", at(0, 0.24, -0.01) @ rot(90, (1, 0, 0)))                          # fur collar
wedge = trimesh.creation.cone(radius=0.2, height=0.3, sections=3)
wedge.apply_scale((1.0, 1.0, 0.35))
part("chest", wedge, "scarf", at(0, 0.12, 0.33) @ rot(90, (1, 0, 0)) @ rot(180, (0, 0, 1)))   # scarf front triangle
part("chest", trimesh.creation.cylinder(radius=0.2, height=0.1, sections=12), "scarf", at(0, 0.28, 0.03) @ rot(90, (1, 0, 0)))
for (x, y, z, s) in [(0.17, 0.05, 0.2, 0.09), (-0.12, -0.08, 0.22, 0.08), (0.2, -0.12, 0.1, 0.07),
                     (-0.22, 0.08, 0.05, 0.08), (0.0, -0.05, -0.25, 0.1)]:
    part("chest", trimesh.creation.box(extents=(s * 1.4, s, 0.03)), "olive", at(x, y, z))  # camo patches
part("hips", trimesh.creation.cylinder(radius=0.25, height=0.07, sections=16), "belt", at(0, 0.04, 0) @ rot(90, (1, 0, 0)))
part("hips", trimesh.creation.box(extents=(0.1, 0.07, 0.03)), "buckle", at(0, 0.04, 0.24))
part("hips", ell(0.24, (1.0, 0.55, 0.85)), "pants", at(0, -0.04, 0))

# ---- arms ----
for s in ("l", "r"):
    sx = 1 if s == "l" else -1
    part("arm." + s, trimesh.creation.capsule(height=0.16, radius=0.11, count=[8, 6]), "navy",
         at(0, -0.12, 0) @ rot(90, (1, 0, 0)))
    part("fore." + s, trimesh.creation.cylinder(radius=0.115, height=0.08, sections=10), "cuff", at(0, 0.02, 0) @ rot(90, (1, 0, 0)))
    part("fore." + s, trimesh.creation.capsule(height=0.1, radius=0.09, count=[8, 6]), "navy",
         at(0, -0.08, 0) @ rot(90, (1, 0, 0)))
    part("fore." + s, ell(0.1, (1, 1.05, 1)), "glove", at(0, -0.22, 0.01))
    # ---- legs ----
    part("leg." + s, trimesh.creation.capsule(height=0.12, radius=0.14, count=[8, 6]), "pants",
         at(0, -0.16, 0) @ rot(90, (1, 0, 0)))
    part("leg." + s, trimesh.creation.box(extents=(0.06, 0.13, 0.12)), "pouch", at(sx * 0.15, -0.18, 0.02))
    part("shin." + s, trimesh.creation.capsule(height=0.04, radius=0.12, count=[8, 6]), "pants",
         at(0, -0.03, 0) @ rot(90, (1, 0, 0)))
    part("shin." + s, trimesh.creation.box(extents=(0.25, 0.2, 0.34)), "boot", at(0, -0.2, 0.05))
    part("shin." + s, trimesh.creation.box(extents=(0.26, 0.05, 0.35)), "trim", at(0, -0.11, 0.05))
    part("shin." + s, trimesh.creation.box(extents=(0.26, 0.05, 0.36)), "sole", at(0, -0.31, 0.05))


def pose(anim, t):
    """joint -> local rotation (4x4) for phase t in [0,1); plus root bob"""
    p = 2 * math.pi * t
    R = {j: np.eye(4) for j in JOINTS}
    bob = 0.0
    if anim == "walk":
        sw = math.sin(p)
        R["leg.l"] = rot(-35 * sw, (1, 0, 0)); R["leg.r"] = rot(35 * sw, (1, 0, 0))
        R["shin.l"] = rot(max(0, 40 * math.sin(p + math.pi / 2)), (1, 0, 0))
        R["shin.r"] = rot(max(0, 40 * math.sin(p - math.pi / 2)), (1, 0, 0))
        R["arm.l"] = rot(30 * sw, (1, 0, 0)) @ rot(8, (0, 0, 1)); R["arm.r"] = rot(-30 * sw, (1, 0, 0)) @ rot(-8, (0, 0, 1))
        R["fore.l"] = rot(-20, (1, 0, 0)); R["fore.r"] = rot(-20, (1, 0, 0))
        R["head"] = rot(3 * math.sin(2 * p), (0, 0, 1))
        bob = 0.04 * abs(math.cos(p))
    elif anim == "punch":
        k = math.sin(math.pi * t) ** 2                      # 0 -> 1 -> 0
        R["arm.r"] = rot(-85 * k, (1, 0, 0)) @ rot(-8, (0, 0, 1)); R["fore.r"] = rot(-60 * (1 - k), (1, 0, 0))
        R["arm.l"] = rot(-30, (1, 0, 0)) @ rot(8, (0, 0, 1)); R["fore.l"] = rot(-90, (1, 0, 0))
        R["chest"] = rot(-20 * k, (0, 1, 0)); R["leg.l"] = rot(-20, (1, 0, 0)); R["leg.r"] = rot(15, (1, 0, 0))
    else:  # idle breathe
        R["chest"] = rot(2 * math.sin(p), (1, 0, 0)); R["arm.l"] = rot(6, (0, 0, 1)); R["arm.r"] = rot(-6, (0, 0, 1))
        bob = 0.015 * math.sin(p)
    return R, bob


def world_mats(R, bob):
    W = {}
    for j, (par, off) in JOINTS.items():           # dict order is parent-first
        L = at(*off) @ R[j]
        W[j] = (W[par] if par else at(0, bob, 0)) @ L
    return W


def frame(anim, t):
    R, bob = pose(anim, t)
    W = world_mats(R, bob)
    V, F, Cc, off = [], [], [], 0
    for j, m, col in PARTS:
        v = trimesh.transform_points(m.vertices, W[j])
        V.append(v); F.append(m.faces + off); Cc.append(np.repeat(col[None], len(m.faces), 0)); off += len(v)
    return np.concatenate(V), np.concatenate(F), np.concatenate(Cc)


ap = argparse.ArgumentParser()
ap.add_argument("out"); ap.add_argument("--anim", default="walk"); ap.add_argument("--frames", type=int, default=6)
ap.add_argument("--glb", default=None)
a = ap.parse_args()
out = {}
for k in range(a.frames):
    v, f, c = frame(a.anim, k / a.frames)
    out[f"v{k}"], out[f"f{k}"], out[f"c{k}"] = v, f, c
np.savez_compressed(a.out, n=a.frames, **out)
if a.glb:
    v, f, c = frame("idle", 0)
    trimesh.Trimesh(v, f, face_colors=np.c_[c, np.full(len(c), 255)].astype(np.uint8), process=False).export(a.glb)
print("ok", a.out, a.anim, a.frames, "frames,", len(out["f0"]), "faces,", len(PARTS), "parts")
