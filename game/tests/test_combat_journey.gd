extends SceneTree
const SCENE=preload("res://flight.tscn")
const G=preload("res://src/surface.gd")
const W=preload("res://src/world.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:failures+=1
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
func tap(p:Vector2)->void:
	touch(true,p);touch(false,p)
func tick(scene:Node,n:int)->void:
	for i in range(n):scene._process(1.0/60)
func walk(scene:Node,target:Vector2,limit:int=320,stop_for_threat:bool=false)->void:
	var start:=Vector2(205,420)
	touch(true,start)
	for i in range(limit):
		var g:G=scene.world.surface
		if stop_for_threat and g.phase=="warn" and g.pos.distance_to(g.hostile)<75:break
		var d:=target-g.pos
		if d.length()<5:break
		drag(start+d.normalized()*78)
		scene._process(1.0/60)
	touch(false,start)
func run()->void:
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.paused=false
	var start:=Vector2(205,420)
	var finish:=start+Vector2(65,-62)
	touch(true,start);drag(finish)
	tick(scene,48)
	touch(false,finish)
	tick(scene,65)
	check(scene.world.position.distance_to(scene.world.MOON)<scene.world.LAND_RADIUS,"fly to landing through actual touch")
	tap(scene.action_rect().get_center())
	check(scene.world.landed=="moon","land explicitly")
	tap(scene.deck_rect().get_center())
	tap(scene.deck_slot(0).get_center())
	tap(scene.deck_slot(1).get_center())
	tap(scene.deck_commit_rect(1).get_center())
	var g:G=scene.world.surface
	check(g.tactics.composition==["advance","break","break","brace"],"build custom deck at ship")
	walk(scene,Vector2(200,160))
	walk(scene,Vector2(200,-110),300,true)
	check(g.phase=="warn" and g.card_reason(1)=="","walk into actual charge and eligible BREAK")
	tap(scene.card_rect(1).get_center())
	tap(scene.attack_rect().get_center())
	tick(scene,10)
	check(g.enemy_hp==2 and g.link_hits==1 and g.hp==5,"card creates real opening then direct linked hit")
	# Retreat by choice, not forced combat victory. Keep the actual persistent result.
	walk(scene,Vector2(200,160))
	walk(scene,G.START)
	check(g.pos.distance_to(G.START)<62,"physical return from optional fight")
	tap(scene.action_rect().get_center())
	check(scene.world.landed=="ship" and g.enemy_hp==2,"board with persistent enemy state")
	touch(true,start);drag(start+Vector2(0,-90))
	tick(scene,166)
	touch(false,start+Vector2(0,-90))
	check(scene.world.cabin.action(true)=="helm","walk to bridge")
	tap(scene.action_rect().get_center())
	check(scene.world.landed=="","return to flight")
	var state:Dictionary=JSON.parse_string(JSON.stringify(scene.world.snapshot()))
	var restored:=W.new()
	check(restored.restore(state) and restored.surface.enemy_hp==2 and restored.surface.tactics.composition==g.tactics.composition,"save preserves encounter and deck")
	scene.free()
	print("CYCLE10 INTEGRATED JOURNEY: %d failures"%failures)
	quit(1 if failures else 0)
