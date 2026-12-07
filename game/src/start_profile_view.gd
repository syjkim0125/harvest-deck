extends Control
## STEP 03/04 (DEV-012..016): five questions -> captain profile -> ship + module -> first flight.
## Layout and copy are drawn by the engine; artwork slots load res://art/profile/*.webp when present.
const P = preload("res://src/start_profile.gd")
const T = preload("res://src/profile_locale.gd")
const L = preload("res://src/opening_locale.gd")
const UI = preload("res://src/ui/opening_style.gd")
const STYLE_CACHE = preload("res://src/ui/style_cache.gd")
const ARCHIVE = preload("res://src/journey_archive.gd")
const SAVE := "user://first_light_v1.json"
const NIGHT := Color("#141a2b")
const PANEL := Color("#1d2538")
const LINE := Color("#39445f")
const TEAL := Color("#5fb3a9")
const BRICK := Color("#e0704f")
const MUTE := Color("#a9b0c2")
const ART_TINT := [Color("#2a3a5c"),Color("#5a3a2c"),Color("#2f5a4a"),Color("#4a4030"),Color("#3d2a5c")]

var approved_save_hash := ""
var test_mode := false
var locale := "en"
var qa := false
var screen := "question"
var q := 0
var answers: Array = []
var choice := {"main":"","support":"","origin":"","ship":"","gear":""}
var ship_chosen := false
var picking := ""
var hidden_dismissed := false
var launching := false
var launched_profile := {}
var message := ""
var ui_font: Font
var styles := STYLE_CACHE.new()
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
	var bg := ColorRect.new()
	bg.color = NIGHT
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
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
	column.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",10)
	scroll.add_child(body)
	footer = VBoxContainer.new()
	footer.add_theme_constant_override("separation",8)
	column.add_child(footer)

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

func _art(path: String, tint: Color, caption: String, height: float) -> Control:
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex.custom_minimum_size = Vector2(0,height)
		return tex
	var holder := PanelContainer.new()
	holder.custom_minimum_size = Vector2(0,height)
	holder.add_theme_stylebox_override("panel",_style(tint,UI.BRASS,1))
	var cap := _label(caption,13,Color(1,0.95,0.85,0.75))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	holder.add_child(cap)
	return holder

func _clear() -> void:
	for box in [body,footer]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	scroll.scroll_vertical = 0

# ---------- screens ----------
func _render() -> void:
	_clear()
	match screen:
		"question": _render_question()
		"summary": _render_summary()
		"picker": _render_picker()
		"ship": _render_ship()
	if not message.is_empty():
		footer.add_child(_label(message,14,BRICK))
	_report()

func _render_question() -> void:
	top_left.text = t("back")
	top_left.visible = q > 0
	top_right.text = t("progress") % [q+1,P.QUESTIONS.size()]
	var key := "q%d" % (q+1)
	body.add_child(_art("res://art/profile/q%d.webp" % (q+1),ART_TINT[q],t(key+"_t"),150))
	body.add_child(_label(t(key+"_t"),24,UI.GOLD))
	body.add_child(_label(t(key),17))
	for i in range(P.QUESTIONS[q].size()):
		var b := _button("%d. %s" % [i+1,t("%s_%d" % [key,i])])
		b.pressed.connect(_answer.bind(i))
		body.add_child(b)

func _job_lines(job: String) -> Array:
	return [t("row_"+P.ROW[job]) + " · " + t("combat") + ": " + t(job+"_c"), t("field") + ": " + t(job+"_f")]

func _render_summary() -> void:
	var rec := P.recommend(answers)
	top_left.text = t("restart")
	top_left.visible = true
	top_right.text = t("profile_title")
	_summary_row("main",choice.main,rec.main,_job_lines(choice.main))
	_summary_row("support",choice.support,rec.support,[t(choice.support+"_c")])
	_summary_row("origin",choice.origin,rec.origin,[t(choice.origin+"_s"),t("contact")+": "+t(choice.origin+"_k")+" · "+t(choice.origin+"_b")])
	var offer := _hidden_offer()
	if not offer.is_empty():
		var take := _button(t("hidden_take"),"selected")
		take.pressed.connect(_take_hidden.bind(offer))
		var keep := _button(t("hidden_keep"))
		keep.pressed.connect(_keep_hidden)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		row.add_child(take)
		row.add_child(keep)
		body.add_child(_card([_label(t("hidden_found") % t(offer),17,UI.GOLD),_label(_job_lines(offer)[0],14,MUTE),row],BRICK))
	if choice.main == rec.main and not t(choice.main+"_w").is_empty():
		body.add_child(_label(t(choice.main+"_w"),14,TEAL))
	body.add_child(_label(t("note"),13,MUTE))
	var go := _button(t("confirm_profile"),"primary")
	go.pressed.connect(_to_ship)
	footer.add_child(go)

