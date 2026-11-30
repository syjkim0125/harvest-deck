extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:call_deferred("run")
func tap(scene:Node,p:Vector2)->void:
	var e:=InputEventScreenTouch.new()
	e.index=1
	e.position=p
	e.pressed=true
	root.push_input(e,true)
	e=InputEventScreenTouch.new()
	e.index=1
	e.position=p
	e.pressed=false
	root.push_input(e,true)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/tactical-link"))
	var fail:=false
	for variant in ["baseline","linked","whiff"]:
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
		g.tactics.configure("pressure")
		g.link_enabled=variant!="baseline"
		g.step(1.0/60,Vector2.ZERO)
		var trace:Array=[]
		for i in range(60):
			if i==0:tap(scene,scene.card_rect(0).get_center())
			if i==6:
				if variant=="whiff":g.pos=G.NEST+Vector2(0,150)
				tap(scene,scene.attack_rect().get_center())
			scene._process(1.0/60)
			trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"phase":g.phase,"gap":g.pos.distance_to(g.hostile),"energy":g.tactics.energy,"link":g.link_hits,"gain":g.link_gain,"left":g.link_left,"outcome":g.last_outcome})
			if i%5==0:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png("res://build/tactical-link/%s-%02d.png"%[variant,i])!=OK:fail=true
		var f:=FileAccess.open("res://build/tactical-link/"+variant+".json",FileAccess.WRITE)
		f.store_string(JSON.stringify(trace," ",true,true))
		f.close()
		if g.link_hits!=(1 if variant=="linked" else 0):fail=true
		if g.enemy_hp!=(3 if variant=="whiff" else 2):fail=true
		scene.free()
		await process_frame
	print("CYCLE09 TACTICAL LINK: 36 frames, 3 traces; failed=",fail)
	quit(1 if fail else 0)
