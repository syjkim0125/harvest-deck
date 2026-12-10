extends RefCounted
const START := Vector2(0,220)
# TRIAL (2026-12-10, user request): quarter-view Veyra, widened east/west. false restores the old surface.
const QUARTER_TRIAL := true
const LIMIT := Rect2(-800,-1410,1600,1800) if QUARTER_TRIAL else Rect2(-390,-1410,780,1780)
const PASSAGE := Vector2(-190,-635)
const RELIC := Vector2(48,-1100)
const LUMEN := Vector2(-265,-1215)
# The ridge has one actual passage. The north region shares world coordinates.
const WALLS := [Rect2(-820 if QUARTER_TRIAL else -410,-680,542 if QUARTER_TRIAL else 132,90),Rect2(-102,-680,922 if QUARTER_TRIAL else 512,90)]
const GROVE := Vector2(-220,-240)
const CRYSTAL := Vector2(245,-330)
const OBSTACLES := [Vector3(0,-80,72),Vector3(-310,-20,38),Vector3(307,-120,44),Vector3(-75,-420,44)]
const QV_LAYOUT=preload("res://src/veyra_q_layout.gd")
# rocks, plus the quarter-view trial's prop footprints (ship module, crystals, consoles, boulders)
func obstacles()->Array:
	return OBSTACLES+QV_LAYOUT.BLOCKERS if QUARTER_TRIAL else OBSTACLES
var pos := START
var moving := false
var time := 0.0
var grove_seen := false
var crystal_seen := false
var observed := false
var sampled := false
var carried := 0
var creature := GROVE
var trust := 0.0
var hollow_seen := false
var relic_seen := false
var lumen_taken := false
var lumen_seen := false
const NEST := Vector2(200,-145)
var hostile := NEST
var enemy_hp := 3
var hp := 5
var phase := "idle"
var phase_left := 0.0
var lock := Vector2.ZERO
var facing := Vector2.UP
var strike_dir := Vector2.UP
var attack_left := 0.0
var attack_resolved := false
var dodge_left := 0.0
var dodge_cd := 0.0
var dodge_dir := Vector2.ZERO
var invuln := 0.0
var hitstop := 0.0
var fx_left := 0.0
var fx_pos := Vector2.ZERO
var fx := ""
var fx_serial := 0
var enemy_hit := false
# Presentation-only contact metadata, not persisted combat rules.
var fx_dir := Vector2.UP
var fx_target := NEST
var attack_serial := 0
var attack_started := 0.0
var contact_time := -1.0
var last_outcome := ""
const ATTACK_BUFFER_WINDOW:=0.13
const CONTACT_GAP:=27.0
var buffered_attack:=false
var followup_pose:=false # visual only, never changes attack rules
var buffer_consumed:=0
var buffer_enabled:=true # comparison only
var separation_enabled:=true # comparison only
var armored_windup_enabled:=true # provisional comparison only
var resisted_stagger:=0
# Provisional second attack pattern; first committed charge remains unchanged.
const SWEEP_RADIUS:=74.0
var pattern_variation_enabled:=true
var completed_charges:=0
var attack_pattern:="charge"
var sweeps_started:=0
# Provisional D59 experiment; only a threatened, resolved dodge earns a bonus.
var spatial_evade_reward_enabled:=true
var evade_candidate:=false
var evade_origin:=Vector2.ZERO
var evade_rewards:=0

func armored()->bool:
	return armored_windup_enabled and enemy_hp>0 and phase in ["warn","lunge"] and attack_pattern=="charge"
const TACTICS=preload("res://src/tactics.gd")
var tactics:=TACTICS.new()
var brace_left:=0.0
var tactic_fx:=""
var tactic_left:=0.0
var tactic_from:=Vector2.ZERO
var tactic_to:=Vector2.ZERO
var tactic_serial:=0
# One expiring opportunity after an actual useful card result, never a stacking buff.
const LINK_BONUS:=0.3
const LINK_WINDOW:=0.85
var link_enabled:=true
var link_left:=0.0
var link_source:=""
var link_hits:=0
var link_flash:=0.0
var link_gain:=0.0
var tactic_enabled:=true # test-only action-only comparison

