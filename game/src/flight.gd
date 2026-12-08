extends Node2D
const MODEL = preload("res://src/world.gd")
const SKY = preload("res://art/nebula.svg")
const SHIP = preload("res://art/courier.svg")
const MOON = preload("res://art/verdant-moon.svg")
const PORT = preload("res://art/port.svg")
const NPC = preload("res://art/freighter.svg")
const RELAY = preload("res://art/relay.svg")
const SURFACE_VIEW = preload("res://src/surface_view.gd")
var ground_view := SURFACE_VIEW.new()
const CABIN_VIEW=preload("res://src/cabin_view.gd")
var cabin_view:=CABIN_VIEW.new()
## STEP 05 (DEV-024): first-voyage distress event view and help panel.
const VOYAGE_VIEW=preload("res://src/voyage_view.gd")
const OPENING_LOCALE=preload("res://src/opening_locale.gd")
var voyage_view:=VOYAGE_VIEW.new()
var distress_panel:=false
## D159: shared world rules view (ice, nebula, lightning).
const RULES_VIEW=preload("res://src/rules_view.gd")
var rules_view:=RULES_VIEW.new()
var warned_once:=false
const INK := Color("#101a2a")
const WHITE := Color("#e9ecdf")
const MINT := Color("#a7ebd7")
const GOLD := Color("#e6bc89")
const SAVE := "user://first_light_v1.json"
const SHIP_LABEL := {"sparrow":"SPARROW-CLASS COURIER","lantern":"LANTERN-CLASS SURVEYOR","mule":"MULE-CLASS WORKSHIP"}
var world := MODEL.new()
# QA-only practice is an isolated, disposable world. Never save it as a voyage.
var voyage_world:MODEL = null
var practice_active:=false
var web_qa:=false
var web_last_state:=""
var font := ThemeDB.fallback_font
const STYLE_CACHE = preload("res://src/ui/style_cache.gd")
var panel_styles := STYLE_CACHE.new()
var finger := -1
var pending_action := ""
var crew_panel := false
var deck_panel := false
var deck_draft:Array[String]=[]
# Separate combat pointer preserves the primary movement drag.
var combat_finger := -1
var combat_pointer_action := ""
var reduce_motion := false
var combat_audio: AudioStreamPlayer
var combat_serial := 0
var impact_sound: AudioStreamWAV
var miss_sound: AudioStreamWAV
var hurt_sound: AudioStreamWAV
var start := Vector2.ZERO
var pointer := Vector2.ZERO
var steer := Vector2.ZERO
var cam := Vector2.ZERO
var zoom := 1.0
var stars: Array[Vector3] = []
var message := ""
var message_time := 0.0
var save_time := 0.0
var audio: AudioStreamPlayer
var chime: AudioStreamWAV
var ambient: AudioStreamPlayer
var muted := false
var paused := false
var test_mode := false
var fresh_journey := false
# DEV-016: confirmed STEP 03/04 profile for a fresh voyage.
var start_profile := {}

func _ready() -> void:
	# Preserve the baseline gameplay viewport; title alone expands to landscape.
	if not test_mode:
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		var title_cfg := ConfigFile.new()
		if FileAccess.file_exists("user://title_settings.cfg") and title_cfg.load("user://title_settings.cfg") == OK:
			muted = bool(title_cfg.get_value("audio","muted",false))
			reduce_motion = bool(title_cfg.get_value("accessibility","reduced_motion",false))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	voyage_view.setup("en" if test_mode else OPENING_LOCALE.saved_locale())
	var rng := RandomNumberGenerator.new()
	rng.seed = 319
	for i in range(190):
		stars.append(Vector3(rng.randf_range(0,1200),rng.randf_range(0,1800),rng.randf_range(0.45,1.8)))
	audio = AudioStreamPlayer.new()
	add_child(audio)
	combat_audio=AudioStreamPlayer.new()
	add_child(combat_audio)
	combat_audio.volume_db=-5.0
	chime = make_sound(false)
	audio.stream = chime
	impact_sound=make_combat_sound(0)
	miss_sound=make_combat_sound(1)
	hurt_sound=make_combat_sound(2)
	ambient = AudioStreamPlayer.new()
	add_child(ambient)
	ambient.stream = make_sound(true)
	ambient.volume_db = -24.0
	if not test_mode and not fresh_journey and FileAccess.file_exists(SAVE):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if data is Dictionary:
			world.restore(data)
	cam = world.position
	# Persist the fresh voyage immediately (including the archived file on Web).
	if fresh_journey and not start_profile.is_empty():
		world.profile = start_profile.duplicate(true)
	if fresh_journey and not test_mode and not FileAccess.file_exists(SAVE):
		store()
	if OS.has_feature("web"):
		var query=JavaScriptBridge.eval("window.location.search",true)
		web_qa=str(query).contains("qa=1")
		print("VOID WEB READY / QA=",web_qa)
	queue_redraw()

