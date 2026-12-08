extends RefCounted
## DEV-023 reference screens: the user's pictures 1-4 used as the STEP 03 screens (temporary art, user exception to
## PIXEL-ART-01 on 2026-12-08). tools/prepare_ref_screens.py writes 900 px tall masters to art/ref-screens/ (not
## imported or packed: the folder has a .gdignore) and the box fractions to ref_screen_spec.gd. The web build copies
## the files next to index.html and they are fetched; other runs read them from the project folder.
## fit() shrinks a master to the stage's native height (Lanczos), so the picture is whole native pixels on every device.
const SPEC = preload("res://src/ui/ref_screen_spec.gd")
const WEB_ASSET = preload("res://src/web_asset.gd")
const DIR := "res://art/ref-screens/"
const WEB_DIR := "ref-screens/"
const TIMEOUT := 25.0
const NAMES := ["question","record","companion","meet"]
## Picture, warm-light mask, cyan-light mask (masks are white with the mask as alpha).
const LAYERS := ["","-warm","-cyan"]

static var images := {}
static var jobs := {}
static var failed := {}
static var fitted := {}

## Starts loading every screen (the first two are small; the companion pictures load while the questions are answered).
static func request_all() -> void:
	for n in NAMES:
		for l in LAYERS:
			_request(n+l)

static func _request(stem: String) -> void:
	if images.has(stem) or jobs.has(stem) or failed.has(stem):
		return
	if OS.has_feature("web"):
		var job = WEB_ASSET.request(WEB_DIR+stem+".webp","image",TIMEOUT)
		if job == null:
			failed[stem] = true
		else:
			jobs[stem] = job
		return
	var path := ProjectSettings.globalize_path(DIR+stem+".webp")
	var img := Image.load_from_file(path) if FileAccess.file_exists(path) else null
	if img == null or img.is_empty():
		failed[stem] = true
	else:
		images[stem] = img

## Collects finished web downloads. True when something arrived or failed.
static func poll() -> bool:
	var changed := false
	for stem in jobs.keys():
		var job = jobs[stem]
		var state := str(job.status)
		if state == "pending":
			continue
		jobs.erase(stem)
		changed = true
		var img: Image = WEB_ASSET.take_image(job) if state == "ready" else null
		if img == null or img.is_empty():
			failed[stem] = true
			job.cancel()
		else:
			images[stem] = img
	return changed

## "ready" once the picture is here (a missing mask only turns its light motion off), "failed" if it cannot load.
static func status(name: String) -> String:
	if images.has(name):
		return "ready"
	if failed.has(name):
		return "failed"
	return "pending"

static func spec(name: String) -> Dictionary:
	return SPEC.SCREENS[name]

## The picture (and masks) shrunk to h native pixels tall: {"w","h","art","-warm","-cyan"} with ImageTextures.
static func fit(name: String, h: int) -> Dictionary:
	var key := "%s:%d" % [name,h]
	if fitted.has(key):
		return fitted[key]
	if fitted.size() > 8:
		fitted.clear()
	var src: Image = images[name]
	var w := maxi(1,roundi(src.get_width()*float(h)/src.get_height()))
	var out := {"w":w,"h":h}
	for l in LAYERS:
		if not images.has(name+l):
			continue
		var im: Image = images[name+l].duplicate()
		im.resize(w,h,Image.INTERPOLATE_LANCZOS if l == "" else Image.INTERPOLATE_BILINEAR)
		out["art" if l == "" else l] = ImageTexture.create_from_image(im)
	fitted[key] = out
	return out

## A box of the screen in native pixels, for the picture drawn at origin with the fitted size.
static func box(name: String, key: String, origin: Vector2i, fit_size: Vector2i) -> Rect2i:
	var s: Dictionary = spec(name)
	var b: Dictionary = s.boxes[key] if s.boxes.has(key) else s.labels[key]
	var r: Array = b.r
	var x0 := origin.x+int(floor(float(r[0])*fit_size.x))
	var y0 := origin.y+int(floor(float(r[1])*fit_size.y))
	var x1 := origin.x+int(ceil(float(r[2])*fit_size.x))
	var y1 := origin.y+int(ceil(float(r[3])*fit_size.y))
	return Rect2i(x0,y0,maxi(1,x1-x0),maxi(1,y1-y0))

static func fill(name: String, key: String) -> Color:
	var s: Dictionary = spec(name)
	var b: Dictionary = s.boxes[key] if s.boxes.has(key) else s.labels[key]
	return Color(str(b.get("fill","#000000")))

## Tests and the web check: forget everything loaded.
static func reset() -> void:
	for stem in jobs.keys():
		jobs[stem].cancel()
	images.clear()
	jobs.clear()
	failed.clear()
	fitted.clear()
