extends SceneTree
const WORLD=preload("res://src/world.gd")
const G=preload("res://src/surface.gd")
var count:=0
var fails:=0
func check(ok:bool,label:String)->void:
	count+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: fails+=1
func walk(g:G,target:Vector2)->void:
	for i in range(600):
		var offset:=target-g.pos
		if offset.length()<5: break
		g.step(1.0/60,offset.normalized())
func _initialize()->void:
	var w:=WORLD.new()
	w.position=WORLD.MOON
	check(w.interact("moon"),"land on original surface")
	var g:=w.surface
	walk(g,Vector2(-190,160))
	walk(g,Vector2(-190,-520))
	check(g.pos.distance_to(Vector2(-190,-520))<8 and g.hp==5,"reachable west trail without combat")
	walk(g,Vector2(0,-520))
	walk(g,Vector2(0,-760))
	check(g.pos.y>=-578.1 and not g.hollow_seen,"ridge collision prevents bypass")
	walk(g,Vector2(-190,-520))
	walk(g,Vector2(-190,-850))
	check(g.region()=="hollow" and g.hollow_seen and g.hp==5,"walk through physical pass and discover region")
	walk(g,G.RELIC+Vector2(0,35))
	check(g.action()=="survey" and g.interact()=="survey" and g.relic_seen,"survey unlocks persistent information")
	check(g.interact()=="","no repeated survey reward")
	walk(g,G.LUMEN)
	check(g.interact()=="lumen" and g.carried==1 and w.cargo==0,"collect second region material")
	check(g.interact()=="" and not w.board_ship() and not w.launch(),"no duplicate pickup or remote launch")
	var saved:Dictionary=JSON.parse_string(JSON.stringify(w.snapshot(),"",true,true))
	var next:=WORLD.new()
	check(next.restore(saved) and next.surface.region()=="hollow" and next.surface.relic_seen and next.surface.lumen_taken and next.surface.carried==1,"save resumes northern region")
	g=next.surface
	walk(g,Vector2(-190,-850))
	walk(g,Vector2(-190,-520))
	walk(g,Vector2(-190,160))
	walk(g,G.START)
	check(g.pos.distance_to(G.START)<8 and next.board_ship() and next.cargo==1,"walk back through pass and deposit")
	next.cabin.pos=WORLD.CABIN.HELM
	check(next.launch(),"launch from bridge")
	check(next.interact("moon") and next.surface.hollow_seen and next.surface.relic_seen and next.surface.lumen_taken,"revisit keeps world discoveries")
	var old:=G.new()
	old.restore({"x":0,"y":220,"carried":1,"sampled":true})
	check(old.carried==1 and old.sampled and not old.hollow_seen,"v0.3 save compatibility")
	print("M2 REGIONS: %d checks / %d failures"%[count,fails])
	quit(1 if fails else 0)