func make_sound(loop: bool) -> AudioStreamWAV:
	var rate := 22050
	var length := 4.0 if loop else 0.46
	var count := int(rate * length)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	for i in range(count):
		var t := float(i)/rate
		var v := 0.0
		if loop:
			v = (sin(TAU*55*t)*0.6+sin(TAU*82.5*t)*0.22+sin(TAU*110*t)*0.12)*(0.55+0.3*sin(TAU*t/4))
		else:
			v = (sin(TAU*440*t)*0.45+sin(TAU*660*t)*0.25)*minf(t*35,1.0)*exp(-t*8)
		bytes.encode_s16(i*2,int(v*8000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	return wav

func make_combat_sound(kind:int)->AudioStreamWAV:
	var bytes:=PackedByteArray()
	bytes.resize(8820)
	for i in range(4410):
		var t:=float(i)/22050.0
		var noise:=sin(i*19.87)*sin(i*7.13)
		var value:=0.0
		if kind==0:
			# Short sharp transient plus descending body and shell resonance.
			value=0.38*sin(TAU*(105*t+3.0*(1-exp(-t*35))))*exp(-t*24)+0.28*noise*exp(-t*105)+0.18*sin(TAU*690*t)*exp(-t*54)
		elif kind==1:
			value=0.24*noise*exp(-t*20)*minf(1,t*85)+0.10*sin(TAU*310*t)*exp(-t*35)
		else:
			value=0.48*sin(TAU*74*t)*exp(-t*29)+0.21*noise*exp(-t*60)
		bytes.encode_s16(i*2,int(value*14000))
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=22050
	wav.data=bytes
	return wav

func attack_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x-124,sz.y-216,100,58)

func card_rect(i:int)->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(24+i*151,sz.y-308,143,76)

func cycle_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x-110,sz.y-308,86,76)

func deck_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x-142,sz.y-216,118,50)

func deck_slot(i:int)->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(40+(i%2)*(sz.x-72)/2,sz.y*0.29+100+floori(i/2.0)*94,(sz.x-96)/2,82)

func deck_preset_rect(i:int)->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(40+i*(sz.x-72)/2,sz.y*0.29+52,(sz.x-96)/2,38)

func deck_commit_rect(i:int)->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(40+i*(sz.x-72)/2,sz.y*0.29+308,(sz.x-96)/2,46)

func deck_tap(p:Vector2)->void:
	if world.landed!="moon" or not world.surface.deck_safe():
		deck_panel=false
		return
	for i in range(4):
		if deck_slot(i).has_point(p):
			var choices:Array[String]=["brace","advance","break"]
			deck_draft[i]=choices[(choices.find(deck_draft[i])+1)%choices.size()]
			return
	for i in range(2):
		if deck_preset_rect(i).has_point(p):
			deck_draft.assign(world.surface.tactics.PRESETS[["guard","pressure"][i]])
			return
	if deck_commit_rect(0).has_point(p):
		deck_panel=false
	elif deck_commit_rect(1).has_point(p) and world.surface.tactics.valid_composition(deck_draft):
		if world.surface.edit_deck(deck_draft):say("Deck configured / energy retained")
		deck_panel=false
		store()

func evade_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(24,sz.y-216,100,58)

func _exit_tree() -> void:
	store()
	for player in [audio,ambient,combat_audio]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	chime = null

func persistent_world()->MODEL:
	return voyage_world if practice_active else world

func store() -> void:
	if test_mode: return
	var file := FileAccess.open(SAVE,FileAccess.WRITE)
	if file != null: file.store_string(JSON.stringify(persistent_world().snapshot(),"",true,true))

func say(s: String) -> void:
	message = s
	message_time = 4.2
	if not test_mode and not muted and is_instance_valid(audio):
		audio.stream=chime
		audio.play()

func action_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(size.x*0.12,size.y-142,size.x*0.76,58)

func pause_rect() -> Rect2:
	return Rect2(get_viewport_rect().size.x-61,19,43,43)

func sound_rect() -> Rect2:
	return Rect2(get_viewport_rect().size.x-112,19,43,43)

func resume_audio() -> void:
	if not test_mode and not muted and not paused and not ambient.playing: ambient.play()

func cabin_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x-118,sz.y-208,94,43)

func crew_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x-118,sz.y-208,94,43)

func order_rect(i:int)->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(43,sz.y*0.26+117+i*46,sz.x-86,39)

func context_target() -> String:
	if world.landed=="ship":
		var act:=world.cabin.action(world.ship_docked)
		return "cabin:"+act if not act.is_empty() else ""
	if world.landed=="moon": return "surface" if not practice_active and not world.surface.action().is_empty() else ""
	if world.landed=="port": return "launch"
	return world.nearby()

