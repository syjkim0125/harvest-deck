extends Control
## Trial wallpaper 03 has a baked wordmark; B-3 artwork is retained in the repository.
const LANDSCAPE_PATH = "res://art/title/variant3-landscape.webp"
const PORTRAIT_PATH = "res://art/title/variant3-portrait.webp"
var background: Texture2D
var background_wide: bool = false
var asset_request: HTTPRequest
var manifest_request: HTTPRequest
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
const OPENING_LOCALE = preload("res://src/opening_locale.gd")
var hq_detail := "initial"
var hq_decode_callback: JavaScriptObject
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
				call_deferred("_launch", probe(), true)
				return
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
		if is_instance_valid(asset_request):
			asset_request.cancel_request()
		queue_redraw()

func on_title_resize() -> void:
	select_fallback()
	resize_delay = 0.25
	queue_redraw()

func absolute_url(relative: String) -> String:
	return str(JavaScriptBridge.eval("new URL("+JSON.stringify(relative)+",window.location.href).href",true))

func request_manifest() -> void:
	if launching or not is_inside_tree():
		return
	manifest_request = HTTPRequest.new()
	manifest_request.timeout = 12.0
	add_child(manifest_request)
	manifest_request.request_completed.connect(on_manifest)
	if manifest_request.request(absolute_url("title-hq/manifest.json")) != OK:
		hq_state = "fallback"
		report()

func on_manifest(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if launching:
		return
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		hq_detail = "manifest:%d:%d" % [result,code]
		report()
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if parsed is Dictionary and parsed.get("assets") is Array:
		hq_manifest = parsed["assets"]
		select_hq()

static func pick_tier(assets: Array, wide: bool, physical: Vector2, limit: int, save_data: bool) -> Dictionary:
	var orientation := "landscape" if wide else "portrait"
	var chosen: Dictionary = {}
	for entry in assets:
		if not entry is Dictionary or entry.get("orientation") != orientation:
			continue
		var w := int(entry.get("width",0))
		var h := int(entry.get("height",0))
		if w <= 0 or h <= 0 or maxi(w,h) > limit:
			continue
		chosen = entry
		if save_data or (w >= physical.x and h >= physical.y):
			break
	return chosen

func select_hq() -> void:
	if launching or hq_manifest.is_empty() or not OS.has_feature("web"):
		return
	var physical := Vector2(
		float(JavaScriptBridge.eval("document.querySelector('canvas').width",true)),
		float(JavaScriptBridge.eval("document.querySelector('canvas').height",true)))
	var limit := int(JavaScriptBridge.eval("(function(){var c=document.querySelector('canvas');var g=c.getContext('webgl2');return g?g.getParameter(g.MAX_TEXTURE_SIZE):2048})()",true))
	var save_data: bool = JavaScriptBridge.eval("!!(navigator.connection && navigator.connection.saveData)",true) == true
	var selected := pick_tier(hq_manifest,background_wide,physical,maxi(1,limit),save_data)
	if selected.is_empty():
		hq_detail = "no-tier:%s:%d" % [str(physical),limit]
		report()
		return
	var url := str(selected.get("url",""))
	if not url.begins_with("title-hq/title03-") or url.contains("..") or not url.ends_with(".webp"):
		return
	if url == desired_url:
		return
	if is_instance_valid(asset_request):
		asset_request.cancel_request()
		asset_request.queue_free()
	desired_url = url
	if url == hq_url:
		hq_state = "ready"
		return
	asset_request = HTTPRequest.new()
	asset_request.timeout = 30.0
	asset_request.body_size_limit = 24*1024*1024
	add_child(asset_request)
	asset_request.request_completed.connect(on_hq.bind(url,selected))
	hq_state = "loading"
	hq_detail = "request:" + url
	report()
	if asset_request.request(absolute_url(url)) != OK:
		hq_state = "fallback"
		report()

func on_hq(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, url: String, selected: Dictionary) -> void:
	if launching or url != desired_url:
		return
	hq_state = "fallback"
	hq_detail = "http:%d:%d:%d" % [result,code,body.size()]
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		var image := Image.new()
		var decoded := image.load_webp_from_buffer(body)
		if decoded == OK and image.get_width() == int(selected["width"]) and image.get_height() == int(selected["height"]):
			_apply_hq_image(image,url)
			return
		hq_detail = "webp-decode:%d" % decoded
		# Independent browser decoder fallback for the same verified derivative.
		hq_decode_callback = JavaScriptBridge.create_callback(_on_browser_hq)
		JavaScriptBridge.eval("window.__vcDecodeTitle = function(url,w,h,done){fetch(url).then(r=>{if(!r.ok)throw Error('HTTP '+r.status);return r.blob()}).then(b=>createImageBitmap(b)).then(im=>{if(im.width!==w||im.height!==h){im.close();throw Error('dimensions')}const c=document.createElement('canvas');c.width=w;c.height=h;const ctx=c.getContext('2d',{willReadFrequently:true});ctx.drawImage(im,0,0);im.close();return ctx.getImageData(0,0,w,h).data}).then(data=>done(url,w,h,new Uint8Array(data.buffer))).catch(e=>done(url,0,0,String(e)));}",true)
		hq_state = "loading"
		JavaScriptBridge.get_interface("window").__vcDecodeTitle(absolute_url(url),int(selected["width"]),int(selected["height"]),hq_decode_callback)
	queue_redraw()
	report()

func _on_browser_hq(args: Array) -> void:
	if launching or args.size()!=4 or str(args[0]) != absolute_url(desired_url):
		return
	var w := int(args[1])
	var h := int(args[2])
	hq_state = "fallback"
	if w>0 and h>0:
		var rgba := JavaScriptBridge.js_buffer_to_packed_byte_array(args[3])
		if rgba.size()==w*h*4:
			var image := Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,rgba)
			if image != null:
				_apply_hq_image(image,desired_url)
				return
	hq_detail = "browser-decode-failed"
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
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-game-state',"+JSON.stringify(state)+")", true)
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
		elif index == 2:
			OPENING_LOCALE.select_locale("en" if OPENING_LOCALE.saved_locale()=="ko" else "ko",not test_mode)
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

func _launch(expected: String, legacy_qa: bool = false) -> void:
	if launching:
		return
	var actual := probe()
	if actual != expected or actual not in ["empty","valid"]:
		save_state = actual
		switch_panel("recovery" if actual not in ["empty","valid"] else "main")
		message = "Save status changed. Please choose again."
		return
	launching = true
	launch_opening = actual == "empty" and not legacy_qa
	if is_instance_valid(music):
		music.stop()
	# Finish the input dispatch while this scene is still attached to the tree.
	call_deferred("_finish_launch")

func _finish_launch() -> void:
	if not is_inside_tree():
		return
	# New journeys show the opening; Continue and legacy QA retain flight.
	var error := get_tree().change_scene_to_file("res://opening.tscn" if launch_opening else "res://flight.tscn")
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
	if resize_delay >= 0.0:
		resize_delay -= dt
		if resize_delay < 0.0:
			select_hq()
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
	if report_qa:
		report()
	var sz := get_viewport_rect().size
	var wide := is_wide(sz)
	if background != null:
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
