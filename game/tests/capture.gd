extends SceneTree
const SCENE=preload("res://flight.tscn")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/captures"))
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var err=root.get_texture().get_image().save_png("res://build/captures/first-light.png")
	scene.paused=false
	scene.set_process(false)
	scene.begin(0,Vector2(180,420))
	scene.drag(0,Vector2(265,420))
	for i in range(90): scene._process(1.0/60)
	scene.end(0)
	scene.queue_redraw()
	if scene.world.position.x<100: err=FAILED
	await process_frame
	await RenderingServer.frame_post_draw
	var err2=root.get_texture().get_image().save_png("res://build/captures/flight.png")
	scene.world.position=scene.world.MOON
	scene.world.velocity=Vector2.ZERO
	scene.begin(0,scene.action_rect().get_center())
	scene.end(0)
	if scene.world.landed!="moon": err=FAILED
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var err3=root.get_texture().get_image().save_png("res://build/captures/veyra-landing.png")
	scene.begin(0,Vector2(220,420))
	scene.drag(0,Vector2(140,340))
	for i in range(120):scene._process(1.0/60)
	scene.end(0)
	if scene.world.surface.pos.distance_to(Vector2(0,220))<100:err=FAILED
	scene.world.surface.pos=Vector2(-155,-220)
	scene.world.surface.creature=Vector2(-220,-240)
	for i in range(60):scene._process(1.0/60)
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var err4=root.get_texture().get_image().save_png("res://build/captures/veyra-grove.png")
	scene.begin(0,scene.action_rect().get_center())
	scene.end(0)
	if not scene.world.surface.observed:err=FAILED
	scene.world.surface.pos=Vector2(245,-330)
	scene._process(0.016)
	scene.begin(0,scene.action_rect().get_center())
	scene.end(0)
	if scene.world.surface.carried!=1:err=FAILED
	scene.world.surface.pos=Vector2(0,220)
	scene.begin(0,scene.action_rect().get_center())
	scene.end(0)
	if scene.world.landed!="" or scene.world.cargo!=1:err=FAILED
	print("M1/M2 CAPTURE: ",err," ",err2," ",err3," ",err4)
	scene.free()
	quit(0 if err==OK and err2==OK and err3==OK and err4==OK else 1)
