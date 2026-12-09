"""Wren's goggles as a small glTF prop (glTF axes: +Y up, +Z forward), origin = head centre at goggle height.
Two bronze rims + amber lenses on the front, a dark strap around the head. Vertex colours only.

usage: python -I make_goggles.py OUT.glb [--head_r 0.53] [--lens_r 0.15] [--gap 0.19]
"""
import argparse
import numpy as np, trimesh

ap = argparse.ArgumentParser()
ap.add_argument("out"); ap.add_argument("--head_r", type=float, default=0.53)
ap.add_argument("--lens_r", type=float, default=0.15); ap.add_argument("--gap", type=float, default=0.19)
ap.add_argument("--strap_r", type=float, default=0.0, help="strap ring radius, 0 = no strap")
ap.add_argument("--front", type=float, default=0.56, help="lens distance in front of the head centre")
a = ap.parse_args()

def coloured(m, hexc):
    # glTF COLOR_0 is linear: convert the sRGB design colour so renderers show the intended value
    c = [round(255 * (int(hexc[i:i + 2], 16) / 255) ** 2.2) for i in (1, 3, 5)] + [255]
    m.visual.face_colors = np.tile(c, (len(m.faces), 1))
    return m

parts = []
for sx in (-1, 1):
    x = sx * a.gap
    z = np.sqrt(max(a.front ** 2 - x ** 2, 0))
    rim = trimesh.creation.torus(major_radius=a.lens_r, minor_radius=0.045, major_sections=24, minor_sections=8)
    rim.apply_translation([x, 0, z]); parts.append(coloured(rim, "#9a6a34"))
    lens = trimesh.creation.cylinder(radius=a.lens_r, height=0.05, sections=24)
    lens.apply_translation([x, 0, z + 0.025]); parts.append(coloured(lens, "#f4a63c"))
    glint = trimesh.creation.cylinder(radius=a.lens_r * 0.35, height=0.06, sections=12)
    glint.apply_translation([x - a.lens_r * 0.35, a.lens_r * 0.35, z + 0.04]); parts.append(coloured(glint, "#ffe9b0"))
if a.strap_r > 0:   # off by default: at game size a strap ring reads as a floating halo
    strap = trimesh.creation.torus(major_radius=a.strap_r, minor_radius=0.035, major_sections=40, minor_sections=6)
    strap.apply_transform(trimesh.transformations.rotation_matrix(np.pi / 2, [1, 0, 0]))
    parts.append(coloured(strap, "#3a3446"))
bridge = trimesh.creation.box(extents=[2 * a.gap - 2 * a.lens_r + 0.04, 0.05, 0.05])
bridge.apply_translation([0, 0, a.front]); parts.append(coloured(bridge, "#9a6a34"))
m = trimesh.util.concatenate(parts)
m.export(a.out)
print("ok", a.out, len(m.faces), "faces, bounds", m.bounds.round(2).tolist())
