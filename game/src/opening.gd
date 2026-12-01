extends Control
## STEP 02 only: six art plates, independent translated labels, optional OS TTS.
const L = preload("res://src/opening_locale.gd")
const COUNT := 6
const SILENT_SECONDS := 5.0
const MIN_VOICE_SECONDS := 1.0
const VOICE_START_TIMEOUT := 3.0
const VOICE_MAX_SECONDS := 40.0
const HOLD_SECONDS := 1.0
const FADE_OUT_SECONDS := 0.55
const FADE_IN_SECONDS := 0.65
const SKIP_FADE_SECONDS := 0.30
const LOAD_TIMEOUT := 8.0
const SAVE := "user://first_light_v1.json"
var test_mode := false
var index := 0
var elapsed := 0.0
var load_elapsed := 0.0
var playing := false
var fading_out := false
var fade_elapsed := 0.0
var fade_duration := FADE_OUT_SECONDS
var fade_start_alpha := 0.0
var fade_target := 0
var transition: ColorRect
var finished := false
var voice_pending := false
var voice_started := false
var voice_done := false
var utterance := 0
var tts_available := false
var muted := false
var reduced := false
var locale := "en"
var controls_left := 0.0
var hold := 0.0
var pointer_id := -999
var keyboard_hold := false
var textures: Dictionary = {}
var requested: Dictionary = {}
var failed: Dictionary = {}
var plate: TextureRect
var caption: Label
var status: Label
var gradient: TextureRect
var skip_panel: Panel
var skip_label: Label
var progress: ColorRect
var skip_icon: Label
var progress_track: ColorRect
var ui_font: Font
var qa := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	L.install()
	var cfg := ConfigFile.new()
	if not test_mode:
		cfg.load(L.SETTINGS)
		locale = L.saved_locale()
		muted = bool(cfg.get_value("audio","muted",false))
		reduced = bool(cfg.get_value("accessibility","reduced_motion",false))
	L.select_locale(locale,false)
	if not test_mode:
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	if OS.has_feature("web"):
		qa = str(JavaScriptBridge.eval("window.location.search",true)).contains("titleqa=1")
	ui_font = ThemeDB.fallback_font
	if ResourceLoader.exists("res://art/opening/NotoSansKR-Medium.ttf"):
		ui_font = load("res://art/opening/NotoSansKR-Medium.ttf")
	else:
		var system_font := SystemFont.new()
		system_font.font_names = PackedStringArray(["Noto Sans KR","Noto Sans CJK KR","Apple SD Gothic Neo","Malgun Gothic","Arial"])
		system_font.font_weight = 500
		ui_font = system_font
	_build_ui()
	get_viewport().size_changed.connect(_layout)
	tts_available = not test_mode and not muted and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)
	if tts_available:
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_STARTED,_voice_started)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED,_voice_ended)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED,_voice_cancelled)
	_show_scene(0)

func _label() -> Label:
	var node := Label.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font",ui_font)
	node.add_theme_color_override("font_color",Color("#fff8eb"))
	node.add_theme_color_override("font_shadow_color",Color(0,0,0,0.85))
	node.add_theme_constant_override("shadow_offset_x",1)
	node.add_theme_constant_override("shadow_offset_y",2)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(node)
	return node

func _panel() -> ColorRect:
	var node := ColorRect.new()
	node.color = Color(0.025,0.035,0.075,0.82)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	return node

func _build_ui() -> void:
	var bg := _panel()
	bg.color = Color("#101322")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate = TextureRect.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(plate)
	gradient = TextureRect.new()
	gradient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gradient.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var colors := Gradient.new()
	colors.colors = PackedColorArray([Color(0.025,0.035,0.075,0),Color(0.025,0.035,0.075,0.95)])
	var tex := GradientTexture2D.new()
	tex.gradient = colors
	tex.width = 16
	tex.height = 256
	tex.fill_from = Vector2(0,0)
	tex.fill_to = Vector2(0,1)
	gradient.texture = tex
	add_child(gradient)
	caption = _label()
	# This single full-frame layer fades artwork, gradient and subtitle together.
	transition = _panel()
	transition.color = Color("#101322")
	transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	status = _label()
	skip_panel = Panel.new()
	skip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.05,0.10,0.76)
	style.border_color = Color(0.90,0.76,0.55,0.36)
	style.set_border_width_all(1)
	style.set_corner_radius_all(25)
	skip_panel.add_theme_stylebox_override("panel",style)
	add_child(skip_panel)
	progress_track = _panel()
	progress_track.color = Color(1,1,1,0.15)
	progress = _panel()
	progress.color = Color("#e6c18b")
	skip_icon = _label()
	skip_icon.text = "»"
	skip_icon.add_theme_color_override("font_color",Color("#e6c18b"))
	skip_label = _label()
	_layout()

