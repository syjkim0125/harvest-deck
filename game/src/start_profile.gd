extends RefCounted
## STEP 03/04 start profile rules (DEV-012..015). Pure data + scoring, no UI.
## All names, numbers and effects are hypotheses; see docs/development/steps/03-character-creation.md and 04-ship-selection.md.

const JOBS := ["pilot","scout","vanguard","engineer","medic","envoy"]
const HIDDEN := ["smuggler","pilgrim","beastmaster","resonant"]
const ORIGINS := ["dock_kid","frontier","veteran","refugee","choir_orphan","pirate_hand"]
const SHIPS := ["sparrow","lantern","mule"]
const GEAR := ["scanner","cargo_pod","thruster","turret"]
const STATS := ["agility","hull","cargo","sensor"]
## DEV-023 (D39 changed 2026-12-08): the first companion is chosen at the start, in the order of the cards in the
## reference picture; later companions join through encounters (STEP 08). Names (cp0_n..) are provisional and the
## choice has no game effect yet.
const COMPANIONS := ["cp0","cp1","cp2","cp3","cp4"]
## DEV-026: each companion offers its own two general classes, picked on the hologram (first is the default).
## Companion-only classes are candidates in docs only (STEP 03 §10.8), to be added later (STEP 08).
const COMPANION_JOBS := {"cp0":["scout","pilot"],"cp1":["vanguard","engineer"],"cp2":["engineer","pilot"],
	"cp3":["medic","envoy"],"cp4":["envoy","scout"]}
## Captain proficiencies (DEV-017): one per general class plus communion, 0..100, grown by real activity (D34).
const SKILLS := ["piloting","survey","combat","engineering","medicine","negotiation","communion"]
## Skill each class trains. Hidden-class mapping is a hypothesis (DEV-017).
const JOB_SKILL := {"pilot":"piloting","scout":"survey","vanguard":"combat","engineer":"engineering","medic":"medicine","envoy":"negotiation",
	"smuggler":"piloting","pilgrim":"communion","beastmaster":"communion","resonant":"communion"}
## Start values (hypothesis, DEV-017): base, main class, specialization, each of the origin's two jobs.
const SKILL_BASE := 10
const SKILL_MAIN := 30
const SKILL_SUPPORT := 15
const SKILL_ORIGIN := 5
## Factions shown on the captain profile (DEV-018), in display order. Standing is -2..+2.
const FACTIONS := ["vela","outriders","helion","ashline","choir","corsairs"]

## QUESTIONS[q][option] = [main job (+2), support job (+1), hidden mark or ""]
const QUESTIONS := [
	[["pilot","vanguard",""],["scout","engineer","beastmaster"],["medic","envoy",""],["envoy","scout",""]],
	[["vanguard","medic",""],["envoy","pilot",""],["scout","envoy","smuggler"],["engineer","medic",""]],
	[["scout","pilot",""],["medic","scout","beastmaster"],["engineer","vanguard",""],["envoy","medic",""]],
	[["pilot","scout",""],["engineer","pilot",""],["medic","envoy",""],["vanguard","engineer",""]],
	[["envoy","scout",""],["engineer","scout",""],["medic","pilot","pilgrim"],["envoy","vanguard","smuggler"]],
]

const ROW := {"pilot":"back","scout":"back","vanguard":"front","engineer":"both","medic":"back","envoy":"back",
	"smuggler":"back","pilgrim":"back","beastmaster":"back","resonant":"back"}
## Recommended ships per job; the first entry is shown as the recommendation.
const JOB_SHIPS := {"pilot":["sparrow"],"scout":["lantern"],"vanguard":["mule"],"engineer":["mule"],"medic":["lantern"],"envoy":["mule","sparrow"],
	"smuggler":["sparrow"],"pilgrim":["lantern"],"beastmaster":["lantern"],"resonant":["lantern"]}

## ORIGIN_DATA[id] = {jobs: two recommended jobs, standing: faction -> -100..+100}
## DEV-021 (2026-12-08): most origins lean only slightly (+10, still "neutral"); the two insider origins start
## "friendly" (+30); no origin starts hostile. The player picks a direction later in play.
const ORIGIN_DATA := {
	"dock_kid":{"jobs":["engineer","envoy"],"standing":{"vela":10}},
	"frontier":{"jobs":["scout","medic"],"standing":{"outriders":10}},
	"veteran":{"jobs":["vanguard","pilot"],"standing":{"helion":30,"ashline":-10}},
	"refugee":{"jobs":["envoy","scout"],"standing":{"ashline":10,"helion":-10}},
	"choir_orphan":{"jobs":["medic","envoy"],"standing":{"choir":10}},
	"pirate_hand":{"jobs":["pilot","scout"],"standing":{"corsairs":30,"helion":-15}},
}

