extends RefCounted
## STEP 05 (DEV-024) drawing for the first-voyage distress event inside flight.gd: the stuck hauler, its debris
## field, an edge hint and the help panel. Shapes are code-drawn placeholders, not approved ship art.

const VT = preload("res://src/voyage_locale.gd")
const FV = preload("res://src/first_voyage.gd")
const K = preload("res://src/ui/pixel_kit.gd")

const INK := Color("#0b1420")
const PANEL := Color("#101a26")
const LINE := Color("#3d5a66")
const TEAL := Color("#5fd3c0")
const AMBER := Color("#f0b45a")
const RED := Color("#ff6b5a")
const IVORY := Color("#f2ead8")
const DIM := Color("#7d8b93")
const ROW_H := 54.0
const HEAD_H := 104.0
const STAT_KEYS := ["agility","hull","cargo","sensor"]

var locale := "en"
var font: Font = ThemeDB.fallback_font

func setup(locale_code: String) -> void:
	locale = locale_code
	font = K.body_font()

func t(key: String) -> String:
	return VT.text(locale, key)

func text(ci: CanvasItem, s: String, p: Vector2, sz: int, c: Color) -> void:
	ci.draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)

func center(ci: CanvasItem, s: String, r: Rect2, sz: int, c: Color) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	text(ci, s, Vector2(r.get_center().x - w / 2.0, r.get_center().y + sz * 0.36), sz, c)

## Panel rows for this captain: six ways to help (open or dimmed with the reason), the hidden-class clue when the
## captain can hear it, report-only, and fly on. Each row: {id, ok, label, sub}.
func options(world) -> Array:
	var v: FV = world.voyage
	var rows := []
	for path in FV.PATHS:
		var a: Dictionary = v.availability(world.profile, path)
		var sub := ""
		if a.ok:
			if a.by == "ship":
				sub = t("by_ship") % [t(STAT_KEYS[a.ship]), int(world.profile.stats[a.ship])]
			elif a.by == "gear":
				sub = t("by_gear") % t(a.gear)
			else:
				sub = t("by_skill") % [t(a.skill), a.have]
			sub += " · " + t(path + "_r")
		else:
			sub = t("need_skill") % [t(a.skill), a.need, a.have]
			if a.ship >= 0:
				sub += t("or_ship") % t(STAT_KEYS[a.ship])
			if not str(a.gear).is_empty():
				sub += t("or_gear") % t(a.gear)
		rows.append({"id":path, "ok":a.ok, "label":t(path), "sub":sub})
	if v.can_hear(world.profile):
		rows.append({"id":"hear", "ok":true, "label":t("hear"), "sub":t("hear_r")})
	var waiting: bool = v.relay_left >= 0.0
	rows.append({"id":"relay", "ok":not waiting, "label":t("relay"), "sub":t("relay_wait") if waiting else t("relay_r")})
	rows.append({"id":"leave", "ok":true, "label":t("leave"), "sub":t("leave_r")})
	return rows

func panel_rect(sz: Vector2, count: int) -> Rect2:
	var h := HEAD_H + ROW_H * count + 14.0
	return Rect2(16, maxf(96.0, sz.y - h - 60.0), sz.x - 32, h)

func row_rect(sz: Vector2, count: int, i: int) -> Rect2:
	var p := panel_rect(sz, count)
	return Rect2(p.position.x + 10, p.position.y + HEAD_H + i * ROW_H, p.size.x - 20, ROW_H - 6)

## Row id under a tap, "" for none (the frame itself), "outside" for a tap outside the panel.
func hit(world, sz: Vector2, p: Vector2) -> String:
	var rows := options(world)
	if not panel_rect(sz, rows.size()).has_point(p):
		return "outside"
	for i in range(rows.size()):
		if row_rect(sz, rows.size(), i).has_point(p):
			return str(rows[i].id)
	return ""

func paint_panel(ci: CanvasItem, world, sz: Vector2) -> void:
	var rows := options(world)
	var r := panel_rect(sz, rows.size())
	ci.draw_rect(Rect2(Vector2.ZERO, sz), Color(0, 0, 0, 0.35))
	ci.draw_rect(r.grow(2), INK)
	ci.draw_rect(r, PANEL)
	ci.draw_rect(r, LINE, false, 2.0)
	# Monitor header strip with a blinking distress lamp.
	ci.draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(r.size.x - 4, 30)), Color("#1a2a36"))
	var lamp: bool = fposmod(world.time, 1.0) < 0.6
	ci.draw_rect(Rect2(r.position + Vector2(12, 11), Vector2(10, 10)), RED if lamp else Color("#5a2520"))
	text(ci, t("title"), r.position + Vector2(32, 23), 15, AMBER)
	var body := t("body")
	text(ci, body, r.position + Vector2(14, 58), 13, IVORY)
	var dist := int(world.position.distance_to(world.voyage.hauler))
	text(ci, "%d m" % dist, r.position + Vector2(r.size.x - 62, 23), 12, DIM)
	ci.draw_line(r.position + Vector2(12, HEAD_H - 14), r.position + Vector2(r.size.x - 12, HEAD_H - 14), LINE, 1.0)
	for i in range(rows.size()):
		var row: Dictionary = rows[i]
		var rr := row_rect(sz, rows.size(), i)
		var special: bool = row.id in ["relay", "leave"]
		var fill := Color("#173238") if row.ok and not special else (Color("#1a2530") if row.ok else Color("#121a22"))
		if row.id == "hear":
			fill = Color("#2a2140")
		ci.draw_rect(rr, fill)
		ci.draw_rect(rr, TEAL if row.ok and not special else LINE, false, 1.0)
		var main_c := IVORY if row.ok else DIM
		text(ci, ("▸ " if row.ok else "  ") + str(row.label), rr.position + Vector2(10, 21), 15, main_c)
		var sub_c := (Color("#c9a6ff") if row.id == "hear" else (TEAL if not special else DIM)) if row.ok else Color("#9a7f62")
		text(ci, str(row.sub), rr.position + Vector2(24, 40), 11, sub_c)

