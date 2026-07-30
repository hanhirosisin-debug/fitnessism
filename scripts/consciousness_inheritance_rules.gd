class_name ConsciousnessInheritanceRules
extends RefCounted

const ACTION_COST := 3
const ENERGY_COST := 38.0
const COMPENSATION_RATIO := 0.45
const TOP_TARGET_COUNT := 5
const COPY_CANDIDATE_COUNT := 10
const MIN_PROTECTION := 0.30
const MIN_DONOR_SCORE := 0.08
const MIN_RECIPIENT_SCORE := -0.02


static func evaluate_copy(
	donor_id: String,
	recipient_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable,
	available_action_points: int = 999,
	available_energy: float = 9999.0
) -> Dictionary:
	var result := {
		"allowed": false,
		"donor_id": donor_id,
		"recipient_id": recipient_id,
		"donor_score": -999.0,
		"recipient_score": -999.0,
		"recipient_gene_protection": 0.0,
		"identity": 0.0,
		"direct_relationship": 0.0,
		"vector_overlap": 0.0,
		"recipient_body_value": 0.0,
		"donor_future_value": 0.0,
		"compensation_pool": 0.0,
		"compensation_gain": 0.0,
		"top_targets": [],
		"reasons": [],
	}
	var reasons: Array[String] = []
	if donor_id.is_empty() or recipient_id.is_empty():
		reasons.append("Missing donor or recipient")
		result["reasons"] = reasons
		return result
	if donor_id == recipient_id:
		reasons.append("Donor cannot copy into self")
		result["reasons"] = reasons
		return result
	if not members.has(donor_id) or not members.has(recipient_id):
		reasons.append("Donor or recipient does not exist")
		result["reasons"] = reasons
		return result
	var donor := members[donor_id] as Dictionary
	var recipient := members[recipient_id] as Dictionary
	var donor_gene := FitnessGameRules.normalize_strategy_gene(donor.get("strategy_gene", {}))
	var recipient_gene := FitnessGameRules.normalize_strategy_gene(recipient.get("strategy_gene", {}))
	if not bool(donor.get("alive", true)):
		reasons.append("Donor is dead")
	if not bool(recipient.get("alive", true)):
		reasons.append("Recipient is dead")
	if str(recipient.get("controller_faction_id", recipient_id)) == str(donor.get("controller_faction_id", donor_id)):
		reasons.append("Recipient already controlled by the same consciousness faction")

	var direct_relationship := maxf(0.0, float(matrix_getter.call(relationship_matrix, donor_id, recipient_id)))
	var vector_overlap := relationship_vector_overlap(donor_id, recipient_id, members, relationship_matrix, matrix_getter)
	var identity := clampf(direct_relationship * 0.35 + vector_overlap * 0.65, 0.0, 1.0)
	var top_targets := donor_top_targets(donor_id, members, relationship_matrix, matrix_getter)
	var recipient_gene_protection := recipient_gene_share_in_targets(recipient_id, top_targets, relationship_matrix, matrix_getter)
	var recipient_body_value := body_value(recipient)
	var donor_future_value := body_value(donor)
	var compensation_pool := ENERGY_COST * COMPENSATION_RATIO
	var compensation_gain := family_compensation_gain(recipient_id, donor_id, members, relationship_matrix, matrix_getter, compensation_pool)

	var donor_score := (identity * recipient_body_value * 0.46 + recipient_gene_protection * recipient_body_value * 0.34) * float(donor_gene["copy"])
	donor_score -= ENERGY_COST * 0.010
	var autonomy_loss := recipient_body_value * 0.30 * float(recipient_gene["self_preservation"])
	var recipient_score := recipient_gene_protection * recipient_body_value * 0.72 + compensation_gain * float(recipient_gene["resource_frugality"]) - autonomy_loss

	var protection_threshold := MIN_PROTECTION * clampf(float(recipient_gene["risk_tolerance"]), 0.8, 1.25)
	if recipient_gene_protection < protection_threshold:
		reasons.append("Recipient gene-share protection rate too low")
	if donor_score < MIN_DONOR_SCORE:
		reasons.append("Donor copy payoff insufficient")
	if recipient_score < MIN_RECIPIENT_SCORE:
		reasons.append("Recipient/kin expected payoff too low; refused")
	if available_action_points < ACTION_COST:
		reasons.append("Not enough action points")
	if available_energy < ENERGY_COST:
		reasons.append("Not enough resources")

	result["direct_relationship"] = direct_relationship
	result["vector_overlap"] = vector_overlap
	result["identity"] = identity
	result["recipient_gene_protection"] = recipient_gene_protection
	result["recipient_body_value"] = recipient_body_value
	result["donor_future_value"] = donor_future_value
	result["compensation_pool"] = compensation_pool
	result["compensation_gain"] = compensation_gain
	result["donor_score"] = donor_score
	result["recipient_score"] = recipient_score
	result["top_targets"] = top_targets
	result["reasons"] = reasons
	result["allowed"] = reasons.is_empty()
	return result


