extends SceneTree
const SCENE=preload("res://flight.tscn")
const BASE=preload("res://tests/baseline_surface_view.gd")
const MODEL=preload("res://src/surface.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/feel"))
	var failed:=false
	for variant in ["baseline","candidate"]:
		for scenario in ["hit","miss"]:
			var scene=SCENE.instantiate()
			scene.test_mode=true
			root.add_child(scene)
			await process_frame
			scene.set_process(false)
			scene.paused=false
			scene.world.landed="moon"
			scene.world.surface=MODEL.new()
			var g=scene.world.surface
			g.pos=Vector2(200,-75 if scenario=="hit" else 5)
			g.hostile=Vector2(200,-145)
			g.facing=Vector2.UP
			# Test render baseline retained as a separate renderer; both model paths identical.
			if variant=="baseline": scene.set_meta("feel_baseline",BASE.new())
			var trace:Array=[]
			g.attack()
			for i in range(36):
				scene._process(1.0/60)
				trace.append({"frame":i,"elapsed":g.time,"attack_left":g.attack_left,"contact":g.contact_time,"hp":g.enemy_hp,"fx":g.fx,"serial":g.fx_serial,"hitstop":g.hitstop,"x":g.hostile.x,"y":g.hostile.y})
				if i%2==0:
					scene.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					var err:=root.get_texture().get_image().save_png("res://build/feel/%s-%s-%02d.png"%[variant,scenario,i])
					if err!=OK: failed=true
			var file:=FileAccess.open("res://build/feel/%s-%s.json"%[variant,scenario],FileAccess.WRITE)
			file.store_string(JSON.stringify(trace,"  ",true,true))
			file.close()
			if g.enemy_hp!=(2 if scenario=="hit" else 3): failed=true
			scene.free()
			await process_frame
	print("P0 FEEL SEQUENCE: 72 frames, four traces; failed=",failed)
	quit(1 if failed else 0)
