class_name TechnologyComparisonScreen
extends Control

const FamilyTreeView = preload("res://scripts/components/family_tree_view.gd")
const FitnessGameRules = preload("res://scripts/fitness_game_rules.gd")
const NpcFitnessDecision = preload("res://scripts/npc_fitness_decision.gd")

signal close_requested

const NODE_SIZE := Vector2(190.0, 118.0)
const TURN_YEARS := 5

var data: Dictionary = {}
var selected_technology_id := "tech_body_maintenance"
var running := false
var step_accum := 0.0
var step_interval := 0.85
var scenario_source := "preset"
var demo_speed := 1.0
var speed_values: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0, 16.0]

var list_box: VBoxContainer
var title_lbl: Label
var scenario_lbl: Label
var start_btn: Button
var preset_source_btn: Button
var snapshot_source_btn: Button
var speed_slider: HSlider
var speed_lbl: Label
var left_board: Control
var right_board: Control
var left_content: Control
var right_content: Control
var left_graph: FamilyTreeView
var right_graph: FamilyTreeView
var left_summary_lbl: Label
var right_summary_lbl: Label
var left_log: RichTextLabel
var right_log: RichTextLabel
var left_cards: Array[Control] = []
var right_cards: Array[Control] = []
var left_state: Dictionary = {}
var right_state: Dictionary = {}
var main_step_callback: Callable = Callable()
var main_step_running := false
var active_view_side := "left"
var left_view_zoom := 1.0
var right_view_zoom := 1.0
var left_view_pan := Vector2.ZERO
var right_view_pan := Vector2.ZERO
var view_keyboard_pan_speed := 760.0
var user_adjusted_view: Dictionary = {}


const TECH_TESTS: Dictionary = {
	"tech_body_maintenance": {"name": "Body Maintenance", "group": "Clear / Grounded", "kind": "survival", "scenario": "Elderly and low-health individuals: watch health decline and death pacing."},
	"tech_metabolic_scheduling": {"name": "Metabolic Scheduling", "group": "Clear / Grounded", "kind": "resource", "scenario": "Resource pressure: watch how fast resources accumulate."},
	"tech_tissue_repair": {"name": "Tissue Repair", "group": "Clear / Grounded", "kind": "repair", "scenario": "Low-health individuals: watch treatment recovery and fewer deaths."},
	"tech_developmental_shaping": {"name": "Developmental Shaping", "group": "Clear / Grounded", "kind": "birth", "scenario": "Newborns: watch offspring health / fertility floors at birth."},
	"tech_resource_internalization": {"name": "Resource Internalization", "group": "Clear / Grounded", "kind": "resource", "scenario": "Resource pressure: watch resources gained each turn."},
	"tech_environmental_adaptation": {"name": "Environmental Adaptation", "group": "Clear / Grounded", "kind": "resource", "scenario": "Outsiders and resources: watch acceptance cost and environmental income."},
	"tech_aging_control": {"name": "Aging Control", "group": "Clear / Grounded", "kind": "survival", "scenario": "Advanced age: watch death-rate differences above age 45."},
	"tech_embryo_craft": {"name": "Embryo Craft", "group": "Clear / Grounded", "kind": "birth", "scenario": "Reproduction: watch cost, success rate, and offspring quality."},
	"tech_gamete_engineering": {"name": "Gamete Engineering", "group": "Clear / Grounded", "kind": "inbreeding", "scenario": "Inbreeding: watch penalties to offspring health / fertility."},
	"tech_external_gestation": {"name": "External Gestation", "group": "Clear / Grounded", "kind": "birth", "scenario": "Late-age reproduction: watch fertile window and offspring count."},
	"tech_neural_interface": {"name": "Neural Interface", "group": "Advanced / Integrated", "kind": "consciousness", "scenario": "Consciousness: watch copy / migration cost thresholds."},
	"tech_genetic_direction_control": {"name": "Genetic Direction Control", "group": "Advanced / Integrated", "kind": "strategy", "scenario": "Serial births: watch whether offspring strategy variance narrows."},
	"tech_parental_recombination": {"name": "Parental Recombination", "group": "Advanced / Integrated", "kind": "shares", "scenario": "Multiple contributors: watch ordinary vs. shareholding offspring."},
	"tech_body_part_engineering": {"name": "Body Part Engineering", "group": "Advanced / Integrated", "kind": "repair", "scenario": "Critically injured individuals: watch treatment payoff and low-health death rate."},
	"tech_carrier_engineering": {"name": "Carrier Engineering", "group": "Advanced / Integrated", "kind": "consciousness", "scenario": "Consciousness migration: watch migration cost and carrier availability."},
	"tech_consciousness_copy": {"name": "Consciousness Copy", "group": "Advanced / Integrated", "kind": "consciousness", "scenario": "Consciousness copy: watch how many controlled bodies change."},
	"tech_consciousness_migration": {"name": "Consciousness Migration", "group": "Advanced / Integrated", "kind": "consciousness", "scenario": "Consciousness migration: watch original body death and protagonist switch."},
	"tech_lineage_maintenance": {"name": "Lineage Maintenance", "group": "Advanced / Integrated", "kind": "inbreeding", "scenario": "Inbreeding crisis: watch whether crises trigger less often."},
}


func _ready() -> void:
	_build_ui()
	_reset_comparison()


func _process(delta: float) -> void:
	_process_view_keyboard(delta)
	if not running or main_step_running:
		return
	step_accum += delta * demo_speed
	if step_accum < step_interval:
		return
	step_accum = 0.0
	_step_both_with_main_logic()


func set_data(next_data: Dictionary) -> void:
	data = next_data.duplicate(true)
	if list_box == null:
		_build_ui()
	_reset_comparison()


func set_main_step_callback(callback: Callable) -> void:
	main_step_callback = callback


func _build_ui() -> void:
	if list_box != null:
		return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := HBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	var side_panel := _panel_box(Vector2(360, 0), Color(0.040, 0.048, 0.070, 0.98))
	side_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(side_panel)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 9)
	side_panel.add_child(side)
	var top := HBoxContainer.new()
	side.add_child(top)
	var heading := _label("Feature Comparison", 25, Color(0.95, 0.84, 0.52))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	var close_btn := _button("Back", Vector2(88, 44))
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	top.add_child(close_btn)
	var hint := _label("Pick a feature: left side has it on, right side off. Both sides auto-advance together.", 15, Color(0.72, 0.78, 0.88))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(hint)
	var source_lbl := _label("Starting State", 17, Color(0.95, 0.84, 0.52))
	side.add_child(source_lbl)
	var source_buttons := HBoxContainer.new()
	source_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	source_buttons.add_theme_constant_override("separation", 8)
	side.add_child(source_buttons)
	preset_source_btn = _button("Preset State", Vector2(0, 44))
	preset_source_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_source_btn.toggle_mode = true
	preset_source_btn.pressed.connect(_set_scenario_source.bind("preset"))
	source_buttons.add_child(preset_source_btn)
	snapshot_source_btn = _button("Current State", Vector2(0, 44))
	snapshot_source_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	snapshot_source_btn.toggle_mode = true
	snapshot_source_btn.pressed.connect(_set_scenario_source.bind("snapshot"))
	source_buttons.add_child(snapshot_source_btn)
	_refresh_scenario_source_buttons()
	speed_lbl = _label("", 17, Color(0.95, 0.84, 0.52))
	side.add_child(speed_lbl)
	speed_slider = HSlider.new()
	speed_slider.min_value = 0.0
	speed_slider.max_value = float(speed_values.size() - 1)
	speed_slider.step = 1.0
	speed_slider.value = 1.0
	speed_slider.tick_count = speed_values.size()
	speed_slider.ticks_on_borders = true
	speed_slider.custom_minimum_size = Vector2(0, 38)
	speed_slider.value_changed.connect(_on_speed_changed)
	side.add_child(speed_slider)
	_refresh_speed_label()
	start_btn = _button("Start Auto Demo", Vector2(0, 50))
	start_btn.pressed.connect(_toggle_running)
	side.add_child(start_btn)
	var reset_btn := _button("Regenerate State", Vector2(0, 50))
	reset_btn.pressed.connect(_reset_comparison)
	side.add_child(reset_btn)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 6)
	scroll.add_child(list_box)

	var main_panel := _panel_box(Vector2(0, 0), Color(0.026, 0.032, 0.050, 0.98))
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(main_panel)
	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 10)
	main_panel.add_child(main)
	title_lbl = _label("", 29, Color(0.94, 0.96, 1.0))
	main.add_child(title_lbl)
	scenario_lbl = _label("", 17, Color(0.78, 0.84, 0.95))
	scenario_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main.add_child(scenario_lbl)
	var compare := HBoxContainer.new()
	compare.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compare.size_flags_vertical = Control.SIZE_EXPAND_FILL
	compare.add_theme_constant_override("separation", 12)
	main.add_child(compare)
	var left_col := _world_column(compare, "Left: Feature ON", Color(0.38, 0.95, 0.50))
	left_board = left_col["board"] as Control
	left_content = left_col["content"] as Control
	left_graph = left_col["graph"] as FamilyTreeView
	left_summary_lbl = left_col["summary"] as Label
	left_log = left_col["log"] as RichTextLabel
	var right_col := _world_column(compare, "Right: Feature OFF", Color(0.95, 0.65, 0.28))
	right_board = right_col["board"] as Control
	right_content = right_col["content"] as Control
	right_graph = right_col["graph"] as FamilyTreeView
	right_summary_lbl = right_col["summary"] as Label
	right_log = right_col["log"] as RichTextLabel
	_refresh_list()


