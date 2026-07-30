class_name ResearchTreeEditor
extends Control

signal technology_selected(technology_id: String)

const ResearchUnlockRegistry = preload("res://scripts/research_unlock_registry.gd")
const CARD_SIZE: Vector2 = Vector2(150.0, 230.0)
const CARD_HALF: Vector2 = CARD_SIZE * 0.5
const EDGE_HIT_PAD: float = 42.0
const VIEW_BADGE_SIZE: float = 54.0
const LANES: Array[String] = ["Reproduction", "Growth", "Consciousness"]
const LANE_Y: Dictionary = {
	"Reproduction": 350.0,
	"Growth": 910.0,
	"Consciousness": 1470.0,
}
const LANE_COLOR: Dictionary = {
	"Reproduction": Color(0.95, 0.55, 0.74, 1.0),
	"Growth": Color(0.48, 0.88, 0.58, 1.0),
	"Consciousness": Color(0.62, 0.72, 1.0, 1.0),
}
const VIEW_BINDINGS: Dictionary = {
	# Badges must map 1:1 to ResearchUnlockRegistry.VIEW_UNLOCKS
	"tech_body_maintenance": ["Health"],
	"tech_developmental_shaping": ["Fertility"],
	"tech_resource_internalization": ["Resources"],
	"tech_bloodline_mapping": ["Kinship", "Inbreeding"],
	"tech_pairing_calculation": ["Sel. Kinship"],
	"tech_genetic_diffusion": ["Fitness"],
	"tech_genetic_direction_control": ["Strategy"],
	"tech_self_inscription": ["My Mind"],
	"tech_consciousness_negotiation": ["Mind Factions"],
}

## Left = early, right = late: Early / Mid / Late columns so tiers don't blur together.
const ERA_EARLY_X := 120.0
const ERA_MID_X := 820.0
const ERA_LATE_X := 1520.0
const ERA_LABELS: Array[Dictionary] = [
	{"title": "Early", "x": 80.0},
	{"title": "Mid", "x": 780.0},
	{"title": "Late", "x": 1480.0},
]

var nodes: Array[Dictionary] = []
var edges: Array[Dictionary] = []
var next_node_index: int = 1
var show_all_nodes := false
var visible_node_ids: Dictionary = {}

var dragging_node_id: String = ""
var drag_offset: Vector2 = Vector2.ZERO
var linking_from_id: String = ""
var link_mouse_pos: Vector2 = Vector2.ZERO
var hovered_node_id: String = ""
var undo_stack: Array[Dictionary] = []
var drag_start_rect: Rect2 = Rect2()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(2600.0, 1900.0)
	_build_default_technology_tree()
	_set_all_nodes_visible()


func set_show_all_nodes(enabled: bool) -> void:
	show_all_nodes = enabled
	queue_redraw()


func set_visible_node_ids(node_ids: Array[String]) -> void:
	visible_node_ids.clear()
	for node_id in node_ids:
		visible_node_ids[node_id] = true
	queue_redraw()


func _set_all_nodes_visible() -> void:
	visible_node_ids.clear()
	for node: Dictionary in nodes:
		visible_node_ids[String(node.get("id", ""))] = true


func _node_is_visible(node_id: String) -> bool:
	return show_all_nodes or visible_node_ids.has(node_id)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		if key.pressed and not key.echo and key.ctrl_pressed and key.keycode == KEY_Z:
			_undo_last_action()
			accept_event()
			return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_begin_right_action(mb.position)
				accept_event()
			else:
				_finish_link(mb.position)
				accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_begin_node_drag(mb.position)
				accept_event()
			else:
				_finish_node_drag()
				dragging_node_id = ""
				accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var new_hovered_id := _node_at(mm.position)
		if new_hovered_id != hovered_node_id:
			hovered_node_id = new_hovered_id
			if hovered_node_id != "":
				technology_selected.emit(hovered_node_id)
			queue_redraw()
		if linking_from_id != "":
			link_mouse_pos = mm.position
			queue_redraw()
			accept_event()
		elif dragging_node_id != "":
			_move_node(dragging_node_id, mm.position - drag_offset)
			queue_redraw()
			accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		if key.pressed and not key.echo and key.ctrl_pressed and key.keycode == KEY_Z:
			_undo_last_action()
			get_viewport().set_input_as_handled()


