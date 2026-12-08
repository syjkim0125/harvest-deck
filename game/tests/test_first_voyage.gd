extends SceneTree
## STEP 05 (DEV-024): first-voyage distress event, model-level.
const MODEL = preload("res://src/world.gd")
const P = preload("res://src/start_profile.gd")
const FV = preload("res://src/first_voyage.gd")
const VIEW = preload("res://src/voyage_view.gd")
var fails := 0
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok: fails += 1

## Answers that make the given job the recommended main class (any valid answers work for make_profile).
func profile(main: String, support: String, ship: String, gear: String, answers: Array = [0,0,0,0,0]) -> Dictionary:
	return P.make_profile(answers, main, support, "frontier", ship, gear)

func fresh(main: String, support: String, ship: String, gear: String, answers: Array = [0,0,0,0,0]) -> MODEL:
	var w := MODEL.new()
	w.profile = profile(main, support, ship, gear, answers)
	return w

func fly_to(w: MODEL, target: Vector2) -> void:
	# Teleport next to the target and stop, as if the player arrived slowly.
	w.position = target
	w.velocity = Vector2.ZERO

func open_ids(w: MODEL) -> Array:
	var out := []
	for path in FV.PATHS:
		if w.voyage.availability(w.profile, path).ok: out.append(path)
	return out

