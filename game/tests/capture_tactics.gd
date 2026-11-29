extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/tactics"))
	var fail:=false
	for variant in ["direct","guard","pressure"]:
		var scene=SCENE.instantiate()
		scene.test_mode=true
		root.add_child(scene)
		await process_frame
		scene.set_process(false)
		scene.paused=false
		scene.world.landed="moon"
		var g:=G.new()
		scene.world.surface=g
		g.pos=G.NEST+Vector2(0,68)
		g.tactic_enabled=variant!="direct"
		if variant=="pressure":g.tactics.configure("pressure")
		g.step(1.0/60,Vector2.ZERO)
		var trace:Array=[]
		for i in range(72):
			if i==0 and variant!="direct":
				var p:Vector2=scene.card_rect(0).get_center()
				scene.begin(1,p)
				scene.end(1,p)
			scene._process(1.0/60)
			trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"phase":g.phase,"energy":g.tactics.energy,"hand":g.tactics.order.duplicate(),"effect":g.tactic_fx,"x":g.pos.x,"y":g.pos.y})
			if i%6==0:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png("res://build/tactics/%s-%02d.png"%[variant,i])!=OK:fail=true
		var file:=FileAccess.open("res://build/tactics/"+variant+".json",FileAccess.WRITE)
		file.store_string(JSON.stringify(trace," ",true,true))
		file.close()
		if g.hp!=(4 if variant=="direct" else 5):fail=true
		scene.free()
		await process_frame
	print("P0b TACTICS SEQUENCE: 36 frames, 3 traces; fail=",fail)
	quit(1 if fail else 0)