func perform_action(target: String) -> void:
	if target=="distress" and world.can_interact("distress"):
		distress_panel=true
		steer=Vector2.ZERO
		store()
		return
	if target.begins_with("help:"):
		var path:=target.trim_prefix("help:")
		if path=="leave":
			distress_panel=false
			return
		var result:String=world.voyage.choose(world,path)
		if not result.is_empty():
			say(voyage_view.t("m_"+result))
			if path!="hear": distress_panel=false
		store()
		return
	if target=="crew_menu" and world.landed=="ship":
		crew_panel=not crew_panel
	elif target.begins_with("order:") and world.landed=="ship":
		var task:=target.trim_prefix("order:")
		if world.cabin.request_crew_task(task,world.cargo):
			crew_panel=false
			say("Mira / next task: "+task)
	elif target=="board" and world.board_ship():
		say("Aboard Courier / walk to the bridge")
	elif target.begins_with("cabin:") and world.landed=="ship":
		var act:=target.trim_prefix("cabin:")
		if act!=world.cabin.action(world.ship_docked): return
		match act:
			"helm":
				if world.launch(): say("Flight control restored")
			"airlock":
				if world.disembark(): say("Back on Veyra")
			"cargo":
				say("Cargo secured / %d recovered units"%world.cargo)
			"living":
				say("Quarters / bunk and life support")
	elif target.begins_with("card:") and world.landed=="moon":
		world.surface.play_card(int(target.trim_prefix("card:")))
	elif target=="cycle" and world.landed=="moon":
		world.surface.cycle_card()
	elif target=="deck" and world.landed=="moon":
		if world.surface.deck_safe():
			deck_draft.assign(world.surface.tactics.composition)
			deck_panel=true
	elif target=="attack" and world.landed=="moon":
		world.surface.attack()
	elif target=="evade" and world.landed=="moon":
		world.surface.evade(steer)
	elif target=="surface" and world.landed=="moon" and not practice_active:
		var act:=world.surface.interact()
		if act=="return" and world.board_ship(): say("Aboard Courier / cargo secured")
		elif act=="observe": say("Luma trusts you / species recorded")
		elif act=="sample": say("Prism sample / bring it to your ship")
		elif act=="survey": say("Survey recorded / ancient star chart")
		elif act=="lumen": say("Lumen pod / bring it to your ship")
	elif target=="launch" and world.landed=="port":
		if world.launch(): say("Undocked / continue your voyage")
	elif world.interact(target):
		match target:
			"echo": say("Recovered / 2 alloy fragments")
			"trader": say("Merchant: a strange signal east of here.")
			"courier": say("Courier: safe travels, captain.")
			"moon": say("Mistwood / walk back to the ship")
			_: say("Arrival / return whenever you choose")
	elif target=="moon":
		say("Move closer to Veyra to land")
	store()

func practice_rect(i:int=0)->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x*0.5-140,sz.y*0.5+77+i*51,280,44)

func clear_practice_input()->void:
	finger=-1
	combat_finger=-1
	combat_pointer_action=""
	pending_action=""
	steer=Vector2.ZERO
	deck_panel=false
	crew_panel=false
	if is_instance_valid(combat_audio):combat_audio.stop()

func start_practice()->void:
	var cards:Array[String]=world.surface.tactics.composition.duplicate()
	if not practice_active:
		store()
		voyage_world=world
		practice_active=true
	world=MODEL.new()
	world.landed="moon"
	world.position=world.MOON
	var g=world.surface
	g.pos=g.NEST+Vector2(0,55)
	g.tactics.configure_custom(cards)
	g.tactics.energy=5.0
	g.hp=5
	clear_practice_input()
	combat_serial=g.fx_serial
	message=""
	message_time=0
	save_time=0
	paused=false
	resume_audio()
	queue_redraw()

func leave_practice()->void:
	if not practice_active:return
	world=voyage_world
	voyage_world=null
	practice_active=false
	clear_practice_input()
	combat_serial=world.surface.fx_serial
	cam=world.position
	message=""
	message_time=0
	save_time=0
	paused=false
	resume_audio()
	queue_redraw()

func motion_rect()->Rect2:
	var sz:=get_viewport_rect().size
	return Rect2(sz.x*0.5-102,sz.y*0.5+20,204,42)

