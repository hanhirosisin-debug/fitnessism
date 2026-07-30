class_name OpeningCampaignCurriculum
extends RefCounted

## 开局桌面长战役：关于「自我如何延续」的纵向切片。
## 四层：身体生存 → 亲缘延续 → 谱系/群体 → 科技与意识。
## 不是繁衍教程。生殖是亲缘投资；科研是改写边界；意识是更危险的延续形态。
## 玩家是一个具体个体，不是上帝。他人也按自己的适合度利益行动。
## 学练要轻：每拍 1～2 个「当下」练习，不用全局累计次数逼磨。
## practice_hits 只计当前这一格练习；换练习时清零。
## 资金只是轻摩擦；推进靠看见关系与做关键行动。

const TARGET_MINUTES := 120
const MAX_TURNS_FOR_CAMPAIGN := 60
const PRACTICE_CELEBRATE_SEC := 1.0


## 进入该拍时，因需要解锁的视角（累积：当前拍及之前拍的并集）。
## 顺序刻意：身体量 → 亲缘 → 生育 → 适合度 → 近交 → 比较亲缘 → 策略/意识。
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

## 视角刚因需要出现时的一句提示（桌面横幅 / 日志）。
const VIEW_NEED_REVEAL: Dictionary = {
	"health": "视角「健康」出现了。",
	"resource": "视角「资源」出现了。",
	"kinship_self": "视角「与我亲缘」出现了。",
	"fertility": "视角「生育」出现了。",
	"fitness": "视角「适合」出现了。",
	"own_inbreeding": "视角「自身近交」出现了。",
	"kinship_selected": "视角「与选中亲缘」出现了。",
	"own_consciousness": "视角「我的意识」出现了。",
	"strategy_plane": "视角「策略平面」出现了。",
	"all_consciousness": "视角「意识势力」出现了。",
}


