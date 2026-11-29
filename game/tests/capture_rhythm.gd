extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/rhythm"))
	var fail:=false
	for variant in ["baseline","candidate"]:
		for scenario in ["strike","charge"]:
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
			g.buffer_enabled=variant=="candidate"
			g.separation_enabled=variant=="candidate"
			var trace:Array=[]
			for i in range(72):
				if scenario=="strike" and i in [0,24]:
					var p:Vector2=scene.attack_rect().get_center()
					scene.begin(1,p);scene.end(1,p)
				scene._process(1.0/60)
				trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"gap":g.pos.distance_to(g.hostile),"attack":g.attack_serial,"queued":g.buffered_attack,"phase":g.phase,"consumed":g.buffer_consumed})
				if i%6==0:
					scene.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					if root.get_texture().get_image().save_png("res://build/rhythm/%s-%s-%02d.png"%[variant,scenario,i])!=OK:fail=true
			var file:=FileAccess.open("res://build/rhythm/%s-%s.json"%[variant,scenario],FileAccess.WRITE)
			file.store_string(JSON.stringify(trace," ",true,true))
			file.close()
			if scenario=="strike" and g.attack_serial!=(2 if variant=="candidate" else 1):fail=true
			if scenario=="charge" and g.hp!=4:fail=true
			scene.free()
			await process_frame
	print("CYCLE02 RHYTHM SEQUENCE: 48 frames / 4 traces; failed=",fail)
	quit(1 if fail else 0)
