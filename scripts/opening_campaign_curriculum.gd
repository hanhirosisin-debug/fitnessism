class_name OpeningCampaignCurriculum
extends RefCounted

## Opening desk long campaign: a vertical slice on how the self continues.
## Four layers: bodily survival → kin continuation → lineage/population → tech and consciousness.
## Not a breeding tutorial. Reproduction is kin investment; research rewrites boundaries; consciousness is a riskier form of continuation.
## The player is a specific individual, not a god. Others also act on their own fitness interests.
## Keep practice light: 1–2 "in the moment" exercises per beat, no grinding via global cumulative counts.
## practice_hits counts only the current exercise slot; resets when switching exercises.
## Funds are light friction only; progress comes from seeing relationships and taking key actions.

const TARGET_MINUTES := 120
const MAX_TURNS_FOR_CAMPAIGN := 60
const PRACTICE_CELEBRATE_SEC := 1.0


## Views unlocked by need when entering a beat (cumulative: union of current and prior beats).
## Deliberate order: body metrics → kin → fertility → fitness → inbreeding → comparative kinship → strategy/consciousness.
const VIEW_NEED_BY_BEAT: Dictionary = {
	"body_survive": ["health"],
	"body_grow": ["health"],
	"time_flow": ["health", "resource"],
	"give_kin": ["kinship_self"],
	"mate_and_breed": ["fertility", "kinship_self"],
	"raise_children": ["kinship_self", "fertility"],
	"fitness_research": ["fitness"],
	"inbreeding_pressure": ["own_inbreeding"],
	"new_blood": ["kinship_selected"],
	"consciousness_net": ["own_consciousness", "strategy_plane"],
}

## One-line hint when a view first appears by need (desk banner / log).
const VIEW_NEED_REVEAL: Dictionary = {
	"health": "The Health view appeared.",
	"resource": "The Resources view appeared.",
	"kinship_self": "The Kin to Me view appeared.",
	"fertility": "The Fertility view appeared.",
	"fitness": "The Fitness view appeared.",
	"own_inbreeding": "The Own Inbreeding view appeared.",
	"kinship_selected": "The Kin to Selected view appeared.",
	"own_consciousness": "The My Consciousness view appeared.",
	"strategy_plane": "The Strategy Plane view appeared.",
	"all_consciousness": "The Consciousness Factions view appeared.",
}


## beat_id order. Each beat: one lesson line + several light exercises.
const BEAT_ORDER: Array[String] = [
	"body_survive",
	"body_grow",
	"time_flow",
	"give_kin",
	"mate_and_breed",
	"raise_children",
	"fitness_research",
	"inbreeding_pressure",
	"new_blood",
	"consciousness_net",
]

