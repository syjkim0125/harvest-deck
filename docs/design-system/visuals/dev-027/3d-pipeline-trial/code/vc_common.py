"""VOID CARAVAN 3D -> pixel experiment: one fixed camera and pixel grid for every subject.

Reuses the DOKKABEAT art engine (dokkabeat-art/plugin/engine): bl_render.py passes (colour / id / depth / light) and
post.py (block-majority downsample to the native grid, palette material ramps, outlines). What changes here:
- the camera looks down at ELEV degrees (quarter view) instead of level, and the subject turns, not the camera,
  so the light stays fixed on screen for all 8 directions;
- PPM (pixels per metre) is one constant for character, pet and ship: every sprite has the same pixel size.
"""
import math, os, sys, json
ENGINE = os.environ.get("DOKKA_ENGINE", "/home/user/dokkabeat-art/plugin/engine")
sys.path.insert(0, ENGINE)

PPM = 40.0          # pixels per metre, all subjects (a ~1.12 m chibi -> ~45 px, like the lineup reference)
SS = 4              # supersample; post.py takes the majority of each SS x SS block -> one native pixel
ELEV = 20.0         # camera elevation in degrees (low quarter view, like the lineup sprites)
LIGHT_SCREEN = (-0.55, -0.55, 0.65)   # world-space light (camera sits on -Y): from screen upper-left, toward viewer
DIRS = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]   # subject faces -Y (toward camera) at S; +45 deg each

# Palette: ramps dark -> light; a flat material uses ramp index 2 (base), shading moves one step (post.py)
RAMPS = {
    "skin":    ["8a4f3d", "c98a6b", "f0c09a", "ffe2c6"],
    "hair":    ["2e1a14", "4e3022", "7a4e30", "a87246"],
    "scarf":   ["4e1a1c", "8e2e26", "c85034", "ee8450"],
    "shirt":   ["6e6252", "b0a488", "e6dab8", "fff6dc"],
    "leather": ["3a2418", "5e3c26", "8c5e38", "b88a52"],
    "pants":   ["221d22", "3a3236", "564c4a", "766a62"],
    "boots":   ["4a3020", "76522f", "a87c46", "d2a866"],
    "brass":   ["5a4220", "967634", "d0ac4e", "fbe9a0"],
    "lens":    ["1a3440", "2c6670", "5aaeb0", "b6f0e6"],
    "eye":     ["0c0814", "1e1434", "1e1434", "1e1434"],
    "hairdk":  ["0e0a10", "1c1519", "2e2428", "4a3a3a"],
    "hairw":   ["6e6a72", "a6a2aa", "d6d4da", "f8f8fa"],
    "amber":   ["6a3410", "b0661c", "eca63a", "ffe08a"],
    "jacket":  ["121218", "22242c", "363a44", "565c68"],
    "khaki":   ["6a5c44", "a69676", "d6c8a4", "f4ead0"],
    "olive":   ["283020", "44502e", "667444", "8c9a62"],
    "mustard": ["6a4210", "a8701c", "e0a632", "fcd46c"],
    "pink":    ["7a3a4a", "b8606a", "e8949a", "ffc6c6"],
    "fur":     ["342848", "56447a", "8470a6", "b4a2d0"],
    "cream":   ["86664c", "c49c74", "efcf9e", "fff0d2"],
    "glow":    ["24506c", "4e96c0", "96d6f0", "e2fbff"],
    "hull":    ["44443f", "84847a", "c6c0aa", "f2e6c4"],
    "navy":    ["141c28", "223246", "38506a", "5e7c96"],
    "glass":   ["12283a", "1f4a5e", "3c8a92", "7ccac6"],
    "jet":     ["1e6a62", "3cb8a0", "8ef6dc", "e6fff8"],
    "accent":  ["522612", "984420", "d87830", "fcb062"],
    "metal":   ["111317", "22262c", "383e46", "565e68"],
}
OUTLINE = "1a1320"

def palette_spec():
    colors = [OUTLINE] + [c for r in RAMPS.values() for c in r]
    return {"colors": list(colors), "outline": OUTLINE,
            "ramps": [list(r) for r in RAMPS.values()]}

def base_rgb(key):
    h = RAMPS[key][2]; return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def id_rgb(i):
    return ((i * 37 + 40) % 256, (i * 91 + 80) % 256, (i * 151 + 120) % 256)


