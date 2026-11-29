extends SceneTree
const W=preload("res://src/world.gd")
const C=preload("res://src/cabin.gd")
var count:=0
var fails:=0
func check(ok:bool,label:String)->void:
	count+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:fails+=1
func walk(w:W,target:Vector2)->void:
	for i in range(420):
		var d:=target-w.cabin.pos
		if d.length()<5:break
		w.step(1.0/60,d.normalized())
func _initialize()->void:
	var w:=W.new()
	w.velocity=Vector2(120,0)
	check(not w.board_ship(),"no cabin while actively flying")
	w.velocity=Vector2.ZERO
	check(w.board_ship() and not w.ship_docked and w.cabin.action(false)=="helm","safe orbit cabin access")
	check(not w.disembark() and w.launch(),"no orbit airlock exit and explicit helm resume")
	w.position=W.MOON
	check(w.interact("moon"),"land on Veyra")
	w.surface.pos=W.SURFACE.CRYSTAL
	w.surface.carried=1
	check(not w.board_ship(),"no remote boarding")
	w.surface.pos=W.SURFACE.START
	check(w.board_ship() and w.ship_docked and w.cargo==1 and w.surface.carried==0,"board and deposit once")
	check(not w.launch(),"airlock cannot launch")
	check(w.disembark() and w.landed=="moon" and w.cargo==1,"optional return to planet")
	check(w.board_ship() and w.cargo==1,"reboard without duplicate cargo")
	var before:=w.time
	walk(w,Vector2(-100,178))
	walk(w,Vector2(-100,0))
	check(w.cabin.pos.y>=112,"bulkhead blocks direct crossing")
	walk(w,Vector2(0,160))
	walk(w,Vector2(0,15))
	walk(w,C.CARGO)
	check(w.cabin.action(true)=="cargo","cargo accessible via corridor")
	walk(w,C.LIVING)
	check(w.cabin.action(true)=="living","quarters accessible")
	walk(w,Vector2(0,15))
	walk(w,C.HELM)
	check(w.cabin.action(true)=="helm" and w.time>before,"walk to bridge while world advances")
	var saved:Dictionary=JSON.parse_string(JSON.stringify(w.snapshot(),"",true,true))
	var next:=W.new()
	check(next.restore(saved) and next.landed=="ship" and next.ship_docked and next.cabin.pos.is_equal_approx(w.cabin.pos) and next.cargo==1,"save interior and landed status")
	check(next.launch() and next.landed=="" and next.position==W.MOON and next.cargo==1,"launch from bridge to same world")
	var old:=W.new()
	check(old.restore({"version":1,"landed":"moon","cargo":3}) and old.landed=="moon" and old.cargo==3,"old saves compatible")
	print("M3 CABIN: %d checks / %d failures"%[count,fails])
	quit(1 if fails else 0)
