extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/patterns"))
	var fail:=false
	for variant in ["charge","sweep","interrupt","escape"]:
		var scene=SCENE.instantiate()
		scene.test_mode=true
		root.add_child(scene)
		await process_frame
		scene.set_process(false)
		scene.paused=false
		scene.world.landed="moon"
		var g:=G.new()
		scene.world.surface=g
		g.pos=G.NEST+Vector2(0,55)
		g.completed_charges=1
		g.pattern_variation_enabled=variant!="charge"
		var trace:Array=[]
		for i in range(72):
			if variant=="interrupt" and i==10:
				var p:Vector2=scene.attack_rect().get_center()
				scene.begin(1,p);scene.end(1,p)
			if variant=="escape" and i==30:
				var p:Vector2=scene.evade_rect().get_center()
				scene.begin(1,p);scene.end(1,p)
			scene._process(1.0/60)
			trace.append({"frame":i,"pattern":g.attack_pattern,"phase":g.phase,"hp":g.hp,"enemy_hp":g.enemy_hp,"foe_x":g.hostile.x,"foe_y":g.hostile.y,"gap":g.pos.distance_to(g.hostile),"reward":g.evade_rewards})
			if i%6==0:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png("res://build/patterns/%s-%02d.png"%[variant,i])!=OK:fail=true
		var f:=FileAccess.open("res://build/patterns/"+variant+".json",FileAccess.WRITE)
		f.store_string(JSON.stringify(trace," ",true,true))
		f.close()
		if g.hp!=(4 if variant in ["charge","sweep"] else 5):fail=true
		if variant=="interrupt" and g.enemy_hp!=2:fail=true
		if variant=="escape" and g.evade_rewards!=1:fail=true
		scene.free()
		await process_frame
	print("CYCLE07 PATTERNS: 48 frames, four traces; failed=",fail)
	quit(1 if fail else 0)