func card_reason(i:int)->String:
	if not tactic_enabled or not danger() or hp<=0:return "No threat"
	if not tactics.affordable(i):return "Low energy"
	if attack_left>0 or dodge_left>0 or hitstop>0:return "Finish action"
	match tactics.hand(i):
		"brace":
			if phase not in ["warn","lunge"] or enemy_hit or brace_left>0:return "Incoming strike"
		"advance":
			if phase not in ["recover","stagger"] or pos.distance_to(hostile)<58 or not clear_path(pos,hostile):return "Opening / distance"
		"break":
			if phase!="warn" or attack_pattern!="charge" or pos.distance_to(hostile)>90 or not clear_path(pos,hostile):return "Close windup"
		_:return "Unavailable"
	return ""

func mark_tactic(kind:String,origin:Vector2,target:Vector2)->void:
	tactic_fx=kind
	tactic_left=0.42
	tactic_from=origin
	tactic_to=target
	tactic_serial+=1
	if link_enabled and kind in ["break","advance","blocked"]:
		link_source=kind
		link_left=LINK_WINDOW

func consume_link(hit:bool)->void:
	if link_enabled and link_left>0 and hit and tactic_enabled:
		var before:=tactics.energy
		tactics.reward(LINK_BONUS)
		link_gain=tactics.energy-before
		link_hits+=1
		link_flash=0.5
	link_left=0
	link_source=""

func play_card(i:int)->bool:
	if card_reason(i)!="":return false
	var card:=tactics.hand(i)
	var origin:=pos
	match card:
		"brace":
			brace_left=phase_left+0.28 if phase=="warn" else phase_left+0.05
			mark_tactic("brace",pos,pos)
		"advance":
			var distance:=pos.distance_to(hostile)
			move((hostile-pos).normalized()*minf(70.0,distance-44.0))
			if pos.distance_to(origin)<8:
				pos=origin
				return false
			facing=(hostile-pos).normalized()
			mark_tactic("advance",origin,pos)
		"break":
			phase="recover"
			phase_left=0.65
			enemy_hit=true
			evade_candidate=false
			mark_tactic("break",pos,hostile)
		_:return false
	return tactics.spend(i)

func cycle_card()->bool:
	# A deliberate paid hand exchange, not a free reroll or resource generator.
	if not tactic_enabled or not danger() or hp<=0 or tactics.energy<1 or attack_left>0 or dodge_left>0 or hitstop>0:return false
	var first:String=tactics.order.pop_front()
	tactics.order.append(first)
	tactics.energy-=1
	return true

func deck_safe()->bool:
	return not danger() and hp>0 and pos.distance_to(START)<62 and attack_left<=0 and dodge_left<=0

func edit_deck(cards:Array)->bool:
	return deck_safe() and tactics.configure_custom(cards)

func change_deck()->bool:
	if not deck_safe():return false
	return tactics.configure("pressure" if tactics.preset=="guard" else "guard")

func region() -> String:
	return "hollow" if pos.y < -680 else "mistwood"

func traversable(p:Vector2)->bool:
	for wall in WALLS:
		if wall.grow(12).has_point(p): return false
	return true

func danger() -> bool:
	return enemy_hp>0 and (pos.distance_to(hostile)<220 or phase!="idle")

func emit_fx(kind:String, at:Vector2)->void:
	fx=kind
	fx_pos=at
	fx_left=0.32
	fx_serial+=1

func attack()->bool:
	if hp<=0 or not danger() or dodge_left>0: return false
	if attack_left>0:
		if buffer_enabled and attack_resolved and attack_left<=ATTACK_BUFFER_WINDOW and not buffered_attack:
			buffered_attack=true
			return true
		return false
	var to_enemy:=hostile-pos
	strike_dir=to_enemy.normalized() if to_enemy.length()<115 and to_enemy.length()>0.01 else facing
	facing=strike_dir
	attack_left=0.36
	followup_pose=false
	attack_resolved=false
	attack_serial+=1
	attack_started=time
	contact_time=-1.0
	last_outcome=""
	return true

