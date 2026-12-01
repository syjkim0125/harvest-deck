extends RefCounted
## Read-only legacy voyage inspection. Never creates, migrates or repairs saves.
const SAVE := "user://first_light_v1.json"
const MAX_BYTES := 1048576
enum State { MISSING, VALID, DAMAGED, INCOMPATIBLE }

static func number(value: Variant) -> bool:
	if not (value is float or value is int):
		return false
	return is_finite(float(value)) and absf(float(value)) < 1e12

static func typed_fields(data: Dictionary, numeric: Array, flags: Array, strings: Array) -> bool:
	for key in numeric:
		if data.has(key) and not number(data[key]): return false
	for key in flags:
		if data.has(key) and not data[key] is bool: return false
	for key in strings:
		if data.has(key) and not data[key] is String: return false
	return true

static func classify(data: Variant) -> State:
	if not data is Dictionary or not data.has("version") or not number(data["version"]):
		return State.DAMAGED
	if data["version"] != 1:
		return State.INCOMPATIBLE
	for key in ["x", "y", "vx", "vy", "heading", "time", "cargo", "credits", "landed", "discovered"]:
		if not data.has(key): return State.DAMAGED
	if not typed_fields(data, ["x","y","vx","vy","heading","time","cargo","credits"], ["collected","contacted","ship_docked"], ["landed"]):
		return State.DAMAGED
	if data["landed"] not in ["","moon","port","ship"] or not data["discovered"] is Array:
		return State.DAMAGED
	for item in data["discovered"]:
		if not item is String: return State.DAMAGED
	for key in ["surface","cabin"]:
		if data.has(key) and not data[key] is Dictionary: return State.DAMAGED
	var surface: Dictionary = data.get("surface", {})
	var cabin: Dictionary = data.get("cabin", {})
	if not typed_fields(surface, ["x","y","time","carried","cx","cy","trust","enemy_hp","hp","ex","ey"], ["grove","crystal","observed","sampled","hollow_seen","relic_seen","lumen_seen","lumen_taken"], []):
		return State.DAMAGED
	if not typed_fields(cabin, ["x","y","time","crew_x","crew_y","crew_left","sorted","checks","xp","crew_clock"], [], ["crew_task","crew_stage","crew_order"]):
		return State.DAMAGED
	if surface.has("tactics"):
		if not surface["tactics"] is Dictionary: return State.DAMAGED
		var tactics: Dictionary = surface["tactics"]
		if not typed_fields(tactics, ["energy","used"], [], ["preset"]): return State.DAMAGED
		for key in ["composition","order"]:
			if not tactics.has(key): continue
			if not tactics[key] is Array: return State.DAMAGED
			for item in tactics[key]:
				if not item is String: return State.DAMAGED
	return State.VALID

static func inspect(path: String = SAVE) -> Dictionary:
	if not FileAccess.file_exists(path): return {"state":State.MISSING}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {"state":State.DAMAGED}
	var raw := file.get_as_text()
	var parser := JSON.new()
	if parser.parse(raw) != OK:
		return {"state":State.DAMAGED}
	var state := classify(parser.data)
	if state != State.VALID: return {"state":state}
	return {"state":state, "data":parser.data, "fingerprint":raw.sha256_text()}
