extends Control
## DEV-019/020/023 pixel screens for STEP 03, drawn at native resolution inside a PixelStage.
## DEV-023 (2026-12-08): the screens are the user's reference pictures (temporary art, user exception to PIXEL-ART-01
## and the character gates): question = reference 2, captain registry = reference 1, first companion = reference 3,
## meeting the white-haired companion = reference 4 (src/ui/ref_screen.gd). Code draws only what changes in play,
## into the pictures' own boxes, plus the light motion. If a picture cannot load, the DEV-019 code-drawn X1 monitor
## and X2 registry (mocks in docs/design-system/visuals/dev-019/pixel-mock/draw.py) and a plain companion list remain.
## Answers never show which skill they raise (DEV-020), and the result cannot be edited: only "answer again" (V1).
## 2026-12-08 (DEV-025): one tap answers (the chosen row lights for a moment, then the next question comes; back undoes it), and
## the top sign of every screen shows the registration steps (question, record, companion; launch is the ship screen).
## DEV-026: the first companion's own classes are picked on the hologram (panel over the silhouette, swipe or arrows,
## sign-on plate); the clerk breathes and the screen starts on her.
const K = preload("res://src/ui/pixel_kit.gd")
const P = preload("res://src/start_profile.gd")
const REF = preload("res://src/ui/ref_screen.gd")
const COLUMN := 240
const STAMP_AT := 0.6
const SIGN_SECONDS := 1.0
## One tap answers: the chosen row stays lit this long before the next question.
const ADVANCE_AFTER := 0.35
const STEPS := ["st_0","st_1","st_2","st_3"]
const LEAVE_AFTER := 0.45
const SLOP := 7.0
const KEYS := ["A","B","C","D"]
const MONITOR_MAX := 210
const PAPER_MAX := 400
## Reference screens: box sizes are measured on the 633 px tall picture; text scales with the fitted picture.
const MEASURE_H := 633.0
const FPS := 8.0
const Q_INK := Color("#e2e7e0")
const Q_PROGRESS := Color("#e8bea8")
const Q_CAPTION := Color("#78e696")
const Q_HINT := Color("#d2aaaa")
const Q_TITLE := Color("#f0dcc4")
const Q_INK_DIM := Color("#7c8784")
## Step words on the question's red sign, the registry's green sign, and the wide screens' dark plate.
const Q_STEP_DONE := Color("#c99888")
const Q_STEP_OFF := Color("#94616a")
const R_STEP_ON := Color("#a6f7c0")
const R_STEP_DONE := Color("#4c936c")
const R_STEP_OFF := Color("#335f4c")
const STEP_DONE := Color("#b08a58")
const STEP_OFF := Color("#6c6478")
const R_INK := Color("#342824")
const R_RED := Color("#a8302c")
const R_CELL := Color("#ded4be")
const R_CELL_LINE := Color("#c4b89e")
const R_FADED := Color("#8a7d68")
const R_ALLY := Color("#46826e")
const R_LIGHT := Color("#f3e6d0")

var host
var mode := "question"
var selected := -1
## The answer being taken (-1 when none) and how long its row has been lit.
var advancing := -1
var advance_t := 0.0
var hits: Array = []
## Layout cache (native pixels), rebuilt by _layout().
var lay := {}
var scene_tex: ImageTexture
var scene_key := ""
var clock := 0.0
var revealed := false
var hold := 0.0
var holding := false
var signed := false
var signed_at := 0.0
var press_at := Vector2.ZERO
var press_ms := 0
var moved := false
var pressed := false
## Body lines for the stage overlay: [left x, centre y (native), text, key or native size, colour], rebuilt on each draw.
var body_items: Array = []
## Reference picture state: the fitted picture, where it is drawn, and the sideways pan of the wide pictures.
var ref := false
var loading := false
var art := {}
var origin := Vector2i.ZERO
var pan := 0.0
var pan_target := 0.0
var pan_speed := 0.0
var pan_for := Vector2i.ZERO
var press_pan := 0.0
var auto_wait := 0.0
## DEV-026 hologram: the chosen companion's class (index into P.COMPANION_JOBS), the slide of a class change, and
## whether the current press began on the hologram (a sideways swipe there changes the class instead of panning).
var job := 0
var job_dir := 1
var job_t := 1.0
var press_holo := false
const JOB_SLIDE := 0.18
const SWIPE := 12.0
const HOLO_INK := Color("#a6f4f2")
const HOLO_MUTE := Color("#5fb3b5")
const HOLO_WHITE := Color("#eafffe")
const HOLO_FILL := Color(0.03,0.12,0.16,0.93)
const HOLO_LINE := Color("#6ee0e0")
const HOLO_INNER := Color("#2a7f88")
## The vanguard's station (not in the picture): a shield on a disc, one block per letter at 633 px tall.
const SHIELD := [".OOOOOOOO.","OLLLLMMMMO","OLMMMMMMSO","OLMMAAMMSO","OLMAAAAMSO","OLMMAAMMSO","OLMMAAMMSO",
	".OLMMMMSO.",".OLMMMMSO.","..OLMMSO..","...OMSO...","....OO...."]
const SHIELD_C := {"O":Color("#2c2236"),"L":Color("#efeaf5"),"M":Color("#c3bdd2"),"S":Color("#8a82a0"),"A":Color("#f2b65c")}
## Light motion (8 frames a second); off with reduced motion.
var motion := true
var anim := 0.0
var frame := 0

func _init(owner_view) -> void:
	host = owner_view

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(refresh)
	set_process(false)

func t(key: String) -> String:
	return host.t(key)

func show_question() -> void:
	mode = "question"
	# Back on an answered question shows the answer given.
	selected = int(host.answers[host.q]) if host.q < host.answers.size() else -1
	advancing = -1
	_reset_press()
	refresh()
	_update_process()

func show_companion() -> void:
	mode = "companion"
	selected = P.COMPANIONS.find(str(host.choice.get("companion","")))
	job = maxi(0,P.COMPANION_JOBS[P.COMPANIONS[selected]].find(str(host.choice.get("companion_job","")))) if selected >= 0 else 0
	job_t = 1.0
	pan_for = Vector2i.ZERO
	_reset_press()
	refresh()
	_update_process()

func show_meet() -> void:
	mode = "meet"
	selected = 0
	pan_for = Vector2i.ZERO
	_reset_press()
	refresh()
	_update_process()

func show_record(instant: bool = false) -> void:
	mode = "record"
	clock = STAMP_AT + 1.0 if instant else 0.0
	revealed = instant
	hold = 0.0
	holding = false
	signed = false
	_reset_press()
	refresh()
	_update_process()

func _reset_press() -> void:
	pressed = false
	moved = false
	holding = false
	hold = 0.0

func refresh() -> void:
	_layout()
	queue_redraw()

func _process(dt: float) -> void:
	REF.poll()
	if loading:
		if REF.status(mode) != "pending":
			refresh()
			_update_process()
			host._report()
		return
	if advancing >= 0:
		advance_t += dt
		if advance_t >= ADVANCE_AFTER:
			var a := advancing
			advancing = -1
			host._answer(a)
			return
		queue_redraw()
	clock += dt
	var redraw := false
	if job_t < 1.0:
		job_t = minf(1.0,job_t+dt/JOB_SLIDE)
		redraw = true
	if mode == "record":
		if not revealed and clock >= STAMP_AT:
			revealed = true
		if holding and not signed:
			hold = maxf(hold+dt,_held_seconds())
			if hold >= SIGN_SECONDS:
				_sign()
		if signed and clock - signed_at >= LEAVE_AFTER:
			set_process(false)
			host._to_companion()
			return
		redraw = holding or signed or clock <= STAMP_AT+0.2
	if mode == "companion" or mode == "meet":
		if auto_wait > 0.0:
			auto_wait -= dt
		elif not is_equal_approx(pan,pan_target):
			pan = move_toward(pan,pan_target,pan_speed*dt)
			_layout()
			redraw = true
			if is_equal_approx(pan,pan_target):
				host._report()
	if motion and ref:
		anim += dt
		var f := int(anim*FPS)
		if f != frame:
			frame = f
			redraw = true
	if redraw:
		queue_redraw()
	_update_process()

