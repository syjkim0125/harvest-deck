extends SceneTree
const TITLE=preload("res://src/title.gd")
const SCENE=preload("res://title.tscn")
const WORLD=preload("res://src/world.gd")
var failures:int=0
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: failures+=1
func run()->void:
	var tiers: Array = JSON.parse_string('[{"orientation":"landscape","width":1920,"height":1080,"url":"a"},{"orientation":"landscape","width":2560,"height":1440,"url":"b"},{"orientation":"landscape","width":3840,"height":2160,"url":"c"},{"orientation":"portrait","width":1080,"height":1920,"url":"d"},{"orientation":"portrait","width":1440,"height":2560,"url":"e"}]')
	check(TITLE.pick_tier(tiers,true,Vector2(1920,1080),4096,false).get("url")=="a","JSON landscape tier")
	check(TITLE.pick_tier(tiers,true,Vector2(2560,1440),4096,false).get("url")=="b","retina tier")
	check(TITLE.pick_tier(tiers,true,Vector2(3840,2160),4096,false).get("url")=="c","4K tier")
	check(TITLE.pick_tier(tiers,false,Vector2(1170,2532),4096,false).get("url")=="e","portrait tier")
	check(TITLE.pick_tier(tiers,true,Vector2(3840,2160),4096,true).get("url")=="a","save data tier")
	check(TITLE.pick_tier(tiers,true,Vector2(3840,2160),2048,false).get("url")=="a","device size limit")
	var cache = preload("res://src/ui/style_cache.gd").new()
	var first = cache.get_style(Color.RED,Color.WHITE,1,8)
	check(first == cache.get_style(Color.RED,Color.WHITE,1,8) and cache.creations==1,"same immutable style reused")
	var different = cache.get_style(Color.RED,Color.WHITE,2,8)
	check(first != different and first.get_border_width(SIDE_LEFT)==1 and different.get_border_width(SIDE_LEFT)==2,"style variations preserve geometry")
	for i in range(100):
		cache.get_style(Color(float(i)/100.0,0,0),Color.WHITE,1,8)
	check(cache.entries.size()<=64,"style cache bounded")
	var mobile_policy = preload("res://src/mobile_policy.gd")
	check(mobile_policy.target_fps(true,0)==60,"mobile unlimited presentation capped at 60")
	check(mobile_policy.target_fps(true,120)==60,"mobile high refresh cap")
	check(mobile_policy.target_fps(true,30)==30,"lower explicit cap preserved")
	check(mobile_policy.target_fps(false,0)==0 and mobile_policy.target_fps(false,144)==144,"desktop preference unchanged")
	var model=WORLD.new()
	check(TITLE.classify(JSON.stringify(model.snapshot()))=="valid","existing v1 world recognized")
	check(TITLE.classify("invalid")=="damaged","bad JSON blocked")
	check(TITLE.classify('{"version":2}')=="incompatible","unknown schema blocked")
	check(TITLE.classify('{"version":1,"x":0,"y":0,"discovered":7}')=="damaged","bad nested shape blocked")
	check(TITLE.classify('{"version":1,"x":0,"y":0,"surface":{"tactics":{"order":[{}]}}}')=="damaged","bad card payload blocked")
	var path="user://title_probe_test.json"
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("broken")
	f.close()
	check(TITLE.probe(path)=="damaged" and FileAccess.get_file_as_string(path)=="broken","probe is non destructive")
	DirAccess.remove_absolute(path)
	check(TITLE.probe(path)=="empty","missing file")
	var scene=SCENE.instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	check(scene.rows()==["New Journey","Settings"],"new player menu")
	scene.save_state="valid"
	check(scene.rows()==["Continue","New Journey","Settings"],"returning menu")
	scene.activate(1)
	check(scene.panel_name=="confirm" and scene.rows()==["Back"],"existing save prevents new overwrite")
	scene.activate(0)
	scene.save_state="damaged"
	check(scene.rows()==["Recover Journey","Settings"],"recovery menu")
	scene.activate(1)
	scene.activate(0)
	scene.activate(1)
	check(scene.muted and scene.reduced,"settings toggles")
	for size in [Vector2(480,854),Vector2(1518,854),Vector2(600,854)]:
		for i in range(scene.rows().size()):
			var r:Rect2=scene.menu_rect(i,size)
			check(Rect2(Vector2.ZERO,size).encloses(r),"menu bounds "+str(size))
	scene.free()
	print("TITLE: %d failures"%failures)
	quit(1 if failures else 0)
