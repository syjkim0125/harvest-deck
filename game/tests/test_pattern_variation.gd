extends SceneTree
const G=preload("res://src/surface.gd")
var fails:=0
func check(ok:bool,s:String)->void:
	print(("PASS " if ok else "FAIL ")+s)
	if not ok:fails+=1
func fresh(enabled:bool=true)->G:
	var g:=G.new()
	g.pos=G.NEST+Vector2(0,55)
	g.completed_charges=1
	g.pattern_variation_enabled=enabled
	g.step(1.0/60,Vector2.ZERO)
	return g
func tick(g:G,n:int)->void:
	for i in range(n):g.step(1.0/60,Vector2.ZERO)
func _initialize()->void:
	var old:=fresh(false)
	var g:=fresh()
	check(old.attack_pattern=="charge" and g.attack_pattern=="sweep" and g.phase=="warn","second close encounter selects a different telegraph")
	var anchor:=g.hostile
	tick(g,65)
	check(g.hp==4 and g.hostile.is_equal_approx(anchor),"stationary sweep damages once rather than lunging")
	g=fresh()
	g.attack()
	tick(g,10)
	check(g.enemy_hp==2 and g.phase=="stagger","ordinary strike interrupts unarmored sweep")
	tick(g,30)
	check(g.hp==5,"interruption prevents sweep damage")
	g=fresh()
	g.tactics.configure("pressure")
	check(not g.play_card(0),"BREAK reserved for armored charge")
	g=fresh()
	tick(g,29)
	check(g.evade(Vector2.DOWN),"radial escape")
	tick(g,40)
	check(g.hp==5 and g.evade_rewards==1,"actual escape earns one reward")
	g=fresh()
	check(g.play_card(0),"BRACE works against sweep")
	tick(g,65)
	check(g.hp==5 and g.tactics.used==1 and g.evade_rewards==0,"block protects without duplicate reward")
	g=G.new()
	g.pos=G.NEST+Vector2(0,55)
	g.step(1.0/60,Vector2.ZERO)
	check(g.attack_pattern=="charge","first encounter preserves prior charge")
	tick(g,100)
	check(g.sweeps_started>=1,"natural combat reaches second pattern")
	print("CYCLE07 PATTERNS: %d failures"%fails)
	quit(1 if fails else 0)