## SHIP_DATA[id] = {stats: agility/hull/cargo/sensor 1..5, crew, lab}
const SHIP_DATA := {
	"sparrow":{"stats":[5,2,2,3],"crew":3,"lab":"craft_small"},
	"lantern":{"stats":[3,3,3,5],"crew":4,"lab":"research"},
	"mule":{"stats":[2,5,5,2],"crew":5,"lab":"craft_living"},
}
## GEAR_DATA[id] = stat index raised by one, or -1 for the turret card.
const GEAR_DATA := {"scanner":3,"cargo_pod":2,"thruster":0,"turret":-1}

static func valid_answers(answers: Array) -> bool:
	if answers.size() != QUESTIONS.size():
		return false
	for i in range(answers.size()):
		var a = answers[i]
		if typeof(a) != TYPE_INT or a < 0 or a >= QUESTIONS[i].size():
			return false
	return true

## Returns {scores, plus2, last2} for the answered prefix (answers may be partial).
static func tally(answers: Array) -> Dictionary:
	var scores := {}
	var plus2 := {}
	var last2 := {}
	for job in JOBS:
		scores[job] = 0
		plus2[job] = 0
		last2[job] = -1
	for i in range(min(answers.size(),QUESTIONS.size())):
		var opt: Array = QUESTIONS[i][int(answers[i])]
		scores[opt[0]] += 2
		plus2[opt[0]] += 1
		last2[opt[0]] = i
		scores[opt[1]] += 1
	return {"scores":scores,"plus2":plus2,"last2":last2}

## Ranking. Tie-break (hypothesis, DEV-016): more +2 answers, then the more recent +2 answer.
static func ranked_jobs(answers: Array) -> Array:
	var t := tally(answers)
	var order: Array = JOBS.duplicate()
	order.sort_custom(func(a, b):
		if t.scores[a] != t.scores[b]:
			return t.scores[a] > t.scores[b]
		if t.plus2[a] != t.plus2[b]:
			return t.plus2[a] > t.plus2[b]
		if t.last2[a] != t.last2[b]:
			return t.last2[a] > t.last2[b]
		return JOBS.find(a) < JOBS.find(b))
	return order

static func marks(answers: Array) -> Dictionary:
	var m := {"smuggler":0,"pilgrim":0,"beastmaster":0}
	for i in range(min(answers.size(),QUESTIONS.size())):
		var mark: String = QUESTIONS[i][int(answers[i])][2]
		if mark != "":
			m[mark] += 1
	return m

## Hidden jobs available at creation. Origin never contributes (DEV-015).
static func hidden_unlocked(answers: Array) -> Array:
	var found := []
	var m := marks(answers)
	var main: String = ranked_jobs(answers)[0]
	if m.smuggler >= 2:
		found.append("smuggler")
	if m.pilgrim >= 1 and main == "medic":
		found.append("pilgrim")
	if m.beastmaster >= 2:
		found.append("beastmaster")
	# Resonant (DEV-017): Q3B "follow the strange creature" + Q4C "a home we share".
	if answers.size() >= 4 and int(answers[2]) == 1 and int(answers[3]) == 2:
		found.append("resonant")
	return found

## Origin recommendation (DEV-015): highest sum of its two job scores.
## Tie-break (hypothesis, DEV-016): origin that includes the main job, then fixed order.
static func origin_scores(answers: Array) -> Dictionary:
	var s: Dictionary = tally(answers).scores
	var out := {}
	for o in ORIGINS:
		var jobs: Array = ORIGIN_DATA[o].jobs
		out[o] = int(s[jobs[0]]) + int(s[jobs[1]])
	return out

static func recommended_origin(answers: Array) -> String:
	var sums := origin_scores(answers)
	var main: String = ranked_jobs(answers)[0]
	var best := ""
	for o in ORIGINS:
		if best == "":
			best = o
			continue
		if sums[o] > sums[best]:
			best = o
		elif sums[o] == sums[best] and main in ORIGIN_DATA[o].jobs and not (main in ORIGIN_DATA[best].jobs):
			best = o
	return best

