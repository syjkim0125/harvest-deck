extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/followup"))
	var failed:=false
	for variant in ["baseline","candidate"]:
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
		if variant=="baseline":scene.set_meta("cycle06_baseline",true)
		var trace:Array=[]
		var linked:=false
		for i in range(72):
			if i in [0,24]:
				var p:Vector2=scene.attack_rect().get_center()
				scene.begin(1,p)
				scene.end(1,p)
			scene._process(1.0/60)
			if g.attack_serial==2 and g.followup_pose:linked=true
			trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"attack":g.attack_serial,"phase":g.phase,"gap":g.pos.distance_to(g.hostile),"energy":g.tactics.energy,"contact":g.contact_time,"left":g.attack_left})
			if i%3==0:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png("res://build/followup/%s-%02d.png"%[variant,i])!=OK:failed=true
		var file:=FileAccess.open("res://build/followup/"+variant+".json",FileAccess.WRITE)
		file.store_string(JSON.stringify(trace," ",true,true))
		file.close()
		if not linked or g.attack_serial!=2 or g.enemy_hp!=1:failed=true
		scene.free()
		await process_frame
	print("CYCLE06 FOLLOWUP: 48 frames / 2 traces; failed=",failed)
	quit(1 if failed else 0)
