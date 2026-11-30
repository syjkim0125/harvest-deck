extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
const POSE=preload("res://src/thorn_pose.gd")
func _initialize()->void:call_deferred("run")
func tap(p:Vector2)->void:
	for pressed in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=pressed
		e.position=p
		root.push_input(e,true)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/grounded-enemy"))
	var fail:=false
	for variant in ["baseline","candidate"]:
		for scenario in ["charge","sweep"]:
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
			if variant=="baseline":scene.set_meta("cycle10_baseline",true)
			if scenario=="sweep":g.completed_charges=1
			var trace:Array=[]
			var offsets:Array=[]
			for i in range(72):
				if scenario=="charge" and i in [0,24]:tap(scene.attack_rect().get_center())
				if scenario=="sweep" and i==30:tap(scene.evade_rect().get_center())
				scene._process(1.0/60)
				trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"phase":g.phase,"pattern":g.attack_pattern,"x":g.hostile.x,"y":g.hostile.y,"gap":g.pos.distance_to(g.hostile),"energy":g.tactics.energy,"attack":g.attack_serial})
				var anchor:Vector2=POSE.old_anchor(g) if variant=="baseline" else POSE.anchor(g)
				offsets.append(anchor.distance_to(g.hostile))
				if i%6==0:
					scene.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					if root.get_texture().get_image().save_png("res://build/grounded-enemy/%s-%s-%02d.png"%[variant,scenario,i])!=OK:fail=true
			var f:=FileAccess.open("res://build/grounded-enemy/%s-%s.json"%[variant,scenario],FileAccess.WRITE)
			f.store_string(JSON.stringify({"trace":trace,"visual_offset":offsets}," ",true,true))
			f.close()
			if scenario=="charge" and g.enemy_hp!=1:fail=true
			if scenario=="sweep" and g.hp!=5:fail=true
			scene.free()
			await process_frame
	print("CYCLE10 GROUNDED ENEMY: 48 frames, 4 traces; failed=",fail)
	quit(1 if fail else 0)
