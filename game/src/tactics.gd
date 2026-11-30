extends RefCounted
# Reversible test values, not final card designs.
const MAX_ENERGY:=5.0
const COST:Dictionary={"brace":2.0,"advance":1.0,"break":2.0}
const PRESETS:Dictionary={"guard":["brace","advance","break","brace"],"pressure":["break","advance","brace","break"]}
var energy:=3.0
var preset:="guard"
var composition:Array[String]=["brace","advance","break","brace"]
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

func reward(amount:float=0.6)->void:
	energy=minf(MAX_ENERGY,energy+maxf(0,amount))

func valid_composition(cards:Array)->bool:
	if cards.size()!=4:return false
	for card in cards:
		if not card is String or not COST.has(card) or cards.count(card)>2:return false
	return true

func configure_custom(cards:Array)->bool:
	if not valid_composition(cards) or cards==composition:return false
	composition.assign(cards)
	order.assign(cards)
	preset="custom"
	for key in PRESETS:
		if cards==PRESETS[key]:preset=key
	return true

func configure(name:String)->bool:
	if not PRESETS.has(name) or name==preset:return false
	preset=name
	composition.assign(PRESETS[name])
	order.assign(composition)
	return true

func snapshot()->Dictionary:
	return {"energy":energy,"preset":preset,"composition":composition.duplicate(),"order":order.duplicate(),"used":used}

func restore(d:Dictionary)->void:
	energy=clampf(float(d.get("energy",3)),0,MAX_ENERGY)
	preset=str(d.get("preset","guard"))
	var custom=d.get("composition",[])
	if preset=="custom" and custom is Array and valid_composition(custom):
		composition.assign(custom)
	else:
		if not PRESETS.has(preset):preset="guard"
		composition.assign(PRESETS[preset])
	order.assign(composition)
	var raw=d.get("order",[])
	if raw is Array and raw.size()==4:
		var a:Array=raw.duplicate()
		var b:Array=order.duplicate()
		a.sort()
		b.sort()
		if a==b:order.assign(raw)
	used=maxi(0,int(d.get("used",0)))
