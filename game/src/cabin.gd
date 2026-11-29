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
	return {"x":pos.x,"y":pos.y,"time":time}

func restore(data:Dictionary)->void:
	var p:=Vector2(float(data.get("x",AIRLOCK.x)),float(data.get("y",AIRLOCK.y)))
	pos=p if walkable(p) else AIRLOCK
	time=maxf(0.0,float(data.get("time",0)))
