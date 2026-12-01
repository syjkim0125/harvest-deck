extends SceneTree
const GATE = preload("res://src/title_save_gate.gd")
const WORLD = preload("res://src/world.gd")
const TITLE = preload("res://title.tscn")
var path := "user://step01_title_test_fixture.json"
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition: failures += 1
func write_fixture(raw: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(raw)
func tap(button: BaseButton) -> void:
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.pressed = down
		event.position = button.get_global_rect().get_center()
		root.push_input(event, true)

func run() -> void:
	if FileAccess.file_exists(path):
		print("Fixture already exists; refusing to overwrite.")
		quit(1)
		return
	check(GATE.inspect(path).state == GATE.State.MISSING, "missing save")
	var title = TITLE.instantiate()
	title.save_path = path
	root.add_child(title)
	await process_frame
	check(not title.continue_button.visible and not title.new_button.disabled, "fresh menu")
	check(title.new_button.has_focus(), "primary keyboard focus")
	tap(title.new_button)
	check(title.page == "handoff" and not FileAccess.file_exists(path), "new entry does not save")
	title.back_button.pressed.emit()
	title.settings_button.pressed.emit()
	title.motion_button.button_pressed = true
	title.mute_button.button_pressed = true
	check(title.reduced_motion and title.muted, "settings toggles")
	title.back_button.pressed.emit()
	var valid := JSON.stringify(WORLD.new().snapshot())
	write_fixture(valid)
	title._show_title()
	check(title.continue_button.visible, "valid save menu")
	title.new_button.pressed.emit()
	check(title.page == "title" and FileAccess.get_file_as_string(path) == valid, "existing voyage protected")
	write_fixture("{broken")
	title._show_title()
	check(not title.continue_button.visible and title.new_button.disabled, "corrupt save blocked")
	check(FileAccess.get_file_as_string(path) == "{broken", "damaged bytes preserved")
	write_fixture('{"version":2}')
	check(GATE.inspect(path).state == GATE.State.INCOMPATIBLE, "future version blocked")
	write_fixture('{"version":1}')
	check(GATE.inspect(path).state == GATE.State.DAMAGED, "truncated dictionary blocked")
	var nested: Dictionary = WORLD.new().snapshot()
	nested["surface"]["tactics"]["order"] = [1,{},false,[]]
	check(GATE.classify(nested) == GATE.State.DAMAGED, "unsafe nested data rejected")
	title.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(1 if failures else 0)