# ---------------- Blender side ----------------
def blender_setup(W, H, pivot, depth_range=(4.0, 8.0)):
    """Fixed ortho camera looking down ELEV deg toward +Y; ground origin lands on `pivot` (native px)."""
    import bpy
    from mathutils import Vector
    from bpy_extras.object_utils import world_to_camera_view
    import bl_render as R
    R.W, R.H, R.SS, R.PPM, R.PIVOT = W, H, SS, PPM, list(pivot)
    R.LIGHT = Vector(LIGHT_SCREEN).normalized()
    d0, d1 = depth_range
    def depth(t, sock):                         # camera-space depth -> 0..1 over depth_range (post.py: 4 + 4 * v)
        c = t.nodes.new("ShaderNodeCameraData"); r = t.nodes.new("ShaderNodeMapRange")
        r.inputs["From Min"].default_value = d0; r.inputs["From Max"].default_value = d1
        t.links.new(c.outputs["View Z Depth"], r.inputs["Value"])
        cc = t.nodes.new("ShaderNodeCombineColor")
        for k in range(3): t.links.new(r.outputs["Result"], cc.inputs[k])
        t.links.new(cc.outputs[0], sock)
    R.depth = depth
    sc = bpy.context.scene
    cd = bpy.data.cameras.new("cam"); cd.type = "ORTHO"; cd.ortho_scale = max(W, H) / PPM
    cam = bpy.data.objects.new("cam", cd); sc.collection.objects.link(cam); sc.camera = cam
    e = math.radians(ELEV); dist = (d0 + d1) / 2
    cam.rotation_euler = (math.radians(90) - e, 0, 0)
    cam.location = Vector((0, -dist * math.cos(e), dist * math.sin(e)))
    cd.clip_start, cd.clip_end = 0.1, 40.0
    sc.render.resolution_x, sc.render.resolution_y = W * SS, H * SS
    bpy.context.view_layer.update()
    # move the camera in its own plane so the world origin projects onto the pivot
    v = world_to_camera_view(sc, cam, Vector((0, 0, 0)))
    want = (pivot[0] / W, 1 - pivot[1] / H)
    right = cam.matrix_world.to_3x3() @ Vector((1, 0, 0)); up = cam.matrix_world.to_3x3() @ Vector((0, 1, 0))
    span = max(W, H) / PPM
    sx, sy = (W / max(W, H)), (H / max(W, H))
    cam.location -= right * (want[0] - v.x) * span * sx + up * (want[1] - v.y) * span * sy
    bpy.context.view_layer.update()
    sc.render.engine = "CYCLES"; sc.cycles.samples = 1; sc.cycles.use_denoising = False
    sc.cycles.filter_width = 0.01; sc.cycles.max_bounces = 0
    sc.render.dither_intensity = 0.0; sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"
    sc.render.image_settings.file_format = "PNG"
    v = world_to_camera_view(sc, cam, Vector((0, 0, 0)))
    print("PIVOT check px", round(v.x * W, 2), round((1 - v.y) * H, 2), "want", pivot)
    return sc, cam, R

def part_material(key):
    import bpy
    name = "mat_" + key
    if name in bpy.data.materials: return bpy.data.materials[name]
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; t.nodes.clear()
    em = t.nodes.new("ShaderNodeEmission"); out = t.nodes.new("ShaderNodeOutputMaterial")
    em.inputs["Color"].default_value = [lin(c / 255) for c in base_rgb(key)] + [1.0]
    t.links.new(em.outputs[0], out.inputs["Surface"]); return m

def id_material():
    import bl_render as R
    return R.flat("id", R.objinfo)

def tag_parts(objs):
    """Unique object colour per part (id pass) -> {name: srgb8}"""
    ids = {}
    for i, o in enumerate(objs):
        rgb = id_rgb(i); o.color = [lin(c / 255) for c in rgb] + [1.0]; ids[o.name] = list(rgb)
    return ids

def render_frame(sc, R, out, name, id_mat, ids):
    R.render_passes(sc, out, name, id_mat)
    json.dump({"ids": ids}, open(os.path.join(out, name + ".json"), "w"))


# ---------------- pixel side (post.py) ----------------
def post_dir(D, names, cuts=(0.42, 0.80), lineless=("eye", "lens", "glow", "jet", "buckle")):
    """post.py body() on every rendered frame -> <name>_px.png (native grid)."""
    import numpy as np
    from PIL import Image
    import post
    post.SS = SS
    post.NO_LINE = tuple(lineless)
    post.ground_line = lambda a: np.zeros_like(a)      # quarter view: no doubled floor line
    pal = post.Palette(palette_spec())
    stats = []
    for n in names:
        info = json.load(open(os.path.join(D, n + ".json")))
        out, pid, alpha, _ = post.body(D, n, pal, info, list(cuts))
        Image.fromarray(out, "RGBA").save(os.path.join(D, n + "_px.png"))
        ys = np.where(alpha.any(1))[0]; xs = np.where(alpha.any(0))[0]
        stats.append((n, int(ys.max() - ys.min() + 1) if len(ys) else 0, int(xs.max() - xs.min() + 1) if len(xs) else 0))
    return stats


def export_glb(path, objs):
    """Same model for other renderers (e.g. PixelSprite FX): palette base colours as plain Principled materials
    (the pixel passes above use unlit emission), skinned parts + armature action, GLB."""
    import bpy
    for m in bpy.data.materials:
        if not m.name.startswith("mat_"): continue
        key = m.name[4:]; t = m.node_tree; t.nodes.clear()
        b = t.nodes.new("ShaderNodeBsdfPrincipled"); o = t.nodes.new("ShaderNodeOutputMaterial")
        b.inputs["Base Color"].default_value = [lin(c / 255) for c in base_rgb(key)] + [1.0]
        b.inputs["Roughness"].default_value = 1.0
        if "Specular IOR Level" in b.inputs: b.inputs["Specular IOR Level"].default_value = 0.0
        t.links.new(b.outputs[0], o.inputs["Surface"])
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_animations=True,
                              export_apply=False, export_yup=True)
    print("EXPORTED", path)