const BEATS := {
	"body_survive": {
		"theme": "survival",
		"stage": -1,
		"lesson": "The body burns resources. [Survival] runs on its own; [Work] can add a little living money. Health on the left appears when you need it.",
		"dredge": {"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true},
		"practices": [
			{"id": "survive_1", "event": "survival", "need": 1, "hint": "Let [Survival] complete one cycle."},
			{"id": "work_1", "event": "work", "need": 1, "hint": "[Work] once to add a little living money."},
			{"id": "grow_prep", "event": "growth", "need": 1, "hint": "Drag the body into [Growth] once."},
		],
	},
	"body_grow": {
		"theme": "growth",
		"stage": -1,
		"lesson": "Burning alone is not enough. [Growth] keeps the body steady.",
		"dredge": {"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true},
		"practices": [
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "Grow once more."},
			{"id": "survive_1", "event": "survival", "need": 1, "hint": "Let [Survival] complete one cycle again."},
			{"id": "work_1", "event": "work", "need": 1, "hint": "[Work] once more."},
		],
	},
	"time_flow": {
		"theme": "survival",
		"stage": 0,
		"lesson": "Each time [Survival] completes a cycle, a year passes. The Resources view appears when you need it.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
		},
		"practices": [
			{"id": "turn_1", "event": "next_turn", "need": 1, "hint": "Let [Survival] complete one cycle (one year passes)."},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "Grow once to keep the body steady."},
			{"id": "turn_2", "event": "next_turn", "need": 1, "hint": "Pass another year."},
		],
	},
	"give_kin": {
		"theme": "growth",
		"stage": 1,
		"lesson": "Kin join the table. Kin to Me appears when you need it. Extend your interests beyond yourself.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
		},
		"practices": [
			{"id": "give_1", "event": "give", "need": 1, "hint": "Drag a relative into [Give] once."},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "Grow yourself once too."},
			{"id": "give_2", "event": "give", "need": 1, "hint": "Give once more."},
		],
	},
	"mate_and_breed": {
		"theme": "reproduction",
		"stage": 2,
		"lesson": "Kin investment: the Fertility view appears when you need it. The other party has interests too.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"outsider": true,
		},
		"practices": [
			{"id": "recruit_1", "event": "outsider", "need": 1, "hint": "[Recruit Mate] once."},
			{"id": "breed_try", "event": "reproduce_attempt", "need": 1, "hint": "Drag a mate into [Reproduce] and try once."},
			{"id": "breed_ok", "event": "reproduce_success", "need": 1, "hint": "Leave one offspring."},
		],
	},
	"raise_children": {
		"theme": "reproduction",
		"stage": 3,
		"lesson": "Offspring change the relationship structure. Use Kin to Me to compare with offspring.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"outsider": true,
		},
		"practices": [
			{"id": "give_1", "event": "give", "need": 1, "hint": "Give to offspring or kin once."},
			{"id": "turn_1", "event": "next_turn", "need": 1, "hint": "Pass a year and watch how relationships shift."},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "Grow yourself once."},
		],
	},
	"fitness_research": {
		"theme": "fitness",
		"stage": 4,
		"lesson": "The Fitness view appears when you need it. Drag tech cards into [Research] to rewrite the rules.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true,
			"outsider": true,
		},
		"practices": [
			{"id": "research_1", "event": "research_cycle", "need": 1, "hint": "Drag a research idea into [Research]."},
			{"id": "research_2", "event": "research_cycle", "need": 1, "hint": "Advance one more research cycle."},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "Outside research, the body still needs care."},
		],
	},
	"inbreeding_pressure": {
		"theme": "fitness",
		"stage": 5,
		"lesson": "Isolation has a cost. Own Inbreeding appears when you need it—first, see F.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true,
			"outsider": true,
		},
		"practices": [
			{"id": "give_1", "event": "give", "need": 1, "hint": "Give once and compare F on the card."},
			{"id": "research_1", "event": "research_cycle", "need": 1, "hint": "Do one more research cycle."},
			{"id": "breed_1", "event": "reproduce_attempt", "need": 1, "hint": "Try kin investment once more."},
		],
	},
	"new_blood": {
		"theme": "fitness",
		"stage": 6,
		"lesson": "Kin to Selected appears when you need it. New blood dilutes isolation.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true, "outsider": true,
		},
		"practices": [
			{"id": "outsider_1", "event": "outsider", "need": 1, "hint": "[Accept Outsider] or [Recruit Mate] once."},
			{"id": "breed_1", "event": "reproduce_attempt", "need": 1, "hint": "Try once with someone more distant."},
			{"id": "turn_1", "event": "next_turn", "need": 1, "hint": "Pass another year."},
		],
	},
	"consciousness_net": {
		"theme": "fitness",
		"stage": 7,
		"lesson": "The body is not enough in the end. My Consciousness appears when you need it. Try copying and transferring.",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true, "outsider": true,
			"consciousness": true,
		},
		"practices": [
			{"id": "research_1", "event": "research_cycle", "need": 1, "hint": "Advance research once more."},
			{"id": "copy_1", "event": "copy", "need": 1, "hint": "Try consciousness copy once (may be refused)."},
			{"id": "transfer_1", "event": "transfer", "need": 1, "hint": "Try consciousness transfer once (may be refused)."},
		],
	},
}


static func default_progress() -> Dictionary:
	return {
		"beat_index": 0,
		"practice_index": 0,
		"practice_hits": 0,
		"counters": {},
		"completed_beats": [],
		"body_done": false,
		"victory": false,
		"lesson_shown": {},
	}


static func normalize_progress(raw: Dictionary) -> Dictionary:
	var progress := default_progress()
	for key in progress.keys():
		if raw.has(key):
			progress[key] = raw[key]
	if typeof(progress["counters"]) != TYPE_DICTIONARY:
		progress["counters"] = {}
	if typeof(progress["completed_beats"]) != TYPE_ARRAY:
		progress["completed_beats"] = []
	if typeof(progress["lesson_shown"]) != TYPE_DICTIONARY:
		progress["lesson_shown"] = {}
	progress["beat_index"] = clampi(int(progress["beat_index"]), 0, maxi(0, BEAT_ORDER.size() - 1))
	progress["practice_index"] = maxi(0, int(progress["practice_index"]))
	progress["practice_hits"] = maxi(0, int(progress.get("practice_hits", 0)))
	return progress


