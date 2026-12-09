extends Control
## STEP 03/04 (DEV-012..016, DEV-019/020/023): five questions -> captain record -> first companion (DEV-023, D39 as
## changed on 2026-12-08; the white-haired card adds a meeting screen) -> ship + module -> first flight.
## Questions, record and companion are native pixel screens (src/pixel_profile.gd) on an integer-scale
## stage (src/ui/pixel_stage.gd), drawn on the user's reference pictures (src/ui/ref_screen.gd).
## The result cannot be edited, only answered again (DEV-020 V1). The ship screen keeps the engine-drawn layout.
const P = preload("res://src/start_profile.gd")
const T = preload("res://src/profile_locale.gd")
const L = preload("res://src/opening_locale.gd")
const UI = preload("res://src/ui/opening_style.gd")
const STYLE_CACHE = preload("res://src/ui/style_cache.gd")
const ARCHIVE = preload("res://src/journey_archive.gd")
const PIXEL_STAGE = preload("res://src/ui/pixel_stage.gd")
const PIXEL_PROFILE = preload("res://src/pixel_profile.gd")
const REF = preload("res://src/ui/ref_screen.gd")
const SAVE := "user://first_light_v1.json"
const NIGHT := Color("#141a2b")
const PANEL := Color("#1d2538")
const LINE := Color("#39445f")
const TEAL := Color("#5fb3a9")
const BRICK := Color("#e0704f")
const MUTE := Color("#a9b0c2")

var approved_save_hash := ""
var test_mode := false
var locale := "en"
var qa := false
var screen := "question"
var q := 0
var answers: Array = []
var choice := {"main":"","support":"","origin":"","ship":"","gear":"","companion":"","companion_job":""}
var ship_chosen := false
var launching := false
var launched_profile := {}
var message := ""
var ui_font: Font
var styles := STYLE_CACHE.new()
var bg: ColorRect
var top_bar: HBoxContainer
var classic: MarginContainer
var stage: Control
var pixel: Control
var top_left: Button
var top_right: Label
var scroll: ScrollContainer
var body: VBoxContainer
var footer: VBoxContainer
## Touch: project.godot turns off touch-to-mouse emulation, so Buttons never see a tap.
## This scene turns a short tap into the button's pressed signal and a drag into scrolling.
const TAP_SLOP := 14.0
var touch_id := -1
var touch_start := Vector2.ZERO
var touch_moved := false
var scroll_carry := 0.0

func _ready() -> void:
	L.install()
	if not test_mode:
		locale = L.saved_locale()
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	if OS.has_feature("web"):
		qa = str(JavaScriptBridge.eval("window.location.search",true)).contains("qa=1")
	REF.request_all()
	ui_font = ThemeDB.fallback_font
	if ResourceLoader.exists("res://art/opening/NotoSansKR-Medium.ttf"):
		ui_font = load("res://art/opening/NotoSansKR-Medium.ttf")
	elif not test_mode:
		var system_font := SystemFont.new()
		system_font.font_names = PackedStringArray(["Noto Sans KR","Noto Sans CJK KR","Apple SD Gothic Neo","Malgun Gothic","Arial"])
		ui_font = system_font
	_build()
	_render()

func t(key: String) -> String:
	return T.text(locale,key)

# ---------- structure ----------
func _build() -> void:
	bg = ColorRect.new()
	bg.color = NIGHT
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	classic = margin
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right"]:
		margin.add_theme_constant_override("margin_"+side,18)
	margin.add_theme_constant_override("margin_top",14)
	margin.add_theme_constant_override("margin_bottom",18)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	margin.add_child(column)
	var bar := HBoxContainer.new()
	top_bar = bar
	column.add_child(bar)
	top_left = _flat_button("")
	top_left.pressed.connect(_back)
	bar.add_child(top_left)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	top_right = _label("",14,MUTE)
	top_right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bar.add_child(top_right)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	column.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",10)
	scroll.add_child(body)
	footer = VBoxContainer.new()
	footer.add_theme_constant_override("separation",8)
	column.add_child(footer)
	pixel = PIXEL_PROFILE.new(self)
	pixel.motion = not _reduced_motion()
	stage = PIXEL_STAGE.new(pixel)
	add_child(stage)

