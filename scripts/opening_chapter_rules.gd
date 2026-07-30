class_name OpeningChapterRules
extends RefCounted

## 开局身体段已并入 OpeningCampaignCurriculum。
## 保留本文件供旧存档/测试兼容；新开局以课程为准。

const HINTS := {
	1: "身体会消耗。先让它撑住。",
	2: "生长：争取更多时间。",
	3: "时间在走：只守这一具壳，不够久。",
}


static func default_state(baseline_fitness: float = 0.0) -> Dictionary:
	return {
		"act": 1,
		"survival_count": 0,
		"work_count": 0,
		"growth_count": 0,
		"body_done": false,
		"done": false,
		"baseline_fitness": baseline_fitness,
		"ending_fitness": baseline_fitness,
		"banner": "",
		"line": HINTS[1],
	}


static func act_name(_act: int) -> String:
	return ""


static func act_line(act: int) -> String:
	return str(HINTS.get(act, ""))


static func try_advance(state: Dictionary, _health: float, _funds: float) -> Dictionary:
	# 进度由 OpeningCampaignCurriculum 驱动；此处不再自动切幕。
	return state.duplicate(true)


static func _finish_body(state: Dictionary, collapsed: bool) -> Dictionary:
	state["act"] = 3
	state["body_done"] = true
	state["done"] = false
	state["banner"] = ""
	if collapsed:
		state["line"] = "身体快撑不住了。时间还是会走。"
	else:
		state["line"] = HINTS[3]
	return state


static func _set_act(state: Dictionary, act: int) -> Dictionary:
	state["act"] = act
	state["body_done"] = false
	state["done"] = false
	state["banner"] = ""
	state["line"] = HINTS.get(act, "")
	return state


static func ending_text(state: Dictionary, final_fitness: float, health: float, alive: bool) -> String:
	var baseline := float(state.get("baseline_fitness", 0.0))
	var delta := final_fitness - baseline
	var body_line := "身体还在喘。" if alive and health > 0.42 else "身体几乎撑不住了。"
	return "\n".join(PackedStringArray([
		body_line,
		"自身的「1」可以消失；适合度未必归零。",
		"适合度：%s → %s（%s）" % [_fmt(baseline), _fmt(final_fitness), _fmt(delta)],
		"",
		"【生存】倒计时会带走一年。",
	]))


static func _fmt(value: float) -> String:
	return ("%.3f" % value).rstrip("0").rstrip(".")
