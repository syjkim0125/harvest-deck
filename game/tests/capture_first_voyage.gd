extends SceneTree
## STEP 05 (DEV-024) renders: signal, approach, help panel (ko/en, two captains), towing. Taps go through the
## real begin/end input path. Output: build/first-voyage/*.png
const SCENE = preload("res://flight.tscn")
const P = preload("res://src/start_profile.gd")
const FV = preload("res://src/first_voyage.gd")
const OUT := "res://build/first-voyage/"
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok: failures += 1

func shot(scene, name: String) -> void:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")

func tap(scene, p: Vector2) -> void:
	scene.begin(0, p)
	scene.end(0, p)

func make(profile: Dictionary, locale: String):
	var scene = SCENE.instantiate()
	scene.test_mode = true
	scene.fresh_journey = true
	scene.start_profile = profile
	root.add_child(scene)
	scene.voyage_view.setup(locale)
	scene.set_process(false)
	return scene

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var pilot := P.make_profile([0,0,0,0,0], "pilot", "engineer", "frontier", "sparrow", "scanner")
	var s = make(pilot, "ko")
	await process_frame
	s._process(1.0 / 60.0)
	check(s.world.voyage.state == "signal" and s.message_time > 0.0, "signal announced on the first frame in space")
	await shot(s, "01-signal-ko")
	s.world.position = FV.HAULER_START + Vector2(150, 120)
	s.world.velocity = Vector2.ZERO
	s.cam = s.world.position
	for i in range(30): s._process(1.0 / 60.0)
	await shot(s, "02-debris-ko")
	s.world.position = FV.HAULER_START + Vector2(70, 60)
	s.cam = s.world.position
	s._process(1.0 / 60.0)
	check(s.context_target() == "distress", "contextual action is the distress call")
	await shot(s, "03-reach-ko")
	tap(s, s.action_rect().get_center())
	check(s.distress_panel, "tapping the action opens the help panel")
	await shot(s, "04-panel-pilot-ko")
	# Tap the first row (thread) through the real input path.
	var sz: Vector2 = s.get_viewport_rect().size
	var rows: Array = s.voyage_view.options(s.world)
	tap(s, s.voyage_view.row_rect(sz, rows.size(), 0).get_center())
	check(not s.distress_panel and s.world.voyage.state == "carrying", "row tap chooses thread and closes the panel")
	s._process(1.0 / 60.0)
	await shot(s, "05-carrying-ko")
	s.queue_free()

	# A resonant on a Lantern sees the hidden clue row; dimmed rows show reasons.
	var res := {}
	for a in range(4):
		for b in range(4):
			res = P.make_profile([a, b, 1, 2, 0], "resonant", "medic", "choir_orphan", "lantern", "scanner")
			if not res.is_empty(): break
		if not res.is_empty(): break
	var r = make(res, "ko")
	await process_frame
	r._process(1.0 / 60.0)
	r.world.position = FV.HAULER_START + Vector2(-60, 60)
	r.cam = r.world.position
	r._process(1.0 / 60.0)
	tap(r, r.action_rect().get_center())
	check(r.distress_panel, "resonant opens the panel")
	await shot(r, "06-panel-resonant-ko")
	# Tapping outside closes the panel without choosing.
	tap(r, Vector2(20, 30))
	check(not r.distress_panel and r.world.voyage.state == "signal", "tap outside closes without a choice")
	r.queue_free()

	# Mule towing, English.
	var mule := P.make_profile([0,0,0,0,0], "engineer", "pilot", "dock_kid", "mule", "cargo_pod")
	var m = make(mule, "en")
	await process_frame
	m._process(1.0 / 60.0)
	m.world.position = FV.HAULER_START + Vector2(0, 80)
	m.cam = m.world.position
	m._process(1.0 / 60.0)
	tap(m, m.action_rect().get_center())
	await shot(m, "07-panel-mule-en")
	m.perform_action("help:tow")
	check(m.world.voyage.state == "towing", "mule tows")
	m.steer = Vector2(0.4, 1.0).limit_length()
	for i in range(150):
		m.world.step(1.0 / 60.0, m.steer)
		m.cam = m.world.position
	m.steer = Vector2.ZERO
	m._process(1.0 / 60.0)
	await shot(m, "08-towing-en")
	m.queue_free()
	print("first voyage capture: %d failures" % failures)
	quit(1 if failures > 0 else 0)
