extends Control
## STEP 02 only: six art plates, independent translated labels, optional OS TTS.
const L = preload("res://src/opening_locale.gd")
const WEB_ASSET = preload("res://src/web_asset.gd")
var web_jobs: Dictionary = {}
const UI = preload("res://src/ui/opening_style.gd")
const SKIP_CUE = preload("res://src/ui/cinematic_skip.gd")
const COUNT := 6
const SILENT_SECONDS := 5.0
const MIN_VOICE_SECONDS := 1.0
const VOICE_START_TIMEOUT := 3.0
const VOICE_MAX_SECONDS := 40.0
const HOLD_SECONDS := UI.HOLD_SECONDS
const FADE_OUT_SECONDS := UI.FADE_OUT_SECONDS
const FADE_IN_SECONDS := UI.FADE_IN_SECONDS
const SKIP_FADE_SECONDS := UI.SKIP_EXIT_SECONDS
const LOAD_TIMEOUT := 8.0
const SAVE := "user://first_light_v1.json"
const ARCHIVE = preload("res://src/journey_archive.gd")
var approved_save_hash := ""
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
var pointer_start := Vector2.ZERO
const HOLD_SLOP := 40.0
var keyboard_hold := false
var textures: Dictionary = {}
var requested: Dictionary = {}
var failed: Dictionary = {}
var plate: TextureRect
var caption: Label
var status: Label
var gradient: TextureRect
var caption_box: ColorRect
const SUBTITLE_GLOW = preload("res://src/ui/subtitle_glow.gdshader")
var skip_panel: SKIP_CUE
var cue_opacity := 0.0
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
	node.add_theme_color_override("font_color",UI.IVORY)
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
	bg.color = UI.INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate = TextureRect.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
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
	# Subtitle sits on a translucent box over full-bleed art (user request 2026-12-07).
	caption_box = ColorRect.new()
	caption_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glow := ShaderMaterial.new()
	glow.shader = SUBTITLE_GLOW
	caption_box.material = glow
	add_child(caption_box)
	caption = _label()
	# This single full-frame layer fades artwork, gradient and subtitle together.
	transition = _panel()
	transition.color = UI.INK
	transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	status = _label()
	skip_panel = SKIP_CUE.new()
	skip_panel.caption_font = ui_font
	add_child(skip_panel)
	_layout()

func _layout() -> void:
	var sz := get_viewport_rect().size
	var wide := sz.x / maxf(sz.y,1.0) >= 1.12
	# Full-bleed art: the plate covers the whole screen and is cropped, never letterboxed.
	plate.position = Vector2.ZERO
	plate.size = sz
	# A soft floor shade keeps the subtitle box readable on bright plates.
	gradient.position = Vector2(0,sz.y*0.70)
	gradient.size = Vector2(sz.x,sz.y*0.30)
	gradient.modulate.a = 0.55
	var px := int(clampf(sz.y*0.034,20,30)) if wide else 19
	caption.add_theme_font_size_override("font_size",px)
	caption.add_theme_constant_override("line_spacing",int(px*0.30))
	var box_w := minf(sz.x-2.0*UI.EDGE_MARGIN,760.0)
	var pad := Vector2(18,10)
	caption.size = Vector2(box_w-2.0*pad.x,0)
	caption.position = Vector2((sz.x-box_w)*0.5+pad.x,0)
	var lines := _caption_lines(px,caption.size.x)
	var text_h := 0.0
	for line in lines:
		text_h += line.y
	var spacing := float(caption.get_theme_constant("line_spacing"))
	text_h += spacing*maxf(lines.size()-1,0)
	var bottom := sz.y - (sz.y*0.06 if wide else sz.y*0.08)
	caption.size.y = text_h
	caption.position.y = bottom - pad.y - text_h
	# Backing hugs each line: width follows that line, ends feather out softly.
	caption_box.position = Vector2.ZERO
	caption_box.size = sz
	var glow := caption_box.material as ShaderMaterial
	glow.set_shader_parameter("area_size",sz)
	glow.set_shader_parameter("feather",Vector2(px*1.7,px*0.8))
	var y := caption.position.y
	var center_x := caption.position.x + caption.size.x*0.5
	for i in range(4):
		var r := Vector4.ZERO
		if i < lines.size():
			var line: Vector2 = lines[i]
			var half := line.x*0.5 + px*0.45
			r = Vector4(center_x-half,y+px*0.12,center_x+half,y+line.y-px*0.12)
			y += line.y + spacing
		glow.set_shader_parameter("line%d" % i,r)
	glow.set_shader_parameter("line_count",mini(lines.size(),4))
	caption_box.visible = not caption.text.is_empty()
	status.add_theme_font_size_override("font_size",18)
	status.position = Vector2(0,sz.y*0.42)
	status.size = Vector2(sz.x,50)
	var button_width := minf(236.0,sz.x*0.70)
	skip_panel.position = Vector2(sz.x-button_width-UI.EDGE_MARGIN,UI.EDGE_MARGIN)
	skip_panel.size = Vector2(button_width,UI.MIN_TOUCH+4.0)