func _world_column(parent: HBoxContainer, heading: String, accent: Color) -> Dictionary:
	var panel := _panel_box(Vector2(0, 0), Color(0.045, 0.052, 0.078, 0.98), accent)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_label(heading, 24, accent))
	var summary := _label("", 17, Color(0.84, 0.90, 1.0))
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(summary)
	var board_wrap := PanelContainer.new()
	board_wrap.custom_minimum_size = Vector2(0, 640)
	board_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_wrap.add_theme_stylebox_override("panel", _style(Color(0.012, 0.016, 0.028, 1.0), Color(0.20, 0.28, 0.42, 0.85), 1, 8))
	box.add_child(board_wrap)
	var board := Control.new()
	board.clip_contents = true
	board.custom_minimum_size = Vector2(1120, 700)
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.focus_mode = Control.FOCUS_ALL
	board_wrap.add_child(board)
	var content := Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.custom_minimum_size = Vector2(3000, 2200)
	content.size = Vector2(3000, 2200)
	board.add_child(content)
	var graph := FamilyTreeView.new()
	graph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	graph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_child(graph)
	board.gui_input.connect(_on_comparison_board_gui_input.bind(board))
	var log := RichTextLabel.new()
	log.custom_minimum_size = Vector2(0, 150)
	log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log.bbcode_enabled = false
	log.scroll_active = true
	log.add_theme_font_size_override("normal_font_size", 15)
	log.add_theme_color_override("default_color", Color(0.78, 0.84, 0.93))
	box.add_child(log)
	return {"board": board, "content": content, "graph": graph, "summary": summary, "log": log}


func _refresh_list() -> void:
	_clear_box(list_box)
	var grouped := {"Clear / Grounded": [], "Advanced / Integrated": []}
	for tech_id in TECH_TESTS.keys():
		var test := TECH_TESTS[tech_id] as Dictionary
		var group := str(test.get("group", "Advanced / Integrated"))
		if grouped.has(group):
			(grouped[group] as Array).append(str(tech_id))
	for group_name in ["Clear / Grounded", "Advanced / Integrated"]:
		list_box.add_child(_label(group_name, 18, Color(0.95, 0.84, 0.52)))
		for tech_id in grouped[group_name] as Array:
			var test := TECH_TESTS[str(tech_id)] as Dictionary
			var btn := _button(str(test.get("name", tech_id)), Vector2(0, 42))
			btn.toggle_mode = true
			btn.set_pressed_no_signal(str(tech_id) == selected_technology_id)
			btn.pressed.connect(_select_technology.bind(str(tech_id)))
			list_box.add_child(btn)


func _select_technology(technology_id: String) -> void:
	selected_technology_id = technology_id
	_refresh_list()
	_reset_comparison()


func _toggle_running() -> void:
	running = not running
	step_accum = 0.0
	if start_btn != null:
		start_btn.text = "Pause Auto Demo" if running else "Start Auto Demo"


func _set_scenario_source(next_source: String) -> void:
	scenario_source = "snapshot" if next_source == "snapshot" else "preset"
	_refresh_scenario_source_buttons()
	_reset_comparison()


func _refresh_scenario_source_buttons() -> void:
	if preset_source_btn != null:
		preset_source_btn.set_pressed_no_signal(scenario_source == "preset")
	if snapshot_source_btn != null:
		snapshot_source_btn.set_pressed_no_signal(scenario_source == "snapshot")


func _on_speed_changed(value: float) -> void:
	var index := clampi(roundi(value), 0, speed_values.size() - 1)
	demo_speed = speed_values[index]
	if speed_slider != null:
		speed_slider.set_value_no_signal(float(index))
	_refresh_speed_label()


func _refresh_speed_label() -> void:
	if speed_lbl == null:
		return
	speed_lbl.text = "Demo speed: %sx" % _fmt(demo_speed)


func _reset_comparison() -> void:
	running = false
	main_step_running = false
	user_adjusted_view.clear()
	step_accum = 0.0
	if start_btn != null:
		start_btn.text = "Start Auto Demo"
	var test := TECH_TESTS.get(selected_technology_id, {}) as Dictionary
	title_lbl.text = "%s: State Comparison" % str(test.get("name", selected_technology_id))
	var source_text := str(test.get("scenario", ""))
	if scenario_source == "snapshot" and _has_snapshot_members():
		source_text = "Current main-screen state"
	elif scenario_source == "snapshot":
		source_text = "No usable individuals on main screen; using preset test state temporarily"
	scenario_lbl.text = "Starting state: %s" % source_text
	left_state = _make_initial_state(true)
	right_state = _make_initial_state(false)
	_render_all()


func _step_both_with_main_logic() -> void:
	if not main_step_callback.is_valid():
		running = false
		if start_btn != null:
			start_btn.text = "Start Auto Demo"
		_log_state(left_state, "Comparison mode has no main-screen step callback; stopped.")
		_log_state(right_state, "Comparison mode has no main-screen step callback; stopped.")
		_render_all()
		return
	main_step_running = true
	left_state = await main_step_callback.call(left_state, selected_technology_id, true)
	right_state = await main_step_callback.call(right_state, selected_technology_id, false)
	main_step_running = false
	_render_all()


func _make_initial_state(active: bool) -> Dictionary:
	if scenario_source == "snapshot":
		var snapshot_state := _make_snapshot_state(active)
		if not snapshot_state.is_empty():
			return snapshot_state
	var kind := str((TECH_TESTS.get(selected_technology_id, {}) as Dictionary).get("kind", "survival"))
	var state := {
		"active": active,
		"turn": 1,
		"next_id": 1,
		"members": {},
		"events": [],
		"kind": kind,
		"action_queue": [],
		"turn_actions_ready": false,
		"active_research_effect_ids": (data.get("active_research_effect_ids", []) as Array).duplicate(true),
		"gene_shares_enabled": bool(data.get("gene_shares_enabled", false)),
		"consciousness_enabled": bool(data.get("consciousness_enabled", false)),
		"population_average_inbreeding": float(data.get("population_average_inbreeding", 0.0)),
	}
	match kind:
		"resource":
			_add_member(state, "Resource Core", "M", 1, 1, 46, 0.82, 0.72, 30.0, "", "")
			_add_member(state, "Collaborator", "F", 1, 2, 39, 0.86, 0.78, 28.0, "", "")
			_add_member(state, "Low-Resource Offspring", "M", 2, 1, 18, 0.80, 0.70, 12.0, "i_1", "i_2")
			_log_state(state, "Resource-pressure state generated.")
		"birth", "strategy":
			_add_member(state, "Father", "M", 1, 1, 32 if selected_technology_id != "tech_external_gestation" else 57, 0.90, 0.78, 70.0, "", "")
			_add_member(state, "Mother", "F", 1, 2, 30 if selected_technology_id != "tech_external_gestation" else 54, 0.88, 0.72, 70.0, "", "")
			_log_state(state, "Reproduction test state generated.")
		"inbreeding":
			_add_member(state, "Shared Grandfather", "M", 1, 1, 68, 0.75, 0.55, 40.0, "", "")
			_add_member(state, "Shared Grandmother", "F", 1, 2, 66, 0.77, 0.55, 40.0, "", "")
			_add_member(state, "Inbred Father", "M", 2, 1, 35, 0.72, 0.65, 65.0, "i_1", "i_2")
			_add_member(state, "Inbred Mother", "F", 2, 2, 33, 0.70, 0.63, 65.0, "i_1", "i_2")
			_log_state(state, "Inbreeding test state generated.")
		"shares":
			_add_member(state, "Contributor A", "M", 1, 1, 36, 0.90, 0.78, 72.0, "", "")
			_add_member(state, "Contributor B", "F", 1, 2, 34, 0.88, 0.76, 72.0, "", "")
			_add_member(state, "Contributor C", "M", 1, 3, 31, 0.86, 0.74, 68.0, "", "")
			_add_member(state, "Contributor D", "F", 1, 4, 29, 0.84, 0.72, 68.0, "", "")
			_log_state(state, "Multi-contributor state generated.")
		"consciousness":
			_add_member(state, "Original Mind Body", "M", 1, 1, 58, 0.55, 0.48, 75.0, "", "")
			_add_member(state, "Candidate Recipient", "F", 1, 2, 24, 0.92, 0.82, 55.0, "", "")
			_add_member(state, "Collateral Individual", "M", 1, 3, 27, 0.88, 0.78, 45.0, "", "")
			(state["members"] as Dictionary)["i_1"]["controller"] = "i_1"
			_log_state(state, "Consciousness test state generated.")
		_:
			_add_member(state, "Elderly Father", "M", 1, 1, 61, 0.52, 0.48, 42.0, "", "")
			_add_member(state, "Elderly Mother", "F", 1, 2, 58, 0.48, 0.42, 42.0, "", "")
			_add_member(state, "Low-Health Offspring", "M", 2, 1, 22, 0.46, 0.62, 28.0, "i_1", "i_2")
			_log_state(state, "Survival-pressure state generated.")
	state["protagonist_id"] = "i_3" if kind == "inbreeding" else "i_1"
	state["selected_id"] = state["protagonist_id"]
	return state


