class_name OpeningChapterRules
extends RefCounted

## Opening body segment is now part of OpeningCampaignCurriculum.
## This file remains for old saves/tests compatibility; new openings follow the curriculum.

const HINTS := {
	1: "The body burns resources. Keep it steady first.",
	2: "Growth: buy more time.",
	3: "Time is moving: guarding this shell alone will not last long enough.",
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
	# Progress is driven by OpeningCampaignCurriculum; no automatic act switching here.
	return state.duplicate(true)


static func _finish_body(state: Dictionary, collapsed: bool) -> Dictionary:
	state["act"] = 3
	state["body_done"] = true
	state["done"] = false
	state["banner"] = ""
	if collapsed:
		state["line"] = "The body is barely holding on. Time still moves."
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
	var body_line := "The body is still breathing." if alive and health > 0.42 else "The body is barely holding on."
	return "\n".join(PackedStringArray([
		body_line,
		"The self's \"1\" can vanish; fitness need not drop to zero.",
		"Fitness: %s → %s (%s)" % [_fmt(baseline), _fmt(final_fitness), _fmt(delta)],
		"",
		"The [Survival] countdown takes away a year.",
	]))


static func _fmt(value: float) -> String:
	return ("%.3f" % value).rstrip("0").rstrip(".")
