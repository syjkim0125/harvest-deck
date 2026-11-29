extends SceneTree
const G=preload("res://src/surface.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:failures+=1
func fresh()->G:
	var g:=G.new()
	g.pos=G.NEST+Vector2(0,55)
	g.step(1.0/60,Vector2.ZERO)
	return g
func tick(g:G,n:int)->void:
	for i in range(n):g.step(1.0/60,Vector2.ZERO)
func _initialize()->void:
	var old:=fresh()
	old.armored_windup_enabled=false
	var direct:=fresh()
	check(old.attack() and direct.attack(),"matched direct strike during warning")
	tick(old,10)
	tick(direct,10)
	check(old.phase=="stagger" and direct.phase=="warn" and direct.resisted_stagger==1 and direct.enemy_hp==old.enemy_hp,"basic attack damages but no longer erases committed warning")
	tick(direct,65)
	check(direct.hp==4,"ignoring warning has consequence")
	var evade:=fresh()
	evade.tactic_enabled=false
	evade.attack()
	tick(evade,33)
	check(evade.evade(Vector2.DOWN),"direct action can dodge without tactical cards")
	tick(evade,40)
	check(evade.hp==5 and evade.enemy_hp==2,"strike then evade remains viable at zero card cost")
	var pressure:=fresh()
	pressure.tactics.configure("pressure")
	var energy:=pressure.tactics.energy
	check(pressure.play_card(0) and pressure.phase=="recover" and pressure.tactics.energy<energy,"paid BREAK opens committed charge")
	check(pressure.attack(),"manual followup after card")
	tick(pressure,10)
	check(pressure.enemy_hp==2 and pressure.phase=="stagger" and pressure.resisted_stagger==0,"card plus strike produces a different attack window")
	tick(pressure,65)
	check(pressure.hp==5 and pressure.tactics.used==1,"tactical option avoids first committed attack with actual card cost")
	var finish:=fresh()
	finish.enemy_hp=1
	finish.attack()
	tick(finish,10)
	check(finish.enemy_hp==0 and finish.phase=="down","final hit defeats armored enemy")
	print("CYCLE03 TACTICAL RHYTHM: %d failures"%failures)
	quit(1 if failures else 0)
