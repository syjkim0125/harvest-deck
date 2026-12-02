extends SceneTree
const MODEL = preload("res://src/world.gd")
var fails := 0
var checks := 0
func check(ok: bool,label: String) -> void:
	checks+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: fails+=1
func _initialize() -> void:
	var points = preload("res://src/static_points.gd").new(128.0)
	points.add_point("first",Vector2(-128,-128))
	points.add_point("second",Vector2(-127,-128))
	points.add_point("boundary",Vector2(-118,-128))
	for i in range(10000):
		points.add_point("far-%d"%i,Vector2(1000+(i%100)*256,1000+floori(float(i)/100.0)*256))
	var hits: Array[String] = points.within(Vector2(-128,-128),10.0)
	check(hits==["first","second"],"indexed negative cells, strict radius, stable registration order")
	check(points.last_candidates < 20,"10k static points: local query checks fewer than 20 candidates")
	var rng := RandomNumberGenerator.new()
	rng.seed=107
	for i in range(20):
		var center := Vector2(rng.randf_range(-500,27000),rng.randf_range(-500,27000))
		var radius := rng.randf_range(50,600)
		var expected: Array[String] = []
		for n in range(points.ids.size()):
			if center.distance_to(points.points[n]) < radius: expected.append(points.ids[n])
		check(points.within(center,radius)==expected,"indexed query matches brute force %d"%i)
	check(points.within(Vector2.ZERO,0.0).is_empty(),"zero radius is empty")
	var w = MODEL.new()
	for tick in [0.0,1.5,20.0,1.5]:
		w.time=tick
		var trader := Vector2(105+cos(tick*0.12+1.5)*190,5+sin(tick*0.12+1.5)*130)
		var courier := Vector2(-540+sin(tick*0.17)*230,290+cos(tick*0.17)*140)
		check(w.site("trader").is_equal_approx(trader) and w.site("courier").is_equal_approx(courier) and w.site("trader")==w.site("trader"),"memoized orbit matches analytic path at "+str(tick))
	w.time=0.0
	var npc: Vector2=w.site("trader")
	for i in range(120): w.step(1.0/60,Vector2.RIGHT)
	check(w.position.x>200,"direct continuous travel")
	check(w.site("trader")!=npc,"NPC moves independent of player")
	var v: float=w.velocity.length()
	w.step(1.0/60,Vector2.ZERO)
	check(w.velocity.length()>0 and w.velocity.length()<v,"release coasts then decelerates")
	for i in range(120): w.step(1.0/60,Vector2.ZERO)
	check(w.velocity.length()<0.1,"ship stops")
	w.position=MODEL.MOON+Vector2(145,0)
	check(w.can_interact("moon") and w.nearby()=="moon","landing at visible approach perimeter")
	w.position=MODEL.MOON+Vector2(155,0)
	check(not w.interact("moon"),"no remote landing beyond approach perimeter")
	w.position=MODEL.MOON
	w.step(0.02,Vector2.ZERO)
	check(w.landed.is_empty(),"proximity does not force landing")
	check(w.interact("moon"),"deliberate landing")
	var t: float=w.time
	var p: Vector2=w.position
	w.step(0.1,Vector2.RIGHT)
	check(w.position==p and w.time>t,"same world advances during arrival")
	check(w.board_ship() and w.landed=="ship","physical boarding")
	w.cabin.pos=MODEL.CABIN.HELM
	check(w.launch() and w.position==p,"return to identical world")
	w.position=MODEL.BEACON
	w.step(0.01,Vector2.ZERO)
	check(w.discovered.has("echo"),"proximity reveals hidden signal")
	check(w.interact("echo") and w.cargo==2,"intentional salvage")
	check(not w.interact("echo") and w.cargo==2,"no duplicate salvage")
	var local = MODEL.new()
	local.position=MODEL.PORT+Vector2(-100,0)
	check(local.can_interact("port") and local.nearby()=="port","inclusive interaction boundary")
	local.position=MODEL.PORT+Vector2(-100.01,0)
	check(not local.can_interact("port") and local.nearby()!="port","outside interaction boundary")
	var saved: Dictionary=JSON.parse_string(JSON.stringify(w.snapshot(),"",true,true))
	var next=MODEL.new()
	check(next.restore(saved) and next.position.is_equal_approx(w.position) and is_equal_approx(next.time,w.time) and next.collected and next.discovered==w.discovered,"save restores same world without elapsed wall time")
	print("M1 WORLD: %d checks / %d failures"%[checks,fails])
	quit(1 if fails else 0)
