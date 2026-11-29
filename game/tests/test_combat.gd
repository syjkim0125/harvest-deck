extends SceneTree
const G=preload("res://src/surface.gd")
var fails:=0
var count:=0
func check(ok:bool,label:String)->void:
	count+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:fails+=1
func advance(g:G,n:int)->void:
	for i in range(n):g.step(1.0/60,Vector2.ZERO)
func _initialize()->void:
	var g:=G.new()
	g.pos=Vector2(-220,-190)
	advance(g,180)
	check(g.hp==5 and g.enemy_hp==3 and g.observed==false,"west grove safe and neutral")
	g.pos=G.NEST+Vector2(0,70)
	g.hostile=G.NEST
	advance(g,1)
	check(g.phase=="warn" and g.hp==5,"telegraph before damage")
	var locked:=g.lock
	check(g.evade(Vector2.DOWN),"manual evade")
	advance(g,60)
	check(g.hp==5 and locked!=g.pos,"evade escapes locked lunge")
	g=G.new()
	g.pos=G.NEST+Vector2(0,55)
	check(g.attack() and g.enemy_hp==3,"attack has anticipation")
	advance(g,10)
	check(g.enemy_hp==2 and g.fx=="hit","hit once and distinct feedback")
	advance(g,24)
	check(g.enemy_hp==2,"no repeated damage in recovery")
	g.pos=g.hostile+Vector2(0,150)
	g.phase="idle"
	check(g.attack(),"intentional out-of-range swing")
	advance(g,10)
	check(g.fx=="miss" and g.enemy_hp==2,"whiff no damage")
	g=G.new()
	g.pos=G.NEST+Vector2(0,68)
	advance(g,65)
	check(g.hp==4,"enemy strike damages once")
	advance(g,12)
	check(g.hp==4,"lunge cannot damage twice")
	g.enemy_hp=0
	var data:Dictionary=JSON.parse_string(JSON.stringify(g.snapshot(),"",true,true))
	var next:=G.new()
	next.restore(data)
	check(next.enemy_hp==0 and next.hp==4 and next.phase=="down","persistent defeated hostile and suit health")
	print("M2 COMBAT: %d checks / %d failures"%[count,fails])
	quit(1 if fails else 0)
