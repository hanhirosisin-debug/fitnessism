class_name FitnessGameRules
extends RefCounted

const DEFAULT_MAX_TURNS := 90
const DEFAULT_ACTION_POINTS := 5
const MAX_CARRIED_ACTION_POINTS := 2
const YEARS_PER_TURN := 5
const DEFAULT_ENERGY := 100.0
const CRISIS_LIMIT := 0.22
const MIN_PARENT_AGE_GAP := 16
const RESOURCE_CARRYING_INDIVIDUALS := 50
const RESOURCE_FULL_RECOVERY_INCOME := 100.0
const RESOURCE_SURVIVAL_INCOME := 14.0
const MAX_CAMPAIGN_STAGE := 7
const STRATEGY_MIN := 0.45
const STRATEGY_MAX := 1.65
const STRATEGY_KEYS := [
	"self_preservation",
	"kin_help",
	"reproduction",
	"outsider",
	"transfer",
	"copy",
	"risk_tolerance",
	"inbreeding_tolerance",
	"resource_frugality",
]


static func default_state() -> Dictionary:
	return {
		"turn": 1,
		"max_turns": DEFAULT_MAX_TURNS,
		"action_points": DEFAULT_ACTION_POINTS,
		"energy": DEFAULT_ENERGY,
		"intelligence_allocation": 25.0,
		"survival_allocation": 35.0,
		"reproduction_allocation": 40.0,
		"started": false,
		"ended": false,
		"game_over": false,
		"victory": false,
		"objective_stage": 0,
		"unlocked_stage": 0,
		"stage_entered_turn": 1,
		"growth_actions": 0,
		"viewed_fitness": false,
		"viewed_inbreeding": false,
		"campaign_from_opening": false,
		"npc_acted_turn": 0,
		"consciousness_origin_id": "",
		"transfer_count": 0,
		"copy_count": 0,
		"continuation_count": 0,
		"tested_help": false,
		"tested_outsider": false,
		"tested_reproduction": false,
		"tested_npc": false,
		"tested_transfer": false,
		"pending_help": false,
		"pending_outsider": false,
		"pending_reproduction": false,
		"pending_transfer": false,
		"log": ["Prep phase: select a protagonist, then click Start Game."],
	}


static func normalize_state(raw: Dictionary) -> Dictionary:
	var state := default_state()
	for key in state.keys():
		if raw.has(key):
			state[key] = raw[key]
	# Preserve opening-desk ledger fields (not in default_state, so they are not wiped).
	if raw.has("opening_desk_funds"):
		state["opening_desk_funds"] = raw["opening_desk_funds"]
	if raw.has("opening_chapter"):
		state["opening_chapter"] = raw["opening_chapter"]
	if raw.has("opening_funds_seeded"):
		state["opening_funds_seeded"] = raw["opening_funds_seeded"]
	if raw.has("curriculum"):
		state["curriculum"] = raw["curriculum"]
	# Opening-desk action result text (recruit/reproduce success or failure reasons); must survive normalize.
	if raw.has("desk_result"):
		state["desk_result"] = str(raw.get("desk_result", ""))
	if raw.has("last_recruited_id"):
		state["last_recruited_id"] = str(raw.get("last_recruited_id", ""))
	state["turn"] = maxi(1, int(state["turn"]))
	state["max_turns"] = maxi(1, int(state["max_turns"]))
	state["action_points"] = maxi(0, int(state["action_points"]))
	state["objective_stage"] = clampi(int(state["objective_stage"]), 0, MAX_CAMPAIGN_STAGE)
	if not raw.has("unlocked_stage"):
		state["unlocked_stage"] = mini(MAX_CAMPAIGN_STAGE, int(state["objective_stage"]))
	state["unlocked_stage"] = clampi(int(state["unlocked_stage"]), 0, MAX_CAMPAIGN_STAGE)
	state["stage_entered_turn"] = maxi(1, int(state.get("stage_entered_turn", state["turn"])))
	state["growth_actions"] = maxi(0, int(state.get("growth_actions", 0)))
	state["npc_acted_turn"] = maxi(0, int(state["npc_acted_turn"]))
	state["transfer_count"] = maxi(0, int(state["transfer_count"]))
	state["copy_count"] = maxi(0, int(state["copy_count"]))
	state["continuation_count"] = maxi(0, int(state["continuation_count"]))
	if not raw.has("continuation_count"):
		state["continuation_count"] = int(state["transfer_count"]) + int(state["copy_count"])
	state["energy"] = maxf(0.0, float(state["energy"]))
	state["intelligence_allocation"] = clampf(float(state["intelligence_allocation"]), 0.0, 100.0)
	state["survival_allocation"] = clampf(float(state["survival_allocation"]), 0.0, 100.0)
	state["reproduction_allocation"] = clampf(float(state["reproduction_allocation"]), 0.0, 100.0)
	if typeof(state["log"]) != TYPE_ARRAY:
		state["log"] = []
	return state


