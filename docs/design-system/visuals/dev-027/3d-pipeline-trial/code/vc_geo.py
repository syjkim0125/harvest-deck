"""Low-poly part kit: every part is one rigid mesh, one palette material, (optionally) bound 100% to one bone."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
import vc_common as C

PARTS = []

def _finish(name, bm, key, smooth, arm=None, bone=None):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = smooth
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(C.part_material(key))
    if arm is not None:
        o.parent = arm
        if bone:
            vg = o.vertex_groups.new(name=bone); vg.add(range(len(me.vertices)), 1.0, "REPLACE")
            md = o.modifiers.new("arm", "ARMATURE"); md.object = arm
    PARTS.append(o); return o

def _xf(bm, mat):
    bmesh.ops.transform(bm, matrix=mat, verts=bm.verts)

def align_z(v):
    """rotation taking +Z onto v"""
    v = Vector(v).normalized()
    return Vector((0, 0, 1)).rotation_difference(v).to_matrix().to_4x4()

def ellipsoid(name, key, center, size, arm=None, bone=None, rot=None, seg=(12, 8), smooth=True, cut=None):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=seg[0], v_segments=seg[1], radius=1.0)
    if cut:   # cut(vertex local co) -> True removes it (before scaling)
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if cut(v.co)], context="VERTS")
    m = Matrix.Translation(center) @ (rot or Matrix()) @ Matrix.Diagonal((*size, 1))
    _xf(bm, m); return _finish(name, bm, key, smooth, arm, bone)

def box(name, key, center, size, arm=None, bone=None, rot=None, smooth=False, bevel=0.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1, affect="EDGES")
    m = Matrix.Translation(center) @ (rot or Matrix()) @ Matrix.Diagonal((*size, 1))
    _xf(bm, m); return _finish(name, bm, key, smooth, arm, bone)

def tube(name, key, a, b, r0, r1=None, arm=None, bone=None, seg=8, smooth=True, scale_xy=(1, 1)):
    """capped frustum from point a (radius r0) to b (radius r1)"""
    a, b = Vector(a), Vector(b); r1 = r0 if r1 is None else r1
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r0, radius2=r1, depth=1.0)
    _xf(bm, Matrix.Translation((0, 0, 0.5)))
    d = b - a
    m = Matrix.Translation(a) @ align_z(d) @ Matrix.Diagonal((scale_xy[0], scale_xy[1], d.length, 1))
    _xf(bm, m); return _finish(name, bm, key, smooth, arm, bone)

def cone(name, key, base, tip, r, arm=None, bone=None, seg=5):
    return tube(name, key, base, tip, r, 0.0005, arm, bone, seg=seg, smooth=False)

def torus(name, key, center, R, r, arm=None, bone=None, rot=None, seg=(12, 6), scale=(1, 1, 1), smooth=True):
    bm = bmesh.new(); U, V = seg; verts = []
    for i in range(U):
        a = 2 * math.pi * i / U; row = []
        for j in range(V):
            b = 2 * math.pi * j / V
            row.append(bm.verts.new(((R + r * math.cos(b)) * math.cos(a), (R + r * math.cos(b)) * math.sin(a), r * math.sin(b))))
        verts.append(row)
    for i in range(U):
        for j in range(V):
            bm.faces.new((verts[i][j], verts[(i + 1) % U][j], verts[(i + 1) % U][(j + 1) % V], verts[i][(j + 1) % V]))
    m = Matrix.Translation(center) @ (rot or Matrix()) @ Matrix.Diagonal((*scale, 1))
    _xf(bm, m); return _finish(name, bm, key, smooth, arm, bone)

def rot_x(deg): return Matrix.Rotation(math.radians(deg), 4, "X")
def rot_y(deg): return Matrix.Rotation(math.radians(deg), 4, "Y")
def rot_z(deg): return Matrix.Rotation(math.radians(deg), 4, "Z")