func evade(axis:Vector2)->bool:
	if hp<=0 or not danger() or dodge_cd>0: return false
	dodge_dir=axis.normalized() if axis.length()>0.1 else (pos-hostile).normalized()
	if dodge_dir.length()<0.1: dodge_dir=facing
	if spatial_evade_reward_enabled and tactic_enabled and phase in ["warn","lunge"] and not enemy_hit and ((attack_pattern=="sweep" and pos.distance_to(hostile)<SWEEP_RADIUS and clear_path(hostile,pos)) or (attack_pattern=="charge" and pos.distance_to(lock)<32 and hostile.distance_to(lock)<=131 and clear_path(hostile,lock))):
		evade_candidate=true
		evade_origin=pos
	dodge_left=0.20
	dodge_cd=0.85
	invuln=maxf(invuln,0.25)
	attack_left=0
	buffered_attack=false
	return true

func clear_path(a:Vector2,b:Vector2)->bool:
	for r in obstacles():
		if Geometry2D.get_closest_point_to_segment(Vector2(r.x,r.y),a,b).distance_to(Vector2(r.x,r.y))<r.z: return false
	return true

func reward_evasion()->void:
	if not tactic_enabled:return
	tactics.reward()
	evade_rewards+=1
	mark_tactic("evaded",pos,lock)

func tick_combat(dt:float)->void:
	dodge_cd=maxf(0,dodge_cd-dt)
	brace_left=maxf(0,brace_left-dt)
	if tactic_enabled:tactics.recover(dt)
	invuln=maxf(0,invuln-dt)
	if attack_left>0:
		attack_left=maxf(0,attack_left-dt)
		if not attack_resolved and attack_left<=0.24:
			attack_resolved=true
			var v:=hostile-pos
			if enemy_hp>0 and v.length()<92 and (v.length()<18 or strike_dir.dot(v.normalized())>0.35) and clear_path(pos,hostile):
				var before:=hostile
				fx_target=before
				fx_dir=strike_dir
				contact_time=time
				last_outcome="hit"
				if tactic_enabled:tactics.reward()
				consume_link(true)
				enemy_hp-=1
				hostile=hostile.move_toward(hostile+strike_dir*23,23)
				# A normal hit still damages a committed charge, but does not
				# erase its threat. BREAK creates a different tactical opening.
				if enemy_hp<=0:
					phase="down"
					phase_left=0.36
					evade_candidate=false
				elif armored():
					resisted_stagger+=1
				else:
					phase="stagger"
					phase_left=0.36
					evade_candidate=false
				hitstop=0.065
				emit_fx("hit",before-strike_dir*minf(18.0,v.length()*0.35))
			else:
				contact_time=time
				last_outcome="miss"
				consume_link(false)
				fx_dir=strike_dir
				emit_fx("miss",pos+strike_dir*55)
	if attack_left<=0 and buffered_attack:
		buffered_attack=false
		if hp>0 and enemy_hp>0 and danger() and dodge_left<=0:
			if attack():
				buffer_consumed+=1
				followup_pose=true
	if enemy_hp<=0:
		buffered_attack=false
		evade_candidate=false
		return
	if hp<=0 or pos.distance_to(NEST)>320:
		consume_link(false)
		buffered_attack=false
		evade_candidate=false
		phase="idle"
		completed_charges=0
		attack_pattern="charge"
		hostile=hostile.move_toward(NEST,95*dt)
		return
	phase_left=maxf(0,phase_left-dt)
	match phase:
		"idle":
			if pos.distance_to(hostile)<145 and clear_path(hostile,pos):
				if pos.distance_to(hostile)<93:
					phase="warn"
					attack_pattern="sweep" if pattern_variation_enabled and completed_charges>0 and pos.distance_to(hostile)<SWEEP_RADIUS else "charge"
					if attack_pattern=="sweep":
						sweeps_started+=1
						completed_charges=0
					lock=hostile if attack_pattern=="sweep" else pos
					phase_left=0.65
					enemy_hit=false
					evade_candidate=false
				else: hostile=hostile.move_toward(pos,52*dt)
			else: hostile=hostile.move_toward(NEST,35*dt)
		"warn":
			if phase_left<=0:
				phase="lunge"
				phase_left=0.23
		"lunge":
			if attack_pattern=="sweep":
				tick_sweep()
				return
			var next:=hostile.move_toward(lock,430*dt)
			# Stop the advancing body near the target, without moving the captain or
			# altering the locked warning endpoint. Damage still tests actual distance.
			if separation_enabled and next.distance_to(pos)<CONTACT_GAP and hostile.distance_to(pos)>=CONTACT_GAP:
				var away:=(hostile-pos).normalized()
				if away.length()>0.1: next=pos+away*CONTACT_GAP
			if clear_path(hostile,next): hostile=next
			if not enemy_hit and hostile.distance_to(pos)<32:
				enemy_hit=true
				if brace_left>0:
					evade_candidate=false
					brace_left=0
					phase_left=0
					mark_tactic("blocked",pos,hostile)
				elif invuln>0 and dodge_left>0:
					evade_candidate=false
					reward_evasion()
				elif invuln<=0:
					evade_candidate=false
					hp=maxi(0,hp-1)
					invuln=0.7
					fx_dir=(pos-hostile).normalized()
					fx_target=pos
					emit_fx("hurt",pos)
					move((pos-hostile).normalized()*22)
			if phase_left<=0:
				# A physical dodge that leaves the locked impact area is valid even
				# without touching the attacker. Require real threat and displacement.
				if evade_candidate and not enemy_hit and pos.distance_to(lock)>=32 and pos.distance_to(evade_origin)>=32 and hostile.distance_to(lock)<32:
					reward_evasion()
				evade_candidate=false
				completed_charges+=1
				phase="recover"
				phase_left=0.65
		"recover","stagger":
			if phase_left<=0: phase="idle"


