extends SceneTree
const G=preload("res://src/surface.gd")
const SCENE=preload("res://flight.tscn")
var fails:=0
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:fails+=1
func _initialize()->void:call_deferred("run")
func tap(p:Vector2)->void:
	for pressed in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=pressed
		e.position=p
		root.push_input(e,true)
func run()->void:
	var g:=G.new()
	g.tactics.energy=1.5
	check(not g.edit_deck(["brace","brace","brace","advance"]),"duplicate cap")
	check(not g.edit_deck(["unknown","brace","advance","break"]),"unknown card rejected")
	check(g.edit_deck(["advance","break","advance","brace"]) and g.tactics.hand(0)=="advance" and g.tactics.hand(1)=="break" and g.tactics.energy==1.5,"custom opening and retained energy")
	g.tactics.energy=4
	check(g.tactics.spend(1),"real rotation")
	var saved:Dictionary=JSON.parse_string(JSON.stringify(g.snapshot()))
	var restored:=G.new()
	restored.restore(saved)
	check(restored.tactics.composition==g.tactics.composition and restored.tactics.order==g.tactics.order and restored.tactics.energy==g.tactics.energy,"custom queue saved separately from composition")
	check(not g.edit_deck(g.tactics.composition) and g.tactics.order==restored.tactics.order,"unchanged configuration cannot reroll")
	g.pos=G.NEST+Vector2(0,55)
	check(not g.edit_deck(["brace","brace","advance","break"]),"unsafe edit denied")
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.paused=false
	scene.world.landed="moon"
	scene.world.surface=G.new()
	g=scene.world.surface
	tap(scene.deck_rect().get_center())
	check(scene.deck_panel,"actual touch opens editor")
	tap(scene.deck_slot(0).get_center())
	tap(scene.deck_slot(1).get_center())
	check(scene.deck_draft==["advance","break","break","brace"],"two slot selections form custom composition")
	tap(scene.deck_commit_rect(1).get_center())
	check(not scene.deck_panel and g.tactics.composition==["advance","break","break","brace"],"actual apply changes next hand")
	tap(scene.deck_rect().get_center())
	tap(scene.deck_slot(0).get_center())
	tap(scene.deck_commit_rect(0).get_center())
	check(g.tactics.composition==["advance","break","break","brace"],"cancel leaves deck intact")
	g.pos=G.NEST+Vector2(0,55)
	g.step(1.0/60,Vector2.ZERO)
	check(g.card_reason(0)!="" and g.card_reason(1)=="","different opening eligibility")
	tap(scene.card_rect(1).get_center())
	check(g.tactics.used==1 and g.phase=="recover" and g.tactics.order==["advance","break","brace","break"],"custom slot rotates and interrupts actual charge")
	scene.free()
	print("CYCLE08 DECK EDIT: %d failures"%fails)
	quit(1 if fails else 0)
