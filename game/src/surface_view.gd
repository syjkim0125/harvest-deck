extends RefCounted
const GROUND=preload("res://art/veyra-ground.svg")
const TREE=preload("res://art/veyra-tree.svg")
const ROCK=preload("res://art/veyra-ridge.svg")
const LUMA=preload("res://art/veyra-luma.svg")
const PRISM=preload("res://art/veyra-prism.svg")
const CAPTAIN=preload("res://art/veyra-captain.svg")
const SHIP=preload("res://art/courier.svg")
const MODEL=preload("res://src/surface.gd")
const MINT:=Color("#c0eed4")
const GOLD:=Color("#efd6a6")
const WHITE:=Color("#f3eee1")
func proj(p:Vector2,cam:Vector2,sz:Vector2)->Vector2:
	var v:=p-cam
	return sz*Vector2(0.5,0.53)+Vector2(v.x,v.y*0.73)
func paint(n:Node2D,g:MODEL,sz:Vector2,cargo:int)->void:
	var cam:=g.pos
	var origin:=proj(Vector2(-800,-1270),cam,sz)
	n.draw_rect(Rect2(Vector2.ZERO,sz),Color("#30494b"))
	n.draw_texture_rect(GROUND,Rect2(origin,Vector2(1600,1679)),false)
	var objects:Array[Dictionary]=[]
	for p in [Vector2(-350,260),Vector2(350,200),Vector2(-350,-100),Vector2(330,-270),Vector2(-295,-470),Vector2(70,-520),Vector2(310,-520),Vector2(-100,95),Vector2(160,70),Vector2(-300,-350),Vector2(300,-400)]:
		objects.append({"p":p,"t":TREE,"s":Vector2(128,158)})
	for r in MODEL.OBSTACLES:
		objects.append({"p":Vector2(r.x,r.y),"t":ROCK,"s":Vector2(r.z*2.5,r.z*1.9)})
	objects.append({"p":MODEL.START+Vector2(-105,-20),"t":SHIP,"s":Vector2(150,150)})
	if not g.sampled: objects.append({"p":MODEL.CRYSTAL,"t":PRISM,"s":Vector2(88,94)})
	objects.append({"p":g.creature,"t":LUMA,"s":Vector2(65,65),"luma":true})
	objects.append({"p":g.pos,"t":CAPTAIN,"s":Vector2(76,76),"hero":true})
	objects.sort_custom(func(a:Dictionary,b:Dictionary)->bool:return a["p"].y<b["p"].y)
	for o in objects:
		var p:=proj(o["p"],cam,sz)
		var is_hero:bool=o.get("hero",false)
		var size:Vector2=o["s"]
		if is_hero and g.moving:
			p.y+=sin(g.time*22)*2.5
			size.y+=sin(g.time*22)*2
		if o.get("luma",false):
			p.y+=sin(g.time*4)*2
			size.y+=sin(g.time*4)*2
		var occludes:bool=not is_hero and o["p"].y>g.pos.y and p.distance_to(proj(g.pos,cam,sz))<80 and o["t"]==TREE
		n.draw_texture_rect(o["t"],Rect2(p-Vector2(size.x*0.5,size.y*0.82),size),false,Color(1,1,1,0.37 if occludes else 1.0))
	for i in range(22):
		var p:=proj(Vector2(-360+float((i*151)%720),-590+float((i*97)%840)),cam,sz)
		p+=Vector2(sin(g.time*0.7+i)*8,cos(g.time*0.8+i)*6)
		n.draw_circle(p,1.3+sin(g.time+i)*0.4,Color("#e8e7b8",0.5))
	var grove:=proj(MODEL.GROVE,cam,sz)
	var crystal:=proj(MODEL.CRYSTAL,cam,sz)
	if g.grove_seen and not g.observed and g.pos.distance_to(g.creature)<115:
		n.center_txt("LUMA / move gently",Rect2(grove+Vector2(-90,-85),Vector2(180,22)),13,MINT)
	if g.crystal_seen and not g.sampled:
		n.center_txt("PRISM BLOOM",Rect2(crystal+Vector2(-85,-104),Vector2(170,24)),13,GOLD)
	var ship:=proj(MODEL.START+Vector2(-105,-20),cam,sz)
	if Rect2(60,140,sz.x-120,sz.y-310).has_point(ship):
		n.center_txt("YOUR SHIP",Rect2(ship+Vector2(-65,10),Vector2(130,24)),13,GOLD)
	else:
		var v:=ship-sz*0.5
		var q:=sz*0.5+v*minf((sz.x*0.5-55)/maxf(absf(v.x),0.1),(sz.y*0.5-155)/maxf(absf(v.y),0.1))
		n.center_txt("SHIP",Rect2(q-Vector2(40,12),Vector2(80,24)),12,GOLD)
	n.panel(Rect2(16,18,sz.x-140,66),Color("#132b31",0.94))
	n.txt("V E Y R A   /   01",Vector2(29,40),12,MINT)
	n.txt("MISTWOOD",Vector2(29,66),22,WHITE)
	n.panel(n.sound_rect())
	n.center_txt("M" if n.muted else "♫",n.sound_rect(),19,WHITE)
	n.panel(n.pause_rect())
	n.center_txt("II" if not n.paused else "▶",n.pause_rect(),19,MINT)
	n.panel(Rect2(16,95,sz.x-32,37),Color("#132b31",0.9))
	n.txt("CARGO %02d"%cargo,Vector2(29,119),14,GOLD)
	n.txt("SAMPLE %d"%g.carried,Vector2(sz.x*0.39,119),14,MINT)
	n.txt("LOG %d"%int(g.observed),Vector2(sz.x-88,119),14,WHITE)
	if n.message_time>0:
		n.panel(Rect2(22,142,sz.x-44,37),Color("#193c40",0.92))
		n.center_txt(n.message,Rect2(22,142,sz.x-44,37),13,WHITE)
	var action:=g.action()
	if g.pos.distance_to(MODEL.START)<62 and g.time<12:
		n.center_txt("Drag to explore the two paths",Rect2(0,sz.y-180,sz.x,25),15,WHITE)
	if not action.is_empty():
		n.panel(n.action_rect(),Color("#28585a"))
		n.center_txt({"return":"BOARD SHIP / RETURN","observe":"OBSERVE LUMA","sample":"COLLECT PRISM"}[action],n.action_rect(),16,MINT)
	elif g.time<24:
		n.center_txt("Drag to explore / follow the light",Rect2(0,sz.y-105,sz.x,34),15,WHITE)
	if g.pos.distance_to(g.creature)<100 and not g.observed and g.trust<0.75:
		n.center_txt("Stand still. It is watching you.",Rect2(0,sz.y-73,sz.x,24),13,MINT)
	n.txt("FIRST LIGHT / MISTWOOD",Vector2(25,sz.y-19),11,WHITE)
	n.txt("v0.2",Vector2(sz.x-53,sz.y-19),11,GOLD)