func _begin_right_action(pos: Vector2) -> void:
	var node_id: String = _node_at(pos)
	if node_id == "":
		_create_node(pos)
		return
	linking_from_id = node_id
	link_mouse_pos = pos
	queue_redraw()


func _begin_node_drag(pos: Vector2) -> void:
	var node_id: String = _node_at(pos)
	if node_id == "":
		return
	technology_selected.emit(node_id)
	var rect: Rect2 = _node_rect(node_id)
	dragging_node_id = node_id
	drag_offset = pos - rect.position
	drag_start_rect = rect


func _finish_link(pos: Vector2) -> void:
	if linking_from_id == "":
		return
	var target_id: String = _left_edge_node_at(pos)
	if target_id != "" and target_id != linking_from_id:
		_add_edge(linking_from_id, target_id)
	linking_from_id = ""
	queue_redraw()


func _create_node(center_pos: Vector2) -> void:
	var rect: Rect2 = Rect2(center_pos - CARD_HALF, CARD_SIZE)
	var node: Dictionary = {
		"id": "tech_%d" % next_node_index,
		"name": "Tech %d" % next_node_index,
		"lane": "Custom",
		"rect": rect,
	}
	next_node_index += 1
	nodes.append(node)
	_push_undo({"type": "create_node", "node_id": String(node["id"])})
	queue_redraw()


func _add_edge(from_id: String, to_id: String) -> void:
	for edge: Dictionary in edges:
		if String(edge.get("from", "")) == from_id and String(edge.get("to", "")) == to_id:
			return
	edges.append({"from": from_id, "to": to_id})
	_push_undo({"type": "create_edge", "from": from_id, "to": to_id})


func _finish_node_drag() -> void:
	if dragging_node_id == "":
		return
	var current_rect: Rect2 = _node_rect(dragging_node_id)
	if current_rect.position.distance_to(drag_start_rect.position) < 0.5:
		return
	_push_undo({
		"type": "move_node",
		"node_id": dragging_node_id,
		"from_rect": drag_start_rect,
		"to_rect": current_rect,
	})


func _push_undo(action: Dictionary) -> void:
	undo_stack.append(action.duplicate(true))
	if undo_stack.size() > 80:
		undo_stack.pop_front()


func _undo_last_action() -> void:
	if undo_stack.is_empty():
		return
	var action: Dictionary = undo_stack.pop_back() as Dictionary
	match String(action.get("type", "")):
		"create_node":
			_remove_node(String(action.get("node_id", "")))
		"create_edge":
			_remove_edge(String(action.get("from", "")), String(action.get("to", "")))
		"move_node":
			_set_node_rect(String(action.get("node_id", "")), action.get("from_rect", Rect2()) as Rect2)
	queue_redraw()


func _remove_node(node_id: String) -> void:
	for i in range(nodes.size() - 1, -1, -1):
		if String(nodes[i].get("id", "")) == node_id:
			nodes.remove_at(i)
	for i in range(edges.size() - 1, -1, -1):
		if String(edges[i].get("from", "")) == node_id or String(edges[i].get("to", "")) == node_id:
			edges.remove_at(i)


func _remove_edge(from_id: String, to_id: String) -> void:
	for i in range(edges.size() - 1, -1, -1):
		if String(edges[i].get("from", "")) == from_id and String(edges[i].get("to", "")) == to_id:
			edges.remove_at(i)
			return


func _set_node_rect(node_id: String, rect: Rect2) -> void:
	for i in range(nodes.size()):
		if String(nodes[i].get("id", "")) == node_id:
			nodes[i]["rect"] = rect
			return


func _move_node(node_id: String, top_left: Vector2) -> void:
	for i in range(nodes.size()):
		if String(nodes[i].get("id", "")) == node_id:
			var rect: Rect2 = nodes[i].get("rect", Rect2()) as Rect2
			rect.position = top_left
			nodes[i]["rect"] = rect
			return


func _node_at(pos: Vector2) -> String:
	for i in range(nodes.size() - 1, -1, -1):
		if not _node_is_visible(String(nodes[i].get("id", ""))):
			continue
		var rect: Rect2 = nodes[i].get("rect", Rect2()) as Rect2
		if rect.has_point(pos):
			return String(nodes[i].get("id", ""))
	return ""


