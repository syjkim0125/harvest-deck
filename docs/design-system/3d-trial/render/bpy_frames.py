"""Export posed meshes per animation frame from a glTF with Blender-as-a-module (bpy), for mesh2pixel.py.

usage: python -I bpy_frames.py MODEL.glb OUT.npz [--action NAME] [--frames 8] [--walk] [--list]
  --action : glTF animation clip to sample (default: first)
  --walk   : no clip: procedural walk on the rig (legs/arms swing) - for auto-rigged meshes (E4)
  --list   : print armature bones and actions, then exit
Output npz: frames as v0,f0,c0, v1,f1,c1 ... (y-up world coords, per-face sRGB 0..255 colours)
"""
import sys, math, argparse
import numpy as np
import bpy

ap = argparse.ArgumentParser()
ap.add_argument("model"); ap.add_argument("out")
ap.add_argument("--action"); ap.add_argument("--frames", type=int, default=8)
ap.add_argument("--walk", action="store_true"); ap.add_argument("--list", action="store_true")
ap.add_argument("--exclude", default="Icosphere", help="comma list of mesh object names to drop (Icosphere = bone display shape the glTF importer creates)")
a = ap.parse_args()

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a.model)
arm = next((o for o in bpy.context.scene.objects if o.type == "ARMATURE"), None)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.name not in a.exclude.split(",")]
acts = list(bpy.data.actions)
if a.list:
    print("actions:", [x.name for x in acts])
    if arm: print("bones:", [b.name for b in arm.data.bones])
    sys.exit(0)

def lin2srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(c, 1 / 2.4) - 0.055) * 255

def material_sampler(mat):
    """returns (base_rgb_linear, image_pixels or None)"""
    base, img = np.array([0.7, 0.7, 0.7]), None
    if mat and mat.use_nodes:
        bsdf = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if bsdf:
            inp = bsdf.inputs["Base Color"]
            base = np.array(inp.default_value[:3])
            for l in inp.links:
                n = l.from_node
                if n.type == "TEX_IMAGE" and n.image:
                    w, h = n.image.size
                    px = np.array(n.image.pixels[:]).reshape(h, w, 4)[:, :, :3]
                    img = px  # linear float (Blender converts sRGB textures to linear in .pixels? no: raw) -> handled below
                    img_is_srgb = n.image.colorspace_settings.name == "sRGB"
                    img = (img, img_is_srgb)
    return base, img

samplers = {}
def face_colours(ob, me):
    me.calc_loop_triangles()
    n = len(me.loop_triangles)
    cols = np.zeros((n, 3))
    uv = me.uv_layers.active.data if me.uv_layers.active else None
    ca = me.color_attributes.active_color if me.color_attributes else None
    for i, t in enumerate(me.loop_triangles):
        mat = ob.material_slots[t.material_index].material if ob.material_slots else None
        if mat not in samplers:
            samplers[mat] = material_sampler(mat)
        base, img = samplers[mat]
        c = base * 255 if False else lin2srgb(base)
        if img is not None and uv is not None:
            px, srgb = img
            u = np.mean([uv[l].uv[0] for l in t.loops]) % 1.0
            v = np.mean([uv[l].uv[1] for l in t.loops]) % 1.0
            h, w = px.shape[:2]
            s = px[min(h - 1, int(v * h)), min(w - 1, int(u * w))]
            c = s * 255 if srgb else lin2srgb(s)
        elif ca is not None:
            d = ca.data
            if ca.domain == "CORNER":
                s = np.mean([d[l].color_srgb[:3] if hasattr(d[l], "color_srgb") else d[l].color[:3] for l in t.loops], 0)
            else:
                s = np.mean([d[me.loops[l].vertex_index].color_srgb[:3] if hasattr(d[0], "color_srgb") else d[me.loops[l].vertex_index].color[:3] for l in t.loops], 0)
            c = np.array(s) * 255
        cols[i] = c
    tris = np.array([t.vertices[:] for t in me.loop_triangles], int).reshape(-1, 3)
    return tris, cols

scene = bpy.context.scene
act = None
if arm and acts and not a.walk:
    act = next((x for x in acts if x.name == a.action), acts[0]) if a.action else acts[0]
    arm.animation_data_create()
    arm.animation_data.action = act
    f0, f1 = act.frame_range
else:
    f0, f1 = 0, 23

def walk_pose(t):
    """procedural walk on name-matched bones; t in [0,1)"""
    ph = 2 * math.pi * t
    for pb in arm.pose.bones:
        nm = pb.name.lower()
        side = 1 if any(k in nm for k in ("left", "_l", ".l", "l_")) else -1
        if "hind" in nm:
            side = -side  # quadruped diagonal gait: front-left moves with hind-right
        pb.rotation_mode = "XYZ"
        if nm.startswith("tail"):
            pb.rotation_euler = (0, 0, 0.35 * math.sin(2 * ph))
            continue
        if any(k in nm for k in ("thigh", "upperleg", "upper_leg", "hip_")) or nm.endswith("leg") and "lower" not in nm:
            pb.rotation_euler = (0.45 * math.sin(ph) * side, 0, 0)
        elif any(k in nm for k in ("shin", "lowerleg", "lower_leg", "calf", "knee")):
            pb.rotation_euler = (max(0, 0.6 * math.sin(ph + math.pi / 2 * side)), 0, 0)
        elif any(k in nm for k in ("upperarm", "upper_arm", "shoulder")):
            pb.rotation_euler = (-0.35 * math.sin(ph) * side, 0, 0)

out = {}
for k in range(a.frames):
    t = k / a.frames
    if act is not None:
        scene.frame_set(int(round(f0 + (f1 - f0) * t)))
    else:
        if a.walk and arm:
            walk_pose(t)
        scene.frame_set(0)
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    V, F, C, off = [], [], [], 0
    for ob in meshes:
        ev = ob.evaluated_get(dg)
        me = ev.to_mesh()
        M = np.array(ev.matrix_world)
        v = np.array([(M @ np.append(np.array(vv.co), 1))[:3] for vv in me.vertices])
        tris, cols = face_colours(ob, me)
        V.append(v); F.append(tris + off); C.append(cols); off += len(v)
        ev.to_mesh_clear()
    V = np.concatenate(V)[:, [0, 2, 1]] * [1, 1, -1]  # blender z-up -> y-up
    out[f"v{k}"], out[f"f{k}"], out[f"c{k}"] = V, np.concatenate(F), np.concatenate(C)
np.savez_compressed(a.out, n=a.frames, **out)
print("frames", a.frames, "action", act.name if act else ("walk" if a.walk else "rest"), "faces", len(out["f0"]))
