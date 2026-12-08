extends RefCounted
## D159 (approved 2026-12-08): shared world properties that every object obeys, taught by the starting system
## itself instead of a tutorial. First two rules, placed in Kestrel Reach (STEP 05):
##   heat   — engine exhaust warms ICE; warm ice vents gas (pushes things away), melted ice leaves a crystal.
##   charge — inside the charged nebula, lightning strikes the LARGEST METAL object near the ship. Staying beside
##            a bigger metal wreck (or a towed hauler) keeps the ship safe; struck wrecks glow and can be scooped.
## Pure model; world.gd steps and saves it, rules_view.gd draws it. Positions, names and numbers are hypotheses.

const ICE_FIELD := Vector2(-380, 560)
const NEBULA := Vector2(620, -520)
const NEBULA_RADIUS := 260.0
## Ice bodies: offset from ICE_FIELD and radius.
const ICE := [[Vector2(-40, -30), 22.0], [Vector2(45, -10), 17.0], [Vector2(5, 50), 26.0], [Vector2(-70, 40), 15.0], [Vector2(80, 55), 19.0]]
## Metal wrecks inside the nebula: offset from NEBULA and size (ship = 1, towed hauler = 2).
const SCRAP := [[Vector2(-120, 60), 2], [Vector2(70, -90), 2], [Vector2(110, 120), 3]]

const EXHAUST_BACK := 40.0     # exhaust point behind the ship
const EXHAUST_REACH := 70.0    # ice within this distance of the exhaust is heated
const HEAT_RATE := 0.8         # per second of thrust on the ice (about 1.25 s to melt)
const HEAT_DECAY := 0.15
const VENT_AT := 0.5
const VENT_PUSH := 150.0
const PICKUP := 40.0
const STRIKE_EVERY := 4.0
const STRIKE_NEAR := 220.0     # lightning only falls on metal this close to the ship
const WARN := 1.0              # telegraph before a strike
const WARN_SENSOR := 1.6       # sensor 5+ ships see it coming earlier
const STUN := 0.7
const CHARGED_FOR := 14.0

var ice: Array = []        # [{pos, r, heat, vented, melted, crystal}]
var scrap: Array = []      # [{pos, size, charged, taken}]
var strike_clock := 0.0
var warn_left := -1.0
var warn_target := ""      # "ship", "hauler" or "scrap:<i>" when the warning began
var warn_pos := Vector2.ZERO
const DODGE := 50.0          # a ship this far from the warned spot when the bolt falls is missed
var flash := 0.0           # last strike, for drawing
var flash_at := Vector2.ZERO
var stun_left := 0.0
var ship_hits := 0
var hint_given := false
var notes: Array[String] = []

func _init() -> void:
	reset()

func reset() -> void:
	ice.clear()
	for e in ICE:
		ice.append({"pos":ICE_FIELD + e[0], "r":float(e[1]), "heat":0.0, "vented":false, "melted":false, "crystal":false})
	scrap.clear()
	for e in SCRAP:
		scrap.append({"pos":NEBULA + e[0], "size":int(e[1]), "charged":0.0, "taken":false})
	strike_clock = 0.0
	warn_left = -1.0
	warn_target = ""
	stun_left = 0.0

func in_nebula(pos: Vector2) -> bool:
	return pos.distance_to(NEBULA) < NEBULA_RADIUS

func sensor(profile: Dictionary) -> int:
	var stats = profile.get("stats", [])
	return int(stats[3]) if stats is Array and stats.size() == 4 else 3

func hull(profile: Dictionary) -> int:
	var stats = profile.get("stats", [])
	return int(stats[1]) if stats is Array and stats.size() == 4 else 2

## Sensors fog up inside the nebula unless the ship's sensor is 5 or more.
func sensors_fogged(world) -> bool:
	return in_nebula(world.position) and sensor(world.profile) < 5

func controls_locked() -> bool:
	return stun_left > 0.0

## Metal objects the lightning may choose: {id, pos, size}. The ship is size 1, a towed hauler size 2.
func metal(world) -> Array:
	var out := [{"id":"ship", "pos":world.position, "size":1}]
	if world.voyage.state == "towing":
		out.append({"id":"hauler", "pos":world.voyage.hauler, "size":2})
	for i in range(scrap.size()):
		if not scrap[i].taken:
			out.append({"id":"scrap:%d" % i, "pos":scrap[i].pos, "size":int(scrap[i].size)})
	return out

## The strike target: the largest metal inside the nebula and near the ship; the ship wins only a tie it is part of
## by being alone. Returns "" when the ship is outside the nebula.
func pick_target(world) -> String:
	if not in_nebula(world.position):
		return ""
	var best := ""
	var best_size := 0
	for m in metal(world):
		if not in_nebula(m.pos) or m.pos.distance_to(world.position) > STRIKE_NEAR:
			continue
		if int(m.size) > best_size:
			best_size = int(m.size)
			best = str(m.id)
	return best

func target_pos(world, id: String) -> Vector2:
	if id == "ship": return world.position
	if id == "hauler": return world.voyage.hauler
	if id.begins_with("scrap:"): return scrap[int(id.trim_prefix("scrap:"))].pos
	return Vector2.ZERO

func _note(n: String) -> void:
	if not notes.has(n):
		notes.append(n)