func tick_sweep()->void:
	# A sweep resolves once at the end of its warning. It is interruptible
	# during windup and stationary; direct attack, radial escape or BRACE work.
	if not enemy_hit:
		enemy_hit=true
		var threatened:=pos.distance_to(hostile)<SWEEP_RADIUS and clear_path(hostile,pos)
		if threatened and brace_left>0:
			brace_left=0
			mark_tactic("blocked",pos,hostile)
		elif threatened and invuln<=0:
			hp=maxi(0,hp-1)
			invuln=0.7
			fx_dir=(pos-hostile).normalized()
			fx_target=pos
			emit_fx("hurt",pos)
			move(fx_dir*22)
		elif evade_candidate and (not threatened or dodge_left>0) and pos.distance_to(evade_origin)>=16:
			reward_evasion()
		evade_candidate=false
	if phase_left<=0:
		phase="recover"
		phase_left=0.65


func step(dt: float, input: Vector2) -> void:
	dt=clampf(dt,0,0.1)
	time+=dt
	fx_left=maxf(0,fx_left-dt)
	tactic_left=maxf(0,tactic_left-dt)
	link_left=maxf(0,link_left-dt)
	link_flash=maxf(0,link_flash-dt)
	if link_left<=0:link_source=""
	if hitstop>0:
		hitstop=maxf(0,hitstop-dt)
		return
	var axis:=input.limit_length()
	moving=axis.length()>0.06 or dodge_left>0
	if dodge_left>0:
		dodge_left=maxf(0,dodge_left-dt)
		move(dodge_dir*390.0*dt)
	elif moving:
		if attack_left<=0: facing=axis.normalized()
		move(axis*(85.0 if hp<=0 else 160.0)*(0.55 if attack_left>0 else 1.0)*dt)
	if hp<=0 and pos.distance_to(START)<62: hp=5
	tick_combat(dt)
	if pos.distance_to(GROVE)<150: grove_seen=true
	if pos.distance_to(CRYSTAL)<155: crystal_seen=true
	if region()=="hollow": hollow_seen=true
	if pos.distance_to(LUMEN)<150: lumen_seen=true
	var d:=pos.distance_to(creature)
	if d<75 and moving and not observed:
		creature=creature.move_toward(GROVE+(creature-pos).normalized()*38,35*dt)
		trust=maxf(0,trust-dt)
	elif d<95 and not moving:
		trust=minf(1.5,trust+dt)
	else:
		creature=creature.move_toward(GROVE+Vector2(sin(time*0.7)*16,cos(time*0.5)*12),15*dt)

