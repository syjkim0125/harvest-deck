extends RefCounted
const THORN_POSE=preload("res://src/thorn_pose.gd")
var thorn_pose:=THORN_POSE.new()
const RIG=preload("res://src/combat_pose.gd")
var old_rig:RefCounted
var visible_rect:=Rect2()
var rig:=RIG.new()
const GROUND=preload("res://art/veyra-ground.svg")
const HOLLOW=preload("res://art/veyra-hollow-ground.svg")
const ARCH=preload("res://art/veyra-hollow-arch.svg")
const OBSERVATORY=preload("res://art/veyra-observatory.svg")
const LANTERN=preload("res://art/veyra-lantern.svg")
const TREE=preload("res://art/veyra-tree.svg")
const ROCK=preload("res://art/veyra-ridge.svg")
const LUMA=preload("res://art/veyra-luma.svg")
const PRISM=preload("res://art/veyra-prism.svg")
const CAPTAIN=preload("res://art/veyra-captain.svg")
# TRIAL (2026-12-10, user request, not approved art): pilot pixel walk sheet from docs/design-system/2d-anim-trial.
# 3 rows (front / back / side-right) x 8 frames, 34x50 cells, drawn at 2x with nearest filtering. Combat poses
# still use the old rig. Set PILOT_TRIAL=false to restore the SVG captain.
const PILOT_TRIAL:=true
# TRIAL (2026-12-10, user request): quarter-view Veyra built from the user's reference scene
# (docs/design-system/quarter-trial). Switch: MODEL.QUARTER_TRIAL. Hero = the scene's idle character, 30 frames.
const QV=preload("res://src/veyra_q_layout.gd")
const Q_ZOOM:=2.0 # screen px per map px (map px = native art px of the HQ reference): whole-number scale
var q_hero:CanvasTexture
var q_tex:={} # nearest-filtered wrappers for the map and props, so art pixels stay square and sharp
func q_nearest(t:Texture2D)->CanvasTexture:
	if not q_tex.has(t):
		var c:=CanvasTexture.new()
		c.diffuse_texture=t
		c.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		q_tex[t]=c
	return q_tex[t]
const PILOT_SHEET=preload("res://art/trial/pilot-walk-3dir.png")
const PILOT_CELL:=Vector2(34,50)
const PILOT_SCALE:=2.0
const PILOT_FPS:=11.0
var pilot_tex:CanvasTexture
const THORN=preload("res://art/veyra-thornback.svg")
const BLADE=preload("res://art/veyra-blade.svg")
const SHIP=preload("res://art/courier.svg")
const MODEL=preload("res://src/surface.gd")
const MINT:=Color("#c0eed4")
const GOLD:=Color("#efd6a6")
const WHITE:=Color("#f3eee1")
func proj(p:Vector2,cam:Vector2,sz:Vector2)->Vector2:
	var v:=p-cam
	if MODEL.QUARTER_TRIAL: return sz*Vector2(0.5,0.55)+v*QV.MAP_SCALE*Q_ZOOM
	return sz*Vector2(0.5,0.53)+Vector2(v.x,v.y*0.73)
func ground_ring(n:Node2D,p:Vector2,r:float,color:Color)->void:
	var points:=PackedVector2Array()
	for j in range(41):
		var a:=TAU*float(j)/40
		points.append(p+Vector2(cos(a)*r,sin(a)*r*0.58))
	n.draw_colored_polygon(points,Color("#122b33",0.42))
	n.draw_polyline(points,color,2.5,true)

func paint_pilot(n:Node2D,g:MODEL,foot:Vector2)->void:
	if pilot_tex==null:
		pilot_tex=CanvasTexture.new()
		pilot_tex.diffuse_texture=PILOT_SHEET
		pilot_tex.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var f:=g.facing
	var row:=2
	var flip:=false
	if absf(f.y)*0.73>=absf(f.x): row=1 if f.y<0 else 0
	else: flip=f.x<0
	var frame:=int(g.time*PILOT_FPS)%8 if g.moving else 0
	var size:=PILOT_CELL*PILOT_SCALE
	var dest:=Rect2((foot-Vector2(size.x*0.5,size.y-PILOT_SCALE)).round(),size)
	if flip: dest.size.x=-dest.size.x  # Godot mirrors a negative-width rect in place
	var tint:=Color(1,1,1,0.65 if g.invuln>0 and int(g.invuln*18)%2==0 else 1.0)
	n.draw_texture_rect_region(pilot_tex,dest,Rect2(Vector2(frame,row)*PILOT_CELL,PILOT_CELL),tint)
