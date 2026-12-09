"""Sparrow-class courier (game/art/courier.svg top view, DEV-013) as a landed low-poly hard-surface model, rendered on
the same camera and PPM as the character and pet: 8-direction turntable x engine-glow pulse frames.

usage: bpy-python build_ship.py NFRAMES OUTDIR [DIRS]
"""
import sys, os, math, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
from mathutils import Vector, Matrix
import vc_common as C
import vc_geo as G

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
NF, OUT = int(argv[0]), argv[1]
DIRS = argv[2].split(",") if len(argv) > 2 else C.DIRS
W, H, PIV = 240, 150, (120, 108)
L = 5.0; LAT = 115 / 315 * L          # courier.svg proportions: 315 px long, +-115 px wide

bpy.ops.wm.read_factory_settings(use_empty=True)
root = bpy.data.objects.new("ship", None); bpy.context.scene.collection.objects.link(root)

def P(xn, yl):
    """courier.svg top-view coords (xn 0 rear .. 1 nose, yl -1..1 lateral) -> metres, nose toward -Y"""
    return (yl * LAT, -(xn - 0.5) * L)

def prism(name, key, poly, z0, z1, top_scale=1.0, top_shift=(0, 0)):
    bm = bmesh.new(); pts = [Vector((*p, 0)) for p in poly]
    c = sum(pts, Vector()) / len(pts)
    bot = [bm.verts.new((p.x, p.y, z0)) for p in pts]
    top = [bm.verts.new((c.x + (p.x - c.x) * top_scale + top_shift[0], c.y + (p.y - c.y) * top_scale + top_shift[1], z1)) for p in pts]
    n = len(pts)
    bm.faces.new(list(reversed(bot))); bm.faces.new(top)
    for i in range(n):
        bm.faces.new((bot[i], bot[(i + 1) % n], top[(i + 1) % n], top[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = G._finish(name, bm, key, False); o.parent = root; return o

def parent(o): o.parent = root; return o

outer = [P(0, -0.55), P(0.37, -0.98), P(0.79, -0.66), P(0.93, -0.3), P(1.0, 0), P(0.93, 0.3), P(0.79, 0.66), P(0.37, 0.98), P(0, 0.55), P(0.04, 0)]
prism("hull_low", "navy", [(x * 0.9, y * 0.94) for x, y in outer], 0.42, 0.62, 1.04)
prism("hull", "navy", outer, 0.62, 0.86, 0.97)
deck = [P(0.06, -0.42), P(0.38, -0.8), P(0.76, -0.55), P(0.9, -0.24), P(0.96, 0), P(0.9, 0.24), P(0.76, 0.55), P(0.38, 0.8), P(0.06, 0.42), P(0.1, 0)]
prism("deck", "hull", deck, 0.86, 1.1, 0.9, (0, -0.05))
# raised centre spine, cockpit canopy, orange cargo hatch
spine = [P(0.12, -0.2), P(0.55, -0.26), P(0.86, -0.12), P(0.9, 0), P(0.86, 0.12), P(0.55, 0.26), P(0.12, 0.2)]
prism("spine", "navy", spine, 1.08, 1.26, 0.9)
cx, cy = P(0.72, 0)
G.ellipsoid("glass_canopy", "glass", Vector((cx, cy, 1.27)), (0.42, 0.62, 0.2), seg=(10, 6), smooth=False); parent(G.PARTS[-1])
hx, hy = P(0.33, 0)
G.box("hatch", "accent", Vector((hx, hy, 1.27)), (0.6, 1.3, 0.06), bevel=0.03); parent(G.PARTS[-1])
for s in (1, -1):
    px_, py_ = P(0.3, 0.55 * s)
    G.box("sidepanel_%d" % s, "navy", Vector((px_, py_, 1.12)), (0.5, 1.4, 0.06), rot=G.rot_z(-14 * s)); parent(G.PARTS[-1])
    lx, ly = P(0.4, 0.68 * s)
    G.ellipsoid("glow_light_%d" % s, "jet", Vector((lx, ly, 1.14)), (0.07, 0.07, 0.05), seg=(6, 4)); parent(G.PARTS[-1])
    # engines at the rear, mint exhaust
    ex, ey = P(0.0, 0.24 * s)
    G.box("engine_%d" % s, "metal", Vector((ex, ey + 0.1, 0.82)), (0.62, 0.7, 0.42), bevel=0.05); parent(G.PARTS[-1])
    G.box("enginecap_%d" % s, "hull", Vector((ex, ey + 0.05, 1.05)), (0.5, 0.55, 0.06)); parent(G.PARTS[-1])
# landing gear: three struts + pads
for i, (xn, yl) in enumerate(((0.82, 0), (0.18, 0.55), (0.18, -0.55))):
    gx, gy = P(xn, yl)
    G.tube("gear_%d" % i, "metal", Vector((gx, gy, 0.5)), Vector((gx, gy, 0.06)), 0.07, 0.06, seg=6, smooth=False); parent(G.PARTS[-1])
    G.box("gearpad_%d" % i, "metal", Vector((gx, gy, 0.04)), (0.34, 0.34, 0.08)); parent(G.PARTS[-1])
jets = []
for s in (1, -1):
    ex, ey = P(0.0, 0.24 * s)
    o = G.ellipsoid("jet_%d" % s, "jet", Vector((0, 0, 0)), (0.2, 0.12, 0.16), seg=(8, 6))
    o.location = (ex, ey + 0.47, 0.82); parent(o); jets.append(o)

if os.environ.get("VC_EXPORT"):
    bpy.context.scene.frame_start, bpy.context.scene.frame_end = 0, 0
    C.export_glb(os.environ["VC_EXPORT"], [root] + G.PARTS); sys.exit(0)

sc, cam, R = C.blender_setup(W, H, PIV)
idm = C.id_material(); ids = C.tag_parts(G.PARTS)
os.makedirs(OUT, exist_ok=True)
names = []
for d in DIRS:
    root.rotation_euler = (0, 0, math.radians(45 * C.DIRS.index(d)))
    for i in range(NF):   # engine idle pulse: exhaust length 1.0 -> 1.9 -> 1.0
        k = 1.0 + 0.9 * (0.5 - 0.5 * math.cos(2 * math.pi * i / NF))
        for o in jets: o.scale = (1.0, k, 1.0 + 0.15 * (k - 1))
        bpy.context.view_layer.update()
        n = "ship_%s_%02d" % (d, i); C.render_frame(sc, R, OUT, n, idm, ids); names.append(n)
json.dump({"names": names, "frames": list(range(NF)), "clip": "ship_idle", "W": W, "H": H, "pivot": PIV,
           "fps": 8, "clip_range": [0, NF - 1]}, open(os.path.join(OUT, "manifest_ship_idle.json"), "w"))
print("DONE", len(names))
