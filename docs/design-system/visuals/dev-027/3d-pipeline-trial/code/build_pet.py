"""Chibi pet (B-3 study look: lavender fur, cream muzzle/belly, long ears, two glowing antennae, red scarf, satchel,
fluffy tail) on the Mesh2Motion CC0 fox rig + mocap clip; same camera and PPM as the character.

usage: bpy-python build_pet.py CLIP NFRAMES OUTDIR [DIRS]     (CLIP: fox_walk, fox_run, fox_trot)
"""
import sys, os, math, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import vc_common as C
import vc_geo as G

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
CLIP, NF, OUT = argv[0], int(argv[1]), argv[2]
DIRS = argv[3].split(",") if len(argv) > 3 else C.DIRS
CLIPS = os.environ.get("VC_CLIPS", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "clips"))
W, H, PIV = 48, 40, (24, 34)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(CLIPS, CLIP + ".glb"))
arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
for o in list(bpy.data.objects):
    if o.type != "ARMATURE": bpy.data.objects.remove(o)
act = arm.animation_data.action
f0, f1 = [int(round(x)) for x in act.frame_range]

S, KL, KB, KN, KT = 0.36, 0.68, 0.45, 0.4, 0.32
def K(n):
    if n.startswith(("back_leg_pelvis", "front_leg_shoulder")): return ((S * KB,) * 3, S * KL)
    if "leg" in n: return ((S * KL,) * 3, S * KL)
    if n.startswith("tail"): return ((S * KT,) * 3, S * KT)
    if n.startswith(("spine_4", "spine_5")): return ((S * KN,) * 3, S * KN)
    if n == "head": return ((S * KN,) * 3, S * 0.6)
    if n == "hips": return ((S, S * KB, S * KL), S * KB)
    return ((S * KB,) * 3, S * KB)

bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.data.edit_bones
old = {b.name: (b.head.copy(), b.tail.copy()) for b in eb}
new = {}
def place(b):
    oh, ot = old[b.name]; ko, kl = K(b.name)
    if b.parent is None: h = oh.copy()
    else:
        ph = old[b.parent.name][0]; h = new[b.parent.name] + Vector([(oh - ph)[i] * ko[i] for i in range(3)])
    new[b.name] = h
    for c in b.children: place(c)
for b in eb: b.use_connect = False
for b in eb:
    if b.parent is None: place(b)
tips = [n for n in new if n.endswith(("leg_tip_l", "leg_tip_r"))]
lift = 0.012 - min(new[n].z for n in tips)
for n in new:
    if n != "root": new[n].z += lift
for b in eb:
    oh, ot = old[b.name]; ko, kl = K(b.name)
    b.head = new[b.name]; b.tail = new[b.name] + (ot - oh) * kl
P = {b.name: (b.head.copy(), b.tail.copy()) for b in eb}
bpy.ops.object.mode_set(mode="OBJECT")

def fcurves(a):
    if hasattr(a, "layers") and len(a.layers):
        return [fc for l in a.layers for s in l.strips for cb in s.channelbags for fc in cb.fcurves]
    return list(a.fcurves)
for fc in fcurves(act):
    if fc.data_path.endswith("location") and ('"hips"' in fc.data_path or '"root"' in fc.data_path):
        for kp in fc.keyframe_points:
            kp.co.y *= S * KL; kp.handle_left.y *= S * KL; kp.handle_right.y *= S * KL
hd = lambda n: P[n][0]; tl = lambda n: P[n][1]
V = Vector; A = dict(arm=arm)
print("PET hips", tuple(round(x, 3) for x in hd("hips")), "head", tuple(round(x, 3) for x in hd("head")),
      "tail_tip", tuple(round(x, 3) for x in hd("tail_tip")))

# ---- parts ----
mid = (hd("spine_1") + hd("spine_3")) / 2
G.ellipsoid("body", "fur", mid + V((0, 0.0, 0.0)), (0.11, 0.15, 0.1), bone="spine_2", **A)
G.ellipsoid("belly", "cream", mid + V((0, -0.01, -0.04)), (0.085, 0.13, 0.065), bone="spine_2", **A)
G.ellipsoid("rump", "fur", hd("spine_1") + V((0, 0.01, 0.0)), (0.1, 0.1, 0.095), bone="hips", **A)
G.ellipsoid("chest", "cream", hd("spine_3") + V((0, -0.02, -0.02)), (0.09, 0.08, 0.09), bone="spine_3", **A)
for sd in ("l", "r"):
    for fb, up, lo, an, ft in (("front", "front_leg_upper_", "front_leg_lower_", "front_leg_ankle_", "front_leg_foot_"),
                                ("back", "back_leg_upper_", "back_leg_lower_", "back_leg_ankle_", "back_leg_foot_")):
        top = hd(("back_leg_pelvis_" if fb == "back" else "front_leg_shoulder_") + sd)
        G.tube("%s_thigh_%s" % (fb, sd), "fur", top, hd(up + sd), 0.055, 0.046, bone=("back_leg_pelvis_" if fb == "back" else "front_leg_shoulder_") + sd, **A)
        G.tube("%s_upper_%s" % (fb, sd), "fur", hd(up + sd), hd(lo + sd), 0.044, 0.04, bone=up + sd, **A)
        G.tube("%s_lower_%s" % (fb, sd), "cream", hd(lo + sd), hd(an + sd), 0.038, 0.036, bone=lo + sd, **A)
        G.ellipsoid("%s_paw_%s" % (fb, sd), "cream", hd(ft + sd) + V((0, -0.01, 0.005)), (0.042, 0.052, 0.03), bone=an + sd, **A, seg=(8, 6))
