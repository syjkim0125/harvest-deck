extends SceneTree
## D159: shared world rules (heat on ice, lightning on metal), model-level.
const MODEL = preload("res://src/world.gd")
const P = preload("res://src/start_profile.gd")
const R = preload("res://src/world_rules.gd")
const FV = preload("res://src/first_voyage.gd")
var fails := 0
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok: fails += 1

func fresh(main: String, support: String, ship: String, gear: String) -> MODEL:
	var w := MODEL.new()
	w.profile = P.make_profile([0,0,0,0,0], main, support, "frontier", ship, gear)
	return w

## Point the ship so its exhaust (behind it) sits on the given ice body, stopped.
func aim_exhaust(w: MODEL, b: Dictionary) -> void:
	w.heading = 0.0
	w.position = b.pos + Vector2(float(b.r) + 40.0, 0)
	w.velocity = Vector2.ZERO

func _initialize() -> void:
	var legacy := MODEL.new()
	legacy.position = R.NEBULA
	for i in range(200): legacy.step(0.05, Vector2.ZERO)
	check(legacy.rules.ship_hits == 0 and legacy.rules_event.is_empty(), "voyages without a profile keep the old physics")

	# Heat.
	var w := fresh("pilot", "engineer", "sparrow", "scanner")
	var b: Dictionary = w.rules.ice[0]
	aim_exhaust(w, b)
	w.step(0.05, Vector2.ZERO)
	check(float(b.heat) == 0.0, "no thrust, no heat")
	var vented_at := -1
	var cargo := w.cargo
	for i in range(80):
		w.heading = 0.0
		w.position = b.pos + Vector2(float(b.r) + 40.0, 0)
		w.rules_event = ""
		w.step(0.05, Vector2(0.3, 0.0))
		if w.rules_event == "vent" and vented_at < 0: vented_at = i
		if b.melted: break
	check(vented_at >= 0, "warm ice vents gas")
	check(w.rules.notes.has("heat_melts_ice"), "the heat rule is noted once seen")
	check(b.melted and b.crystal, "enough thrust melts the ice and leaves a crystal")
	w.position = b.pos
	w.step(0.02, Vector2.ZERO)
	check(w.cargo == cargo + 1 and not b.crystal, "flying over the crystal collects it")
	var cold: Dictionary = w.rules.ice[4]
	aim_exhaust(w, cold)
	for i in range(10):
		w.heading = 0.0
		w.position = cold.pos + Vector2(float(cold.r) + 40.0, 0)
		w.step(0.05, Vector2(0.3, 0.0))
	var warm := float(cold.heat)
	for i in range(40): w.step(0.05, Vector2.ZERO)
	check(warm > 0.0 and float(cold.heat) < warm, "unheated ice cools back down")
	var w2 := fresh("pilot", "engineer", "sparrow", "scanner")
	var solid: Dictionary = w2.rules.ice[2]
	w2.position = solid.pos + Vector2(-5, 0)
	w2.velocity = Vector2(100, 0)
	w2.step(0.02, Vector2.ZERO)
	check(w2.position.distance_to(solid.pos) >= float(solid.r) + 15.9, "solid ice pushes the ship out")

	# Charge: lightning falls on the largest metal near the ship.
	var e := fresh("medic", "envoy", "mule", "cargo_pod")
	var lone := R.NEBULA + Vector2(-150, -200)
	e.position = lone
	check(e.rules.in_nebula(lone) and e.rules.pick_target(e) == "ship", "alone in the nebula the ship is the target")
	var big: Dictionary = e.rules.scrap[2]
	e.position = big.pos + Vector2(60, 0)
	check(e.rules.pick_target(e) == "scrap:2", "a bigger wreck nearby takes the bolt instead")
	check(e.rules.sensors_fogged(e), "weak sensors fog inside the nebula")
	var lantern := fresh("scout", "medic", "lantern", "scanner")
	lantern.position = R.NEBULA
	check(not lantern.rules.sensors_fogged(lantern), "sensor 5+ stays clear")

	# Full strike cycle beside the wreck: wreck struck, charged, scoopable.
	var events := []
	for i in range(120):
		e.position = big.pos + Vector2(60, 0)
		e.velocity = Vector2.ZERO
		e.rules_event = ""
		e.step(0.05, Vector2.ZERO)
		if not e.rules_event.is_empty(): events.append(e.rules_event)
		if events.has("scrap_struck"): break
	check(events.has("warn") and events.has("scrap_struck"), "warning then the bolt hits the wreck")
	check(float(big.charged) > 0.0 and e.rules.ship_hits == 0, "wreck charged, ship untouched")
	var c2 := e.cargo
	e.position = big.pos
	e.step(0.02, Vector2.ZERO)
	check(e.cargo == c2 + 1 and big.taken and e.rules.notes.has("charged_metal"), "charged metal can be scooped")

	# Alone: the ship is hit, loses control briefly (not with a heavy hull), hint after the second hit.
	var s := fresh("pilot", "scout", "sparrow", "thruster")
	var hits := []
	for i in range(400):
		s.position = lone
		s.rules_event = ""
		s.step(0.05, Vector2.ZERO)
		if s.rules_event in ["hit", "hit_hint"]:
			hits.append(s.rules_event)
			if hits.size() == 1:
				check(s.rules.controls_locked(), "a strike shakes a light hull's controls")
		if hits.size() >= 2: break
	check(hits == ["hit", "hit_hint"], "second hit brings the crew's one-line observation (help stage 1)")
	var m := fresh("engineer", "pilot", "mule", "cargo_pod")
	m.position = lone
	for i in range(200):
		m.position = lone
		m.rules_event = ""
		m.step(0.05, Vector2.ZERO)
		if m.rules_event == "hit": break
	check(m.rules.ship_hits == 1 and not m.rules.controls_locked(), "hull 5 shrugs off the jolt")

	# Dodge: leave the warned spot before the bolt falls.
	var d := fresh("pilot", "scout", "sparrow", "thruster")
	d.position = lone
	var got := ""
	for i in range(200):
		if d.rules.warn_left >= 0.0 and d.rules.warn_target == "ship":
			d.position = lone + Vector2(-45, 35)
		else:
			d.position = lone
		d.rules_event = ""
		d.step(0.05, Vector2.ZERO)
		if d.rules_event in ["hit", "dodged"]:
			got = d.rules_event
			break
	check(got == "dodged" and d.rules.ship_hits == 0, "moving off the warned spot dodges the bolt")

	# Sensor 5+ sees the warning earlier.
	var early := fresh("scout", "medic", "lantern", "scanner")
	early.position = lone
	var lead := 0.0
	for i in range(200):
		early.position = lone
		early.step(0.05, Vector2.ZERO)
		if early.rules.warn_left >= 0.0:
			lead = early.rules.warn_left
			break
	check(lead > R.WARN, "strong sensors get a longer warning")

	# Multiplicative: a towed hauler (metal, size 2) draws the bolt away from the ship.
	var t := fresh("engineer", "pilot", "mule", "cargo_pod")
	t.step(0.05, Vector2.ZERO)
	t.position = FV.HAULER_START + Vector2(0, 90)
	t.velocity = Vector2.ZERO
	check(t.voyage.choose(t, "tow") == "towing", "tow for the combination test")
	t.voyage.hauler = lone + Vector2(40, 0)
	t.position = lone
	check(t.rules.pick_target(t) == "hauler", "the towed hauler is bigger metal than the ship")

	# Save/restore.
	var snap := e.snapshot()
	var back := MODEL.new()
	back.restore(JSON.parse_string(JSON.stringify(snap)))
	check(back.rules.scrap[2].taken and back.rules.notes == e.rules.notes, "rule state and notes persist")
	var ws := w.snapshot()
	var back2 := MODEL.new()
	back2.restore(JSON.parse_string(JSON.stringify(ws)))
	check(back2.rules.ice[0].melted and not back2.rules.ice[0].crystal, "melted ice stays melted")
	var bad := w.snapshot()
	bad.rules = {"ice":[[9, true, false, true]], "notes":["x", "heat_melts_ice"], "hits":-4}
	var back3 := MODEL.new()
	back3.restore(bad)
	check(not back3.rules.ice[0].melted and back3.rules.notes == ["heat_melts_ice"] and back3.rules.ship_hits == 0, "corrupt rule data sanitized")

	print("world rules: %d failures" % fails)
	quit(1 if fails > 0 else 0)