## The game's own setting, or the browser's prefers-reduced-motion: either turns the picture motion off.
func _reduced_motion() -> bool:
	if test_mode:
		return false
	var cfg := ConfigFile.new()
	if cfg.load(L.SETTINGS) == OK and bool(cfg.get_value("accessibility","reduced_motion",false)):
		return true
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("!!(window.matchMedia&&window.matchMedia('(prefers-reduced-motion: reduce)').matches)",true))
	return false

func _label(text: String, px: int = 16, color: Color = UI.IVORY) -> Label:
	var node := Label.new()
	node.text = text
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.add_theme_font_override("font",ui_font)
	node.add_theme_font_size_override("font_size",px)
	node.add_theme_color_override("font_color",color)
	return node

func _style(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var s := styles.get_style(fill,border,width,10)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _button(text: String, kind: String = "option") -> Button:
	var b := Button.new()
	b.text = text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER if kind == "primary" else HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0,UI.MIN_TOUCH+4)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font",ui_font)
	b.add_theme_font_size_override("font_size",17 if kind == "primary" else 16)
	var fill := UI.GOLD if kind == "primary" else PANEL
	var border := TEAL if kind == "selected" else (UI.GOLD if kind == "primary" else UI.BRASS)
	var width := 2 if kind == "selected" else 1
	var ink := NIGHT if kind == "primary" else UI.IVORY
	b.add_theme_stylebox_override("normal",_style(fill,border,width))
	b.add_theme_stylebox_override("hover",_style(fill.lightened(0.06),border,width))
	b.add_theme_stylebox_override("pressed",_style(fill.lightened(0.12),TEAL,2))
	b.add_theme_stylebox_override("disabled",_style(fill.darkened(0.35),LINE,1))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(state,ink)
	b.add_theme_color_override("font_disabled_color",MUTE)
	return b

func _flat_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(UI.MIN_TOUCH,UI.MIN_TOUCH)
	b.add_theme_font_override("font",ui_font)
	b.add_theme_font_size_override("font_size",15)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(state,TEAL)
	return b

func _card(children: Array, border: Color = LINE) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",_style(PANEL,border,2 if border != LINE else 1))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",4)
	card.add_child(box)
	for c in children:
		box.add_child(c)
	return card

func _clear() -> void:
	for box in [body,footer]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	scroll.scroll_vertical = 0

# ---------- screens ----------
func pixel_screen() -> bool:
	return screen in ["question","summary","companion","meet"]

func _render() -> void:
	_clear()
	var px := pixel_screen()
	stage.visible = px
	classic.visible = not px
	bg.visible = not px
	if px:
		match screen:
			"question": pixel.show_question()
			"summary": pixel.show_record(test_mode)
			"companion": pixel.show_companion()
			_: pixel.show_meet()
		_report()
		return
	match screen:
		"ship": _render_ship()
	if not message.is_empty():
		footer.add_child(_label(message,14,BRICK))
	_report()

func _render_ship() -> void:
	top_left.text = t("to_companion")
	top_left.visible = true
	top_right.text = t("ship_title")
	var rec := P.recommended_ship(choice.main)
	for ship in P.SHIPS:
		var stats := P.ship_stats(ship,choice.gear if ship == choice.ship else "")
		var title := t(ship) + ("  (" + t("recommended") + ")" if ship == rec else "")
		var text := title + "\n" + t("stats") % stats + " · " + t("crew") % P.SHIP_DATA[ship].crew + "\n" + t(ship+"_d")
		var b := _button(text,"selected" if ship == choice.ship else "option")
		b.pressed.connect(_pick_ship.bind(ship))
		body.add_child(b)
	body.add_child(_label(t("gear_title"),16,MUTE))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	for gear in P.GEAR:
		var g := _button(t(gear),"selected" if gear == choice.gear else "option")
		g.add_theme_font_size_override("font_size",14)
		g.pressed.connect(_pick_gear.bind(gear))
		grid.add_child(g)
	body.add_child(grid)
	var go := _button(t("launch"),"primary")
	go.disabled = choice.gear.is_empty() or launching
	go.pressed.connect(_launch)
	footer.add_child(go)

