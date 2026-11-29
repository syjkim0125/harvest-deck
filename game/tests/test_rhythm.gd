extends SceneTree
const G=preload("res://src/surface.gd")
const SCENE=preload("res://flight.tscn")
var fails:=0
func check(ok:bool,msg:String)->void:
	print(("PASS " if ok else "FAIL ")+msg)
	if not ok:fails+=1
func tick(g:G,n:int)->void:
	for i in range(n):g.step(1.0/60,Vector2.ZERO)
func fresh()->G:
	var g:=G.new()
	g.pos=G.NEST+Vector2(0,55)
	g.hostile=G.NEST
	return g
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var control:=fresh()
	var g:=fresh()
	control.buffer_enabled=false
	check(control.attack() and g.attack(),"same initial strike")
	check(not g.attack(),"early duplicate cannot queue")
	tick(control,24)
	tick(g,24)
	check(g.attack_left>0 and g.attack_left<=G.ATTACK_BUFFER_WINDOW and g.attack_resolved,"late recovery opportunity")
	check(not control.attack() and g.attack() and g.buffered_attack and not g.attack(),"one late tap retained not spammed")
	tick(control,25)
	tick(g,25)
	check(control.attack_serial==1 and g.attack_serial==2 and g.buffer_consumed==1 and g.enemy_hp==1 and control.enemy_hp==2,"same two taps, queued attack changes actual outcome")
	g=fresh()
	g.attack()
	tick(g,24)
	check(g.attack() and g.buffered_attack and g.evade(Vector2.DOWN) and not g.buffered_attack,"deliberate evade clears queued strike")
	tick(g,60)
	check(g.attack_serial==1,"no unexpected delayed attack")
	g=fresh()
	control=fresh()
	control.separation_enabled=false
	var min_old:=999.0
	var min_new:=999.0
	for i in range(75):
		g.step(1.0/60,Vector2.ZERO)
		control.step(1.0/60,Vector2.ZERO)
		min_old=minf(min_old,control.pos.distance_to(control.hostile))
		min_new=minf(min_new,g.pos.distance_to(g.hostile))
	check(g.hp==4 and control.hp==4 and min_new>=G.CONTACT_GAP-0.1 and min_new>min_old,"same hit but bodies remain separated")
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.paused=false
	scene.world.landed="moon"
	scene.world.surface=fresh()
	g=scene.world.surface
	var p:Vector2=scene.attack_rect().get_center()
	scene.begin(1,p);scene.end(1,p)
	for i in range(24):scene._process(1.0/60)
	scene.begin(1,p);scene.end(1,p)
	check(g.buffered_attack,"actual tap path queues one strike")
	for i in range(25):scene._process(1.0/60)
	check(g.attack_serial==2 and g.buffer_consumed==1,"queued tap executes after recovery")
	scene.free()
	print("CYCLE02 RHYTHM: %d failures"%fails)
	quit(1 if fails else 0)
