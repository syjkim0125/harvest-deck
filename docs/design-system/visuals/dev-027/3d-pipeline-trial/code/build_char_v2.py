"""v2 (2026-12-09): head scaled up about the neck joint (HEAD_SCALE) and, on the diagonal views, the head turned
part of the way toward the camera (FACE_CHEAT deg), the 3/4 cheat hand-drawn sprites use. v1 = build_char.py.

Chibi body from the Mesh2Motion CC0 human rig + mocap clip, dressed as lineup #3 (or #1), rendered on the fixed grid.

usage: bpy-python build_char.py VARIANT CLIP NFRAMES OUTDIR [DIRS]
  VARIANT ace (lineup #3) | scout (lineup #1); CLIP a decoded clip in clips2/ (human_walk, human_jog, ...)
No pose is authored here: every frame is the mocap clip, only the bone lengths are shortened (chibi).
"""
import sys, os, math, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
import vc_common as C
import vc_geo as G

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
VARIANT, CLIP, NF, OUT = argv[0], argv[1], int(argv[2]), argv[3]
DIRS = argv[4].split(",") if len(argv) > 4 else C.DIRS
CLIPS = os.environ.get("VC_CLIPS", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "clips"))
W, H, PIV = 48, 60, (24, 54)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(CLIPS, CLIP + ".glb"))
arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
for o in list(bpy.data.objects):
    if o.type != "ARMATURE": bpy.data.objects.remove(o)
act = arm.animation_data.action
f0, f1 = [int(round(x)) for x in act.frame_range]

# ---- chibi: shorten bone offsets/lengths, keep every bone direction (so the clip's rotations mean the same) ----
KL, KT, KA = float(os.environ.get("VC_KL", "0.31")), float(os.environ.get("VC_KT", "0.56")), 0.38          # leg, torso, arm length factors
def K(n):
    """(offset-from-parent scale xyz, own length scale)"""
    if n == "pelvis": return ((1, KL, KL), KT)
    if n.startswith("thigh"): return ((0.95, 0.6, 0.6), KL)
    if n.startswith("calf"): return ((KL,) * 3, KL)
    if n.startswith("foot"): return ((KL,) * 3, 0.75)
    if n.startswith(("ball", "ball_leaf")): return ((0.75,) * 3, 0.75)
    if n.startswith("spine"): return ((KT,) * 3, KT)
    if n.startswith("clavicle"): return ((0.6, 0.5, KT), 0.72)
    if n.startswith("upperarm"): return ((0.72, 0.5, 0.72), KA)
    if n.startswith("lowerarm"): return ((KA,) * 3, KA)
    if n.startswith("hand"): return ((KA,) * 3, 0.8)
    if n == "neck_01": return ((KT, 0.6, KT), 0.35)
    if n == "head": return ((0.35,) * 3, 1.0)
    if n == "head_leaf": return ((1,) * 3, 1.0)
    return ((0.6,) * 3, 0.6)                # fingers etc.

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
lift = 0.012 - new["ball_l"].z                    # put the toes back on the floor
new["pelvis"] = new["pelvis"]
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
for fc in fcurves(act):     # root / pelvis translation shrink with the legs; in-place clip: keep it in place
    if fc.data_path.endswith("location") and ('"pelvis"' in fc.data_path or '"root"' in fc.data_path):
        for kp in fc.keyframe_points:
            kp.co.y *= KL; kp.handle_left.y *= KL; kp.handle_right.y *= KL

# retarget filter (not posing): a 2.5-head body tips its big head toward the floor with the adult spine lean, so the
# spine / neck / head rotations of the clip are halved (quaternion xyz scaled, w renormalised), frame by frame.
DAMP = float(os.environ.get("VC_DAMP", "0.5"))
import collections
qs = collections.defaultdict(dict)
for fc in fcurves(act):
    if fc.data_path.endswith("rotation_quaternion") and any('"%s"' % b in fc.data_path for b in ("spine_01", "spine_02", "spine_03", "neck_01", "head")):
        qs[fc.data_path][fc.array_index] = fc
for dp, comp in qs.items():
    if DAMP >= 1.0 or len(comp) < 4: continue
    for k in range(len(comp[0].keyframe_points)):
        x, y, z = (comp[i].keyframe_points[k].co.y * DAMP for i in (1, 2, 3))
        w = math.sqrt(max(0.0, 1 - x * x - y * y - z * z)) * (1 if comp[0].keyframe_points[k].co.y >= 0 else -1)
        for i, v in zip((0, 1, 2, 3), (w, x, y, z)):
            kp = comp[i].keyframe_points[k]; kp.co.y = v; kp.handle_left.y = v; kp.handle_right.y = v
