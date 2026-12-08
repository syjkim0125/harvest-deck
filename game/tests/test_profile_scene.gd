extends SceneTree
const SCENE = preload("res://profile.tscn")
const MODEL = preload("res://src/world.gd")
const P = preload("res://src/start_profile.gd")
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:
		failures += 1
func buttons(node: Node) -> Array:
	var out := []
	for c in node.get_children():
		if c is Button:
			out.append(c)
		out.append_array(buttons(c))
	return out
func screen_touch(at: Vector2, down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	return e
func run() -> void:
	for locale in ["ko","en"]:
		var s = SCENE.instantiate()
		s.test_mode = true
		s.locale = locale
		root.add_child(s)
		check(s.qa_state()=="profile:question:1","%s starts at question 1" % locale)
		check(buttons(s.body).size()==4,"%s four answers shown" % locale)
		check(not s.top_left.visible,"%s no back on first question" % locale)
		for a in [3,1,0,2]:
			s._answer(a)
		check(s.qa_state()=="profile:question:5" and s.top_left.visible,"%s reaches question 5 with back" % locale)
		s._back()
		check(s.q==3,"%s back returns to previous question" % locale)
		s._answer(2)
		s._answer(0)
		check(s.answers==[3,1,0,2,0],"%s re-answer replaces later answer" % locale)
		check(s.screen=="summary" and s.choice.main=="envoy" and s.choice.support=="scout" and s.choice.origin=="refugee","%s summary shows recommendation" % locale)
		s._open_picker("main")
		check(s.qa_state()=="profile:picker:main" and buttons(s.body).size()==6,"%s main picker lists six classes" % locale)
		s._pick("scout")
		check(s.choice.main=="scout" and s.choice.support=="envoy","%s picking support as main swaps them" % locale)
		s._open_picker("support")
		check(not ("scout" in s._picker_options()),"%s support excludes main" % locale)
		s._pick("medic")
		s._to_ship()
		check(s.screen=="ship" and s.choice.ship=="lantern","%s ship preselects scout recommendation" % locale)
		check(s.profile().is_empty(),"%s launch needs a module" % locale)
		s._pick_ship("mule")
		s._pick_gear("cargo_pod")
		s._launch()
		var prof: Dictionary = s.launched_profile
		check(prof.get("ship")=="mule" and prof.get("stats")==[2,5,6,2] and prof.get("main")=="scout" and prof.get("support")=="medic","%s launch builds edited profile" % locale)
		s.queue_free()
	# Hidden offer appears only when unlocked and can be taken.
	var h = SCENE.instantiate()
	h.test_mode = true
	root.add_child(h)
	for a in [0,2,0,0,3]:
		h._answer(a)
	check(h._hidden_offer()=="smuggler","smuggler offered after Q2C and Q5D")
	h._take_hidden("smuggler")
	check(h.choice.main=="smuggler" and h._hidden_offer()=="","taking hidden path sets main")
	h._to_ship()
	check(h.choice.ship=="sparrow","smuggler suggests sparrow")
	h._pick_gear("thruster")
	h._launch()
	check(h.launched_profile.get("main")=="smuggler","hidden profile launches")
	h.queue_free()
	var plain = SCENE.instantiate()
	plain.test_mode = true
	root.add_child(plain)
	for a in [3,1,0,2,0]:
		plain._answer(a)
	check(plain._hidden_offer()=="","no hidden offer without its answers")
	var bars := plain.find_children("*","ProgressBar",true,false)
	check(bars.size()==7 and int(bars[5].value)==45,"summary shows seven skill bars")
	check(plain.bg.color==plain.SHEET and not plain.top_left.visible,"summary uses the profile sheet layout")
	var helion = plain.find_child("faction_helion",true,false)
	var ashline = plain.find_child("faction_ashline",true,false)
	check(helion != null and helion.get_meta("level")==-2 and ashline.get_meta("level")==2 and plain.find_children("faction_*","",true,false).size()==6,"summary shows the faction ladder")
	plain._open_picker("main")
	plain._pick("pilot")
	bars = plain.find_children("*","ProgressBar",true,false)
	check(int(bars[0].value)==40 and int(bars[5].value)==15,"changing class updates the bars")
	plain._back()
	plain._back()
	check(plain.screen=="question" and plain.q==0,"restart from the sheet returns to question 1")
	plain.queue_free()
	var two = SCENE.instantiate()
	two.test_mode = true
	root.add_child(two)
	for a in [1,0,1,2,0]:
		two._answer(a)
	check(two._hidden_offers()==["beastmaster","resonant"],"two hidden paths offered together")
	check(buttons(two.body).size()==4,"summary shows no hidden-path card for now")
	two._take_hidden("resonant")
	check(two.choice.main=="resonant" and two._hidden_offers().is_empty(),"resonant can be taken")
	two.queue_free()
	# Touch: emulate_mouse_from_touch is off, so a tap must reach the button through the scene itself.
	var touch = SCENE.instantiate()
	touch.test_mode = true
	root.add_child(touch)
	await process_frame
	await process_frame
	var first: Button = touch.tap_targets()[0]
	var at: Vector2 = first.get_global_rect().get_center()
	touch._input(screen_touch(at,true))
	touch._input(screen_touch(at,false))
	check(touch.q==1 and touch.answers==[0],"tap on an answer advances the question")
	await process_frame
	await process_frame
	at = touch.tap_targets()[1].get_global_rect().get_center()
	touch._input(screen_touch(at,true))
	var drag := InputEventScreenDrag.new()
	drag.position = at+Vector2(0,-40)
	drag.relative = Vector2(0,-40)
	touch._input(drag)
	touch._input(screen_touch(at+Vector2(0,-40),false))
	check(touch.q==1,"dragging does not count as a tap")
	at = touch.top_left.get_global_rect().get_center()
	touch._input(screen_touch(at,true))
	touch._input(screen_touch(at,false))
	check(touch.q==0,"tap on back returns to the previous question")
	touch.queue_free()
	# Saved voyage keeps the profile; agility changes top speed only with a profile.
	var w := MODEL.new()
	check(is_equal_approx(w.speed_factor(),1.0),"voyage without profile keeps original speed")
	w.profile = P.make_profile([3,1,0,2,0],"envoy","scout","refugee","mule","scanner")
	check(is_equal_approx(w.speed_factor(),0.88),"mule agility 2 is 88 percent")
	var copy := MODEL.new()
	check(copy.restore(JSON.parse_string(JSON.stringify(w.snapshot()))) and copy.profile.get("ship")=="mule" and copy.ship_class()=="mule","profile survives save round trip")
	var old := w.snapshot()
	old.erase("profile")
	var legacy := MODEL.new()
	check(legacy.restore(old) and legacy.profile.is_empty() and legacy.ship_class()=="sparrow","older saves restore without a profile")
	var bad := w.snapshot()
	bad.profile.main = "smuggler"
	var rejected := MODEL.new()
	check(rejected.restore(bad) and rejected.profile.is_empty(),"invalid saved profile is dropped")
	for i in range(240):
		w.step(1.0/60.0,Vector2.RIGHT)
	check(w.velocity.length()<=235.0*0.88+0.5,"mule top speed respects agility")
	print("PROFILE SCENE %d failures" % failures)
	quit(1 if failures else 0)
