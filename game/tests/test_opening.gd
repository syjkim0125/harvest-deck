extends SceneTree
const SCENE = preload("res://opening.tscn")
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:
		failures += 1
func run() -> void:
	var s = SCENE.instantiate()
	s.test_mode = true
	root.add_child(s)
	s.set_process(false)
	s._process(0.01)
	check(s.playing and s.index==0,"first scene starts even without assets")
	check(not s.skip_panel.visible,"skip initially hidden")
	s._pointer(1,true,Vector2(100,300))
	s._pointer(1,false,Vector2(100,300))
	check(s.skip_panel.visible,"tap reveals skip")
	s._switch_language()
	check(s.locale=="ko" and s.caption.text.begins_with("별들은"),"Korean translated caption")
	s._switch_language()
	check(s.locale=="en" and s.caption.text.begins_with("The stars"),"English translated caption")
	s._process(4.9)
	check(s.index==0,"no early transition")
	s._process(0.2)
	check(s.index==1,"silent five-second transition")
	s._process(0.01)
	s.voice_pending=true
	s.voice_started=true
	s.utterance=123
	s._process(8.0)
	check(s.index==1,"active voice delays transition")
	s._voice_ended(122)
	check(s.voice_pending,"stale callback ignored")
	s._voice_ended(123)
	s._process(0.01)
	check(s.index==2,"voice completion advances")
	for i in range(2,6):
		s._process(0.01)
		s._process(5.1)
	check(s.finished,"all six scenes complete")
	s.free()
	var k = SCENE.instantiate()
	k.test_mode=true
	root.add_child(k)
	k.set_process(false)
	k._process(0.01)
	k.controls_left=5
	k._refresh_controls()
	var p: Vector2=k.skip_panel.get_rect().get_center()
	k._pointer(1,true,p)
	k._process(0.5)
	k._pointer(1,false,p)
	check(not k.finished,"short hold does not skip")
	k._pointer(1,true,p)
	k._process(1.1)
	check(k.finished,"long hold skips opening")
	k.free()
	quit(1 if failures else 0)