func _has_snapshot_members() -> bool:
	return (data.get("members", []) as Array).size() > 0


func _make_snapshot_state(active: bool) -> Dictionary:
	var snapshot_members := data.get("members", []) as Array
	if snapshot_members.is_empty():
		return {}
	var kind := str((TECH_TESTS.get(selected_technology_id, {}) as Dictionary).get("kind", "survival"))
	var state := {
		"active": active,
		"turn": 1,
		"next_id": snapshot_members.size() + 1,
		"members": {},
		"events": [],
		"kind": kind,
		"action_queue": [],
		"turn_actions_ready": false,
		"active_research_effect_ids": (data.get("active_research_effect_ids", []) as Array).duplicate(true),
		"gene_shares_enabled": bool(data.get("gene_shares_enabled", false)),
		"consciousness_enabled": bool(data.get("consciousness_enabled", false)),
		"population_average_inbreeding": float(data.get("population_average_inbreeding", 0.0)),
		"game_state": (data.get("game_state", {}) as Dictionary).duplicate(true),
		"protagonist_id": str(data.get("protagonist_id", "")),
		"selected_id": str(data.get("selected_id", "")),
	}
	var ids: Dictionary = {}
	var min_pos := Vector2(INF, INF)
	for item in snapshot_members:
		var member := item as Dictionary
		var id := str(member.get("id", ""))
		if id.is_empty():
			continue
		ids[id] = true
		var pos := Vector2(float(member.get("x", 0.0)), float(member.get("y", 0.0)))
		min_pos.x = minf(min_pos.x, pos.x)
		min_pos.y = minf(min_pos.y, pos.y)
	if ids.is_empty():
		return {}
	if not is_finite(min_pos.x):
		min_pos = Vector2.ZERO
	for item in snapshot_members:
		var member := item as Dictionary
		var id := str(member.get("id", ""))
		if id.is_empty():
			continue
		var raw_pos := Vector2(float(member.get("x", 0.0)), float(member.get("y", 0.0)))
		if raw_pos == Vector2.ZERO:
			raw_pos = Vector2(70.0 + float(int(member.get("order", 1)) - 1) * 240.0, 70.0 + float(int(member.get("generation", 1)) - 1) * 220.0)
		var pos := (raw_pos - min_pos) * 0.55 + Vector2(70.0, 70.0)
		var father := str(member.get("father", ""))
		var mother := str(member.get("mother", ""))
		if not ids.has(father):
			father = ""
		if not ids.has(mother):
			mother = ""
		var copied_member := {
			"id": id,
			"name": str(member.get("name", id)),
			"sex": str(member.get("sex", "U")),
			"generation": int(member.get("generation", 1)),
			"order": int(member.get("order", 1)),
			"x": pos.x,
			"y": pos.y,
			"age": int(member.get("age", 0)),
			"health": clampf(float(member.get("health", 1.0)), 0.0, 1.0),
			"fertility": clampf(float(member.get("fertility", 1.0)), 0.0, 1.0),
			"energy": maxf(0.0, float(member.get("energy", 0.0))),
			"alive": bool(member.get("alive", true)),
			"father": father,
			"mother": mother,
			"own_inbreeding": clampf(float(member.get("own_inbreeding", member.get("inbreeding", 0.0))), 0.0, 1.0),
			"is_outsider": bool(member.get("is_outsider", false)),
			"population_origin": str(member.get("population_origin", "initial")),
			"strategy_gene": (member.get("strategy_gene", {}) as Dictionary).duplicate(true) if typeof(member.get("strategy_gene", {})) == TYPE_DICTIONARY else {},
			"controller": str(member.get("controller_faction_id", "")),
			"controller_faction_id": str(member.get("controller_faction_id", id)),
			"gene_contributions": (member.get("gene_contributions", []) as Array).duplicate(true),
		}
		(state["members"] as Dictionary)[id] = FitnessGameRules.ensure_member_state(copied_member)
	_log_state(state, "Copied state from current main screen.")
	return state


func _add_member(state: Dictionary, name: String, sex: String, generation: int, order: int, age: int, health: float, fertility: float, energy: float, father: String, mother: String) -> String:
	var id := "i_%d" % int(state.get("next_id", 1))
	while (state["members"] as Dictionary).has(id):
		state["next_id"] = int(state.get("next_id", 1)) + 1
		id = "i_%d" % int(state.get("next_id", 1))
	state["next_id"] = int(state.get("next_id", 1)) + 1
	var row_y := 70.0 + float(generation - 1) * 220.0
	var x := 70.0 + float(order - 1) * 240.0
	(state["members"] as Dictionary)[id] = FitnessGameRules.ensure_member_state({
		"id": id,
		"name": name,
		"sex": sex,
		"generation": generation,
		"order": order,
		"x": x,
		"y": row_y,
		"age": age,
		"health": health,
		"fertility": fertility,
		"energy": energy,
		"alive": true,
		"father": father,
		"mother": mother,
	})
	return id


func _step_state(state: Dictionary) -> void:
	if not state.has("action_queue"):
		state["action_queue"] = _alive_member_ids(state)
	var queue := state.get("action_queue", []) as Array
	if queue.is_empty() and not bool(state.get("turn_actions_ready", false)):
		queue = _alive_member_ids(state)
		state["action_queue"] = queue
		state["turn_actions_ready"] = true
	if not queue.is_empty():
		var actor_id := str(queue.pop_front())
		state["action_queue"] = queue
		_run_single_npc_action(state, actor_id)
		return
	state["turn_actions_ready"] = false
	_settle_turn(state)


func _settle_turn(state: Dictionary) -> void:
	var turn := int(state.get("turn", 1))
	var kind := str(state.get("kind", "survival"))
	_settle_five_years(state)
	_distribute_turn_resource_income(state)
	if kind == "resource":
		_log_state(state, "Resource settlement: average resources %s." % _fmt(_average_energy(state)))
	_run_npc_actions(state)
	match kind:
		"shares":
			if turn == 1:
				_try_gene_share_birth(state)
		"consciousness":
			if turn == 2:
				_try_consciousness_action(state)
		_:
			pass
	state["turn"] = turn + 1
	state["action_queue"] = _alive_member_ids(state)
	state["turn_actions_ready"] = true


