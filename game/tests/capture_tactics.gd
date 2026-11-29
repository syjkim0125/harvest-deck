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

	# Active controls under matched initial positions and input timing.
	# Keep the original idle control above as a regression, not as a skill benchmark.
	for variant in ["direct-before","direct-after","guard-after","pressure-before","pressure-after"]:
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
		g.tactic_enabled=not variant.begins_with("direct")
		g.combat_readability=variant.ends_with("after")
		if variant.begins_with("pressure"):g.tactics.configure("pressure")
		g.step(1.0/60,Vector2.ZERO)
		var initial:=g.pos
		var origin:=Vector2(200,420)
		touch(0,true,origin)
		var trace:Array=[]
		var saw_evade:=false
		for i in range(108):
			if i==0 and g.tactic_enabled:tap(scene.card_rect(0).get_center())
			if i==1:drag_touch(origin+Vector2(78,0))
			if i==8:tap(scene.attack_rect().get_center())
			if i==40:tap(scene.evade_rect().get_center())
			if i==52:drag_touch(origin+Vector2(-78,0))
			if i==68:tap(scene.attack_rect().get_center())
			if i==84:touch(0,false,origin)
			scene._process(1.0/60)
			saw_evade=saw_evade or g.dodge_left>0
			trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"phase":g.phase,"phase_left":g.phase_left,"attack_serial":g.attack_serial,"outcome":g.last_outcome,"dodge_left":g.dodge_left,"energy":g.tactics.energy,"used":g.tactics.used,"x":g.pos.x,"y":g.pos.y,"ex":g.hostile.x,"ey":g.hostile.y,"finger":scene.finger})
			if i%9==0:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png("res://build/tactics/%s-%03d.png"%[variant,i])!=OK:fail=true
		var file:=FileAccess.open("res://build/tactics/"+variant+".json",FileAccess.WRITE)
		file.store_string(JSON.stringify(trace," ",true,true))
		file.close()
		if g.attack_serial<1 or not saw_evade or g.pos.distance_to(initial)<1 or (g.tactics.used!=1 if g.tactic_enabled else g.tactics.used!=0):
			print("FAIL active sequence ",variant," attack=",g.attack_serial," evade=",saw_evade," used=",g.tactics.used)
			fail=true
		scene.free()
		await process_frame
	print("P0b TACTICS SEQUENCE: 96 frames, 8 traces; fail=",fail)
	quit(1 if fail else 0)

func touch(id:int,down:bool,p:Vector2)->void:
	var e:=InputEventScreenTouch.new()
	e.index=id
	e.pressed=down
	e.position=p
	root.push_input(e,true)
func tap(p:Vector2)->void:
	touch(1,true,p)
	touch(1,false,p)
func drag_touch(p:Vector2)->void:
	var e:=InputEventScreenDrag.new()
	e.index=0
	e.position=p
	root.push_input(e,true)