func _summary_row(field: String, value: String, rec_value: String, lines: Array) -> void:
	var head := HBoxContainer.new()
	var title_label := _label(t(field) + " · " + t(value) + ("  (" + t("recommended") + ")" if value == rec_value else ""),17,UI.IVORY)
	head.add_child(title_label)
	var change := _flat_button(t("change"))
	change.pressed.connect(_open_picker.bind(field))
	head.add_child(change)
	var parts: Array = [head]
	for line in lines:
		parts.append(_label(line,14,MUTE))
	body.add_child(_card(parts))

func _picker_options() -> Array:
	match picking:
		"main":
			return P.JOBS + P.hidden_unlocked(answers)
		"support":
			return P.JOBS.filter(func(j): return j != choice.main)
		"origin":
			return P.ORIGINS
	return []

func _render_picker() -> void:
	var rec := P.recommend(answers)
	top_left.text = t("to_profile")
	top_left.visible = true
	top_right.text = t("pick_"+picking)
	for option in _picker_options():
		var title := t(option) + ("  (" + t("recommended") + ")" if option == rec[picking] else "")
		var detail := ""
		if picking == "origin":
			detail = t(option+"_s") + "\n" + t(option+"_b")
		else:
			detail = _job_lines(option)[0]
		var b := _button(title + "\n" + detail,"selected" if option == choice[picking] else "option")
		b.pressed.connect(_pick.bind(option))
		body.add_child(b)

func _render_ship() -> void:
	top_left.text = t("to_profile")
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
	answers.resize(q)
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
		ship_chosen = false
		hidden_dismissed = false
		screen = "summary"
	_render()

func _hidden_offer() -> String:
	if hidden_dismissed or choice.main in P.HIDDEN:
		return ""
	var found := P.hidden_unlocked(answers)
	return found[0] if not found.is_empty() else ""

func _take_hidden(job: String) -> void:
	_pick_main(job)
	hidden_dismissed = true
	_render()

func _keep_hidden() -> void:
	hidden_dismissed = true
	_render()

func _open_picker(field: String) -> void:
	picking = field
	screen = "picker"
	_render()

func _pick_main(job: String) -> void:
	if job == choice.support:
		choice.support = choice.main if choice.main in P.JOBS else P.recommend(answers).support
		if choice.support == job:
			choice.support = P.JOBS.filter(func(j): return j != job)[0]
	choice.main = job

func _pick(option: String) -> void:
	if not (option in _picker_options()):
		return
	if picking == "main":
		_pick_main(option)
		if option in P.HIDDEN:
			hidden_dismissed = true
	else:
		choice[picking] = option
	screen = "summary"
	_render()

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
			screen = "question"
			q = 0
			answers.clear()
		"picker", "ship":
			screen = "summary"
	_render()

func profile() -> Dictionary:
	return P.make_profile(answers,choice.main,choice.support,choice.origin,choice.ship,choice.gear)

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

## Keyboard (desktop/QA): 1-4 answer; on the ship screen 1-3 ship and 4-7 module; Enter confirms; Esc goes back.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo or launching:
		return
	var n: int = event.keycode - KEY_1
	if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACKSPACE:
		_back()
	elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		if screen == "summary":
			_to_ship()
		elif screen == "ship":
			_launch()
	elif n >= 0 and n <= 6:
		if screen == "question" and n < 4:
			_answer(n)
		elif screen == "ship" and n < 3:
			_pick_ship(P.SHIPS[n])
		elif screen == "ship":
			_pick_gear(P.GEAR[n-3])
	else:
		return
	get_viewport().set_input_as_handled()

func qa_state() -> String:
	match screen:
		"question": return "profile:question:%d" % (q+1)
		"picker": return "profile:picker:" + picking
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
	for b in tap_targets():
		var r: Rect2 = b.get_global_rect()
		hits.append([roundi(r.get_center().x),roundi(r.get_center().y)])
	JavaScriptBridge.eval("document.documentElement.setAttribute('data-profile-taps',"+JSON.stringify(JSON.stringify(hits))+");document.documentElement.setAttribute('data-game-state',"+JSON.stringify(qa_state())+")",true)
