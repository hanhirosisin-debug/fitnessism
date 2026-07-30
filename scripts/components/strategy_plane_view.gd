class_name StrategyPlaneView
extends Control

signal individual_selected(individual_id: String)

const FitnessGameRules = preload("res://scripts/fitness_game_rules.gd")

var members: Dictionary = {}
var protagonist_id := ""
var selected_id := ""
var point_positions: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func set_data(new_members: Dictionary, new_protagonist_id: String, new_selected_id: String) -> void:
	members = new_members.duplicate(true)
	protagonist_id = new_protagonist_id
	selected_id = new_selected_id
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var hit_id := _nearest_point_id(mb.position)
			if not hit_id.is_empty():
				individual_selected.emit(hit_id)
				accept_event()


func _draw() -> void:
	point_positions.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.045, 0.075, 0.90), true)
	var plot := Rect2(Vector2(90.0, 70.0), size - Vector2(180.0, 150.0))
	if plot.size.x <= 20.0 or plot.size.y <= 20.0:
		return
	_draw_axes(plot)
	_draw_points(plot)
	_draw_legend(plot)


func _draw_axes(plot: Rect2) -> void:
	var font := get_theme_default_font()
	var axis_color := Color(0.66, 0.76, 0.94, 0.82)
	draw_line(Vector2(plot.position.x, plot.get_center().y), Vector2(plot.end.x, plot.get_center().y), axis_color, 2.0, true)
	draw_line(Vector2(plot.get_center().x, plot.position.y), Vector2(plot.get_center().x, plot.end.y), axis_color, 2.0, true)
	draw_rect(plot, Color(0.42, 0.55, 0.78, 0.36), false, 2.0)
	if font == null:
		return
	draw_string(font, plot.position + Vector2(4.0, -18.0), "Genetic Strategy Plane", HORIZONTAL_ALIGNMENT_LEFT, 360.0, 24, Color(0.95, 0.96, 1.0))
	draw_string(font, Vector2(plot.position.x, plot.end.y + 34.0), "Conservative / Maintain", HORIZONTAL_ALIGNMENT_LEFT, 220.0, 20, Color(0.75, 0.82, 0.96))
	draw_string(font, Vector2(plot.end.x - 180.0, plot.end.y + 34.0), "Expand / Reproduce", HORIZONTAL_ALIGNMENT_RIGHT, 180.0, 20, Color(0.75, 0.82, 0.96))
	draw_string(font, plot.position + Vector2(8.0, 26.0), "Mind Continuation", HORIZONTAL_ALIGNMENT_LEFT, 200.0, 20, Color(0.75, 0.82, 0.96))
	draw_string(font, Vector2(plot.position.x + 8.0, plot.end.y - 8.0), "Body Continuation", HORIZONTAL_ALIGNMENT_LEFT, 200.0, 20, Color(0.75, 0.82, 0.96))


func _draw_points(plot: Rect2) -> void:
	var font := get_theme_default_font()
	for key in members.keys():
		var iid := str(key)
		var info := members[iid] as Dictionary
		if not bool(info.get("alive", true)):
			continue
		var pos := _gene_to_position(info, plot)
		point_positions[iid] = pos
		var archetype := _strategy_archetype(info)
		var color := _archetype_color(archetype)
		var radius := 10.0
		if iid == protagonist_id:
			radius = 16.0
			draw_circle(pos, radius + 8.0, Color(1.0, 0.18, 0.12, 0.88))
		if iid == selected_id:
			draw_circle(pos, radius + 5.0, Color(1.0, 0.86, 0.22, 0.92))
		draw_circle(pos, radius, color)
		draw_arc(pos, radius, 0.0, TAU, 32, Color(0.98, 0.98, 1.0, 0.86), 2.0, true)
		if font != null:
			var name := str(info.get("name", iid))
			draw_string(font, pos + Vector2(14.0, -8.0), "%s | %s" % [name, archetype], HORIZONTAL_ALIGNMENT_LEFT, 260.0, 18, Color(0.94, 0.95, 1.0))


func _draw_legend(plot: Rect2) -> void:
	var font := get_theme_default_font()
	if font == null:
		return
	var lines := [
		"Dot: living individual",
		"Red ring: protagonist body",
		"Yellow ring: current selection",
		"Position from heritable strategy params, not real DNA",
	]
	var x := plot.end.x - 390.0
	var y := plot.position.y + 16.0
	draw_rect(Rect2(x - 14.0, y - 26.0, 400.0, 130.0), Color(0.06, 0.07, 0.11, 0.78), true)
	for i in range(lines.size()):
		draw_string(font, Vector2(x, y + float(i) * 27.0), str(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, 360.0, 20, Color(0.82, 0.88, 0.98))


func _gene_to_position(info: Dictionary, plot: Rect2) -> Vector2:
	var gene := FitnessGameRules.normalize_strategy_gene(info.get("strategy_gene", {}))
	var x_score := (
		float(gene["reproduction"])
		+ float(gene["outsider"])
		+ float(gene["risk_tolerance"]) * 0.45
		- float(gene["self_preservation"])
		- float(gene["resource_frugality"]) * 0.65
	)
	var y_score := (
		float(gene["transfer"])
		+ float(gene["copy"])
		+ float(gene["risk_tolerance"]) * 0.30
		- float(gene["self_preservation"]) * 0.70
		- float(gene["kin_help"]) * 0.25
	)
	var x_norm := clampf(0.5 + x_score / 4.0, 0.04, 0.96)
	var y_norm := clampf(0.5 - y_score / 4.0, 0.04, 0.96)
	return Vector2(lerpf(plot.position.x, plot.end.x, x_norm), lerpf(plot.position.y, plot.end.y, y_norm))


func _strategy_archetype(info: Dictionary) -> String:
	var gene := FitnessGameRules.normalize_strategy_gene(info.get("strategy_gene", {}))
	var scores := {
		"Survivalist": float(gene["self_preservation"]) + float(gene["resource_frugality"]) * 0.7,
		"Kin Helper": float(gene["kin_help"]),
		"Breeder": float(gene["reproduction"]),
		"Outreach": float(gene["outsider"]),
		"Mind-Bound": maxf(float(gene["transfer"]), float(gene["copy"])),
		"Risk-Taker": float(gene["risk_tolerance"]),
	}
	var best_name := "Survivalist"
	var best_score := -INF
	for key in scores.keys():
		var score := float(scores[key])
		if score > best_score:
			best_score = score
			best_name = str(key)
	return best_name


func _archetype_color(archetype: String) -> Color:
	match archetype:
		"Kin Helper":
			return Color(0.44, 0.76, 1.0, 0.98)
		"Breeder":
			return Color(1.0, 0.50, 0.72, 0.98)
		"Outreach":
			return Color(0.40, 0.92, 0.68, 0.98)
		"Mind-Bound":
			return Color(0.74, 0.58, 1.0, 0.98)
		"Risk-Taker":
			return Color(1.0, 0.72, 0.28, 0.98)
		_:
			return Color(0.66, 0.86, 0.42, 0.98)


func _nearest_point_id(pos: Vector2) -> String:
	var best_id := ""
	var best_dist := 999999.0
	for key in point_positions.keys():
		var iid := str(key)
		var dist := pos.distance_to(point_positions[iid] as Vector2)
		if dist < best_dist:
			best_dist = dist
			best_id = iid
	return best_id if best_dist <= 28.0 else ""
