class_name ConsciousnessTransferRules
extends RefCounted

const ACTION_COST := 3
const ENERGY_COST := 45.0
const MIN_FITNESS := 1.5
const MIN_IDENTITY := 0.25
const MIN_RECIPIENT_GAIN := 0.30


static func evaluate(
	origin_id: String,
	current_body_id: String,
	target_id: String,
	members: Dictionary,
	relationship_matrix: Dictionary,
	matrix_getter: Callable,
	origin_fitness: float,
	action_points: int,
	energy: float
) -> Dictionary:
	var result := {
		"allowed": false,
		"direct_relationship": 0.0,
		"vector_overlap": 0.0,
		"identity": 0.0,
		"recipient_gain": 0.0,
		"reasons": [],
	}
	var reasons: Array[String] = []
	if origin_id.is_empty() or current_body_id.is_empty() or target_id.is_empty():
		reasons.append("Missing consciousness origin, current body, or recipient")
		result["reasons"] = reasons
		return result
	if not members.has(origin_id) or not members.has(current_body_id) or not members.has(target_id):
		reasons.append("Related individual does not exist")
		result["reasons"] = reasons
		return result
	if target_id == current_body_id:
		reasons.append("Cannot transfer to current body")
		result["reasons"] = reasons
		return result
	var current_body := members[current_body_id] as Dictionary
	var target := members[target_id] as Dictionary
	if not bool(current_body.get("alive", true)):
		reasons.append("Current body is dead")
	if not bool(target.get("alive", true)):
		reasons.append("Recipient is dead")

	var direct_relationship := maxf(
		0.0,
		float(matrix_getter.call(relationship_matrix, origin_id, target_id))
	)
	var origin_weights: Dictionary = {}
	var target_weights: Dictionary = {}
	var origin_total := 0.0
	var target_total := 0.0
	for member_key in members.keys():
		var other_id := str(member_key)
		if other_id == origin_id or other_id == current_body_id or other_id == target_id:
			continue
		var other := members[other_id] as Dictionary
		if not bool(other.get("alive", true)):
			continue
		var origin_relationship := maxf(
			0.0,
			float(matrix_getter.call(relationship_matrix, origin_id, other_id))
		)
		var target_relationship := maxf(
			0.0,
			float(matrix_getter.call(relationship_matrix, target_id, other_id))
		)
		origin_weights[other_id] = origin_relationship
		target_weights[other_id] = target_relationship
		origin_total += origin_relationship
		target_total += target_relationship
	var vector_overlap := direct_relationship
	if origin_total > 0.0001 and target_total > 0.0001:
		vector_overlap = 0.0
		for other_key in origin_weights.keys():
			var other_id := str(other_key)
			vector_overlap += minf(
				float(origin_weights[other_id]) / origin_total,
				float(target_weights.get(other_id, 0.0)) / target_total
			)
	var identity := clampf(direct_relationship * 0.70 + vector_overlap * 0.30, 0.0, 1.0)
	# The recipient values the transfer only when the incoming consciousness is
	# expected to continue enough of the recipient's own genetic interests.
	var recipient_gain := identity * origin_fitness - (1.0 - direct_relationship) * 0.40

	if direct_relationship <= 0.0001:
		reasons.append("Protagonist genes and recipient share no direct mix")
	if identity < MIN_IDENTITY:
		reasons.append("Global genetic-interest identity between parties too low")
	if origin_fitness < MIN_FITNESS:
		reasons.append("Protagonist fitness too low")
	if recipient_gain < MIN_RECIPIENT_GAIN:
		reasons.append("Recipient expected fitness gain too low; refused")
	if action_points < ACTION_COST:
		reasons.append("Not enough action points")
	if energy < ENERGY_COST:
		reasons.append("Not enough energy")

	result["direct_relationship"] = direct_relationship
	result["vector_overlap"] = vector_overlap
	result["identity"] = identity
	result["recipient_gain"] = recipient_gain
	result["reasons"] = reasons
	result["allowed"] = reasons.is_empty()
	return result