func _layout() -> void:
	var sz := get_viewport_rect().size
	var wide := sz.x / maxf(sz.y,1.0) >= 1.12
	plate.position = Vector2.ZERO
	plate.size = sz if wide else Vector2(sz.x,sz.y*0.70)
	gradient.position = Vector2(0,sz.y*0.62)
	gradient.size = Vector2(sz.x,sz.y*0.38)
	var px := int(clampf(sz.y*0.037,22,34)) if wide else 22
	caption.add_theme_font_size_override("font_size",px)
	caption.add_theme_constant_override("line_spacing",int(px*0.35))
	caption.position = Vector2(sz.x*0.07,sz.y*0.72 if wide else sz.y*0.61)
	caption.size = Vector2(sz.x*0.86,sz.y*0.22 if wide else sz.y*0.33)
	status.add_theme_font_size_override("font_size",18)
	status.position = Vector2(0,sz.y*0.42)
	status.size = Vector2(sz.x,50)
	var button_width := minf(208,sz.x*0.49)
	skip_panel.position = Vector2(sz.x-button_width-14,14)
	skip_panel.size = Vector2(button_width,50)
	skip_icon.position = skip_panel.position+Vector2(8,0)
	skip_icon.size = Vector2(28,46)
	skip_icon.add_theme_font_size_override("font_size",22)
	skip_label.position = skip_panel.position+Vector2(36,0)
	skip_label.size = Vector2(button_width-48,44)
	skip_label.add_theme_font_size_override("font_size",15)
	progress_track.position = skip_panel.position+Vector2(40,40)
	progress_track.size = Vector2(button_width-56,2)
	progress.position = progress_track.position
	progress.size = Vector2(progress_track.size.x*clampf(hold/HOLD_SECONDS,0,1),2)

func _refresh_controls() -> void:
	var shown := controls_left > 0.0 or pointer_id != -999 or keyboard_hold
	skip_panel.visible = shown
	skip_label.visible = shown
	progress.visible = shown
	progress_track.visible = shown
	skip_icon.visible = shown
	skip_label.text = tr("OPENING_SKIP")
	progress.size.x = progress_track.size.x*clampf(hold/HOLD_SECONDS,0,1)

func _request_art(n: int) -> void:
	if n >= COUNT or requested.has(n) or textures.has(n):
		return
	requested[n] = true
	if test_mode:
		failed[n] = true
		return
	var name := "op-%02d.webp" % (n+1)
	if OS.has_feature("web"):
		var req := HTTPRequest.new()
		req.timeout = LOAD_TIMEOUT
		req.body_size_limit = 10*1024*1024
		add_child(req)
		req.request_completed.connect(_art_received.bind(n,req))
		var base := str(JavaScriptBridge.eval("new URL('opening/',window.location.href).href",true))
		if req.request(base+name) != OK:
			req.queue_free()
			failed[n] = true
	else:
		var path := "res://art/opening/"+name
		if ResourceLoader.exists(path):
			var texture := load(path) as Texture2D
			if texture != null:
				textures[n] = texture
				return
		failed[n] = true

func _art_received(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, n: int, req: HTTPRequest) -> void:
	req.queue_free()
	if finished or n < index:
		return
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		var img := Image.new()
		if img.load_webp_from_buffer(body) == OK:
			textures[n] = ImageTexture.create_from_image(img)
			# Never hard-cut late artwork into a playing fallback scene.
			return
	failed[n] = true

func _show_scene(n: int) -> void:
	if finished:
		return
	_stop_voice()
	index = n
	fading_out = false
	fade_elapsed = 0.0
	transition.color.a = 0.0 if reduced else 1.0
	elapsed = 0
	load_elapsed = 0
	playing = false
	voice_done = false
	caption.text = ""
	plate.texture = null
	for key in textures.keys():
		if int(key) < index:
			textures.erase(key)
	status.text = tr("OPENING_LOADING")
	status.show()
	_request_art(index)
	_request_art(index+1)
	_refresh_controls()
	_report()

func _begin_playback() -> void:
	if playing or finished:
		return
	playing = true
	elapsed = 0
	status.hide()
	if textures.has(index):
		plate.texture = textures[index]
	caption.text = tr(L.KEYS[index])
	caption.modulate.a = 1.0
	transition.color.a = 0.0 if reduced else 1.0
	_start_voice()
	_report()

func _start_voice() -> void:
	voice_pending = false
	voice_started = false
	voice_done = false
	if not tts_available:
		return
	var voices := DisplayServer.tts_get_voices_for_language(locale)
	if voices.is_empty():
		return
	utterance += 1
	voice_pending = true
	DisplayServer.tts_speak(caption.text,voices[0],80,1.0,0.94,utterance,true)

func _stop_voice() -> void:
	utterance += 1
	voice_pending = false
	voice_started = false
	if tts_available:
		DisplayServer.tts_stop()

func _voice_started(id: int) -> void:
	if id == utterance and voice_pending:
		voice_started = true
func _voice_ended(id: int) -> void:
	if id == utterance and voice_pending:
		voice_pending = false
		voice_done = true