static func current_beat_id(progress: Dictionary) -> String:
	var idx := clampi(int(progress.get("beat_index", 0)), 0, BEAT_ORDER.size() - 1)
	return BEAT_ORDER[idx]


static func current_beat(progress: Dictionary) -> Dictionary:
	var beat_id := current_beat_id(progress)
	return (BEATS.get(beat_id, {}) as Dictionary).duplicate(true)


static func current_practice(progress: Dictionary) -> Dictionary:
	var beat := current_beat(progress)
	var practices := beat.get("practices", []) as Array
	if practices.is_empty():
		return {}
	var idx := clampi(int(progress.get("practice_index", 0)), 0, practices.size() - 1)
	return (practices[idx] as Dictionary).duplicate(true)


static func desk_line(progress: Dictionary) -> String:
	if bool(progress.get("victory", false)):
		return "The structure of continuation holds. The body's \"1\" can vanish; what still counts as you remains an open question."
	var beat := current_beat(progress)
	var practice := current_practice(progress)
	var lesson := str(beat.get("lesson", ""))
	var beat_id := current_beat_id(progress)
	var shown := progress.get("lesson_shown", {}) as Dictionary
	if not bool(shown.get(beat_id, false)):
		return lesson
	var hint := str(practice.get("hint", ""))
	var event := str(practice.get("event", ""))
	var need := int(practice.get("need", 1))
	var have := int(progress.get("practice_hits", 0))
	var p_idx := int(progress.get("practice_index", 0)) + 1
	var p_total := (beat.get("practices", []) as Array).size()
	return "Practice %d/%d · %s (%d/%d)" % [p_idx, p_total, hint, mini(have, need), need]


static func lesson_for_current(progress: Dictionary) -> String:
	return str(current_beat(progress).get("lesson", ""))


static func campaign_stage(progress: Dictionary) -> int:
	var stage := -1
	for i in range(int(progress.get("beat_index", 0)) + 1):
		if i >= BEAT_ORDER.size():
			break
		var beat := BEATS.get(BEAT_ORDER[i], {}) as Dictionary
		stage = maxi(stage, int(beat.get("stage", -1)))
	return maxi(stage, 0) if bool(progress.get("body_done", false)) else maxi(stage, -1)


static func dredge_flags(progress: Dictionary) -> Dictionary:
	var flags := {
		"work": true, "survival": true, "growth": true,
		"body": true, "funds": true, "job": true,
		"give": false, "relative_card": false,
		"reproduce": false, "mate_card": false, "child_cards": false,
		"research_card": false, "research_slot": false,
		"outsider": false, "consciousness": false,
		"call_pool": false, "call_research": false,
	}
	var upto := clampi(int(progress.get("beat_index", 0)), 0, BEAT_ORDER.size() - 1)
	for i in range(upto + 1):
		var beat := BEATS.get(BEAT_ORDER[i], {}) as Dictionary
		var dredge := beat.get("dredge", {}) as Dictionary
		for key in dredge.keys():
			if bool(dredge[key]):
				flags[key] = true
	# Research stays on the desk; no tech-tree screen jump.
	flags["call_research"] = false
	if bool(progress.get("body_done", false)):
		flags["call_pool"] = false
	flags["victory"] = bool(progress.get("victory", false))
	return flags


static func mark_lesson_shown(progress: Dictionary) -> Dictionary:
	var next := progress.duplicate(true)
	var shown := (next.get("lesson_shown", {}) as Dictionary).duplicate(true)
	shown[current_beat_id(next)] = true
	next["lesson_shown"] = shown
	return next


static func note_event(progress: Dictionary, event: String, amount: int = 1, context: Dictionary = {}) -> Dictionary:
	var next := normalize_progress(progress)
	if bool(next.get("victory", false)):
		return next
	var counters := (next.get("counters", {}) as Dictionary).duplicate(true)
	if event == "funds_above":
		var funds := float(context.get("funds", 0.0))
		counters[event] = int(maxi(int(counters.get(event, 0)), int(floor(funds))))
	elif event == "continuation":
		counters[event] = maxi(int(counters.get(event, 0)), amount)
	else:
		counters[event] = int(counters.get(event, 0)) + amount
	next["counters"] = counters
	# Current practice counts only hits for this slot, avoiding late-game grind from global totals.
	var practice := current_practice(next)
	if not practice.is_empty() and str(practice.get("event", "")) == event:
		next["practice_hits"] = int(next.get("practice_hits", 0)) + amount
	return next