func _update_process() -> void:
	var busy := loading or (motion and ref) or advancing >= 0
	if mode == "record":
		busy = busy or not revealed or clock <= STAMP_AT+0.2 or holding or signed
	if mode == "companion" or mode == "meet":
		busy = busy or not is_equal_approx(pan,pan_target) or job_t < 1.0
	set_process(busy)

## Wall-clock time since the hold began, so a slow frame (or a press and release handled in the same frame)
## still counts the real time the finger stayed down.
func _held_seconds() -> float:
	return (Time.get_ticks_msec()-press_ms)/1000.0

# ---------- layout ----------
func _ox() -> int:
	return maxi(0,(int(size.x)-COLUMN)/2)

func _layout() -> void:
	hits.clear()
	lay = {}
	var W := int(size.x)
	var H := int(size.y)
	if W <= 0 or H <= 0:
		return
	var state := REF.status(mode)
	loading = state == "pending"
	ref = state == "ready"
	if loading:
		lay = {"loading":true}
		return
	if ref:
		match mode:
			"question": _layout_question_ref(W,H)
			"record": _layout_record_ref(W,H)
			_: _layout_wide_ref(W,H)
		return
	if mode == "companion" or mode == "meet":
		_layout_companion_list(W,H)
		return
	_layout_classic(W,H)

func _layout_classic(W: int, H: int) -> void:
	var ox := _ox()
	if mode == "question":
		var key := "q%d" % (host.q+1)
		var options := []
		var total := 0
		for i in range(P.QUESTIONS[host.q].size()):
			var lines := K.wrap(t("%s_%d" % [key,i]),"b10",192)
			var font := "b10"
			if lines.size() > 2:
				font = "b9"
				lines = K.wrap(t("%s_%d" % [key,i]),"b9",192)
			var h := 24 if lines.size() == 1 else 36
			options.append({"lines":lines,"font":font,"h":h})
			total += h
		total += 5*(options.size()-1)
		var text_lines := K.wrap(t(key),"b10",210)
		var wh := 19+text_lines.size()*15+4
		# Bottom block (dialogue, answers, confirm strip) sits on the bottom edge; the monitor takes the space above.
		# Tall screens: the monitor stops at a cap and the leftover is split above the sign and below the strip.
		var mb := maxi(48+80,H-35-8-total-8-wh-8)
		var top := 0
		var up := 0
		if mb > MONITOR_MAX:
			var slack := mb-MONITOR_MAX
			up = slack/2
			top = slack-up
			mb = MONITOR_MAX+top
		var hint_y := H-35-up
		var y := hint_y-8-total
		var wy := y-8-wh
		for i in range(options.size()):
			options[i]["y"] = y
			hits.append([Rect2(ox+8,y,224,options[i].h),"opt%d" % i])
			y += options[i].h+5
		lay = {"options":options,"hint_y":hint_y,"text":text_lines,"wy":wy,"wh":wh,"mb":mb,"top":top}
		if host.q > 0:
			hits.append([Rect2(ox+170,12+top,66,34),"back"])
	else:
		var ph := mini(H-59,PAPER_MAX)
		var py := 20+(H-59-ph)/2
		var by := py+ph+10
		lay = {"x":ox+12,"y":py,"w":216,"h":ph,"by":by}
		hits.append([Rect2(ox+12,by,65,21),"again"])
		hits.append([Rect2(ox+82,by,147,21),"sign"])

# ---------- reference picture layouts ----------
## Native size of body text on a reference screen: 10 px on the 633 px tall picture, scaled with it.
func _base_size() -> float:
	return maxf(5.5,10.0*art.h/MEASURE_H)

func _box(key: String) -> Rect2i:
	return REF.box(mode,key,origin,Vector2i(art.w,art.h))

## Tall pictures (references 1 and 2): full height when the screen's UI span fits the width, else full width of
## that span; centred on the UI box, never leaving a gap at the sides when the picture is wider than the screen.
func _place_portrait(W: int, H: int) -> void:
	var s: Dictionary = REF.spec(mode)
	var ui: Array = s.boxes.ui.r
	var span: float = (float(ui[2])-float(ui[0]))*float(s.w)/float(s.h)
	var h := H
	if span*h > W-2:
		h = int(floor((W-2)/span))
	art = REF.fit(mode,h)
	var x := roundi(W/2.0-(float(ui[0])+float(ui[2]))/2.0*art.w)
	if art.w >= W:
		x = clampi(x,W-art.w,0)
	else:
		x = (W-art.w)/2
	origin = Vector2i(x,(H-h)/2)

## Width of body text in native pixels at a native size (smooth overlay text scales freely).
func _bw(text: String, px: float) -> float:
	return K.body_font().get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,maxi(1,roundi(px*4))).x/4.0