# ---------- actions ----------
func _answer(option: int) -> void:
	if screen != "question" or option < 0 or option >= P.QUESTIONS[q].size():
		return
	# Later answers stay (shown again on the way forward) until they are answered again.
	if q < answers.size():
		answers[q] = option
	else:
		answers.append(option)
	if q < P.QUESTIONS.size()-1:
		q += 1
	else:
		var rec := P.recommend(answers)
		choice.main = rec.main
		choice.support = rec.support
		choice.origin = rec.origin
		choice.ship = ""
		choice.gear = ""
		choice.companion = ""
		choice.companion_job = ""
		ship_chosen = false
		screen = "summary"
	_render()

## After signing: the first companion (DEV-023).
func _to_companion() -> void:
	screen = "companion"
	_render()

## Card 0, the white-haired companion of reference 4, has a meeting screen first; the others go straight to the ship.
## job is the index into the companion's own classes, picked on the hologram (DEV-026).
func _pick_companion(i: int, job: int = 0) -> void:
	if screen != "companion" or i < 0 or i >= P.COMPANIONS.size():
		return
	choice.companion = P.COMPANIONS[i]
	var jobs: Array = P.COMPANION_JOBS[choice.companion]
	choice.companion_job = jobs[clampi(job,0,jobs.size()-1)]
	if i == 0 and REF.status("meet") != "failed":
		screen = "meet"
		_render()
	else:
		_to_ship()

func _to_ship() -> void:
	if not ship_chosen:
		choice.ship = P.recommended_ship(choice.main)
	screen = "ship"
	_render()

func _pick_ship(ship: String) -> void:
	choice.ship = ship
	ship_chosen = true
	_render()

func _pick_gear(gear: String) -> void:
	choice.gear = gear
	_render()

func _back() -> void:
	message = ""
	match screen:
		"question":
			if q > 0:
				q -= 1
		"summary":
			# "Answer again" returns to the last question with every answer kept; back goes further (2026-12-08).
			screen = "question"
			q = P.QUESTIONS.size()-1
		"companion":
			screen = "summary"
		"meet", "ship":
			screen = "companion"
	_render()

func profile() -> Dictionary:
	return P.make_profile(answers,choice.main,choice.support,choice.origin,choice.ship,choice.gear,choice.companion,choice.companion_job)

func _launch() -> void:
	if launching:
		return
	var prof := profile()
	if prof.is_empty():
		return
	launched_profile = prof
	if test_mode:
		return
	launching = true
	call_deferred("_enter_flight",prof)

## Same save protection as the opening bridge (DEV-007): never overwrite an unconfirmed save.
func _enter_flight(prof: Dictionary) -> void:
	if not is_inside_tree():
		return
	var packed := load("res://flight.tscn") as PackedScene
	var next = packed.instantiate() if packed != null else null
	if next == null:
		_fail()
		return
	var backup := ""
	if not approved_save_hash.is_empty():
		backup = ARCHIVE.archive_if_unchanged(SAVE,approved_save_hash)
		if backup.is_empty():
			next.free()
			get_tree().change_scene_to_file("res://title.tscn")
			return
	elif FileAccess.file_exists(SAVE):
		next.free()
		get_tree().change_scene_to_file("res://title.tscn")
		return
	next.fresh_journey = true
	next.start_profile = prof
	if get_tree().change_scene_to_node(next) != OK:
		next.free()
		if not backup.is_empty():
			ARCHIVE.rollback(SAVE,backup)
		_fail()

func _fail() -> void:
	launching = false
	message = t("error")
	_render()

func _input(event: InputEvent) -> void:
	if stage.visible:
		_pixel_input(event)
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch_id == -1:
			touch_id = event.index
			touch_start = event.position
			touch_moved = false
			scroll_carry = 0.0
		elif not event.pressed and event.index == touch_id:
			touch_id = -1
			if not touch_moved and not launching:
				var target := _button_at(event.position)
				if target != null:
					target.pressed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if event.index == touch_id:
			if event.position.distance_to(touch_start) > TAP_SLOP:
				touch_moved = true
			if touch_moved:
				scroll_carry -= event.relative.y
				var whole := int(scroll_carry)
				scroll.scroll_vertical += whole
				scroll_carry -= whole
		get_viewport().set_input_as_handled()

