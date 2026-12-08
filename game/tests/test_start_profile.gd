extends SceneTree
const P = preload("res://src/start_profile.gd")
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:
		failures += 1
func run() -> void:
	# Worked example from STEP 03 §5.1: Q1D Q2B Q3A Q4C Q5A.
	var ex := [3,1,0,2,0]
	var t: Dictionary = P.tally(ex)
	check(t.scores.envoy==7 and t.scores.scout==4 and t.scores.pilot==2 and t.scores.medic==2 and t.scores.engineer==0 and t.scores.vanguard==0,"documented example scores")
	var rec: Dictionary = P.recommend(ex)
	check(rec.main=="envoy" and rec.support=="scout","example main envoy, support scout")
	var sums: Dictionary = P.origin_scores(ex)
	check(sums.refugee==11 and sums.choir_orphan==9 and sums.dock_kid==7 and sums.frontier==6 and sums.pirate_hand==6 and sums.veteran==2,"documented origin sums")
	check(rec.origin=="refugee","example origin refugee")
	check(rec.ship=="mule","envoy recommends mule first")
	check(rec.hidden.is_empty(),"example unlocks no hidden job")
	# Documented maxima per job (STEP 03 §3 distribution table).
	var best := {}
	for job in P.JOBS:
		best[job] = 0
	for code in range(1024):
		var a := []
		for i in range(5):
			a.append((code >> (i*2)) & 3)
		var s: Dictionary = P.tally(a).scores
		for job in P.JOBS:
			best[job] = max(best[job],s[job])
	check(best.pilot==7 and best.vanguard==7 and best.scout==8 and best.engineer==9 and best.medic==9 and best.envoy==9,"documented maximum scores")
	# Hidden jobs.
	check("smuggler" in P.hidden_unlocked([0,2,0,0,3]),"smuggler needs Q2C and Q5D")
	check(not ("smuggler" in P.hidden_unlocked([0,2,0,0,0])),"one smuggler mark is not enough")
	check("beastmaster" in P.hidden_unlocked([1,0,1,0,0]),"beastmaster needs Q1B and Q3B")
	var pil := [2,3,1,2,2]
	check(P.ranked_jobs(pil)[0]=="medic" and "pilgrim" in P.hidden_unlocked(pil),"pilgrim needs Q5C with medic first")
	var not_pil := [3,1,3,0,2]
	check(P.ranked_jobs(not_pil)[0]!="medic" and not ("pilgrim" in P.hidden_unlocked(not_pil)),"Q5C without medic first is not pilgrim")
	# Resonant (DEV-017): Q3B + Q4C.
	check("resonant" in P.hidden_unlocked([0,0,1,2,0]),"resonant needs Q3B and Q4C")
	check(not ("resonant" in P.hidden_unlocked([0,0,1,0,0])) and not ("resonant" in P.hidden_unlocked([0,0,0,2,0])),"one resonant answer is not enough")
	var both := P.hidden_unlocked([1,0,1,2,0])
	check("beastmaster" in both and "resonant" in both,"beastmaster and resonant can both unlock")
	check(P.make_profile(ex,"resonant","scout","refugee","lantern","scanner").is_empty(),"locked resonant rejected")
	var res: Dictionary = P.make_profile([0,0,1,2,0],"resonant","medic","frontier","lantern","scanner")
	check(not res.is_empty() and res.skills.communion==40 and res.skills.medicine==30 and res.skills.survey==15,"resonant trains communion")
	# Skills (DEV-017): base 10, main +30, support +15, origin jobs +5 each.
	var sk: Dictionary = P.skills("envoy","scout","refugee")
	check(sk.negotiation==45 and sk.survey==30 and sk.piloting==10 and sk.combat==10 and sk.engineering==10 and sk.medicine==10 and sk.communion==10,"example skills")
	check(sk.keys().size()==P.SKILLS.size(),"seven skills")
	var skills_ok := true
	for main in P.JOBS + P.HIDDEN:
		for support in P.JOBS:
			for origin in P.ORIGINS:
				var v: Dictionary = P.skills(main,support,origin)
				var total := 0
				for k in v:
					total += v[k]
					if v[k] < 10 or v[k] > 100:
						skills_ok = false
				if total != 125:
					skills_ok = false
	check(skills_ok,"every profile's skills stay in 10..100 and total 125")
	# Faction standing (DEV-018, rescaled by DEV-021): all six factions on -100..+100, corsairs wary by default.
	var st: Dictionary = P.standing("refugee")
	check(st.keys().size()==6 and st.ashline==10 and st.helion==-10 and st.vela==0 and st.corsairs==-20,"refugee standing covers six factions")
	check(P.band(st.ashline)==0 and P.band(st.helion)==0 and P.band(st.corsairs)==-1,"refugee leans inside neutral; corsairs wary")
	check(P.standing("pirate_hand").corsairs==30 and P.band(30)==1,"pirate deckhand starts friendly with the corsairs")
	check(P.standing("veteran").helion==30,"veteran starts friendly with Helion")
	check([P.band(-100),P.band(-60),P.band(-59),P.band(-20),P.band(-19),P.band(19),P.band(20),P.band(59),P.band(60),P.band(100)]==[-2,-2,-1,-1,0,0,1,1,2,2],"band edges")
	var mild := true
	var insiders := []
	for o in P.ORIGINS:
		var so := P.standing(o)
		for f in P.FACTIONS:
			if P.band(so[f]) == -2 or P.band(so[f]) == 2:
				mild = false
			if P.band(so[f]) == 1:
				insiders.append(o)
	check(mild,"no origin starts hostile or allied with anyone")
	check(insiders == ["veteran","pirate_hand"] or insiders == ["pirate_hand","veteran"],"only the two insider origins start friendly")
	var made: Dictionary = P.make_profile([0,0,0,0,0],"pilot","scout","pirate_hand","sparrow","scanner")
	check(made.standing == P.standing("pirate_hand") and made.standing.size()==6,"profile keeps the full standing map")
	var st_ok := true
	for o in P.ORIGINS:
		for f in P.ORIGIN_DATA[o].standing:
			if not (f in P.FACTIONS):
				st_ok = false
	check(st_ok,"every origin names only known factions")
	# Every answer combination yields a complete, distinct recommendation.
	var all_ok := true
	for code in range(1024):
		var a := []
		for i in range(5):
			a.append((code >> (i*2)) & 3)
		var r: Dictionary = P.recommend(a)
		if r.main==r.support or not (r.origin in P.ORIGINS) or not (r.ship in P.SHIPS):
			all_ok = false
		if P.make_profile(a,r.main,r.support,r.origin,r.ship,"scanner").is_empty():
			all_ok = false
	check(all_ok,"all 1024 answer sets produce a valid recommended profile")
	# Profile validation.
	check(P.make_profile(ex,"envoy","envoy","refugee","mule","scanner").is_empty(),"main and support must differ")
	check(P.make_profile(ex,"smuggler","scout","refugee","mule","scanner").is_empty(),"locked hidden job rejected")
	check(not P.make_profile([0,2,0,0,3],"smuggler","pilot","pirate_hand","sparrow","turret").is_empty(),"unlocked hidden job accepted")
	var prof: Dictionary = P.make_profile(ex,"pilot","engineer","veteran","sparrow","thruster")
	check(not prof.is_empty() and prof.stats==[6,2,2,3] and not prof.accepted_recommendation,"manual edits allowed; thruster adds agility")
	check(P.valid_profile(JSON.parse_string(JSON.stringify(prof))),"profile survives JSON round trip")
	check(prof.skills.piloting==45 and prof.skills.engineering==25 and prof.skills.combat==15,"profile carries skills from its choices")
	check(not P.valid_profile({"version":1,"answers":[0,0],"main":"pilot"}),"incomplete profile rejected")
	# DEV-023: the first companion is part of the profile; older profiles without one stay valid.
	check(not prof.has("companion"),"profile without a companion (saved before DEV-023) has none")
	var with_cp: Dictionary = P.make_profile(ex,"pilot","engineer","veteran","sparrow","thruster","cp3")
	check(with_cp.get("companion")=="cp3" and P.valid_profile(JSON.parse_string(JSON.stringify(with_cp))),"companion survives JSON round trip")
	check(P.make_profile(ex,"pilot","engineer","veteran","sparrow","thruster","cp9").is_empty(),"unknown companion rejected")
	check(P.COMPANIONS.size()==5 and P.COMPANIONS.all(func(c): return P.COMPANION_JOBS[c].size()==2 and P.COMPANION_JOBS[c].all(func(j): return P.JOBS.has(j))),"five companions, each offering two general classes (DEV-025)")
	var sets := {}
	for c in P.COMPANIONS:
		sets[str(P.COMPANION_JOBS[c])] = true
	check(sets.size()==5,"no two companions offer the same classes")
	var with_job := P.make_profile(ex,"pilot","engineer","veteran","sparrow","thruster","cp3","envoy")
	check(with_job.get("companion_job")=="envoy" and P.valid_profile(JSON.parse_string(JSON.stringify(with_job))),"companion class saved and survives JSON round trip")
	check(P.make_profile(ex,"pilot","engineer","veteran","sparrow","thruster","cp3","pilot").is_empty() and P.make_profile(ex,"pilot","engineer","veteran","sparrow","thruster","","medic").is_empty(),"a class the companion does not offer, or a class without a companion, is rejected")
	check(P.ship_stats("lantern","scanner")==[3,3,3,6] and P.ship_stats("mule","turret")==[2,5,5,2],"gear stat effects")
	print("START PROFILE %d failures" % failures)
	quit(1 if failures else 0)
