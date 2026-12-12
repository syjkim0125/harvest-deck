extends RefCounted
const MODEL=preload("res://src/cabin.gd")
const WORLD=preload("res://src/world.gd")
const DECK=preload("res://art/courier-deck.svg")
const CONSOLE=preload("res://art/courier-console.svg")
const CRATE=preload("res://art/courier-crate.svg")
const BUNK=preload("res://art/courier-bunk.svg")
const PLANT=preload("res://art/courier-planter.svg")
const ENGINEER=preload("res://art/courier-engineer.svg")
const PILOT = preload("res://src/field_pilot.gd")
var pilot := PILOT.new()
const MINT:=Color("#b8e4cf")
const GOLD:=Color("#e6c58d")
const WHITE:=Color("#ebeadc")
func proj(p:Vector2,sz:Vector2)->Vector2:
	return Vector2(sz.x*0.5,sz.y*0.49)+Vector2(p.x*1.06,p.y*0.91)

func prop(n:Node2D,t:Texture2D,p:Vector2,s:Vector2,sz:Vector2,tint:Color=Color.WHITE)->void:
	var q:=proj(p,sz)
	n.draw_texture_rect(t,Rect2(q-Vector2(s.x/2,s.y*0.82),s),false,tint)

func paint(n:Node2D,w:WORLD,sz:Vector2)->void:
	var g:=w.cabin
	n.draw_rect(Rect2(Vector2.ZERO,sz),Color("#101b2b"))
	for i in range(75):
		var p:=Vector2(float((i*137)%480),float((i*193)%854))
		n.draw_circle(p,0.6+float(i%3)*0.5,Color("#b4d9d2",0.32))
	var center:=proj(Vector2.ZERO,sz)
	n.draw_texture_rect(DECK,Rect2(center-Vector2(220,264),Vector2(440,542)),false)
	# Same geometry as collision model, with open central passage.
	for wall in MODEL.WALLS:
		var a:=proj(wall.position,sz)
		var b:=proj(wall.end,sz)
		var tint:=Color("#bac5ae",0.35 if g.pos.y<wall.position.y and absf(g.pos.y-wall.position.y)<65 else 0.95)
		n.draw_rect(Rect2(a-Vector2(0,13),Vector2(b.x-a.x,b.y-a.y+13)),Color("#2c4554",tint.a))
		n.draw_line(a-Vector2(0,13),Vector2(b.x,a.y-13),tint,4,true)
	var items:Array[Dictionary]=[
		{"p":Vector2(0,-214),"t":CONSOLE,"s":Vector2(228,94)},
		{"p":Vector2(-121,-23),"t":CRATE,"s":Vector2(54,60)},
		{"p":Vector2(-121,65),"t":CRATE,"s":Vector2(54,60)},
		{"p":Vector2(122,-17),"t":PLANT,"s":Vector2(58,70)},
		{"p":Vector2(123,65),"t":BUNK,"s":Vector2(55,78)},
		{"p":g.crew_pos,"t":ENGINEER,"s":Vector2(60,60),"crew":true},
		{"p":g.pos,"t":PILOT.SHEET,"s":Vector2(64,64),"hero":true}
	]
	items.sort_custom(func(a:Dictionary,b:Dictionary)->bool:return a["p"].y<b["p"].y)
	for item in items:
		var p:Vector2=item["p"]
		var size:Vector2=item["s"]
		var hero:bool=item.get("hero",false)
		var q:=proj(p,sz)
		var bounds:=Rect2(q-Vector2(size.x/2,size.y*0.82),size)
		var alpha:=0.32 if not hero and p.y>g.pos.y and bounds.grow(10).has_point(proj(g.pos,sz)+Vector2(0,-24)) else 1.0
		if hero:
			pilot.paint(n,q,pilot.pose(g.pos,g.time,g.moving),Color.WHITE,0.3125)
			continue
		if item.get("crew",false) and g.crew_moving: p.y+=sin(g.crew_clock*18)*2.0
		prop(n,item["t"],p,size,sz,Color(1,1,1,alpha))
	var crew_screen:=proj(g.crew_pos,sz)
	n.center_txt("MIRA",Rect2(crew_screen+Vector2(-34,-69),Vector2(68,17)),12,GOLD)
	if g.crew_stage=="work":
		var color:=MINT if g.crew_task!="rest" else GOLD
		n.draw_arc(crew_screen+Vector2(22,-37),8,-PI/2,-PI/2+TAU*(1.0-g.crew_left/3.0),20,color,2.0,true)
	# Area labels and floor guide lights.
	for info in [{"p":Vector2(0,-126),"label":"BRIDGE"},{"p":Vector2(-85,83),"label":"CARGO"},{"p":Vector2(85,83),"label":"QUARTERS"},{"p":Vector2(0,240),"label":"AIRLOCK"}]:
		var p:=proj(info["p"],sz)
		n.center_txt(info["label"],Rect2(p-Vector2(65,11),Vector2(130,22)),11,GOLD)
	for p in [Vector2(-33,-73),Vector2(33,-73),Vector2(-33,104),Vector2(33,104)]:
		n.draw_circle(proj(p,sz),3.0+sin(g.time*3)*0.4,MINT)
	var action:=g.action(w.ship_docked)
	if not action.is_empty():
		var spot:Vector2={"helm":MODEL.HELM,"cargo":MODEL.CARGO,"living":MODEL.LIVING,"airlock":MODEL.AIRLOCK}[action]
		var p:=proj(spot,sz)
		n.draw_arc(p,25,0,TAU,40,Color("#bcebd2",0.55),1.5,true)
	n.panel(Rect2(16,18,sz.x-140,66),Color("#142837",0.96))
	n.txt("C O U R I E R   /   01",Vector2(29,40),12,MINT)
	n.txt("SHIP INTERIOR",Vector2(29,66),22,WHITE)
	n.panel(n.sound_rect())
	n.center_txt("M" if n.muted else "♫",n.sound_rect(),19,WHITE)
	n.panel(n.pause_rect())
	n.center_txt("II" if not n.paused else "▶",n.pause_rect(),19,MINT)
	n.panel(Rect2(16,95,sz.x-32,37),Color("#142837",0.95))
	n.txt("CARGO %02d"%w.cargo,Vector2(29,119),14,GOLD)
	n.txt("LANDED / VEYRA" if w.ship_docked else "IN ORBIT",Vector2(sz.x*0.49,119),13,MINT)
	if n.message_time>0:
		n.panel(Rect2(20,142,sz.x-40,37),Color("#23424b",0.95))
		n.center_txt(n.message,Rect2(20,142,sz.x-40,37),13,WHITE)
	var cr:Rect2=n.crew_rect()
	n.panel(cr,Color("#203c47"))
	n.center_txt("CREW",cr,14,MINT)
	if n.message_time<=0:
		var status:=Rect2(20,142,sz.x-40,37)
		n.panel(status,Color("#172d3d",0.94))
		n.txt("MIRA / "+g.crew_status(),status.position+Vector2(12,24),13,WHITE)
		n.txt("%d/%d"%[g.sorted_cargo,w.cargo],status.position+Vector2(status.size.x-52,24),13,GOLD)
	if not action.is_empty():
		n.panel(n.action_rect(),Color("#28585a"))
		var labels:Dictionary={"helm":"LAUNCH / RETURN TO FLIGHT","cargo":"INSPECT CARGO","living":"INSPECT QUARTERS","airlock":"EXIT TO VEYRA"}
		n.center_txt(labels[action],n.action_rect(),15,MINT)
	else:
		n.center_txt("Drag to walk / approach a station",Rect2(0,sz.y-115,sz.x,40),15,WHITE)
	n.txt("FIRST LIGHT / COURIER",Vector2(25,sz.y-19),11,WHITE)
	n.txt("v0.17.2",Vector2(sz.x-53,sz.y-19),11,GOLD)

