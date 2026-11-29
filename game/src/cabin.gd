extends RefCounted
# Prototype layout in the same logical ground units as the surface.
const AIRLOCK := Vector2(0,202)
const HELM := Vector2(0,-192)
const CARGO := Vector2(-95,15)
const LIVING := Vector2(95,15)
const LIMIT := Rect2(-149,-243,298,493)
const WALLS := [Rect2(-149,-86,105,12),Rect2(44,-86,105,12),Rect2(-149,91,105,12),Rect2(44,91,105,12)]
const FURNITURE := [Rect2(-100,-235,200,31),Rect2(-142,-49,43,45),Rect2(-142,36,43,42),Rect2(99,-49,43,45),Rect2(99,36,43,42)]
var pos := AIRLOCK
var time := 0.0
var moving := false
# Reversible crew simulation study. One persistent individual, not a recruitment result.
const CREW_HOME := Vector2(65,15)
const WORK_CARGO := Vector2(-66,15)
const WORK_BRIDGE := Vector2(55,-145)
var crew_pos := CREW_HOME
var crew_task := "rest"
var crew_stage := "work"
var crew_left := 2.5
var crew_order := "auto"
var crew_moving := false
var sorted_cargo := 0
var service_checks := 0
var work_experience := 0
var crew_clock := 0.0

func crew_goal()->Vector2:
	match crew_task:
		"cargo": return WORK_CARGO
		"systems": return WORK_BRIDGE
		_: return CREW_HOME

func next_crew_task(cargo:int)->void:
	if crew_order!="auto":
		crew_task=crew_order
		crew_order="auto"
	elif sorted_cargo<cargo: crew_task="cargo"
	elif crew_task=="systems": crew_task="rest"
	else: crew_task="systems"
	crew_stage="walk"
	crew_left=0

func request_crew_task(task:String,cargo:int)->bool:
	if task not in ["cargo","systems","rest"]: return false
	if task=="cargo" and sorted_cargo>=cargo: return false
	# One queued request, accepted at the next safe work boundary.
	crew_order=task
	return true

func crew_step(dt:float,cargo:int)->void:
	dt=clampf(dt,0.0,0.1)
	crew_clock+=dt
	crew_moving=false
	sorted_cargo=clampi(sorted_cargo,0,cargo)
	if crew_stage=="walk":
		var goal:=crew_goal()
		var waypoint:=goal
		# Route through the centre doorway before crossing any bulkhead.
		if crew_pos.y>-66 and goal.y<-96:
			if absf(crew_pos.x)>12: waypoint=Vector2(0,crew_pos.y)
			else: waypoint=Vector2(0,-116)
		elif crew_pos.y<-96 and goal.y>-66:
			if absf(crew_pos.x)>12: waypoint=Vector2(0,crew_pos.y)
			else: waypoint=Vector2(0,-46)
		elif crew_pos.y>=-96 and crew_pos.y<=-66: waypoint=Vector2(0,-116 if goal.y<-96 else -46)
		var next:=crew_pos.move_toward(waypoint,82.0*dt)
		if walkable(next):
			crew_moving=next.distance_to(crew_pos)>0.01
			crew_pos=next
		if crew_pos.distance_to(goal)<4:
			crew_stage="work"
			crew_left=3.0 if crew_task=="rest" else 2.0
	else:
		crew_left=maxf(0.0,crew_left-dt)
		if crew_left<=0:
			if crew_task=="cargo" and sorted_cargo<cargo:
				sorted_cargo+=1
				work_experience+=1
			elif crew_task=="systems":
				service_checks+=1
				work_experience+=1
			next_crew_task(cargo)

func crew_status()->String:
	var label:Dictionary={"cargo":"Sorting cargo","systems":"Checking systems","rest":"Resting"}
	return ("Walking / " if crew_stage=="walk" else "")+str(label.get(crew_task,"Resting"))


func walkable(p:Vector2)->bool:
	if not LIMIT.has_point(p): return false
	for r in WALLS:
		if r.grow(10).has_point(p): return false
	for r in FURNITURE:
		if r.grow(8).has_point(p): return false
	return true

func step(dt:float, axis:Vector2)->void:
	dt=clampf(dt,0,0.1)
	time+=dt
	var offset:=axis.limit_length()*140.0*dt
	moving=false
	var count:=maxi(1,ceili(offset.length()/4.0))
	for i in range(count):
		var next:=pos+offset/float(count)
		if walkable(next):
			moving=moving or next.distance_to(pos)>0.01
			pos=next
		else:
			var x:=Vector2(next.x,pos.y)
			var y:=Vector2(pos.x,next.y)
			if walkable(x):
				moving=moving or x.distance_to(pos)>0.01
				pos=x
			elif walkable(y):
				moving=moving or y.distance_to(pos)>0.01
				pos=y

func action(docked:bool)->String:
	if pos.distance_to(HELM)<52: return "helm"
	if pos.distance_to(CARGO)<48: return "cargo"
	if pos.distance_to(LIVING)<48: return "living"
	if docked and pos.distance_to(AIRLOCK)<48: return "airlock"
	return ""

func snapshot()->Dictionary:
	return {"x":pos.x,"y":pos.y,"time":time,"crew_x":crew_pos.x,"crew_y":crew_pos.y,"crew_task":crew_task,"crew_stage":crew_stage,"crew_left":crew_left,"crew_order":crew_order,"sorted":sorted_cargo,"checks":service_checks,"xp":work_experience,"crew_clock":crew_clock}

func restore(data:Dictionary)->void:
	var p:=Vector2(float(data.get("x",AIRLOCK.x)),float(data.get("y",AIRLOCK.y)))
	pos=p if walkable(p) else AIRLOCK
	time=maxf(0.0,float(data.get("time",0)))

	var cp:=Vector2(float(data.get("crew_x",CREW_HOME.x)),float(data.get("crew_y",CREW_HOME.y)))
	crew_pos=cp if walkable(cp) else CREW_HOME
	crew_task=str(data.get("crew_task","rest"))
	if crew_task not in ["cargo","systems","rest"]: crew_task="rest"
	crew_stage=str(data.get("crew_stage","work"))
	if crew_stage not in ["walk","work"]: crew_stage="walk"
	crew_left=clampf(float(data.get("crew_left",2.5)),0,3)
	crew_order=str(data.get("crew_order","auto"))
	if crew_order not in ["auto","cargo","systems","rest"]: crew_order="auto"
	sorted_cargo=maxi(0,int(data.get("sorted",0)))
	service_checks=maxi(0,int(data.get("checks",0)))
	work_experience=maxi(0,int(data.get("xp",0)))
	crew_clock=maxf(0,float(data.get("crew_clock",0)))
	if crew_stage=="work" and crew_pos.distance_to(crew_goal())>5: crew_stage="walk"