static func best_copy_for_actor(
	actor_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable
) -> Dictionary:
	var best := {"allowed": false, "donor_score": -999.0, "recipient_score": -999.0, "score": -999.0}
	if not members.has(actor_id):
		return best
	var actor := members[actor_id] as Dictionary
	var action_points := 999
	var energy := float(actor.get("energy", 0.0))
	var candidates: Array[Dictionary] = []
	for key in members.keys():
		var candidate_id := str(key)
		if candidate_id == actor_id:
			continue
		var candidate := members[candidate_id] as Dictionary
		if not bool(candidate.get("alive", true)):
			continue
		if str(candidate.get("controller_faction_id", candidate_id)) == str(actor.get("controller_faction_id", actor_id)):
			continue
		var similarity := maxf(0.0, float(matrix_getter.call(relationship_matrix, actor_id, candidate_id)))
		candidates.append({
			"id": candidate_id,
			"score": similarity * 0.65 + body_value(candidate) * 0.35,
		})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
	)
	for item in candidates.slice(0, mini(COPY_CANDIDATE_COUNT, candidates.size())):
		var recipient_id := str((item as Dictionary).get("id", ""))
		var result := evaluate_copy(actor_id, recipient_id, members, relationship_matrix, matrix_getter, action_points, energy)
		var score := float(result.get("donor_score", -999.0)) + maxf(0.0, float(result.get("recipient_score", -999.0))) * 0.35
		result["score"] = score
		if bool(result.get("allowed", false)) and score > float(best.get("score", -999.0)):
			best = result
	return best


static func donor_top_targets(
	donor_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable
) -> Array:
	var targets: Array[Dictionary] = []
	for key in members.keys():
		var target_id := str(key)
		if target_id == donor_id:
			continue
		var target := members[target_id] as Dictionary
		if not bool(target.get("alive", true)):
			continue
		var relationship := maxf(0.0, float(matrix_getter.call(relationship_matrix, donor_id, target_id)))
		if relationship <= 0.0001:
			continue
		var value := relationship * body_value(target)
		if value <= 0.0001:
			continue
		targets.append({
			"id": target_id,
			"relationship": relationship,
			"body_value": body_value(target),
			"value": value,
		})
	targets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("value", 0.0)) > float(b.get("value", 0.0))
	)
	return targets.slice(0, mini(TOP_TARGET_COUNT, targets.size()))


static func recipient_gene_share_in_targets(
	recipient_id: String,
	targets: Array,
	relationship_matrix: Dictionary,
	matrix_getter: Callable
) -> float:
	var total := 0.0
	var protected := 0.0
	for item in targets:
		var target := item as Dictionary
		var target_id := str(target.get("id", ""))
		var value := float(target.get("value", 0.0))
		total += value
		protected += value * maxf(0.0, float(matrix_getter.call(relationship_matrix, recipient_id, target_id)))
	if total <= 0.0001:
		return 0.0
	return clampf(protected / total, 0.0, 1.0)


static func family_compensation_gain(
	recipient_id: String,
	donor_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable,
	compensation_pool: float
) -> float:
	var denominator := 0.0
	var weighted_gain := 0.0
	for key in members.keys():
		var relative_id := str(key)
		if relative_id == recipient_id or relative_id == donor_id:
			continue
		var relative := members[relative_id] as Dictionary
		if not bool(relative.get("alive", true)):
			continue
		var recipient_r := maxf(0.0, float(matrix_getter.call(relationship_matrix, recipient_id, relative_id)))
		if recipient_r <= 0.0001:
			continue
		var donor_r := maxf(0.0, float(matrix_getter.call(relationship_matrix, donor_id, relative_id)))
		denominator += recipient_r
		weighted_gain += recipient_r * (0.35 + donor_r)
	if denominator <= 0.0001:
		return 0.0
	return compensation_pool * weighted_gain / denominator * 0.012


static func relationship_vector_overlap(
	actor_id: String,
	target_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable
) -> float:
	if relationship_matrix.is_empty():
		return maxf(0.0, float(matrix_getter.call(relationship_matrix, actor_id, target_id)))
	var actor_total := 0.0
	var target_total := 0.0
	var actor_values: Dictionary = {}
	var target_values: Dictionary = {}
	for key in members.keys():
		var other_id := str(key)
		if other_id == actor_id or other_id == target_id:
			continue
		var other := members[other_id] as Dictionary
		if not bool(other.get("alive", true)):
			continue
		var actor_value := maxf(0.0, float(matrix_getter.call(relationship_matrix, actor_id, other_id))) * body_value(other)
		var target_value := maxf(0.0, float(matrix_getter.call(relationship_matrix, target_id, other_id))) * body_value(other)
		actor_values[other_id] = actor_value
		target_values[other_id] = target_value
		actor_total += actor_value
		target_total += target_value
	if actor_total <= 0.0001 or target_total <= 0.0001:
		return maxf(0.0, float(matrix_getter.call(relationship_matrix, actor_id, target_id)))
	var overlap := 0.0
	for key in actor_values.keys():
		var other_id := str(key)
		overlap += minf(float(actor_values[other_id]) / actor_total, float(target_values.get(other_id, 0.0)) / target_total)
	return clampf(overlap, 0.0, 1.0)


static func body_value(info: Dictionary) -> float:
	if not bool(info.get("alive", true)):
		return 0.0
	var age := float(info.get("age", 0))
	var health := clampf(float(info.get("health", 1.0)), 0.0, 1.0)
	var fertility := clampf(float(info.get("fertility", 1.0)), 0.0, 1.0)
	var energy := maxf(0.0, float(info.get("energy", 0.0)))
	var future_years := clampf(82.0 - age, 2.0, 82.0) / 82.0
	var reproductive_window := 0.0
	if age >= 16.0 and age <= 48.0:
		reproductive_window = 1.0 - abs(age - 28.0) / 28.0
	reproductive_window = clampf(reproductive_window, 0.0, 1.0)
	return 0.35 + future_years * 0.75 + health * 0.65 + fertility * reproductive_window * 0.85 + clampf(energy / 100.0, 0.0, 2.0) * 0.25