func _left_edge_node_at(pos: Vector2) -> String:
	for i in range(nodes.size() - 1, -1, -1):
		if not _node_is_visible(String(nodes[i].get("id", ""))):
			continue
		var rect: Rect2 = nodes[i].get("rect", Rect2()) as Rect2
		var hit: Rect2 = Rect2(
			Vector2(rect.position.x - EDGE_HIT_PAD, rect.position.y),
			Vector2(EDGE_HIT_PAD * 2.0, rect.size.y)
		)
		if hit.has_point(pos):
			return String(nodes[i].get("id", ""))
	return ""


func _node_rect(node_id: String) -> Rect2:
	for node: Dictionary in nodes:
		if String(node.get("id", "")) == node_id:
			return node.get("rect", Rect2()) as Rect2
	return Rect2()


func _draw() -> void:
	_draw_grid()
	_draw_edges()
	_draw_link_preview()
	_draw_nodes()


func _draw_grid() -> void:
	var grid_col: Color = Color(0.16, 0.19, 0.26, 0.30)
	var step: float = 64.0
	var x: float = 0.0
	while x <= size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), grid_col, 1.0)
		x += step
	var y: float = 0.0
	while y <= size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), grid_col, 1.0)
		y += step
	_draw_lanes()


func _draw_lanes() -> void:
	var font: Font = get_theme_default_font()
	for lane: String in LANES:
		var y: float = float(LANE_Y.get(lane, 0.0))
		var color: Color = LANE_COLOR.get(lane, Color(0.72, 0.82, 1.0, 1.0)) as Color
		draw_string(font, Vector2(34.0, y - 26.0), lane, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 28, color)
	# Early / mid / late vertical zones; arrows still run left → right.
	for era: Dictionary in ERA_LABELS:
		var x := float(era.get("x", 0.0))
		var title := str(era.get("title", ""))
		draw_line(Vector2(x - 40.0, 40.0), Vector2(x - 40.0, size.y - 40.0), Color(0.35, 0.42, 0.55, 0.35), 2.0)
		draw_string(font, Vector2(x, 70.0), title, HORIZONTAL_ALIGNMENT_LEFT, 160.0, 32, Color(0.78, 0.84, 0.94, 0.85))


func _draw_edges() -> void:
	for edge: Dictionary in edges:
		var from_id: String = String(edge.get("from", ""))
		var to_id: String = String(edge.get("to", ""))
		if not _node_is_visible(from_id) or not _node_is_visible(to_id):
			continue
		var start: Vector2 = _edge_port(from_id, to_id, true)
		var end: Vector2 = _edge_port(to_id, from_id, false)
		_draw_arrow(start, end, Color(0.72, 0.82, 1.0, 0.92), 3.0)


func _draw_link_preview() -> void:
	if linking_from_id == "":
		return
	var start_rect: Rect2 = _node_rect(linking_from_id)
	if start_rect.size == Vector2.ZERO:
		return
	var start: Vector2 = Vector2(start_rect.end.x, clampf(link_mouse_pos.y, start_rect.position.y + 24.0, start_rect.end.y - 24.0))
	_draw_arrow(start, link_mouse_pos, Color(1.0, 0.88, 0.35, 0.90), 3.0)


func _draw_nodes() -> void:
	var font: Font = get_theme_default_font()
	for node: Dictionary in nodes:
		var node_id: String = String(node.get("id", ""))
		if not _node_is_visible(node_id):
			continue
		var rect: Rect2 = node.get("rect", Rect2()) as Rect2
		var is_hovered: bool = node_id == hovered_node_id
		var fill: Color = Color(0.10, 0.12, 0.18, 0.98)
		var lane: String = String(node.get("lane", ""))
		var border: Color = LANE_COLOR.get(lane, Color(0.58, 0.70, 0.95, 0.96)) as Color
		if is_hovered or node_id == linking_from_id:
			border = Color(1.0, 0.84, 0.25, 1.0)
		_draw_view_badges(node_id, rect)
		_draw_capsule_card(rect, fill, border, 4.0)
		_draw_capsule_seam(rect, Color(0.80, 0.86, 1.0, 0.80), 3.0)
		var effect_text := ResearchUnlockRegistry.effect_description(node_id)
		var cost_text := "Resources %s" % _format_cost(ResearchUnlockRegistry.research_cost(node_id))
		if not effect_text.is_empty():
			draw_multiline_string(font, rect.position + Vector2(10.0, 58.0), effect_text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 20.0, 15, 2, Color(0.74, 0.84, 0.98, 0.94))
		draw_string(font, rect.position + Vector2(8.0, 122.0), cost_text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 16.0, 18, Color(1.0, 0.86, 0.46, 0.96))
		var title_rect: Rect2 = Rect2(rect.position + Vector2(10.0, 154.0), Vector2(rect.size.x - 20.0, 56.0))
		draw_multiline_string(font, title_rect.position + Vector2(0.0, 30.0), String(node.get("name", "")), HORIZONTAL_ALIGNMENT_CENTER, title_rect.size.x, 26, 2, Color(0.94, 0.96, 1.0))
		var right_count: int = _outgoing_count(node_id)
		var left_count: int = _incoming_count(node_id)
		for i in range(maxi(1, right_count)):
			var p: Vector2 = _side_port(rect, i, maxi(1, right_count), true)
			draw_circle(p, 6.5, Color(0.95, 0.96, 1.0, 0.95))
		for i in range(maxi(1, left_count)):
			var p: Vector2 = _side_port(rect, i, maxi(1, left_count), false)
			draw_circle(p, 6.5, Color(0.95, 0.96, 1.0, 0.95))