func _wrap_body(text: String, px: float, max_w: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for ch in text:
		if _bw(line+ch,px) > max_w and not line.is_empty():
			var i := line.rfind(" ")
			if i > 0:
				out.append(line.substr(0,i))
				line = line.substr(i+1)+ch
			else:
				out.append(line)
				line = ch.strip_edges(true,false)
		else:
			line += ch
	out.append(line)
	return out

func _layout_question_ref(W: int, H: int) -> void:
	_place_portrait(W,H)
	var key := "q%d" % (host.q+1)
	var base := _base_size()
	var tb := _box("text")
	var size_t := base
	var lines := _wrap_body(t(key),size_t,tb.size.x-8)
	while (lines.size() > 2 or lines.size()*size_t*1.4 > tb.size.y+2) and size_t > base*0.62:
		size_t *= 0.93
		lines = _wrap_body(t(key),size_t,tb.size.x-8)
	var opts := []
	for i in range(P.QUESTIONS[host.q].size()):
		var ob := _box("opt%d" % i)
		var text := t("%s_%d" % [key,i])
		var size_o := base
		while _bw(text,size_o) > ob.size.x-4 and size_o > base*0.55:
			size_o *= 0.95
		opts.append({"text":text,"size":size_o})
		hits.append([Rect2(_box("optbox%d" % i)),"opt%d" % i])
	if host.q > 0:
		hits.append([Rect2(_box("signal")).grow(3),"back"])
	lay = {"ref":true,"lines":lines,"size_t":size_t,"opts":opts}

func _layout_record_ref(W: int, H: int) -> void:
	_place_portrait(W,H)
	hits.append([Rect2(_box("again_btn")),"again"])
	hits.append([Rect2(_box("sign_btn")),"sign"])
	lay = {"ref":true}

## Wide pictures (references 3 and 4): full screen height, panned sideways by a drag or the arrows.
func _layout_wide_ref(W: int, H: int) -> void:
	art = REF.fit(mode,H)
	var lo := float(mini(0,W-art.w))
	if pan_for != Vector2i(W,H):
		pan_for = Vector2i(W,H)
		auto_wait = 0.0
		if mode == "companion":
			# Start on the clerk, then slide to the first two cards (DEV-026); coming back, on the hologram.
			var c0 := REF.box(mode,"card0",Vector2i.ZERO,Vector2i(art.w,art.h))
			var focus: float = c0.end.x if selected < 0 else REF.box(mode,"holo",Vector2i.ZERO,Vector2i(art.w,art.h)).get_center().x
			pan = W/2.0-focus
			pan_target = pan
			if selected < 0 and motion and art.w > W:
				pan = 0.0
				pan_speed = absf(pan_target)/1.2
				auto_wait = 1.0
		else:
			# Meeting: start on the companion at the left, then slide to the forward button.
			pan = 0.0
			pan_target = lo
			pan_speed = absf(lo)/3.0
			auto_wait = 0.8
			if not motion:
				pan = lo
	if art.w <= W:
		pan = (W-art.w)/2.0
		pan_target = pan
	pan = clampf(pan,lo,0.0) if art.w > W else pan
	pan_target = clampf(pan_target,lo,0.0) if art.w > W else pan_target
	origin = Vector2i(roundi(pan),(H-art.h)/2)
	if mode == "companion":
		for i in range(P.COMPANIONS.size()):
			hits.append([Rect2(_box("card%d" % i)),"card%d" % i])
		hits.append([Rect2(_box("prev")).grow(6),"prev"])
		hits.append([Rect2(_box("next")).grow(6),"next"])
		if selected >= 0:
			var hl := _holo_layout()
			hits.append([Rect2(hl.left),"jprev"])
			hits.append([Rect2(hl.right),"jnext"])
			var jobs: Array = P.COMPANION_JOBS[P.COMPANIONS[selected]]
			for k in range(jobs.size()):
				hits.append([Rect2(_box("st_"+str(jobs[k]))),"job%d" % k])
			hits.append([Rect2(hl.join),"join"])
	else:
		hits.append([Rect2(_box("go")),"go"])
	lay = {"ref":true}

## The hologram panel over the silhouette: the panel, its sign-on plate, and the two arrows beside it.
func _holo_layout() -> Dictionary:
	var r := _box("holo")
	var big := r.size.y >= 170
	var fj := "f11" if big else "f9"
	var jh := K.size_of(fj)+8
	var join := Rect2i(r.position.x+8,r.end.y-6-jh,r.size.x-16,jh)
	var aw := 14 if big else 10
	var ah := maxi(24,r.size.y/4)
	var cy := r.position.y+r.size.y/2
	return {"r":r,"big":big,"fj":fj,"join":join,"left":Rect2i(r.position.x-aw-1,cy-ah/2,aw,ah),"right":Rect2i(r.end.x+1,cy-ah/2,aw,ah)}

## No picture: the five companions as a plain list (the meeting screen is skipped by the view), the chosen one's
## class between arrows, and a sign-on button.
func _layout_companion_list(W: int, H: int) -> void:
	var ox := _ox()
	var y := 40
	var rows := []
	for i in range(P.COMPANIONS.size()):
		rows.append(y)
		hits.append([Rect2(ox+8,y,224,30),"card%d" % i])
		y += 36
	if mode == "companion" and selected >= 0:
		hits.append([Rect2(ox+8,y+4,40,28),"jprev"])
		hits.append([Rect2(ox+192,y+4,40,28),"jnext"])
		hits.append([Rect2(ox+8,H-40,224,28),"join"])
	if mode == "meet":
		hits.clear()
		hits.append([Rect2(ox+8,H-40,224,28),"go"])
	lay = {"rows":rows,"job_y":y+4}

func hit_at(pos: Vector2) -> String:
	for h in hits:
		if h[0].grow(2).has_point(pos):
			return h[1]
	return ""

## Native centres of the tap targets, in order (answers first; the sign button last).
func tap_points() -> Array:
	var out := []
	for h in hits:
		out.append(h[0].get_center())
	return out

# ---------- input (native pixels) ----------
func press(pos: Vector2) -> void:
	pressed = true
	moved = false
	press_at = pos
	press_pan = pan
	press_holo = ref and mode == "companion" and selected >= 0 and _box("holozone").has_point(Vector2i(pos))
	if mode == "record" and not signed and hit_at(pos) == "sign":
		holding = true
		hold = 0.0
		press_ms = Time.get_ticks_msec()
		set_process(true)

func drag(pos: Vector2) -> void:
	if not pressed:
		return
	if pos.distance_to(press_at) > SLOP:
		moved = true
	# Wide pictures pan with the finger (a sideways swipe on a portrait phone).
	if moved and not press_holo and ref and (mode == "companion" or mode == "meet") and art.w > int(size.x):
		pan = clampf(press_pan+pos.x-press_at.x,float(int(size.x)-art.w),0.0)
		pan_target = pan
		auto_wait = 0.0
		_layout()
		queue_redraw()
	if holding and hit_at(pos) != "sign":
		holding = false
		hold = 0.0
		queue_redraw()

func release(pos: Vector2) -> void:
	if not pressed:
		return
	pressed = false
	if holding:
		if not signed and maxf(hold,_held_seconds()) >= SIGN_SECONDS:
			_sign()
			return
		holding = false
		if not signed:
			hold = 0.0
		queue_redraw()
		return
	if not moved:
		activate(hit_at(pos))
	elif press_holo:
		# A sideways swipe on the hologram turns to the next class (swipe left) or the one before.
		var dx := pos.x-press_at.x
		if absf(dx) >= SWIPE and absf(dx) > absf(pos.y-press_at.y):
			_change_job(-1 if dx > 0 else 1)
	elif mode == "companion" or mode == "meet":
		host._report()

func activate(id: String) -> void:
	if id.is_empty() or (signed and mode == "record") or advancing >= 0:
		return
	if id.begins_with("card"):
		# DEV-026: a card chooses the companion and the view slides to the hologram, where its classes are picked;
		# "sign on" there confirms.
		var c := int(id.substr(4))
		if selected != c:
			selected = c
			var saved := str(host.choice.get("companion_job",""))
			job = maxi(0,P.COMPANION_JOBS[P.COMPANIONS[c]].find(saved)) if host.choice.get("companion","") == P.COMPANIONS[c] else 0
			job_t = 1.0
		_layout()
		_show_holo()
		queue_redraw()
		host._report()
	elif id == "jprev" or id == "jnext":
		_change_job(-1 if id == "jprev" else 1)
	elif id.begins_with("job"):
		var k := int(id.substr(3))
		if k != job:
			_change_job(k-job)
	elif id == "join":
		if selected >= 0:
			host._pick_companion(selected,job)
	elif id == "prev" or id == "next":
		_step_pan(-1 if id == "prev" else 1)
	elif id == "go":
		host._to_ship()
	elif id.begins_with("opt"):
		selected = int(id.substr(3))
		advancing = selected
		advance_t = 0.0
		queue_redraw()
		_update_process()
	elif id == "back":
		host._back()
	elif id == "again":
		host._back()

## Turns the hologram to another of the chosen companion's classes (wraps around).
func _change_job(d: int) -> void:
	if selected < 0 or d == 0:
		return
	var n: int = P.COMPANION_JOBS[P.COMPANIONS[selected]].size()
	job = posmod(job+d,n)
	job_dir = 1 if d > 0 else -1
	job_t = 0.0 if motion else 1.0
	_layout()
	queue_redraw()
	_update_process()

## Slides the wide picture so the hologram panel is in the middle of the screen.
func _show_holo() -> void:
	if not ref or art.w <= int(size.x):
		return
	var r := REF.box(mode,"holo",Vector2i.ZERO,Vector2i(art.w,art.h))
	_glide(size.x/2.0-r.get_center().x)

## Slides the wide picture so a card is fully on screen.
func _show_card(c: int) -> void:
	if not ref or art.w <= int(size.x):
		return
	var r := REF.box(mode,"card%d" % c,Vector2i.ZERO,Vector2i(art.w,art.h))
	var W := float(size.x)
	var want := pan
	if r.position.x+pan < 8.0:
		want = 8.0-r.position.x
	elif r.end.x+pan > W-8.0:
		want = W-8.0-r.end.x
	_glide(want)

## Arrows: one card's width to the side.
func _step_pan(dir: int) -> void:
	if not ref or art.w <= int(size.x):
		return
	var pitch := size.x*0.6
	if mode == "companion":
		pitch = REF.box(mode,"card1",Vector2i.ZERO,Vector2i(art.w,art.h)).position.x-REF.box(mode,"card0",Vector2i.ZERO,Vector2i(art.w,art.h)).position.x
	_glide(pan_target-dir*float(pitch))

func _glide(to: float) -> void:
	pan_target = clampf(to,float(int(size.x)-art.w),0.0)
	pan_speed = maxf(240.0,absf(pan_target-pan)*6.0)
	auto_wait = 0.0
	if not motion:
		pan = pan_target
		_layout()
		queue_redraw()
	_update_process()

## Keyboard / test path: completes the signature at once.
func sign_now() -> void:
	if mode == "record" and not signed:
		revealed = true
		_sign()
		set_process(true)

func _sign() -> void:
	signed = true
	holding = false
	hold = SIGN_SECONDS
	signed_at = clock

# ---------- drawing ----------
func _draw() -> void:
	body_items.clear()
	if lay.is_empty():
		return
	K.wall(self,int(size.x),int(size.y))
	if lay.has("loading"):
		K.text(self,int(size.x)/2,int(size.y)/2,t("cp_loading"),"f9","mute","mm")
		return
	if ref:
		draw_texture(art.art,Vector2(origin))
		_draw_motion()
		match mode:
			"question": _draw_question_ref()
			"record": _draw_record_ref()
			"companion": _draw_companion_ref()
			_: _draw_meet_ref()
		return
	match mode:
		"question": _draw_question()
		"record": _draw_record()
		_: _draw_companion_list()

# ---------- reference picture drawing ----------
## Largest pixel face that fits a box (faces keep their own bitmap size, so a small box takes a smaller face).
func _face_for(text: String, max_w: int, max_h: int, bold: bool = false) -> String:
	for f in (["f11b","f9","f7"] if bold else ["f11","f9","f7"]):
		if K.size_of(f)+1 <= max_h and K.width(text,f) <= max_w:
			return f
	return "f7"

func _text_in(r: Rect2i, text: String, c, align: String = "m", bold: bool = false) -> void:
	var f := _face_for(text,r.size.x-2,r.size.y,bold)
	var y := r.position.y+r.size.y/2
	match align:
		"l": K.text(self,r.position.x+2,y,text,f,c,"lm")
		"r": K.text(self,r.end.x-2,y,text,f,c,"rm")
		_: K.text(self,r.position.x+r.size.x/2,y,text,f,c,"mm")

## Covers a box with the colour stored for it (a cleared value box or a baked Korean label).
func _cover(key: String) -> Rect2i:
	var r := _box(key)
	draw_rect(Rect2(r),REF.fill(mode,key))
	return r

const WARM := [0.0,0.04,0.08,0.11,0.08,0.04,0.0,0.0,0.0,0.03,0.05,0.03]

## Light motion over the picture: warm lamps breathe, cyan screens flicker and a scan line runs down them.
func _draw_motion() -> void:
	if not motion:
		return
	var ph := frame % 12
	var a: float = WARM[ph]
	if a > 0.0 and art.has("-warm"):
		draw_texture(art["-warm"],Vector2(origin),Color(1.0,0.82,0.5,a))
	if art.has("-cyan"):
		if ph == 7:
			draw_texture(art["-cyan"],Vector2(origin),Color(0.0,0.05,0.1,0.35))
		var band := maxi(2,int(art.h)/150)
		var y: int = (frame*maxi(3,int(art.h)/100)) % int(art.h)
		draw_texture_rect_region(art["-cyan"],Rect2(origin.x,origin.y+y,art.w,band),Rect2(0,y,art.w,band),Color(0.75,1.0,1.0,0.45))

## Steam rising from a mug: three wisps of single pixels.
func _steam(key: String) -> void:
	if not motion:
		return
	var b := _box(key)
	var sc: float = art.h/MEASURE_H
	for k in range(3):
		var ph := int(((frame*2+k*8) % 24)*sc)
		for j in range(5):
			var yy := b.position.y-ph-j
			var xx := b.position.x+int(k*4*sc)+roundi(sin((yy+k*3)*0.35)*1.5)
			draw_rect(Rect2(xx,yy,1,1),Color(0.8,0.82,0.85,0.5 if j < 2 and ph < int(14*sc) else 0.25))

func _draw_question_ref() -> void:
	var key := "q%d" % (host.q+1)
	if host.locale != "ko":
		_text_in(_cover("title"),t("px_register"),Q_TITLE,"m",true)
	_text_in(_box("progress"),t("px_progress") % [host.q+1,P.QUESTIONS.size()],Q_PROGRESS)
	if host.q > 0:
		# Questions 2-5: the monitor shows a code-drawn scene, the SIGNAL plate becomes the back button.
		var sb := _box("screen")
		var skey := "%d:%dx%d" % [host.q,sb.size.x,sb.size.y]
		if scene_key != skey:
			scene_key = skey
			scene_tex = ImageTexture.create_from_image(K.scene_image(sb.size.x,sb.size.y,false,9+host.q))
		draw_texture(scene_tex,Vector2(sb.position))
		var g := Color("#57d39a")
		var e := maxi(3,sb.size.x/24)
		for c in [[sb.position.x+2,sb.position.y+2,1,1],[sb.end.x-3,sb.position.y+2,-1,1],[sb.position.x+2,sb.end.y-3,1,-1],[sb.end.x-3,sb.end.y-3,-1,-1]]:
			K.line(self,c[0],c[1],c[0]+c[2]*e,c[1],g)
			K.line(self,c[0],c[1],c[0],c[1]+c[3]*e,g)
		_text_in(_cover("signal"),t("px_prev"),"tealb")
	elif motion and (frame/2) % 3 != 2:
		var tc := _box("target").get_center()
		draw_rect(Rect2(tc.x-1,tc.y-1,3,3),Color("#ff5a50"))
		draw_rect(Rect2(tc.x,tc.y,1,1),Color("#fff0dc"))
	_text_in(_box("caption"),t("px_rx") % t(key+"_t"),Q_CAPTION,"l")
	var tb := _box("text")
	var lines: PackedStringArray = lay.lines
	var lh: float = lay.size_t*1.4
	for i in range(lines.size()):
		body_items.append([tb.position.x+4,tb.position.y+tb.size.y/2.0-(lines.size()-1)*lh/2.0+i*lh,lines[i],lay.size_t,Q_INK])
	_steps_in(_box("sign"),0,Q_TITLE,Q_STEP_DONE,Q_STEP_OFF)
	for i in range(lay.opts.size()):
		var o: Dictionary = lay.opts[i]
		var ob := _box("opt%d" % i)
		var sel := i == selected
		var ink: Color = Q_INK
		if sel:
			var bb := _box("optbox%d" % i)
			# Taking the answer: the row fills with light, brightest at first; an earlier answer (after back) blinks.
			if advancing >= 0:
				draw_rect(Rect2(bb),Color(K.C.amber,0.34 if motion and advance_t < 0.12 else 0.18))
			var dim := advancing < 0 and motion and (frame/2) % 2 == 1
			K.rect(self,bb.position.x,bb.position.y,bb.end.x-1,bb.end.y-1,null,"amber")
			K.rect(self,bb.position.x-1,bb.position.y-1,bb.end.x,bb.end.y,null,Color("#96642a") if dim else K.C.amber)
			ink = K.C.amber
		elif advancing >= 0:
			ink = Q_INK_DIM
		body_items.append([ob.position.x+2,ob.position.y+ob.size.y/2.0,o.text,o.size,ink])
	_steam("steam")

## The registration steps on a sign: done steps half lit, this one lit (bold where the face has a bold), later ones
## dim, joined by dots.
func _steps_in(r: Rect2i, current: int, on: Color, done: Color, off: Color) -> void:
	var words := []
	for k in STEPS:
		words.append(t(k))
	var sep := " · "
	var f := _face_for(sep.join(words),r.size.x-12,r.size.y)
	var fb := "f11b" if f == "f11" else f
	var w := K.width(sep,f)*(words.size()-1)
	for i in range(words.size()):
		w += K.width(words[i],fb if i == current else f)
	var x := r.position.x+(r.size.x-w)/2
	var y := r.position.y+r.size.y/2
	for i in range(words.size()):
		var face := fb if i == current else f
		K.text(self,x,y,words[i],face,on if i == current else (done if i < current else off),"lm")
		x += K.width(words[i],face)
		if i < words.size()-1:
			K.text(self,x,y,sep,f,off,"lm")
			x += K.width(sep,f)

## Wide pictures: a plate fixed to the top of the screen with the steps over the screen's title.
func _top_plate(current: int, title: String) -> void:
	var W := int(size.x)
	var words := []
	for k in STEPS:
		words.append(t(k))
	var steps := " · ".join(words)
	var f := "f9" if maxi(K.width(steps,"f9"),K.width(title,"f9")) <= W-36 else "f7"
	var w := maxi(K.width(steps,f)+12,K.width(title,f))+16
	var r := Rect2i(W/2-w/2,4,w,K.size_of(f)*2+13)
	K.rect(self,r.position.x,r.position.y,r.end.x-1,r.end.y-1,Color(0.08,0.07,0.12,0.9),Color("#8a6a3a"))
	_steps_in(Rect2i(r.position.x,r.position.y+3,r.size.x,K.size_of(f)+2),current,K.C.amber,STEP_DONE,STEP_OFF)
	K.text(self,W/2,r.end.y-4-K.size_of(f)/2,title,f,"amber","mm")

func _draw_record_ref() -> void:
	var c: Dictionary = host.choice
	var ko: bool = host.locale == "ko"
	var labels: Dictionary = REF.spec(mode).labels
	_steps_in(_box("sign"),1,R_STEP_ON,R_STEP_DONE,R_STEP_OFF)
	# Skill names: the picture's own Korean names, or this language's names in the same column; a longer name pushes
	# the bars right rather than running under them.
	var name_end := 0
	for key in labels:
		if key.begins_with("sk") and key.substr(2).is_valid_int():
			var r := _box(key)
			if not ko:
				var nf := _face_for("Mm",999,r.size.y)
				draw_rect(Rect2(r),REF.fill(mode,key))
				var name: String = t(P.SKILLS[int(key.substr(2))])
				K.text(self,r.position.x+2,r.position.y+r.size.y/2,name,nf,R_INK,"lm")
				name_end = maxi(name_end,r.position.x+2+K.width(name,nf)+3)
			continue
		var fill := REF.fill(mode,key)
		var ink := R_LIGHT if fill.get_luminance() < 0.45 else R_INK
		if key == "hold" and signed:
			_text_in(_cover(key),t("px_signed"),ink,"m",true)
		elif not ko:
			var left: bool = key.begins_with("l_") or key in ["skills","factions","sign_line"]
			_text_in(_cover(key),t(str(labels[key].text)),ink,"l" if left else "m",key == "head")
	var rows := {"v_name":t("px_no_name"),"v_main":t(c.main) if revealed else t("px_reviewing"),
		"v_support":t(c.support),"v_origin":t(c.origin)}
	for k in rows:
		_text_in(_box(k),rows[k],R_FADED if k == "v_main" and not revealed else R_INK,"l")
	# Proficiency: 20 cells of 5 points over the 0-100 scale, in the picture's own rows.
	var values := P.skills(c.main,c.support,c.origin)
	for i in range(P.SKILLS.size()):
		var b := _box("skill%d" % i)
		var v: int = values[P.SKILLS[i]]
		var vf := _face_for("100",60,b.size.y)
		var x0 := maxi(b.position.x+3,name_end)
		var x1 := b.end.x-K.width("100",vf)-5
		var pitch := maxf(2.0,(x1-x0)/20.0)
		var ch := maxi(3,int(b.size.y*0.5))
		var cy := b.position.y+(b.size.y-ch)/2
		for j in range(20):
			var cx0 := x0+int(j*pitch)
			draw_rect(Rect2(cx0,cy,maxi(1,x0+int((j+1)*pitch)-1-cx0),ch),R_RED if revealed and j < roundi(v/5.0) else R_CELL)
		K.text(self,b.end.x-2,b.position.y+b.size.y/2,str(v) if revealed else "?",vf,R_INK,"rm")
	# Factions (DEV-018 ladder; DEV-021 -100..+100 values in five named bands; the tick is the exact value).
	var standing := P.standing(c.origin)
	for i in range(P.FACTIONS.size()):
		var b := _box("fac%d" % i)
		var v: int = standing[P.FACTIONS[i]]
		var bnd := P.band(v)
		var wf := _face_for(t("rel_0"),80,b.size.y)
		var ww := 0
		for r in range(-2,3):
			ww = maxi(ww,K.width(t("rel_%d" % r),wf))
		var x0 := b.position.x+3
		var step := (b.end.x-ww-6-x0)/5.0
		var w := maxi(3,int(step)-2)
		var ch := maxi(4,int(b.size.y*0.62))
		var cy := b.position.y+(b.size.y-ch)/2
		for k in range(5):
			var on := k-2 == bnd
			var cx0 := x0+int(k*step)
			draw_rect(Rect2(cx0,cy,w,ch),(R_RED if bnd < 0 else (R_ALLY if bnd > 0 else R_FADED)) if on else R_CELL)
			K.rect(self,cx0,cy,cx0+w-1,cy+ch-1,null,R_CELL_LINE)
		var lo: int = ([-100]+P.BAND_EDGES)[bnd+2]
		var hi: int = (P.BAND_EDGES+[100])[bnd+2]
		var tx := x0+int((bnd+2)*step)+1+clampi(roundi(float(v-lo)/float(hi-lo)*(w-3)),0,w-3)
		K.line(self,tx,cy-1,tx,cy+ch,R_INK)
		K.text(self,b.end.x-2,b.position.y+b.size.y/2,t("rel_%d" % bnd),wf,R_RED if bnd < 0 else (R_ALLY if bnd > 0 else R_INK),"rm")
	# Stamp: waits, then lands with two shrinking rings.
	var sb := _box("stamp")
	if revealed:
		var since := clock-STAMP_AT
		var grow := 6 if since < 0.06 else (3 if since < 0.12 else 0)
		if grow > 0:
			K.rect(self,sb.position.x-grow,sb.position.y-grow,sb.end.x-1+grow,sb.end.y-1+grow,null,Color(R_RED,0.5))
		K.rect(self,sb.position.x,sb.position.y,sb.end.x-1,sb.end.y-1,null,R_RED)
		K.rect(self,sb.position.x+2,sb.position.y+2,sb.end.x-3,sb.end.y-3,null,R_RED)
		_text_in(sb.grow(-3),t(c.main),R_RED)
	else:
		_text_in(sb,t("px_pending"),R_FADED)
	if signed:
		var lb := _box("line")
		_signature(lb.position.x+2,lb.position.y-3,clampi(lb.size.x/5,6,12))
	if hold > 0.0:
		var bb := _box("sign_btn")
		var p := clampf(hold/SIGN_SECONDS,0.0,1.0)
		draw_rect(Rect2(bb.position.x+6,bb.end.y-5,int((bb.size.x-12)*p),2),K.C.amber)
	_steam("steam")

## A small dark plate with one or two centred lines of pixel text.
func _plate(y: int, lines: Array, colors: Array) -> Rect2i:
	var W := int(size.x)
	var f := "f9"
	var w := 0
	for l in lines:
		w = maxi(w,K.width(l,f))
	if w > W-20:
		f = "f7"
		w = 0
		for l in lines:
			w = maxi(w,K.width(l,f))
	var lh := K.size_of(f)+3
	var r := Rect2i(W/2-(w+14)/2,y,w+14,lines.size()*lh+6)
	K.rect(self,r.position.x,r.position.y,r.end.x-1,r.end.y-1,Color(0.08,0.07,0.12,0.9),Color("#8a6a3a"))
	for i in range(lines.size()):
		K.text(self,W/2,r.position.y+3+lh/2+i*lh,lines[i],f,colors[i],"mm")
	return r

## "Name · class": the class on the hologram for the chosen companion, else the first it offers.
func _companion_line(i: int) -> String:
	var id: String = P.COMPANIONS[i]
	var jobs: Array = P.COMPANION_JOBS[id]
	return t("cp_line") % [t(id+"_n"),t(str(jobs[job if i == selected else 0]))]

func _draw_companion_ref() -> void:
	_draw_clerk()
	_draw_stations()
	_draw_holo()
	if selected >= 0:
		var r := _box("card%d" % selected)
		var dim := motion and (frame/3) % 2 == 1
		K.rect(self,r.position.x-1,r.position.y-1,r.end.x,r.end.y,null,"amber")
		K.rect(self,r.position.x-2,r.position.y-2,r.end.x+1,r.end.y+1,null,Color("#fff0b0") if dim else K.C.amber)
	_top_plate(2,t("cp_title"))
	var bottom := 0
	for i in range(P.COMPANIONS.size()):
		bottom = maxi(bottom,_box("card%d" % i).end.y)
	var lines := [_companion_line(selected)] if selected >= 0 else [t("cp_hint")]
	var y := mini(bottom+4,int(size.y)-lines.size()*13-8)
	_plate(y,lines,["amber"] if selected >= 0 else ["ink"])

## DEV-026 clerk idle (stage 1, only the picture's own pixels moved): her head and shoulders rise one pixel on the
## in-breath, the sleeping cat's back more slowly, and steam leaves her mug. Off with reduced motion.
func _draw_clerk() -> void:
	if not motion:
		return
	for part in [["breath",24,10],["cat",32,14]]:
		var ph: int = frame % int(part[1])
		if ph >= int(part[2]):
			continue
		var b := _box(str(part[0]))
		var src := Rect2(b.position.x-origin.x,b.position.y-origin.y,b.size.x,b.size.y)
		draw_texture_rect_region(art.art,Rect2(b.position.x,b.position.y-1,b.size.x,b.size.y),src)
	_steam("steam")

## A pixel ellipse inside a box: outline only, or filled.
func _ellipse(r: Rect2i, c: Color, fill: bool = false) -> void:
	var cx := r.position.x+(r.size.x-1)/2.0
	var cy := r.position.y+(r.size.y-1)/2.0
	var rx := maxf(1.0,(r.size.x-1)/2.0)
	var ry := maxf(1.0,(r.size.y-1)/2.0)
	for x in range(r.position.x,r.end.x):
		var u := (x-cx)/rx
		var dy := ry*sqrt(maxf(0.0,1.0-u*u))
		var y0 := roundi(cy-dy)
		var y1 := roundi(cy+dy)
		if fill:
			draw_rect(Rect2(x,y0,1,y1-y0+1),c)
		else:
			draw_rect(Rect2(x,y0,1,1),c)
			draw_rect(Rect2(x,y1,1,1),c)
	if not fill:
		for y in range(r.position.y,r.end.y):
			var v := (y-cy)/ry
			var dx := rx*sqrt(maxf(0.0,1.0-v*v))
			draw_rect(Rect2(roundi(cx-dx),y,1,1),c)
			draw_rect(Rect2(roundi(cx+dx),y,1,1),c)

## The ring's stations: the vanguard's drawn one (the picture has no icon for it), then a light on the chosen
## companion's classes: amber on the one shown, cyan on the other.
func _draw_stations() -> void:
	var d := _box("d_vanguard")
	_ellipse(d,Color("#3b3550"),true)
	_ellipse(Rect2i(d.position.x,d.position.y,d.size.x,d.size.y-1),Color("#e0a36a"))
	var st := _box("st_vanguard")
	var bk := maxi(1,roundi(2.0*art.h/MEASURE_H))
	var sx := st.position.x+(st.size.x-10*bk)/2
	var sy := d.position.y+d.size.y/2-12*bk
	for row in range(SHIELD.size()):
		var line: String = SHIELD[row]
		for col in range(line.length()):
			var ch := line[col]
			if ch != ".":
				draw_rect(Rect2(sx+col*bk,sy+row*bk,bk,bk),SHIELD_C[ch])
	if selected < 0:
		return
	var jobs: Array = P.COMPANION_JOBS[P.COMPANIONS[selected]]
	for k in range(jobs.size()):
		var r := _box("d_"+str(jobs[k])).grow(2)
		if k == job:
			var lit := not motion or (frame/2) % 3 != 2
			_ellipse(r,K.C.amber if lit else Color("#9a6a2a"))
			_ellipse(r.grow(1),Color(K.C.amber,0.45))
		else:
			_ellipse(r,Color(HOLO_LINE,0.7))

## The hologram panel over the silhouette: before a card, a hint; then the class shown (slides in from the side of
## the swipe), what it does in a fight and out of one, the skill it trains and its row, and the sign-on plate.
func _draw_holo() -> void:
	var hl := _holo_layout()
	var r: Rect2i = hl.r
	draw_rect(Rect2(r),HOLO_FILL)
	K.rect(self,r.position.x,r.position.y,r.end.x-1,r.end.y-1,null,HOLO_LINE)
	K.rect(self,r.position.x+2,r.position.y+2,r.end.x-3,r.end.y-3,null,HOLO_INNER)
	var cx := r.position.x+r.size.x/2
	var big: bool = hl.big
	var fd := "f9" if big else "f7"
	if selected < 0:
		var hint := K.wrap(t("cp_pick"),fd,r.size.x-16)
		var lh := K.size_of(fd)+3
		for i in range(hint.size()):
			K.text(self,cx,r.position.y+r.size.y/2-(hint.size()-1)*lh/2+i*lh,hint[i],fd,HOLO_INK,"mm")
		return
	var id: String = P.COMPANIONS[selected]
	var jobs: Array = P.COMPANION_JOBS[id]
	var jn: String = jobs[job]
	var e := 1.0-pow(1.0-job_t,2.0)
	var off := roundi((1.0-e)*10.0*job_dir)
	var fh := "f9" if big else "f7"
	var fn := "f11b" if big else "f9"
	var join: Rect2i = hl.join
	var avail := join.position.y-6-(r.position.y+6)
	var head := K.size_of(fh)+4+K.size_of(fn)+6
	var skill := K.wrap(t("cp_skill") % t(P.JOB_SKILL[jn])+" · "+t("row_"+P.ROW[jn]),fd,r.size.x-14)
	var body := K.wrap(t(jn+"_c"),fd,r.size.x-14)+K.wrap(t(jn+"_f"),fd,r.size.x-14)
	var lh := K.size_of(fd)+2
	if head+(body.size()+skill.size())*lh+6 > avail:
		body = K.wrap(t(jn+"_c"),fd,r.size.x-14)
	if head+(body.size()+skill.size())*lh+6 > avail:
		fd = "f7"
		lh = K.size_of(fd)+2
		body = K.wrap(t(jn+"_c"),fd,r.size.x-14)
		skill = K.wrap(t("cp_skill") % t(P.JOB_SKILL[jn])+" · "+t("row_"+P.ROW[jn]),fd,r.size.x-14)
	# The block sits in the middle of the space above the sign-on plate.
	var block := head+body.size()*lh+7+skill.size()*lh
	var y := r.position.y+6+maxi(0,(avail-block)/2)
	K.text(self,cx,y+K.size_of(fh)/2,t("cp_jobs") % [t(id+"_n"),job+1,jobs.size()],fh,HOLO_MUTE,"mm")
	y += K.size_of(fh)+4
	K.text(self,cx+off,y+K.size_of(fn)/2,t(jn),fn,HOLO_WHITE,"mm")
	y += K.size_of(fn)+6
	for l in body:
		K.text(self,cx+off,y+lh/2,l,fd,HOLO_INK,"mm")
		y += lh
	y += 3
	K.line(self,r.position.x+10,y,r.end.x-11,y,HOLO_INNER)
	y += 4
	for l in skill:
		K.text(self,cx+off,y+lh/2,l,fd,HOLO_INK,"mm")
		y += lh
	var lit := not motion or (frame/3) % 2 == 0
	K.rect(self,join.position.x,join.position.y,join.end.x-1,join.end.y-1,Color("#3a2a12"),K.C.amber if lit else Color("#9a6a2a"))
	K.text(self,cx,join.position.y+join.size.y/2,t("cp_join"),hl.fj,"amber","mm")
	for side in [[hl.left,"◀"],[hl.right,"▶"]]:
		var a: Rect2i = side[0]
		K.text(self,a.position.x+a.size.x/2,a.position.y+a.size.y/2,str(side[1]),"f9",HOLO_WHITE,"mm")

func _draw_meet_ref() -> void:
	_top_plate(2,t("cp_joined") % _joined_name())
	if motion and (frame/3) % 2 == 0:
		var g := _box("go")
		K.rect(self,g.position.x-1,g.position.y-1,g.end.x,g.end.y,null,"amber")

## "Name · class" of the companion who signed on (meeting screen).
func _joined_name() -> String:
	var id := str(host.choice.get("companion",P.COMPANIONS[0]))
	var jn := str(host.choice.get("companion_job",""))
	return t(id+"_n")+(" · "+t(jn) if not jn.is_empty() else "")

## Without the pictures: the five companions as a plain list, or the meeting as one line and a button.
func _draw_companion_list() -> void:
	var ox := _ox()
	var H := int(size.y)
	if mode == "meet":
		K.text(self,ox+120,H/2,t("cp_joined") % _joined_name(),"f11b","amber","mm")
		K.rect(self,ox+8,H-40,ox+231,H-13,"teald","tealb")
		K.text(self,ox+120,H-27,t("cp_go"),"f11","ink","mm")
		return
	K.text(self,ox+120,20,t("cp_title"),"f11b","amber","mm")
	for i in range(lay.rows.size()):
		var y: int = lay.rows[i]
		var sel := i == selected
		K.rect(self,ox+8,y,ox+231,y+29,"amberbg" if sel else "panel","amber" if sel else "pline")
		K.text(self,ox+16,y+15,_companion_line(i),"f11","amber" if sel else "ink","lm")
	if selected < 0:
		K.text(self,ox+120,H-20,t("cp_hint"),"f9","mute","mm")
		return
	var jy: int = lay.job_y
	var jobs: Array = P.COMPANION_JOBS[P.COMPANIONS[selected]]
	K.text(self,ox+28,jy+14,"◀","f11","ink","mm")
	K.text(self,ox+212,jy+14,"▶","f11","ink","mm")
	K.text(self,ox+120,jy+14,"%s  %d / %d" % [t(str(jobs[job])),job+1,jobs.size()],"f11","amber","mm")
	K.rect(self,ox+8,H-40,ox+231,H-13,"teald","tealb")
	K.text(self,ox+120,H-27,t("cp_join"),"f11","ink","mm")

func _draw_question() -> void:
	var ox := _ox()
	var key := "q%d" % (host.q+1)
	var tp: int = lay.top
	# LED sign
	K.rect(self,ox+8,16+tp,ox+96,42+tp,"amberbg","amberd")
	K.text(self,ox+52,23+tp,t("px_register"),"f9","amber","mm")
	K.text(self,ox+52,35+tp,t("px_progress") % [host.q+1,P.QUESTIONS.size()],"f7","rustl","mm")
	K.rect(self,ox+180,20+tp,ox+232,38+tp,Color("#0d1a18"),"teald")
	if host.q > 0:
		K.text(self,ox+206,29+tp,t("px_prev"),"f9","tealb","mm")
	else:
		K.text(self,ox+206,29+tp,"SIGNAL","f7","green","mm")
	# Monitor
	var mb: int = lay.mb
	K.rect(self,ox+10,48+tp,ox+229,mb,Color("#3b4146"))
	K.rect(self,ox+12,50+tp,ox+227,mb-2,Color("#2a2f34"))
	K.line(self,ox+12,50+tp,ox+227,50+tp,Color("#5d666b"))
	for p in [[15,53+tp],[224,53+tp],[15,mb-5],[224,mb-5]]:
		K.point(self,ox+p[0],p[1],Color("#8a9296"))
	var sh := mb-74-tp
	var skey := "%d:%d" % [host.q,sh]
	if scene_key != skey:
		scene_key = skey
		scene_tex = ImageTexture.create_from_image(K.scene_image(206,sh,host.q == 0,9+host.q))
	draw_texture(scene_tex,Vector2(ox+17,55+tp))
	K.rect(self,ox+17,mb-18,ox+222,mb-5,Color("#141719"))
	K.text(self,ox+21,mb-11,t("px_rx") % t(key+"_t"),"f7","tealb","lm")
	# Dialogue window
	var wy: int = lay.wy
	K.window(self,ox+8,wy,224,lay.wh,t(key+"_t"))
	for i in range(lay.text.size()):
		body_items.append([ox+15,wy+25+i*15,lay.text[i],"b10","ink"])
	# Answers: a device key letter, no skill hints (DEV-020)
	for i in range(lay.options.size()):
		var o: Dictionary = lay.options[i]
		var y: int = o.y
		var sel := i == selected
		K.rect(self,ox+8,y,ox+231,y+o.h-1,"amberbg" if sel else "panel","amber" if sel else "pline")
		var ky: int = y+o.h/2-7
		K.rect(self,ox+12,ky,ox+25,ky+13,"well","amber" if sel else "plite")
		K.text(self,ox+19,ky+7,KEYS[i],"f9","amber" if sel else "tealb","mm")
		var n: int = o.lines.size()
		for j in range(n):
			body_items.append([ox+32,y+o.h/2-(n-1)*7+j*14,o.lines[j],o.font,"amber" if sel else "ink"])
	var hy: int = lay.hint_y
	K.rect(self,ox+8,hy,ox+231,hy+26,"well","teald")
	K.text(self,ox+120,hy+13,t("px_pick"),"f9","mute","mm")

## Smooth body text, drawn by the PixelStage above the pixels at screen resolution (DEV-019 option C).
func draw_overlay(ci: CanvasItem, stage) -> void:
	var px: float = float(stage.k)
	for b in body_items:
		var sz: float = float(K.BODY[b[3]]) if b[3] is String else float(b[3])
		K.body_line(ci,stage.to_overlay(Vector2(b[0],b[1])),b[2],sz*px,stage.unit(),b[4])

## Native rectangles that hold smooth text (the web pixel check skips them).
func smooth_rects() -> Array:
	var out := []
	if mode != "question" or lay.is_empty() or lay.has("loading"):
		return out
	if ref:
		var tb := _box("text")
		out.append(Rect2(tb))
		for i in range(lay.opts.size()):
			out.append(Rect2(_box("opt%d" % i)))
		return out
	var ox := _ox()
	out.append(Rect2(ox+13,lay.wy+16,216,lay.text.size()*15+5))
	for o in lay.options:
		out.append(Rect2(ox+29,o.y+1,201,o.h-2))
	return out

func _draw_record() -> void:
	var x: int = lay.x
	var y: int = lay.y
	var w: int = lay.w
	var h: int = lay.h
	var by: int = lay.by
	var ox := _ox()
	var c: Dictionary = host.choice
	# Paper with ring binding and a drop shadow
	K.rect(self,x+3,y+3,x+w+2,y+h+2,"shadow")
	K.rect(self,x,y,x+w-1,y+h-1,"paper","paper2")
	for yy in range(y+8,y+h-4,14):
		K.rect(self,x-3,yy,x+2,yy+3,"ring")
	K.rect(self,x+8,y+8,x+w-9,y+22,"red")
	K.text(self,x+w/2,y+15,t("px_registry"),"f11b","paper","mm")
	K.poly(self,[[x+w-30,y+4],[x+w-16,y+4],[x+w-16,y+20],[x+w-23,y+26],[x+w-30,y+20]],"redl",Color("#6b1e1a"))
	K.point(self,x+w-23,y+13,"paper")
	# Portrait slot (empty until a character passes the character gates)
	var px := x+10
	var py := y+30
	K.rect(self,px,py,px+57,py+69,"paper2",Color("#9c927c"))
	for i in range(0,58+70,6):
		K.line(self,px+maxi(0,i-69),py+mini(69,i),px+mini(57,i),py+maxi(0,i-57),Color("#d9d0bb"))
	K.text(self,px+29,py+35,t("px_portrait"),"f9","faded","mm")
	var job := t(c.main) if revealed else t("px_reviewing")
	var rows := [[t("px_name"),t("px_no_name")],[t("px_main"),job],[t("px_support"),t(c.support)],[t("px_origin"),t(c.origin)]]
	var ry := py
	for r in rows:
		K.rect(self,px+62,ry,px+105,ry+15,"redl")
		K.text(self,px+66,ry+8,r[0],"f9","paper","lm")
		K.rect(self,px+105,ry,x+w-11,ry+15,null,"cellline")
		var face := "f11" if K.width(r[1],"f11") <= x+w-11-(px+110)-2 else "f9"
		K.text(self,px+110,ry+8,r[1],face,"pink" if r[1] != t("px_reviewing") else "faded","lm")
		ry += 18
	# Proficiency: 20 cells of 5 points over the 0-100 scale
	var sy := y+108
	K.rect(self,x+8,sy,x+w-9,sy+12,"red")
	K.text(self,x+12,sy+6,t("skills"),"f9","paper","lm")
	var values := P.skills(c.main,c.support,c.origin)
	var yy := sy+17
	var name_w := 0
	for s in P.SKILLS:
		name_w = maxi(name_w,K.width(t(s),"f9"))
	var bx := x+12+maxi(26,name_w+4)
	var pitch := mini(7,(x+w-28-bx)/20)
	for s in P.SKILLS:
		var v: int = values[s]
		K.text(self,x+12,yy+5,t(s),"f9","pink","lm")
		for i in range(20):
			K.rect(self,bx+i*pitch,yy+1,bx+i*pitch+pitch-2,yy+8,"red" if revealed and i < roundi(v/5.0) else "cell")
		K.text(self,x+w-12,yy+5,str(v) if revealed else "?","f9","pink","rm")
		yy += 13
	# Factions (DEV-018 ladder; DEV-021 -100..+100 values in five named bands)
	var fy := yy+5
	K.rect(self,x+8,fy,x+w-9,fy+12,"red")
	K.text(self,x+12,fy+6,t("factions"),"f9","paper","lm")
	var standing := P.standing(c.origin)
	yy = fy+17
	var fname_w := 0
	var word_w := 0
	for f in P.FACTIONS:
		fname_w = maxi(fname_w,K.width(t("f_"+f),"f9"))
	for v in range(-2,3):
		word_w = maxi(word_w,K.width(t("rel_%d" % v),"f9"))
	var lad_l := x+12+fname_w+6
	var rx := x+w-12-word_w-5
	var step := mini(17,(rx-lad_l)/5)
	var fx := maxi(lad_l,mini(x+82,rx-step*5))
	for f in P.FACTIONS:
		var v: int = standing[f]
		var bnd := P.band(v)
		K.text(self,x+12,yy+5,t("f_"+f),"f9","pink","lm")
		for s in range(5):
			var on := s-2 == bnd
			var fill = ("redl" if bnd < 0 else ("ally" if bnd > 0 else "faded")) if on else "cell"
			K.rect(self,fx+s*step,yy,fx+s*step+step-3,yy+9,fill,"cellline")
		# Exact value as a tick inside the lit cell (DEV-021: a +10 lean shows right of centre in "neutral").
		var lo: int = ([-100]+P.BAND_EDGES)[bnd+2]
		var hi: int = (P.BAND_EDGES+[100])[bnd+2]
		var cx := fx+(bnd+2)*step
		var tx := cx+1+clampi(roundi(float(v-lo)/float(hi-lo)*(step-5)),0,step-5)
		K.line(self,tx,yy-1,tx,yy+10,"pink")
		K.text(self,x+w-12,yy+5,t("rel_%d" % bnd),"f9","pink","rm")
		yy += 13
	# Stamp: waits, then lands with two shrinking rings (no fractional scaling of pixels)
	var sx := x+w-62
	var sy2 := y+h-34
	if revealed:
		var since := clock-STAMP_AT
		var grow := 6 if since < 0.06 else (3 if since < 0.12 else 0)
		if grow > 0:
			K.rect(self,sx-grow,sy2-grow,sx+48+grow,sy2+22+grow,null,Color(C_stamp(),0.5))
		K.rect(self,sx,sy2,sx+48,sy2+22,null,"redl")
		K.rect(self,sx+2,sy2+2,sx+46,sy2+20,null,"redl")
		var stamp := t(c.main)
		K.text(self,sx+24,sy2+11,stamp,"f9" if K.width(stamp,"f9") <= 42 else "f7","redl","mm")
	else:
		K.rect(self,sx,sy2,sx+48,sy2+22,null,"cellline")
		K.text(self,sx+24,sy2+11,t("px_pending"),"f9","faded","mm")
	K.text(self,x+12,y+h-18,t("px_sign_line"),"f9","faded","lm")
	var lx := x+12+K.width(t("px_sign_line"),"f9")+4
	K.line(self,lx,y+h-12,lx+60,y+h-12,"faded")
	if signed:
		_signature(lx+2,y+h-16)
	# Bottom row: answer again (small) and hold-to-sign
	K.rect(self,ox+12,by,ox+76,by+20,"well","pline")
	K.text(self,ox+44,by+10,t("px_again_short"),"f9","mute","mm")
	var pts := [[ox+90,by],[ox+220,by],[ox+228,by+8],[ox+228,by+20],[ox+82,by+20],[ox+82,by+8]]
	K.poly(self,pts,"teald","tealb")
	K.text(self,ox+155,by+9,t("px_hold_sign") if not signed else t("px_signed"),"f11","ink","mm")
	if hold > 0.0:
		var p := clampf(hold/SIGN_SECONDS,0.0,1.0)
		K.rect(self,ox+86,by+16,ox+86+int(138*p),by+17,"amber")

static func C_stamp() -> Color:
	return K.C.redl

func _signature(x: int, y: int, strokes: int = 12) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var px := x
	var py := y
	for i in range(strokes):
		var nx := px+rng.randi_range(3,6)
		var ny := y+rng.randi_range(-3,3)
		K.line(self,px,py,nx,ny,Color("#2a3b6e"))
		px = nx
		py = ny