func glow_ellipse(n:Node2D,c:Vector2,r:float,color:Color)->void:
	var pts:=PackedVector2Array()
	for j in range(24):
		var a:=TAU*float(j)/24
		pts.append(c+Vector2(cos(a)*r,sin(a)*r*0.55))
	n.draw_colored_polygon(pts,color)
func paint_q_hero(n:Node2D,g:MODEL,foot:Vector2)->void:
	if q_hero==null:
		q_hero=CanvasTexture.new()
		q_hero.diffuse_texture=QV.HERO
		q_hero.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var walking:bool=g.moving and g.dodge_left<=0 and QV.HERO_WALK!=null
	var sheet:CanvasTexture=q_hero
	var frame:=int(g.time*1000.0/QV.HERO_MS)%QV.HERO_FRAMES
	var cell:Vector2=QV.HERO_CELL
	var anchor:Vector2=QV.HERO_FOOT
	if walking:
		cell=QV.HERO_WALK_CELL
		anchor=QV.HERO_WALK_FOOT # drawn walk sheet: its own body bob replaces the old one
		sheet=q_nearest(QV.HERO_WALK)
		frame=int(g.time*1000.0/QV.HERO_WALK_MS)%QV.HERO_WALK_FRAMES
	var k:float=QV.HERO_ZOOM if QV.HERO_ZOOM>0 else Q_ZOOM
	var bob:=sin(g.time*18)*1.5 if g.moving and not walking else 0.0
	var dest:=Rect2((foot-anchor*k+Vector2(0,bob)).round(),cell*k)
	if g.facing.x< -0.2: # mirror around the hero's own centre line, not the cell's
		dest.position.x=roundf(foot.x-(cell.x-anchor.x)*k)
		dest.size.x=-dest.size.x
	if g.dodge_left>0: dest=Rect2(dest.position+Vector2(0,dest.size.y*0.15),dest.size*Vector2(1,0.85))
	var tint:=Color(1,1,1,0.65 if g.invuln>0 and int(g.invuln*18)%2==0 else 1.0)
	if g.fx=="hurt" and g.fx_left>0: tint=Color(1.6,0.8,0.8,tint.a)
	glow_ellipse(n,foot+Vector2(0,1),QV.HERO_FOOT_W*k*0.5,Color(0,0,0,0.28))
	n.draw_texture_rect_region(sheet,dest,Rect2(Vector2(frame*cell.x,0),cell),tint)
