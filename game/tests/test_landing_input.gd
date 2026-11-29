extends SceneTree
const SCENE=preload("res://flight.tscn")
var failures:=0
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: failures+=1
func touch(down:bool,p:Vector2)->void:
	var e:=InputEventScreenTouch.new()
	e.index=0
	e.pressed=down
	e.position=p
	root.push_input(e,true)
func drag(p:Vector2)->void:
	var e:=InputEventScreenDrag.new()
	e.index=0
	e.position=p
	root.push_input(e,true)
func synthetic_mouse(down:bool,p:Vector2)->void:
	var e:=InputEventMouseButton.new()
	e.device=InputEvent.DEVICE_ID_EMULATION
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	e.position=p
	root.push_input(e,true)
func run()->void:
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.paused=false
	scene.set_process(false)
	var start:=Vector2(205,420)
	var finish:=start+Vector2(65,-62)
	touch(true,start)
	drag(finish)
	for i in range(48): scene._process(1.0/60)
	touch(false,finish)
	for i in range(65): scene._process(1.0/60)
	check(scene.world.position.distance_to(scene.world.MOON)<scene.world.LAND_RADIUS,"actual viewport touch flies into landing range")
	check(scene.world.landed=="","approach does not force landing")
	var button:Vector2=scene.action_rect().get_center()
	touch(true,button)
	check(scene.world.landed=="","action occurs on release, not press")
	touch(false,button)
	check(scene.world.landed=="moon","actual viewport touch opens surface")
	synthetic_mouse(true,button)
	synthetic_mouse(false,button)
	check(scene.world.landed=="moon","synthetic mouse cannot trigger instant return")
	touch(true,button)
	touch(false,button)
	check(scene.world.landed=="ship","separate explicit tap boards ship")
	# Physical movement from airlock to bridge via actual touch drag.
	touch(true,start)
	drag(start+Vector2(0,-90))
	for i in range(166): scene._process(1.0/60)
	touch(false,start+Vector2(0,-90))
	check(scene.world.cabin.action(true)=="helm","touch walks through corridor to bridge")
	touch(true,button)
	touch(false,button)
	check(scene.world.landed=="","explicit bridge launch returns to orbit")
	var moon:Vector2=scene.wp(scene.world.site("moon"))
	touch(true,moon)
	drag(moon+Vector2(40,0))
	touch(false,moon+Vector2(40,0))
	check(scene.world.landed=="","drag beginning on planet does not land")
	touch(true,moon)
	touch(false,moon)
	check(scene.world.landed=="moon","direct tap on nearby planet lands")
	print("LANDING INPUT: %d failures"%failures)
	scene.free()
	quit(1 if failures else 0)