print("DAMP", DAMP, "curves", len(qs))
print("CHIBI pelvis", tuple(round(x, 3) for x in P["pelvis"][0]), "neck", tuple(round(x, 3) for x in P["neck_01"][0]),
      "head", tuple(round(x, 3) for x in P["head"][0]), "hand", tuple(round(x, 3) for x in P["hand_l"][0]),
      "ball", tuple(round(x, 3) for x in P["ball_l"][0]))

# ---- body + outfit ----
hd = lambda n: P[n][0]; tl = lambda n: P[n][1]
V = Vector
HEAD_C = hd("head") + V((0, -0.012, 0.17)); HR = 0.195
A = dict(arm=arm)

def body(look):
    sk = look["skin"]
    G.ellipsoid("head", sk, HEAD_C, (HR, HR * 0.95, HR * 0.98), bone="head", **A, seg=(16, 10))
    for s in (1, -1):   # eyes: lineless dark capsules sitting on the face surface, with a small catch-light
        d = V((0.36 * s, -0.92, -0.1)).normalized()
        G.ellipsoid("eye_%d" % s, "eye", HEAD_C + d * (HR * 0.98), (0.03, 0.03, 0.05), bone="head", **A, seg=(8, 6),
                    rot=G.align_z(V((0, 0, 1))) @ G.rot_z(math.degrees(math.atan2(d.x, -d.y))))
        G.ellipsoid("eyehi_%d" % s, "shirt", HEAD_C + d * (HR * 0.98 + 0.026) + V((0.01 * s, 0, 0.018)), (0.011, 0.008, 0.012), bone="head", **A, seg=(6, 4))
    G.tube("neck", sk, hd("neck_01") + V((0, 0, -0.03)), hd("head") + V((0, 0, 0.04)), 0.045, bone="neck_01", **A)
    for s, sd in ((1, "l"), (-1, "r")):
        G.tube("thigh_" + sd, look["pants"], hd("thigh_" + sd) + V((0, 0, 0.02)), hd("calf_" + sd), 0.078, 0.07, bone="thigh_" + sd, **A)
        G.tube("shin_" + sd, look["pants"], hd("calf_" + sd) + V((0, 0, 0.02)), hd("foot_" + sd), 0.066, 0.06, bone="calf_" + sd, **A)
        f = hd("foot_" + sd); b = hd("ball_" + sd)
        G.box("boot_" + sd, look["boots"], (f + b) / 2 + V((0, -0.01, -0.005)), (0.12, 0.2, 0.1), bone="foot_" + sd, **A, bevel=0.015)
        G.tube("bootcuff_" + sd, look["boots"], f + V((0, 0, -0.01)), f + V((0, 0, 0.12)), 0.072, bone="calf_" + sd, **A)
        u, l, h = hd("upperarm_" + sd), hd("lowerarm_" + sd), hd("hand_" + sd)
        G.tube("uarm_" + sd, look["sleeve"], u, l, 0.058, 0.052, bone="upperarm_" + sd, **A)
        G.tube("farm_" + sd, look["glove"], l, h, 0.052, 0.05, bone="lowerarm_" + sd, **A)
        G.ellipsoid("hand_" + sd, look["glove"], h + (tl("hand_" + sd) - h).normalized() * 0.03, (0.05, 0.05, 0.05), bone="hand_" + sd, **A, seg=(8, 6))
        G.ellipsoid("shoulder_" + sd, look["shoulder"], u + V((0.005 * s, 0, 0.01)), (0.07, 0.07, 0.066), bone="upperarm_" + sd, **A, seg=(10, 7))
    sp, nk = hd("spine_01"), hd("neck_01")
    G.ellipsoid("torso", look["torso"], (sp + nk) / 2 + V((0, 0.0, -0.01)), (0.15, 0.105, 0.175), bone="spine_02", **A)
    G.ellipsoid("hips", look["pants"], hd("pelvis") + V((0, 0, 0.0)), (0.15, 0.1, 0.09), bone="pelvis", **A)
    G.torus("belt", look["belt"], hd("pelvis") + V((0, 0, 0.055)), 0.15, 0.022, bone="pelvis", **A, scale=(1, 0.72, 1))
    G.box("buckle", "brass", hd("pelvis") + V((0, -0.112, 0.055)), (0.045, 0.02, 0.032), bone="pelvis", **A)