func _format_cost(value: float) -> String:
	if absf(value - roundf(value)) < 0.01:
		return "%d" % roundi(value)
	return "%.1f" % value


func _draw_view_badges(node_id: String, rect: Rect2) -> void:
	var labels: Array = VIEW_BINDINGS.get(node_id, []) as Array
	if labels.is_empty():
		return
	var count: int = labels.size()
	var gap: float = 8.0
	var total_width: float = VIEW_BADGE_SIZE * float(count) + gap * float(maxi(0, count - 1))
	var start_x: float = rect.get_center().x - total_width * 0.5
	var top_y: float = rect.position.y - VIEW_BADGE_SIZE - 12.0
	var font: Font = get_theme_default_font()
	for i in range(count):
		var label: String = String(labels[i])
		var center: Vector2 = Vector2(
			start_x + VIEW_BADGE_SIZE * 0.5 + float(i) * (VIEW_BADGE_SIZE + gap),
			top_y + VIEW_BADGE_SIZE * 0.5
		)
		_draw_view_badge(center, VIEW_BADGE_SIZE * 0.5, label, font)


func _draw_view_badge(center: Vector2, radius: float, label: String, font: Font) -> void:
	var edge: Color = Color(0.95, 0.95, 1.0, 1.0)
	var mark: Color = Color(1.0, 0.38, 0.34, 1.0)
	var fill: Color = Color(0.07, 0.08, 0.13, 0.96)
	draw_circle(center, radius, fill)
	draw_arc(center, radius, 0.0, TAU, 48, edge, 3.0, true)
	draw_line(center + Vector2(-radius, 0.0), center + Vector2(-radius * 0.58, 0.0), mark, 3.0, true)
	draw_line(center + Vector2(radius * 0.58, 0.0), center + Vector2(radius, 0.0), mark, 3.0, true)
	draw_line(center + Vector2(0.0, -radius), center + Vector2(0.0, -radius * 0.58), mark, 3.0, true)
	draw_line(center + Vector2(0.0, radius * 0.58), center + Vector2(0.0, radius), mark, 3.0, true)
	var text_rect: Rect2 = Rect2(center - Vector2(radius, 11.0), Vector2(radius * 2.0, 24.0))
	draw_string(font, text_rect.position + Vector2(0.0, 18.0), label, HORIZONTAL_ALIGNMENT_CENTER, text_rect.size.x, 18, Color(1.0, 0.72, 0.30, 1.0))


func _draw_capsule_card(rect: Rect2, fill: Color, border: Color, width: float) -> void:
	var radius: float = rect.size.x * 0.5
	var top_center: Vector2 = rect.position + Vector2(radius, radius)
	var bottom_center: Vector2 = Vector2(rect.position.x + radius, rect.end.y - radius)
	var body: Rect2 = Rect2(rect.position + Vector2(0.0, radius), Vector2(rect.size.x, maxf(0.0, rect.size.y - radius * 2.0)))
	draw_rect(body, fill, true)
	draw_circle(top_center, radius, fill)
	draw_circle(bottom_center, radius, fill)
	draw_arc(top_center, radius, PI, TAU, 32, border, width, true)
	draw_arc(bottom_center, radius, 0.0, PI, 32, border, width, true)
	draw_line(rect.position + Vector2(0.0, radius), Vector2(rect.position.x, rect.end.y - radius), border, width, true)
	draw_line(rect.position + Vector2(rect.size.x, radius), Vector2(rect.end.x, rect.end.y - radius), border, width, true)


