extends SceneTree
const SCENE=preload("res://flight.tscn")
var fails:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:fails+=1
func tap(p:Vector2)->void:
	for pressed in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=pressed
		e.position=p
		root.push_input(e,true)
func run()->void:
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	var w=scene.world
	w.landed="moon"
	w.surface.enemy_hp=0
	w.surface.hp=2
	w.surface.pos=w.surface.GROVE
	w.surface.observed=true
	w.surface.sampled=true
	w.surface.carried=1
	w.cargo=7
	w.credits=42
	w.surface.tactics.configure("pressure")
	w.surface.tactics.energy=1.2
	var before:String=JSON.stringify(w.snapshot())
	tap(scene.pause_rect().get_center())
	tap(scene.practice_rect().get_center())
	check(scene.practice_active and not scene.paused and scene.world!=w,"practice available from defeated saved encounter")
	check(scene.world.surface.enemy_hp==3 and scene.world.surface.hp==5 and scene.world.surface.danger(),"fresh foe immediately in range")
	check(scene.world.surface.tactics.composition==w.surface.tactics.composition and scene.world.surface.tactics.energy==5,"same selected deck with fresh practice energy")
	check(JSON.stringify(scene.persistent_world().snapshot())==before,"persistent save source still exact original")
	tap(scene.attack_rect().get_center())
	for i in range(10):scene._process(1.0/60)
	check(scene.world.surface.enemy_hp==2,"actual attack touch hits practice enemy")
	scene.world.surface.enemy_hp=0
	tap(scene.action_rect().get_center())
	check(scene.practice_active and scene.world.surface.enemy_hp==3,"retry button restores foe")
	scene.world.surface.hp=0
	tap(scene.action_rect().get_center())
	check(scene.world.surface.hp==5,"retry from defeat")
	tap(scene.pause_rect().get_center())
	tap(scene.practice_rect().get_center())
	check(scene.practice_active and not scene.paused and scene.world.surface.enemy_hp==3,"pause restart works")
	tap(scene.pause_rect().get_center())
	tap(scene.practice_rect(1).get_center())
	check(not scene.practice_active and scene.world==w and JSON.stringify(w.snapshot())==before,"exit restores exact original voyage")
	w.landed=""
	tap(scene.pause_rect().get_center())
	tap(scene.practice_rect().get_center())
	check(scene.practice_active and scene.world.landed=="moon","direct test from space")
	tap(scene.pause_rect().get_center())
	tap(scene.practice_rect(1).get_center())
	check(scene.world==w and w.landed=="","return to original orbit")
	scene.free()
	print("PRACTICE INPUT: %d failures"%fails)
	quit(1 if fails else 0)