## Advances the rules. thrusting = the player is applying thrust this step. Returns an event id or "".
func step(world, dt: float, thrusting: bool) -> String:
	var event := ""
	stun_left = maxf(0.0, stun_left - dt)
	flash = maxf(0.0, flash - dt)
	if world.profile.is_empty() or not world.landed.is_empty():
		return ""
	# Heat: exhaust behind the ship warms ice; warm ice vents, melted ice leaves a crystal.
	var exhaust: Vector2 = world.position - Vector2.from_angle(world.heading) * EXHAUST_BACK
	for b in ice:
		if b.melted:
			if b.crystal and world.position.distance_to(b.pos) < PICKUP:
				b.crystal = false
				world.cargo += 1
				_note("ice_crystal")
				event = "crystal"
			continue
		var heated: bool = thrusting and exhaust.distance_to(b.pos) < EXHAUST_REACH + float(b.r)
		b.heat = clampf(float(b.heat) + (HEAT_RATE if heated else -HEAT_DECAY) * dt, 0.0, 1.0)
		if not b.vented and b.heat >= VENT_AT:
			b.vented = true
			var away: Vector2 = (world.position - b.pos).normalized()
			if world.position.distance_to(b.pos) < 160.0:
				world.velocity += (away if away != Vector2.ZERO else Vector2.UP) * VENT_PUSH
			_note("heat_melts_ice")
			event = "vent"
		if b.heat >= 1.0:
			b.melted = true
			b.crystal = true
			event = "melted"
		# Solid ice: the ship slides off it.
		var d: float = world.position.distance_to(b.pos)
		var min_d: float = float(b.r) + 16.0
		if not b.melted and d < min_d:
			var n: Vector2 = (world.position - b.pos).normalized() if d > 0.01 else Vector2.UP
			world.position = b.pos + n * min_d
			world.velocity = world.velocity.slide(n) * 0.6
	# Charge: lightning in the nebula falls on the largest nearby metal.
	for s in scrap:
		s.charged = maxf(0.0, float(s.charged) - dt)
		if s.charged > 0.0 and not s.taken and world.position.distance_to(s.pos) < PICKUP:
			s.taken = true
			world.cargo += 1
			_note("charged_metal")
			event = "charged_cell"
	if in_nebula(world.position):
		if warn_left >= 0.0:
			warn_left -= dt
			if warn_left < 0.0:
				event = _strike(world)
		else:
			strike_clock += dt
			var warn_time := WARN_SENSOR if sensor(world.profile) >= 5 else WARN
			if strike_clock >= STRIKE_EVERY - warn_time:
				warn_target = pick_target(world)
				warn_pos = target_pos(world, warn_target)
				warn_left = warn_time
				strike_clock = 0.0
				if event.is_empty():
					event = "warn"
	else:
		strike_clock = 0.0
		warn_left = -1.0
		warn_target = ""
	return event

func _strike(world) -> String:
	# The bolt re-checks the metal around the ship: moving beside a bigger wreck during the warning still works.
	var id := pick_target(world) if not warn_target.is_empty() else ""
	warn_target = ""
	warn_left = -1.0
	if id.is_empty():
		return ""
	flash = 0.35
	flash_at = target_pos(world, id)
	if id == "ship" and world.position.distance_to(warn_pos) > DODGE:
		flash_at = warn_pos
		return "dodged"
	if id == "ship":
		ship_hits += 1
		world.velocity *= -0.3
		# A heavy hull (5+) shrugs off the jolt; others lose control for a moment.
		if hull(world.profile) < 5:
			stun_left = STUN
		if ship_hits >= 2 and not hint_given:
			hint_given = true
			return "hit_hint"
		return "hit"
	_note("lightning_seeks_metal")
	if id.begins_with("scrap:"):
		scrap[int(id.trim_prefix("scrap:"))].charged = CHARGED_FOR
		return "scrap_struck"
	return "hauler_struck"

func snapshot() -> Dictionary:
	var ice_state := []
	for b in ice:
		ice_state.append([snappedf(float(b.heat), 0.001), b.vented, b.melted, b.crystal])
	var scrap_state := []
	for s in scrap:
		scrap_state.append([snappedf(float(s.charged), 0.01), s.taken])
	return {"ice":ice_state, "scrap":scrap_state, "hits":ship_hits, "hint":hint_given, "notes":notes.duplicate()}

func restore(data: Dictionary) -> void:
	reset()
	var ice_state = data.get("ice", [])
	if ice_state is Array and ice_state.size() == ice.size():
		for i in range(ice.size()):
			var e = ice_state[i]
			if e is Array and e.size() == 4:
				ice[i].heat = clampf(float(e[0]), 0.0, 1.0)
				ice[i].vented = bool(e[1])
				ice[i].melted = bool(e[2])
				ice[i].crystal = bool(e[3]) and ice[i].melted
	var scrap_state = data.get("scrap", [])
	if scrap_state is Array and scrap_state.size() == scrap.size():
		for i in range(scrap.size()):
			var e = scrap_state[i]
			if e is Array and e.size() == 2:
				scrap[i].charged = clampf(float(e[0]), 0.0, CHARGED_FOR)
				scrap[i].taken = bool(e[1])
	ship_hits = maxi(0, int(data.get("hits", 0)))
	hint_given = bool(data.get("hint", false))
	notes.clear()
	for n in data.get("notes", []):
		if n in ["heat_melts_ice", "ice_crystal", "lightning_seeks_metal", "charged_metal"] and not notes.has(n):
			notes.append(n)