static func is_current_practice_met(progress: Dictionary) -> bool:
	var next := normalize_progress(progress)
	if bool(next.get("victory", false)):
		return false
	var practice := current_practice(next)
	if practice.is_empty():
		return false
	var need := int(practice.get("need", 1))
	var have := int(next.get("practice_hits", 0))
	return have >= need


static func practice_complete_line(progress: Dictionary) -> String:
	var practice := current_practice(progress)
	if practice.is_empty():
		return "Practice complete"
	var hint := str(practice.get("hint", "Practice"))
	var need := int(practice.get("need", 1))
	var have := int(progress.get("practice_hits", 0))
	return "Done · %s (%d/%d)" % [hint, mini(have, need), need]


## Advance one practice slot or one beat; call after completion animation finishes.
static func advance_one_practice(progress: Dictionary) -> Dictionary:
	var next := normalize_progress(progress)
	if bool(next.get("victory", false)):
		return next
	if not is_current_practice_met(next):
		return next
	var beat := current_beat(next)
	var practices := beat.get("practices", []) as Array
	var p_idx := int(next.get("practice_index", 0))
	if p_idx + 1 < practices.size():
		next["practice_index"] = p_idx + 1
		next["practice_hits"] = 0
		return next
	var completed := (next.get("completed_beats", []) as Array).duplicate()
	var beat_id := current_beat_id(next)
	if not completed.has(beat_id):
		completed.append(beat_id)
	next["completed_beats"] = completed
	if beat_id == "body_grow":
		next["body_done"] = true
	var b_idx := int(next.get("beat_index", 0))
	if b_idx + 1 < BEAT_ORDER.size():
		next["beat_index"] = b_idx + 1
		next["practice_index"] = 0
		next["practice_hits"] = 0
	else:
		next["victory"] = true
		next["practice_hits"] = 0
	return next


## Debug/skip: fill current beat practice counts, then move to next beat.
static func skip_to_next_beat(progress: Dictionary) -> Dictionary:
	var before := normalize_progress(progress)
	if bool(before.get("victory", false)):
		return before
	var before_id := current_beat_id(before)
	var beat := current_beat(before)
	var practices := beat.get("practices", []) as Array
	var counters := (before.get("counters", {}) as Dictionary).duplicate(true)
	for item in practices:
		var practice := item as Dictionary
		var event := str(practice.get("event", ""))
		if event.is_empty():
			continue
		var need := int(practice.get("need", 1))
		counters[event] = maxi(int(counters.get(event, 0)), need)
	var next := before.duplicate(true)
	next["counters"] = counters
	# Mark current beat practices complete in one pass and advance.
	while current_beat_id(next) == before_id and not bool(next.get("victory", false)):
		var cur := current_practice(next)
		if cur.is_empty():
			break
		var before_p := int(next.get("practice_index", 0))
		next["practice_hits"] = int(cur.get("need", 1))
		var advanced := advance_one_practice(next)
		if int(advanced.get("practice_index", 0)) == before_p and current_beat_id(advanced) == before_id:
			break
		next = advanced
	if current_beat_id(next) == before_id and not bool(next.get("victory", false)):
		var completed := (next.get("completed_beats", []) as Array).duplicate()
		if not completed.has(before_id):
			completed.append(before_id)
		next["completed_beats"] = completed
		if before_id == "body_grow":
			next["body_done"] = true
		var b_idx := int(next.get("beat_index", 0))
		if b_idx + 1 < BEAT_ORDER.size():
			next["beat_index"] = b_idx + 1
			next["practice_index"] = 0
			next["practice_hits"] = 0
		else:
			next["victory"] = true
			next["practice_hits"] = 0
	return next


static func _try_complete_practices(progress: Dictionary) -> Dictionary:
	var next := normalize_progress(progress)
	var guard := 0
	while guard < 24:
		guard += 1
		if not is_current_practice_met(next):
			break
		var before_beat := int(next.get("beat_index", 0))
		var before_p := int(next.get("practice_index", 0))
		next = advance_one_practice(next)
		if int(next.get("beat_index", 0)) == before_beat and int(next.get("practice_index", 0)) == before_p:
			break
	if int((next.get("counters", {}) as Dictionary).get("continuation", 0)) >= 3:
		next["victory"] = true
	return next