# neck + head
G.tube("neck", "fur", hd("spine_4"), hd("head"), 0.065, 0.06, bone="spine_5", **A)
hc = hd("head") + V((0, -0.05, 0.11)); HR = 0.165
G.ellipsoid("head", "fur", hc, (HR, HR * 0.95, HR * 0.92), bone="head", **A, seg=(14, 9))
G.ellipsoid("muzzle", "cream", hc + V((0, -HR * 0.78, -HR * 0.38)), (0.065, 0.055, 0.048), bone="head", **A, seg=(10, 7))
G.ellipsoid("cheeks", "cream", hc + V((0, -HR * 0.35, -HR * 0.45)), (0.11, 0.08, 0.055), bone="head", **A, seg=(10, 7))
G.ellipsoid("eye_nose", "eye", hc + V((0, -HR * 0.78 - 0.054, -HR * 0.26)), (0.018, 0.012, 0.013), bone="head", **A, seg=(6, 4))
for s in (1, -1):
    d = V((0.45 * s, -0.85, 0.18)).normalized()
    G.ellipsoid("eye_%d" % s, "eye", hc + d * HR * 0.97, (0.03, 0.026, 0.045), bone="head", **A, seg=(8, 6))
    G.ellipsoid("eyehi_%d" % s, "shirt", hc + d * (HR * 0.97 + 0.018) + V((0, 0, 0.012)), (0.008, 0.006, 0.008), bone="head", **A, seg=(6, 4))
    # long ears swept back and out, pink inside
    base = hc + V((0.085 * s, 0.03, HR * 0.7)); tip = base + V((0.11 * s, 0.1, 0.19))
    G.tube("ear_%d" % s, "fur", base, tip, 0.06, 0.016, bone="head", **A, seg=8, scale_xy=(1.0, 0.75))
    G.tube("earin_%d" % s, "pink", base + V((0.0, -0.018, 0.01)), tip + V((0, -0.012, -0.012)), 0.04, 0.008, bone="head", **A, seg=8, scale_xy=(1.0, 0.5))
    # antennae: two thin segments and a glowing bulb
    a0 = hc + V((0.03 * s, -0.02, HR * 0.9)); a1 = a0 + V((0.035 * s, 0.0, 0.14)); a2 = a1 + V((0.05 * s, -0.05, 0.06))
    G.tube("antenna_a_%d" % s, "navy", a0, a1, 0.011, 0.01, bone="head", **A, seg=5)
    G.tube("antenna_b_%d" % s, "navy", a1, a2, 0.01, 0.009, bone="head", **A, seg=5)
    G.ellipsoid("glow_%d" % s, "glow", a2, (0.04, 0.04, 0.04), bone="head", **A, seg=(8, 6))
# scarf, satchel
G.torus("scarf", "scarf", hd("spine_4") + V((0, 0.0, 0.0)), 0.075, 0.03, bone="spine_4", **A, rot=G.rot_x(70), scale=(1.1, 1, 1))
G.box("scarftail", "scarf", hd("spine_4") + V((0.045, -0.03, -0.04)), (0.04, 0.025, 0.065), bone="spine_4", **A, rot=G.rot_y(-20))
G.box("satchel", "leather", mid + V((0.11, 0.02, 0.0)), (0.045, 0.11, 0.085), bone="spine_2", **A, bevel=0.012)
G.box("strap", "leather", mid + V((0, -0.02, 0.095)), (0.22, 0.03, 0.014), bone="spine_2", **A)
# fluffy tail: overlapping puffs along the tail bones, cream tip
tb = ["tail_1", "tail_2", "tail_3", "tail_4"]
for i, b in enumerate(tb):
    r = (0.065, 0.085, 0.095, 0.085)[i]
    G.ellipsoid("tail_%d" % i, "fur", (hd(b) + tl(b)) / 2 + V((0, -0.01 * i, 0.05 + 0.055 * i)), (r, r * 1.1, r * 1.1), bone=b, **A, seg=(10, 7))
G.ellipsoid("tailtip", "cream", hd("tail_tip") + V((0, -0.04, 0.26)), (0.07, 0.07, 0.07), bone="tail_4", **A, seg=(8, 6))

if os.environ.get("VC_EXPORT"):
    bpy.context.scene.frame_start, bpy.context.scene.frame_end = f0, f1
    C.export_glb(os.environ["VC_EXPORT"], [arm] + G.PARTS); sys.exit(0)

# ---- render ----
sc, cam, R = C.blender_setup(W, H, PIV)
idm = C.id_material(); ids = C.tag_parts(G.PARTS)
os.makedirs(OUT, exist_ok=True)
frames = [f0 + round(i * (f1 - f0 + 1) / NF) for i in range(NF)]
names = []
for d in DIRS:
    arm.rotation_mode = "XYZ"; arm.rotation_euler = (0, 0, math.radians(45 * C.DIRS.index(d)))
    for i, f in enumerate(frames):
        sc.frame_set(f); n = "%s_%s_%02d" % (CLIP.replace("fox_", "pet"), d, i)
        C.render_frame(sc, R, OUT, n, idm, ids); names.append(n)
json.dump({"names": names, "frames": frames, "clip": CLIP, "W": W, "H": H, "pivot": PIV,
           "fps": bpy.context.scene.render.fps, "clip_range": [f0, f1]}, open(os.path.join(OUT, "manifest_%s.json" % CLIP), "w"))
print("DONE", len(names))
