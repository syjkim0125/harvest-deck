extends RefCounted
# Fresh deterministic local star-system simulation; no retired runtime dependency.
const SURFACE = preload("res://src/surface.gd")
var surface := SURFACE.new()
const CABIN = preload("res://src/cabin.gd")
const START_PROFILE = preload("res://src/start_profile.gd")
const FIRST_VOYAGE = preload("res://src/first_voyage.gd")
## STEP 05 (DEV-024): the first-voyage distress event.
var voyage := FIRST_VOYAGE.new()
## Last event the voyage raised this step, for the flight screen to announce.
var voyage_event := ""
## D159: shared world rules (heat on ice, lightning on metal) and their last event.
const WORLD_RULES = preload("res://src/world_rules.gd")
var rules := WORLD_RULES.new()
var rules_event := ""
var cabin := CABIN.new()
var ship_docked := false
const LIMIT := Rect2(-1450, -1600, 2900, 3200)
const PORT := Vector2(-150, 130)
const LAND_RADIUS := 150.0
const MOON := Vector2(153, -145)
const BEACON := Vector2(193, 267)
const RUIN := Vector2(-680, -830)
const STATIC_POINTS = preload("res://src/static_points.gd")
var discovery_points := STATIC_POINTS.new(256.0)
var _npc_sample_time := -1.0
var _npc_positions: Dictionary = {}
var position := Vector2.ZERO
var velocity := Vector2.ZERO
var heading := -PI / 2.0
var time := 0.0
var discovered: Array[String] = []
var cargo := 0
var credits := 18
var landed := ""
var collected := false
var contacted := false
# STEP 03/04 start profile; empty for voyages saved before DEV-016.
var profile := {}

func _init() -> void:
	discovery_points.add_point("echo",BEACON)
	discovery_points.add_point("ruin",RUIN)

func step(delta: float, steer: Vector2) -> void:
	var dt := clampf(delta, 0.0, 0.1)
	time += dt
	cabin.crew_step(dt,cargo)
	if rules.controls_locked(): steer=Vector2.ZERO
	if landed=="moon":
		surface.step(dt,steer)
	elif landed=="ship":
		cabin.step(dt,steer)
	if landed.is_empty():
		var f := speed_factor() * voyage.speed_factor()
		var desired := steer.limit_length() * 235.0 * f
		velocity = velocity.move_toward(desired, (470.0 if steer.length() > 0.02 else 240.0) * f * dt)
		position += velocity * dt
		position = position.clamp(LIMIT.position, LIMIT.end)
		if velocity.length() > 9.0:
			heading = lerp_angle(heading, velocity.angle(), 1.0 - exp(-dt * 8.0))
		for id in discovery_points.within(position,180.0):
			if not discovered.has(id):
				discovered.append(id)
	var rev := rules.step(self, dt, landed.is_empty() and steer.length() > 0.2)
	if not rev.is_empty():
		rules_event = rev
	var ev := voyage.step(self, dt)
	if not ev.is_empty():
		voyage_event = ev

## Agility 5 (Sparrow, also voyages without a profile) keeps the original 235 top speed.
## Each agility point is 4% (hypothesis): Lantern 3 = 92%, Mule 2 = 88%, Sparrow + thruster 6 = 104%.
func speed_factor() -> float:
	if profile.is_empty():
		return 1.0
	return 0.8 + 0.04 * float(profile.stats[0])

func ship_class() -> String:
	return str(profile.get("ship","sparrow"))

func site(id: String) -> Vector2:
	match id:
		"port": return PORT
		"moon": return MOON
		"echo": return BEACON
		"ruin": return RUIN
		"trader", "courier": return moving_site(id)
		"distress": return voyage.hauler
	return Vector2.ZERO

func moving_site(id: String) -> Vector2:
	# Time-keyed memoization also remains correct when a save restores an earlier time.
	if _npc_sample_time != time:
		_npc_sample_time = time
		_npc_positions.clear()
	if not _npc_positions.has(id):
		if id == "trader":
			_npc_positions[id] = Vector2(105 + cos(time * 0.12 + 1.5) * 190, 5 + sin(time * 0.12 + 1.5) * 130)
		else:
			_npc_positions[id] = Vector2(-540 + sin(time * 0.17) * 230, 290 + cos(time * 0.17) * 140)
	return _npc_positions[id]

func interaction_eligible(id: String) -> bool:
	if not landed.is_empty(): return false
	if id=="distress": return voyage.active()
	if id not in ["port","moon","echo","trader","courier"]: return false
	if id=="echo" and (collected or not discovered.has("echo")): return false
	if id=="trader" and contacted: return false
	return true

