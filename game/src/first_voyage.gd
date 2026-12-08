extends RefCounted
## STEP 05 first voyage (DEV-024, D111): one short optional event right after launch.
## A small hauler is stuck in a debris field and sends a distress call. The player may approach, help in a way
## their class, ship or gear allows, report it to the station, or simply fly on; nobody forces a fight.
## Pure model: flight.gd draws it, world.gd steps and saves it. All names, places and numbers are hypotheses.

const START_PROFILE = preload("res://src/start_profile.gd")

const HAULER_START := Vector2(-300, -330)
const PORT := Vector2(-150, 130)
const FIELD := 150.0          # debris field radius around the stuck hauler
const REACH := 100.0          # the help panel opens within this distance
const DELIVER := 120.0        # carrying survivors / towing completes this close to the station
## Safe speed inside the debris field: base + per agility point (agility 2 = 116, 3 = 134, 5 = 170, 6 = 188).
const SAFE_BASE := 80.0
const SAFE_PER_AGILITY := 18.0
## Play seconds after the signal before the station tug comes on its own (world moves on, D02).
const LAPSE := 420.0
## Seconds until the station tug arrives after the player reports the coordinates.
const RELAY_DELAY := 45.0
const LIMP_SPEED := 42.0
const TOW_FACTOR := 0.75      # top speed and thrust while towing
const SKILL_NEED := 25        # captain proficiency needed (main 40+, support 25+ at start)
const SKILL_GROWTH := 3       # D34: real use grows the proficiency used

## Ways to help, in panel order. Each needs a proficiency, or a ship stat / gear that does the same job.
const PATHS := ["thread", "scan", "tow", "treat", "talk", "blast"]
const PATH_SKILL := {"thread":"piloting", "scan":"survey", "tow":"engineering", "treat":"medicine",
	"talk":"negotiation", "blast":"combat", "hear":"communion"}
## PATH_SHIP[path] = [stat index (agility, hull, cargo, sensor), minimum]
const PATH_SHIP := {"thread":[0, 5], "scan":[3, 5], "tow":[1, 5]}
const PATH_GEAR := {"blast":"turret"}
## Rewards: credits, cargo units, faction standing, charted site, journal lines. Hypothesis values.
const REWARD := {
	"thread":{"credits":12, "standing":{"vela":5}, "journal":["thanks_thread"]},
	"scan":{"credits":6, "chart":"ruin", "journal":["chart_ruin"]},
	"tow":{"credits":15, "cargo":1, "journal":["thanks_tow"]},
	"treat":{"credits":4, "standing":{"outriders":5}, "journal":["bond_teo"]},
	"talk":{"credits":6, "standing":{"vela":5}, "journal":["rumor_trader"]},
	"blast":{"credits":4, "cargo":2, "journal":["salvage"]},
	"relay":{"standing":{"vela":2}, "journal":["relayed"]},
	"hear":{"journal":["song"]},
}
const STATES := ["quiet", "signal", "carrying", "towing", "limping", "done"]
const OUTCOMES := ["", "thread", "scan", "tow", "treat", "talk", "blast", "relay", "lapsed"]

var state := "quiet"
var outcome := ""
var since_signal := 0.0
var relay_left := -1.0
var heard := false
var cleared := false
var hauler := HAULER_START
var bumps := 0
var bump_cool := 0.0
var skill_gain := {}
var standing_gain := {}
var journal: Array[String] = []

func active() -> bool:
	return state == "signal"

func skill(profile: Dictionary, id: String) -> int:
	var base := 0
	var skills = profile.get("skills", {})
	if skills is Dictionary:
		base = int(skills.get(id, 0))
	return base + int(skill_gain.get(id, 0))

## {ok, skill, have, need, ship (stat index or -1), gear}: why a way to help is or is not open.
func availability(profile: Dictionary, path: String) -> Dictionary:
	var sk: String = PATH_SKILL.get(path, "")
	var have := skill(profile, sk)
	var out := {"ok":have >= SKILL_NEED, "skill":sk, "have":have, "need":SKILL_NEED, "ship":-1, "gear":"", "by":"skill"}
	if PATH_SHIP.has(path):
		out.ship = PATH_SHIP[path][0]
		var stats = profile.get("stats", [])
		if not out.ok and stats is Array and stats.size() == 4 and int(stats[out.ship]) >= int(PATH_SHIP[path][1]):
			out.ok = true
			out.by = "ship"
	if PATH_GEAR.has(path):
		out.gear = PATH_GEAR[path]
		if not out.ok and str(profile.get("gear", "")) == out.gear:
			out.ok = true
			out.by = "gear"
	return out

## The hidden-class clue is only offered to captains who can hear it; nobody else learns it exists.
func can_hear(profile: Dictionary) -> bool:
	return not heard and skill(profile, "communion") >= SKILL_NEED

func safe_speed(profile: Dictionary) -> float:
	var stats = profile.get("stats", [])
	var agility := 5
	if stats is Array and stats.size() == 4:
		agility = int(stats[0])
	return SAFE_BASE + SAFE_PER_AGILITY * float(agility)

func in_field(pos: Vector2) -> bool:
	return not cleared and state != "quiet" and pos.distance_to(HAULER_START) < FIELD

func can_open(pos: Vector2) -> bool:
	return state == "signal" and pos.distance_to(hauler) <= REACH

func speed_factor() -> float:
	return TOW_FACTOR if state == "towing" else 1.0

