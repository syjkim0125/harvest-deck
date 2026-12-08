extends RefCounted
## D159 drawing for the shared world rules in flight: ice bodies that warm, vent and melt; the charged nebula with
## its metal wrecks, warnings and bolts; soft light at the screen edge where an unseen place glows (a cue, not a
## marker). Code-drawn placeholders, not approved art.

const R = preload("res://src/world_rules.gd")
const ICE_C := Color("#d7f1f7")
const ICE_EDGE := Color("#7fb8c9")
const HOT := Color("#ffb070")
const NEB := Color("#6b6fe0")
const BOLT := Color("#e8ecff")
const METAL := Color("#8a96a3")
const CHARGED := Color("#9fd8ff")

func paint(ci: CanvasItem, flight, world) -> void:
	if world.profile.is_empty():
		return
	var rules = world.rules
	var z: float = flight.zoom
	var t: float = world.time
	# Nebula: layered soft discs with a slow flicker.
	var np: Vector2 = flight.wp(R.NEBULA)
	for i in range(5):
		var rr: float = R.NEBULA_RADIUS * z * (1.15 - i * 0.18)
		ci.draw_circle(np, rr, Color(NEB, 0.07 + 0.02 * sin(t * 1.3 + i)))
	for i in range(6):
		var a: float = i * 1.047 + t * 0.05
		var p: Vector2 = np + Vector2(cos(a), sin(a)) * R.NEBULA_RADIUS * z * 0.6
		ci.draw_circle(p, 50.0 * z, Color(NEB, 0.06))
	# Metal wrecks inside the nebula.
	for i in range(rules.scrap.size()):
		var s: Dictionary = rules.scrap[i]
		if s.taken:
			continue
		var sp: Vector2 = flight.wp(s.pos)
		# Drawn bigger than the ship (size 1) so the "bigger metal draws the bolt" rule reads at a glance.
		var k: float = (24.0 + 16.0 * float(s.size)) * z
		ci.draw_set_transform(sp, 0.4 + i, Vector2.ONE)
		ci.draw_rect(Rect2(-k, -k * 0.5, k * 2.0, k), Color("#2a323b"))
		ci.draw_rect(Rect2(-k + 2, -k * 0.5 + 2, k * 2.0 - 4, k - 4), METAL)
		ci.draw_line(Vector2(-k * 0.6, -k * 0.5), Vector2(-k * 0.2, k * 0.5), Color("#2a323b"), 2.0)
		ci.draw_set_transform(Vector2.ZERO)
		if float(s.charged) > 0.0:
			ci.draw_circle(sp, k * 1.6, Color(CHARGED, 0.18 + 0.12 * sin(t * 12.0)))
			for j in range(3):
				var a2: float = t * 7.0 + j * 2.1
				ci.draw_line(sp, sp + Vector2(cos(a2), sin(a2)) * k * 1.5, Color(CHARGED, 0.8), 1.5, true)
	# Warning: the gathering charge over the current target.
	if rules.warn_left >= 0.0 and not rules.warn_target.is_empty():
		var wp: Vector2 = flight.wp(rules.target_pos(world, rules.warn_target))
		var k2: float = clampf(1.0 - rules.warn_left / R.WARN_SENSOR, 0.0, 1.0)
		ci.draw_arc(wp, (60.0 - 34.0 * k2) * z, 0, TAU, 40, Color(BOLT, 0.35 + 0.5 * k2), 2.0, true)
		ci.draw_circle(wp + Vector2(0, -150) * z, 18.0 * z, Color(BOLT, 0.12 + 0.2 * k2))
	# Bolt.
	if rules.flash > 0.0:
		var fp: Vector2 = flight.wp(rules.flash_at)
		var top: Vector2 = fp + Vector2(-20, -220) * z
		var pts := PackedVector2Array([top])
		for j in range(1, 7):
			var f: float = j / 6.0
			pts.append(top.lerp(fp, f) + Vector2((10.0 if j % 2 == 0 else -12.0) * z, 0) * (0.0 if j == 6 else 1.0))
		ci.draw_polyline(pts, Color(BOLT, rules.flash / 0.35), 3.0, true)
		ci.draw_circle(fp, 26.0 * z, Color(BOLT, 0.4 * rules.flash / 0.35))
	# Ice bodies: colour warms with heat; vented ones trail gas; melted ones leave a crystal.
	for b in rules.ice:
		var bp: Vector2 = flight.wp(b.pos)
		var r: float = float(b.r) * z
		if b.melted:
			if b.crystal:
				var pulse: float = 0.6 + 0.4 * sin(t * 5.0)
				ci.draw_colored_polygon(PackedVector2Array([bp + Vector2(0, -9) * z, bp + Vector2(6, 0) * z, bp + Vector2(0, 9) * z, bp + Vector2(-6, 0) * z]), Color("#bdf4ff", pulse))
			continue
		var c: Color = ICE_C.lerp(HOT, float(b.heat))
		var pts2 := PackedVector2Array()
		for j in range(7):
			var a3: float = j * TAU / 7.0
			pts2.append(bp + Vector2(cos(a3), sin(a3)) * r * (0.82 + 0.18 * sin(j * 2.7)))
		ci.draw_colored_polygon(pts2, c)
		pts2.append(pts2[0])
		ci.draw_polyline(pts2, ICE_EDGE, 1.5, true)
		# Glint: crystals inside show as a sparkle (brighter for strong sensors).
		var glint: float = 0.35 + 0.35 * maxf(0.0, sin(t * 2.0 + float(b.r)))
		ci.draw_circle(bp + Vector2(-r * 0.3, -r * 0.3), 2.5 * z, Color(1, 1, 1, glint))
		if b.vented:
			for j in range(4):
				var a4: float = t * 2.0 + j * 1.6
				ci.draw_circle(bp + Vector2(cos(a4), sin(a4)) * r * (1.2 + 0.2 * j), (5.0 + j) * z, Color(1, 1, 1, 0.12))

## Soft light at the screen edge toward a glowing place that is off screen: a cue to look, no label.
func edge_glow(ci: CanvasItem, flight, sz: Vector2, world_pos: Vector2, c: Color, max_dist: float, world) -> void:
	if world.profile.is_empty() or world.position.distance_to(world_pos) > max_dist:
		return
	var p: Vector2 = flight.wp(world_pos)
	if Rect2(Vector2.ZERO, sz).grow(-20).has_point(p):
		return
	var dir: Vector2 = (p - sz / 2.0).normalized()
	var ratio := minf((sz.x / 2.0) / maxf(absf(dir.x), 0.01), (sz.y / 2.0) / maxf(absf(dir.y), 0.01))
	var q: Vector2 = sz / 2.0 + dir * ratio
	var flick: float = 0.5 + 0.5 * sin(float(world.time) * 1.7)
	for i in range(4):
		ci.draw_circle(q, 70.0 - i * 15.0, Color(c, 0.05 + 0.03 * flick))
