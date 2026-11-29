extends SceneTree
const WORLD=preload("res://src/world.gd")
const G=preload("res://src/surface.gd")
var fails:=0
var checks:=0
func check(ok:bool,label:String)->void:
	checks+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: fails+=1
func _initialize()->void:
	var w:=WORLD.new()
	w.position=WORLD.MOON
	check(w.interact("moon") and w.surface.pos==G.START,"optional landing opens surface")
	var g:=w.surface
	var before:=w.time
	for i in range(60):w.step(1.0/60,Vector2.UP)
	check(g.pos.y<G.START.y-120 and w.time>before,"ground movement and continuous world")
	g.pos=Vector2(0,60)
	g.move(Vector2(0,-200))
	check(g.pos.distance_to(Vector2(0,-80))>=81.9,"ridge blocks tunneling")
	g.pos=Vector2(-220,-190)
	g.creature=G.GROVE
	for i in range(60):w.step(1.0/60,Vector2.ZERO)
	check(g.action()=="observe" and not g.observed,"stillness earns creature trust")
	check(g.interact()=="observe" and g.observed,"explicit nonviolent observation")
	g.pos=G.CRYSTAL
	w.step(0.02,Vector2.ZERO)
	check(g.interact()=="sample" and g.carried==1 and w.cargo==0,"sample carried, not yet ship cargo")
	check(g.interact()=="" and g.carried==1,"no duplicate harvest")
	check(not w.board_ship() and not w.launch(),"no remote departure")
	var saved:Dictionary=JSON.parse_string(JSON.stringify(w.snapshot(),"",true,true))
	var next:=WORLD.new()
	check(next.restore(saved) and next.landed=="moon" and next.surface.pos.is_equal_approx(g.pos) and next.surface.observed and next.surface.carried==1,"resume exact surface and discoveries")
	next.surface.pos=G.START
	check(next.board_ship() and next.cargo==1 and next.surface.carried==0,"physical return deposits cargo")
	next.cabin.pos=WORLD.CABIN.HELM
	check(next.launch(),"bridge launch")
	check(next.interact("moon") and next.surface.sampled and next.surface.observed,"revisit retains ecology and discovery")
	check(next.board_ship() and next.cargo==1,"no duplicate cargo on second boarding")
	print("M2 SURFACE: %d checks / %d failures"%[checks,fails])
	quit(1 if fails else 0)
