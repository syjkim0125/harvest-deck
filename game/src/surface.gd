extends RefCounted
const START := Vector2(0,220)
const LIMIT := Rect2(-390,-650,780,1020)
const GROVE := Vector2(-220,-240)
const CRYSTAL := Vector2(245,-330)
const OBSTACLES := [Vector3(0,-80,72),Vector3(-310,-20,38),Vector3(307,-120,44),Vector3(-75,-420,44)]
var pos := START
var moving := false
var time := 0.0
var grove_seen := false
var crystal_seen := false
var observed := false
var sampled := false
var carried := 0
var creature := GROVE
var trust := 0.0

func step(dt: float, input: Vector2) -> void:
	dt=clampf(dt,0,0.1)
	time+=dt
	var axis:=input.limit_length()
	moving=axis.length()>0.06
	if moving: move(axis*160.0*dt)
	if pos.distance_to(GROVE)<150: grove_seen=true
	if pos.distance_to(CRYSTAL)<155: crystal_seen=true
	var d:=pos.distance_to(creature)
	if d<75 and moving and not observed:
		creature=creature.move_toward(GROVE+(creature-pos).normalized()*38,35*dt)
		trust=maxf(0,trust-dt)
	elif d<95 and not moving:
		trust=minf(1.5,trust+dt)
	else:
		creature=creature.move_toward(GROVE+Vector2(sin(time*0.7)*16,cos(time*0.5)*12),15*dt)

func move(offset: Vector2) -> void:
	var count:=maxi(1,ceili(offset.length()/6.0))
	for i in range(count):
		var next:=(pos+offset/float(count)).clamp(LIMIT.position,LIMIT.end)
		for rock in OBSTACLES:
			var center:=Vector2(rock.x,rock.y)
			var v:=next-center
			if v.length()<rock.z+10:
				if v.length()<0.01: v=Vector2.DOWN
				next=center+v.normalized()*(rock.z+10)
		pos=next

func action() -> String:
	if pos.distance_to(START)<62: return "return"
	if grove_seen and not observed and pos.distance_to(creature)<95 and trust>=0.75: return "observe"
	if crystal_seen and not sampled and pos.distance_to(CRYSTAL)<56: return "sample"
	return ""

func interact() -> String:
	match action():
		"observe":
			observed=true
			return "observe"
		"sample":
			sampled=true
			carried+=1
			return "sample"
		"return": return "return"
	return ""

func snapshot() -> Dictionary:
	return {"x":pos.x,"y":pos.y,"time":time,"grove":grove_seen,"crystal":crystal_seen,"observed":observed,"sampled":sampled,"carried":carried,"cx":creature.x,"cy":creature.y,"trust":trust}

func restore(d: Dictionary) -> void:
	pos=Vector2(float(d.get("x",START.x)),float(d.get("y",START.y))).clamp(LIMIT.position,LIMIT.end)
	time=maxf(0,float(d.get("time",0)))
	grove_seen=bool(d.get("grove",false))
	crystal_seen=bool(d.get("crystal",false))
	observed=bool(d.get("observed",false))
	sampled=bool(d.get("sampled",false))
	carried=clampi(int(d.get("carried",0)),0,1)
	creature=Vector2(float(d.get("cx",GROVE.x)),float(d.get("cy",GROVE.y)))
	trust=clampf(float(d.get("trust",0)),0,1.5)
