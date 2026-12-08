extends SceneTree
## D159 renders: ice heated by exhaust and venting, melted crystal, nebula warning over a wreck, bolt on the wreck,
## ship struck alone with fogged sensors. Output: build/world-rules/*.png
const SCENE = preload("res://flight.tscn")
const P = preload("res://src/start_profile.gd")
const R = preload("res://src/world_rules.gd")
const OUT := "res://build/world-rules/"
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok: failures += 1

func shot(scene, name: String) -> void:
	scene.cam = scene.world.position
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")

func make(profile: Dictionary):
	var scene = SCENE.instantiate()
	scene.test_mode = true
	scene.fresh_journey = true
	scene.start_profile = profile
	root.add_child(scene)
	scene.voyage_view.setup("ko")
	scene.set_process(false)
	return scene

## One frame through the real flight loop with a held steer.
func frame(s, steer: Vector2, dt: float = 1.0 / 30.0) -> void:
	s.steer = steer
	s.finger = 0
	s._process(dt)
	s.finger = -1
	s.steer = Vector2.ZERO

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var s = make(P.make_profile([0,0,0,0,0], "pilot", "engineer", "frontier", "sparrow", "scanner"))
	await process_frame
	s._process(1.0 / 60.0)
	var b: Dictionary = s.world.rules.ice[0]
	# Back the exhaust into the ice: face right, thrust right from just left... the exhaust is behind the ship.
	var vented := false
	for i in range(40):
		s.world.heading = 0.0
		s.world.position = b.pos + Vector2(float(b.r) + 42.0, 0)
		s.world.velocity = Vector2(5, 0)
		frame(s, Vector2(0.35, 0))
		if b.vented: vented = true
		if b.heat > 0.6: break
	check(vented and s.message_time > 0.0, "exhaust heats the ice until it vents, message shown")
	await shot(s, "01-ice-vent-ko")
	for i in range(30):
		s.world.heading = 0.0
		s.world.position = b.pos + Vector2(float(b.r) + 42.0, 0)
		frame(s, Vector2(0.35, 0))
		if b.melted: break
	check(b.melted and b.crystal, "ice melts and leaves a crystal")
	s.world.position = b.pos + Vector2(70, 30)
	s.world.velocity = Vector2.ZERO
	frame(s, Vector2.ZERO)
	await shot(s, "02-ice-crystal-ko")
	s.queue_free()

	var e = make(P.make_profile([0,0,0,0,0], "medic", "envoy", "frontier", "mule", "cargo_pod"))
	await process_frame
	e._process(1.0 / 60.0)
	var big: Dictionary = e.world.rules.scrap[2]
	var warned := false
	for i in range(200):
		e.world.position = big.pos + Vector2(70, 10)
		e.world.velocity = Vector2.ZERO
		frame(e, Vector2.ZERO, 1.0 / 20.0)
		if e.world.rules.warn_left >= 0.0 and e.world.rules.warn_left < 0.5:
			warned = true
			break
	check(warned and e.world.rules.warn_target == "scrap:2", "warning gathers over the big wreck")
	await shot(e, "03-nebula-warning-ko")
	for i in range(40):
		e.world.position = big.pos + Vector2(70, 10)
		frame(e, Vector2.ZERO, 1.0 / 30.0)
		if e.world.rules.flash > 0.0: break
	check(e.world.rules.flash > 0.0 and float(big.charged) > 0.0, "bolt falls on the wreck and charges it")
	await shot(e, "04-bolt-on-wreck-ko")
	e.queue_free()

	var a = make(P.make_profile([0,0,0,0,0], "pilot", "scout", "frontier", "sparrow", "thruster"))
	await process_frame
	a._process(1.0 / 60.0)
	var lone: Vector2 = R.NEBULA + Vector2(-150, -200)
	for i in range(300):
		a.world.position = lone
		a.world.velocity = Vector2.ZERO
		frame(a, Vector2.ZERO, 1.0 / 20.0)
		if a.world.rules.flash > 0.0 and a.world.rules.ship_hits > 0: break
	check(a.world.rules.ship_hits == 1 and a.world.rules.controls_locked(), "alone, the ship is struck and shaken")
	await shot(a, "05-ship-struck-fog-ko")
	a.queue_free()
	print("world rules capture: %d failures" % failures)
	quit(1 if failures > 0 else 0)