func _voice_cancelled(id: int) -> void:
	if id == utterance and voice_pending:
		voice_pending = false

func _switch_language() -> void:
	locale = "en" if locale == "ko" else "ko"
	L.select_locale(locale,not test_mode)
	if playing:
		_stop_voice()
		caption.text = tr(L.KEYS[index])
		elapsed = 0
		_start_voice()
	else:
		status.text = tr("OPENING_LOADING")
	_refresh_controls()
	_report()

func _process(dt: float) -> void:
	if finished:
		return
	controls_left = maxf(0,controls_left-dt)
	if pointer_id != -999 or keyboard_hold:
		hold += dt
		if hold >= HOLD_SECONDS:
			pointer_id = -999
			keyboard_hold = false
			hold = 0.0
			controls_left = 0.0
			_begin_exit()
			return
	_refresh_controls()
	if fading_out:
		fade_elapsed += dt
		var ratio := clampf(fade_elapsed/fade_duration,0.0,1.0)
		transition.color.a = lerpf(fade_start_alpha,1.0,smoothstep(0.0,1.0,ratio))
		if ratio >= 1.0:
			fading_out = false
			if fade_target >= COUNT:
				_finish()
			else:
				_show_scene(fade_target)
		return
	if not playing:
		load_elapsed += dt
		if textures.has(index) or failed.has(index) or load_elapsed >= LOAD_TIMEOUT:
			_begin_playback()
		return
	elapsed += dt
	if not reduced:
		transition.color.a = 1.0-smoothstep(0.0,1.0,clampf(elapsed/FADE_IN_SECONDS,0.0,1.0))
	if voice_pending and ((not voice_started and elapsed >= VOICE_START_TIMEOUT) or elapsed >= VOICE_MAX_SECONDS):
		_stop_voice()
	if pointer_id != -999 or keyboard_hold:
		return
	if voice_done and elapsed >= MIN_VOICE_SECONDS:
		_advance()
	elif not voice_pending and elapsed >= SILENT_SECONDS:
		_advance()

func _advance() -> void:
	if fading_out or finished:
		return
	_begin_fade(index+1,FADE_OUT_SECONDS)

func _begin_exit() -> void:
	if finished:
		return
	_stop_voice()
	_begin_fade(COUNT,SKIP_FADE_SECONDS)

func _begin_fade(target: int, seconds: float) -> void:
	if reduced:
		if target >= COUNT:
			_finish()
		else:
			_show_scene(target)
		return
	fade_target = target
	fade_elapsed = 0.0
	fade_duration = seconds
	fade_start_alpha = transition.color.a
	fading_out = true
	status.hide()

func _finish() -> void:
	if finished:
		return
	finished = true
	_stop_voice()
	_report()
	if not test_mode:
		call_deferred("_exit_opening")

func _exit_opening() -> void:
	if not is_inside_tree():
		return
	# STEP 03 is not implemented yet; both completion paths use the current flight bridge.
	# If a save appeared during the opening, return to title instead of touching it.
	var path := "res://title.tscn" if FileAccess.file_exists(SAVE) else "res://flight.tscn"
	if get_tree().change_scene_to_file(path) != OK:
		status.text = tr("OPENING_ERROR")
		status.show()

func _report() -> void:
	if qa:
		var state := "opening:%d:%s:%s" % [index+1,locale,"finished" if finished else ("playing" if playing else "loading")]
		JavaScriptBridge.eval("document.documentElement.setAttribute('data-game-state',"+JSON.stringify(state)+")",true)

func _pointer(id: int, down: bool, pos: Vector2) -> void:
	if down:
		var was_visible := skip_panel.visible
		controls_left = 5.0
		if was_visible and pointer_id == -999 and skip_panel.get_rect().has_point(pos):
			pointer_id = id
			hold = 0.0
	elif id == pointer_id:
		pointer_id = -999
		hold = 0
	_refresh_controls()
	get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if finished:
		return
	if event is InputEventScreenTouch:
		_pointer(event.index,event.pressed,event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		_pointer(-2,event.pressed,event.position)
	elif event is InputEventScreenDrag and event.index == pointer_id:
		if not skip_panel.get_rect().has_point(event.position):
			pointer_id = -999
			hold = 0
	elif event is InputEventMouseMotion and pointer_id == -2:
		if not skip_panel.get_rect().has_point(event.position):
			pointer_id = -999
			hold = 0
	elif event is InputEventKey and not event.echo:
		if event.keycode == KEY_ESCAPE:
			controls_left = 5.0
			keyboard_hold = event.pressed
			hold = 0
			get_viewport().set_input_as_handled()
		elif event.pressed:
			controls_left = 5.0
	_refresh_controls()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pointer_id = -999
		keyboard_hold = false
		hold = 0
		if voice_pending:
			_stop_voice()

func _exit_tree() -> void:
	_stop_voice()
	if tts_available:
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_STARTED,Callable())
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED,Callable())
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED,Callable())
