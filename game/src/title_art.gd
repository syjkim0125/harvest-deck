extends Node
## Responsive external artwork. Only one HQ download/texture at a time.
signal artwork_changed(texture: Texture2D, wide: bool)
signal status_changed(status: String, tier: String)
const FALLBACK_WIDE = "res://art/title/variant3-landscape.webp"
const FALLBACK_TALL = "res://art/title/variant3-portrait.webp"
var current_wide: bool = false
var initialized: bool = false
var texture: Texture2D
var manifest: Array = []
var manifest_request: HTTPRequest
var image_request: HTTPRequest
var desired_file: String = ""
var epoch: int = 0
var enabled: bool = true
var timer: Timer
var manifest_url: String = ""
var status: String = "fallback"
var tier: String = ""

func _ready() -> void:
	timer = Timer.new()
	timer.one_shot = true
	timer.wait_time = 0.30
	timer.timeout.connect(select_hq)
	add_child(timer)

static func pick(tiers: Array, wide: bool, physical: Vector2, limit: int) -> Dictionary:
	var orientation := "landscape" if wide else "portrait"
	var best: Dictionary = {}
	for entry in tiers:
		if not entry is Dictionary:
			continue
		var t: Dictionary = entry
		if t.get("orientation") != orientation or not bool(t.get("lossless",false)):
			continue
		var w := int(t.get("width",0))
		var h := int(t.get("height",0))
		if w <= 0 or h <= 0 or maxi(w,h) > limit:
			continue
		if best.is_empty() or w > int(best["width"]):
			best = t
		if w >= physical.x and h >= physical.y:
			return t
	return best

func update_layout(logical: Vector2) -> void:
	var wide := logical.x/maxf(1.0,logical.y) >= 1.12
	if not initialized or wide != current_wide:
		initialized = true
		current_wide = wide
		epoch += 1
		cancel_image()
		desired_file = ""
		# IGNORE avoids keeping both fallback resources alive in the resource cache.
		texture = ResourceLoader.load(FALLBACK_WIDE if wide else FALLBACK_TALL,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
		artwork_changed.emit(texture,wide)
		set_status("fallback","")
	if enabled and OS.has_feature("web"):
		timer.start()

func set_status(next: String, next_tier: String) -> void:
	status = next
	tier = next_tier
	status_changed.emit(status,tier)

func physical_size() -> Vector2:
	if not OS.has_feature("web"):
		return Vector2(get_window().size)
	var w: Variant = JavaScriptBridge.eval("window.document.querySelector('canvas').width",true)
	var h: Variant = JavaScriptBridge.eval("window.document.querySelector('canvas').height",true)
	return Vector2(float(w),float(h))

func select_hq() -> void:
	if not enabled or not OS.has_feature("web") or not is_inside_tree():
		return
	if JavaScriptBridge.eval("!!(window.navigator.connection && window.navigator.connection.saveData)",true) == true:
		set_status("disabled","")
		return
	if manifest.is_empty():
		if is_instance_valid(manifest_request):
			return
		# Version the manifest with the Godot script SHA; individual images use content hashes.
		manifest_url = str(JavaScriptBridge.eval("new window.URL('title-hq/manifest.json', window.location.href).href",true))
		var version := str(JavaScriptBridge.eval("(function(){for(var s of window.document.scripts){if(/game-[0-9a-f]+[.]js$/.test(s.src))return s.src.split('/').pop();}return 'title';})()",true))
		manifest_url += "?v=" + version.uri_encode()
		manifest_request = HTTPRequest.new()
		manifest_request.timeout = 20.0
		manifest_request.body_size_limit = 65536
		add_child(manifest_request)
		manifest_request.request_completed.connect(manifest_done)
		if manifest_request.request(manifest_url) != OK:
			manifest_request.queue_free()
			manifest_request = null
			set_status("failed","")
		return
	var limit := int(JavaScriptBridge.eval("(function(){var c=window.document.querySelector('canvas');var g=c&&c.getContext('webgl2');return g?g.getParameter(g.MAX_TEXTURE_SIZE):2048;})()",true))
	var entry := pick(manifest,current_wide,physical_size(),limit)
	if entry.is_empty():
		set_status("disabled","")
		return
	var file := str(entry.get("file",""))
	if not file.begins_with("wallpaper03-") or not file.ends_with(".webp") or file.contains("/") or file.contains(".."):
		set_status("failed","")
		return
	if file == desired_file:
		return
	epoch += 1
	cancel_image()
	desired_file = file
	image_request = HTTPRequest.new()
	image_request.timeout = 60.0
	image_request.body_size_limit = 12000000
	add_child(image_request)
	image_request.request_completed.connect(image_done.bind(epoch,entry))
	set_status("loading",file)
	var url := manifest_url.get_slice("?",0).get_base_dir() + "/" + file
	if image_request.request(url) != OK:
		image_request.queue_free()
		image_request = null
		set_status("failed",file)

func manifest_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if is_instance_valid(manifest_request):
		manifest_request.queue_free()
		manifest_request = null
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		set_status("failed","")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary or not parsed.get("tiers") is Array:
		set_status("failed","")
		return
	manifest = parsed["tiers"]
	select_hq()

func image_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, generation: int, entry: Dictionary) -> void:
	if generation != epoch or not is_inside_tree():
		return
	if is_instance_valid(image_request):
		image_request.queue_free()
		image_request = null
	if result != HTTPRequest.RESULT_SUCCESS or code != 200 or body.size() != int(entry.get("bytes",-1)):
		set_status("failed",desired_file)
		return
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	digest.update(body)
	if digest.finish().hex_encode() != str(entry.get("sha256","")):
		set_status("failed",desired_file)
		return
	var decoded := Image.new()
	if decoded.load_webp_from_buffer(body) != OK or decoded.get_width() != int(entry["width"]) or decoded.get_height() != int(entry["height"]):
		set_status("failed",desired_file)
		return
	texture = ImageTexture.create_from_image(decoded)
	artwork_changed.emit(texture,current_wide)
	set_status("ready",desired_file)

func cancel_image() -> void:
	if is_instance_valid(image_request):
		image_request.cancel_request()
		image_request.queue_free()
		image_request = null
