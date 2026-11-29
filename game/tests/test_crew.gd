extends SceneTree
const W=preload("res://src/world.gd")
const C=preload("res://src/cabin.gd")
var fails:=0
var count:=0
func check(ok:bool,label:String)->void:
	count+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: fails+=1
func _initialize()->void:
	var w:=W.new()
	w.cargo=2
	var g:=w.cabin
	var before:=g.crew_pos
	var legal:=true
	for i in range(1200):
		w.step(1.0/60,Vector2.ZERO)
		legal=legal and g.walkable(g.crew_pos)
	check(legal and g.crew_pos!=before,"crew navigates legal cabin geometry while captain flies")
	check(g.sorted_cargo==2 and w.cargo==2,"sorts actual cargo without creating or consuming it")
	check(g.service_checks>0 and g.work_experience>=3,"real work and experience")
	check(not g.request_crew_task("cargo",w.cargo),"cannot order nonexistent cargo")
	check(g.request_crew_task("rest",w.cargo),"queues explicit order")
	var found:=false
	for i in range(1000):
		w.step(1.0/60,Vector2.ZERO)
		if g.crew_task=="rest" and g.crew_stage=="work": found=true;break
	check(found and g.crew_pos.distance_to(C.CREW_HOME)<5,"rest order completes at quarters")
	var clock:=g.crew_clock
	var snapshot:Dictionary=JSON.parse_string(JSON.stringify(w.snapshot(),"",true,true))
	var other:=W.new()
	check(other.restore(snapshot) and is_equal_approx(other.cabin.crew_clock,clock) and other.cabin.crew_pos.is_equal_approx(g.crew_pos) and other.cabin.work_experience==g.work_experience and other.cabin.sorted_cargo==2,"persistent crew position and work")
	check(other.cabin.crew_order==g.crew_order and other.cabin.crew_stage==g.crew_stage,"persistent task state without offline advance")
	check(other.board_ship(),"enter cabin during autonomous work")
	other.cabin.pos=C.HELM
	check(other.launch(),"crew cannot block bridge action")
	var old:=W.new()
	check(old.restore({"version":1,"cargo":1}) and old.cabin.sorted_cargo==0 and old.cabin.crew_pos==C.CREW_HOME,"legacy save initializes provisional crew")
	print("M3 CREW: %d checks / %d failures"%[count,fails])
	quit(1 if fails else 0)
