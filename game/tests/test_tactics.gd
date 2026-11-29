extends SceneTree
const G=preload("res://src/surface.gd")
const SCENE=preload("res://flight.tscn")
var fails:=0
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:fails+=1
func _initialize()->void:
	call_deferred("run")
func fresh()->G:
	var g:=G.new()
	g.pos=G.NEST+Vector2(0,68)
	g.step(1.0/60,Vector2.ZERO)
	return g
func advance(g:G,count:int)->void:
	for i in range(count):g.step(1.0/60,Vector2.ZERO)
func touch(id:int,down:bool,p:Vector2)->void:
	var e:=InputEventScreenTouch.new()
	e.index=id
	e.pressed=down
	e.position=p
	root.push_input(e,true)
func run()->void:
	var control:=fresh()
	var g:=fresh()
	check(g.phase=="warn" and g.tactics.hand(0)=="brace","initial threat and hand")
	var e:=g.tactics.energy
	check(g.play_card(0) and is_equal_approx(g.tactics.energy,e-2) and g.tactics.hand(0)=="advance","brace cost and rotation")
	advance(g,65)
	advance(control,65)
	check(control.hp==4 and g.hp==5 and g.tactic_serial==2,"brace prevents actual charge unlike control")
	check(g.tactics.used==1,"one card spent")
	g=fresh()
	g.tactics.energy=0
	check(not g.play_card(0) and g.tactics.used==0 and g.attack(),"basic attack independent of energy")
	advance(g,10)
	check(g.enemy_hp==2 and g.tactics.energy>0.6,"actual hit gives bounded recovery")
	g=fresh()
	g.tactics.energy=5
	check(g.cycle_card() and g.tactics.hand(1)=="break","paid rotation")
	check(g.play_card(1) and g.phase=="recover" and g.enemy_hp==3,"break changes window without damage")
	g.pos=g.hostile+Vector2(0,125)
	var before:=g.pos.distance_to(g.hostile)
	check(g.play_card(0) and g.pos.distance_to(g.hostile)<before and g.enemy_hp==3,"advance changes spacing")
	check(not g.change_deck(),"unsafe deck edit rejected")
	g=G.new()
	g.tactics.energy=1.5
	check(g.change_deck() and g.tactics.hand(0)=="break" and g.tactics.energy==1.5,"safe composition without energy reset")
	var next:=G.new()
	next.restore(g.snapshot())
	check(next.tactics.preset=="pressure" and next.tactics.order==g.tactics.order and next.tactics.energy==1.5,"persistent deck and resource")
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.paused=false
	scene.world.landed="moon"
	scene.world.surface=fresh()
	var p:Vector2=scene.card_rect(0).get_center()
	touch(0,true,Vector2(200,420))
	touch(1,true,p)
	touch(1,false,p)
	check(scene.world.surface.tactics.used==1 and scene.finger==0,"actual card touch preserves movement finger")
	touch(0,false,Vector2(200,420))
	scene.free()
	print("P0b TACTICS: %d failures"%fails)
	quit(1 if fails else 0)
