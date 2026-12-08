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
## Captain profile palette (DEV-017), sampled from the user's D110 reference image.
## Text uses only the reference's two text colours: white and grey.
const SHEET := Color("#1c1c1c")
const SHEET_LINE := Color("#363636")
const SHEET_INK := Color("#ffffff")
const SHEET_MUTE := Color("#afafaf")
const SAGE := Color("#7e9e93")
const TRACK := Color("#2a2a2a")
const SLOT := Color("#2a2a2a")
## Faction ladder (DEV-018): the active step is sage when friendly, muted rose when hostile, grey when neutral.
const RIVAL := Color("#b07a7a")
const NEUTRAL_STEP := Color("#8a8a8a")
const ROLE_TINT := [Color("#3a2c34"),Color("#26363a"),Color("#2c3142")]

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
var bg: ColorRect
var top_bar: HBoxContainer
var last_wide := false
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
	bg = ColorRect.new()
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
	bg.color = SHEET if screen == "summary" else NIGHT
	top_bar.visible = screen != "summary"
	last_wide = _wide()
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

func _wide() -> bool:
	return size.x > 0.0 and size.x > size.y * 1.12

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and body != null and screen == "summary" and _wide() != last_wide:
		_render()

func _bold(node: Label) -> Label:
	node.add_theme_constant_override("outline_size",1)
	node.add_theme_color_override("font_outline_color",node.get_theme_color("font_color"))
	return node