func begin(id: int,p: Vector2) -> void:
	if paused and practice_rect().has_point(p):
		start_practice()
		return
	if paused and practice_active and practice_rect(1).has_point(p):
		leave_practice()
		return
	if not paused and practice_active and (world.surface.enemy_hp<=0 or world.surface.hp<=0) and action_rect().has_point(p):
		start_practice()
		return
	if deck_panel and not paused:
		deck_tap(p)
		return
	if paused and motion_rect().has_point(p):
		reduce_motion=not reduce_motion
		return
	if not paused and world.landed=="moon" and world.surface.danger() and world.surface.hp>0 and combat_finger==-1 and id!=finger:
		var action:=""
		if attack_rect().has_point(p): action="attack"
		elif evade_rect().has_point(p): action="evade"
		elif world.surface.tactic_enabled:
			if card_rect(0).has_point(p):action="card:0"
			elif card_rect(1).has_point(p):action="card:1"
			elif cycle_rect().has_point(p):action="cycle"
		if not action.is_empty():
			combat_finger=id
			combat_pointer_action=action
			resume_audio()
			# Combat responds on press. Contextual landing/boarding still confirms on release.
			perform_action(action)
			return
	if finger != -1: return
	if pause_rect().has_point(p):
		paused = not paused
		if paused:
			ambient.stop()
			store()
		else: resume_audio()
		return
	if sound_rect().has_point(p):
		muted = not muted
		if muted:
			ambient.stop()
			combat_audio.stop()
		else: resume_audio()
		return
	if paused: return
	resume_audio()
	pending_action=""
	if distress_panel:
		var row:String=voyage_view.hit(world,get_viewport_rect().size,p)
		if row=="outside": row="leave"
		if row.is_empty(): return
		pending_action="help:"+row
		finger=id
		start=p
		pointer=p
		steer=Vector2.ZERO
		return
	if world.landed=="ship" and crew_panel:
		for i in range(3):
			if order_rect(i).has_point(p): pending_action="order:"+["cargo","systems","rest"][i]
		if pending_action.is_empty(): pending_action="crew_menu"
	elif world.landed=="ship" and crew_rect().has_point(p):
		pending_action="crew_menu"
	elif world.landed.is_empty() and world.can_board() and cabin_rect().has_point(p):
		pending_action="board"
	elif world.landed=="moon" and world.surface.danger() and world.surface.hp>0 and attack_rect().has_point(p):
		pending_action="attack"
	elif world.landed=="moon" and world.surface.danger() and world.surface.hp>0 and evade_rect().has_point(p):
		pending_action="evade"
	elif world.landed=="moon" and not world.surface.danger() and world.surface.pos.distance_to(world.surface.START)<62 and deck_rect().has_point(p):
		pending_action="deck"
	elif action_rect().has_point(p):
		pending_action=context_target()
	elif world.landed.is_empty() and world.can_interact("moon") and p.distance_to(wp(world.site("moon"))) < 118.0*zoom:
		pending_action="moon"
	if world.landed=="port" and pending_action.is_empty(): return
	finger=id
	start=p
	pointer=p
	steer=Vector2.ZERO

func drag(id: int,p: Vector2) -> void:
	if id==combat_finger: return
	if finger != id: return
	pointer=p
	if not pending_action.is_empty():
		if p.distance_to(start)<18: return
		pending_action=""
	if world.landed!="port" and not crew_panel and not distress_panel:
		steer=((p-start)/78.0).limit_length()

func end(id: int,p: Vector2=Vector2.INF) -> void:
	if id==combat_finger:
		combat_finger=-1
		combat_pointer_action=""
		return
	if finger!=id: return
	if p!=Vector2.INF: pointer=p
	var target:=pending_action if pointer.distance_to(start)<18 else ""
	finger=-1
	steer=Vector2.ZERO
	pending_action=""
	if not paused and not target.is_empty(): perform_action(target)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed: begin(event.index,event.position)
		else: end(event.index,event.position)
	elif event is InputEventScreenDrag:
		drag(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.pressed: begin(-2,event.position)
		else: end(-2,event.position)
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		drag(-2,event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E: begin(-3,action_rect().get_center()); end(-3)
		if not paused and world.landed=="moon" and not deck_panel:
			if event.keycode == KEY_SPACE: world.surface.attack()
			if event.keycode == KEY_SHIFT: world.surface.evade(steer)
			if event.keycode == KEY_1: world.surface.play_card(0)
			if event.keycode == KEY_2: world.surface.play_card(1)
			if event.keycode == KEY_Q: world.surface.cycle_card()
		if event.keycode == KEY_ESCAPE:
			if deck_panel:deck_panel=false
			else:begin(-3,pause_rect().get_center())

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(ambient):
		finger = -1
		combat_finger=-1
		combat_pointer_action=""
		pending_action=""
		deck_panel=false
		steer = Vector2.ZERO
		paused = true
		ambient.stop()
		store()

func _process(dt: float) -> void:
	if not paused:
		var axis := steer
		if finger == -1:
			axis = Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))).limit_length()
		var before: int = world.discovered.size()
		var knew_hollow:bool=world.surface.hollow_seen
		world.step(dt,Vector2.ZERO if crew_panel or deck_panel or distress_panel else axis)
		if distress_panel and not world.can_interact("distress"): distress_panel=false
		if not world.rules_event.is_empty():
			var rev:String=world.rules_event
			world.rules_event=""
			if rev!="warn" or not warned_once:
				warned_once=warned_once or rev=="warn"
				say(voyage_view.t("r_"+rev))
				if rev in ["melted","crystal","charged_cell","scrap_struck","hit_hint"]: store()
		if not world.voyage_event.is_empty():
			say(voyage_view.t("sig" if world.voyage_event=="signal" else "m_"+world.voyage_event))
			world.voyage_event=""
			store()
		if deck_panel and (world.landed!="moon" or not world.surface.deck_safe()):deck_panel=false
		if world.landed=="moon" and not knew_hollow and world.surface.hollow_seen:
			say("Discovered / Lantern Hollow")
			store()
		if world.landed=="moon" and combat_serial!=world.surface.fx_serial:
			combat_serial=world.surface.fx_serial
			if not test_mode and not muted:
				combat_audio.stream=impact_sound if world.surface.fx=="hit" else (miss_sound if world.surface.fx=="miss" else hurt_sound)
				combat_audio.play()
		if before != world.discovered.size():
			say("New discovery • "+("silent relay" if world.discovered.back()=="echo" else "ancient wreck"))
			store()
		cam = cam.lerp(world.position,1.0-exp(-dt*5.0))
		var target_zoom := 0.91 if world.velocity.length()>155 else 1.02
		zoom = lerpf(zoom,target_zoom,1.0-exp(-dt*2.3))
		message_time = maxf(0.0,message_time-dt)
		save_time += dt
		if save_time > 8.0:
			save_time = 0.0
			store()
	queue_redraw()

