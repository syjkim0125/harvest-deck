extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
func _initialize()->void:call_deferred("run")
func tap(p:Vector2)->void:
	for pressed in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=pressed
		e.position=p
		root.push_input(e,true)
func capture(scene:Node,path:String)->bool:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image().save_png("res://build/deck-edit/"+path+".png")==OK
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/deck-edit"))
	var fail:=false
	for variant in ["guard","custom"]:
		var scene=SCENE.instantiate()
		scene.test_mode=true
		root.add_child(scene)
		await process_frame
		scene.set_process(false)
		scene.paused=false
		scene.world.landed="moon"
		var g:=G.new()
		scene.world.surface=g
		tap(scene.deck_rect().get_center())
		if variant=="custom":
			tap(scene.deck_slot(0).get_center())
			tap(scene.deck_slot(1).get_center())
		if not await capture(scene,variant+"-editor"):fail=true
		tap(scene.deck_commit_rect(1).get_center())
		g.pos=G.NEST+Vector2(0,55)
		g.step(1.0/60,Vector2.ZERO)
		var trace:Array=[]
		for i in range(72):
			if i==0:tap(scene.card_rect(0 if variant=="guard" else 1).get_center())
			if i==1:tap(scene.attack_rect().get_center())
			scene._process(1.0/60)
			trace.append({"frame":i,"hp":g.hp,"enemy_hp":g.enemy_hp,"phase":g.phase,"energy":g.tactics.energy,"used":g.tactics.used,"order":g.tactics.order.duplicate(),"composition":g.tactics.composition.duplicate(),"gap":g.pos.distance_to(g.hostile)})
			if i%6==0:
				if not await capture(scene,"%s-%02d"%[variant,i]):fail=true
		var f:=FileAccess.open("res://build/deck-edit/"+variant+".json",FileAccess.WRITE)
		f.store_string(JSON.stringify(trace," ",true,true))
		f.close()
		if g.hp!=5 or g.enemy_hp!=2 or g.tactics.used!=1:fail=true
		scene.free()
		await process_frame
	print("CYCLE08 DECK EDIT: 26 frames, two traces; failed=",fail)
	quit(1 if fail else 0)
