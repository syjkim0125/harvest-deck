extends RefCounted
const MODEL=preload("res://src/surface.gd")
const FEET=preload("res://art/thorn-feet.svg")
const SHELL=preload("res://art/thorn-shell.svg")
const LEFT=preload("res://art/thorn-claw-left.svg")
const RIGHT=preload("res://art/thorn-claw-right.svg")
const SIZE:=Vector2(110,92)
# All parts use original sprite coordinates; feet stay at the world position.
static func anchor(g:MODEL)->Vector2:
	return g.hostile
static func old_anchor(g:MODEL)->Vector2:
	if g.fx=="hit" and g.fx_left>0:
		return g.fx_target+g.fx_dir*23*smoothstep(0.0,0.38,1-g.fx_left/0.32)
	return g.hostile
func part(n:Node2D,t:Texture2D,foot:Vector2,pivot:Vector2,shift:Vector2,angle:float,scale:Vector2,tint:Color)->void:
	n.draw_set_transform(foot+pivot+shift,angle,scale)
	n.draw_texture_rect(t,Rect2(Vector2(-SIZE.x*0.5,-SIZE.y*0.82)-pivot,SIZE),false,tint)
	n.draw_set_transform(Vector2.ZERO)
func paint(n:Node2D,g:MODEL,foot:Vector2)->void:
	var dir:=g.lock-g.hostile if g.phase in ["warn","lunge"] and g.attack_pattern=="charge" else g.pos-g.hostile
	var screen:=Vector2(dir.x,dir.y*0.73).normalized()
	if screen.length()<0.01:screen=Vector2.DOWN
	var wind:=clampf(1-g.phase_left/0.65,0,1) if g.phase=="warn" else 0.0
	var thrust:=sin(PI*clampf(1-g.phase_left/0.23,0,1)) if g.phase=="lunge" else 0.0
	var recover:=clampf(g.phase_left/0.65,0,1) if g.phase=="recover" else 0.0
	var sweep:bool=g.attack_pattern=="sweep"
	var impact:=0.0
	if g.fx=="hit" and g.fx_left>0:impact=pow(clampf(g.fx_left/0.32,0,1),3)
	var recoil:=Vector2(g.fx_dir.x,g.fx_dir.y*0.73)*impact*7
	var fade:=clampf(g.fx_left/0.22,0,1) if g.enemy_hp==0 else 1.0
	var tint:=Color(1.0+impact*0.32,1.0+impact*0.19,1.0,fade)
	n.draw_set_transform(foot,0,Vector2(1,0.26))
	n.draw_circle(Vector2.ZERO,36,Color(0.06,0.15,0.18,0.48*fade))
	n.draw_set_transform(Vector2.ZERO)
	part(n,FEET,foot,Vector2.ZERO,Vector2.ZERO,0,Vector2(1+wind*0.10+thrust*0.10,1),Color(1,1,1,fade))
	var crouch:=wind*8
	var shell_shift:=Vector2(0,crouch-recover*3)+screen*thrust*(3 if sweep else 11)+recoil
	var lean:=screen.x*thrust*0.17+g.fx_dir.x*impact*0.16
	if n.reduce_motion:lean*=0.3
	var shell_scale:=Vector2(1+wind*0.10+impact*0.05,1-wind*0.17+thrust*0.05-impact*0.06)
	part(n,SHELL,foot,Vector2(0,-39),shell_shift,lean,shell_scale,tint)
	# The sweep opens both claws; a charge tucks then drives them forward.
	var spread:float=wind*0.24+(0.52*thrust if sweep else -0.25*thrust)
	var extension:float=thrust*(10 if sweep else 4)
	var claw_shift:=Vector2(0,crouch*0.65)+screen*thrust*(3 if sweep else 12)+recoil*0.45
	part(n,LEFT,foot,Vector2(-24,-18),claw_shift+Vector2(-extension,0),-spread,Vector2.ONE,tint)
	part(n,RIGHT,foot,Vector2(24,-18),claw_shift+Vector2(extension,0),spread,Vector2.ONE,tint)