func txt(s: String,p: Vector2,sz: int=16,color: Color=WHITE) -> void:
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)

func center_txt(s: String,r: Rect2,sz: int=16,color: Color=WHITE) -> void:
	var width := font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	txt(s,Vector2(r.get_center().x-width/2,r.get_center().y+sz*0.34),sz,color)

func panel(r: Rect2, color: Color=Color("#17273b"), radius: int=12) -> void:
	draw_style_box(panel_styles.get_style(color,Color("#5a7880"),1,radius),r)

func ship(texture: Texture2D,p: Vector2,angle: float,size: Vector2,thrust: float=0.0) -> void:
	draw_set_transform(p,angle,Vector2.ONE)
	if thrust>0.04:
		var length := 14+thrust*27+sin(world.time*34)*3
		for y in [-13.0,13.0]:
			draw_colored_polygon(PackedVector2Array([Vector2(-26,y-4),Vector2(-26-length,y),Vector2(-26,y+4)]),Color("#65e6d2",0.65))
			draw_line(Vector2(-26,y),Vector2(-36-thrust*8,y),Color("#edffdd"),2,true)
	if texture == SHIP and world.ship_class() != "sparrow":
		hull(world.ship_class(),size.x/108.0)
	else:
		draw_texture_rect(texture,Rect2(-size/2,size),false)
	draw_set_transform(Vector2.ZERO)

## Temporary Lantern/Mule silhouettes until approved ship art exists (STEP 04 §2). Nose points to +x.
func hull(kind: String, k: float) -> void:
	var edge := Color("#0e1322")
	if kind == "lantern":
		draw_circle(Vector2.ZERO,31*k,edge)
		draw_circle(Vector2.ZERO,28*k,Color("#c9b994"))
		for y in [-1.0,1.0]:
			draw_rect(Rect2(Vector2(-20,y*30-6)*k,Vector2(26,12)*k),Color("#8fa0b8"))
		draw_circle(Vector2(10,0)*k,11*k,Color("#f6e7c1"))
		draw_circle(Vector2(10,0)*k,6*k,Color("#5fb3a9"))
	else:
		draw_rect(Rect2(Vector2(-36,-26)*k,Vector2(70,52)*k),edge)
		draw_rect(Rect2(Vector2(-33,-23)*k,Vector2(64,46)*k),Color("#b8a684"))
		for y in [-1.0,1.0]:
			draw_rect(Rect2(Vector2(-28,y*31-8)*k,Vector2(46,16)*k),Color("#8fa0b8"))
		draw_rect(Rect2(Vector2(14,-10)*k,Vector2(16,20)*k),Color("#5fb3a9"))

func wp(p: Vector2) -> Vector2:
	return get_viewport_rect().size/2+(p-cam)*zoom

func ring(p: Vector2,r: float,c: Color) -> void:
	draw_arc(p,r,0,TAU,64,c,1.3,true)

func marker(id: String,label: String,sub: String,texture: Texture2D,diameter: float,color: Color) -> void:
	var p := wp(world.site(id))
	var d := diameter*zoom
	var size := get_viewport_rect().size
	var body_rect := Rect2(p-Vector2.ONE*d/2,Vector2.ONE*d)
	if Rect2(Vector2.ZERO,size).intersects(body_rect):
		draw_texture_rect(texture,body_rect,false)
	if (world.position.distance_to(world.site(id)) < 260.0 or id in ["port","moon"]) and Rect2(78,125,size.x-156,size.y-285).has_point(p):
		var r := Rect2(p+Vector2(-74,d*0.38+5),Vector2(148,38))
		panel(r,Color("#102034",0.92),8)
		center_txt(label,Rect2(r.position,r.size-Vector2(0,16)),13,color)
		center_txt(sub,Rect2(r.position+Vector2(0,20),Vector2(148,15)),10,WHITE)

