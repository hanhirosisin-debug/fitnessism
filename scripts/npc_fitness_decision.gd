class_name NpcFitnessDecision
extends RefCounted

const HELP_ENERGY_COST := 12.0
const REPRODUCTION_ENERGY_COST := 22.0
const OUTSIDER_ENERGY_COST := 30.0
const TRANSFER_ENERGY_COST := 45.0


static func choose_action(
	actor_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable,
	reproduction_allocation: float,
	survival_allocation: float,
	turn: int,
	fitness_origin_id: String = ""
) -> Dictionary:
	if not members.has(actor_id):
		return {"type": "rest", "score": 0.0, "alternatives": []}
	var actor := members[actor_id] as Dictionary
	if not bool(actor.get("alive", true)):
		return {"type": "rest", "score": 0.0, "alternatives": []}

	var alternatives: Array[Dictionary] = []
	var genetic_id := fitness_origin_id if not fitness_origin_id.is_empty() and members.has(fitness_origin_id) else actor_id
	var actor_energy := float(actor.get("energy", 60.0))
	var actor_inbreeding := clampf(float(actor.get("own_inbreeding", 0.0)), 0.0, 1.0)
	var actor_death_risk := _five_year_death_risk(actor, actor_inbreeding, survival_allocation)
	var actor_reproductive_value := _reproductive_value(actor)
	var gene := FitnessGameRules.normalize_strategy_gene(actor.get("strategy_gene", {}))
	var resource_value := (0.010 + 0.010 * clampf((45.0 - actor_energy) / 45.0, 0.0, 1.0)) * float(gene["resource_frugality"])

	alternatives.append({
		"type": "rest",
		"score": 0.012 + resource_value * 0.8,
		"reason": "Conserve resources and wait for a better opportunity",
	})

	if actor_energy >= HELP_ENERGY_COST:
		var self_health_gain := minf(0.18, 1.0 - float(actor.get("health", 1.0)))
		var self_survival_gain := self_health_gain * (0.35 + actor_death_risk * 1.8)
		var self_urgency := clampf(actor_death_risk / 0.10, 0.0, 1.0)
		var self_score := self_survival_gain * (0.38 + actor_reproductive_value * 0.52 + self_urgency * 0.50) * float(gene["self_preservation"]) - HELP_ENERGY_COST * resource_value * 0.95
		if self_health_gain < 0.12 and actor_death_risk < 0.045:
			self_score -= 0.16
		alternatives.append({
			"type": "self_care",
			"score": self_score,
			"energy_cost": HELP_ENERGY_COST,
			"reason": "Five-year death risk %s%%; treatment preserves future reproduction" % FitnessGameRules.format_number(actor_death_risk * 100.0),
		})

		for target_key in members.keys():
			var target_id := str(target_key)
			if target_id == actor_id:
				continue
			var target := members[target_id] as Dictionary
			if not bool(target.get("alive", true)):
				continue
			var relationship := maxf(0.0, float(matrix_getter.call(relationship_matrix, genetic_id, target_id)))
			if relationship <= 0.0001:
				continue
			var missing_health := 1.0 - float(target.get("health", 1.0))
			if missing_health < 0.04:
				continue
			var target_risk := _five_year_death_risk(
				target,
				clampf(float(target.get("own_inbreeding", 0.0)), 0.0, 1.0),
				survival_allocation
			)
			var health_gain := minf(0.18, missing_health)
			var direct_gain := health_gain * (0.30 + target_risk * 1.7) * (0.7 + _reproductive_value(target))
			var score := relationship * direct_gain * float(gene["kin_help"]) - HELP_ENERGY_COST * resource_value * 1.08
			alternatives.append({
				"type": "help",
				"target_id": target_id,
				"score": score,
				"energy_cost": HELP_ENERGY_COST,
				"reason": "Target payoff scaled by kinship R=%s" % FitnessGameRules.format_number(relationship),
			})

	if actor_energy >= REPRODUCTION_ENERGY_COST and FitnessGameRules.reproductive_age(actor):
		for mate_key in members.keys():
			var mate_id := str(mate_key)
			if mate_id == actor_id:
				continue
			var mate := members[mate_id] as Dictionary
			if not FitnessGameRules.reproductive_age(mate):
				continue
			var actor_sex := str(actor.get("sex", "U"))
			var mate_sex := str(mate.get("sex", "U"))
			if actor_sex != "U" and mate_sex != "U" and actor_sex == mate_sex:
				continue
			var relationship := maxf(0.0, float(matrix_getter.call(relationship_matrix, actor_id, mate_id)))
			var child_inbreeding := relationship * 0.5
			var probability := FitnessGameRules.reproduction_probability(actor, mate, child_inbreeding, reproduction_allocation)
			var inbreeding_penalty := 1.55 / maxf(0.65, float(gene["inbreeding_tolerance"]))
			var expected_child_quality := exp(-inbreeding_penalty * child_inbreeding)
			var existing_minor_children := _minor_child_count(actor_id, members)
			var care_cost := float(existing_minor_children) * 0.035
			var age_urgency := clampf((float(actor.get("age", 20)) - 24.0) / 22.0, 0.0, 0.38)
			var expected_child_relationship := 0.5 * (
				maxf(0.0, float(matrix_getter.call(relationship_matrix, genetic_id, actor_id)))
				+ maxf(0.0, float(matrix_getter.call(relationship_matrix, genetic_id, mate_id)))
			)
			var reproductive_window := clampf((52.0 - float(actor.get("age", 20))) / 18.0, 0.15, 1.0)
			var score := probability * expected_child_relationship * expected_child_quality * (1.75 + actor_reproductive_value * 0.35) * float(gene["reproduction"])
			score += age_urgency * reproductive_window
			score -= REPRODUCTION_ENERGY_COST * resource_value * 0.48 + care_cost
			alternatives.append({
				"type": "reproduce",
				"target_id": mate_id,
				"score": score,
				"energy_cost": REPRODUCTION_ENERGY_COST,
				"probability": probability,
				"child_inbreeding": child_inbreeding,
				"reason": "Expected offspring payoff minus inbreeding, care, and resource costs",
			})

	if actor_energy >= OUTSIDER_ENERGY_COST:
		var mate_pool := _low_inbreeding_mate_count(actor_id, members, relationship_matrix, matrix_getter)
		var scarcity := clampf(1.0 - float(mate_pool) / 3.0, 0.0, 1.0)
		var outsider_score := scarcity * (0.46 + actor_reproductive_value * 0.30) * float(gene["outsider"])
		outsider_score -= OUTSIDER_ENERGY_COST * resource_value * 0.72 + float(turn - 1) * 0.004
		alternatives.append({
			"type": "recruit_outsider",
			"score": outsider_score,
			"energy_cost": OUTSIDER_ENERGY_COST,
			"reason": "Low-inbreeding mates scarce; bring in new genetic material",
		})

	if actor_energy >= TRANSFER_ENERGY_COST and (int(actor.get("age", 0)) >= 42 or actor_death_risk >= 0.045):
		var origin_inclusive_fitness := _inclusive_fitness(genetic_id, members, relationship_matrix, matrix_getter)
		for target_key in members.keys():
			var target_id := str(target_key)
			if target_id == actor_id:
				continue
			var target := members[target_id] as Dictionary
			if not bool(target.get("alive", true)):
				continue
			if int(target.get("age", 0)) >= int(actor.get("age", 0)) - 5:
				continue
			var direct := maxf(0.0, float(matrix_getter.call(relationship_matrix, genetic_id, target_id)))
			if direct <= 0.0001:
				continue
			var overlap := _relationship_vector_overlap(genetic_id, target_id, members, relationship_matrix, matrix_getter)
			var identity := direct * 0.70 + overlap * 0.30
			var recipient_gain := identity * origin_inclusive_fitness
			recipient_gain -= (1.0 - direct) * 0.40
			var identity_threshold := 0.25 / maxf(0.75, float(gene["risk_tolerance"]))
			var gain_threshold := 0.30 / maxf(0.75, float(gene["risk_tolerance"]))
			if identity < identity_threshold or recipient_gain < gain_threshold:
				continue
			var target_years := maxf(1.0, 82.0 - float(target.get("age", 20)))
			var age_pressure := clampf((float(actor.get("age", 0)) - 38.0) / 28.0, 0.0, 1.0)
			var continuation_gain := (actor_death_risk * 2.2 + age_pressure * 0.42) * target_years / 34.0
			var score := continuation_gain * identity * (0.85 + recipient_gain * 0.28) * float(gene["transfer"])
			score -= TRANSFER_ENERGY_COST * resource_value * 0.42 + 0.06
			alternatives.append({
				"type": "transfer",
				"target_id": target_id,
				"score": score,
				"energy_cost": TRANSFER_ENERGY_COST,
				"identity": identity,
				"recipient_gain": recipient_gain,
				"reason": "Aging consciousness trades shared genetic interest for continuation",
			})

	alternatives.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
	)
	var choice := alternatives[0].duplicate(true) if not alternatives.is_empty() else {
		"type": "rest",
		"score": 0.0,
		"reason": "No actionable option",
	}
	choice["alternatives"] = alternatives
	return choice