def ace():
    look = dict(skin="skin", pants="khaki", boots="jacket", sleeve="jacket", glove="jacket", shoulder="shirt",
                torso="jacket", belt="leather")
    body(look)
    c = HEAD_C
    # hair: a cap leaving the face open, plus spikes (dark), bangs over the forehead
    G.ellipsoid("hair", "hairdk", c + V((0, 0.012, 0.022)), (HR * 1.1, HR * 1.08, HR * 1.06), bone="head", **A, seg=(14, 9),
                cut=lambda v: v.y < -0.5 and v.z < 0.3 and abs(v.x) < 0.78)
    spikes = [((0, 0.2, 1), 0.07), ((0.6, 0.1, 0.8), 0.06), ((-0.6, 0.1, 0.8), 0.06), ((0.9, 0.3, 0.2), 0.055),
              ((-0.9, 0.3, 0.2), 0.055), ((0.4, 0.8, 0.5), 0.06), ((-0.4, 0.8, 0.5), 0.06), ((0, 0.9, 0.0), 0.06),
              ((0.75, 0.5, -0.35), 0.05), ((-0.75, 0.5, -0.35), 0.05)]
    for i, (d, ln) in enumerate(spikes):
        d = V(d).normalized(); base = c + d * HR * 0.85
        G.cone("hairspike_%d" % i, "hairdk", base, base + d * (ln + 0.08), 0.065, bone="head", **A)
    for s in (1, -1):    # side locks down to the jaw, so a turned head reads as hair + face, not a bare cheek
        G.ellipsoid("hairside_%d" % s, "hairdk", c + V((s * HR * 0.92, -HR * 0.22, -HR * 0.15)), (0.035, 0.075, 0.1), bone="head", **A,
                    rot=G.rot_x(-15), seg=(8, 6))
        G.cone("hairsidetip_%d" % s, "hairdk", c + V((s * HR * 0.9, -HR * 0.4, -HR * 0.45)), c + V((s * HR * 0.88, -HR * 0.5, -HR * 0.85)), 0.032, bone="head", **A)
    for i, x in enumerate((-0.09, -0.03, 0.035, 0.09)):   # bangs pointing down over the brow
        base = c + V((x * 1.25, -HR * 0.82, 0.1)); G.cone("bang_%d" % i, "hairdk", base, base + V((x * 0.35, -0.035, -0.07)), 0.04, bone="head", **A)
    # goggles on the forehead: strap, brass rims, amber lenses
    G.torus("gogstrap", "jacket", c + V((0, 0.0, 0.12)), HR * 1.02, 0.016, bone="head", **A, rot=G.rot_x(-18), seg=(16, 5))
    for s in (1, -1):
        p = c + V((0.072 * s, -HR * 0.84, 0.16))
        G.torus("gogrim_%d" % s, "brass", p, 0.044, 0.015, bone="head", **A, rot=G.rot_x(62), seg=(10, 5))
        G.ellipsoid("lens_%d" % s, "amber", p + V((0, -0.004, 0)), (0.04, 0.016, 0.04), bone="head", **A, seg=(10, 6))
    # red scarf: neck roll + a knot and tail
    n = hd("neck_01")
    G.torus("scarf", "scarf", n + V((0, -0.005, 0.0)), 0.085, 0.04, bone="spine_03", **A, scale=(1.1, 1.0, 1))
    G.ellipsoid("scarfknot", "scarf", n + V((0.04, -0.085, -0.03)), (0.045, 0.03, 0.04), bone="spine_03", **A, seg=(8, 6))
    G.box("scarftail", "scarf", n + V((0.07, -0.095, -0.085)), (0.05, 0.022, 0.08), bone="spine_03", **A, rot=G.rot_y(-18))
    # jacket details: open front showing a grey shirt, orange tabs, red emblem on the right shoulder pad
    sp = hd("spine_02")
    G.box("shirt", "jacket", sp + V((0, -0.105, 0.02)), (0.08, 0.02, 0.17), bone="spine_02", **A, bevel=0.008)
    G.box("tab_l", "accent", sp + V((0.09, -0.1, -0.03)), (0.03, 0.02, 0.035), bone="spine_02", **A)
    G.box("emblem", "scarf", hd("upperarm_r") + V((-0.03, -0.035, 0.012)), (0.04, 0.02, 0.035), bone="upperarm_r", **A)
    # backpack with orange straps
    G.box("pack", "jacket", sp + V((0, 0.15, 0.03)), (0.24, 0.11, 0.25), bone="spine_02", **A, bevel=0.025)
    G.box("packflap", "olive", sp + V((0, 0.2, 0.08)), (0.2, 0.05, 0.11), bone="spine_02", **A, bevel=0.015)
    # knee pads and boot details
    for sd in ("l", "r"):
        k = hd("calf_" + sd)
        G.box("knee_" + sd, "accent", k + V((0, -0.066, 0.0)), (0.085, 0.03, 0.07), bone="calf_" + sd, **A, bevel=0.01)
        f, b = hd("foot_" + sd), hd("ball_" + sd)
        G.box("toecap_" + sd, "khaki", b + V((0, -0.035, 0.0)), (0.11, 0.07, 0.07), bone="ball_" + sd, **A, bevel=0.012)
        G.box("bootstrap_" + sd, "accent", f + V((0, -0.02, 0.025)), (0.125, 0.12, 0.025), bone="foot_" + sd, **A)