## beat_id 顺序。每个 beat：1 句教学 + 若干轻量练习。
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
		"lesson": "身体会消耗。【生存】自己来取；【工作】可补一点生活费。左侧「健康」会因需要出现。",
		"dredge": {"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true},
		"practices": [
			{"id": "survive_1", "event": "survival", "need": 1, "hint": "让【生存】转完一轮。"},
			{"id": "work_1", "event": "work", "need": 1, "hint": "【工作】一次，补一点生活费。"},
			{"id": "grow_prep", "event": "growth", "need": 1, "hint": "把身体拖进【生长】一次。"},
		],
	},
	"body_grow": {
		"theme": "growth",
		"stage": -1,
		"lesson": "只消耗不够。【生长】稳住身体。",
		"dredge": {"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true},
		"practices": [
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "再生长一次。"},
			{"id": "survive_1", "event": "survival", "need": 1, "hint": "再让【生存】转完一轮。"},
			{"id": "work_1", "event": "work", "need": 1, "hint": "再【工作】一次。"},
		],
	},
	"time_flow": {
		"theme": "survival",
		"stage": 0,
		"lesson": "【生存】每转完一轮就过一年。「资源」视角因需要出现。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
		},
		"practices": [
			{"id": "turn_1", "event": "next_turn", "need": 1, "hint": "再让【生存】转完一轮（过一年）。"},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "生长一次，稳住身体。"},
			{"id": "turn_2", "event": "next_turn", "need": 1, "hint": "再过一年。"},
		],
	},
	"give_kin": {
		"theme": "growth",
		"stage": 1,
		"lesson": "近亲上桌。「与我亲缘」因需要出现。把利益伸出自己之外。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
		},
		"practices": [
			{"id": "give_1", "event": "give", "need": 1, "hint": "把近亲拖进【给予】一次。"},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "自己也生长一次。"},
			{"id": "give_2", "event": "give", "need": 1, "hint": "再给予一次。"},
		],
	},
	"mate_and_breed": {
		"theme": "reproduction",
		"stage": 2,
		"lesson": "亲缘投资：「生育」视角因需要出现。对方也有利益。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"outsider": true,
		},
		"practices": [
			{"id": "recruit_1", "event": "outsider", "need": 1, "hint": "【招募对象】一次。"},
			{"id": "breed_try", "event": "reproduce_attempt", "need": 1, "hint": "把对象拖进【生殖】试一次。"},
			{"id": "breed_ok", "event": "reproduce_success", "need": 1, "hint": "留下一个子代。"},
		],
	},
	"raise_children": {
		"theme": "reproduction",
		"stage": 3,
		"lesson": "子代改变了关系结构。用「与我亲缘」对照子代。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"outsider": true,
		},
		"practices": [
			{"id": "give_1", "event": "give", "need": 1, "hint": "给予子代或近亲一次。"},
			{"id": "turn_1", "event": "next_turn", "need": 1, "hint": "过一年，看关系如何变。"},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "自己生长一次。"},
		],
	},
	"fitness_research": {
		"theme": "fitness",
		"stage": 4,
		"lesson": "「适合」视角因需要出现。把科技卡拖进【科研】改写规则。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true,
			"outsider": true,
		},
		"practices": [
			{"id": "research_1", "event": "research_cycle", "need": 1, "hint": "把一个研究念头拖进【科研】。"},
			{"id": "research_2", "event": "research_cycle", "need": 1, "hint": "再推进一个科研周期。"},
			{"id": "grow_1", "event": "growth", "need": 1, "hint": "研究之外，身体仍要养。"},
		],
	},
	"inbreeding_pressure": {
		"theme": "fitness",
		"stage": 5,
		"lesson": "封闭有代价。「自身近交」因需要出现——先看见 F。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true,
			"outsider": true,
		},
		"practices": [
			{"id": "give_1", "event": "give", "need": 1, "hint": "给予一次，对照卡上的 F。"},
			{"id": "research_1", "event": "research_cycle", "need": 1, "hint": "再做一次科研。"},
			{"id": "breed_1", "event": "reproduce_attempt", "need": 1, "hint": "再尝试一次亲缘投资。"},
		],
	},
	"new_blood": {
		"theme": "fitness",
		"stage": 6,
		"lesson": "「与选中亲缘」因需要出现。新血用来稀释封闭。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true, "outsider": true,
		},
		"practices": [
			{"id": "outsider_1", "event": "outsider", "need": 1, "hint": "【接纳外来者】或【招募对象】一次。"},
			{"id": "breed_1", "event": "reproduce_attempt", "need": 1, "hint": "与更远的人尝试一次。"},
			{"id": "turn_1", "event": "next_turn", "need": 1, "hint": "再过一年。"},
		],
	},
	"consciousness_net": {
		"theme": "fitness",
		"stage": 7,
		"lesson": "身体终究不够。「我的意识」因需要出现。尝试复制与迁移。",
		"dredge": {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
			"give": true, "relative_card": true,
			"reproduce": true, "mate_card": true, "child_cards": true,
			"research_card": true, "research_slot": true, "outsider": true,
			"consciousness": true,
		},
		"practices": [
			{"id": "research_1", "event": "research_cycle", "need": 1, "hint": "再推进一次科研。"},
			{"id": "copy_1", "event": "copy", "need": 1, "hint": "尝试一次意识复制（可能被拒）。"},
			{"id": "transfer_1", "event": "transfer", "need": 1, "hint": "尝试一次意识迁移（可能被拒）。"},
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
		return "延续结构已立住。身体的「1」可以消失；什么还算你，仍可再问。"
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
	return "练习 %d/%d · %s（%d/%d）" % [p_idx, p_total, hint, mini(have, need), need]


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
	# 科研只在桌面内完成，不跳科技树界面。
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
	# 当前练习只认「这一格」的命中次数，避免后期被全局累计逼磨。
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
		return "练习完成"
	var hint := str(practice.get("hint", "练习"))
	var need := int(practice.get("need", 1))
	var have := int(progress.get("practice_hits", 0))
	return "完成 · %s（%d/%d）" % [hint, mini(have, need), need]


## 只推进一格练习 / 一拍；供完成演出结束后调用。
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


## 调试/跳过：先把当前 beat 全部练习计数补满，再切到下一 beat。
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
	# 把当前拍练习一次性记满并推进。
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
	return "主线 %d/%d · %s" % [mini(beat_idx, total), total, _theme_name(theme)]


static func beat_title(beat_id: String) -> String:
	match beat_id:
		"body_survive":
			return "身体生存"
		"body_grow":
			return "稳住身体"
		"time_flow":
			return "时间压力"
		"give_kin":
			return "亲缘伸出"
		"mate_and_breed":
			return "亲缘投资"
		"raise_children":
			return "子代与意义"
		"fitness_research":
			return "改写规则"
		"inbreeding_pressure":
			return "封闭代价"
		"new_blood":
			return "新血与群体"
		"consciousness_net":
			return "意识边界"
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


## 跳到指定拍的标准开局进度：前序拍已完成，当前拍练习从 0 开始。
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
	# 跳到繁殖拍时，保证生长努力门槛已满足（否则生殖被挡）。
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
			return "身体"
		"growth":
			return "亲缘"
		"reproduction":
			return "谱系"
		"fitness":
			return "边界"
		"tech":
			return "意识"
	return theme


## 当前进度下，因「需要」已解锁的视角（含当前拍；战役胜利后视为全部需要视角已开）。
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
	return str(VIEW_NEED_REVEAL.get(mode, "视角「%s」因需要出现了。" % mode))


## 本拍相对上一拍新出现的需要视角（用于横幅提示）。
static func newly_needed_views(progress: Dictionary) -> Array[String]:
	var next := normalize_progress(progress)
	var beat_idx := clampi(int(next.get("beat_index", 0)), 0, BEAT_ORDER.size() - 1)
	var beat_id := BEAT_ORDER[beat_idx]
	var result: Array[String] = []
	for mode in VIEW_NEED_BY_BEAT.get(beat_id, []) as Array:
		result.append(str(mode))
	return result