static func _five_year_death_risk(info: Dictionary, inbreeding: float, survival_allocation: float) -> float:
	var yearly := FitnessGameRules.yearly_death_probability(info, inbreeding, survival_allocation)
	return 1.0 - pow(1.0 - yearly, FitnessGameRules.YEARS_PER_TURN)


static func _reproductive_value(info: Dictionary) -> float:
	if not bool(info.get("alive", true)):
		return 0.0
	var age := int(info.get("age", 0))
	if age < 16:
		return clampf(float(age) / 16.0, 0.0, 1.0) * 0.55
	if age <= 35:
		return float(info.get("health", 1.0)) * float(info.get("fertility", 1.0))
	if age <= 48:
		return lerpf(1.0, 0.2, float(age - 35) / 13.0) * float(info.get("fertility", 1.0))
	return 0.08


static func _minor_child_count(actor_id: String, members: Dictionary) -> int:
	var count := 0
	for item in members.values():
		var child := item as Dictionary
		if not bool(child.get("alive", true)) or int(child.get("age", 0)) >= 16:
			continue
		if str(child.get("father", "")) == actor_id or str(child.get("mother", "")) == actor_id:
			count += 1
	return count


static func _low_inbreeding_mate_count(actor_id: String, members: Dictionary, matrix: Dictionary, getter: Callable) -> int:
	var actor := members[actor_id] as Dictionary
	var actor_sex := str(actor.get("sex", "U"))
	var count := 0
	for target_key in members.keys():
		var target_id := str(target_key)
		if target_id == actor_id:
			continue
		var target := members[target_id] as Dictionary
		if not FitnessGameRules.reproductive_age(target):
			continue
		var target_sex := str(target.get("sex", "U"))
		if actor_sex != "U" and target_sex != "U" and actor_sex == target_sex:
			continue
		if float(getter.call(matrix, actor_id, target_id)) * 0.5 < 0.10:
			count += 1
	return count