func edge_hint(id: String,label: String,col: Color) -> void:
	var size := get_viewport_rect().size
	var p := wp(world.site(id))
	var safe := Rect2(45,152,size.x-90,size.y-304)
	if safe.has_point(p): return
	var offset := p-size/2
	if offset.length()<1: return
	var ratio := minf((safe.size.x/2)/maxf(absf(offset.x),0.01),(safe.size.y/2)/maxf(absf(offset.y),0.01))
	var q := size/2+offset*ratio
	var u := offset.normalized()
	draw_colored_polygon(PackedVector2Array([q+u*7,q-u*4+u.orthogonal()*4,q-u*4-u.orthogonal()*4]),col)
	center_txt(label,Rect2(q+Vector2(-43,10),Vector2(86,16)),11,col)

func web_report_draw()->void:
	if not web_qa:return
	var scene_name:="practice" if practice_active else ("flight" if world.landed.is_empty() else world.landed)
	var state:="%s:%s:%s"%[scene_name,paused,context_target()]
	if state!=web_last_state:
		web_last_state=state
		print("VOID WEB STATE / ",state)
		JavaScriptBridge.eval("window.document.documentElement.setAttribute('data-game-state',"+JSON.stringify(state)+")",true)

func _draw() -> void:
	var sz := get_viewport_rect().size
	if world.landed=="ship":
		cabin_view.paint(self,world,sz)
		if crew_panel: cabin_view.paint_orders(self,world,sz)
		if paused: paint_pause(sz)
		web_report_draw()
		return
	if world.landed=="moon":
		if test_mode and has_meta("cycle04_baseline"):
			get_meta("cycle04_baseline").paint(self,world.surface,sz,world.cargo)
		elif test_mode and has_meta("feel_baseline"):
			get_meta("feel_baseline").paint(self,world.surface,sz,world.cargo)
		else:
			ground_view.paint(self,world.surface,sz,world.cargo)
		if practice_active:paint_practice(sz)
		if deck_panel: paint_deck(sz)
		if paused: paint_pause(sz)
		web_report_draw()
		return
	draw_texture_rect(SKY,Rect2(Vector2.ZERO,sz),false)
	for s in stars:
		var p := Vector2(fposmod(s.x-cam.x*0.23,sz.x),fposmod(s.y-cam.y*0.23,sz.y))
		draw_circle(p,s.z,Color("#dbebeb",0.48),true,-1.0,true)
	# Visible bodies and subtle environmental cues; unknown sites have no map labels.
	var moon_p := wp(world.site("moon"))
	ring(moon_p,world.LAND_RADIUS*zoom,Color("#a7ebd7",0.68 if world.can_interact("moon") else 0.18))
	marker("moon","VEYRA","READY TO LAND" if world.can_interact("moon") else "%d m / approach"%int(world.position.distance_to(world.site("moon"))),MOON,236,MINT)
	marker("port","HALCYON","free station",PORT,105,GOLD)
	var ep := wp(world.site("echo"))
	if not world.collected:
		var pulse := fposmod(world.time*0.7,1.0)
		ring(ep,12+pulse*34,Color("#a7ebd7",(1-pulse)*0.48))
		if world.discovered.has("echo"):
			marker("echo","SILENT RELAY","salvage signal",RELAY,63,MINT)
		else: draw_circle(ep,3.5,MINT)
	var rp := wp(world.site("ruin"))
	if world.discovered.has("ruin"):
		marker("ruin","OLD WRECK","charted",RELAY,85,GOLD)
	else:
		draw_circle(rp,2.8,Color("#c6a3bd"))
	for id in ["trader","courier"]:
		var p := wp(world.site(id))
		var a := world.time*(0.12 if id=="trader" else 0.17)+(1.5 if id=="trader" else 0.0)
		var heading := Vector2(-sin(a)*190,cos(a)*130).angle() if id=="trader" else Vector2(cos(a)*230,-sin(a)*140).angle()
		ship(NPC,p,heading,Vector2(76,46)*zoom,0.32)
		if p.distance_to(wp(world.position)) < 160:
			center_txt("VELA MERCHANT" if id=="trader" else "CIVILIAN",Rect2(p+Vector2(-72,31),Vector2(144,15)),10,GOLD)
	# Near debris, decorative not collidable in M1.
	for i in range(24):
		var a := i*2.39996
		var d := 155+float(i%7)*25
		var p := wp(Vector2(-610,50)+Vector2(cos(a),sin(a)*0.65)*d)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-5,-2),p+Vector2(1,-6),p+Vector2(7,0),p+Vector2(0,5)]),Color("#607181",0.62))
	rules_view.paint(self,self,world)
	voyage_view.paint_world(self,self,world)
	ship(SHIP,wp(world.position),world.heading,Vector2(108,108)*zoom,world.velocity.length()/235.0)
	var fog:bool=world.rules.sensors_fogged(world)
	# D159: inside the charged nebula weak sensors lose the off-screen pointers.
	for id in ["port","moon"]:
		if not fog: edge_hint(id,"STATION" if id=="port" else "MOON",GOLD if id=="port" else MINT)
	if world.voyage.active() and not fog: voyage_view.edge_hint(self,self,world,get_viewport_rect().size)
	rules_view.edge_glow(self,self,get_viewport_rect().size,world.rules.NEBULA,Color("#6b6fe0"),1300.0,world)
	rules_view.edge_glow(self,self,get_viewport_rect().size,world.rules.ICE_FIELD,Color("#d7f1f7"),900.0,world)
	if finger != -1:
		ring(start,38,Color("#8bbdbd",0.26))
		draw_line(start,start+steer*36,Color("#9ed9ca",0.6),2,true)
		draw_circle(start+steer*36,6,Color("#c0ede0",0.75))
	paint_hud(sz)
	if distress_panel: voyage_view.paint_panel(self,world,sz)
	if not world.landed.is_empty(): paint_arrival(sz)
	if paused: paint_pause(sz)
	web_report_draw()