func can_interact(id: String) -> bool:
	if id=="distress": return interaction_eligible(id) and voyage.can_open(position)
	return interaction_eligible(id) and position.distance_to(site(id)) <= (LAND_RADIUS if id=="moon" else 100.0)

func nearby() -> String:
	# A moving NPC cannot steal the visible landing action.
	if can_interact("moon"): return "moon"
	var best := 101.0
	var result := ""
	for id in ["port","echo","trader","courier","distress"]:
		if not interaction_eligible(id): continue
		var d := position.distance_to(site(id))
		if d <= 100.0 and d < best:
			best=d
			result=id
	return result

func interact(id: String) -> bool:
	if not can_interact(id): return false
	match id:
		"port", "moon":
			landed = id
			if id=="moon": surface.pos=SURFACE.START
			velocity = Vector2.ZERO
		"echo":
			collected = true
			cargo += 2
		"trader":
			contacted = true
		"courier":
			return true
		_:
			return false
	return true

func can_board()->bool:
	if landed=="moon": return surface.action()=="return"
	return landed.is_empty() and velocity.length()<25.0

func board_ship()->bool:
	if not can_board(): return false
	ship_docked=landed=="moon"
	if ship_docked:
		cargo+=surface.carried
		surface.carried=0
	cabin.pos=CABIN.AIRLOCK if ship_docked else CABIN.HELM
	velocity=Vector2.ZERO
	landed="ship"
	return true

func disembark()->bool:
	if landed!="ship" or not ship_docked or cabin.action(true)!="airlock": return false
	landed="moon"
	surface.pos=SURFACE.START
	ship_docked=false
	return true

func launch() -> bool:
	if landed=="ship":
		if cabin.action(ship_docked)!="helm": return false
		ship_docked=false
	elif landed!="port": return false
	landed=""
	velocity=Vector2.ZERO
	return true

func snapshot() -> Dictionary:
	return {"version":1,"x":position.x,"y":position.y,"vx":velocity.x,"vy":velocity.y,"heading":heading,"time":time,"discovered":discovered,"cargo":cargo,"credits":credits,"landed":landed,"collected":collected,"contacted":contacted,"surface":surface.snapshot(),"cabin":cabin.snapshot(),"ship_docked":ship_docked,"profile":profile,"voyage":voyage.snapshot(),"rules":rules.snapshot()}

func restore(data: Dictionary) -> bool:
	if int(data.get("version", 0)) != 1:
		return false
	position = Vector2(float(data.get("x",0)),float(data.get("y",0))).clamp(LIMIT.position,LIMIT.end)
	velocity = Vector2(float(data.get("vx",0)),float(data.get("vy",0))).limit_length(235*1.04)
	heading = float(data.get("heading", -PI/2.0))
	time = maxf(0.0,float(data.get("time",0)))
	discovered.clear()
	for id in data.get("discovered", []):
		if id in ["echo","ruin"] and not discovered.has(id):
			discovered.append(id)
	cargo = maxi(0,int(data.get("cargo",0)))
	credits = maxi(0,int(data.get("credits",18)))
	landed = str(data.get("landed",""))
	if landed not in ["", "port", "moon", "ship"]:
		landed = ""
	collected = bool(data.get("collected",false))
	contacted = bool(data.get("contacted",false))
	var saved_surface = data.get("surface",{})
	if saved_surface is Dictionary: surface.restore(saved_surface)
	var saved_cabin = data.get("cabin",{})
	if saved_cabin is Dictionary: cabin.restore(saved_cabin)
	cabin.sorted_cargo=clampi(cabin.sorted_cargo,0,cargo)
	ship_docked=landed=="ship" and bool(data.get("ship_docked",false))
	profile = {}
	var saved_profile = data.get("profile",{})
	if START_PROFILE.valid_profile(saved_profile):
		var answers: Array = []
		for a in saved_profile.answers: answers.append(int(a))
		profile = START_PROFILE.make_profile(answers,saved_profile.main,saved_profile.support,saved_profile.origin,saved_profile.ship,saved_profile.gear,str(saved_profile.get("companion","")),str(saved_profile.get("companion_job","")))
	voyage = FIRST_VOYAGE.new()
	var saved_voyage = data.get("voyage",{})
	if saved_voyage is Dictionary and not profile.is_empty(): voyage.restore(saved_voyage)
	voyage_event = ""
	rules = WORLD_RULES.new()
	var saved_rules = data.get("rules",{})
	if saved_rules is Dictionary and not profile.is_empty(): rules.restore(saved_rules)
	rules_event = ""
	return true
