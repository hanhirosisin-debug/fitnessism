class_name IndividualStatusOverlay
extends Control

var health := 1.0
var fertility := 1.0
var stage_text := ""
var risk_text := ""
var alive := true
var inbreeding := 0.0
var energy := 0.0
var action_text := ""
var show_resource_bar := false
var show_health_bar := false
var show_fertility_bar := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()


func configure(
	member_health: float,
	member_fertility: float,
	member_stage: String,
	member_risk: String,
	member_alive: bool,
	member_inbreeding: float,
	member_energy: float = 0.0,
	member_action_text: String = "",
	member_show_resource_bar: bool = false,
	member_show_health_bar: bool = false,
	member_show_fertility_bar: bool = false
) -> void:
	health = clampf(member_health, 0.0, 1.0)
	fertility = clampf(member_fertility, 0.0, 1.0)
	stage_text = member_stage
	risk_text = member_risk
	alive = member_alive
	inbreeding = maxf(0.0, member_inbreeding)
	energy = maxf(0.0, member_energy)
	action_text = member_action_text
	show_resource_bar = member_show_resource_bar
	show_health_bar = member_show_health_bar
	show_fertility_bar = member_show_fertility_bar
	queue_redraw()


func _bar_color(value: float) -> Color:
	if value >= 0.8:
		return Color(0.30, 0.86, 0.44, 0.98)
	if value >= 0.55:
		return Color(0.68, 0.82, 0.28, 0.98)
	if value >= 0.3:
		return Color(0.96, 0.59, 0.16, 0.98)
	return Color(0.92, 0.22, 0.20, 0.98)


func _risk_color() -> Color:
	if risk_text.begins_with("Safe"):
		return Color(0.28, 0.82, 0.46, 0.96)
	if risk_text.begins_with("Caution"):
		return Color(0.85, 0.75, 0.24, 0.96)
	if risk_text.begins_with("Danger"):
		return Color(0.96, 0.50, 0.14, 0.98)
	if risk_text.begins_with("Critical") or risk_text == "Dead":
		return Color(0.92, 0.18, 0.18, 0.98)
	return Color(0.42, 0.44, 0.50, 0.94)


func _inbreeding_color() -> Color:
	if inbreeding >= 0.2:
		return Color(0.96, 0.20, 0.18, 1.0)
	if inbreeding >= 0.1:
		return Color(0.98, 0.52, 0.14, 1.0)
	if inbreeding >= 0.03:
		return Color(0.94, 0.78, 0.20, 1.0)
	return Color(0.32, 0.70, 0.98, 0.96)


func _draw_bar(y: float, value: float, label_text: String, height: float = 20.0) -> void:
	var left := 14.0
	var right := size.x - 14.0
	var bar_rect := Rect2(left, y, maxf(1.0, right - left), height)
	draw_style_box(_bar_style(Color(0.04, 0.05, 0.08, 0.92)), bar_rect)
	draw_rect(Rect2(bar_rect.position, Vector2(bar_rect.size.x * value, bar_rect.size.y)), _bar_color(value), true)
	var font := get_theme_default_font()
	if font != null:
		var value_text := "%s %d" % [label_text, roundi(value * 100.0)]
		draw_string(font, Vector2(left + 8.0, y + height - 4.0), value_text, HORIZONTAL_ALIGNMENT_LEFT, bar_rect.size.x - 16.0, 16, Color.WHITE)


func _format_resource_value(value: float) -> String:
	if absf(value - roundf(value)) < 0.05:
		return "%d" % roundi(value)
	return "%.1f" % value


func _draw_resource_number(y: float, value: float, height: float = 20.0) -> void:
	var font := get_theme_default_font()
	if font == null:
		return
	var left := 14.0
	var right := size.x - 14.0
	var text := "Resources %s" % _format_resource_value(value)
	draw_string(font, Vector2(left + 8.0, y + height - 4.0), text, HORIZONTAL_ALIGNMENT_LEFT, right - left - 16.0, 16, Color(1.0, 0.88, 0.48))


func _draw() -> void:
	draw_rect(Rect2(3.0, 6.0, 7.0, maxf(1.0, size.y - 12.0)), _inbreeding_color(), true)
	if not alive:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.10, 0.12, 0.46), true)
		draw_line(Vector2(8.0, 8.0), size - Vector2(8.0, 8.0), Color(0.72, 0.72, 0.76, 0.8), 3.0, true)
	var font := get_theme_default_font()
	if font != null:
		draw_string(font, Vector2(18.0, 27.0), stage_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 112.0, 20, Color(0.92, 0.94, 0.98))
		if not action_text.is_empty():
			var action_rect := Rect2(18.0, 36.0, size.x - 36.0, 28.0)
			draw_style_box(_badge_style(Color(0.10, 0.58, 0.72, 0.96)), action_rect)
			draw_string(font, Vector2(25.0, 57.0), action_text, HORIZONTAL_ALIGNMENT_CENTER, action_rect.size.x - 14.0, 18, Color.WHITE)
	var metrics: Array[Dictionary] = []
	if show_health_bar:
		metrics.append({"value": health, "label": "Health"})
	if show_fertility_bar:
		metrics.append({"value": fertility, "label": "Fertility"})
	var bottom := size.y - 18.0
	for index in range(metrics.size() - 1, -1, -1):
		var metric := metrics[index] as Dictionary
		_draw_bar(bottom, float(metric.get("value", 0.0)), str(metric.get("label", "")), 18.0)
		bottom -= 22.0
	if show_resource_bar:
		_draw_resource_number(bottom, energy, 18.0)


func _badge_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	return style


func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(6)
	return style