func _alive_member_ids(state: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for key in (state["members"] as Dictionary).keys():
		var id := str(key)
		if bool(((state["members"] as Dictionary)[id] as Dictionary).get("alive", true)):
			ids.append(id)
	return ids


func _settle_five_years(state: Dictionary) -> void:
	for id_item in (state["members"] as Dictionary).keys():
		var id := str(id_item)
		var member := FitnessGameRules.ensure_member_state((state["members"] as Dictionary)[id] as Dictionary)
		if not bool(member.get("alive", true)):
			(state["members"] as Dictionary)[id] = member
			continue
		var own_inbreeding := clampf(float(member.get("own_inbreeding", member.get("inbreeding", 0.0))), 0.0, 1.0)
		var resource_shortfall := _comparison_apply_resource_upkeep(state, member)
		member["resource_shortfall"] = resource_shortfall
		for _year in range(FitnessGameRules.YEARS_PER_TURN):
			member["age"] = int(member.get("age", 0)) + 1
			var survival_probability := 1.0 - _comparison_yearly_death_probability(state, member, own_inbreeding, 35.0)
			if randf() > survival_probability:
				member["alive"] = false
				member["health"] = 0.0
				_log_state(state, "%s died." % str(member.get("name", id)))
				break
			var maintenance := _comparison_health_maintenance_loss(state, own_inbreeding)
			member["health"] = clampf(float(member.get("health", 1.0)) - maintenance - resource_shortfall * 0.055 + 35.0 * 0.0012, 0.05, 1.0)
		(state["members"] as Dictionary)[id] = member


func _comparison_yearly_death_probability(state: Dictionary, info: Dictionary, inbreeding: float, survival_allocation: float) -> float:
	var probability := FitnessGameRules.yearly_death_probability(info, inbreeding, survival_allocation)
	var resource_shortfall := clampf(float(info.get("resource_shortfall", 0.0)), 0.0, 1.0)
	if _has_tech(state, "tech_body_maintenance"):
		probability *= 0.5
	if _has_tech(state, "tech_tissue_repair") and float(info.get("health", 1.0)) < 0.90:
		probability *= 0.5
	if _has_tech(state, "tech_aging_control") and int(info.get("age", 0)) >= 45:
		probability *= 0.5
	if _has_tech(state, "tech_body_part_engineering") and float(info.get("health", 1.0)) < 0.70:
		probability *= 0.5
	if resource_shortfall > 0.0:
		probability *= 1.0 + resource_shortfall * 5.0
		probability = maxf(probability, 0.015 * resource_shortfall + 0.055 * resource_shortfall * resource_shortfall)
	return clampf(probability, 0.00005, 0.98)


func _comparison_health_maintenance_loss(state: Dictionary, own_inbreeding: float) -> float:
	var base := 0.035
	var inbreeding_term := 0.05
	if _has_tech(state, "tech_body_maintenance"):
		base *= 0.5
		inbreeding_term *= 0.5
	if _has_tech(state, "tech_aging_control"):
		base *= 0.5
	return base + own_inbreeding * inbreeding_term


func _comparison_member_resource_upkeep(state: Dictionary) -> float:
	var upkeep := FitnessGameRules.RESOURCE_SURVIVAL_INCOME
	if _has_tech(state, "tech_metabolic_scheduling"):
		upkeep *= 0.5
	if _has_tech(state, "tech_resource_internalization"):
		upkeep *= 0.5
	return upkeep


func _comparison_apply_resource_upkeep(state: Dictionary, member: Dictionary) -> float:
	var upkeep := maxf(0.001, _comparison_member_resource_upkeep(state))
	var current_resource := maxf(0.0, float(member.get("energy", 0.0)))
	var paid := minf(current_resource, upkeep)
	member["energy"] = maxf(0.0, current_resource - upkeep)
	return clampf((upkeep - paid) / upkeep, 0.0, 1.0)


func _distribute_turn_resource_income(state: Dictionary) -> void:
	var alive_ids: Array[String] = []
	for key in (state["members"] as Dictionary).keys():
		var id := str(key)
		if bool(((state["members"] as Dictionary)[id] as Dictionary).get("alive", true)):
			alive_ids.append(id)
	if alive_ids.is_empty():
		return
	var pressure := clampf(
		float(maxi(0, alive_ids.size() - 1)) / float(maxi(1, FitnessGameRules.RESOURCE_CARRYING_INDIVIDUALS - 1)),
		0.0,
		1.0
	)
	var base_share := lerpf(FitnessGameRules.RESOURCE_FULL_RECOVERY_INCOME, FitnessGameRules.RESOURCE_SURVIVAL_INCOME, pressure) * _comparison_resource_income_multiplier(state)
	var total_pool := base_share * float(alive_ids.size())
	var survival_pool := FitnessGameRules.RESOURCE_SURVIVAL_INCOME * float(FitnessGameRules.RESOURCE_CARRYING_INDIVIDUALS) * _comparison_resource_income_multiplier(state)
	if alive_ids.size() > FitnessGameRules.RESOURCE_CARRYING_INDIVIDUALS:
		total_pool = survival_pool
		base_share = total_pool / float(alive_ids.size())
	for id in alive_ids:
		var member := (state["members"] as Dictionary)[id] as Dictionary
		member["energy"] = maxf(0.0, float(member.get("energy", 0.0)) + base_share)
		(state["members"] as Dictionary)[id] = member


func _comparison_resource_income_multiplier(state: Dictionary) -> float:
	var multiplier := 1.0
	if _has_tech(state, "tech_metabolic_scheduling"):
		multiplier *= 2.0
	if _has_tech(state, "tech_resource_internalization"):
		multiplier *= 2.0
	if _has_tech(state, "tech_environmental_adaptation"):
		multiplier *= 2.0
	return multiplier


func _has_tech(state: Dictionary, technology_id: String) -> bool:
	return bool(state.get("active", false)) and selected_technology_id == technology_id


func _run_npc_actions(state: Dictionary) -> void:
	var members := state["members"] as Dictionary
	var matrix := _comparison_relationship_matrix(state)
	var ids: Array[String] = []
	for key in members.keys():
		var id := str(key)
		if bool((members[id] as Dictionary).get("alive", true)):
			ids.append(id)
	for actor_id in ids:
		if not members.has(actor_id):
			continue
		var actor := members[actor_id] as Dictionary
		if not bool(actor.get("alive", true)):
			continue
		var choice := NpcFitnessDecision.choose_action(
			actor_id,
			members,
			matrix,
			Callable(self, "_comparison_relationship_get"),
			40.0,
			35.0,
			int(state.get("turn", 1)),
			str(actor.get("npc_consciousness_origin_id", actor_id))
		)
		choice = _comparison_choose_available_action(state, actor_id, choice)
		_apply_npc_choice(state, actor_id, choice, matrix)


func _run_single_npc_action(state: Dictionary, actor_id: String) -> void:
	var members := state["members"] as Dictionary
	if actor_id.is_empty() or not members.has(actor_id):
		return
	var actor := members[actor_id] as Dictionary
	if not bool(actor.get("alive", true)):
		return
	var matrix := _comparison_relationship_matrix(state)
	var choice := NpcFitnessDecision.choose_action(
		actor_id,
		members,
		matrix,
		Callable(self, "_comparison_relationship_get"),
		40.0,
		35.0,
		int(state.get("turn", 1)),
		str(actor.get("npc_consciousness_origin_id", actor_id))
	)
	choice = _comparison_choose_available_action(state, actor_id, choice)
	_apply_npc_choice(state, actor_id, choice, matrix)


func _comparison_choose_available_action(state: Dictionary, actor_id: String, choice: Dictionary) -> Dictionary:
	var action_type := str(choice.get("type", "rest"))
	if action_type == "copy_consciousness" or action_type == "transfer":
		if not str(state.get("kind", "")) == "consciousness":
			return {"type": "rest", "score": 0.0, "reason": "Current comparison is not a consciousness action"}
	if action_type == "recruit_outsider" and not _should_allow_outsider_action(state, actor_id):
		var alternatives := choice.get("alternatives", []) as Array
		for item in alternatives:
			var alternative := item as Dictionary
			if str(alternative.get("type", "rest")) != "recruit_outsider":
				return alternative
		return {"type": "rest", "score": 0.0, "reason": "No need to recruit outsiders yet"}
	return choice


func _should_allow_outsider_action(state: Dictionary, actor_id: String) -> bool:
	var members := state["members"] as Dictionary
	if str(state.get("kind", "")) == "resource" and _has_tech(state, "tech_environmental_adaptation"):
		return true
	if _eligible_pairs_for_actor(state, actor_id).size() > 0:
		return false
	var outsider_count := 0
	for item in members.values():
		if bool((item as Dictionary).get("is_outsider", false)):
			outsider_count += 1
	return outsider_count < 2


func _eligible_pairs_for_actor(state: Dictionary, actor_id: String) -> Array[String]:
	var result: Array[String] = []
	var members := state["members"] as Dictionary
	if not members.has(actor_id):
		return result
	var actor := members[actor_id] as Dictionary
	if not _can_reproduce(state, actor) or not bool(actor.get("alive", true)):
		return result
	for key in members.keys():
		var mate_id := str(key)
		if mate_id == actor_id:
			continue
		var mate := members[mate_id] as Dictionary
		if not _can_reproduce(state, mate) or not bool(mate.get("alive", true)):
			continue
		var actor_sex := str(actor.get("sex", "U"))
		var mate_sex := str(mate.get("sex", "U"))
		if actor_sex != "U" and mate_sex != "U" and actor_sex == mate_sex:
			continue
		result.append(mate_id)
	return result


func _apply_npc_choice(state: Dictionary, actor_id: String, choice: Dictionary, matrix: Dictionary) -> void:
	var members := state["members"] as Dictionary
	if not members.has(actor_id):
		return
	var actor := members[actor_id] as Dictionary
	var action_type := str(choice.get("type", "rest"))
	var target_id := str(choice.get("target_id", ""))
	match action_type:
		"self_care":
			actor["energy"] = maxf(0.0, float(actor.get("energy", 0.0)) - NpcFitnessDecision.HELP_ENERGY_COST)
			actor["health"] = clampf(float(actor.get("health", 1.0)) + 0.10, 0.0, 1.0)
			members[actor_id] = actor
			_log_state(state, "%s preserved themselves." % str(actor.get("name", actor_id)))
		"help":
			if members.has(target_id):
				var target := members[target_id] as Dictionary
				actor["energy"] = maxf(0.0, float(actor.get("energy", 0.0)) - NpcFitnessDecision.HELP_ENERGY_COST)
				target["health"] = clampf(float(target.get("health", 1.0)) + 0.08, 0.0, 1.0)
				members[actor_id] = actor
				members[target_id] = target
				_log_state(state, "%s cared for %s." % [str(actor.get("name", actor_id)), str(target.get("name", target_id))])
		"reproduce":
			if _try_reproduce_pair(state, actor_id, target_id, float(choice.get("child_inbreeding", 0.0))):
				return
		"recruit_outsider":
			_try_recruit_outsider_for_actor(state, actor_id)
		"transfer":
			_try_consciousness_action(state)
		_:
			actor["energy"] = float(actor.get("energy", 0.0)) + 4.0
			members[actor_id] = actor


func _comparison_relationship_matrix(state: Dictionary) -> Dictionary:
	var members := state["members"] as Dictionary
	var matrix: Dictionary = {}
	var cache: Dictionary = {}
	var ids := members.keys()
	for i in range(ids.size()):
		var a_id := str(ids[i])
		var a_shares := _comparison_ancestor_shares(state, a_id, cache, {})
		for j in range(i, ids.size()):
			var b_id := str(ids[j])
			var b_shares := _comparison_ancestor_shares(state, b_id, cache, {})
			var relationship := 0.0
			for ancestor_key in a_shares.keys():
				var ancestor_id := str(ancestor_key)
				relationship += float(a_shares[ancestor_id]) * float(b_shares.get(ancestor_id, 0.0))
			_set_comparison_relationship(matrix, a_id, b_id, clampf(relationship, 0.0, 1.0))
	return matrix


func _comparison_ancestor_shares(state: Dictionary, id: String, cache: Dictionary, visiting: Dictionary) -> Dictionary:
	if cache.has(id):
		return (cache[id] as Dictionary).duplicate(true)
	var members := state["members"] as Dictionary
	if id.is_empty() or not members.has(id) or visiting.has(id):
		return {}
	visiting[id] = true
	var member := members[id] as Dictionary
	var shares: Dictionary = {id: 1.0}
	var contributions := member.get("gene_contributions", []) as Array
	if not contributions.is_empty():
		for contribution_item in contributions:
			var contribution := contribution_item as Dictionary
			var contributor_id := str(contribution.get("id", ""))
			var share := clampf(float(contribution.get("share", 0.0)), 0.0, 1.0)
			if contributor_id.is_empty() or share <= 0.0:
				continue
			var parent_shares := _comparison_ancestor_shares(state, contributor_id, cache, visiting)
			for ancestor_key in parent_shares.keys():
				var ancestor_id := str(ancestor_key)
				shares[ancestor_id] = float(shares.get(ancestor_id, 0.0)) + float(parent_shares[ancestor_id]) * share
	else:
		for parent_field in ["father", "mother"]:
			var parent_id := str(member.get(parent_field, ""))
			if parent_id.is_empty():
				continue
			var parent_shares := _comparison_ancestor_shares(state, parent_id, cache, visiting)
			for ancestor_key in parent_shares.keys():
				var ancestor_id := str(ancestor_key)
				shares[ancestor_id] = float(shares.get(ancestor_id, 0.0)) + float(parent_shares[ancestor_id]) * 0.5
	visiting.erase(id)
	cache[id] = shares.duplicate(true)
	return shares


func _shared_parent_relationship(a: Dictionary, b: Dictionary) -> float:
	var score := 0.0
	for parent_field in ["father", "mother"]:
		var parent_id := str(a.get(parent_field, ""))
		if not parent_id.is_empty() and parent_id == str(b.get(parent_field, "")):
			score += 0.25
	return score


func _set_comparison_relationship(matrix: Dictionary, a_id: String, b_id: String, value: float) -> void:
	if a_id.is_empty() or b_id.is_empty():
		return
	matrix[a_id + "|" + b_id] = value
	matrix[b_id + "|" + a_id] = value


func _comparison_relationship_get(matrix: Dictionary, a_id: String, b_id: String) -> float:
	if a_id == b_id:
		return 1.0
	return float(matrix.get(a_id + "|" + b_id, 0.0))


func _try_reproduce(state: Dictionary) -> bool:
	var pair := _best_reproduction_pair(state)
	if pair.is_empty():
		_log_state(state, "No suitable pair; waiting or accepting outsiders.")
		return false
	return _try_reproduce_pair(state, str(pair[0]), str(pair[1]), -1.0)


func _try_reproduce_pair(state: Dictionary, a_id: String, b_id: String, forced_inbreeding: float = -1.0) -> bool:
	var members := state["members"] as Dictionary
	if not members.has(a_id) or not members.has(b_id):
		return false
	var a := members[a_id] as Dictionary
	var b := members[b_id] as Dictionary
	if not bool(a.get("alive", true)) or not bool(b.get("alive", true)):
		return false
	if not _can_reproduce(state, a) or not _can_reproduce(state, b):
		_log_state(state, "Pairing failed: age or fertility requirements not met.")
		return false
	var cost := _reproduction_cost(state)
	if float(a.get("energy", 0.0)) < cost or float(b.get("energy", 0.0)) < cost:
		_log_state(state, "Pairing failed: insufficient resources.")
		return false
	var gen := maxi(int(a.get("generation", 1)), int(b.get("generation", 1))) + 1
	var order := _generation_count(state, gen) + 1
	var inbreeding := 0.16 if str(state.get("kind", "")) == "inbreeding" else 0.02
	if forced_inbreeding >= 0.0:
		inbreeding = forced_inbreeding
	if str(a.get("father", "")) == str(b.get("father", "")) and not str(a.get("father", "")).is_empty():
		inbreeding = maxf(inbreeding, 0.18)
	if bool(a.get("is_outsider", false)) or bool(b.get("is_outsider", false)):
		inbreeding = minf(inbreeding, 0.01)
	var probability := _comparison_reproduction_probability(state, a, b, inbreeding, 40.0)
	if randf() > probability:
		a["energy"] = float(a.get("energy", 0.0)) - cost
		b["energy"] = float(b.get("energy", 0.0)) - cost
		members[a_id] = a
		members[b_id] = b
		_log_state(state, "%s and %s attempted reproduction unsuccessfully (%s%% chance)." % [
			str(a.get("name", a_id)),
			str(b.get("name", b_id)),
			_fmt(probability * 100.0),
		])
		return false
	a["energy"] = float(a.get("energy", 0.0)) - cost
	b["energy"] = float(b.get("energy", 0.0)) - cost
	members[a_id] = a
	members[b_id] = b
	var birth_profile := _comparison_inherited_birth_body_profile(state, a, b, inbreeding)
	var roles := _parent_roles(a_id, a, b_id, b)
	var child_id := _add_member(state, "Offspring %d" % order, "M" if order % 2 == 1 else "F", gen, order, 0, float(birth_profile["health"]), float(birth_profile["fertility"]), float(birth_profile["energy"]), str(roles.get("father", "")), str(roles.get("mother", "")))
	var child := members[child_id] as Dictionary
	child["x"] = (float(a.get("x", 0.0)) + float(b.get("x", 0.0))) * 0.5
	child["y"] = maxf(float(a.get("y", 0.0)), float(b.get("y", 0.0))) + 230.0
	child["own_inbreeding"] = inbreeding
	child["strategy_gene"] = birth_profile["strategy_gene"]
	child = FitnessGameRules.ensure_member_state(child)
	members[child_id] = child
	_log_state(state, "Born %s: health %d%%, fertility %d%%." % [str((members[child_id] as Dictionary).get("name", child_id)), roundi(float(birth_profile["health"]) * 100.0), roundi(float(birth_profile["fertility"]) * 100.0)])
	return true


func _eligible_pairs(state: Dictionary) -> Array[Array]:
	var pairs: Array[Array] = []
	var ids := (state["members"] as Dictionary).keys()
	for i in range(ids.size()):
		var a_id := str(ids[i])
		var a := (state["members"] as Dictionary)[a_id] as Dictionary
		if not _can_reproduce(state, a) or not bool(a.get("alive", true)):
			continue
		for j in range(i + 1, ids.size()):
			var b_id := str(ids[j])
			var b := (state["members"] as Dictionary)[b_id] as Dictionary
			if not _can_reproduce(state, b) or not bool(b.get("alive", true)):
				continue
			if str(a.get("sex", "U")) == str(b.get("sex", "U")):
				continue
			var cost := _reproduction_cost(state)
			if float(a.get("energy", 0.0)) < cost or float(b.get("energy", 0.0)) < cost:
				continue
			pairs.append([a_id, b_id])
	return pairs


func _best_reproduction_pair(state: Dictionary) -> Array:
	var best: Array = []
	var best_score := -INF
	for pair_item in _eligible_pairs(state):
		var pair := pair_item as Array
		var a := (state["members"] as Dictionary)[str(pair[0])] as Dictionary
		var b := (state["members"] as Dictionary)[str(pair[1])] as Dictionary
		var score := float(a.get("fertility", 0.0)) + float(b.get("fertility", 0.0))
		score += (float(a.get("health", 0.0)) + float(b.get("health", 0.0))) * 0.5
		score += minf(float(a.get("energy", 0.0)), float(b.get("energy", 0.0))) * 0.01
		if bool(a.get("is_outsider", false)) or bool(b.get("is_outsider", false)):
			score += 0.12
		if score > best_score:
			best_score = score
			best = pair
	return best


func _parent_roles(a_id: String, a: Dictionary, b_id: String, b: Dictionary) -> Dictionary:
	if str(a.get("sex", "U")) == "M":
		return {"father": a_id, "mother": b_id}
	if str(b.get("sex", "U")) == "M":
		return {"father": b_id, "mother": a_id}
	return {"father": a_id, "mother": b_id}


func _try_recruit_outsider(state: Dictionary) -> bool:
	var cost := FitnessGameRules.outsider_energy_cost(int(state.get("turn", 1)))
	if _has_tech(state, "tech_environmental_adaptation"):
		cost *= 0.5
	var payer_id := _best_outsider_payer(state, cost)
	if payer_id.is_empty():
		return false
	return _try_recruit_outsider_for_actor(state, payer_id, cost)


func _try_recruit_outsider_for_actor(state: Dictionary, payer_id: String, forced_cost: float = -1.0) -> bool:
	if payer_id.is_empty() or not (state["members"] as Dictionary).has(payer_id):
		return false
	var cost := forced_cost if forced_cost >= 0.0 else FitnessGameRules.outsider_energy_cost(int(state.get("turn", 1)))
	if forced_cost < 0.0 and _has_tech(state, "tech_environmental_adaptation"):
		cost *= 0.5
	var members := state["members"] as Dictionary
	var payer := members[payer_id] as Dictionary
	if not bool(payer.get("alive", true)) or float(payer.get("energy", 0.0)) < cost:
		return false
	payer["energy"] = maxf(0.0, float(payer.get("energy", 0.0)) - cost)
	members[payer_id] = payer
	var sex := "F" if str(payer.get("sex", "U")) == "M" else "M"
	var gen := maxi(1, int(payer.get("generation", 1)))
	var order := _generation_count(state, gen) + 1
	var profile := FitnessGameRules.random_independent_body_profile()
	var age := FitnessGameRules.random_outsider_age(int(payer.get("age", 29)))
	var id := _add_member(state, "Outsider %d" % order, sex, gen, order, age, float(profile["health"]), float(profile["fertility"]), float(profile["energy"]), "", "")
	var outsider := members[id] as Dictionary
	outsider["is_outsider"] = true
	outsider["population_origin"] = "introduced"
	outsider["strategy_gene"] = profile["strategy_gene"]
	outsider["x"] = float(payer.get("x", 0.0)) + 260.0
	outsider["y"] = float(payer.get("y", 0.0))
	members[id] = FitnessGameRules.ensure_member_state(outsider)
	_log_state(state, "%s accepted outsider %s." % [str(payer.get("name", payer_id)), str(outsider.get("name", id))])
	return true


func _best_outsider_payer(state: Dictionary, cost: float) -> String:
	var best_id := ""
	var best_energy := cost
	for key in (state["members"] as Dictionary).keys():
		var id := str(key)
		var member := (state["members"] as Dictionary)[id] as Dictionary
		if not bool(member.get("alive", true)):
			continue
		var energy := float(member.get("energy", 0.0))
		if energy >= best_energy:
			best_energy = energy
			best_id = id
	return best_id


func _can_reproduce(state: Dictionary, member: Dictionary) -> bool:
	var age := int(member.get("age", 0))
	if bool(member.get("alive", true)) and age >= 16 and age <= 48 and float(member.get("fertility", 1.0)) >= 0.35:
		return true
	return bool(member.get("alive", true)) and _has_tech(state, "tech_external_gestation") and age <= 62 and float(member.get("fertility", 1.0)) >= 0.25


func _reproduction_cost(state: Dictionary) -> float:
	var cost := 22.0
	if _has_tech(state, "tech_embryo_craft"):
		cost *= 0.5
	if _has_tech(state, "tech_external_gestation"):
		cost *= 0.5
	return cost


func _comparison_reproduction_probability(state: Dictionary, parent_a: Dictionary, parent_b: Dictionary, child_inbreeding: float, reproduction_allocation: float) -> float:
	if not _can_reproduce(state, parent_a) or not _can_reproduce(state, parent_b):
		return 0.0
	var health := minf(float(parent_a.get("health", 1.0)), float(parent_b.get("health", 1.0)))
	var fertility := minf(float(parent_a.get("fertility", 1.0)), float(parent_b.get("fertility", 1.0)))
	var allocation_factor := 0.28 + FitnessGameRules.reproduction_bonus(reproduction_allocation)
	var inbreeding_pressure := 2.4
	if _has_tech(state, "tech_gamete_engineering"):
		inbreeding_pressure *= 0.5
	if _has_tech(state, "tech_genetic_direction_control"):
		inbreeding_pressure *= 0.5
	var probability := allocation_factor * health * fertility * exp(-inbreeding_pressure * maxf(0.0, child_inbreeding))
	if _has_tech(state, "tech_embryo_craft"):
		probability *= 2.0
	if _has_tech(state, "tech_external_gestation"):
		probability *= 2.0
	return clampf(probability, 0.02, 0.98)


func _comparison_inherited_birth_body_profile(state: Dictionary, parent_a: Dictionary, parent_b: Dictionary, child_inbreeding: float) -> Dictionary:
	var parent_health := (clampf(float(parent_a.get("health", 1.0)), 0.0, 1.0) + clampf(float(parent_b.get("health", 1.0)), 0.0, 1.0)) * 0.5
	var parent_fertility := (clampf(float(parent_a.get("fertility", 1.0)), 0.0, 1.0) + clampf(float(parent_b.get("fertility", 1.0)), 0.0, 1.0)) * 0.5
	var base_health := 0.65 + parent_health * 0.35
	var base_fertility := 0.65 + parent_fertility * 0.35
	var health_penalty := 0.45
	var fertility_penalty := 0.65
	var minimum_health := 0.55
	var minimum_fertility := 0.45
	var health_noise := 0.04
	var fertility_noise := 0.05
	if _has_tech(state, "tech_developmental_shaping"):
		minimum_health = 0.80
		minimum_fertility = 0.75
	if _has_tech(state, "tech_embryo_craft"):
		minimum_health = maxf(minimum_health, 0.85)
		minimum_fertility = maxf(minimum_fertility, 0.80)
		health_noise *= 0.5
		fertility_noise *= 0.5
	if _has_tech(state, "tech_gamete_engineering"):
		health_penalty *= 0.5
		fertility_penalty *= 0.5
	if _has_tech(state, "tech_genetic_direction_control"):
		health_penalty *= 0.5
		fertility_penalty *= 0.5
		health_noise *= 0.5
		fertility_noise *= 0.5
	return {
		"health": clampf(base_health - child_inbreeding * health_penalty + randf_range(-health_noise, health_noise), minimum_health, 1.0),
		"fertility": clampf(base_fertility - child_inbreeding * fertility_penalty + randf_range(-fertility_noise, fertility_noise), minimum_fertility, 1.0),
		"energy": clampf((randf_range(18.0, 28.0) + randf_range(18.0, 28.0) + 23.0) / 3.0, 12.0, 35.0),
		"strategy_gene": _comparison_inherit_strategy_gene(state, parent_a, parent_b),
	}


func _comparison_inherit_strategy_gene(state: Dictionary, parent_a: Dictionary, parent_b: Dictionary) -> Dictionary:
	var gene_a := FitnessGameRules.normalize_strategy_gene(parent_a.get("strategy_gene", {}))
	var gene_b := FitnessGameRules.normalize_strategy_gene(parent_b.get("strategy_gene", {}))
	var mutation := 0.08
	if _has_tech(state, "tech_genetic_direction_control"):
		mutation *= 0.5
	if _has_tech(state, "tech_parental_recombination"):
		mutation *= 0.5
	var child := {}
	for key in FitnessGameRules.STRATEGY_KEYS:
		var parent_mean := (float(gene_a[key]) + float(gene_b[key])) * 0.5
		child[key] = clampf(parent_mean + randf_range(-mutation, mutation), FitnessGameRules.STRATEGY_MIN, FitnessGameRules.STRATEGY_MAX)
	return child


func _try_gene_share_birth(state: Dictionary) -> void:
	var members := state["members"] as Dictionary
	if bool(state.get("active", false)):
		var child_id := _add_member(state, "Shareholding Offspring", "F", 2, 1, 0, 0.92, 0.86, 22.0, "", "")
		var child := members[child_id] as Dictionary
		child["gene_contributions"] = [
			{"id": "i_1", "share": 0.40, "label": "40%"},
			{"id": "i_2", "share": 0.30, "label": "30%"},
			{"id": "i_3", "share": 0.20, "label": "20%"},
			{"id": "i_4", "share": 0.10, "label": "10%"},
		]
		members[child_id] = child
		_log_state(state, "Parental Recombination active: shareholding offspring generated.")
	else:
		_add_member(state, "Ordinary Offspring", "F", 2, 1, 0, 0.84, 0.76, 20.0, "i_1", "i_2")
		_log_state(state, "Parental Recombination off: only ordinary two-parent offspring possible.")


func _try_consciousness_action(state: Dictionary) -> void:
	var members := state["members"] as Dictionary
	if not bool(state.get("active", false)):
		_log_state(state, "Consciousness action failed: cost / interface requirements not met.")
		return
	if selected_technology_id == "tech_consciousness_migration":
		var donor := members["i_1"] as Dictionary
		var recipient := members["i_2"] as Dictionary
		donor["alive"] = false
		donor["health"] = 0.0
		recipient["controller"] = "i_1"
		recipient["name"] = "New Protagonist Body"
		members["i_1"] = donor
		members["i_2"] = recipient
		_log_state(state, "Consciousness migration succeeded: original body died, new body in control.")
	else:
		var target := members["i_2"] as Dictionary
		target["controller"] = "i_1"
		members["i_2"] = target
		_log_state(state, "Consciousness copy succeeded: candidate recipient joins the same consciousness faction.")


func _generation_count(state: Dictionary, generation: int) -> int:
	var count := 0
	for item in (state["members"] as Dictionary).values():
		if int((item as Dictionary).get("generation", 1)) == generation:
			count += 1
	return count


func _render_all() -> void:
	_render_side(left_state, left_board, left_content, left_graph, left_cards, left_summary_lbl, left_log, "left")
	_render_side(right_state, right_board, right_content, right_graph, right_cards, right_summary_lbl, right_log, "right")


func _render_side(state: Dictionary, board: Control, content: Control, graph: FamilyTreeView, card_store: Array[Control], summary: Label, log_box: RichTextLabel, side: String) -> void:
	for card in card_store:
		if card != null:
			card.queue_free()
	card_store.clear()
	var centers: Dictionary = {}
	var anchors: Dictionary = {}
	var links: Array = []
	var families: Dictionary = {}
	var gene_links: Array = []
	for key in (state["members"] as Dictionary).keys():
		var id := str(key)
		var member := (state["members"] as Dictionary)[id] as Dictionary
		var pos := Vector2(float(member.get("x", 0.0)), float(member.get("y", 0.0)))
		var center := pos + NODE_SIZE * 0.5
		centers[id] = center
		anchors[id] = {
			"center": center,
			"top": pos + Vector2(NODE_SIZE.x * 0.5, 0.0),
			"bottom": pos + Vector2(NODE_SIZE.x * 0.5, NODE_SIZE.y),
			"left": pos + Vector2(0.0, NODE_SIZE.y * 0.5),
			"right": pos + Vector2(NODE_SIZE.x, NODE_SIZE.y * 0.5),
		}
		var father := str(member.get("father", ""))
		var mother := str(member.get("mother", ""))
		if not father.is_empty():
			links.append({"from": father, "to": id})
		if not mother.is_empty():
			links.append({"from": mother, "to": id})
		if not father.is_empty() or not mother.is_empty():
			var fam_key := father + "|" + mother
			if not families.has(fam_key):
				families[fam_key] = {"father": father, "mother": mother, "children": []}
			var fam := families[fam_key] as Dictionary
			var children := fam["children"] as Array
			children.append(id)
			fam["children"] = children
			families[fam_key] = fam
		for contribution_item in member.get("gene_contributions", []) as Array:
			var contribution := contribution_item as Dictionary
			gene_links.append({
				"from": str(contribution.get("id", "")),
				"to": id,
				"share": float(contribution.get("share", 0.0)),
				"label": str(contribution.get("label", "")),
			})
	graph.set_graph(links, centers, families.values(), anchors, {}, gene_links)
	for key in (state["members"] as Dictionary).keys():
		var member := (state["members"] as Dictionary)[str(key)] as Dictionary
		var card := _member_card(member)
		card.position = Vector2(float(member.get("x", 0.0)), float(member.get("y", 0.0)))
		content.add_child(card)
		card_store.append(card)
	_update_content_size(content, state)
	if not bool(user_adjusted_view.get(side, false)):
		_fit_side_to_board(side, state)
	else:
		_apply_side_transform(side)
	summary.text = _summary_text(state)
	log_box.text = "\n".join(PackedStringArray(state.get("events", []) as Array))
	log_box.scroll_to_line(maxi(0, log_box.get_line_count() - 1))


func _on_comparison_board_gui_input(event: InputEvent, board: Control) -> void:
	if board == left_board:
		active_view_side = "left"
	elif board == right_board:
		active_view_side = "right"
	board.grab_focus()
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed:
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_side_at(active_view_side, 1.12, mb.position)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_side_at(active_view_side, 0.892857, mb.position)
			accept_event()


func _process_view_keyboard(delta: float) -> void:
	if not visible:
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		dir.y += 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		dir.y -= 1.0
	if dir == Vector2.ZERO:
		return
	var zoom := left_view_zoom if active_view_side == "left" else right_view_zoom
	_set_side_pan(active_view_side, _get_side_pan(active_view_side) + dir.normalized() * view_keyboard_pan_speed * delta * maxf(0.55, zoom))
	user_adjusted_view[active_view_side] = true
	_apply_side_transform(active_view_side)


func _zoom_side_at(side: String, factor: float, mouse_pos: Vector2) -> void:
	var zoom := _get_side_zoom(side)
	var pan := _get_side_pan(side)
	var before := (mouse_pos - pan) / zoom
	zoom = clampf(zoom * factor, 0.08, 3.2)
	pan = mouse_pos - before * zoom
	_set_side_zoom(side, zoom)
	_set_side_pan(side, pan)
	user_adjusted_view[side] = true
	_apply_side_transform(side)


func _fit_side_to_board(side: String, state: Dictionary) -> void:
	var board := left_board if side == "left" else right_board
	if board == null or board.size.x <= 1.0 or board.size.y <= 1.0:
		return
	var bounds := _state_bounds(state)
	if bounds.size.x <= 1.0 or bounds.size.y <= 1.0:
		return
	var margin := 56.0
	var zoom_x := (board.size.x - margin * 2.0) / bounds.size.x
	var zoom_y := (board.size.y - margin * 2.0) / bounds.size.y
	var zoom := clampf(minf(zoom_x, zoom_y), 0.08, 2.2)
	var pan := board.size * 0.5 - bounds.get_center() * zoom
	_set_side_zoom(side, zoom)
	_set_side_pan(side, pan)
	_apply_side_transform(side)


func _apply_side_transform(side: String) -> void:
	var content := left_content if side == "left" else right_content
	if content == null:
		return
	var zoom := _get_side_zoom(side)
	content.scale = Vector2(zoom, zoom)
	content.position = _get_side_pan(side)


func _get_side_zoom(side: String) -> float:
	return left_view_zoom if side == "left" else right_view_zoom


func _set_side_zoom(side: String, zoom: float) -> void:
	if side == "left":
		left_view_zoom = zoom
	else:
		right_view_zoom = zoom


func _get_side_pan(side: String) -> Vector2:
	return left_view_pan if side == "left" else right_view_pan


func _set_side_pan(side: String, pan: Vector2) -> void:
	if side == "left":
		left_view_pan = pan
	else:
		right_view_pan = pan


func _state_bounds(state: Dictionary) -> Rect2:
	var bounds := Rect2()
	var first := true
	for item in (state.get("members", {}) as Dictionary).values():
		var member := item as Dictionary
		var rect := Rect2(
			Vector2(float(member.get("x", 0.0)), float(member.get("y", 0.0))),
			NODE_SIZE
		).grow(44.0)
		if first:
			bounds = rect
			first = false
		else:
			bounds = bounds.merge(rect)
	if first:
		return Rect2(Vector2.ZERO, Vector2(100.0, 100.0))
	return bounds


func _update_content_size(content: Control, state: Dictionary) -> void:
	if content == null:
		return
	var bounds := _state_bounds(state)
	var next_size := Vector2(
		maxf(3000.0, bounds.position.x + bounds.size.x + 400.0),
		maxf(2200.0, bounds.position.y + bounds.size.y + 400.0)
	)
	content.size = next_size
	content.custom_minimum_size = next_size


func _member_card(member: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size = NODE_SIZE
	panel.custom_minimum_size = NODE_SIZE
	var alive := bool(member.get("alive", true))
	var sex := str(member.get("sex", "U"))
	var bg := Color(0.12, 0.32, 0.62, 0.96) if sex == "M" else Color(0.68, 0.24, 0.48, 0.96)
	if not alive:
		bg = Color(0.18, 0.18, 0.22, 0.92)
	var border := Color(1.0, 0.25, 0.18, 0.95) if str(member.get("controller", "")) == "i_1" and str(member.get("id", "")) != "i_1" else Color(0.42, 0.70, 1.0, 0.95)
	panel.add_theme_stylebox_override("panel", _style(bg, border, 2, 10))
	var label := _label(_member_text(member), 15, Color(0.94, 0.96, 1.0))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	return panel


func _member_text(member: Dictionary) -> String:
	return "%s\nAge %d | %s\nResources %s\nHealth %d%% | Fertility %d%%" % [
		str(member.get("name", member.get("id", ""))),
		int(member.get("age", 0)),
		"Alive" if bool(member.get("alive", true)) else "Dead",
		_fmt(float(member.get("energy", 0.0))),
		roundi(float(member.get("health", 0.0)) * 100.0),
		roundi(float(member.get("fertility", 0.0)) * 100.0),
	]


func _summary_text(state: Dictionary) -> String:
	var alive := 0
	var total_health := 0.0
	for item in (state["members"] as Dictionary).values():
		var member := item as Dictionary
		if bool(member.get("alive", true)):
			alive += 1
			total_health += float(member.get("health", 0.0))
	var protagonist_id := _state_protagonist_id(state)
	var protagonist := ((state["members"] as Dictionary).get(protagonist_id, {}) as Dictionary)
	var children := _state_children_of(state, protagonist_id)
	var child_health := _average_member_field(state, children, "health")
	var child_fertility := _average_member_field(state, children, "fertility")
	var fitness := float(state.get("protagonist_fitness", _state_fitness(state, protagonist_id)))
	return "Turn %d | Alive %d/%d | Protagonist fitness %s | Protagonist age %d resources %s health %d%% | Offspring %d health %d%% fertility %d%% | Avg health %d%% | Avg resources %s\n%s" % [
		int(state.get("turn", 0)),
		alive,
		(state["members"] as Dictionary).size(),
		_fmt(fitness),
		int(protagonist.get("age", 0)),
		_fmt(float(protagonist.get("energy", 0.0))),
		roundi(float(protagonist.get("health", 0.0)) * 100.0),
		children.size(),
		roundi(child_health * 100.0),
		roundi(child_fertility * 100.0),
		roundi(total_health / float(maxi(1, alive)) * 100.0),
		_fmt(_average_energy(state)),
		_key_info_text(state),
	]


func _state_protagonist_id(state: Dictionary) -> String:
	var members := state.get("members", {}) as Dictionary
	var protagonist_id := str(state.get("protagonist_id", ""))
	if not protagonist_id.is_empty() and members.has(protagonist_id):
		return protagonist_id
	for key in members.keys():
		return str(key)
	return ""


func _state_children_of(state: Dictionary, parent_id: String) -> Array[String]:
	var result: Array[String] = []
	if parent_id.is_empty():
		return result
	for key in (state.get("members", {}) as Dictionary).keys():
		var id := str(key)
		var member := (state["members"] as Dictionary)[id] as Dictionary
		if str(member.get("father", "")) == parent_id or str(member.get("mother", "")) == parent_id:
			result.append(id)
			continue
		for item in member.get("gene_contributions", []) as Array:
			var contribution := item as Dictionary
			if str(contribution.get("id", "")) == parent_id:
				result.append(id)
				break
	return result


func _average_member_field(state: Dictionary, ids: Array[String], field: String) -> float:
	var total := 0.0
	var count := 0
	for id in ids:
		if not (state["members"] as Dictionary).has(id):
			continue
		var member := (state["members"] as Dictionary)[id] as Dictionary
		if not bool(member.get("alive", true)):
			continue
		total += float(member.get(field, 0.0))
		count += 1
	return total / float(maxi(1, count))


func _state_fitness(state: Dictionary, protagonist_id: String) -> float:
	if protagonist_id.is_empty() or not (state.get("members", {}) as Dictionary).has(protagonist_id):
		return 0.0
	var matrix := _comparison_relationship_matrix(state)
	var fitness := 0.0
	for key in (state["members"] as Dictionary).keys():
		var id := str(key)
		var member := (state["members"] as Dictionary)[id] as Dictionary
		if not bool(member.get("alive", true)):
			continue
		fitness += 1.0 if id == protagonist_id else maxf(0.0, _comparison_relationship_get(matrix, protagonist_id, id))
	return fitness


func _key_info_text(state: Dictionary) -> String:
	match str(state.get("kind", "")):
		"birth", "strategy", "inbreeding", "shares":
			return "Key: watch offspring count, offspring health / fertility, and fitness growth from kinship."
		"resource":
			return "Key: watch whether protagonist and offspring recover resources faster to support reproduction / treatment."
		"repair", "survival":
			return "Key: watch whether the protagonist and existing offspring lose less health and die less often."
		"consciousness":
			return "Key: watch whether the protagonist's consciousness can copy / migrate into younger, healthier bodies more easily."
		_:
			return "Key: watch whether protagonist fitness and offspring state pull apart between sides."


func _average_energy(state: Dictionary) -> float:
	var total := 0.0
	var count := 0
	for item in (state["members"] as Dictionary).values():
		var member := item as Dictionary
		if bool(member.get("alive", true)):
			total += float(member.get("energy", 0.0))
			count += 1
	return total / float(maxi(1, count))


func _log_state(state: Dictionary, message: String) -> void:
	var entries := state.get("events", []) as Array
	entries.append("Turn %d: %s" % [int(state.get("turn", 0)), message])
	while entries.size() > 8:
		entries.pop_front()
	state["events"] = entries


func _clear_box(box: BoxContainer, keep_first: int = 0) -> void:
	if box == null:
		return
	while box.get_child_count() > keep_first:
		var child := box.get_child(keep_first)
		box.remove_child(child)
		child.queue_free()


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, minimum: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = minimum
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
	button.add_theme_stylebox_override("normal", _style(Color(0.10, 0.12, 0.17, 0.96), Color(0.33, 0.40, 0.58, 0.88), 1, 8))
	button.add_theme_stylebox_override("hover", _style(Color(0.16, 0.19, 0.27, 0.98), Color(0.70, 0.82, 1.0, 1.0), 1, 8))
	button.add_theme_stylebox_override("pressed", _style(Color(0.12, 0.22, 0.16, 0.98), Color(0.42, 0.94, 0.52, 1.0), 2, 8))
	return button


func _panel_box(minimum: Vector2, bg: Color, border: Color = Color(0.28, 0.36, 0.54, 0.86)) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = minimum
	panel.add_theme_stylebox_override("panel", _style(bg, border, 1, 12))
	return panel


func _style(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _fmt(value: float) -> String:
	return ("%.2f" % value).rstrip("0").rstrip(".")
