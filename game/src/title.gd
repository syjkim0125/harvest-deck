extends Control
## Title 04 (2026-12-07): separate portrait and landscape plates with a baked wordmark.
## The menu is drawn by the engine as text rows with a star marker, matching the user's mockups.
## Earlier wallpaper 03 and B-3 artwork stay in the repository.
const LANDSCAPE_PATH = "res://art/title/title04-landscape.webp"
const PORTRAIT_PATH = "res://art/title/title04-portrait.webp"
const MENU_FONT_PATH = "res://art/opening/NotoSansKR-Medium.ttf"
var background: Texture2D
var background_wide: bool = false
const WEB_ASSET = preload("res://src/web_asset.gd")
const MOBILE_POLICY = preload("res://src/mobile_policy.gd")
var mobile_profile := false
var asset_job: WEB_ASSET.Job
var manifest_job: WEB_ASSET.Job
var expected_width := 0
var expected_height := 0
var hq_elapsed := 0.0
var hq_manifest: Array = []
var hq_url: String = ""
var desired_url: String = ""
var hq_state: String = "fallback"
var resize_delay: float = -1.0
const SAVE = "user://first_light_v1.json"
const SETTINGS = "user://title_settings.cfg"
const GOLD = Color("#ffe0a6")
const IVORY = Color("#fff3d9")
const INK = Color("#172039")
var font: Font = ThemeDB.fallback_font
const STYLE_CACHE = preload("res://src/ui/style_cache.gd")
var panel_styles := STYLE_CACHE.new()
var save_state: String = "empty"
var panel_name: String = "main"
var reduced: bool = false
var muted: bool = false
var focus_index: int = 0
var hover_index: int = -1
var press_index: int = -1
var pointer_id: int = -999
var elapsed: float = 0.0
var music: AudioStreamPlayer
var unlocked: bool = false
var launching: bool = false
var launch_opening: bool = false
var confirmed_save_hash := ""
const OPENING_LOCALE = preload("res://src/opening_locale.gd")
var hq_detail := "initial"
var test_mode: bool = false
var report_qa: bool = false
var message: String = ""