static func ensure_member_state(info: Dictionary, default_age: int = 20) -> Dictionary:
	var member := info.duplicate(true)
	member["age"] = maxi(0, int(member.get("age", default_age)))
	member["is_outsider"] = bool(member.get("is_outsider", false))
	if not member.has("population_origin"):
		member["population_origin"] = "introduced" if bool(member["is_outsider"]) else "initial"
	member["health"] = clampf(float(member.get("health", 1.0)), 0.0, 1.0)
	member["alive"] = bool(member.get("alive", true))
	member["fertility"] = clampf(float(member.get("fertility", 1.0)), 0.0, 1.0)
	member["energy"] = maxf(0.0, float(member.get("energy", 60.0)))
	member["born_turn"] = maxi(0, int(member.get("born_turn", 0)))
	member["own_inbreeding"] = clampf(float(member.get("own_inbreeding", 0.0)), 0.0, 1.0)
	if member.has("strategy_gene"):
		var normalized_gene := normalize_strategy_gene(member.get("strategy_gene", {}))
		if not bool(member.get("strategy_gene_initialized", false)) and _strategy_gene_is_default(normalized_gene):
			member["strategy_gene"] = random_strategy_gene()
		else:
			member["strategy_gene"] = normalized_gene
	else:
		member["strategy_gene"] = random_strategy_gene()
	member["strategy_gene_initialized"] = true
	var member_id := str(member.get("id", ""))
	if not member.has("native_consciousness_id") or str(member.get("native_consciousness_id", "")).is_empty():
		member["native_consciousness_id"] = member_id
	if not member.has("controller_faction_id") or str(member.get("controller_faction_id", "")).is_empty():
		member["controller_faction_id"] = str(member.get("native_consciousness_id", member_id))
	return member


static func default_strategy_gene() -> Dictionary:
	var gene := {}
	for key in STRATEGY_KEYS:
		gene[key] = 1.0
	return gene


static func normalize_strategy_gene(raw_value: Variant) -> Dictionary:
	var gene := default_strategy_gene()
	if typeof(raw_value) == TYPE_DICTIONARY:
		var raw := raw_value as Dictionary
		for key in STRATEGY_KEYS:
			gene[key] = clampf(float(raw.get(key, 1.0)), STRATEGY_MIN, STRATEGY_MAX)
	return gene


static func _strategy_gene_is_default(gene: Dictionary) -> bool:
	for key in STRATEGY_KEYS:
		if absf(float(gene.get(key, 1.0)) - 1.0) > 0.0001:
			return false
	return true


static func strategy_gene_distance(info_a: Dictionary, info_b: Dictionary) -> float:
	var gene_a := normalize_strategy_gene(info_a.get("strategy_gene", {}))
	var gene_b := normalize_strategy_gene(info_b.get("strategy_gene", {}))
	var sum_sq := 0.0
	for key in STRATEGY_KEYS:
		var diff := float(gene_a[key]) - float(gene_b[key])
		sum_sq += diff * diff
	return sqrt(sum_sq / float(maxi(1, STRATEGY_KEYS.size())))


static func strategy_relationship(info_a: Dictionary, info_b: Dictionary) -> float:
	var normalized_distance := strategy_gene_distance(info_a, info_b) / maxf(0.001, STRATEGY_MAX - STRATEGY_MIN)
	# Random founders all live near the viable strategy range, so a gentle curve
	# makes unrelated individuals look falsely close. Use a steep curve and remove
	# the random-background floor; inherited small differences still stay visible.
	var raw_similarity := exp(-18.0 * normalized_distance)
	return clampf((raw_similarity - 0.08) / 0.92, 0.0, 1.0)