func _divider() -> ColorRect:
	var line := ColorRect.new()
	line.color = SHEET_LINE
	line.custom_minimum_size = Vector2(0,1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line

func _rounded(color: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	return s

## Artwork slot: shows res://art/profile/<name>.webp when present, otherwise a quiet tinted panel.
## Images from the reference capture are third-party art and are never used here.
func _slot(path: String, tint: Color, min_size: Vector2, glyph: String = "") -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = min_size
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	panel.add_theme_stylebox_override("panel",_rounded(tint,14))
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(tex)
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	elif not glyph.is_empty():
		var mark := _label(glyph,44,Color("#5a5a60"))
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		panel.add_child(mark)
		mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return panel

## One tappable profile line (label, value, suggestion tag); a transparent button on top opens its picker.
func _field_button(field: String, value: String, rec_value: String) -> MarginContainer:
	var row := MarginContainer.new()
	row.custom_minimum_size = Vector2(0,58)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation",0)
	row.add_child(box)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_label(t(field),14,SHEET_MUTE))
	var change := _label(t("change"),13,SHEET_MUTE)
	change.autowrap_mode = TextServer.AUTOWRAP_OFF
	change.size_flags_horizontal = Control.SIZE_SHRINK_END
	top.add_child(change)
	box.add_child(top)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation",6)
	var val := _bold(_label(t(value),21,SHEET_INK))
	val.autowrap_mode = TextServer.AUTOWRAP_OFF
	val.size_flags_horizontal = Control.SIZE_FILL
	line.add_child(val)
	var tag := _label(t("recommended") if value == rec_value else "",12,SHEET_MUTE)
	tag.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	line.add_child(tag)
	box.add_child(line)
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover",_rounded(Color(1,1,1,0.04),8))
	b.add_theme_stylebox_override("pressed",_rounded(Color(1,1,1,0.08),8))
	b.pressed.connect(_open_picker.bind(field))
	row.add_child(b)
	return row

func _sheet_style(state: String, strong: bool) -> StyleBoxFlat:
	var st := _rounded(TRACK.lightened(0.0 if state == "normal" else (0.05 if state == "hover" else 0.1)),12)
	if strong:
		st.border_color = SAGE
		st.set_border_width_all(1)
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	return st

func _sheet_button(text: String, strong: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0,UI.MIN_TOUCH)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font",ui_font)
	b.add_theme_font_size_override("font_size",15)
	for state in ["normal","hover","pressed"]:
		b.add_theme_stylebox_override(state,_sheet_style(state,strong))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(state,SHEET_INK if strong else SHEET_MUTE)
	return b

## Step ladder per faction (reference style C: tier ladder), five steps for -2..+2.
func _faction_ladder() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",10)
	var values := P.standing(choice.origin)
	for f in P.FACTIONS:
		var v: int = values[f]
		var row := VBoxContainer.new()
		row.name = "faction_" + f
		row.set_meta("level",v)
		row.add_theme_constant_override("separation",5)
		var head := HBoxContainer.new()
		head.add_child(_label(t("f_"+f),15,SHEET_INK))
		var word := _label(t("rel_%d" % v),13,SHEET_MUTE)
		word.autowrap_mode = TextServer.AUTOWRAP_OFF
		word.size_flags_horizontal = Control.SIZE_SHRINK_END
		head.add_child(word)
		row.add_child(head)
		var steps := HBoxContainer.new()
		steps.add_theme_constant_override("separation",3)
		for s in range(-2,3):
			var cell := Panel.new()
			cell.custom_minimum_size = Vector2(0,8)
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var fill := TRACK
			if s == v:
				fill = SAGE if v > 0 else (RIVAL if v < 0 else NEUTRAL_STEP)
			cell.add_theme_stylebox_override("panel",_rounded(fill,2))
			steps.add_child(cell)
		row.add_child(steps)
		box.add_child(row)
	return box

func _skill_bars() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",12)
	var values := P.skills(choice.main,choice.support,choice.origin)
	var name_w := 0.0
	for k in P.SKILLS:
		name_w = maxf(name_w,ui_font.get_string_size(t(k),HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)
	for k in P.SKILLS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",14)
		var name_label := _label(t(k),16,SHEET_INK)
		name_label.size_flags_horizontal = Control.SIZE_FILL
		name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_label.custom_minimum_size = Vector2(ceilf(name_w)+4,0)
		row.add_child(name_label)
		var bar := ProgressBar.new()
		bar.max_value = 100
		bar.value = values[k]
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0,10)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background",_rounded(TRACK,5))
		bar.add_theme_stylebox_override("fill",_rounded(SAGE,5))
		row.add_child(bar)
		var num := _label(str(values[k]),17,SHEET_MUTE)
		num.size_flags_horizontal = Control.SIZE_FILL
		num.custom_minimum_size = Vector2(34,0)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(num)
		box.add_child(row)
	return box

func _role_cards(art_h: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	var roles := [
		[t("role_c"),t(choice.main+"_c"),"res://art/profile/role-%s-c.webp" % choice.main],
		[t("role_f"),t(choice.main+"_f"),"res://art/profile/role-%s-f.webp" % choice.main],
		[t("role_s") % t(choice.support),t(choice.support+"_c"),"res://art/profile/role-%s-c.webp" % choice.support],
	]
	for i in range(roles.size()):
		var card := VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation",6)
		card.add_child(_slot(roles[i][2],ROLE_TINT[i],Vector2(0,art_h)))
		var title_label := _label(roles[i][0],15,SHEET_INK)
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(title_label)
		row.add_child(card)
	return row

func _render_summary() -> void:
	var rec := P.recommend(answers)
	var wide := _wide()
	top_left.visible = false
	top_right.text = ""
	var head := HBoxContainer.new()
	head.add_child(_bold(_label(t("profile_title"),30 if wide else 26,SHEET_INK)))
	var restart := _flat_button(t("restart"))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		restart.add_theme_color_override(state,SHEET_MUTE)
	restart.pressed.connect(_back)
	head.add_child(restart)
	body.add_child(head)
	var left := body
	var right := body
	if wide:
		var cols := HBoxContainer.new()
		cols.add_theme_constant_override("separation",40)
		left = VBoxContainer.new()
		right = VBoxContainer.new()
		for col in [left,right]:
			col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			col.add_theme_constant_override("separation",12)
			cols.add_child(col)
		body.add_child(cols)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",16)
	var portrait := _slot("res://art/profile/job-%s.webp" % choice.main,SLOT,Vector2(190,252) if wide else Vector2(140,188))
	portrait.size_flags_horizontal = Control.SIZE_FILL
	top.add_child(portrait)
	var fields := VBoxContainer.new()
	fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fields.alignment = BoxContainer.ALIGNMENT_CENTER
	fields.add_theme_constant_override("separation",2)
	for field in ["main","support","origin"]:
		fields.add_child(_field_button(field,choice[field],rec[field]))
	top.add_child(fields)
	left.add_child(top)
	# Hidden-path offer card removed for now (2026-12-08): how hidden classes are shown
	# will be decided with the user after the basic screen is approved.
	if wide:
		left.add_child(_divider())
		left.add_child(_label(t("factions"),13,SHEET_MUTE))
		left.add_child(_faction_ladder())
	else:
		body.add_child(_divider())
	right.add_child(_label(t("skills"),13,SHEET_MUTE))
	right.add_child(_skill_bars())
	if not wide:
		body.add_child(_divider())
		body.add_child(_label(t("factions"),13,SHEET_MUTE))
		body.add_child(_faction_ladder())
	right.add_child(_divider())
	right.add_child(_label(t("roles"),13,SHEET_MUTE))
	right.add_child(_role_cards(170.0 if wide else 150.0))
	var go := _sheet_button(t("confirm_profile"),true)
	go.custom_minimum_size = Vector2(0,UI.MIN_TOUCH+4)
	go.add_theme_font_size_override("font_size",17)
	go.pressed.connect(_to_ship)
	footer.add_child(go)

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

func _hidden_offers() -> Array:
	if hidden_dismissed or choice.main in P.HIDDEN:
		return []
	return P.hidden_unlocked(answers)

func _hidden_offer() -> String:
	var found := _hidden_offers()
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
