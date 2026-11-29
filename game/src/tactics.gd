extends RefCounted
# Reversible test values, not final card designs.
const MAX_ENERGY:=5.0
const COST:Dictionary={"brace":2.0,"advance":1.0,"break":2.0}
const PRESETS:Dictionary={"guard":["brace","advance","break","brace"],"pressure":["break","advance","brace","break"]}
var energy:=3.0
var preset:="guard"
var order:Array[String]=["brace","advance","break","brace"]
var used:=0

func hand(i:int)->String:
	return order[i] if i>=0 and i<2 else ""

func affordable(i:int)->bool:
	return COST.has(hand(i)) and energy>=float(COST.get(hand(i),99))

func spend(i:int)->bool:
	if not affordable(i):return false
	var card:=hand(i)
	energy-=float(COST[card])
	order.remove_at(i)
	order.append(card)
	used+=1
	return true

func recover(dt:float)->void:
	energy=minf(MAX_ENERGY,energy+dt*0.32)

func reward()->void:
	energy=minf(MAX_ENERGY,energy+0.6)

func configure(name:String)->bool:
	if not PRESETS.has(name) or name==preset:return false
	preset=name
	order.assign(PRESETS[name])
	return true

func snapshot()->Dictionary:
	return {"energy":energy,"preset":preset,"order":order.duplicate(),"used":used}

func restore(d:Dictionary)->void:
	energy=clampf(float(d.get("energy",3)),0,MAX_ENERGY)
	preset=str(d.get("preset","guard"))
	if not PRESETS.has(preset):preset="guard"
	order.assign(PRESETS[preset])
	var raw=d.get("order",[])
	if raw is Array and raw.size()==4:
		var a:Array=raw.duplicate()
		var b:Array=order.duplicate()
		a.sort()
		b.sort()
		if a==b:order.assign(raw)
	used=maxi(0,int(d.get("used",0)))
