extends Control
## STEP 01 isolated engineering candidate. Approved B-3 art is not embedded yet.
const GATE = preload("res://src/title_save_gate.gd")
const FLIGHT = preload("res://flight.tscn")
var save_path := GATE.SAVE
var save_info: Dictionary
var menu: VBoxContainer
var headline: Label
var notice: Label
var continue_button: Button
var new_button: Button
var settings_button: Button
var motion_button: CheckButton
var mute_button: CheckButton
var back_button: Button
var reduced_motion := false
var muted := false
var page := "title"
var touch_target: BaseButton
var touch_index := -1
var phase := 0.0
var previous_focus: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	headline = Label.new()
	headline.text = "VOID\nCARAVAN"
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.add_theme_font_size_override("font_size", 50)
	headline.add_theme_color_override("font_color", Color("#f5d9a6"))
	add_child(headline)
	menu = VBoxContainer.new()
	menu.add_theme_constant_override("separation", 12)
	add_child(menu)
	continue_button = make_button("Continue", _continue)
	new_button = make_button("New Journey", _new_journey)
	settings_button = make_button("Settings", _settings)
	motion_button = CheckButton.new()
	motion_button.text = "Reduce motion"
	motion_button.custom_minimum_size.y = 52
	motion_button.toggled.connect(func(value: bool): reduced_motion = value; queue_redraw())
	menu.add_child(motion_button)
	mute_button = CheckButton.new()
	mute_button.text = "Mute audio"
	mute_button.custom_minimum_size.y = 52
	mute_button.toggled.connect(func(value: bool): muted = value)
	menu.add_child(mute_button)
	back_button = make_button("Back", _show_title)
	notice = Label.new()
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size", 16)
	notice.add_theme_color_override("font_color", Color("#d6e2ec"))
	menu.add_child(notice)
	resized.connect(_layout)
	_show_title()

func make_button(caption: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size.y = 52
	b.add_theme_font_size_override("font_size", 21)
	b.pressed.connect(callback)
	menu.add_child(b)
	return b

func _layout() -> void:
	if not is_instance_valid(menu): return
	var wide := size.x >= size.y * 1.15
	var width := minf(380.0, size.x * (0.39 if wide else 0.86))
	var left := size.x * 0.74 - width * 0.5 if wide else (size.x-width)*0.5
	headline.position = Vector2(left, size.y * (0.10 if wide else 0.06))
	headline.size = Vector2(width, 140)
	menu.position = Vector2(left, size.y * (0.39 if wide else 0.48))
	menu.size = Vector2(width, 0)
	notice.custom_minimum_size.x = width
	queue_redraw()

func _show_title() -> void:
	page = "title"
	save_info = GATE.inspect(save_path)
	var state: int = save_info.state
	continue_button.visible = state == GATE.State.VALID
	new_button.visible = true
	settings_button.visible = true
	motion_button.hide()
	mute_button.hide()
	back_button.hide()
	notice.text = ""
	if state == GATE.State.DAMAGED or state == GATE.State.INCOMPATIBLE:
		notice.text = "Save cannot be safely loaded. Your original file is preserved. Restore a compatible backup and reopen."
		new_button.disabled = true
	else:
		new_button.disabled = false
	_layout()
	var initial: Control = continue_button if continue_button.visible else (settings_button if new_button.disabled else new_button)
	initial.grab_focus()

func _settings() -> void:
	page = "settings"
	previous_focus = settings_button
	continue_button.hide()
	new_button.hide()
	settings_button.hide()
	motion_button.show()
	mute_button.show()
	back_button.show()
	notice.text = "Title settings · preview session"
	_layout()
	motion_button.grab_focus()

func _new_journey() -> void:
	var current := GATE.inspect(save_path)
	if current.state != GATE.State.MISSING:
		_show_title()
		notice.text = "Existing voyage preserved. A separate new-voyage path is not available yet."
		return
	page = "handoff"
	continue_button.hide()
	new_button.hide()
	settings_button.hide()
	back_button.show()
	notice.text = "Journey ready. Opening content is reserved for STEP 02. No save has been created."
	_layout()
	back_button.grab_focus()

func _continue() -> void:
	var fresh := GATE.inspect(save_path)
	if fresh.state != GATE.State.VALID or fresh.get("fingerprint") != save_info.get("fingerprint"):
		_show_title()
		notice.text = "Save changed or cannot be loaded. Review it before continuing."
		return
	# Never route an isolated test fixture to the live legacy voyage.
	if save_path != GATE.SAVE:
		return
	var flight = FLIGHT.instantiate()
	flight.title_resume_data = fresh.data
	flight.muted = muted
	flight.reduce_motion = reduced_motion
	# Defer the tree switch until the originating button event is finished.
	_enter_flight.call_deferred(flight)

func _enter_flight(flight: Node) -> void:
	get_tree().root.add_child(flight)
	get_tree().current_scene = flight
	queue_free()

func _input(event: InputEvent) -> void:
	# The legacy project disables mouse-from-touch emulation. Handle one
	# explicit touch, on release inside the same enabled control.
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1:
			for child in menu.get_children():
				if child is BaseButton and child.visible and not child.disabled and child.get_global_rect().has_point(event.position):
					touch_target = child
					touch_index = event.index
					get_viewport().set_input_as_handled()
					break
		elif not event.pressed and event.index == touch_index:
			var target := touch_target
			touch_target = null
			touch_index = -1
			get_viewport().set_input_as_handled()
			if not event.canceled and is_instance_valid(target) and target.visible and not target.disabled and target.get_global_rect().has_point(event.position):
				if target.toggle_mode: target.button_pressed = not target.button_pressed
				target.pressed.emit()

func _process(delta: float) -> void:
	if reduced_motion: return
	phase = fmod(phase + delta, 12.0)
	queue_redraw()

func _draw() -> void:
	# Deliberately neutral engineering placeholder; not a replacement for B-3.
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101a2a"))
	for i in range(26):
		var p := Vector2(fmod(i*137.0+43.0, maxf(size.x,1)), fmod(i*97.0+31.0,maxf(size.y,1)))
		var alpha := 0.35 if reduced_motion else 0.28+0.12*sin(TAU*phase/12.0+i)
		draw_circle(p, 1.4, Color(0.7,0.8,0.95,alpha))