func _initialize() -> void:
	# Old voyages without a profile never get the event.
	var legacy := MODEL.new()
	legacy.step(0.1, Vector2.ZERO)
	check(legacy.voyage.state == "quiet" and legacy.voyage_event.is_empty(), "legacy voyage without profile: no event")

	var w := fresh("pilot", "engineer", "sparrow", "scanner")
	check(not w.profile.is_empty(), "test profile is valid")
	w.step(0.1, Vector2.ZERO)
	check(w.voyage.state == "signal" and w.voyage_event == "signal", "signal arrives on the first step in open space")
	check(w.voyage.journal == ["signal"], "signal logged once")
	w.voyage_event = ""
	w.step(0.1, Vector2.ZERO)
	check(w.voyage_event.is_empty(), "signal is announced only once")
	check(not w.can_interact("distress"), "panel not reachable from the start position")
	fly_to(w, FV.HAULER_START + Vector2(90, 0))
	check(w.can_interact("distress") and w.nearby() == "distress", "distress becomes the contextual action within reach")
	w.position = FV.HAULER_START + Vector2(130, 0)
	check(not w.can_interact("distress"), "no remote answer beyond reach")
	w.position = FV.HAULER_START + Vector2(90, 0)
	w.step(1.0, Vector2.ZERO)
	check(w.voyage.state == "signal", "being near does not force a choice (D111)")

	# Class and ship decide which ways are open.
	check(open_ids(w) == ["thread", "tow"], "pilot/engineer: thread by piloting, tow by engineering")
	var lantern := fresh("medic", "envoy", "lantern", "cargo_pod")
	check(open_ids(lantern) == ["scan", "treat", "talk"], "medic/envoy on Lantern: scan by sensor 5, treat, talk")
	check(lantern.voyage.availability(lantern.profile, "scan").by == "ship", "scan opened by the ship, not the skill")
	var mule := fresh("vanguard", "medic", "mule", "turret")
	check(open_ids(mule) == ["tow", "treat", "blast"], "vanguard/medic on Mule: tow by hull 5, treat, blast")
	var gunner := fresh("envoy", "scout", "sparrow", "turret")
	check(gunner.voyage.availability(gunner.profile, "blast").by == "gear", "turret gear opens blast without combat skill")
	var closed := gunner.voyage.availability(gunner.profile, "treat")
	check(not closed.ok and closed.have < closed.need, "closed way reports the needed and current proficiency")

	# Rows: six ways + relay + leave; the hidden clue only for those who can hear it.
	var view := VIEW.new()
	var rows := view.options(w)
	check(rows.size() == 8 and rows[6].id == "relay" and rows[7].id == "leave", "panel rows for a non-hidden captain")
	var hidden_answers := [0,0,0,0,0]
	# Q3B + Q4C unlocks the resonant (DEV-017); search the answer space for a valid resonant profile.
	var res := {}
	for a in range(4):
		for b in range(4):
			var ans := [a, b, 1, 2, 0]
			res = P.make_profile(ans, "resonant", "medic", "frontier", "lantern", "scanner")
			if not res.is_empty():
				hidden_answers = ans
				break
		if not res.is_empty(): break
	check(not res.is_empty(), "resonant profile exists for the hidden-clue test")
	var hearer := MODEL.new()
	hearer.profile = res
	hearer.step(0.1, Vector2.ZERO)
	fly_to(hearer, FV.HAULER_START + Vector2(0, 80))
	var hr := view.options(hearer)
	check(hr.size() == 9 and hr[6].id == "hear", "resonant captain sees the hidden clue row")
	check(hearer.voyage.choose(hearer, "hear") == "heard" and hearer.voyage.heard, "hearing the song logs the clue")
	check(hearer.voyage.state == "signal" and hearer.voyage.journal.has("song"), "the clue does not end the event")
	check(hearer.voyage.choose(hearer, "hear").is_empty(), "the clue is heard only once")
	check(w.voyage.choose(w, "hear").is_empty(), "non-hidden captain cannot pick the clue")

	# Closed ways are refused.
	check(w.voyage.choose(w, "treat").is_empty() and w.voyage.state == "signal", "closed way refused")

	# Thread: survivors aboard, delivered at the station for the reward.
	var credits := w.credits
	check(w.voyage.choose(w, "thread") == "aboard" and w.voyage.state == "carrying", "thread puts survivors aboard")
	check(not w.can_interact("distress"), "event no longer answerable once chosen")
	w.voyage_event = ""
	fly_to(w, FV.PORT + Vector2(0, 110))
	w.step(0.1, Vector2.ZERO)
	check(w.voyage.state == "done" and w.voyage_event == "delivered", "delivery near the station completes the rescue")
	check(w.credits == credits + 12 and w.voyage.standing(w.profile, "vela") == int(w.profile.standing.vela) + 5, "thread reward: credits and Vela standing")
	check(w.voyage.skill(w.profile, "piloting") == int(w.profile.skills.piloting) + FV.SKILL_GROWTH, "piloting grows by real use (D34)")

	# Tow: slower while towing, hauler follows, reward on delivery.
	var t := fresh("engineer", "pilot", "mule", "cargo_pod")
	t.step(0.1, Vector2.ZERO)
	fly_to(t, FV.HAULER_START + Vector2(0, 90))
	var base_factor := t.speed_factor()
	check(t.voyage.choose(t, "tow") == "towing", "tow starts")
	check(is_equal_approx(t.speed_factor() * t.voyage.speed_factor(), base_factor * FV.TOW_FACTOR), "towing slows the ship")
	for i in range(240): t.step(1.0 / 60.0, Vector2.DOWN)
	check(t.voyage.hauler.distance_to(t.position) < 140.0, "towed hauler follows the ship")
	var cargo := t.cargo
	fly_to(t, FV.PORT + Vector2(100, 0))
	t.step(0.1, Vector2.ZERO)
	check(t.voyage.state == "done" and t.cargo == cargo + 1, "tow delivered: reward cargo")

	# Scan: immediate result, hauler limps home, old wreck charted.
	check(lantern.voyage.state == "quiet", "lantern not yet stepped")
	lantern.step(0.1, Vector2.ZERO)
	fly_to(lantern, FV.HAULER_START + Vector2(-80, 0))
	check(lantern.voyage.choose(lantern, "scan") == "helped_scan" and lantern.discovered.has("ruin"), "scan charts the old wreck")
	for i in range(900): lantern.step(1.0 / 30.0, Vector2.ZERO)
	check(lantern.voyage.state == "done", "hauler limps to the station by itself")

	# Blast clears the debris field.
	mule.step(0.1, Vector2.ZERO)
	fly_to(mule, FV.HAULER_START + Vector2(0, -90))
	var mc := mule.cargo
	check(mule.voyage.choose(mule, "blast") == "helped_blast" and mule.voyage.cleared and mule.cargo == mc + 2, "blast clears debris and salvages")
	check(not mule.voyage.in_field(FV.HAULER_START), "no debris after blasting")

	# Relay: no skill needed, tug comes later, small standing.
	var r := fresh("scout", "envoy", "lantern", "scanner")
	r.step(0.1, Vector2.ZERO)
	fly_to(r, FV.HAULER_START + Vector2(70, 40))
	check(r.voyage.choose(r, "relay") == "relayed" and r.voyage.state == "signal", "relay keeps the event open until the tug arrives")
	check(r.voyage.choose(r, "relay").is_empty(), "relay only once")
	r.position = Vector2.ZERO
	for i in range(int(FV.RELAY_DELAY * 10) + 10): r.step(0.1, Vector2.ZERO)
	check(r.voyage.state == "limping" or r.voyage.state == "done", "tug arrives after the delay")
	for i in range(600): r.step(0.1, Vector2.ZERO)
	check(r.voyage.state == "done" and r.voyage.standing(r.profile, "vela") == int(r.profile.standing.vela) + 2, "relayed rescue: small Vela standing")

	# Ignore: the world moves on (D02); the station tug finds the hauler.
	var ig := fresh("pilot", "scout", "sparrow", "thruster")
	ig.step(0.1, Vector2.ZERO)
	for i in range(int(FV.LAPSE * 10) + 10): ig.step(0.1, Vector2.ZERO)
	check(ig.voyage.outcome == "lapsed" and ig.voyage.state in ["limping", "done"], "ignored call lapses: tug takes the hauler")
	check(ig.credits == 18, "ignoring has no reward and no penalty")

	# Debris: fast flight bounces the ship; slow approach is safe. Agility raises the safe speed.
	var d := fresh("medic", "envoy", "mule", "cargo_pod")
	d.step(0.1, Vector2.ZERO)
	check(d.voyage.safe_speed(d.profile) < w.voyage.safe_speed(w.profile), "Mule safe speed is lower than Sparrow's")
	d.position = FV.HAULER_START + Vector2(140, 0)
	d.velocity = Vector2(-200, 0)
	d.voyage_event = ""
	d.step(1.0 / 60.0, Vector2.LEFT)
	check(d.voyage.bumps == 1 and d.velocity.x > 0.0 and d.voyage_event == "bump", "fast entry bumps the ship back")
	var s := fresh("medic", "envoy", "mule", "cargo_pod")
	s.step(0.1, Vector2.ZERO)
	s.position = FV.HAULER_START + Vector2(140, 0)
	s.velocity = Vector2(-60, 0)
	s.step(1.0 / 60.0, Vector2.ZERO)
	check(s.voyage.bumps == 0, "slow entry is safe")

	# Save/restore keeps the event, gains and journal; corrupt values are cleaned.
	var snap := t.snapshot()
	var back := MODEL.new()
	check(back.restore(JSON.parse_string(JSON.stringify(snap))), "restore after JSON round trip")
	check(back.voyage.state == "done" and back.voyage.outcome == "tow" and back.voyage.journal == t.voyage.journal, "event state and journal persist")
	check(back.voyage.skill(back.profile, "engineering") == t.voyage.skill(t.profile, "engineering"), "skill growth persists")
	var carry := fresh("pilot", "engineer", "sparrow", "scanner")
	carry.step(0.1, Vector2.ZERO)
	fly_to(carry, FV.HAULER_START + Vector2(90, 0))
	carry.voyage.choose(carry, "thread")
	var b2 := MODEL.new()
	b2.restore(JSON.parse_string(JSON.stringify(carry.snapshot())))
	check(b2.voyage.state == "carrying", "survivors aboard survive a reload")
	var bad := carry.snapshot()
	bad.voyage = {"state":"boom", "outcome":"cheat", "skill_gain":{"piloting":9999, "nope":5}, "standing_gain":{"vela":"x"}, "journal":[1, "signal", "signal"]}
	var b3 := MODEL.new()
	b3.restore(bad)
	check(b3.voyage.state == "quiet" and b3.voyage.outcome == "" and b3.voyage.skill_gain == {"piloting":100} and b3.voyage.journal == ["signal"], "corrupt voyage data sanitized")
	var legacy_save := carry.snapshot()
	legacy_save.erase("voyage")
	var b4 := MODEL.new()
	check(b4.restore(legacy_save) and b4.voyage.state == "quiet", "saves from before STEP 05 start quiet")
	var no_profile := carry.snapshot()
	no_profile.profile = {}
	var b5 := MODEL.new()
	b5.restore(no_profile)
	check(b5.voyage.state == "quiet", "voyage data ignored without a profile")

	print("first voyage: %d failures" % fails)
	quit(1 if fails > 0 else 0)
