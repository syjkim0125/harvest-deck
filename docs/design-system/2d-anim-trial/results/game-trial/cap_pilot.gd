extends SceneTree
const SCENE=preload("res://flight.tscn")
var OUT:=""
func _initialize() -> void:
	OUT=OS.get_environment("CAP_OUT")
	call_deferred("run")
func shot(name:String)->void:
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
	s.pos=Vector2(-240,10)
	var k:=0
	for d in [Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT]:
		for i in range(12):
			var keep:Vector2=s.pos
			s.step(1.0/60*4,d*0.6)
			s.pos=keep  # walk in place so the camera stays put
			scene.queue_redraw()
			await shot("f%03d"%k); k+=1
	s.step(0.1,Vector2.ZERO); s.facing=Vector2.DOWN; scene.queue_redraw()
	await shot("idle")
	quit()
