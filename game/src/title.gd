extends Control
## Trial wallpaper 03 has a baked wordmark; B-3 artwork is retained in the repository.
const LANDSCAPE = preload("res://art/title/variant3-landscape.webp")
const PORTRAIT = preload("res://art/title/variant3-portrait.webp")
var hq_texture: ImageTexture
var hq_key: String = ""
var hq_request: HTTPRequest
var hq_generation: int = 0
var hq_attempted: String = ""
var hq_status: String = "fallback"
var hq_start_ms: int = 0
const SAVE = "user://first_light_v1.json"
const SETTINGS = "user://title_settings.cfg"
const GOLD = Color("#ffe0a6")
const IVORY = Color("#fff3d9")
const INK = Color("#172039")
var font: Font = ThemeDB.fallback_font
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
	if OS.has_feature("web") and not test_mode:
		# Preserve explicit legacy landing regression harness. Normal launches never bypass the title.
		var query := str(JavaScriptBridge.eval("window.location.search", true)).trim_prefix("?").split("&")
		report_qa = query.has("titleqa=1")
		print("VOID TITLE READY / query=", query, " / QA=", report_qa)
		if query.has("qa=1"):
			if probe() in ["empty","valid"]:
				call_deferred("_launch", probe())
				return
	var cfg := ConfigFile.new()
	if not test_mode and FileAccess.file_exists(SETTINGS) and cfg.load(SETTINGS) == OK:
		muted = bool(cfg.get_value("audio","muted",false))
		reduced = bool(cfg.get_value("accessibility","reduced_motion",false))
	save_state = probe() if not test_mode else save_state
	music = AudioStreamPlayer.new()
	music.volume_db = -14.0
	add_child(music)
	get_viewport().size_changed.connect(_title_resized)
	if OS.has_feature("web") and not test_mode:
		call_deferred("_request_hq")
	report()
	queue_redraw()

func _title_resized() -> void:
	queue_redraw()
	if OS.has_feature("web") and not test_mode:
		call_deferred("_request_hq")

static func quality_key(physical: Vector2, wide: bool) -> String:
	if wide:
		return "desktop" if physical.x > 2560.0 or physical.y > 1440.0 else "desktop-2k"
	return "mobile" if physical.x > 768.0 or physical.y > 1366.0 else "mobile-1x"

func _request_hq() -> void:
	if launching or not is_inside_tree():
		return
	var sz := get_viewport_rect().size
	var physical := Vector2(get_window().size)
	var key := quality_key(physical,is_wide(sz))
	if key == hq_attempted:
		return
	hq_attempted = key
	hq_key = key
	hq_texture = null
	hq_status = "loading"
	hq_generation += 1
	var generation := hq_generation
	if is_instance_valid(hq_request):
		hq_request.cancel_request()
		hq_request.queue_free()
	hq_request = HTTPRequest.new()
	hq_request.timeout = 35.0
	hq_request.body_size_limit = 12000000
	add_child(hq_request)
	var base := str(JavaScriptBridge.eval("new URL('.',window.location.href).href",true))
	var asset_version := str(JavaScriptBridge.eval("(()=>{let s=[...document.scripts].find(s=>/game-[a-f0-9]+[.]js$/.test(s.src));return s?s.src.match(/game-([a-f0-9]+)[.]js$/)[1]:''})()",true))
	if asset_version.is_empty() or asset_version == "<null>":
		hq_status = "fallback"
		return
	hq_start_ms = Time.get_ticks_msec()
	hq_request.request_completed.connect(_hq_finished.bind(generation,key))
	var err := hq_request.request(base+"title-hq/"+asset_version+"/"+key+".webp")
	if err != OK:
		hq_status = "fallback"
	report()

func _hq_finished(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, generation: int, key: String) -> void:
	if generation != hq_generation or launching:
		return
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		var im := Image.new()
		if im.load_webp_from_buffer(body) == OK:
			hq_texture = ImageTexture.create_from_image(im)
			hq_status = "ready"
			print("TITLE HQ ",key," ",im.get_size()," bytes=",body.size()," ms=",Time.get_ticks_msec()-hq_start_ms)
		else:
			hq_status = "fallback"
	else:
		hq_status = "fallback"
	report()
	queue_redraw()

func report() -> void:
	if report_qa:
		var state := "title:" + save_state + ":" + panel_name
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-game-state',"+JSON.stringify(state)+")", true)
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-title-quality',"+JSON.stringify(hq_status+":"+hq_key)+")",true)