static func random_strategy_gene() -> Dictionary:
	var gene := {}
	for key in STRATEGY_KEYS:
		gene[key] = _centered_random_value(0.65, 1.45)
	gene["self_preservation"] = _centered_random_value(0.75, 1.35)
	gene["reproduction"] = _centered_random_value(0.75, 1.45)
	gene["resource_frugality"] = _centered_random_value(0.75, 1.35)
	gene["inbreeding_tolerance"] = _centered_random_value(0.65, 1.30)
	return normalize_strategy_gene(gene)


static func inherit_strategy_gene(parent_a: Dictionary, parent_b: Dictionary) -> Dictionary:
	var gene_a := normalize_strategy_gene(parent_a.get("strategy_gene", {}))
	var gene_b := normalize_strategy_gene(parent_b.get("strategy_gene", {}))
	var child := {}
	for key in STRATEGY_KEYS:
		var parent_mean := (float(gene_a[key]) + float(gene_b[key])) * 0.5
		child[key] = clampf(parent_mean + randf_range(-0.08, 0.08), STRATEGY_MIN, STRATEGY_MAX)
	return child


static func random_independent_body_profile() -> Dictionary:
	return {
		"health": _centered_random_value(0.82, 1.0),
		"fertility": _centered_random_value(0.78, 1.0),
		"energy": _centered_random_value(50.0, 75.0),
		"strategy_gene": random_strategy_gene(),
	}


static func inherited_birth_body_profile(parent_a: Dictionary, parent_b: Dictionary, child_inbreeding: float) -> Dictionary:
	var parent_health := (clampf(float(parent_a.get("health", 1.0)), 0.0, 1.0) + clampf(float(parent_b.get("health", 1.0)), 0.0, 1.0)) * 0.5
	var parent_fertility := (clampf(float(parent_a.get("fertility", 1.0)), 0.0, 1.0) + clampf(float(parent_b.get("fertility", 1.0)), 0.0, 1.0)) * 0.5
	var base_health := 0.65 + parent_health * 0.35
	var base_fertility := 0.65 + parent_fertility * 0.35
	return {
		"health": clampf(base_health - child_inbreeding * 0.45 + randf_range(-0.04, 0.04), 0.55, 1.0),
		"fertility": clampf(base_fertility - child_inbreeding * 0.65 + randf_range(-0.05, 0.05), 0.45, 1.0),
		"energy": clampf(_centered_random_value(18.0, 28.0), 12.0, 35.0),
		"strategy_gene": inherit_strategy_gene(parent_a, parent_b),
	}


static func _centered_random_value(minimum: float, maximum: float) -> float:
	return (randf_range(minimum, maximum) + randf_range(minimum, maximum) + (minimum + maximum) * 0.5) / 3.0


static func random_founder_age() -> int:
	# Triangular distribution centered on young adulthood.
	return randi_range(16, 34) + randi_range(0, 14)


static func random_parent_age(child_age: int, parent_sex: String) -> int:
	var minimum_gap := MIN_PARENT_AGE_GAP
	var maximum_gap := 42 if parent_sex == "M" else 38
	var age_gap := randi_range(minimum_gap, maximum_gap)
	return maxi(child_age + minimum_gap, child_age + age_gap)


static func random_spouse_age(reference_age: int) -> int:
	var age_offset := randi_range(-8, 8) + randi_range(-4, 4)
	return clampi(reference_age + age_offset, 16, 52)


static func random_outsider_age(reference_age: int = -1) -> int:
	# Most immigrants arrive at reproductive age; a smaller tail represents older adults.
	if randf() < 0.82:
		var center := reference_age if reference_age >= 16 and reference_age <= 52 else 29
		return clampi(center + randi_range(-10, 10) + randi_range(-4, 4), 16, 48)
	return randi_range(49, 65)


static func allocation_yield(investment: float, maximum: float, half_saturation: float) -> float:
	var x := maxf(0.0, investment)
	return maximum * x / (half_saturation + x)