def scout():
    look = dict(skin="skin", pants="khaki", boots="jacket", sleeve="navy", glove="jacket", shoulder="navy",
                torso="navy", belt="jacket")
    body(look)
    c = HEAD_C
    G.ellipsoid("hair", "hairw", c + V((0, 0.01, 0.02)), (HR * 1.12, HR * 1.1, HR * 1.06), bone="head", **A, seg=(14, 9),
                cut=lambda v: v.y < -0.35 and v.z < 0.3)
    import random; rnd = random.Random(3)
    for i in range(14):
        th = rnd.uniform(-2.4, 2.4); ph = rnd.uniform(0.1, 1.2)
        d = V((math.sin(th) * math.cos(ph), math.cos(th) * math.cos(ph) * 0.8 + 0.2, math.sin(ph))).normalized()
        base = c + d * HR * 0.9; G.cone("hairspike_%d" % i, "hairw", base, base + d * 0.08, 0.05, bone="head", **A)
    G.torus("gogstrap", "jacket", c + V((0, 0.0, 0.085)), HR * 1.07, 0.016, bone="head", **A, rot=G.rot_x(-12), seg=(16, 5))
    for s in (1, -1):
        p = c + V((0.062 * s, -HR * 0.9, 0.11))
        G.torus("gogrim_%d" % s, "brass", p, 0.038, 0.014, bone="head", **A, rot=G.rot_x(70), seg=(10, 5))
        G.ellipsoid("lens_%d" % s, "amber", p + V((0, -0.004, 0)), (0.034, 0.014, 0.034), bone="head", **A, seg=(10, 6))
    n = hd("neck_01")
    G.torus("scarf", "mustard", n, 0.075, 0.04, bone="spine_03", **A, scale=(1.15, 1.0, 1.1))
    G.box("scarftail", "mustard", n + V((0.0, -0.1, -0.09)), (0.07, 0.025, 0.12), bone="spine_03", **A)
    sp = hd("spine_02")
    G.box("pack", "olive", sp + V((0, 0.14, 0.0)), (0.22, 0.11, 0.25), bone="spine_02", **A, bevel=0.03)
    for sd in ("l", "r"):
        f, b = hd("foot_" + sd), hd("ball_" + sd)
        G.box("bootstrap_" + sd, "mustard", f + V((0, -0.02, 0.03)), (0.1, 0.1, 0.022), bone="foot_" + sd, **A)

{"ace": ace, "scout": scout}[VARIANT]()

# ---- v2: bigger head, and a head bone of its own for the diagonal face cheat ----
HEAD_SCALE = float(os.environ.get("VC_HEAD", "1.15"))
FACE_CHEAT = float(os.environ.get("VC_CHEAT", "25"))
pivot = hd("head") + V((0, 0, 0.02))          # neck joint: the head grows upward and outward, not into the scarf
for o in G.PARTS:
    vg = o.vertex_groups.get("head")
    if vg is None: continue
    for v in o.data.vertices: v.co = pivot + (v.co - pivot) * HEAD_SCALE
    vg.name = "head_cheat"
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
hb = arm.data.edit_bones["head"]; cb = arm.data.edit_bones.new("head_cheat")
cb.head, cb.tail, cb.roll, cb.parent = hb.head.copy(), hb.tail.copy(), hb.roll, hb
bpy.ops.object.mode_set(mode="OBJECT")
CHEAT = {"SE": -1, "SW": 1}                   # turn sign toward the camera (-Y) for the front diagonals

def apply_cheat(d):
    pb = arm.pose.bones["head_cheat"]; pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = (1, 0, 0, 0); bpy.context.view_layer.update()
    if d not in CHEAT or FACE_CHEAT == 0: return
    Mr = arm.pose.bones["head"].matrix.to_3x3()
    Rw = Matrix.Rotation(math.radians(FACE_CHEAT * CHEAT[d]), 3, "Z")   # armature space (object only turns about Z)
    pb.rotation_quaternion = (Mr.inverted() @ Rw @ Mr).to_quaternion(); bpy.context.view_layer.update()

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
        sc.frame_set(f); apply_cheat(d); n = "%s_%s_%02d" % (CLIP.replace("human_", ""), d, i)
        C.render_frame(sc, R, OUT, n, idm, ids); names.append(n)
json.dump({"names": names, "frames": frames, "clip": CLIP, "variant": VARIANT, "head_scale": HEAD_SCALE, "face_cheat": FACE_CHEAT, "W": W, "H": H, "pivot": PIV,
           "fps": bpy.context.scene.render.fps, "clip_range": [f0, f1]}, open(os.path.join(OUT, "manifest_%s.json" % CLIP), "w"))
print("DONE", len(names))