static func _inclusive_fitness(actor_id: String, members: Dictionary, matrix: Dictionary, getter: Callable) -> float:
	if actor_id.is_empty() or not members.has(actor_id):
		return 0.0
	var actor := members[actor_id] as Dictionary
	var total := 1.0 if bool(actor.get("alive", true)) else 0.0
	for target_key in members.keys():
		var target_id := str(target_key)
		if target_id == actor_id:
			continue
		if bool((members[target_id] as Dictionary).get("alive", true)):
			total += maxf(0.0, float(getter.call(matrix, actor_id, target_id)))
	return total


static func _relationship_vector_overlap(actor_id: String, target_id: String, members: Dictionary, matrix: Dictionary, getter: Callable) -> float:
	if matrix.is_empty():
		return maxf(0.0, float(getter.call(matrix, actor_id, target_id)))
	var actor_total := 0.0
	var target_total := 0.0
	var actor_values: Dictionary = {}
	var target_values: Dictionary = {}
	for other_key in members.keys():
		var other_id := str(other_key)
		if other_id == actor_id or other_id == target_id:
			continue
		if not bool((members[other_id] as Dictionary).get("alive", true)):
			continue
		var actor_value := maxf(0.0, float(getter.call(matrix, actor_id, other_id)))
		var target_value := maxf(0.0, float(getter.call(matrix, target_id, other_id)))
		actor_values[other_id] = actor_value
		target_values[other_id] = target_value
		actor_total += actor_value
		target_total += target_value
	if actor_total <= 0.0001 or target_total <= 0.0001:
		return maxf(0.0, float(getter.call(matrix, actor_id, target_id)))
	var overlap := 0.0
	for other_key in actor_values.keys():
		var other_id := str(other_key)
		overlap += minf(
			float(actor_values[other_id]) / actor_total,
			float(target_values.get(other_id, 0.0)) / target_total
		)
	return overlap


static func action_name(action_type: String) -> String:
	match action_type:
		"self_care":
			return "Self-preservation"
		"help":
			return "Care for kin"
		"reproduce":
			return "Attempt reproduction"
		"recruit_outsider":
			return "Accept outsider"
		"transfer":
			return "Consciousness transfer"
		"copy_consciousness":
			return "Consciousness copy"
		_:
			return "Rest"
