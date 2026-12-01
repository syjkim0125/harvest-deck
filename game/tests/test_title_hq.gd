extends SceneTree
const ART=preload("res://src/title_art.gd")
var failures:int=0
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,label:String)->void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: failures+=1
func run()->void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://build/title-hq/manifest.json"))
	if not data is Dictionary:
		quit(1)
		return
	var tiers: Array = data["tiers"]
	check(tiers.size()==5,"five approved responsive tiers")
	check(int(ART.pick(tiers,true,Vector2(1920,1080),4096)["width"])==1920,"FHD")
	check(int(ART.pick(tiers,true,Vector2(2560,1440),4096)["width"])==2560,"Retina QHD")
	check(int(ART.pick(tiers,true,Vector2(3840,2160),4096)["width"])==3840,"4K")
	check(int(ART.pick(tiers,false,Vector2(1170,2532),4096)["width"])==1440,"mobile DPR3")
	check(int(ART.pick(tiers,true,Vector2(3840,2160),2048)["width"])==1920,"texture cap")
	for entry in tiers:
		var image := Image.new()
		var bytes := FileAccess.get_file_as_bytes("res://build/title-hq/"+str(entry["file"]))
		check(image.load_webp_from_buffer(bytes)==OK and image.get_width()==int(entry["width"]) and image.get_height()==int(entry["height"]),"Godot decodes "+str(entry["file"]))
	print("TITLE HQ: %d failures"%failures)
	quit(1 if failures else 0)
