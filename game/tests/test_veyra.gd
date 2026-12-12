extends SceneTree
const LAND = preload("res://src/veyra_terrain.gd")
const G = preload("res://src/surface.gd")
const PILOT = preload("res://src/field_pilot.gd")
const VIEW = preload("res://src/surface_view.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func walk(g: G, target: Vector2) -> void:
	for tick in 450:
		if g.pos.distance_to(target)<4: return
		g.step(1.0/60, g.pos.direction_to(target))
	check(false, "unreachable waypoint %s at %s" % [target, g.pos])

func _initialize() -> void:
	var g := G.new()
	var view := VIEW.new()
	check(VIEW.GROUND.get_size()==LAND.SIZE, "terrain registration")
	check(PILOT.SHEET.get_size()==PILOT.CELL*Vector2(8,16), "eight directions x two actions")
	for d in 8:
		var pilot := PILOT.new()
		var angle := d*TAU/8
		var axis := Vector2(sin(angle),cos(angle))
		var seen := {}
		pilot.pose(Vector2.ZERO,0,false)
		for i in range(1,9):
			var cell := pilot.pose(axis*7*i,i*0.1,true)
			seen[cell.x] = true
			check(cell.y==d+8, "direction %d" % d)
		check(seen.size()==8, "all walking frames")
		check(pilot.pose(axis*56,1,true).y==d, "blocked movement returns to facing idle")
	for p in [G.START, G.GROVE, G.CRYSTAL, G.PASSAGE, G.RELIC, G.LUMEN, G.LANDER]:
		check(g.traversable(p), "accessible landmark %s" % p)
		var size := Vector2(480,854)
		var cam := LAND.camera(p,size)
		var origin := view.proj(LAND.world(Vector2.ZERO),cam,size)
		check(view.proj(p,cam,size).is_equal_approx(origin+LAND.pixel(p)/LAND.SCALE), "registration")
		check(origin.x<=0.01 and origin.y<=0.01 and (origin+LAND.SIZE/LAND.SCALE).x>=479.99 and (origin+LAND.SIZE/LAND.SCALE).y>=853.99,"no edge gaps")
	check(not g.traversable(LAND.world(Vector2(232,874))), "spring is not walkable")
	g.restore({"x":-380,"y":-240,"observed":true,"carried":1})
	check(g.traversable(g.pos) and g.pos.y==-240 and g.observed and g.carried==1,"old bank save")
	g = G.new()
	walk(g,Vector2(-116,74))
	walk(g,Vector2(-156,-210))
	for tick in 60: g.step(1.0/60,Vector2.ZERO)
	check(g.interact()=="observe", "watch before climbing")
	for p in [Vector2(-147,-282),Vector2(-236,-348),Vector2(-189,-515),Vector2(-177,-621),Vector2(-194,-761),Vector2(-95,-881),Vector2(96,-1055)]:
		walk(g,p)
	check(g.interact()=="survey" and g.hp==5,"safe survey")
	walk(g,Vector2(-43,-1066))
	walk(g,Vector2(-232,-1195))
	check(g.interact()=="lumen","garden pod")
	g = G.new()
	walk(g,Vector2(182,48))
	walk(g,Vector2(294,-76))
	walk(g,Vector2(248,-297))
	check(g.interact()=="sample", "eastern seam")
	g.pos=G.LANDER
	check(g.action()=="return","can board beside the painted landing ramp")
	print("VEYRA: %d failures" % failures)
	quit(int(failures>0))