static func normalize_allocations(intelligence: float, survival: float, reproduction: float) -> Vector3:
	var values := Vector3(maxf(0.0, intelligence), maxf(0.0, survival), maxf(0.0, reproduction))
	var total := values.x + values.y + values.z
	if total <= 0.001:
		return Vector3(25.0, 35.0, 40.0)
	return values * (100.0 / total)


static func intelligence_bonus(allocation: float) -> float:
	return allocation_yield(allocation, 0.45, 35.0)


static func survival_bonus(allocation: float) -> float:
	return allocation_yield(allocation, 0.72, 28.0)


static func reproduction_bonus(allocation: float) -> float:
	return allocation_yield(allocation, 0.62, 32.0)


static func reproductive_age(info: Dictionary) -> bool:
	var age := int(info.get("age", 0))
	return bool(info.get("alive", true)) and age >= 16 and age <= 48


static func reproduction_probability(parent_a: Dictionary, parent_b: Dictionary, child_inbreeding: float, reproduction_allocation: float) -> float:
	if not reproductive_age(parent_a) or not reproductive_age(parent_b):
		return 0.0
	var health := minf(float(parent_a.get("health", 1.0)), float(parent_b.get("health", 1.0)))
	var fertility := minf(float(parent_a.get("fertility", 1.0)), float(parent_b.get("fertility", 1.0)))
	var allocation_factor := 0.28 + reproduction_bonus(reproduction_allocation)
	var inbreeding_factor := exp(-2.4 * maxf(0.0, child_inbreeding))
	return clampf(allocation_factor * health * fertility * inbreeding_factor, 0.02, 0.95)


static func baseline_yearly_mortality(age: int) -> float:
	var years := maxi(0, age)
	if years == 0:
		return 0.0055
	if years <= 4:
		return lerpf(0.00035, 0.00015, float(years - 1) / 3.0)
	if years <= 14:
		return 0.0001
	if years <= 24:
		return lerpf(0.00025, 0.00075, float(years - 15) / 9.0)
	if years <= 34:
		return lerpf(0.0008, 0.00135, float(years - 25) / 9.0)
	# Adult mortality follows a Gompertz-style curve: after adulthood the hazard
	# rises roughly exponentially instead of staying near-flat.
	return clampf(0.00045 + 0.00135 * pow(2.0, float(years - 35) / 7.8), 0.0, 0.98)


static func yearly_death_probability(info: Dictionary, inbreeding: float, survival_allocation: float) -> float:
	if not bool(info.get("alive", true)):
		return 1.0
	var age_mortality := baseline_yearly_mortality(int(info.get("age", 0)))
	var health := clampf(float(info.get("health", 1.0)), 0.0, 1.0)
	var health_multiplier := exp(2.8 * (1.0 - health))
	var inbreeding_multiplier := exp(2.5 * maxf(0.0, inbreeding))
	var protection_multiplier := 1.0 - survival_bonus(survival_allocation) * 0.65
	var adjusted_hazard := age_mortality * health_multiplier * inbreeding_multiplier * protection_multiplier
	return clampf(1.0 - exp(-adjusted_hazard), 0.00005, 0.98)


static func yearly_survival_probability(info: Dictionary, inbreeding: float, survival_allocation: float) -> float:
	if not bool(info.get("alive", true)):
		return 0.0
	return 1.0 - yearly_death_probability(info, inbreeding, survival_allocation)


static func average_inbreeding(individual_ids: Array[String], matrix: Dictionary, matrix_getter: Callable) -> float:
	if individual_ids.is_empty():
		return 0.0
	var total := 0.0
	for iid in individual_ids:
		total += maxf(0.0, float(matrix_getter.call(matrix, iid, iid)) - 1.0)
	return total / float(individual_ids.size())


static func crisis_probability(average_inbreeding_value: float) -> float:
	if average_inbreeding_value <= 0.03:
		return 0.0
	return clampf((average_inbreeding_value - 0.03) * 2.4, 0.0, 0.78)


static func outsider_energy_cost(turn: int) -> float:
	return 28.0 + float(maxi(0, turn - 1)) * 1.5


static func format_number(value: float) -> String:
	return ("%.3f" % value).rstrip("0").rstrip(".")