func _draw_capsule_seam(rect: Rect2, color: Color, width: float) -> void:
	var left: Vector2 = Vector2(rect.position.x + 12.0, rect.position.y + rect.size.y * 0.52)
	var right: Vector2 = Vector2(rect.end.x - 12.0, rect.position.y + rect.size.y * 0.52)
	var center_y: float = rect.position.y + rect.size.y * 0.62
	var points: PackedVector2Array = PackedVector2Array()
	for i in range(28):
		var t: float = float(i) / 27.0
		var x: float = lerpf(left.x, right.x, t)
		var y: float = lerpf(left.y, right.y, t) + sin(t * PI) * (center_y - left.y)
		points.append(Vector2(x, y))
	for i in range(points.size() - 1):
		draw_line(points[i], points[i + 1], color, width, true)


func _draw_arrow(start: Vector2, end: Vector2, col: Color, width: float) -> void:
	draw_line(start, end, col, width, true)
	var dir: Vector2 = (end - start).normalized()
	if dir.length() < 0.01:
		dir = Vector2.RIGHT
	var normal: Vector2 = Vector2(-dir.y, dir.x)
	var arrow_len: float = 15.0
	var arrow_w: float = 8.0
	draw_colored_polygon(PackedVector2Array([
		end,
		end - dir * arrow_len + normal * arrow_w,
		end - dir * arrow_len - normal * arrow_w,
	]), col)


func _edge_port(node_id: String, other_id: String, outgoing: bool) -> Vector2:
	var rect: Rect2 = _node_rect(node_id)
	var related: Array[Dictionary] = _related_edges(node_id, outgoing)
	# Sort by the y-center of the other endpoint so ports are assigned top-to-top
	# and bottom-to-bottom, which prevents crossing lines.
	var other_key: String = "to" if outgoing else "from"
	related.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_rect: Rect2 = _node_rect(String(a.get(other_key, "")))
		var b_rect: Rect2 = _node_rect(String(b.get(other_key, "")))
		return a_rect.get_center().y < b_rect.get_center().y
	)
	var index: int = 0
	for i in range(related.size()):
		var edge: Dictionary = related[i] as Dictionary
		if String(edge.get(other_key, "")) == other_id:
			index = i
			break
	return _side_port(rect, index, maxi(1, related.size()), outgoing)


func _side_port(rect: Rect2, index: int, count: int, right_side: bool) -> Vector2:
	var usable_top: float = rect.position.y + 28.0
	var usable_bottom: float = rect.end.y - 28.0
	var t: float = float(index + 1) / float(count + 1)
	var y: float = lerpf(usable_top, usable_bottom, t)
	return Vector2(rect.end.x if right_side else rect.position.x, y)


func _related_edges(node_id: String, outgoing: bool) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for edge: Dictionary in edges:
		var from_id: String = String(edge.get("from", ""))
		var to_id: String = String(edge.get("to", ""))
		if not _node_is_visible(from_id) or not _node_is_visible(to_id):
			continue
		if outgoing and from_id == node_id:
			result.append(edge)
		elif not outgoing and to_id == node_id:
			result.append(edge)
	return result


func _outgoing_count(node_id: String) -> int:
	return _related_edges(node_id, true).size()


func _incoming_count(node_id: String) -> int:
	return _related_edges(node_id, false).size()


func _build_default_technology_tree() -> void:
	if not nodes.is_empty() or not edges.is_empty():
		return
	var specs: Array[Dictionary] = _default_technology_node_specs()
	for spec: Dictionary in specs:
		var lane: String = String(spec.get("lane", ""))
		var center: Vector2 = Vector2(
			float(spec.get("x", 0.0)),
			float(LANE_Y.get(lane, 0.0)) + float(spec.get("dy", 0.0))
		)
		nodes.append({
			"id": String(spec.get("id", "")),
			"name": String(spec.get("name", "")),
			"lane": lane,
			"rect": Rect2(center - CARD_HALF, CARD_SIZE),
		})
		next_node_index += 1
	for pair: Array in _default_technology_edge_specs():
		if pair.size() >= 2:
			edges.append({"from": String(pair[0]), "to": String(pair[1])})
	queue_redraw()


