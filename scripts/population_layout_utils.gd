class_name PopulationLayoutUtils
extends RefCounted

const POPULATION_NODE_SIZE := Vector2(260.0, 150.0)

static func species_default_position(stage: int, order: int) -> Vector2:
	return Vector2(260.0 + float(order - 1) * 360.0, 120.0 + float(maxi(1, stage) - 1) * 300.0)

static func species_format_branch_length(value: float) -> String:
	var txt := "%.2f" % value
	while txt.find(".") >= 0 and txt.ends_with("0"):
		txt = txt.left(txt.length() - 1)
	if txt.ends_with("."):
		txt = txt.left(txt.length() - 1)
	return txt

static func population_node_rect_xy(x: float, y: float, expand: float = 0.0) -> Rect2:
	var r := Rect2(Vector2(x, y), POPULATION_NODE_SIZE)
	if expand <= 0.0:
		return r
	return Rect2(r.position - Vector2(expand, expand), r.size + Vector2(expand * 2.0, expand * 2.0))

static func population_rect_from_member(info: Dictionary, expand: float = 0.0) -> Rect2:
	return population_node_rect_xy(float(info.get("x", 220.0)), float(info.get("y", 90.0)), expand)

static func population_rect_from_member_xy(x: float, y: float, margin: float = 0.0) -> Rect2:
	return Rect2(Vector2(x - margin, y - margin), POPULATION_NODE_SIZE + Vector2(margin * 2.0, margin * 2.0))

static func population_segment_hits_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	var ra := rect.position
	var rb := rect.position + Vector2(rect.size.x, 0.0)
	var rc := rect.position + rect.size
	var rd := rect.position + Vector2(0.0, rect.size.y)
	if Geometry2D.segment_intersects_segment(a, b, ra, rb) != null:
		return true
	if Geometry2D.segment_intersects_segment(a, b, rb, rc) != null:
		return true
	if Geometry2D.segment_intersects_segment(a, b, rc, rd) != null:
		return true
	if Geometry2D.segment_intersects_segment(a, b, rd, ra) != null:
		return true
	return rect.has_point(a) or rect.has_point(b)

static func population_distance_to_segment(point: Vector2, a: Vector2, b: Vector2) -> float:
	var closest := Geometry2D.get_closest_point_to_segment(point, a, b)
	return point.distance_to(closest)

static func population_generation_row_y(generation: int) -> float:
	return 110.0 + float(maxi(1, generation) - 1) * 400.0

static func population_member_code(generation: int, order: int, roman_labeler: Callable) -> String:
	return str(roman_labeler.call(maxi(1, generation))) + "-" + str(maxi(1, order))

static func population_is_legacy_generated_name(name_text: String) -> bool:
	if name_text.is_empty():
		return false
	if name_text == "New Individual" or name_text == "Player Individual" or name_text == "Child A" or name_text == "Father A" or name_text == "Mother B":
		return true
	if name_text.ends_with("-Father") or name_text.ends_with("-Mother"):
		return true
	return false

static func population_is_generated_code_name(name_text: String) -> bool:
	var t := name_text.strip_edges()
	if t.is_empty():
		return false
	var parts := t.split("-")
	if parts.size() != 2:
		return false
	var roman := str(parts[0]).strip_edges()
	var no_text := str(parts[1]).strip_edges()
	if not no_text.is_valid_int():
		return false
	if roman.is_empty():
		return false
	for character in roman:
		if not "IVXLCDM".contains(character):
			return false
	return true

static func population_default_name(generation: int, order: int, roman_labeler: Callable) -> String:
	return population_member_code(generation, order, roman_labeler)