## World layer: debris field, the hauler (stuck, limping or towed), a tug while it is being collected.
func paint_world(ci: CanvasItem, flight, world) -> void:
	var v: FV = world.voyage
	if v.state == "quiet":
		return
	var z: float = flight.zoom
	if not v.cleared:
		for i in range(34):
			var a: float = i * 2.39996 + float(world.time) * (0.05 if i % 2 == 0 else -0.04)
			var d := 52.0 + float((i * 37) % 97)
			var p: Vector2 = flight.wp(FV.HAULER_START + Vector2(cos(a), sin(a) * 0.8) * d)
			var s := (3.0 + float(i % 4) * 1.6) * z
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-s, -s * 0.4), p + Vector2(s * 0.2, -s), p + Vector2(s, s * 0.1), p + Vector2(-s * 0.1, s * 0.9)]), Color("#7b8794", 0.85))
		if v.active():
			ci.draw_arc(flight.wp(FV.HAULER_START), FV.FIELD * z, 0, TAU, 72, Color(AMBER, 0.22), 1.2, true)
	var hp: Vector2 = flight.wp(v.hauler)
	var ang: float = 0.6 if v.state in ["signal", "carrying"] else (world.heading if v.state == "towing" else (FV.PORT - v.hauler).angle())
	_hauler(ci, hp, ang, z, v)
	if v.state == "towing":
		ci.draw_line(flight.wp(world.position), hp, Color(TEAL, 0.7), 2.0, true)
	if v.state == "limping" and v.outcome in ["relay", "lapsed"]:
		var tug: Vector2 = hp + Vector2.from_angle(ang) * 34.0 * z
		ci.draw_rect(Rect2(tug - Vector2(7, 5) * z, Vector2(14, 10) * z), Color("#d9c27a"))
		ci.draw_line(tug, hp, Color(AMBER, 0.6), 1.5, true)
	if v.active():
		var pulse := fposmod(world.time * 0.8, 1.0)
		ci.draw_arc(hp, (14.0 + pulse * 40.0) * z, 0, TAU, 48, Color(RED, (1.0 - pulse) * 0.7), 1.6, true)
		if world.position.distance_to(v.hauler) < 300.0:
			var r := Rect2(hp + Vector2(-86, -60 * z), Vector2(172, 20))
			ci.draw_rect(r, Color(INK, 0.9))
			center(ci, t("label"), r, 11, AMBER)

## Off-screen pointer to the call, with the label kept fully inside the screen.
func edge_hint(ci: CanvasItem, flight, world, sz: Vector2) -> void:
	var p: Vector2 = flight.wp(world.voyage.hauler)
	var safe := Rect2(45, 152, sz.x - 90, sz.y - 304)
	if safe.has_point(p):
		return
	var offset := p - sz / 2.0
	if offset.length() < 1.0:
		return
	var ratio := minf((safe.size.x / 2.0) / maxf(absf(offset.x), 0.01), (safe.size.y / 2.0) / maxf(absf(offset.y), 0.01))
	var q := sz / 2.0 + offset * ratio
	var u := offset.normalized()
	ci.draw_colored_polygon(PackedVector2Array([q + u * 9.0, q - u * 5.0 + u.orthogonal() * 5.0, q - u * 5.0 - u.orthogonal() * 5.0]), RED)
	var label := t("hint")
	var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0
	var box := Rect2(q + Vector2(-w / 2.0, 10), Vector2(w, 20))
	box.position.x = clampf(box.position.x, 6.0, sz.x - w - 6.0)
	ci.draw_rect(box, Color(INK, 0.85))
	center(ci, label, box, 12, RED)

func _hauler(ci: CanvasItem, p: Vector2, ang: float, z: float, v) -> void:
	ci.draw_set_transform(p, ang, Vector2.ONE * z * 1.5)
	ci.draw_rect(Rect2(-24, -13, 46, 26), INK)
	ci.draw_rect(Rect2(-22, -11, 34, 22), Color("#9c8a6a"))
	ci.draw_rect(Rect2(12, -8, 10, 16), Color("#c9b994"))
	ci.draw_rect(Rect2(-18, -15, 22, 4), Color("#6f7d8c"))
	ci.draw_rect(Rect2(-18, 11, 22, 4), Color("#6f7d8c"))
	ci.draw_rect(Rect2(15, -4, 5, 8), Color("#5fb3a9"))
	if v.state == "signal" or v.state == "carrying":
		ci.draw_line(Vector2(-10, -11), Vector2(-2, 2), INK, 2.0)
		ci.draw_line(Vector2(-2, 2), Vector2(-8, 11), INK, 2.0)
	elif v.state in ["limping", "towing"]:
		ci.draw_rect(Rect2(-30, -4, 6, 8), Color(TEAL, 0.5))
	ci.draw_set_transform(Vector2.ZERO)

func status_line(world) -> String:
	match world.voyage.state:
		"carrying": return t("hud_carry")
		"towing": return t("hud_tow")
	return ""