static func numeric(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func valid_numbers(d: Dictionary, keys: Array) -> bool:
	for k in keys:
		if d.has(k) and not numeric(d[k]):
			return false
	return true

static func classify(raw: String) -> String:
	var decoded: Variant = JSON.parse_string(raw)
	if not decoded is Dictionary:
		return "damaged"
	var d: Dictionary = decoded
	if not numeric(d.get("version")):
		return "damaged"
	if float(d["version"]) != 1.0:
		return "incompatible"
	if not d.has("x") or not d.has("y") or not valid_numbers(d, ["x","y","vx","vy","heading","time","cargo","credits"]):
		return "damaged"
	if not d.get("discovered",[]) is Array or not d.get("landed","") in ["","port","moon","ship"]:
		return "damaged"
	for item in d.get("discovered",[]):
		if not item is String:
			return "damaged"
	for k in ["surface","cabin"]:
		if d.has(k) and not d[k] is Dictionary:
			return "damaged"
	var s: Dictionary = d.get("surface",{})
	var c: Dictionary = d.get("cabin",{})
	if not valid_numbers(s,["x","y","time","carried","cx","cy","trust","enemy_hp","hp","ex","ey"]) or not valid_numbers(c,["x","y","time","crew_x","crew_y","crew_left","sorted","checks","xp","crew_clock"]):
		return "damaged"
	if s.has("tactics") and not s["tactics"] is Dictionary:
		return "damaged"
	var t: Dictionary = s.get("tactics",{})
	if not valid_numbers(t,["energy","used"]):
		return "damaged"
	for k in ["order","composition"]:
		if t.has(k):
			if not t[k] is Array:
				return "damaged"
			for card in t[k]:
				if not card is String:
					return "damaged"
	return "valid"

static func probe(path: String = SAVE) -> String:
	if not FileAccess.file_exists(path):
		return "empty"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return "damaged"
	return classify(file.get_as_text())

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if not test_mode:
		mobile_profile = MOBILE_POLICY.apply()
	if OS.has_feature("web") and not test_mode:
		# Preserve explicit legacy landing regression harness. Normal launches never bypass the title.
		var query := str(JavaScriptBridge.eval("window.location.search", true)).trim_prefix("?").split("&")
		report_qa = query.has("titleqa=1")
		print("VOID TITLE READY / query=", query, " / QA=", report_qa)
		# QA-only entry to the pixel profile screens (tests/web_pixel_stage.mjs); never writes a save.
		if query.has("profileqa=1"):
			get_tree().call_deferred("change_scene_to_file","res://profile.tscn")
			return
		if query.has("qa=1"):
			if probe() in ["empty","valid"]:
				call_deferred("_launch", probe(), true)
				return
	if ResourceLoader.exists(MENU_FONT_PATH):
		font = load(MENU_FONT_PATH)
	var cfg := ConfigFile.new()
	if not test_mode and FileAccess.file_exists(SETTINGS) and cfg.load(SETTINGS) == OK:
		muted = bool(cfg.get_value("audio","muted",false))
		reduced = bool(cfg.get_value("accessibility","reduced_motion",false))
	save_state = probe() if not test_mode else save_state
	music = AudioStreamPlayer.new()
	music.volume_db = -14.0
	add_child(music)
	get_viewport().size_changed.connect(on_title_resize)
	select_fallback()
	if OS.has_feature("web") and not test_mode:
		call_deferred("request_manifest")
	report()
	queue_redraw()

func select_fallback() -> void:
	var wide := is_wide(get_viewport_rect().size)
	if background == null or wide != background_wide:
		background_wide = wide
		background = load(LANDSCAPE_PATH if wide else PORTRAIT_PATH) as Texture2D
		hq_url = ""
		desired_url = ""
		hq_state = "fallback"
		if asset_job != null:
			asset_job.cancel()
			asset_job = null
		queue_redraw()

func on_title_resize() -> void:
	select_fallback()
	resize_delay = 0.25
	queue_redraw()

func request_manifest() -> void:
	if launching or not is_inside_tree():
		return
	hq_detail = "manifest-request"
	hq_state = "loading"
	manifest_job = WEB_ASSET.request("title-hq/manifest.json","text",12.0)
	hq_elapsed = 0.0
	if manifest_job == null:
		hq_state = "fallback"
		hq_detail = "manifest-init-failed"
	report()

func _poll_hq(dt: float) -> void:
	if launching or not OS.has_feature("web"):
		return
	hq_elapsed += dt
	if manifest_job != null:
		var state := str(manifest_job.status)
		if state == "pending" and hq_elapsed < 13.0:
			return
		if state == "ready":
			var parsed: Variant = JSON.parse_string(str(manifest_job.data))
			manifest_job.cancel()
			manifest_job = null
			if parsed is Dictionary and parsed.get("assets") is Array and not parsed["assets"].is_empty():
				hq_manifest = parsed["assets"]
				hq_detail = "manifest-ready:%d" % hq_manifest.size()
				select_hq()
				report()
				return
			hq_detail = "manifest-invalid"
		else:
			hq_detail = "manifest-error:" + str(manifest_job.error)
			manifest_job.cancel()
			manifest_job = null
		hq_state = "fallback"
		report()
	if asset_job != null:
		var state := str(asset_job.status)
		if state == "pending" and hq_elapsed < 31.0:
			return
		if state == "ready":
			var image := WEB_ASSET.take_image(asset_job)
			asset_job = null
			if image != null and image.get_width() == expected_width and image.get_height() == expected_height:
				_apply_hq_image(image,desired_url)
				return
			hq_detail = "image-decode-or-dimension-error"
		else:
			hq_detail = "image-error:" + str(asset_job.error)
			asset_job.cancel()
			asset_job = null
		hq_state = "fallback"
		report()
	
static func pick_tier(assets: Array, wide: bool, physical: Vector2, limit: int, save_data: bool) -> Dictionary:
	var orientation := "landscape" if wide else "portrait"
	var chosen: Dictionary = {}
	for entry in assets:
		if not entry is Dictionary or entry.get("orientation") != orientation:
			continue
		if not numeric(entry.get("width")) or not numeric(entry.get("height")):
			continue
		var w := int(entry["width"])
		var h := int(entry["height"])
		if w <= 0 or h <= 0 or maxi(w,h) > limit:
			continue
		chosen = entry
		if save_data or (w >= physical.x and h >= physical.y):
			break
	return chosen

func select_hq() -> void:
	if launching or hq_manifest.is_empty() or not OS.has_feature("web"):
		return
	hq_detail = "selecting-tier"
	report()
	# Only a JSON string crosses the bridge. Fall back to the engine viewport,
	# never cast an unvalidated JavaScript value directly into a GDScript float.
	var physical := get_viewport_rect().size
	var save_data := false
	var metrics_json: Variant = JavaScriptBridge.eval("(function(){const c=document.querySelector('canvas');return JSON.stringify({width:c?c.width:0,height:c?c.height:0,saveData:!!(navigator.connection&&navigator.connection.saveData)});})()",true)
	if metrics_json is String:
		var metrics: Variant = JSON.parse_string(metrics_json)
		if metrics is Dictionary:
			if numeric(metrics.get("width")) and numeric(metrics.get("height")):
				if metrics["width"] > 0 and metrics["height"] > 0:
					physical = Vector2(float(metrics["width"]),float(metrics["height"]))
			save_data = metrics.get("saveData",false) == true
	hq_detail = "tier-metrics:" + str(physical)
	report()
	var selected: Dictionary = pick_tier(hq_manifest,background_wide,physical,4096,save_data)
	if selected.is_empty():
		hq_state = "fallback"
		hq_detail = "no-tier:" + str(physical)
		report()
		return
	hq_detail = "tier-selected"
	report()
	var url := str(selected.get("url",""))
	if not url.begins_with("title-hq/title04-") or url.contains("..") or not url.ends_with(".webp"):
		hq_state = "fallback"
		hq_detail = "invalid-asset-url"
		report()
		return
	if url == desired_url and (asset_job != null or hq_url == url):
		hq_detail = "already-requested:" + url
		report()
		return
	if asset_job != null:
		asset_job.cancel()
		asset_job = null
	desired_url = url
	if url == hq_url:
		hq_state = "ready"
		report()
		return
	expected_width = int(selected["width"])
	expected_height = int(selected["height"])
	hq_state = "loading"
	hq_detail = "request:" + url
	asset_job = WEB_ASSET.request(url,"image",30.0)
	hq_elapsed = 0.0
	if asset_job == null:
		hq_state = "fallback"
		hq_detail = "image-init-failed"
	report()

func _apply_hq_image(image: Image, url: String) -> void:
	background = ImageTexture.create_from_image(image)
	hq_url = url
	hq_state = "ready"
	hq_detail = "ready:%dx%d" % [image.get_width(),image.get_height()]
	queue_redraw()
	report()

func report() -> void:
	if report_qa:
		var state := "title:" + save_state + ":" + panel_name
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-game-state',"+JSON.stringify(state)+");window.document.documentElement.setAttribute('data-mobile-profile',"+JSON.stringify("mobile" if mobile_profile else "desktop")+");window.document.documentElement.setAttribute('data-fps-cap',"+JSON.stringify(str(Engine.max_fps))+")", true)
		var taps := []
		var sz := get_viewport_rect().size
		var items := rows()
		for i in range(items.size()):
			var c := menu_rect(i,sz,items.size()).get_center()
			taps.append([items[i],roundi(c.x),roundi(c.y)])
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-title-taps',"+JSON.stringify(JSON.stringify(taps))+")",true)
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-title-hq',"+JSON.stringify(hq_state)+");window.document.documentElement.setAttribute('data-title-asset',"+JSON.stringify(hq_url)+");window.document.documentElement.setAttribute('data-title-hq-detail',"+JSON.stringify(hq_detail)+")",true)

func save_settings() -> void:
	if test_mode:
		return
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("audio","muted",muted)
	cfg.set_value("accessibility","reduced_motion",reduced)
	if cfg.save(SETTINGS) != OK:
		message = "Settings could not be saved."

func rows() -> Array[String]:
	if panel_name == "settings":
		return ["Music: " + ("Off" if muted else "On"), "Motion: " + ("Reduced" if reduced else "Full"), "Language: " + ("한국어" if OPENING_LOCALE.saved_locale()=="ko" else "English"), "Back"]
	if panel_name == "confirm":
		return ["Start New Journey","Back"]
	if panel_name == "recovery":
		return ["Check again","Back"]
	if save_state == "valid":
		return ["Continue","New Journey","Settings"]
	if save_state == "empty":
		return ["New Journey","Settings"]
	return ["Recover Journey","Settings"]

func is_wide(sz: Vector2) -> bool:
	return sz.x / maxf(1.0,sz.y) >= 1.12

## Main menu: centered text rows near the bottom (mockup: last row at 91%, row pitch 8-10% of height).
func menu_px(sz: Vector2) -> int:
	return int(clampf(sz.y*0.034 if is_wide(sz) else sz.x*0.056,18.0,40.0))

func menu_rect(index: int, sz: Vector2, known_count: int = -1) -> Rect2:
	var wide := is_wide(sz)
	if panel_name == "main":
		var rows_n := rows().size() if known_count < 0 else known_count
		var pitch := sz.y*(0.10 if wide else 0.083)
		var last := sz.y*(0.91 if wide else 0.913)
		var cy := last - (rows_n-1-index)*pitch
		var mh := maxf(48.0,pitch*0.86)
		var mw := minf(sz.x*0.84,maxf(240.0,menu_px(sz)*9.0))
		return Rect2(sz.x*0.5-mw/2.0,cy-mh/2.0,mw,mh)
	var center := sz.x * 0.755 if wide else sz.x * 0.5
	var w := minf(390.0,sz.x * (0.38 if wide else 0.78))
	var h := clampf(sz.y*0.065,46.0,62.0)
	var gap := h * 0.19
	var count := rows().size() if known_count < 0 else known_count
	var y := sz.y*0.58 if wide else sz.y*0.69
	if panel_name != "main":
		center = sz.x*0.5
		w = minf(390.0,sz.x*0.80)
		y = sz.y*0.53
		if panel_name == "confirm":
			y = sz.y*0.65
	y = minf(y,sz.y-32-count*(h+gap))
	return Rect2(center-w/2,y+index*(h+gap),w,h)

func hit(p: Vector2) -> int:
	for i in range(rows().size()):
		if menu_rect(i,get_viewport_rect().size).has_point(p):
			return i
	return -1

func switch_panel(next: String) -> void:
	panel_name = next
	focus_index = 0
	hover_index = -1
	press_index = -1
	message = ""
	report()
	queue_redraw()

func refresh() -> void:
	save_state = probe()
	report()
	queue_redraw()

func activate(index: int) -> void:
	var items := rows()
	if launching or index < 0 or index >= items.size():
		return
	var item := items[index]
	if panel_name == "settings":
		if index == 0:
			muted = not muted
			if muted:
				music.stop()
			else:
				unlock_audio()
			save_settings()
		elif index == 1:
			reduced = not reduced
			save_settings()
		elif index == 2:
			OPENING_LOCALE.select_locale("en" if OPENING_LOCALE.saved_locale()=="ko" else "ko",not test_mode)
		else:
			switch_panel("main")
	elif panel_name == "confirm":
		if index == 0:
			if not test_mode:
				_launch("valid",false,true)
		else:
			confirmed_save_hash = ""
			switch_panel("main")
	elif panel_name == "recovery":
		if index == 0:
			refresh()
			if save_state in ["valid","empty"]:
				switch_panel("main")
			else:
				message = "Still unavailable. Your save has not been changed."
		else:
			switch_panel("main")
	else:
		match item:
			"Settings":
				switch_panel("settings")
			"Recover Journey":
				switch_panel("recovery")
			"Continue":
				if not test_mode:
					_launch("valid")
			"New Journey":
				if save_state == "valid":
					confirmed_save_hash = FileAccess.get_sha256(SAVE) if not test_mode else "test"
					switch_panel("confirm")
				elif not test_mode:
					_launch("empty")
	queue_redraw()

func _launch(expected: String, legacy_qa: bool = false, confirmed_new: bool = false) -> void:
	if launching:
		return
	var actual := probe()
	if actual != expected or actual not in ["empty","valid"]:
		save_state = actual
		switch_panel("recovery" if actual not in ["empty","valid"] else "main")
		message = "Save status changed. Please choose again."
		return
	if confirmed_new and (confirmed_save_hash.is_empty() or FileAccess.get_sha256(SAVE) != confirmed_save_hash):
		switch_panel("main")
		message = "Save changed. Please confirm again."
		return
	launching = true
	launch_opening = (actual == "empty" or confirmed_new) and not legacy_qa
	if is_instance_valid(music):
		music.stop()
	# Finish the input dispatch while this scene is still attached to the tree.
	call_deferred("_finish_launch")

func _finish_launch() -> void:
	if not is_inside_tree():
		return
	# Pass confirmation only to the newly instantiated opening; do not touch the save yet.
	var error: Error = ERR_CANT_CREATE
	if launch_opening:
		var packed := load("res://opening.tscn") as PackedScene
		if packed != null:
			var next = packed.instantiate()
			if next != null:
				next.approved_save_hash = confirmed_save_hash if save_state == "valid" else ""
				error = get_tree().change_scene_to_node(next)
				if error != OK:
					next.free()
	else:
		error = get_tree().change_scene_to_file("res://flight.tscn")
	if error != OK:
		launching = false
		message = "Journey could not be opened. Your save is untouched."
		queue_redraw()

func unlock_audio() -> void:
	unlocked = true
	if muted or test_mode or launching or not is_instance_valid(music) or music.playing:
		return
	if music.stream == null:
		music.stream = original_theme()
	music.play()

func original_theme() -> AudioStreamWAV:
	# Original gentle 16-second looping pad and bell motif; no third-party music.
	const RATE := 16000
	const LENGTH := 16
	var notes: Array[float] = [261.6256,329.6276,391.9954,293.6648,349.2282,329.6276,220.0,261.6256]
	var data := PackedByteArray()
	data.resize(RATE*LENGTH*2)
	for i in range(RATE*LENGTH):
		var t := float(i)/RATE
		var step := mini(7,int(t/2.0))
		var local := fmod(t,2.0)
		var f := notes[step]
		var edge := pow(sin(PI*t/LENGTH),2.0)
		var pad := (sin(TAU*65.4064*t)*0.16+sin(TAU*98.0*t)*0.09+sin(TAU*130.8128*t)*0.045)*edge
		var env := pow(sin(PI*local/2.0),2.0)*exp(-local*0.8)
		var bell := (sin(TAU*f*local)*0.20+sin(TAU*f*2.0*local)*0.055+sin(TAU*f*3.0*local)*0.015)*env
		data.encode_s16(i*2,int(clampf(pad+bell,-1,1)*24000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = RATE*LENGTH
	return wav

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(music):
		music.stop()
		pointer_id = -999
		press_index = -1

func _input(event: InputEvent) -> void:
	if launching:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		unlock_audio()
		match event.keycode:
			KEY_UP:
				focus_index = posmod(focus_index-1,rows().size())
			KEY_DOWN, KEY_TAB:
				focus_index = posmod(focus_index+1,rows().size())
			KEY_ENTER, KEY_SPACE:
				activate(focus_index)
			KEY_ESCAPE:
				if panel_name != "main":
					switch_panel("main")
			_:
				return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		hover_index = hit(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		pointer(-2,event.pressed,event.position)
	elif event is InputEventScreenTouch:
		pointer(event.index,event.pressed,event.position)
	queue_redraw()

func pointer(id: int, down: bool, p: Vector2) -> void:
	if down and pointer_id == -999:
		unlock_audio()
		pointer_id = id
		press_index = hit(p)
		if press_index >= 0:
			focus_index = press_index
	elif not down and pointer_id == id:
		var target := hit(p)
		var was := press_index
		pointer_id = -999
		press_index = -1
		if target >= 0 and target == was:
			activate(target)
	get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if manifest_job != null:
		manifest_job.cancel()
	if asset_job != null:
		asset_job.cancel()

func _process(dt: float) -> void:
	_poll_hq(dt)
	if resize_delay >= 0.0:
		resize_delay -= dt
		if resize_delay < 0.0:
			select_hq()
	if not reduced:
		elapsed = fmod(elapsed+dt,120.0)
		queue_redraw()

func cover(tex: Texture2D, sz: Vector2, anchor_y: float = 0.5, anchor_x: float = 0.5) -> void:
	var ts := tex.get_size()
	var factor := maxf(sz.x/ts.x,sz.y/ts.y)
	var d := ts*factor
	# Wider screens crop more from the bottom to keep the wordmark; narrower phones keep
	# more of the left side, where the traveler and ship stand.
	draw_texture_rect(tex,Rect2(Vector2((sz.x-d.x)*anchor_x,(sz.y-d.y)*anchor_y),d),false)

func centered(s: String,r: Rect2,px: int,color: Color) -> void:
	var w := font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	draw_string(font,Vector2(r.get_center().x-w/2,r.get_center().y+px*0.34),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func gradient_quad(r: Rect2, tl: Color, tr: Color, br: Color, bl: Color) -> void:
	draw_polygon(PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]),PackedColorArray([tl,tr,br,bl]))

func shade(sz: Vector2,wide: bool) -> void:
	if wide:
		var a := Color(0.035,0.038,0.09,0.0)
		var b := Color(0.035,0.038,0.09,0.56)
		gradient_quad(Rect2(sz.x*0.42,0,sz.x*0.58,sz.y),a,b,b,a)
	else:
		var a := Color(0.025,0.035,0.08,0.0)
		var b := Color(0.025,0.035,0.08,0.80)
		gradient_quad(Rect2(0,sz.y*0.55,sz.x,sz.y*0.45),a,a,b,b)
		var top := Color(0.045,0.05,0.11,0.52)
		var clear := Color(0.045,0.05,0.11,0.0)
		gradient_quad(Rect2(0,0,sz.x,sz.y*0.32),top,top,clear,clear)

func _draw() -> void:
	var sz := get_viewport_rect().size
	var wide := is_wide(sz)
	if background != null:
		cover(background,sz,0.3,0.5) if wide else cover(background,sz,0.15,0.2)
	if panel_name == "main":
		menu_shade(sz,wide)
	else:
		shade(sz,wide)
	if not reduced:
		# Discrete floating dust, without distorting the original characters or ship.
		for i in range(24):
			var phase := float(i)*0.618
			var x := fposmod(phase+elapsed*0.003*(1+float(i%3)),1.0)*sz.x
			var y := fposmod(phase*2.37-elapsed*0.004,1.0)*sz.y
			var a := 0.13+0.13*sin(phase*TAU+elapsed*0.7)
			draw_circle(Vector2(x,y),1.1+float(i%3)*0.35,Color(1,0.86,0.59,a))
	if panel_name != "main":
		draw_rect(Rect2(Vector2.ZERO,sz),Color(0.035,0.045,0.085,0.90))
		var heading := "Settings" if panel_name == "settings" else ("Start another journey" if panel_name == "confirm" else "Journey recovery")
		centered(heading,Rect2(0,sz.y*0.28,sz.x,50),30,GOLD)
		if panel_name == "confirm":
			centered("Begin again from the opening.",Rect2(0,sz.y*0.39,sz.x,30),17,IVORY)
			centered("Your current journey will be archived.",Rect2(0,sz.y*0.44,sz.x,30),15,IVORY)
			centered("The new journey becomes your active save.",Rect2(0,sz.y*0.49,sz.x,30),15,IVORY)
		elif panel_name == "recovery":
			centered("Save cannot be loaded safely.",Rect2(0,sz.y*0.39,sz.x,30),17,IVORY)
			centered("Your original file has not been modified.",Rect2(0,sz.y*0.44,sz.x,30),15,IVORY)
	var items := rows()
	if panel_name == "main":
		for i in range(items.size()):
			draw_menu_row(items[i],menu_rect(i,sz,items.size()),menu_px(sz),i==(hover_index if hover_index >= 0 else focus_index),i==press_index)
		if not message.is_empty():
			centered(message,Rect2(4,sz.y-30,sz.x-8,25),14,IVORY)
		return
	for i in range(items.size()):
		var r := menu_rect(i,sz,items.size())
		var primary := i==0 and panel_name=="main"
		var highlighted := i==focus_index or i==hover_index
		var fill := Color("#e6c18b") if primary else Color(0.06,0.085,0.15,0.76)
		if primary and highlighted:
			fill = Color("#f7d9a4")
		var style := panel_styles.get_style(fill,GOLD if highlighted else Color("#bca27a"),2 if highlighted else 1,8)
		draw_style_box(style,r)
		centered(items[i],r,21 if primary else 18,INK if primary else IVORY)
	if not message.is_empty():
		centered(message,Rect2(4,sz.y-60,sz.x-8,25),14,IVORY)
	centered("FIRST LIGHT  /  TITLE PREVIEW",Rect2(0,sz.y-28,sz.x,20),10,Color(1,0.92,0.78,0.82))

## A soft floor shade only; the plate stays as bright as the mockup.
func menu_shade(sz: Vector2, wide: bool) -> void:
	var a := Color(0.02,0.025,0.06,0.0)
	var b := Color(0.02,0.025,0.06,0.30 if wide else 0.22)
	gradient_quad(Rect2(0,sz.y*0.62,sz.x,sz.y*0.38),a,a,b,b)

## Four-point star used as the selection marker.
func star(c: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for k in range(8):
		var ang := k*PI/4.0 - PI/2.0
		var rr := r if k%2 == 0 else r*0.28
		pts.append(c+Vector2(cos(ang),sin(ang))*rr)
	draw_colored_polygon(pts,color)

func draw_menu_row(label: String, r: Rect2, px: int, selected: bool, pressed: bool) -> void:
	var size := px+2 if pressed else px
	var w := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var base := Vector2(r.get_center().x-w/2.0,r.get_center().y+size*0.34)
	var ink := Color("#ffe2b0") if selected else Color("#ddd2c4")
	if not selected:
		ink.a = 0.92
	# Shadow and a faint warm glow so the text reads on bright clouds without a box.
	draw_string(font,base+Vector2(0,2),label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(0.03,0.03,0.08,0.75))
	if selected:
		for o in [Vector2(-1,0),Vector2(1,0),Vector2(0,-1),Vector2(0,1)]:
			draw_string(font,base+o*1.5,label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(1,0.78,0.45,0.18))
	draw_string(font,base,label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink)
	if selected:
		var twinkle := 1.0 if reduced else 0.85+0.15*sin(elapsed*2.4)
		var c := Vector2(base.x-size*0.85,r.get_center().y)
		star(c,size*0.62*twinkle,Color(1,0.82,0.52,0.30))
		star(c,size*0.50*twinkle,Color("#ffe2a8"))
