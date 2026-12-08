extends Control
## DEV-019/020 pixel screens for STEP 03, drawn at native resolution inside a PixelStage.
## X1 station monitor (questions) and X2 paper registry (captain record), after the approved mocks in
## docs/design-system/visuals/dev-019/pixel-mock/draw.py. Answers never show which skill they raise (DEV-020),
## and the result cannot be edited: only "answer again" (V1). The portrait stays an empty slot until a
## character passes the character gates (CHAR-VISUAL-QA-01).
const K = preload("res://src/ui/pixel_kit.gd")
const P = preload("res://src/start_profile.gd")
const COLUMN := 240
const STAMP_AT := 0.6
const SIGN_SECONDS := 1.0
const LEAVE_AFTER := 0.45
const SLOP := 7.0
const KEYS := ["A","B","C","D"]
const MONITOR_MAX := 210
const PAPER_MAX := 400

var host
var mode := "question"
var selected := -1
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
## Body lines for the stage overlay: [left x, centre y (native), text, key, colour], rebuilt on each draw.
var body_items: Array = []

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
	selected = -1
	_reset_press()
	set_process(false)
	refresh()

func show_record(instant: bool = false) -> void:
	mode = "record"
	clock = STAMP_AT + 1.0 if instant else 0.0
	revealed = instant
	hold = 0.0
	holding = false
	signed = false
	_reset_press()
	set_process(not instant)
	refresh()

func _reset_press() -> void:
	pressed = false
	moved = false
	holding = false
	hold = 0.0

func refresh() -> void:
	_layout()
	queue_redraw()

func _process(dt: float) -> void:
	clock += dt
	if not revealed and clock >= STAMP_AT:
		revealed = true
	if holding and not signed:
		hold = maxf(hold+dt,_held_seconds())
		if hold >= SIGN_SECONDS:
			_sign()
	if signed and clock - signed_at >= LEAVE_AFTER:
		set_process(false)
		host._to_ship()
		return
	queue_redraw()
	# Idle once the stamp has landed and nothing is held: no per-frame redraw.
	if revealed and clock > STAMP_AT+0.2 and not holding and not signed:
		set_process(false)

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
		hits.append([Rect2(ox+8,hint_y,224,27),"confirm"])
	else:
		var ph := mini(H-59,PAPER_MAX)
		var py := 20+(H-59-ph)/2
		var by := py+ph+10
		lay = {"x":ox+12,"y":py,"w":216,"h":ph,"by":by}
		hits.append([Rect2(ox+12,by,65,21),"again"])
		hits.append([Rect2(ox+82,by,147,21),"sign"])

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

func activate(id: String) -> void:
	if id.is_empty() or signed:
		return
	if id.begins_with("opt"):
		var i := int(id.substr(3))
		if selected == i:
			host._answer(i)
		else:
			selected = i
			queue_redraw()
	elif id == "confirm" and selected >= 0:
		host._answer(selected)
	elif id == "back":
		host._back()
	elif id == "again":
		host._back()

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
	if mode == "question":
		_draw_question()
	else:
		_draw_record()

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
	K.rect(self,ox+8,hy,ox+231,hy+26,"well","amber" if selected >= 0 else "teald")
	K.text(self,ox+120,hy+13,t("px_again") if selected >= 0 else t("px_pick"),"f9","amber" if selected >= 0 else "mute","mm")

## Smooth body text, drawn by the PixelStage above the pixels at screen resolution (DEV-019 option C).
func draw_overlay(ci: CanvasItem, stage) -> void:
	var px: float = float(stage.k)
	for b in body_items:
		K.body_line(ci,stage.to_overlay(Vector2(b[0],b[1])),b[2],K.BODY[b[3]]*px,stage.unit(),b[4])

## Native rectangles that hold smooth text (the web pixel check skips them).
func smooth_rects() -> Array:
	var out := []
	if mode != "question" or lay.is_empty():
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

func _signature(x: int, y: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var px := x
	var py := y
	for i in range(12):
		var nx := px+rng.randi_range(3,6)
		var ny := y+rng.randi_range(-3,3)
		K.line(self,px,py,nx,ny,Color("#2a3b6e"))
		px = nx
		py = ny
