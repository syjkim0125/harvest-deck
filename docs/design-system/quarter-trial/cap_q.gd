extends SceneTree
const SCENE=preload("res://flight.tscn")
var OUT:=""
func _initialize() -> void:
	OUT=OS.get_environment("CAP_OUT")
	call_deferred("run")
func shot(scene,name:String)->void:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+"/"+name+".png")
func run() -> void:
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.paused=false
	scene.set_process(false)
	scene.world.position=scene.world.MOON
	scene.world.velocity=Vector2.ZERO
	scene.begin(0,scene.action_rect().get_center())
	scene.end(0)
	var s=scene.world.surface
	for i in range(30):
		s.step(0.1,Vector2.ZERO)
		await shot(scene,"idle%02d"%i)
	var spots={"grove":Vector2(-160,-200),"crystal":Vector2(200,-280),"nest":Vector2(120,-60),"passage":Vector2(-190,-560),"hollow":Vector2(-20,-1000),"east":Vector2(560,-150),"west":Vector2(-560,-150)}
	for k in spots:
		s.pos=spots[k]
		s.facing=Vector2.LEFT if k=="east" else Vector2.DOWN
		for i in range(6): s.step(0.1,Vector2.ZERO)
		await shot(scene,"spot_"+k)
	# walk right then left
	s.pos=Vector2(-100,60)
	for i in range(40):
		s.step(0.05,Vector2(1 if i<20 else -1,0)*0.8)
		if i%2==0: await shot(scene,"walk%02d"%(i/2))
	quit()