func paint_deck(sz:Vector2)->void:
	var y:=sz.y*0.29
	panel(Rect2(24,y-20,sz.x-48,390),Color("#142c39",0.98))
	txt("TACTICAL DECK",Vector2(40,y+10),22,WHITE)
	txt("Tap slots / first two open a changed deck",Vector2(40,y+32),13,MINT)
	for i in range(2):
		var r:=deck_preset_rect(i)
		panel(r,Color("#36515b"))
		center_txt(["GUARD PRESET","PRESSURE PRESET"][i],r,14,WHITE)
	for i in range(4):
		var r:=deck_slot(i)
		var card:String=deck_draft[i]
		panel(r,Color("#2d5459") if i<2 else Color("#293f49"))
		txt(("HAND " if i<2 else "DRAW ")+str(i+1),r.position+Vector2(10,18),11,GOLD)
		txt(card.to_upper(),r.position+Vector2(10,43),18,WHITE)
		txt(str(int(world.surface.tactics.COST[card])),r.position+Vector2(r.size.x-25,43),17,GOLD)
		txt({"brace":"Block attack","advance":"Close gap","break":"Break armor"}[card],r.position+Vector2(10,65),13,MINT)
	var ok:bool=world.surface.tactics.valid_composition(deck_draft)
	center_txt("Max two copies / energy unchanged" if ok else "Too many copies: max two",Rect2(36,y+280,sz.x-72,25),13,MINT if ok else GOLD)
	for i in range(2):
		var r:=deck_commit_rect(i)
		panel(r,Color("#28585a") if i==1 and ok else Color("#34454b"))
		center_txt(["CANCEL","APPLY"][i],r,16,WHITE)

func paint_practice(sz:Vector2)->void:
	panel(Rect2(16,95,sz.x-32,37),Color("#284d51",0.98))
	center_txt("COMBAT TEST / NO SAVE CHANGES",Rect2(16,95,sz.x-32,37),15,MINT)
	if world.surface.enemy_hp<=0 or world.surface.hp<=0:
		panel(action_rect(),Color("#28585a"))
		center_txt("RETRY COMBAT TEST",action_rect(),17,MINT)
		center_txt("Pause to return to your voyage",Rect2(0,sz.y-185,sz.x,25),13,WHITE)

func paint_pause(sz: Vector2) -> void:
	panel(Rect2(36,sz.y/2-76,sz.x-72,270 if practice_active else 218),Color("#152438",0.98))
	center_txt("PAUSED",Rect2(36,sz.y/2-58,sz.x-72,50),25,MINT)
	center_txt("Tap pause to resume",Rect2(36,sz.y/2,sz.x-72,35),15,WHITE)
	panel(motion_rect(),Color("#34545c"))
	center_txt("REDUCED MOTION: "+("ON" if reduce_motion else "OFF"),motion_rect(),13,WHITE)
	panel(practice_rect(),Color("#28585a"))
	center_txt("RESTART COMBAT TEST" if practice_active else "COMBAT TEST",practice_rect(),16,MINT)
	if practice_active:
		panel(practice_rect(1),Color("#35464e"))
		center_txt("RETURN TO VOYAGE",practice_rect(1),15,WHITE)


