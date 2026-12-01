extends SceneTree
const SCENE=preload("res://title.tscn")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/title-captures"))
	var scene=SCENE.instantiate()
	scene.test_mode=true
	scene.reduced=true
	root.add_child(scene)
	for size in [Vector2i(480,854),Vector2i(1280,720)]:
		root.size=size
		await process_frame
		await process_frame
		scene.queue_redraw()
		await RenderingServer.frame_post_draw
		var error=root.get_texture().get_image().save_png("res://build/title-captures/title-%dx%d.png"%[size.x,size.y])
		if error!=OK:
			quit(1)
			return
	scene.free()
	quit()