func move(offset: Vector2) -> void:
	var count:=maxi(1,ceili(offset.length()/6.0))
	for i in range(count):
		var next:=(pos+offset/float(count)).clamp(LIMIT.position,LIMIT.end)
		for rock in obstacles():
			var center:=Vector2(rock.x,rock.y)
			var v:=next-center
			if v.length()<rock.z+10:
				if v.length()<0.01: v=Vector2.DOWN
				next=center+v.normalized()*(rock.z+10)
		if traversable(next):
			pos=next
		else:
			var slide_x:=Vector2(next.x,pos.y)
			var slide_y:=Vector2(pos.x,next.y)
			if traversable(slide_x): pos=slide_x
			elif traversable(slide_y): pos=slide_y

func action() -> String:
	if pos.distance_to(START)<62: return "return"
	if region()=="hollow":
		if not relic_seen and pos.distance_to(RELIC)<75: return "survey"
		if lumen_seen and not lumen_taken and pos.distance_to(LUMEN)<58: return "lumen"
	if grove_seen and not observed and pos.distance_to(creature)<95 and trust>=0.75: return "observe"
	if crystal_seen and not sampled and pos.distance_to(CRYSTAL)<56: return "sample"
	return ""

func interact() -> String:
	match action():
		"observe":
			observed=true
			return "observe"
		"sample":
			sampled=true
			carried+=1
			return "sample"
		"survey":
			relic_seen=true
			return "survey"
		"lumen":
			lumen_taken=true
			carried+=1
			return "lumen"
		"return": return "return"
	return ""

func snapshot() -> Dictionary:
	return {"x":pos.x,"y":pos.y,"time":time,"grove":grove_seen,"crystal":crystal_seen,"observed":observed,"sampled":sampled,"carried":carried,"cx":creature.x,"cy":creature.y,"trust":trust,"hollow_seen":hollow_seen,"relic_seen":relic_seen,"lumen_seen":lumen_seen,"lumen_taken":lumen_taken,"enemy_hp":enemy_hp,"hp":hp,"ex":hostile.x,"ey":hostile.y,"tactics":tactics.snapshot()}

func restore(d: Dictionary) -> void:
	pos=Vector2(float(d.get("x",START.x)),float(d.get("y",START.y))).clamp(LIMIT.position,LIMIT.end)
	time=maxf(0,float(d.get("time",0)))
	grove_seen=bool(d.get("grove",false))
	crystal_seen=bool(d.get("crystal",false))
	observed=bool(d.get("observed",false))
	sampled=bool(d.get("sampled",false))
	carried=clampi(int(d.get("carried",0)),0,2)
	hollow_seen=bool(d.get("hollow_seen",false))
	relic_seen=bool(d.get("relic_seen",false))
	lumen_seen=bool(d.get("lumen_seen",false))
	lumen_taken=bool(d.get("lumen_taken",false))
	if not traversable(pos): pos=PASSAGE
	creature=Vector2(float(d.get("cx",GROVE.x)),float(d.get("cy",GROVE.y)))
	trust=clampf(float(d.get("trust",0)),0,1.5)
	enemy_hp=clampi(int(d.get("enemy_hp",3)),0,3)
	hp=clampi(int(d.get("hp",5)),0,5)
	hostile=Vector2(float(d.get("ex",NEST.x)),float(d.get("ey",NEST.y))).clamp(LIMIT.position,LIMIT.end)
	phase="down" if enemy_hp<=0 else "idle"
	phase_left=0
	attack_left=0
	dodge_left=0
	hitstop=0
	brace_left=0
	tactic_left=0
	buffered_attack=false
	evade_candidate=false
	attack_pattern="charge"
	completed_charges=0
	link_left=0
	link_source=""
	link_flash=0
	var saved_tactics=d.get("tactics",{})
	if saved_tactics is Dictionary:tactics.restore(saved_tactics)
