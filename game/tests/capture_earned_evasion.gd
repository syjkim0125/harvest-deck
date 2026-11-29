extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:
	call_deferred("run")
func tap(scene:Node,p:Vector2)->void:
	scene.begin(1,p)
	scene.end(1,p)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/earned-evasion"))
	var failed:=false
	for variant in ["baseline","candidate","walk"]:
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
		g.spatial_evade_reward_enabled=variant!="baseline"
		g.tactics.energy=1.0
		g.step(1.0/60,Vector2.ZERO)
		var trace:Array=[]
		for i in range(78):
			if i==30 and variant!="walk":tap(scene,scene.evade_rect().get_center())
			if i==30 and variant=="walk":
				scene.begin(0,Vector2(200,420))
				scene.drag(0,Vector2(200,510))
			scene._process(1.0/60)
			trace.append({"reward":g.evade_rewards,"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"phase":g.phase,"energy":g.tactics.energy,"card_count":g.tactics.used,"resisted":g.resisted_stagger,"gap":g.pos.distance_to(g.hostile),"dodge":g.dodge_left})
			if i%6==0:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png("res://build/earned-evasion/%s-%02d.png"%[variant,i])!=OK:failed=true
		var out:=FileAccess.open("res://build/earned-evasion/"+variant+".json",FileAccess.WRITE)
		out.store_string(JSON.stringify(trace," ",true,true))
		out.close()
		if g.enemy_hp!=3 or g.hp!=5 or g.evade_rewards!=(1 if variant=="candidate" else 0):failed=true
		scene.free()
		await process_frame
	print("CYCLE05 EARNED EVASION: 39 frames, three traces; failed=",failed)
	quit(1 if failed else 0)
