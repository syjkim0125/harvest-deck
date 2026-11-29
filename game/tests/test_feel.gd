extends SceneTree
const SCENE=preload("res://flight.tscn")
var failures:=0
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: failures+=1
func touch(id:int,down:bool,p:Vector2)->void:
	var e:=InputEventScreenTouch.new()
	e.index=id
	e.pressed=down
	e.position=p
	root.push_input(e,true)
func drag(id:int,p:Vector2)->void:
	var e:=InputEventScreenDrag.new()
	e.index=id
	e.position=p
	root.push_input(e,true)
func run()->void:
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.paused=false
	scene.world.landed="moon"
	var g=scene.world.surface
	g.pos=Vector2(200,-75)
	g.hostile=Vector2(200,-145)
	var p:=Vector2(200,410)
	var hit:Vector2=scene.attack_rect().get_center()
	touch(0,true,p)
	drag(0,p+Vector2(24,0))
	touch(1,true,hit)
	check(g.attack_serial==1 and g.attack_left>0 and scene.finger==0 and scene.steer.x>0,"second touch attacks immediately while primary drag remains")
	touch(1,false,hit)
	check(g.attack_serial==1 and scene.finger==0,"release does not repeat or cancel movement")
	touch(0,false,p+Vector2(24,0))
	var before:Vector2=g.hostile
	for i in range(10):scene._process(1.0/60)
	check(g.enemy_hp==2 and g.last_outcome=="hit" and g.fx_target==before and g.fx_pos.distance_to(before)<20,"contact recorded before knockback")
	check(g.contact_time-g.attack_started>=0.12 and g.contact_time-g.attack_started<0.14,"original contact timing preserved")
	for i in range(26):scene._process(1.0/60)
	check(g.attack_left<=0 and g.enemy_hp==2,"recovery no extra damage")
	g.pos=g.hostile+Vector2(0,150)
	g.phase="idle"
	touch(2,true,hit)
	touch(2,false,hit)
	for i in range(10):scene._process(1.0/60)
	check(g.enemy_hp==2 and g.last_outcome=="miss" and g.hitstop<=0,"whiff produces no hit stop/damage")
	scene.paused=true
	touch(0,true,scene.motion_rect().get_center())
	touch(0,false,scene.motion_rect().get_center())
	check(scene.reduce_motion,"reduced motion option")
	scene.free()
	print("P0 FEEL INPUT: %d failures"%failures)
	quit(1 if failures else 0)