## Advances the event with the world. Returns an event id for the flight screen to announce, or "".
func step(world, dt: float) -> String:
	var event := ""
	bump_cool = maxf(0.0, bump_cool - dt)
	match state:
		"quiet":
			# Only voyages started from a STEP 03/04 profile get the first-voyage event; old saves are unchanged.
			if not world.profile.is_empty() and world.landed.is_empty():
				state = "signal"
				journal.append("signal")
				return "signal"
			return ""
		"signal":
			since_signal += dt
			if relay_left >= 0.0:
				relay_left -= dt
				if relay_left <= 0.0:
					relay_left = -1.0
					state = "limping"
					event = "tug"
			elif since_signal >= LAPSE:
				outcome = "lapsed"
				state = "limping"
				journal.append("lapsed")
				event = "lapsed"
		"carrying":
			if world.landed.is_empty() and world.position.distance_to(PORT) < DELIVER:
				_grant(world, "thread")
				state = "done"
				event = "delivered"
		"towing":
			if world.landed.is_empty():
				var back: Vector2 = Vector2.from_angle(world.heading) * -74.0
				hauler = hauler.lerp(world.position + back, 1.0 - exp(-dt * 3.0))
				if world.position.distance_to(PORT) < DELIVER:
					_grant(world, "tow")
					state = "done"
					event = "delivered"
		"limping":
			hauler = hauler.move_toward(PORT, LIMP_SPEED * dt)
			if hauler.distance_to(PORT) < 1.0:
				state = "done"
				if outcome == "relay":
					_grant(world, "relay")
					event = "relay_done"
				elif outcome == "lapsed":
					event = "lapsed_done"
				else:
					event = "safe"
	# Debris only matters in open space; fast flying bumps the ship back out (no lasting damage yet).
	if world.landed.is_empty() and in_field(world.position) and bump_cool <= 0.0 and world.velocity.length() > safe_speed(world.profile):
		var away: Vector2 = (world.position - HAULER_START).normalized()
		if away == Vector2.ZERO:
			away = Vector2.UP
		world.velocity = away * world.velocity.length() * 0.35
		bumps += 1
		bump_cool = 0.8
		if event.is_empty():
			event = "bump"
	return event

## Player decision from the help panel. Returns a message id, or "" when the choice is not allowed now.
func choose(world, path: String) -> String:
	if not can_open(world.position) or not world.landed.is_empty():
		return ""
	if path == "hear":
		if not can_hear(world.profile):
			return ""
		heard = true
		_grant(world, "hear")
		return "heard"
	if path == "relay":
		if relay_left >= 0.0:
			return ""
		outcome = "relay"
		relay_left = RELAY_DELAY
		return "relayed"
	if not (path in PATHS) or not availability(world.profile, path).ok:
		return ""
	outcome = path
	match path:
		"thread":
			state = "carrying"
			return "aboard"
		"tow":
			state = "towing"
			return "towing"
		"blast":
			cleared = true
	state = "limping"
	_grant(world, path)
	return "helped_" + path

func _grant(world, path: String) -> void:
	var r: Dictionary = REWARD.get(path, {})
	world.credits += int(r.get("credits", 0))
	world.cargo += int(r.get("cargo", 0))
	var st: Dictionary = r.get("standing", {})
	for f in st:
		standing_gain[f] = int(standing_gain.get(f, 0)) + int(st[f])
	if r.has("chart") and not world.discovered.has(r.chart):
		world.discovered.append(r.chart)
	for line in r.get("journal", []):
		if not journal.has(line):
			journal.append(line)
	if PATH_SKILL.has(path):
		var sk: String = PATH_SKILL[path]
		skill_gain[sk] = int(skill_gain.get(sk, 0)) + SKILL_GROWTH

## Faction standing as the captain sees it now: start profile plus what the voyage changed.
func standing(profile: Dictionary, faction: String) -> int:
	var base := 0
	var st = profile.get("standing", {})
	if st is Dictionary:
		base = int(st.get(faction, 0))
	return clampi(base + int(standing_gain.get(faction, 0)), -100, 100)

func snapshot() -> Dictionary:
	return {"state":state, "outcome":outcome, "since":since_signal, "relay":relay_left, "heard":heard, "cleared":cleared,
		"hx":hauler.x, "hy":hauler.y, "bumps":bumps, "skill_gain":skill_gain.duplicate(), "standing_gain":standing_gain.duplicate(),
		"journal":journal.duplicate()}

func restore(data: Dictionary) -> void:
	state = str(data.get("state", "quiet"))
	if not (state in STATES):
		state = "quiet"
	outcome = str(data.get("outcome", ""))
	if not (outcome in OUTCOMES):
		outcome = ""
	since_signal = maxf(0.0, float(data.get("since", 0.0)))
	relay_left = float(data.get("relay", -1.0))
	if relay_left < 0.0 or relay_left > RELAY_DELAY or state != "signal":
		relay_left = -1.0
	heard = bool(data.get("heard", false))
	cleared = bool(data.get("cleared", false))
	hauler = Vector2(float(data.get("hx", HAULER_START.x)), float(data.get("hy", HAULER_START.y))).clamp(Vector2(-1450, -1600), Vector2(1450, 1600))
	if state in ["quiet", "signal"]:
		hauler = HAULER_START
	elif state == "done":
		hauler = PORT
	bumps = maxi(0, int(data.get("bumps", 0)))
	skill_gain = {}
	var sg = data.get("skill_gain", {})
	if sg is Dictionary:
		for k in sg:
			if str(k) in START_PROFILE.SKILLS:
				skill_gain[str(k)] = clampi(int(sg[k]), 0, 100)
	standing_gain = {}
	var fg = data.get("standing_gain", {})
	if fg is Dictionary:
		for k in fg:
			if str(k) in START_PROFILE.FACTIONS:
				standing_gain[str(k)] = clampi(int(fg[k]), -200, 200)
	journal.clear()
	for line in data.get("journal", []):
		if typeof(line) == TYPE_STRING and not journal.has(line):
			journal.append(line)
