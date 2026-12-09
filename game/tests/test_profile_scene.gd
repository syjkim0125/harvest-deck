extends SceneTree
const SCENE = preload("res://profile.tscn")
const MODEL = preload("res://src/world.gd")
const P = preload("res://src/start_profile.gd")
const RSPEC = preload("res://src/ui/ref_screen.gd")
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
func ids(s) -> Array:
	return s.pixel.hits.map(func(h): return h[1])
func tap_root(s, native: Vector2) -> void:
	var at: Vector2 = s.stage.to_root(native)
	s._input(screen_touch(at,true))
	s._input(screen_touch(at,false))
func center_of(s, id: String) -> Vector2:
	for h in s.pixel.hits:
		if h[1] == id:
			return h[0].get_center()
	return Vector2(-100,-100)
func run() -> void:
	# DEV-019 integer scale: whole-number factor that fits 240x427, never below 1.
	var ST = load("res://src/ui/pixel_stage.gd")
	check(ST.scale_for(Vector2(480,854))==2 and ST.scale_for(Vector2(1170,2532))==4 and ST.scale_for(Vector2(1518,854))==2 and ST.scale_for(Vector2(390,844))==1,"integer pixel scale per window size")
	var KIT = load("res://src/ui/pixel_kit.gd")
	var f11 = KIT.font("f11")
	check(KIT.has_pixel_fonts() and f11 is FontFile and f11.antialiasing==TextServer.FONT_ANTIALIASING_NONE,"Galmuri pixel font loads without antialiasing")
	for locale in ["ko","en"]:
		var s = SCENE.instantiate()
		s.test_mode = true
		s.locale = locale
		root.add_child(s)
		await process_frame
		check(s.qa_state()=="profile:question:1" and s.stage.visible and not s.classic.visible,"%s starts at question 1 on the pixel stage" % locale)
		check(s.pixel.ref and s.pixel.art.has("art") and s.pixel.art.h<=s.stage.native.y and s.pixel.art.h>=s.stage.native.y/2,"%s question is drawn on reference picture 2 (DEV-023)" % locale)
		check(s.stage.k>=1 and s.stage.native.x>=240 and s.stage.native.y>=427 and s.stage.native.x*s.stage.k<=s.stage.physical_size().x+0.5,"%s stage uses a whole-number scale" % locale)
		check(ids(s)==["opt0","opt1","opt2","opt3"],"%s four answers, no confirm strip, no back on the first question" % locale)
		check(RSPEC.spec("question").boxes.has("sign") and RSPEC.spec("record").boxes.has("sign") and not RSPEC.spec("question").boxes.has("confirmbox"),"%s both signs are cleared for the steps, the confirm bar is gone" % locale)
		s.pixel.activate("opt3")
		check(s.q==0 and s.pixel.selected==3 and s.pixel.advancing==3,"%s one tap takes the answer: its row lights first" % locale)
		s.pixel.activate("opt1")
		s.pixel.activate("back")
		check(s.pixel.selected==3,"%s taps while the answer is taken are ignored" % locale)
		s.pixel._process(0.2)
		check(s.q==0,"%s the row stays lit for a moment" % locale)
		s.pixel._process(0.2)
		check(s.q==1 and s.answers==[3] and s.pixel.selected==-1 and s.pixel.advancing==-1,"%s then the next question comes" % locale)
		s.pixel.activate("opt1")
		s.pixel._process(0.4)
		check(s.q==2 and s.answers==[3,1],"%s the second answer is taken the same way" % locale)
		check("back" in ids(s),"%s back appears after the first question" % locale)
		s.pixel.activate("back")
		check(s.q==1 and s.pixel.selected==1,"%s back shows the answer given" % locale)
		s.pixel.activate("opt1")
		s.pixel._process(0.4)
		for a in [0,2]:
			s._answer(a)
		check(s.qa_state()=="profile:question:5","%s reaches question 5" % locale)
		s.pixel.activate("back")
		check(s.q==3 and s.pixel.selected==2,"%s back returns to the previous question" % locale)
		s._answer(2)
		s._answer(0)
		check(s.answers==[3,1,0,2,0],"%s re-answer replaces later answer" % locale)
		check(s.screen=="summary" and s.choice.main=="envoy" and s.choice.support=="scout" and s.choice.origin=="refugee","%s record shows the result" % locale)
		check(ids(s)==["again","sign"] and s.pixel.mode=="record" and s.pixel.revealed,"%s record offers only answer-again and sign (V1)" % locale)
		check(not s.has_method("_open_picker") and not s.has_method("_pick"),"%s no way to change the result (V1)" % locale)
		check(s.pixel.ref,"%s record is drawn on reference picture 1 (DEV-023)" % locale)
		s.pixel.sign_now()
		s.pixel._process(0.5)
		check(s.screen=="companion" and s.stage.visible and s.pixel.mode=="companion" and s.pixel.ref,"%s signing leads to the first companion (DEV-023)" % locale)
		check(ids(s)==["card0","card1","card2","card3","card4","prev","next"],"%s five companion cards and two arrows" % locale)
		s.pixel.activate("card2")
		check(s.screen=="companion" and s.pixel.selected==2 and s.pixel.job==0 and ids(s)==["card0","card1","card2","card3","card4","prev","next","jprev","jnext","job0","job1","join"],"%s a card chooses the companion and shows its classes on the hologram (DEV-026)" % locale)
		check(s.pixel.pan_target<s.pixel.pan or s.pixel.art.w<=int(s.pixel.size.x),"%s the view slides toward the hologram" % locale)
		s.pixel.activate("card2")
		check(s.screen=="companion","%s a second tap on the card does not sign on" % locale)
		s.pixel.activate("jnext")
		check(s.pixel.job==1,"%s the next arrow shows the second class" % locale)
		s.pixel.activate("jnext")
		check(s.pixel.job==0,"%s and wraps around" % locale)
		s.pixel.activate("job1")
		check(s.pixel.job==1,"%s a tap on a lit ring station shows its class" % locale)
		s.pixel.activate("join")
		check(s.screen=="ship" and s.choice.companion=="cp2" and s.choice.companion_job=="pilot" and s.choice.ship=="mule" and not s.stage.visible and s.classic.visible,"%s sign on takes the companion with the class shown and goes to the ship" % locale)
		check(s.profile().is_empty(),"%s launch needs a module" % locale)
		s._pick_gear("scanner")
		s._launch()
		var prof: Dictionary = s.launched_profile
		check(prof.get("ship")=="mule" and prof.get("main")=="envoy" and prof.get("support")=="scout" and prof.get("origin")=="refugee" and prof.get("companion")=="cp2" and prof.get("companion_job")=="pilot","%s launch builds the profile with the companion and its class" % locale)
		s._back()
		check(s.screen=="companion" and s.stage.visible and s.pixel.selected==2 and s.pixel.job==1,"%s ship back returns to the companion, still chosen with its class" % locale)
		s.pixel.activate("card0")
		check(s.pixel.selected==0 and s.pixel.job==0,"%s another card starts on its first class" % locale)
		s.pixel.activate("join")
		check(s.screen=="meet" and s.choice.companion=="cp0" and s.choice.companion_job=="scout" and ids(s)==["go"],"%s the white-haired companion has a meeting screen" % locale)
		s.pixel.activate("go")
		check(s.screen=="ship","%s meeting goes on to the ship" % locale)
		s._back()
		s._back()
		check(s.screen=="summary" and s.stage.visible,"%s companion back returns to the record" % locale)
		s.pixel.activate("again")
		check(s.screen=="question" and s.q==4 and s.answers==[3,1,0,2,0] and s.pixel.selected==0,"%s answer again returns to question 5 with the answers kept" % locale)
		s.pixel.activate("back")
		s.pixel.activate("opt1")
		s.pixel._process(0.4)
		check(s.q==4 and s.answers==[3,1,0,1,0] and s.pixel.selected==0,"%s changing an earlier answer keeps the later ones" % locale)
		s.queue_free()
	# Hold to sign: a short press does nothing, sliding off cancels, a full hold signs.
	var h = SCENE.instantiate()
	h.test_mode = true
	root.add_child(h)
	await process_frame
	for a in [3,1,0,2,0]:
		h._answer(a)
	var sign_at := center_of(h,"sign")
	h.pixel.press(sign_at)
	h.pixel._process(0.4)
	h.pixel.release(sign_at)
	check(not h.pixel.signed and h.pixel.hold==0.0 and h.screen=="summary","short press does not sign")
	h.pixel.press(sign_at)
	h.pixel._process(0.5)
	h.pixel.drag(Vector2(sign_at.x,sign_at.y-60))
	h.pixel._process(0.8)
	check(not h.pixel.signed,"sliding off the button cancels the hold")
	h.pixel.release(Vector2(sign_at.x,sign_at.y-60))
	h.pixel.press(sign_at)
	h.pixel._process(0.6)
	h.pixel._process(0.5)
	check(h.pixel.signed and h.screen=="summary","full hold signs")
	h.pixel._process(0.5)
	check(h.screen=="companion","signed record moves on to the companion")
	# Wide picture: a sideways drag pans it and is not a tap; the arrows step one card.
	var start_pan: float = h.pixel.pan
	var mid := Vector2(h.pixel.size.x/2.0,h.pixel.size.y/2.0)
	h.pixel.press(mid)
	h.pixel.drag(mid+Vector2(-60,0))
	h.pixel.release(mid+Vector2(-60,0))
	check(h.pixel.art.w>int(h.pixel.size.x) and h.pixel.pan<start_pan and h.pixel.selected==-1,"dragging pans the companion picture without selecting")
	var before: float = h.pixel.pan_target
	h.pixel.activate("next")
	check(h.pixel.pan_target<before,"next arrow slides toward the later cards")
	for i in range(30):
		h.pixel._process(0.05)
	check(is_equal_approx(h.pixel.pan,h.pixel.pan_target),"the slide settles")
	tap_root(h,center_of(h,"card3"))
	check(h.pixel.selected==3,"tap on a card through the scene selects it")
	for i in range(40):
		h.pixel._process(0.05)
	var hz: Vector2 = Vector2(h.pixel._box("holo").get_center())
	var settled: float = h.pixel.pan
	h.pixel.press(hz)
	h.pixel.drag(hz+Vector2(-30,2))
	h.pixel.release(hz+Vector2(-30,2))
	check(h.pixel.job==1 and is_equal_approx(h.pixel.pan,settled) and h.screen=="companion","a sideways swipe on the hologram changes the class, not the view")
	h.pixel.press(hz)
	h.pixel.drag(hz+Vector2(30,0))
	h.pixel.release(hz+Vector2(30,0))
	check(h.pixel.job==0,"swiping the other way goes back")
	h.queue_free()
	# A slow device may handle the press and the release in one frame: the real time held still counts.
	var slow = SCENE.instantiate()
	slow.test_mode = true
	root.add_child(slow)
	await process_frame
	for a in [3,1,0,2,0]:
		slow._answer(a)
	var at_sign := center_of(slow,"sign")
	slow.pixel.press(at_sign)
	slow.pixel.press_ms -= 1200
	slow.pixel.release(at_sign)
	check(slow.pixel.signed,"a full hold counts real time even without frames in between")
	slow.pixel._process(0.5)
	check(slow.screen=="companion","slow-frame signature moves on to the companion")
	slow.queue_free()
	# Touch through the scene: emulate_mouse_from_touch is off, so taps reach the pixel screen via _input.
	var touch = SCENE.instantiate()
	touch.test_mode = true
	root.add_child(touch)
	await process_frame
	tap_root(touch,center_of(touch,"opt0"))
	check(touch.q==0 and touch.pixel.selected==0,"tap lights an answer")
	touch.pixel._process(0.4)
	check(touch.q==1 and touch.answers==[0],"and answers it")
	var at: Vector2 = touch.stage.to_root(center_of(touch,"opt1"))
	touch._input(screen_touch(at,true))
	var drag := InputEventScreenDrag.new()
	drag.position = at+Vector2(0,-40)
	drag.relative = Vector2(0,-40)
	touch._input(drag)
	touch._input(screen_touch(at+Vector2(0,-40),false))
	check(touch.q==1 and touch.pixel.selected==-1,"dragging does not count as a tap")
	tap_root(touch,center_of(touch,"back"))
	check(touch.q==0 and touch.pixel.selected==0,"tap on back returns to the previous question, answer shown")
	var round_trip: Vector2 = touch.stage.to_native(touch.stage.to_root(Vector2(37,211)))
	check(round_trip.distance_to(Vector2(37,211))<0.01,"native and root coordinates round-trip")
	touch.queue_free()
	# Without the pictures the DEV-019 code-drawn screens and a plain companion list remain.
	var REF = load("res://src/ui/ref_screen.gd")
	REF.reset()
	for n in REF.NAMES:
		REF.failed[n] = true
	var bare = SCENE.instantiate()
	bare.test_mode = true
	root.add_child(bare)
	await process_frame
	check(not bare.pixel.ref and ids(bare)==["opt0","opt1","opt2","opt3"],"missing picture falls back to the code-drawn question")
	for a in [3,1,0,2,0]:
		bare._answer(a)
	bare.pixel.sign_now()
	bare.pixel._process(0.5)
	check(bare.screen=="companion" and ids(bare)==["card0","card1","card2","card3","card4"],"missing picture shows the companions as a list")
	bare.pixel.activate("card0")
	check(ids(bare)==["card0","card1","card2","card3","card4","jprev","jnext","join"],"the list shows the chosen one's class between arrows and a sign-on button")
	bare.pixel.activate("jnext")
	bare.pixel.activate("join")
	check(bare.screen=="ship" and bare.choice.companion=="cp0" and bare.choice.companion_job=="pilot","without the meeting picture the first card goes straight to the ship")
	bare.queue_free()
	REF.reset()
	REF.request_all()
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
