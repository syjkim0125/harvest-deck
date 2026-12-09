# E9: code-built Wren parts (no hand-modelled meshes). Everything is primitive meshes
# placed from the model's own rest-pose bones/AABBs, then attached with BoneAttachment3D.
extends RefCounted

const HAIR := Color(0.88, 0.89, 0.93)
const FUR := Color(0.86, 0.76, 0.58)
const OLIVE := Color(0.46, 0.47, 0.26)

static func _toon(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/toon3.gdshader")
	m.set_shader_parameter("tint", color)
	return m

static func _basis_y_to(dir: Vector3) -> Basis:
	var y := dir.normalized()
	var ref := Vector3.FORWARD if absf(y.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var x := ref.cross(y).normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z)

static func _mesh_aabb(root: Node, name_part: String) -> AABB:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		if name_part in mi.name:
			return mi.get_aabb()
	return AABB()

static func _attach(skel: Skeleton3D, bone: String, node: Node3D, model_xf: Transform3D) -> void:
	var idx := skel.find_bone(bone)
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	ba.name = "E9_" + bone + "_" + node.name
	skel.add_child(ba)
	node.transform = skel.get_bone_global_rest(idx).affine_inverse() * model_xf
	ba.add_child(node)

static func _cone(r: float, h: float, mat: Material, nm: String) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 5
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.name = nm
	return mi

# Adds parts; returns a log string. opts: hair, collar, camo (bools)
static func build(model: Node3D, opts: Dictionary) -> String:
	var skel: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var head_box := _mesh_aabb(model, "Head")
	var body_box := _mesh_aabb(model, "Body")
	var arm_box := _mesh_aabb(model, "ArmLeft")
	var log := "head_aabb=%s body_aabb=%s arm_aabb=%s\n" % [head_box, body_box, arm_box]
	for b in ["head", "chest", "upperarm.l", "lowerarm.l"]:
		log += "%s rest=%s\n" % [b, skel.get_bone_global_rest(skel.find_bone(b)).origin]
	var c := head_box.get_center()
	var e := head_box.size * 0.5
	if opts.get("hair", true):
		var mat := _toon(HAIR)
		# crown tufts: (azimuth deg around Y, 0=front +Z; polar deg from up; radius; height)
		# short messy tufts (azimuth deg, 0=front +Z; polar deg from up; radius; length).
		# Small and swept back/out so they read as strands, not spikes.
		var tufts := [
			[0, 28, 0.10, 0.26], [140, 40, 0.10, 0.26], [-140, 40, 0.10, 0.26], [180, 55, 0.10, 0.26],
			[90, 70, 0.10, 0.26], [-90, 70, 0.10, 0.26], [120, 82, 0.09, 0.24], [-120, 82, 0.09, 0.24],
			[55, 62, 0.09, 0.22], [-55, 62, 0.09, 0.22],
			# fringe: forward-down over the forehead
			[0, 76, 0.08, 0.18], [24, 78, 0.08, 0.17], [-24, 78, 0.08, 0.17],
		]
		var i := 0
		for t in tufts:
			var az := deg_to_rad(t[0]); var po := deg_to_rad(t[1])
			var n := Vector3(sin(po) * sin(az), cos(po), sin(po) * cos(az))
			var surf := c + Vector3(n.x * e.x, n.y * e.y, n.z * e.z) * 0.92
			var dir := (n + Vector3(0, -0.15 if t[1] < 70 else -0.7, 0)).normalized()
			var cone := _cone(t[2], t[3], mat, "tuft%d" % i)
			_attach(skel, "head", cone, Transform3D(_basis_y_to(dir), surf + dir * t[3] * 0.32))
			i += 1
	if opts.get("collar", true):
		var hd := skel.get_bone_global_rest(skel.find_bone("head")).origin
		var tm := TorusMesh.new()
		var half_w := body_box.size.x * 0.5
		tm.inner_radius = half_w * 0.60
		tm.outer_radius = half_w * 1.15
		tm.rings = 12
		tm.ring_segments = 6
		var mi := MeshInstance3D.new()
		mi.mesh = tm
		mi.material_override = _toon(FUR)
		mi.name = "fur_collar"
		var xf := Transform3D(Basis.from_scale(Vector3(1.0, 0.9, 0.95)), Vector3(0, hd.y - 0.07, body_box.get_center().z - 0.06))
		_attach(skel, "chest", mi, xf)
		log += "collar r=%.3f..%.3f at y=%.3f\n" % [tm.inner_radius, tm.outer_radius, hd.y]
	if opts.get("camo", true):
		var mat := _toon(OLIVE)
		var ch := skel.get_bone_global_rest(skel.find_bone("chest")).origin
		var fz := body_box.end.z
		var bz := body_box.position.z
		var patches := [
			# [bone, model-space centre, scale]
			["chest", Vector3(0.16, ch.y + 0.12, fz - 0.03), Vector3(0.12, 0.09, 0.05)],
			["chest", Vector3(-0.13, ch.y - 0.02, fz - 0.03), Vector3(0.10, 0.08, 0.05)],
			["chest", Vector3(0.05, ch.y + 0.08, bz + 0.03), Vector3(0.16, 0.10, 0.05)],
		]
		for side in ["l", "r"]:
			var ua := skel.get_bone_global_rest(skel.find_bone("upperarm." + side)).origin
			var la := skel.get_bone_global_rest(skel.find_bone("lowerarm." + side)).origin
			var arm_r := minf(arm_box.size.y, arm_box.size.z) * 0.5
			patches.append(["upperarm." + side, ua.lerp(la, 0.55), Vector3.ONE * arm_r * 1.12])
		var k := 0
		for p in patches:
			var sm := SphereMesh.new()
			sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 8; sm.rings = 4
			var mi := MeshInstance3D.new()
			mi.mesh = sm
			mi.material_override = mat
			mi.name = "camo%d" % k
			_attach(skel, p[0], mi, Transform3D(Basis.from_scale(p[2]), p[1]))
			k += 1
	return log