## Width and height of each wrapped subtitle line, shaped like the Label shapes it.
func _caption_lines(px: int, width: float) -> Array:
	var out := []
	if caption.text.is_empty():
		return out
	var para := TextParagraph.new()
	para.width = width
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	para.add_string(caption.text,ui_font,px)
	for i in range(para.get_line_count()):
		out.append(para.get_line_size(i))
	return out

func _refresh_controls(dt: float = 0.0) -> void:
	var shown := not finished and (controls_left > 0.0 or pointer_id != -999 or keyboard_hold)
	# Input reveal is immediate; visibility opacity eases without moving the touch target.
	if reduced:
		cue_opacity = 1.0 if shown else 0.0
	elif dt > 0.0:
		cue_opacity = move_toward(cue_opacity,1.0 if shown else 0.0,dt/UI.REVEAL_SECONDS)
	var next_visible := shown or cue_opacity > 0.0
	if skip_panel.visible != next_visible:
		skip_panel.visible = next_visible
	skip_panel.update_cue(tr("OPENING_SKIP"),hold/HOLD_SECONDS,cue_opacity)

func _request_art(n: int) -> void:
	if n >= COUNT or requested.has(n) or textures.has(n):
		return
	requested[n] = true
	if test_mode:
		failed[n] = true
		return
	var name := "op-%02d.webp" % (n+1)
	if OS.has_feature("web"):
		var job := WEB_ASSET.request("opening/"+name,"image",LOAD_TIMEOUT)
		if job == null:
			failed[n] = true
		else:
			web_jobs[n] = job
	else:
		var path := "res://art/opening/"+name
		if ResourceLoader.exists(path):
			var texture := load(path) as Texture2D
			if texture != null:
				textures[n] = texture
				return
		failed[n] = true

func _poll_web_art() -> void:
	for key in web_jobs.keys():
		var n := int(key)
		var job: WEB_ASSET.Job = web_jobs[key]
		if n < index or finished:
			job.cancel()
			web_jobs.erase(key)
			continue
		var state := str(job.status)
		if state == "pending":
			if n == index and load_elapsed >= LOAD_TIMEOUT:
				job.cancel()
				web_jobs.erase(key)
				failed[n] = true
			continue
		web_jobs.erase(key)
		if state == "ready":
			var img := WEB_ASSET.take_image(job)
			if img != null:
				textures[n] = ImageTexture.create_from_image(img)
				continue
		failed[n] = true
		print("Opening asset failed: ",n+1," ",job.error)
		job.cancel()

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
	_layout()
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
	_layout()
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
		_layout()
		elapsed = 0
		_start_voice()
	else:
		status.text = tr("OPENING_LOADING")
	_refresh_controls()
	_report()

func _process(dt: float) -> void:
	if finished:
		return
	_poll_web_art()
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
	_refresh_controls(dt)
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
	if not reduced and transition.color.a > 0.0:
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
	# STEP 03/04 (DEV-016): the start profile scene confirms the voyage and owns the save hand-off.
	if approved_save_hash.is_empty() and FileAccess.file_exists(SAVE):
		get_tree().change_scene_to_file("res://title.tscn")
		return
	var packed := load("res://profile.tscn") as PackedScene
	var next = packed.instantiate() if packed != null else null
	if next == null:
		status.text = tr("OPENING_ERROR")
		status.show()
		return
	next.approved_save_hash = approved_save_hash
	if get_tree().change_scene_to_node(next) != OK:
		next.free()
		status.text = tr("OPENING_ERROR")
		status.show()

func _report() -> void:
	if qa:
		var state := "opening:%d:%s:%s" % [index+1,locale,"finished" if finished else ("playing" if playing else "loading")]
		JavaScriptBridge.eval("document.documentElement.setAttribute('data-game-state',"+JSON.stringify(state)+");document.documentElement.setAttribute('data-opening-art',"+JSON.stringify("ready" if plate != null and plate.texture != null else "missing")+");document.documentElement.setAttribute('data-opening-textures',"+JSON.stringify(str(textures.size()))+");document.documentElement.setAttribute('data-opening-jobs',"+JSON.stringify(str(web_jobs.size()))+")",true)

func _pointer(id: int, down: bool, pos: Vector2) -> void:
	if down:
		# Hold anywhere on screen to skip; a short tap only reveals the cue.
		controls_left = 5.0
		if pointer_id == -999:
			pointer_id = id
			pointer_start = pos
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
		if event.position.distance_to(pointer_start) > HOLD_SLOP:
			pointer_id = -999
			hold = 0
	elif event is InputEventMouseMotion and pointer_id == -2:
		if event.position.distance_to(pointer_start) > HOLD_SLOP:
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
	for job in web_jobs.values():
		job.cancel()
	web_jobs.clear()
	_stop_voice()
	if tts_available:
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_STARTED,Callable())
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED,Callable())
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED,Callable())