static func progress_summary(progress: Dictionary) -> String:
	var beat_idx := int(progress.get("beat_index", 0)) + 1
	var total := BEAT_ORDER.size()
	var theme := str(current_beat(progress).get("theme", ""))
	return "Main line %d/%d · %s" % [mini(beat_idx, total), total, _theme_name(theme)]


static func beat_title(beat_id: String) -> String:
	match beat_id:
		"body_survive":
			return "Body Survival"
		"body_grow":
			return "Steady the Body"
		"time_flow":
			return "Time Pressure"
		"give_kin":
			return "Kin Extended"
		"mate_and_breed":
			return "Kin Investment"
		"raise_children":
			return "Offspring and Meaning"
		"fitness_research":
			return "Rewrite the Rules"
		"inbreeding_pressure":
			return "Cost of Isolation"
		"new_blood":
			return "New Blood and Population"
		"consciousness_net":
			return "Consciousness Boundary"
	return beat_id


static func task_list_entries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i in range(BEAT_ORDER.size()):
		var beat_id := BEAT_ORDER[i]
		var beat := BEATS.get(beat_id, {}) as Dictionary
		result.append({
			"id": beat_id,
			"index": i + 1,
			"title": beat_title(beat_id),
			"lesson": str(beat.get("lesson", "")),
		})
	return result


## Jump to standard opening progress for a given beat: prior beats complete, current beat practice starts at 0.
static func progress_jumped_to_beat(beat_id: String) -> Dictionary:
	var progress := default_progress()
	var target := BEAT_ORDER.find(beat_id)
	if target < 0:
		return progress
	var counters: Dictionary = {}
	var completed: Array = []
	var shown: Dictionary = {}
	for i in range(target):
		var prior_id := BEAT_ORDER[i]
		completed.append(prior_id)
		shown[prior_id] = true
		var prior := BEATS.get(prior_id, {}) as Dictionary
		for item in prior.get("practices", []) as Array:
			var practice := item as Dictionary
			var event := str(practice.get("event", ""))
			if event.is_empty():
				continue
			counters[event] = maxi(int(counters.get(event, 0)), int(practice.get("need", 1)))
	# When jumping to the breeding beat, ensure growth effort threshold is met (otherwise reproduction is blocked).
	if target >= BEAT_ORDER.find("mate_and_breed"):
		counters["growth"] = maxi(int(counters.get("growth", 0)), 2)
	progress["beat_index"] = target
	progress["practice_index"] = 0
	progress["practice_hits"] = 0
	progress["counters"] = counters
	progress["completed_beats"] = completed
	progress["lesson_shown"] = shown
	progress["body_done"] = target > BEAT_ORDER.find("body_grow")
	progress["victory"] = false
	return progress


static func _theme_name(theme: String) -> String:
	match theme:
		"survival":
			return "Body"
		"growth":
			return "Kin"
		"reproduction":
			return "Lineage"
		"fitness":
			return "Boundary"
		"tech":
			return "Consciousness"
	return theme


## Views unlocked by need at current progress (includes current beat; after campaign victory, all needed views are treated as open).
static func views_unlocked_by_need(progress: Dictionary) -> Dictionary:
	var flags: Dictionary = {}
	var next := normalize_progress(progress)
	var upto := int(next.get("beat_index", 0))
	if bool(next.get("victory", false)):
		upto = BEAT_ORDER.size() - 1
	upto = clampi(upto, 0, BEAT_ORDER.size() - 1)
	for i in range(upto + 1):
		var beat_id := BEAT_ORDER[i]
		for mode in VIEW_NEED_BY_BEAT.get(beat_id, []) as Array:
			flags[str(mode)] = true
	return flags


static func view_unlocked_by_need(mode: String, progress: Dictionary) -> bool:
	return bool(views_unlocked_by_need(progress).get(mode, false))


static func view_need_reveal_line(mode: String) -> String:
	return str(VIEW_NEED_REVEAL.get(mode, "The %s view appeared as needed." % mode))


## Newly needed views for this beat relative to the prior beat (for banner hints).
static func newly_needed_views(progress: Dictionary) -> Array[String]:
	var next := normalize_progress(progress)
	var beat_idx := clampi(int(next.get("beat_index", 0)), 0, BEAT_ORDER.size() - 1)
	var beat_id := BEAT_ORDER[beat_idx]
	var result: Array[String] = []
	for mode in VIEW_NEED_BY_BEAT.get(beat_id, []) as Array:
		result.append(str(mode))
	return result