func paint_orders(n:Node2D,w:WORLD,sz:Vector2)->void:
	var g:=w.cabin
	var r:=Rect2(24,sz.y*0.26,sz.x-48,300)
	n.panel(r,Color("#142837",0.99),16)
	n.txt("MIRA / ENGINEER",r.position+Vector2(19,30),20,WHITE)
	n.txt(g.crew_status(),r.position+Vector2(19,55),14,MINT)
	n.txt("XP %d  |  Sorted %d/%d  |  Checks %d"%[g.work_experience,g.sorted_cargo,w.cargo,g.service_checks],r.position+Vector2(19,78),13,GOLD)
	n.txt("Next: "+g.crew_order.to_upper(),r.position+Vector2(19,101),13,WHITE)
	for i in range(3):
		var task:String=["cargo","systems","rest"][i]
		var button:Rect2=n.order_rect(i)
		var enabled:bool=task!="cargo" or g.sorted_cargo<w.cargo
		n.panel(button,Color("#28585a") if enabled else Color("#34434b"))
		n.center_txt(["SORT CARGO","CHECK SYSTEMS","REST"][i],button,15,WHITE if enabled else Color("#8a9a9a"))
	n.center_txt("Orders take effect after current work.",Rect2(r.position+Vector2(0,260),Vector2(r.size.x,30)),12,MINT)
