extends SceneTree
const G=preload("res://src/surface.gd")
var fails:=0
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:fails+=1
func fresh()->G:
	var g:=G.new()
	g.pos=G.NEST+Vector2(0,55)
	g.tactics.energy=1
	g.step(1.0/60,Vector2.ZERO)
	return g
func tick(g:G,n:int,axis:Vector2=Vector2.ZERO)->void:
	for i in range(n):g.step(1.0/60,axis)
func _initialize()->void:
	var old:=fresh()
	old.spatial_evade_reward_enabled=false
	var g:=fresh()
	tick(old,30)
	tick(g,30)
	check(old.evade(Vector2.DOWN) and g.evade(Vector2.DOWN),"matched explicit dodge against locked charge")
	tick(old,42)
	tick(g,42)
	check(old.hp==5 and g.hp==5 and old.pos.is_equal_approx(g.pos),"same actual survival and position")
	check(g.evade_rewards==1 and old.evade_rewards==0 and is_equal_approx(g.tactics.energy-old.tactics.energy,0.6),"real spatial dodge earns exactly one bounded bonus")
	tick(g,12)
	check(g.evade_rewards==1,"no repeat reward during recovery")
	g=fresh()
	tick(g,30)
	tick(g,42,Vector2.DOWN)
	check(g.hp==5 and g.evade_rewards==0,"ordinary walking is not a dodge bonus")
	g=fresh()
	g.phase="idle"
	g.pos=G.NEST+Vector2(0,185)
	check(g.evade(Vector2.DOWN),"out of reach dodge allowed")
	tick(g,90)
	check(g.evade_rewards==0,"no energy farming outside real threat")
	g=fresh()
	g.tactics.energy=5
	g.tactics.configure("pressure")
	tick(g,30)
	g.evade(Vector2.DOWN)
	tick(g,13)
	check(not g.evade_candidate or g.phase in ["warn","lunge"],"attempt only applies to unresolved threat")
	g=fresh()
	g.tactics.energy=5
	check(g.play_card(0),"brace card valid")
	tick(g,72)
	check(g.hp==5 and g.evade_rewards==0,"blocking does not award evasion")
	g=fresh()
	g.tactic_enabled=false
	tick(g,30)
	g.evade(Vector2.DOWN)
	tick(g,42)
	check(g.hp==5 and g.evade_rewards==0,"direct action remains available with tactics off")
	print("CYCLE05 EARNED EVASION: %d failures"%fails)
	quit(1 if fails else 0)