func paint_hud(sz: Vector2) -> void:
	panel(Rect2(16,18,sz.x-140,66),Color("#0c1b2b",0.94))
	txt(SHIP_LABEL.get(world.ship_class(),"V O I D   C A R A V A N") if not world.profile.is_empty() else "V O I D   C A R A V A N",Vector2(29,40),12,MINT)
	txt("KESTREL REACH",Vector2(29,66),22,WHITE)
	panel(sound_rect())
	center_txt("×" if muted else "♫",sound_rect(),19,WHITE)
	panel(pause_rect())
	center_txt("II" if not paused else "▶",pause_rect(),19,MINT)
	panel(Rect2(16,95,sz.x-32,37),Color("#101d30",0.86))
	txt("CARGO  %02d"%world.cargo,Vector2(29,119),14,GOLD)
	txt("LOG  %02d"%world.discovered.size(),Vector2(sz.x*0.42,119),14,MINT)
	var speed := world.velocity.length()
	txt("%03d m/s"%int(speed),Vector2(sz.x-115,119),14,WHITE)
	if message_time>0.0:
		panel(Rect2(25,142,sz.x-50,37),Color("#193044",0.9))
		voyage_view.center(self,message,Rect2(25,142,sz.x-50,37),14,WHITE)
	if world.landed.is_empty() and world.rules.sensors_fogged(world):
		voyage_view.center(self,voyage_view.t("r_fog"),Rect2(25,184,sz.x-50,24),12,Color("#b9bdf5"))
	var carry:String=voyage_view.status_line(world)
	if not carry.is_empty() and world.landed.is_empty():
		voyage_view.center(self,carry,Rect2(0,sz.y-112,sz.x,30),14,Color("#5fd3c0"))
	var near: String = world.nearby()
	if not near.is_empty() and world.landed.is_empty():
		var label: String = {"port":"DOCK  /  HALCYON","moon":"LAND ON VEYRA","echo":"RECOVER RELAY","trader":"HAIL MERCHANT","courier":"HAIL COURIER","distress":""}[near]
		panel(action_rect(),Color("#37796d") if near=="moon" else (Color("#6b3a2c") if near=="distress" else Color("#254f55")))
		if near=="distress": voyage_view.center(self,voyage_view.t("act"),action_rect(),18,WHITE)
		else: center_txt(label,action_rect(),18,WHITE)
		if near=="moon": center_txt("Tap LAND or the planet",Rect2(0,sz.y-177,sz.x,25),13,MINT)
	elif world.landed.is_empty() and world.position.distance_to(world.site("moon"))<360.0:
		center_txt("Approach Veyra to land",Rect2(0,sz.y-112,sz.x,36),16,WHITE)
	elif world.landed.is_empty() and world.time<25.0:
		center_txt("Drag to fly",Rect2(0,sz.y-112,sz.x,36),17,WHITE)
		center_txt("Explore at your own pace",Rect2(0,sz.y-81,sz.x,26),12,MINT)
	if world.landed.is_empty() and world.can_board():
		panel(cabin_rect(),Color("#263c50"))
		center_txt("CABIN",cabin_rect(),14,MINT)
	# Thin lower safe-area footer.
	draw_line(Vector2(25,sz.y-41),Vector2(sz.x-25,sz.y-41),Color("#94b5b6",0.27),1)
	txt("FIRST LIGHT   /   M3 INTERIOR STUDY",Vector2(25,sz.y-19),11,Color("#b1c8c8"))
	txt("v0.17.2",Vector2(sz.x-53,sz.y-19),11,GOLD)

func paint_arrival(sz: Vector2) -> void:
	var r := Rect2(22,sz.y*0.29,sz.x-44,sz.y*0.53)
	panel(r,Color("#101f31",0.98),18)
	var is_moon: bool = world.landed=="moon"
	var title := "VEYRA" if is_moon else "HALCYON"
	center_txt("ARRIVAL CONFIRMED",Rect2(r.position+Vector2(0,13),Vector2(r.size.x,34)),12,GOLD)
	center_txt(title,Rect2(r.position+Vector2(0,47),Vector2(r.size.x,40)),29,WHITE)
	var tex := MOON if is_moon else PORT
	var d := minf(r.size.x*0.46,r.size.y*0.37)
	draw_texture_rect(tex,Rect2(r.get_center()-Vector2(d/2,d/2+10),Vector2(d,d)),false)
	center_txt("Surface exploration is the next milestone." if is_moon else "Station services are the next milestone.",Rect2(r.position+Vector2(0,r.size.y-134),Vector2(r.size.x,35)),13,MINT)
	center_txt("Your voyage and discoveries are saved.",Rect2(r.position+Vector2(0,r.size.y-105),Vector2(r.size.x,28)),12,WHITE)
	panel(action_rect(),Color("#254f55"))
	center_txt("LAUNCH  /  RETURN TO SPACE",action_rect(),16,MINT)
