# E9 capture: renders Wren in-engine at low internal resolution (SubViewport), 3-band toon,
# 1px outline post pass, nearest-only, orthographic camera; rotates 8 directions and saves frames.
# Usage (user args after --):
#   --out=<abs dir> --w=80 --h=96 --views=quarter:35,top:70 --clips=Walking_A,Unarmed_Melee_Attack_Punch_A
#   --frames=8 --parts=hair,collar,camo|none --ortho=3.164 --look_y=1.15 --preview=3 --probe
extends Node

const PartsLib := preload("res://scripts/wren_parts.gd")
const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]

var A := {}

func _arg(k: String, d: String) -> String:
	return A.get(k, d)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var s: String = a.trim_prefix("--")
		var kv := s.split("=", true, 1)
		A[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var out := _arg("out", "/tmp/e9")
	DirAccess.make_dir_recursive_absolute(out)
	var w := int(_arg("w", "80")); var h := int(_arg("h", "96"))

	# --- pass 1: 3D at native pixel resolution
	var vp3 := SubViewport.new()
	vp3.size = Vector2i(w, h)
	vp3.transparent_bg = true
	vp3.msaa_3d = Viewport.MSAA_DISABLED
	vp3.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	vp3.use_taa = false
	vp3.own_world_3d = true
	vp3.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp3)
	var pivot := Node3D.new()
	vp3.add_child(pivot)
	var model: Node3D = load("res://models/wren.glb").instantiate()
	pivot.add_child(model)
	_apply_toon(model)
	print(_fix_goggles(model))
	var parts := _arg("parts", "hair,collar,camo")
	if parts != "none":
		var opts := {"hair": "hair" in parts, "collar": "collar" in parts, "camo": "camo" in parts}
		print(PartsLib.build(model, opts))
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = float(_arg("ortho", "3.164"))
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.05; cam.far = 50.0
	vp3.add_child(cam)

	# --- pass 2: outline post at the same resolution
	var vp2 := SubViewport.new()
	vp2.size = Vector2i(w, h)
	vp2.transparent_bg = true
	vp2.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp2)
	var tr := TextureRect.new()
	tr.texture = vp3.get_texture()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.size = Vector2(w, h)
	var om := ShaderMaterial.new()
	om.shader = load("res://shaders/outline_post.gdshader")
	om.set_shader_parameter("enabled", _arg("outline", "1") == "1")
	tr.material = om
	vp2.add_child(tr)

	# --- on-screen preview: nearest integer upscale of the final pixels
	var pv := int(_arg("preview", "3"))
	var bg := ColorRect.new(); bg.color = Color(0.92, 0.91, 0.88); bg.size = Vector2(640, 360)
	add_child(bg)
	var show := TextureRect.new()
	show.texture = vp2.get_texture()
	show.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.size = Vector2(w * pv, h * pv)
	show.position = Vector2(8, 8)
	add_child(show)

	var ap: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	var look_y := float(_arg("look_y", "1.15"))
	var frames := int(_arg("frames", "8"))
	var clips := _arg("clips", "Walking_A,Unarmed_Melee_Attack_Punch_A").split(",")
	var views := _arg("views", "quarter:35,top:70").split(",")
	for v in views:
		var vv := v.split(":")
		var elev := deg_to_rad(float(vv[1]))
		cam.transform = Transform3D(Basis(Vector3.RIGHT, -elev), Vector3(0, look_y, 0) + Vector3(0, sin(elev), cos(elev)) * 10.0)
		for clip in clips:
			var anim := ap.get_animation(clip)
			for d in range(8):
				pivot.rotation.y = deg_to_rad(45.0 * d)
				for f in range(frames):
					var t := anim.length * f / frames
					ap.play(clip)
					ap.seek(t, true)
					ap.pause()
					await RenderingServer.frame_post_draw
					await RenderingServer.frame_post_draw
					await RenderingServer.frame_post_draw
					var img := vp2.get_texture().get_image()
					img.save_png("%s/%s_%s_%s_%02d.png" % [out, vv[0], clip, DIRS[d], f])
					if A.has("probe"):
						break
				if A.has("probe") and d >= 1:
					break
			if A.has("probe"):
				break
		# one screenshot of the in-engine nearest-upscaled preview window per view
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/_window_%s.png" % [out, vv[0]])
	print("E9 done -> ", out)
	get_tree().quit()

# The goggles were assembled by FormFrame as a *skinned* mesh; Godot's importer binds it so it
# renders at the feet. Re-parent an unskinned copy under the existing `head` BoneAttachment3D.
func _fix_goggles(model: Node) -> String:
	for mi in model.find_children("Goggles_geometry_0", "MeshInstance3D", true, false):
		var holder: Node3D = model.find_child("Goggles", true, false)
		var g := MeshInstance3D.new()
		g.name = "GogglesFixed"
		g.mesh = mi.mesh
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/toon3.gdshader")
		m.set_shader_parameter("use_vcol", true)
		g.material_override = m
		holder.add_child(g)
		# pushed up onto the forehead (concept), tilted back
		holder.position += Vector3(0, float(_arg("gog_up", "0.0")), float(_arg("gog_back", "-0.06")))
		holder.rotate_x(-deg_to_rad(float(_arg("gog_tilt", "12"))))
		mi.visible = false
		return "goggles: mesh aabb=%s holder=%s" % [mi.mesh.get_aabb(), holder.transform.origin]
	return "goggles: not found"

func _apply_toon(root: Node) -> void:
	var sh: Shader = load("res://shaders/toon3.gdshader")
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var src: Material = mi.get_active_material(s)
			var m := ShaderMaterial.new()
			m.shader = sh
			if src is BaseMaterial3D:
				var bm: BaseMaterial3D = src
				if bm.albedo_texture:
					m.set_shader_parameter("albedo_tex", bm.albedo_texture)
					m.set_shader_parameter("use_tex", true)
				m.set_shader_parameter("tint", bm.albedo_color)
				m.set_shader_parameter("use_vcol", bm.vertex_color_use_as_albedo)
			print("toon: ", mi.name, " surf ", s, " src=", src)
			mi.set_surface_override_material(s, m)