func paint(n:Node2D,g:MODEL,sz:Vector2,cargo:int)->void:
	var cam:=g.pos
	if g.fx_left>0 and g.fx in ["hit","hurt"] and not n.reduce_motion:
		var direction:=Vector2(g.fx_dir.x,g.fx_dir.y*0.73).normalized()
		cam+=direction*sin((1-g.fx_left/0.32)*TAU*2)*minf(3,g.fx_left*16)
	visible_rect=Rect2(Vector2.ZERO,sz).grow(12)
	if MODEL.QUARTER_TRIAL:
		var s:=QV.MAP_SCALE*Q_ZOOM
		var lo:=QV.WORLD.position+sz*Vector2(0.5,0.55)/s
		var hi:=QV.WORLD.end-sz*Vector2(0.5,0.45)/s
		cam=Vector2(clampf(cam.x,lo.x,hi.x) if lo.x<hi.x else QV.WORLD.get_center().x,clampf(cam.y,lo.y,hi.y) if lo.y<hi.y else QV.WORLD.get_center().y)
		n.draw_rect(Rect2(Vector2.ZERO,sz),Color("#101a2a"))
		n.draw_texture_rect(q_nearest(QV.GROUND),Rect2(proj(QV.WORLD.position,cam,sz).round(),QV.WORLD.size*s),false)
		for i in range(QV.LANTERNS.size()):
			glow_ellipse(n,proj(QV.LANTERNS[i],cam,sz)+Vector2(0,-14),26+sin(g.time*2.2+i)*4,Color("#e27bff",0.10+0.05*sin(g.time*2.2+i)))
		for pr in QV.PROPS:
			if String(pr[0]).begins_with("crystals"):
				var c:Color=Color("#7fb6ff") if pr[0]=="crystals_b" else Color("#f08cff")
				c.a=0.10+0.06*sin(g.time*1.6+pr[1].x*0.01)
				glow_ellipse(n,proj(pr[1],cam,sz)+Vector2(0,-30),70,c)
	else:
		var origin:=proj(Vector2(-800,-1270),cam,sz)
		n.draw_rect(Rect2(Vector2.ZERO,sz),Color("#30494b"))
		var ground_rect:=Rect2(origin,Vector2(1600,1679))
		if ground_rect.intersects(visible_rect):n.draw_texture_rect(GROUND,ground_rect,false)
		var north:=proj(Vector2(-600,-2135),cam,sz)
		var north_rect:=Rect2(north,Vector2(1200,1095))
		if north_rect.intersects(visible_rect):n.draw_texture_rect(HOLLOW,north_rect,false)
	if g.danger():
		ground_ring(n,proj(g.pos,cam,sz),22,MINT)
		ground_ring(n,proj(g.hostile,cam,sz),29,Color("#f5bf86"))
	var objects:Array[Dictionary]=[]
	# Stone cliff physically blocks both sides of the opening.
	for wall in ([] if MODEL.QUARTER_TRIAL else MODEL.WALLS):
		var a:=proj(wall.position,cam,sz)
		var b:=proj(wall.end,cam,sz)
		n.draw_rect(Rect2(a,b-a),Color("#435766"))
		n.draw_line(a,Vector2(b.x,a.y),Color("#a0aeb0"),4,true)
		for j in range(ceili(wall.size.x/74.0)):
			var x:float=wall.position.x+minf(37+j*74,wall.size.x-20)
			objects.append({"p":Vector2(x,-610),"t":ROCK,"s":Vector2(99,91)})
	if MODEL.QUARTER_TRIAL:
		for pr in QV.PROPS:
			if g.sampled and pr[0]=="crystals_a" and pr[1].distance_to(MODEL.CRYSTAL)<40: continue
			var t:Texture2D=QV.TEX[pr[0]]
			objects.append({"p":pr[1],"qt":t,"s":t.get_size()*Q_ZOOM,"flip":pr[2]})
		if not g.lumen_taken:
			var t:Texture2D=QV.TEX["crystals_b"]
			objects.append({"p":MODEL.LUMEN,"qt":t,"s":t.get_size()*Q_ZOOM*0.7,"flip":false})
	else:
		objects.append({"p":MODEL.PASSAGE,"t":ARCH,"s":Vector2(192,176),"fade":true})
		objects.append({"p":MODEL.RELIC,"t":OBSERVATORY,"s":Vector2(210,186),"fade":true})
		for p in [Vector2(-280,-500),Vector2(-203,-555),Vector2(-173,-755),Vector2(-155,-865),Vector2(-40,-955),Vector2(225,-1240),Vector2(280,-820),Vector2(-330,-1000)]:
			objects.append({"p":p,"t":LANTERN,"s":Vector2(57,69),"fade":true})
		if not g.lumen_taken:
			objects.append({"p":MODEL.LUMEN,"t":LANTERN,"s":Vector2(103,124),"fade":true})
	if g.phase=="warn" or g.phase=="lunge":
		var a:=proj(g.hostile,cam,sz)
		var b:=proj(g.lock,cam,sz)
		var progress:=clampf(1-g.phase_left/0.65,0,1) if g.phase=="warn" else 1.0
		if g.attack_pattern=="sweep":
			var ring:=PackedVector2Array()
			for j in range(65):
				var angle:=TAU*float(j)/64
				ring.append(a+Vector2(cos(angle)*g.SWEEP_RADIUS,sin(angle)*g.SWEEP_RADIUS*0.73))
			n.draw_colored_polygon(ring,Color("#e5a06b",0.18+0.16*progress))
			n.draw_polyline(ring,Color("#ffd19a"),3,true)
			var fill_ring:=PackedVector2Array()
			for j in range(1+maxi(1,int(64*progress))):
				var angle:=-PI/2+TAU*float(j)/64
				fill_ring.append(a+Vector2(cos(angle)*(g.SWEEP_RADIUS+5),sin(angle)*(g.SWEEP_RADIUS+5)*0.73))
			n.draw_polyline(fill_ring,Color("#ffe2a9"),4,true)
		else:
			n.draw_line(a,b,Color("#e5a06b",0.16+0.22*progress),36,true)
			ground_ring(n,b,25,Color("#ffd19a"))
			n.draw_line(a,b,Color("#ffd19a",0.9),2,true)
			if g.phase=="warn":
				n.draw_arc(b,30,-PI/2,-PI/2+TAU*progress,40,Color("#ffe2a9"),4,true)
	if not MODEL.QUARTER_TRIAL:
		for p in [Vector2(-350,260),Vector2(350,200),Vector2(-350,-100),Vector2(330,-270),Vector2(-295,-470),Vector2(70,-520),Vector2(310,-520),Vector2(-100,95),Vector2(160,70),Vector2(-300,-350),Vector2(300,-400)]:
			objects.append({"p":p,"t":TREE,"s":Vector2(128,158)})
		for r in MODEL.OBSTACLES:
			objects.append({"p":Vector2(r.x,r.y),"t":ROCK,"s":Vector2(r.z*2.5,r.z*1.9)})
		objects.append({"p":MODEL.START+Vector2(-105,-20),"t":SHIP,"s":Vector2(150,150)})
		if not g.sampled: objects.append({"p":MODEL.CRYSTAL,"t":PRISM,"s":Vector2(88,94)})
	objects.append({"p":g.creature,"t":LUMA,"s":Vector2(65,65),"luma":true})
	if g.enemy_hp>0 or (g.fx=="hit" and g.fx_left>0):
		objects.append({"p":g.hostile,"t":THORN,"s":Vector2(110,92),"hostile":true})
	objects.append({"p":g.pos,"t":CAPTAIN,"s":Vector2(76,76),"hero":true})
	objects.sort_custom(func(a:Dictionary,b:Dictionary)->bool:return a["p"].y<b["p"].y)
	for o in objects:
		var p:=proj(o["p"],cam,sz)
		var is_hero:bool=o.get("hero",false)
		var size:Vector2=o["s"]
		# Never submit distant actors/large transparent sprites to the mobile GPU.
		if not Rect2(p-Vector2(size.x*0.5,size.y),size*Vector2(1,1.25)).grow(32).intersects(visible_rect):continue
		if MODEL.QUARTER_TRIAL and is_hero:
			paint_q_hero(n,g,p)
			continue
		if o.has("qt"):
			var r:=Rect2((p-Vector2(size.x*0.5,size.y)).round(),size)
			var hs:=proj(g.pos,cam,sz)+Vector2(0,-30)
			var a:=0.35 if o["p"].y>g.pos.y and r.grow(-6).has_point(hs) else 1.0
			if o["flip"]: r.size.x=-r.size.x
			n.draw_texture_rect(q_nearest(o["qt"]),r,false,Color(1,1,1,a))
			continue
		if is_hero and (g.danger() or g.attack_left>0 or g.dodge_left>0 or (g.fx=="hurt" and g.fx_left>0)):
			if n.test_mode and n.has_meta("cycle06_baseline"):
				if old_rig==null:old_rig=load("res://tests/cycle05_pose.gd").new()
				old_rig.paint(n,g,p)
			else: rig.paint(n,g,p)
			continue
		if is_hero and PILOT_TRIAL:
			paint_pilot(n,g,p)
			continue
		if is_hero and g.moving:
			p.y+=sin(g.time*22)*2.5
			size.y+=sin(g.time*22)*2
		if o.get("luma",false):
			p.y+=sin(g.time*4)*2
			size.y+=sin(g.time*4)*2
		if o.get("hostile",false) and not (n.test_mode and n.has_meta("cycle10_baseline")):
			thorn_pose.paint(n,g,proj(THORN_POSE.anchor(g),cam,sz))
			continue
		if o.get("hostile",false):
			if g.phase=="warn": size*=Vector2(1.08,0.78)
			elif g.phase=="lunge": size*=Vector2(1.35,0.72) if g.attack_pattern=="sweep" else Vector2(1.2,0.9)
			elif g.phase=="stagger": size*=Vector2(0.94,1.1)
			if g.fx=="hit" and g.fx_left>0:
				var progress:=1.0-g.fx_left/0.32
				var recoil:=Vector2(g.fx_dir.x,g.fx_dir.y*0.73)
				p=proj(g.fx_target,cam,sz)+recoil*23*smoothstep(0.0,0.38,progress)
				size*=Vector2(1.0-0.16*sin(progress*PI),1.0+0.13*sin(progress*PI))
		if is_hero and g.dodge_left>0: size*=Vector2(1.12,0.8)
		var hero_screen:=proj(g.pos,cam,sz)+Vector2(0,-28)
		var bounds:=Rect2(p-Vector2(size.x*0.5,size.y*0.82),size)
		var occludes:bool=not is_hero and o["p"].y>g.pos.y and bounds.grow(12).has_point(hero_screen) and (o["t"]==TREE or o["t"]==ROCK or o.get("fade",false))
		var enemy_screen:=proj(g.hostile,cam,sz)+Vector2(0,-28)
		if g.danger() and not is_hero and not o.get("hostile",false) and bounds.grow(12).has_point(enemy_screen) and (o["t"]==TREE or o["t"]==ROCK or o.get("fade",false)):
			occludes=true
		var tint:=Color(1,1,1,0.25 if occludes else 1.0)
		if o.get("hostile",false) and g.enemy_hp==0: tint.a=clampf(g.fx_left/0.22,0,1)
		if o.get("hostile",false) and g.phase=="stagger": tint=Color(1.5,1.25,1.05)
		if is_hero and g.invuln>0 and int(g.invuln*18)%2==0: tint.a=0.65
		n.draw_texture_rect(o["t"],Rect2(p-Vector2(size.x*0.5,size.y*0.82),size),false,tint)
	if g.attack_left>0 and g.attack_resolved:
		var p:=proj(g.pos,cam,sz)+Vector2(0,-33)
		var angle:=Vector2(g.strike_dir.x,g.strike_dir.y*0.73).angle()
		var sweep:=clampf((0.24-g.attack_left)/0.15,0,1)
		var alpha:=clampf(g.attack_left/0.24,0,1)
		var sign_dir:=1.0 if n.has_meta("cycle06_baseline") else RIG.swing_sign(g)*(1.0 if g.strike_dir.x>=0 else -1.0)
		n.draw_arc(p,66,angle-0.8*sign_dir,angle+1.2*sweep*sign_dir,28,Color("#7fd5c9",alpha*0.32),12,true)
		n.draw_arc(p,67,angle-0.65*sign_dir,angle+1.2*sweep*sign_dir,28,Color("#e5ffe2",alpha*0.8),2.6,true)
	if g.fx_left>0 and g.fx in ["hit","hurt"]:
		var p:=proj(g.fx_pos,cam,sz)+Vector2(0,-31)
		var progress:=1.0-g.fx_left/0.32
		var dir:=Vector2(g.fx_dir.x,g.fx_dir.y*0.73).normalized()
		if dir.length()<0.1: dir=Vector2.RIGHT
		# Contact spark at pre-knockback position, only when damage really happens.
		if progress<0.32:
			var radius:=lerpf(10,24,progress/0.32)
			n.draw_circle(p,radius,Color("#f5e7b0",(1-progress/0.32)*0.23))
			n.draw_line(p-dir*14,p+dir*24,Color("#fff4d4",1-progress/0.32),4,true)
			n.draw_line(p-dir.orthogonal()*9,p+dir.orthogonal()*9,Color("#fff4d4",1-progress/0.32),2,true)
		for j in range(7):
			var d:=dir.rotated((float(j)-3.0)*0.36)
			var reach:=progress*(30.0+float(j%3)*10.0)
			n.draw_line(p+d*reach,p+d*(reach+9),Color("#ffe0a1" if g.fx=="hit" else "#ffae96",1-progress),2.5,true)
		n.center_txt("1",Rect2(p+Vector2(-15,-30-progress*22),Vector2(30,20)),20,GOLD)
	if g.link_left>0 or g.link_flash>0:
		var foot:=proj(g.pos,cam,sz)
		n.draw_arc(foot,25,0,TAU,32,Color("#f1d5a2",0.8),2.5,true)
	if g.brace_left>0:
		var p:=proj(g.pos,cam,sz)+Vector2(0,-32)
		n.draw_arc(p,36,-PI/2,PI*1.5,48,Color("#b2e5df",0.8),3,true)
	if g.tactic_left>0:
		var a:=proj(g.tactic_from,cam,sz)+Vector2(0,-28)
		var b:=proj(g.tactic_to,cam,sz)+Vector2(0,-28)
		var alpha:=g.tactic_left/0.42
		match g.tactic_fx:
			"advance":
				n.draw_line(a,b,Color("#a9e9d0",alpha*0.55),8,true)
			"break":
				n.draw_arc(b,38,0,TAU,32,Color("#efce91",alpha),4,true)
				n.draw_line(a,b,Color("#efce91",alpha),2,true)
			"blocked":
				n.draw_arc(a,42,0,TAU,40,Color("#a9e9d0",alpha),5,true)
		
	if g.danger():
		var p:=proj(g.hostile,cam,sz)
		# Enemy vitality is anchored to the actor; one shared threat/status panel below.
		n.draw_rect(Rect2(p+Vector2(-31,-88),Vector2(62,9)),Color("#172c35"))
		for j in range(3):
			n.draw_rect(Rect2(p+Vector2(-29+j*20,-86),Vector2(18,5)),Color("#e5a06b") if j<g.enemy_hp else Color("#496068"))
		if g.armored():
			n.draw_arc(p,32,0,TAU,40,Color("#f2bf82",0.65),2,true)
	for i in range(22):
		var p:=proj(Vector2(-360+float((i*151)%720),-590+float((i*97)%840)),cam,sz)
		p+=Vector2(sin(g.time*0.7+i)*8,cos(g.time*0.8+i)*6)
		n.draw_circle(p,1.3+sin(g.time+i)*0.4,Color("#e8e7b8",0.5))
	if g.pos.distance_to(MODEL.PASSAGE)<200:
		var p:=proj(MODEL.PASSAGE,cam,sz)
		n.center_txt("LANTERN PASS",Rect2(p+Vector2(-90,-151),Vector2(180,24)),13,MINT)
	if g.region()=="hollow":
		for i in range(18):
			var p:=proj(Vector2(-340+float((i*137)%680),-1330+float((i*83)%560)),cam,sz)
			p+=Vector2(sin(g.time*0.8+i)*10,cos(g.time*0.55+i)*12)
			n.draw_circle(p,2.1+sin(g.time+i)*0.6,Color("#b7f5d4",0.65))
		if g.pos.distance_to(MODEL.RELIC)<170:
			var p:=proj(MODEL.RELIC,cam,sz)
			n.center_txt("ANCIENT OBSERVATORY" if not g.relic_seen else "SURVEY RECORDED",Rect2(p+Vector2(-110,-165),Vector2(220,24)),13,GOLD)
		if not g.lumen_taken and g.lumen_seen:
			var p:=proj(MODEL.LUMEN,cam,sz)
			n.center_txt("LUMEN POD",Rect2(p+Vector2(-65,-115),Vector2(130,24)),13,MINT)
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
	n.txt("LANTERN HOLLOW" if g.region()=="hollow" else "MISTWOOD",Vector2(29,66),22,WHITE)
	n.panel(n.sound_rect())
	n.center_txt("M" if n.muted else "♫",n.sound_rect(),19,WHITE)
	n.panel(n.pause_rect())
	n.center_txt("II" if not n.paused else "▶",n.pause_rect(),19,MINT)
	n.panel(Rect2(16,95,sz.x-32,37),Color("#132b31",0.9))
	n.txt("CARGO %02d"%cargo,Vector2(29,119),14,GOLD)
	n.txt("SAMPLE %d"%g.carried,Vector2(sz.x*0.39,119),14,MINT)
	n.txt("LOG %d"%(int(g.observed)+int(g.relic_seen)),Vector2(sz.x-88,119),14,WHITE)
	if n.message_time>0 and not g.danger():
		n.panel(Rect2(22,142,sz.x-44,37),Color("#193c40",0.92))
		n.center_txt(n.message,Rect2(22,142,sz.x-44,37),13,WHITE)
	var action:="" if n.practice_active else g.action()
	if g.pos.distance_to(MODEL.START)<62 and g.time<12:
		n.center_txt("Drag to explore the two paths",Rect2(0,sz.y-180,sz.x,25),15,WHITE)
	if not action.is_empty():
		n.panel(n.action_rect(),Color("#28585a"))
		n.center_txt({"return":"BOARD SHIP","observe":"OBSERVE LUMA","sample":"COLLECT PRISM","survey":"SURVEY OBSERVATORY","lumen":"COLLECT LUMEN POD"}[action],n.action_rect(),16,MINT)
	elif g.time<24 and not g.danger():
		n.center_txt("Drag to explore / follow the light",Rect2(0,sz.y-105,sz.x,34),15,WHITE)
	if g.pos.distance_to(g.creature)<100 and not g.observed and g.trust<0.75:
		n.center_txt("Stand still. It is watching you.",Rect2(0,sz.y-73,sz.x,24),13,MINT)
	if g.danger():
		var hr:=Rect2(16,142,sz.x-32,50)
		n.panel(hr,Color("#172e36",0.96))
		n.txt("SUIT",hr.position+Vector2(12,19),13,WHITE)
		for j in range(5):
			n.draw_rect(Rect2(hr.position+Vector2(12+j*17,28),Vector2(14,8)),MINT if j<g.hp else Color("#53636a"))
		var state:="WATCH"
		var tint:=WHITE
		var duration:=0.0
		var value:=0.0
		if g.phase=="warn":
			state="SWEEP / STEP OUT" if g.attack_pattern=="sweep" else ("ARMORED CHARGE" if g.armored() else "CHARGE")
			tint=GOLD
			duration=0.65
			value=1-g.phase_left/duration
		elif g.phase=="lunge":
			state="SWEEP / BLOCK" if g.attack_pattern=="sweep" else "DODGE / BLOCK"
			tint=GOLD
			duration=0.23
			value=1-g.phase_left/duration
		elif g.phase in ["recover","stagger"]:
			state="OPEN / STRIKE"
			tint=MINT
			duration=0.65 if g.phase=="recover" else 0.36
			value=g.phase_left/duration
		if g.tactic_left>0 and g.tactic_fx in ["break","blocked","evaded"]:
			state={"break":"BREAK / OPEN","blocked":"BLOCKED / OPEN","evaded":"EVADED / OPEN"}[g.tactic_fx]
			tint=MINT
		var sr:=Rect2(hr.position+Vector2(115,2),Vector2(hr.size.x-126,25))
		n.center_txt(state,sr,17,tint)
		n.draw_rect(Rect2(sr.position+Vector2(5,32),Vector2(sr.size.x-10,5)),Color("#53636a"))
		n.draw_rect(Rect2(sr.position+Vector2(5,32),Vector2((sr.size.x-10)*clampf(value,0,1),5)),tint)
	elif g.hp<5:
		n.panel(Rect2(16,186 if n.message_time>0 else 142,112,29),Color("#243c40",0.94))
		n.txt("SUIT %d / 5"%g.hp,Vector2(24,206 if n.message_time>0 else 162),13,WHITE)
	if g.danger() and g.hp>0:
		if g.tactic_enabled:
			var r:=Rect2(24,sz.y-337,sz.x-48,25)
			n.panel(r,Color("#132b31",0.93))
			n.txt("TACTICS %.1f / 5"%g.tactics.energy,r.position+Vector2(8,17),12,MINT)
			var link_text:="LINK +%.1f"%g.link_gain if g.link_flash>0 else ("LINK READY" if g.link_left>0 else "")
			n.txt(link_text,r.position+Vector2(142,17),12,GOLD)
			var bar_x:=238.0
			n.draw_rect(Rect2(r.position+Vector2(bar_x,10),Vector2(r.size.x-bar_x-11,6)),Color("#48616a"))
			n.draw_rect(Rect2(r.position+Vector2(bar_x,10),Vector2((r.size.x-bar_x-11)*g.tactics.energy/5.0,6)),MINT)
			if g.link_left>0:
				n.draw_rect(Rect2(r.position+Vector2(142,21),Vector2(75*g.link_left/g.LINK_WINDOW,2)),GOLD)
			for i in range(2):
				var card:String=g.tactics.hand(i)
				var cr:Rect2=n.card_rect(i)
				var why:=g.card_reason(i)
				n.panel(cr,Color("#28585a") if why=="" else Color("#293940"))
				n.txt(card.to_upper(),cr.position+Vector2(9,23),18,WHITE)
				n.txt(str(int(g.tactics.COST[card])),cr.position+Vector2(cr.size.x-21,23),17,GOLD)
				var desc:String={"brace":"Block attack","advance":"Close gap","break":"Break armor"}[card]
				n.txt(desc,cr.position+Vector2(9,44),13,MINT)
				var label:String={"":"READY","Low energy":"LOW ENERGY","Finish action":"BUSY","Incoming strike":"WAIT: ATTACK","Opening / distance":"NEED GAP","Close windup":"WAIT: WINDUP"}.get(why,why.to_upper())
				n.txt(label,cr.position+Vector2(9,64),12,GOLD if why=="" else WHITE)
				if why=="":n.draw_rect(Rect2(cr.position+Vector2(9,cr.size.y-5),Vector2(cr.size.x-18,3)),GOLD)
			var cycle:Rect2=n.cycle_rect()
			n.panel(cycle,Color("#35464e"))
			n.center_txt("CYCLE 1",cycle,12,WHITE)
		n.panel(n.attack_rect(),Color("#745348") if g.attack_left<=0 or (g.attack_resolved and g.attack_left<=g.ATTACK_BUFFER_WINDOW and not g.buffered_attack) else Color("#34454b"))
		n.center_txt("QUEUED" if g.buffered_attack else "STRIKE",n.attack_rect(),15,MINT if g.buffered_attack else WHITE)
		n.panel(n.evade_rect(),Color("#28585a") if g.dodge_cd<=0 else Color("#34454b"))
		n.center_txt("EVADE",n.evade_rect(),15,WHITE)
	if not n.practice_active and not g.danger() and g.pos.distance_to(MODEL.START)<62:
		if g.enemy_hp<=0:
			n.center_txt("Thornback defeated / Pause > COMBAT TEST",Rect2(12,sz.y-275,sz.x-24,34),13,GOLD)
		else:
			n.center_txt("Thornback / follow the east path",Rect2(12,sz.y-275,sz.x-24,34),13,GOLD)
		n.panel(n.deck_rect(),Color("#263d48"))
		n.center_txt("DECK / "+g.tactics.preset.to_upper(),n.deck_rect(),12,MINT)
	if g.hp<=0:
		n.center_txt("Suit damaged / retreat to your ship",Rect2(0,sz.y-245,sz.x,30),15,GOLD)
	n.txt("FIRST LIGHT / MISTWOOD",Vector2(25,sz.y-19),11,WHITE)
	n.txt("v0.17.2",Vector2(sz.x-53,sz.y-19),11,GOLD)