func _default_technology_node_specs() -> Array[Dictionary]:
	## x: Early ≈ 120–420, Mid ≈ 720–1120, Late ≈ 1400–1900. Edge table unchanged.
	return [
		# —— Reproduction path ——
		{"id": "tech_bloodline_mapping", "name": "Bloodline Mapping", "lane": "Reproduction", "x": ERA_EARLY_X},
		{"id": "tech_pairing_calculation", "name": "Pairing Calculation", "lane": "Reproduction", "x": ERA_EARLY_X + 280.0},
		{"id": "tech_embryo_craft", "name": "Embryo Craft", "lane": "Reproduction", "x": ERA_MID_X},
		{"id": "tech_gamete_engineering", "name": "Gamete Engineering", "lane": "Reproduction", "x": ERA_MID_X + 280.0, "dy": -150.0},
		{"id": "tech_external_gestation", "name": "External Gestation", "lane": "Reproduction", "x": ERA_MID_X + 280.0, "dy": 150.0},
		{"id": "tech_genetic_direction_control", "name": "Genetic Direction Control", "lane": "Reproduction", "x": ERA_LATE_X, "dy": -150.0},
		{"id": "tech_parental_recombination", "name": "Parental Recombination", "lane": "Reproduction", "x": ERA_LATE_X, "dy": 150.0},
		{"id": "tech_genetic_diffusion", "name": "Genetic Diffusion", "lane": "Reproduction", "x": ERA_LATE_X + 280.0},
		{"id": "tech_lineage_maintenance", "name": "Lineage Maintenance", "lane": "Reproduction", "x": ERA_LATE_X + 560.0},

		# —— Growth path ——
		{"id": "tech_body_maintenance", "name": "Body Maintenance", "lane": "Growth", "x": ERA_EARLY_X},
		{"id": "tech_metabolic_scheduling", "name": "Metabolic Scheduling", "lane": "Growth", "x": ERA_EARLY_X + 280.0, "dy": -180.0},
		{"id": "tech_tissue_repair", "name": "Tissue Repair", "lane": "Growth", "x": ERA_EARLY_X + 280.0},
		{"id": "tech_developmental_shaping", "name": "Developmental Shaping", "lane": "Growth", "x": ERA_EARLY_X + 560.0, "dy": 180.0},
		{"id": "tech_resource_internalization", "name": "Resource Internalization", "lane": "Growth", "x": ERA_MID_X + 40.0, "dy": -180.0},
		{"id": "tech_aging_control", "name": "Aging Control", "lane": "Growth", "x": ERA_MID_X + 40.0},
		{"id": "tech_environmental_adaptation", "name": "Environmental Adaptation", "lane": "Growth", "x": ERA_MID_X + 320.0, "dy": -180.0},
		{"id": "tech_body_part_engineering", "name": "Body Part Engineering", "lane": "Growth", "x": ERA_LATE_X + 40.0},
		{"id": "tech_carrier_engineering", "name": "Carrier Engineering", "lane": "Growth", "x": ERA_LATE_X + 320.0},

		# —— Consciousness path ——
		{"id": "tech_personality_computation", "name": "Personality Computation", "lane": "Consciousness", "x": ERA_EARLY_X, "dy": 150.0},
		{"id": "tech_neural_interface", "name": "Neural Interface", "lane": "Consciousness", "x": ERA_EARLY_X + 280.0, "dy": -150.0},
		{"id": "tech_self_inscription", "name": "Self-Inscription", "lane": "Consciousness", "x": ERA_MID_X},
		{"id": "tech_consciousness_copy", "name": "Consciousness Copy", "lane": "Consciousness", "x": ERA_MID_X + 300.0, "dy": -150.0},
		{"id": "tech_consciousness_migration", "name": "Consciousness Migration", "lane": "Consciousness", "x": ERA_MID_X + 300.0, "dy": 150.0},
		{"id": "tech_consciousness_negotiation", "name": "Consciousness Negotiation", "lane": "Consciousness", "x": ERA_LATE_X + 40.0},
		{"id": "tech_group_mind", "name": "Group Mind", "lane": "Consciousness", "x": ERA_LATE_X + 340.0},
	]


func _default_technology_edge_specs() -> Array[Array]:
	## Isomorphic to ResearchUnlockRegistry.TECHNOLOGY_EDGES.
	var result: Array[Array] = []
	for pair in ResearchUnlockRegistry.TECHNOLOGY_EDGES:
		result.append([str(pair[0]), str(pair[1])])
	return result