static func recommend(answers: Array) -> Dictionary:
	var ranked := ranked_jobs(answers)
	var main: String = ranked[0]
	return {"main":main,"support":ranked[1],"origin":recommended_origin(answers),
		"ship":JOB_SHIPS[main][0],"hidden":hidden_unlocked(answers)}

## Starting proficiencies derived from the chosen profile, never from raw answer scores (D30).
static func skills(main: String, support: String, origin: String) -> Dictionary:
	var out := {}
	for k in SKILLS:
		out[k] = SKILL_BASE
	if JOB_SKILL.has(main):
		out[JOB_SKILL[main]] += SKILL_MAIN
	if JOB_SKILL.has(support):
		out[JOB_SKILL[support]] += SKILL_SUPPORT
	if ORIGIN_DATA.has(origin):
		for job in ORIGIN_DATA[origin].jobs:
			out[JOB_SKILL[job]] += SKILL_ORIGIN
	return out

## Standing every origin starts from unless it names the faction: the corsairs are wary of everyone (DEV-021,
## like pirates in Starsector and RimWorld); all other factions start at 0.
const BASE_STANDING := {"corsairs":-20}
## Upper bounds of the five named bands (-2 hostile .. +2 allied): <= -60, <= -20, < 20, < 60, else allied.
const BAND_EDGES := [-60,-20,20,60]

## Every faction's starting standing for an origin, -100..+100.
static func standing(origin: String) -> Dictionary:
	var out := {}
	var named: Dictionary = ORIGIN_DATA[origin].standing if ORIGIN_DATA.has(origin) else {}
	for f in FACTIONS:
		out[f] = clampi(int(named.get(f,BASE_STANDING.get(f,0))),-100,100)
	return out

## Named band of a standing value: -2 hostile, -1 wary, 0 neutral, 1 friendly, 2 allied.
static func band(v: int) -> int:
	if v <= BAND_EDGES[0]:
		return -2
	if v <= BAND_EDGES[1]:
		return -1
	if v < BAND_EDGES[2]:
		return 0
	if v < BAND_EDGES[3]:
		return 1
	return 2

static func recommended_ship(job: String) -> String:
	return JOB_SHIPS.get(job,["sparrow"])[0]

## Final ship stats with the chosen gear; values above 5 are kept (cap unresolved, STEP 04 §3).
static func ship_stats(ship: String, gear: String) -> Array:
	var stats: Array = SHIP_DATA[ship].stats.duplicate()
	var idx: int = GEAR_DATA.get(gear,-1)
	if idx >= 0:
		stats[idx] += 1
	return stats

## A confirmed profile is what the voyage saves. Main and support must differ;
## a hidden main job is only valid when unlocked by the answers.
static func make_profile(answers: Array, main: String, support: String, origin: String, ship: String, gear: String, companion: String = "", companion_job: String = "") -> Dictionary:
	if not valid_answers(answers):
		return {}
	var unlocked := hidden_unlocked(answers)
	if not (main in JOBS or main in unlocked):
		return {}
	if not (support in JOBS) or support == main:
		return {}
	if not (origin in ORIGINS) or not (ship in SHIPS) or not (gear in GEAR):
		return {}
	# Profiles saved before DEV-023 have no companion; a named one must be a real card.
	if not companion.is_empty() and not (companion in COMPANIONS):
		return {}
	# DEV-026: a companion's class must be one it offers; profiles saved before DEV-026 have none.
	if not companion_job.is_empty() and (companion.is_empty() or not (companion_job in COMPANION_JOBS[companion])):
		return {}
	var rec := recommend(answers)
	var out := {"version":1,"answers":answers.duplicate(),"main":main,"support":support,"origin":origin,
		"ship":ship,"gear":gear,"stats":ship_stats(ship,gear),"standing":standing(origin),"skills":skills(main,support,origin),
		"accepted_recommendation":main == rec.main}
	if not companion.is_empty():
		out["companion"] = companion
	if not companion_job.is_empty():
		out["companion_job"] = companion_job
	return out

static func valid_profile(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY or int(data.get("version",0)) != 1:
		return false
	var answers = data.get("answers",[])
	if typeof(answers) != TYPE_ARRAY:
		return false
	var ints := []
	for a in answers:
		if typeof(a) != TYPE_INT and typeof(a) != TYPE_FLOAT:
			return false
		ints.append(int(a))
	return not make_profile(ints,str(data.get("main","")),str(data.get("support","")),str(data.get("origin","")),
		str(data.get("ship","")),str(data.get("gear","")),str(data.get("companion","")),str(data.get("companion_job",""))).is_empty()