func save_settings() -> void:
	if test_mode:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("audio","muted",muted)
	cfg.set_value("accessibility","reduced_motion",reduced)
	if cfg.save(SETTINGS) != OK:
		message = "Settings could not be saved."

func rows() -> Array[String]:
	if panel_name == "settings":
		return ["Music: " + ("Off" if muted else "On"), "Motion: " + ("Reduced" if reduced else "Full"), "Back"]
	if panel_name == "confirm":
		return ["Back"]
	if panel_name == "recovery":
		return ["Check again","Back"]
	if save_state == "valid":
		return ["Continue","New Journey","Settings"]
	if save_state == "empty":
		return ["New Journey","Settings"]
	return ["Recover Journey","Settings"]

func is_wide(sz: Vector2) -> bool:
	return sz.x / maxf(1.0,sz.y) >= 1.12

func menu_rect(index: int, sz: Vector2) -> Rect2:
	var wide := is_wide(sz)
	var center := sz.x * 0.755 if wide else sz.x * 0.5
	var w := minf(390.0,sz.x * (0.38 if wide else 0.78))
	var h := clampf(sz.y*0.065,46.0,62.0)
	var gap := h * 0.19
	var count := rows().size()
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
		else:
			switch_panel("main")
	elif panel_name == "confirm":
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
					# Independent save slots not yet approved or implemented: preserve original.
					switch_panel("confirm")
				elif not test_mode:
					_launch("empty")
	queue_redraw()

func _launch(expected: String) -> void:
	if launching:
		return
	var actual := probe()
	if actual != expected or actual not in ["empty","valid"]:
		save_state = actual
		switch_panel("recovery" if actual not in ["empty","valid"] else "main")
		message = "Save status changed. Please choose again."
		return
	launching = true
	if is_instance_valid(music):
		music.stop()
	# Finish the input dispatch while this scene is still attached to the tree.
	call_deferred("_finish_launch")

func _finish_launch() -> void:
	if not is_inside_tree():
		return
	# STEP 02 is locked. Bridge only to the existing flight baseline; no opening or world changes.
	var error := get_tree().change_scene_to_file("res://flight.tscn")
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

func _process(dt: float) -> void:
	if not reduced:
		elapsed = fmod(elapsed+dt,120.0)
		queue_redraw()

func cover(tex: Texture2D, sz: Vector2) -> void:
	var ts := tex.get_size()
	var factor := maxf(sz.x/ts.x,sz.y/ts.y)
	var d := ts*factor
	draw_texture_rect(tex,Rect2((sz-d)/2.0,d),false)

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
	var background: Texture2D = LANDSCAPE if wide else PORTRAIT
	if is_instance_valid(hq_texture) and hq_key.begins_with("desktop") == wide:
		background = hq_texture
	cover(background,sz)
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
			centered("Your existing journey is protected.",Rect2(0,sz.y*0.39,sz.x,30),17,IVORY)
			centered("Separate save slots are not available yet.",Rect2(0,sz.y*0.44,sz.x,30),15,IVORY)
			centered("Continue it from the title menu.",Rect2(0,sz.y*0.49,sz.x,30),15,IVORY)
		elif panel_name == "recovery":
			centered("Save cannot be loaded safely.",Rect2(0,sz.y*0.39,sz.x,30),17,IVORY)
			centered("Your original file has not been modified.",Rect2(0,sz.y*0.44,sz.x,30),15,IVORY)
	for i in range(rows().size()):
		var r := menu_rect(i,sz)
		var primary := i==0 and panel_name=="main"
		var highlighted := i==focus_index or i==hover_index
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#e6c18b") if primary else Color(0.06,0.085,0.15,0.76)
		if primary and highlighted:
			style.bg_color = Color("#f7d9a4")
		style.border_color = GOLD if highlighted else Color("#bca27a")
		style.set_border_width_all(2 if highlighted else 1)
		style.set_corner_radius_all(8)
		draw_style_box(style,r)
		centered(rows()[i],r,21 if primary else 18,INK if primary else IVORY)
	if not message.is_empty():
		centered(message,Rect2(4,sz.y-60,sz.x-8,25),14,IVORY)
	centered("FIRST LIGHT  /  TITLE PREVIEW",Rect2(0,sz.y-28,sz.x,20),10,Color(1,0.92,0.78,0.82))
