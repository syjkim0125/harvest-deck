extends RefCounted
const BODY=preload("res://art/captain-rig-torso.svg")
const HELMET=preload("res://art/captain-rig-helmet.svg")
const BLADE=preload("res://art/veyra-blade.svg")
const MODEL=preload("res://src/surface.gd")
const EDGE:=Color("#314852")
const SUIT:=Color("#bdc8af")
const BOOT:=Color("#68818a")

func limb(n:Node2D,a:Vector2,b:Vector2,width:float,color:Color)->void:
	n.draw_line(a,b,EDGE,width+3,true)
	n.draw_line(a,b,color,width,true)
	n.draw_circle(b,width*0.5,color)

func tex(n:Node2D,t:Texture2D,p:Vector2,s:Vector2,angle:float,flip:float=1.0,tint:Color=Color.WHITE)->void:
	n.draw_set_transform(p,angle,Vector2(flip,1))
	n.draw_texture_rect(t,Rect2(-s*0.5,s),false,tint)
	n.draw_set_transform(Vector2.ZERO)

static func swing_sign(g:MODEL)->float:
	return -1.0 if g.followup_pose else 1.0

func paint(n:Node2D,g:MODEL,foot:Vector2)->void:
	var aim:=g.strike_dir if g.attack_left>0 else (g.dodge_dir if g.dodge_left>0 else g.facing)
	var screen:=Vector2(aim.x,aim.y*0.73).normalized()
	if screen.length()<0.01: screen=Vector2.RIGHT
	var side:=1.0 if screen.x>=0 else -1.0
	var turn:=swing_sign(g)
	var cross:=screen.orthogonal()*turn
	var elapsed:=0.36-g.attack_left
	var wind:=0.0
	var drive:=0.0
	var swing:=0.0
	if g.attack_left>0:
		if not g.attack_resolved:
			var u:=clampf(elapsed/0.12,0,1)
			wind=sin(u*PI)*0.9
			drive=smoothstep(0.55,1.0,u)
			swing=lerpf(-2.0,0.0,smoothstep(0.30,1.0,u))
		else:
			var u:=clampf((elapsed-0.12)/0.24,0,1)
			drive=1.0-smoothstep(0.25,1.0,u)
			swing=lerpf(0.0,1.65,smoothstep(0.0,0.65,u))
	var gait:=sin(g.time*18) if g.moving and g.attack_left<=0 else 0.0
	var dodge:=sin(PI*clampf(g.dodge_left/0.20,0,1)) if g.dodge_left>0 else 0.0
	var hurt:=0.0
	if g.fx=="hurt" and g.fx_left>0: hurt=pow(g.fx_left/0.32,2)*8
	var hips:=foot+Vector2(0,-22+wind*6+dodge*7)+screen*(drive*9-wind*7)
	hips+=Vector2(g.fx_dir.x,g.fx_dir.y*0.73)*hurt
	var chest:=hips+Vector2(0,-17)+screen*(drive*5-wind*4)+cross*(wind*4-drive*3)*float(g.attack_left>0)
	var head:=chest+Vector2(0,-22)+screen*drive*3
	n.draw_set_transform(foot,0,Vector2(1,0.28))
	n.draw_circle(Vector2.ZERO,25,Color("#172f36",0.52))
	n.draw_set_transform(Vector2.ZERO)
	var a:=foot+Vector2(-12+gait*5,0)+screen*drive*7+cross*wind*4
	var b:=foot+Vector2(12-gait*5,1)-screen*drive*6
	limb(n,hips+Vector2(-6,0),a+Vector2(0,-6),9,BOOT)
	limb(n,hips+Vector2(6,0),b+Vector2(0,-6),9,BOOT)
	limb(n,a+Vector2(0,-5),a+Vector2(side*4,-2),10,BOOT)
	limb(n,b+Vector2(0,-5),b+Vector2(side*4,-2),10,BOOT)
	var shoulder:=chest+Vector2(-side*12,-4)
	var back_hand:=shoulder-screen*(6+drive*6)+Vector2(0,12)
	limb(n,shoulder,back_hand,8,SUIT)
	var lean:=clampf(screen.x*(drive*0.30-wind*0.24+dodge*0.28)+turn*(drive-wind)*0.15,-0.38,0.38)
	tex(n,BODY,chest,Vector2(43,42),lean,side)
	tex(n,HELMET,head,Vector2(45,43),lean*0.6,side)
	var front:=chest+Vector2(side*12,-4)+cross*(wind*5-drive*4)*float(g.attack_left>0)
	if g.attack_left>0:
		var blade_dir:=screen.rotated(swing*side*turn)
		var elbow:=front+blade_dir*10+Vector2(0,5)
		var grip:=front+blade_dir*(18+drive*9)
		limb(n,front,elbow,9,SUIT)
		limb(n,elbow,grip,8,SUIT)
		n.draw_circle(grip,5,Color("#e2c89c"))
		n.draw_set_transform(grip,blade_dir.angle(),Vector2.ONE)
		n.draw_texture_rect(BLADE,Rect2(-9,-11,65,24),false)
		n.draw_set_transform(Vector2.ZERO)
	else:
		limb(n,front,front+Vector2(side*(6+gait*3),14)-screen*dodge*12,9,SUIT)