## Pixel screens: touch and mouse map to native pixels; a tap activates, a hold signs the record.
func _pixel_input(event: InputEvent) -> void:
	if launching:
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch_id == -1:
			touch_id = event.index
			pixel.press(stage.to_native(event.position))
		elif not event.pressed and event.index == touch_id:
			touch_id = -1
			pixel.release(stage.to_native(event.position))
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if event.index == touch_id:
			pixel.drag(stage.to_native(event.position))
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			pixel.press(stage.to_native(event.position))
		else:
			pixel.release(stage.to_native(event.position))
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		pixel.drag(stage.to_native(event.position))

func _button_at(pos: Vector2) -> Button:
	if top_left.is_visible_in_tree() and top_left.get_global_rect().has_point(pos):
		return top_left
	if scroll.get_global_rect().has_point(pos):
		var hit := _find_button(body,pos)
		if hit != null:
			return hit
	return _find_button(footer,pos)

func _find_button(node: Node, pos: Vector2) -> Button:
	for c in node.get_children():
		if c is Button and c.is_visible_in_tree() and not c.disabled and c.get_global_rect().has_point(pos):
			return c
		var hit := _find_button(c,pos)
		if hit != null:
			return hit
	return null

## Keyboard (desktop/QA): 1-4 answer; 1-5 companion card, arrows change its class (look around before a card is
## chosen), Enter signs it on; on the ship screen
## 1-3 ship and 4-7 module; Enter confirms; Esc goes back.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo or launching:
		return
	var n: int = event.keycode - KEY_1
	if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACKSPACE:
		_back()
	elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		if screen == "summary":
			pixel.sign_now()
		elif screen == "companion" and pixel.selected >= 0:
			pixel.activate("join")
		elif screen == "meet":
			_to_ship()
		elif screen == "ship":
			_launch()
	elif (event.keycode == KEY_LEFT or event.keycode == KEY_RIGHT) and screen in ["companion","meet"]:
		# With a companion chosen the arrows change its class on the hologram (DEV-026); otherwise they look around.
		var left: bool = event.keycode == KEY_LEFT
		if screen == "companion" and pixel.selected >= 0:
			pixel.activate("jprev" if left else "jnext")
		else:
			pixel.activate("prev" if left else "next")
	elif n >= 0 and n <= 6:
		if screen == "question" and n < 4:
			_answer(n)
		elif screen == "companion" and n < 5:
			pixel.activate("card%d" % n)
		elif screen == "ship" and n < 3:
			_pick_ship(P.SHIPS[n])
		elif screen == "ship":
			_pick_gear(P.GEAR[n-3])
	else:
		return
	get_viewport().set_input_as_handled()

func qa_state() -> String:
	if stage.visible and pixel.loading:
		return "profile:loading:" + screen
	match screen:
		"question": return "profile:question:%d" % (q+1)
	return "profile:" + screen + ":" + str(choice.main)

func tap_targets() -> Array:
	var out := []
	for box in [body,footer]:
		_collect_targets(box,out)
	return out

func _collect_targets(node: Node, out: Array) -> void:
	for c in node.get_children():
		if c is Button and not c.disabled:
			out.append(c)
		_collect_targets(c,out)

func _report() -> void:
	if qa:
		_report_after_layout()

func _report_after_layout() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var hits := []
	if stage.visible:
		for p in pixel.tap_points():
			var at: Vector2 = stage.to_root(p)
			hits.append([roundi(at.x),roundi(at.y)])
	else:
		for b in tap_targets():
			var r: Rect2 = b.get_global_rect()
			hits.append([roundi(r.get_center().x),roundi(r.get_center().y)])
	JavaScriptBridge.eval("document.documentElement.setAttribute('data-pixel-stage',"+JSON.stringify(JSON.stringify(stage.pixel_report()))+");document.documentElement.setAttribute('data-profile-taps',"+JSON.stringify(JSON.stringify(hits))+");document.documentElement.setAttribute('data-game-state',"+JSON.stringify(qa_state())+")",true)
