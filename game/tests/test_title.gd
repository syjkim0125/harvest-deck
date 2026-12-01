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
