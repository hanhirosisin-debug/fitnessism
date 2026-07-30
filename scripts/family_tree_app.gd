class_name FamilyTreeApp
extends Control

@export var menu_scene_path := ""

const FamilyTreeView = preload("res://scripts/components/family_tree_view.gd")
const ResearchTreeEditor = preload("res://scripts/components/research_tree_editor.gd")
const ResearchUnlockRegistry = preload("res://scripts/research_unlock_registry.gd")
const ResearchStoryArchive = preload("res://scripts/research_story_archive.gd")
const PopulationDotHotspot = preload("res://scripts/components/population_dot_hotspot.gd")
const IndividualStatusOverlay = preload("res://scripts/components/individual_status_overlay.gd")
const StrategyPlaneView = preload("res://scripts/components/strategy_plane_view.gd")
const PlayerInteractionScreen = preload("res://scripts/player_interaction_screen.gd")
const TechnologyComparisonScreen = preload("res://scripts/technology_comparison_screen.gd")
const OpeningChapterRules = preload("res://scripts/opening_chapter_rules.gd")
const OpeningCampaignCurriculum = preload("res://scripts/opening_campaign_curriculum.gd")
const CampaignSpine = preload("res://scripts/campaign_spine.gd")
const PopulationLayoutUtils = preload("res://scripts/population_layout_utils.gd")
const FitnessGameRules = preload("res://scripts/fitness_game_rules.gd")
const NpcFitnessDecision = preload("res://scripts/npc_fitness_decision.gd")
const ConsciousnessTransferRules = preload("res://scripts/consciousness_transfer_rules.gd")
const ConsciousnessInheritanceRules = preload("res://scripts/consciousness_inheritance_rules.gd")

const POPULATION_SAVE_PATH := "user://population_profiles.json"
const POPULATION_DOT_RADIUS := 12.0
const UI_MIN_FONT_SIZE := 26
const POPULATION_NODE_WIDTH := 260.0
const POPULATION_NODE_HEIGHT := 150.0
const POPULATION_NODE_HALF_WIDTH := POPULATION_NODE_WIDTH * 0.5
const POPULATION_NODE_HALF_HEIGHT := POPULATION_NODE_HEIGHT * 0.5
const POPULATION_LARGE_LAYOUT_THRESHOLD := 34
const POPULATION_LARGE_LAYOUT_X_GAP := 360.0
const POPULATION_LARGE_LAYOUT_Y_GAP := 340.0
const POPULATION_NODE_MENU_CREATE_PARENTS := 1
const POPULATION_NODE_MENU_RENAME := 2
const POPULATION_NODE_MENU_CREATE_FATHER := 3
const POPULATION_NODE_MENU_CREATE_MOTHER := 4
const POPULATION_NODE_MENU_CREATE_SPOUSE := 5
const POPULATION_NODE_MENU_CALCULATE_INBREEDING := 6
const POPULATION_NODE_MENU_CALCULATE_RELATIONSHIP := 7
const POPULATION_NODE_MENU_SET_PROTAGONIST := 8
const POPULATION_NODE_MENU_TRANSFER_CONSCIOUSNESS := 9
const POPULATION_NODE_MENU_SET_CONSCIOUSNESS_DONOR := 10
const POPULATION_NODE_MENU_COPY_DONOR_CONSCIOUSNESS := 11

var ui_scale := 1.0
var population_screen: Control
var research_tree_screen: Control
var player_interaction_screen: PlayerInteractionScreen
var technology_comparison_screen: TechnologyComparisonScreen
var player_desk_mode := "opening"
var research_tree_editor: ResearchTreeEditor
var research_show_all_btn: Button
var research_show_all_nodes := false
var research_explanation_lbl: Label
var research_selected_technology_id := ""
var research_effect_cache_signature := ""
var research_effect_cache_lookup: Dictionary = {}
var research_active_effect_ids: Dictionary = {}
var research_progress_cycles: Dictionary = {}
var research_effect_toggle_panel: PanelContainer
var research_effect_toggle_buttons: Dictionary = {}
var population_tree_view: FamilyTreeView
var population_desc_lbl: Label
var population_family_editor_panel: PanelContainer
var population_coefficient_row: HBoxContainer
var population_node_buttons: Dictionary = {}
var population_selected_id := ""
var population_name_edit: LineEdit
var population_sex_opt: OptionButton
var population_generation_opt: OptionButton
var population_age_spin: SpinBox
var population_father_opt: OptionButton
var population_mother_opt: OptionButton
var population_status_lbl: Label
var population_average_inbreeding_edit: LineEdit
var population_average_inbreeding := 0.0
var population_dragging_id := ""
var population_drag_offset := Vector2.ZERO
var population_drag_moved := false
var population_viewport: Control
var population_view_zoom := 1.0
var population_view_pan := Vector2(70.0, 16.0)
var population_view_pan_speed := 820.0
var population_pan_keys: Dictionary = {}
var population_link_dragging := false
var population_link_source_id := ""
var population_link_source_side := ""
var population_link_mouse_tree_pos := Vector2.ZERO
var population_child_spawn_dragging := false
var population_child_spawn_family_key := ""
var population_child_spawn_side := ""
var population_child_spawn_mouse_tree_pos := Vector2.ZERO
var population_manual_active_family_key := ""
var population_manual_family_guides: Dictionary = {}
var population_link_snap_radius := 72.0
var population_node_context_menu: PopupMenu
var population_node_context_target_id := ""
var acceptance_scenario_menu: PopupMenu
var player_desk_menu: PopupMenu
var population_rename_dialog: ConfirmationDialog
var population_rename_line_edit: LineEdit
var population_rename_target_id := ""
var population_back_btn: Button
var population_coefficient_mode := ""
var population_coefficient_base_id := ""
var population_coefficient_values: Dictionary = {}
var population_view_mode: Dictionary = {}
var desk_view_modes: Dictionary = {}
var population_view_values: Dictionary = {}
var population_view_toggle_panel: PanelContainer
var population_view_toggle_buttons: Dictionary = {}
var strategy_plane_view: StrategyPlaneView
var population_protagonist_id := ""
var population_protagonist_baseline_fitness := 0.0
var population_consciousness_donor_id := ""
var population_protagonist_name_lbl: Label
var population_fitness_lbl: Label
var population_fitness_baseline_lbl: Label
var population_fitness_delta_lbl: Label
var game_state: Dictionary = {}
var game_turn_lbl: Label
var game_action_points_lbl: Label
var game_energy_lbl: Label
var game_crisis_lbl: Label
var game_result_lbl: Label
var game_objective_lbl: Label
var game_objective_progress_lbl: Label
var game_objective_panel: PanelContainer
var game_selected_member_lbl: Label
var game_mate_opt: OptionButton
var game_reproduction_preview_lbl: Label
var game_intelligence_spin: SpinBox
var game_survival_spin: SpinBox
var game_reproduction_spin: SpinBox
var game_log: RichTextLabel
var game_start_btn: Button
var game_end_btn: Button
var game_restart_btn: Button
var game_auto_demo_btn: Button
var game_reproduce_btn: Button
var game_help_btn: Button
var game_outsider_btn: Button
var game_transfer_btn: Button
var game_next_turn_btn: Button
var game_allocation_title: Label
var game_mate_title: Label
var game_consciousness_title: Label
var game_fitness_panel: PanelContainer
var game_auto_demo_speed_slider: HSlider
var game_auto_demo_speed_lbl: Label
var game_auto_pause_btn: Button
var game_consciousness_lbl: Label
var game_turn_resolving := false
var curriculum_celebrate_busy := false
var player_desk_refresh_queued := false
var opening_pending_years := 0
var game_npc_active_id := ""
var game_npc_active_target_id := ""
var game_npc_active_action := ""
var game_npc_active_score := 0.0
var game_npc_playback_delay := 0.75
var game_auto_demo_running := false
var game_auto_demo_paused := false
var game_auto_demo_delay := 1.0
var game_auto_demo_speed := 1.0
var game_auto_last_step_ms := 0.0
var game_gene_shares_enabled := false
var game_consciousness_enabled := false
## Acceptance cheat: unlock stages, refill budget, allow negative resources, force reproduction success. Off by default.
var game_acceptance_cheat_enabled := false
var game_allow_negative_resource_spend_for_current_action := false
var game_forced_reproduction_actor_id := ""
var game_forced_reproduction_mate_id := ""
var game_last_created_child_id := ""
var game_defer_population_tree_refresh := false
var game_population_tree_refresh_pending := false
var game_member_inbreeding_dirty := true
var technology_comparison_simulation_mode := false
var population_layout_dirty_ids: Dictionary = {}
var population_local_layout_events := 0
var population_last_global_layout_turn := 0
var acceptance_scenario_index := -1
var acceptance_cheat_btn: Button

var individual_defs: Dictionary = {}
var current_individual_id := ""


func _ready() -> void:
	# The editor's embedded game window already owns the viewport. Forcing it to
	# fullscreen here produces a taller logical canvas than the visible frame.
	if not OS.has_feature("editor"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	game_state = FitnessGameRules.default_state()
	_build_population_screen()
	_build_research_tree_screen()
	_build_player_interaction_screen()
	_build_technology_comparison_screen()
	_initialize_population_baseline()
	_refresh_game_ui()
	# Default to opening desk (salvage table); no longer stop at pedigree pool first.
	_start_opening_chapter_desk()


func _S(bg: Color, bd: Color, bw: int, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = bd
	s.set_border_width_all(bw)
	s.set_corner_radius_all(r)
	return s


func _fs(n: Node, size: float) -> void:
	(n as Control).add_theme_font_size_override("font_size", maxi(roundi(size * ui_scale), UI_MIN_FONT_SIZE))


func _fc(n: Node, c: Color) -> void:
	(n as Control).add_theme_color_override("font_color", c)


func _lbl(text: String, size: float, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	_fs(l, size)
	_fc(l, col)
	return l


func _wlbl(text: String, size: float, col: Color) -> Label:
	var l := _lbl(text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _sep(n: Node, size: float) -> void:
	(n as BoxContainer).add_theme_constant_override("separation", roundi(size * ui_scale))


func _full(n: Control) -> void:
	n.set_anchors_preset(Control.PRESET_FULL_RECT)


func _make_screen() -> Control:
	var c := Control.new()
	_full(c)
	c.visible = false
	return c


func _make_back_btn(label: String) -> Button:
	var b := Button.new()
	b.text = label
	_fs(b, 19.0)
	_fc(b, Color(0.85, 0.85, 0.95))
	b.custom_minimum_size = Vector2(roundi(160.0 * ui_scale), roundi(56.0 * ui_scale))
	b.add_theme_stylebox_override("normal", _S(Color(0.10, 0.10, 0.16, 0.90), Color(0.50, 0.50, 0.65, 0.70), 1, 8))
	b.add_theme_stylebox_override("hover", _S(Color(0.16, 0.16, 0.24, 0.95), Color(0.65, 0.65, 0.85, 1.0), 1, 8))
	return b


func _make_body_toolbar_btn(label: String) -> Button:
	var b := Button.new()
	b.text = label
	_fs(b, 16.0)
	_fc(b, Color(0.92, 0.94, 0.98))
	b.custom_minimum_size = Vector2(roundi(150.0 * ui_scale), roundi(56.0 * ui_scale))
	b.add_theme_stylebox_override("normal", _S(Color(0.15, 0.18, 0.24, 0.96), Color(0.50, 0.56, 0.70, 0.86), 1, 10))
	b.add_theme_stylebox_override("hover", _S(Color(0.20, 0.24, 0.33, 0.98), Color(0.70, 0.78, 0.96, 1.0), 1, 10))
	return b


func _make_grid_toolbar_btn(label: String) -> Button:
	var b := Button.new()
	b.text = label
	_fs(b, 13.0)
	_fc(b, Color(0.92, 0.94, 0.98))
	b.custom_minimum_size = Vector2(roundi(120.0 * ui_scale), roundi(48.0 * ui_scale))
	b.add_theme_stylebox_override("normal", _S(Color(0.15, 0.18, 0.24, 0.96), Color(0.50, 0.56, 0.70, 0.86), 1, 8))
	b.add_theme_stylebox_override("hover", _S(Color(0.20, 0.24, 0.33, 0.98), Color(0.70, 0.78, 0.96, 1.0), 1, 8))
	return b


func _make_game_allocation_spin(label_text: String, initial_value: float, parent: VBoxContainer) -> SpinBox:
	var row := HBoxContainer.new()
	_sep(row, 8.0)
	parent.add_child(row)
	var label := _lbl(label_text, 14.0, Color(0.78, 0.82, 0.90))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var spin := SpinBox.new()
	spin.min_value = 0.0
	spin.max_value = 100.0
	spin.step = 5.0
	spin.value = initial_value
	spin.custom_minimum_size = Vector2(130.0 * ui_scale, 54.0 * ui_scale)
	row.add_child(spin)
	return spin


func _build_objective_overlay(parent: Control) -> void:
	game_objective_panel = PanelContainer.new()
	game_objective_panel.name = "ObjectiveOverlay"
	game_objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_objective_panel.z_index = 300
	game_objective_panel.position = Vector2(34.0, 470.0)
	game_objective_panel.size = Vector2(390.0, 120.0)
	game_objective_panel.custom_minimum_size = Vector2(390.0, 0.0)
	game_objective_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	game_objective_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var panel_style := _S(Color(0.055, 0.065, 0.105, 0.93), Color(1.0, 0.78, 0.25, 0.92), 2, 14)
	panel_style.content_margin_left = 12.0
	panel_style.content_margin_right = 12.0
	panel_style.content_margin_top = 9.0
	panel_style.content_margin_bottom = 9.0
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	panel_style.shadow_size = 10
	game_objective_panel.add_theme_stylebox_override("panel", panel_style)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(360.0, 0.0)
	box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_sep(box, 5.0)
	game_objective_panel.add_child(box)
	var header := _lbl("Now", 17.0, Color(1.0, 0.84, 0.38))
	box.add_child(header)
	game_objective_lbl = _wlbl("Select protagonist to start game", 15.0, Color(0.98, 0.93, 0.78))
	game_objective_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	game_objective_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(game_objective_lbl)
	game_objective_progress_lbl = _wlbl("Objective progress: 0/5", 13.0, Color(0.76, 0.84, 0.96))
	game_objective_progress_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	game_objective_progress_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(game_objective_progress_lbl)
	parent.add_child(game_objective_panel)


func _build_campaign_side_panel(fitness_box: VBoxContainer) -> void:
	fitness_box.add_child(_lbl("Desk & Pool", 16.0, Color(1.0, 0.84, 0.38)))
	game_result_lbl = _wlbl("Right-click to pick protagonist → Start. Desk items arrive gradually.", 13.0, Color(0.82, 0.86, 0.94))
	game_result_lbl.custom_minimum_size = Vector2(300.0 * ui_scale, 0.0)
	fitness_box.add_child(game_result_lbl)
	game_turn_lbl = _lbl("Turn: —", 14.0, Color(0.78, 0.84, 0.94))
	fitness_box.add_child(game_turn_lbl)
	game_action_points_lbl = _lbl("Action points: —", 14.0, Color(0.78, 0.84, 0.94))
	fitness_box.add_child(game_action_points_lbl)
	game_energy_lbl = _lbl("Resources: —", 14.0, Color(0.78, 0.84, 0.94))
	fitness_box.add_child(game_energy_lbl)
	game_crisis_lbl = _lbl("Inbreeding crisis: —", 14.0, Color(0.95, 0.72, 0.55))
	fitness_box.add_child(game_crisis_lbl)
	game_selected_member_lbl = _lbl("Selected: none", 13.0, Color(0.74, 0.80, 0.90))
	fitness_box.add_child(game_selected_member_lbl)
	population_protagonist_name_lbl = _lbl("Protagonist: none", 13.0, Color(0.86, 0.90, 0.96))
	fitness_box.add_child(population_protagonist_name_lbl)
	population_fitness_lbl = _lbl("Fitness: —", 13.0, Color(0.78, 0.90, 0.78))
	fitness_box.add_child(population_fitness_lbl)
	population_fitness_baseline_lbl = _lbl("Baseline: —", 12.0, Color(0.68, 0.74, 0.84))
	fitness_box.add_child(population_fitness_baseline_lbl)
	population_fitness_delta_lbl = _lbl("Change: —", 12.0, Color(0.68, 0.74, 0.84))
	fitness_box.add_child(population_fitness_delta_lbl)

	var start_row := HBoxContainer.new()
	_sep(start_row, 8.0)
	fitness_box.add_child(start_row)
	game_start_btn = _make_body_toolbar_btn("Start Game")
	game_start_btn.pressed.connect(_game_start)
	start_row.add_child(game_start_btn)
	game_next_turn_btn = _make_body_toolbar_btn("Advance 5 Years")
	game_next_turn_btn.pressed.connect(_on_campaign_next_turn_pressed)
	start_row.add_child(game_next_turn_btn)

	var life_row := HBoxContainer.new()
	_sep(life_row, 8.0)
	fitness_box.add_child(life_row)
	game_help_btn = _make_body_toolbar_btn("Help Selected")
	game_help_btn.pressed.connect(_game_help_selected_member)
	life_row.add_child(game_help_btn)
	game_end_btn = _make_body_toolbar_btn("End")
	game_end_btn.pressed.connect(_game_end)
	life_row.add_child(game_end_btn)
	game_restart_btn = _make_body_toolbar_btn("Restart")
	game_restart_btn.pressed.connect(_game_restart)
	life_row.add_child(game_restart_btn)

	var desk_row := HBoxContainer.new()
	_sep(desk_row, 8.0)
	fitness_box.add_child(desk_row)
	var open_desk_btn := _make_body_toolbar_btn("Open Desk")
	open_desk_btn.pressed.connect(_start_opening_chapter_desk_continue)
	desk_row.add_child(open_desk_btn)
	var opening_desk_btn := _make_body_toolbar_btn("Restart Desk")
	opening_desk_btn.pressed.connect(_start_opening_chapter_desk)
	desk_row.add_child(opening_desk_btn)
	var research_btn := _make_body_toolbar_btn("Tech Tree")
	research_btn.pressed.connect(_show_research_tree_screen)
	desk_row.add_child(research_btn)

	game_mate_title = _lbl("Spouse (Reproduction)", 14.0, Color(0.86, 0.82, 0.70))
	fitness_box.add_child(game_mate_title)
	game_mate_opt = OptionButton.new()
	game_mate_opt.custom_minimum_size = Vector2(300.0 * ui_scale, 48.0 * ui_scale)
	game_mate_opt.item_selected.connect(func(_i: int) -> void: _refresh_game_reproduction_preview())
	fitness_box.add_child(game_mate_opt)
	game_reproduction_preview_lbl = _wlbl("Pick a fertile opposite-sex mate to preview reproduction.", 12.0, Color(0.72, 0.78, 0.88))
	fitness_box.add_child(game_reproduction_preview_lbl)
	var breed_row := HBoxContainer.new()
	_sep(breed_row, 8.0)
	fitness_box.add_child(breed_row)
	game_reproduce_btn = _make_body_toolbar_btn("Try Reproduction")
	game_reproduce_btn.pressed.connect(_game_reproduce_with_selected_mate)
	breed_row.add_child(game_reproduce_btn)
	game_outsider_btn = _make_body_toolbar_btn("Accept Outsider")
	game_outsider_btn.pressed.connect(_game_recruit_outsider)
	breed_row.add_child(game_outsider_btn)

	game_allocation_title = _lbl("Resource Strategy Allocation (%)", 14.0, Color(0.86, 0.82, 0.70))
	fitness_box.add_child(game_allocation_title)
	game_intelligence_spin = _make_game_allocation_spin("Intelligence / Accumulation", 25.0, fitness_box)
	game_intelligence_spin.value_changed.connect(func(v: float) -> void: game_state["intelligence_allocation"] = v)
	game_survival_spin = _make_game_allocation_spin("Survival Maintenance", 35.0, fitness_box)
	game_survival_spin.value_changed.connect(func(v: float) -> void: game_state["survival_allocation"] = v)
	game_reproduction_spin = _make_game_allocation_spin("Reproduction Investment", 40.0, fitness_box)
	game_reproduction_spin.value_changed.connect(func(v: float) -> void: game_state["reproduction_allocation"] = v)

	game_consciousness_title = _lbl("Consciousness Continuation", 14.0, Color(0.86, 0.82, 0.70))
	fitness_box.add_child(game_consciousness_title)
	game_consciousness_lbl = _wlbl("Available after researching consciousness tech.", 12.0, Color(0.72, 0.78, 0.88))
	fitness_box.add_child(game_consciousness_lbl)
	var mind_row := HBoxContainer.new()
	_sep(mind_row, 8.0)
	fitness_box.add_child(mind_row)
	var donor_btn := _make_body_toolbar_btn("Set Donor")
	donor_btn.pressed.connect(_game_set_selected_consciousness_donor)
	mind_row.add_child(donor_btn)
	var copy_btn := _make_body_toolbar_btn("Consciousness Copy")
	copy_btn.pressed.connect(_game_copy_consciousness_to_selected)
	mind_row.add_child(copy_btn)
	game_transfer_btn = _make_body_toolbar_btn("Consciousness Migration")
	game_transfer_btn.pressed.connect(_game_attempt_consciousness_transfer_to_selected)
	mind_row.add_child(game_transfer_btn)


func _on_campaign_next_turn_pressed() -> void:
	_game_advance_turn()


func _game_reproduce_with_selected_mate() -> void:
	var mate_id := _game_selected_mate_id()
	if mate_id.is_empty():
		_game_log_event("Select a fertile opposite-sex mate in the spouse list first.")
		_refresh_game_ui()
		return
	if not _game_action_type_unlocked("reproduce"):
		_game_log_event("Reproduction not unlocked yet; finish the growth stage first.")
		_refresh_game_ui()
		return
	game_forced_reproduction_actor_id = population_protagonist_id
	game_forced_reproduction_mate_id = mate_id
	game_last_created_child_id = ""
	_game_attempt_reproduction(false)
	game_forced_reproduction_actor_id = ""
	game_forced_reproduction_mate_id = ""
	_refresh_game_ui()


func _game_objective_status(stage: int = -1) -> Dictionary:
	var unlocked_stage := int(game_state.get("unlocked_stage", 0)) if stage < 0 else stage
	if bool(game_state.get("victory", false)):
		return {
			"title": "Continuation is established",
			"detail": "Fitness is a score, not the finish line.%s" % CampaignSpine.core_question(),
			"short": "Complete",
		}
	var copies := int(game_state.get("copy_count", 0))
	var transfers := int(game_state.get("transfer_count", 0))
	var fitness_now := 0.0
	if not population_protagonist_id.is_empty():
		fitness_now = _calculate_population_fitness(_game_fitness_origin_id())
	var fitness_delta := fitness_now - population_protagonist_baseline_fitness
	if unlocked_stage >= 7:
		return {
			"title": "Continuation: %d copies · %d transfers · fitness Δ %s" % [
				copies,
				transfers,
				FitnessGameRules.format_number(fitness_delta),
			],
			"detail": CampaignSpine.core_question(),
			"short": "copy %d transfer %d" % [copies, transfers],
		}
	var line := CampaignSpine.desk_line(unlocked_stage, false)
	return {
		"title": line,
		"detail": line,
		"short": line,
	}


func _game_player_controls_body(body_id: String) -> bool:
	## The player may act only through their own body or a body their consciousness controls—not by god-clicking anyone.
	if body_id.is_empty() or not individual_defs.has(body_id):
		return false
	if body_id == population_protagonist_id:
		return true
	if not game_consciousness_enabled:
		return false
	var body := individual_defs[body_id] as Dictionary
	if not bool(body.get("alive", true)):
		return false
	var player_faction := _population_protagonist_consciousness_faction_id()
	if player_faction.is_empty():
		return false
	return str(body.get("controller_faction_id", body_id)) == player_faction


func _game_mate_reproduction_consent(actor_id: String, mate_id: String) -> Dictionary:
	## The other party accepts kin investment based on their own fitness interests; acceptance cheat can skip this.
	if game_acceptance_cheat_enabled:
		return {"ok": true, "reason": ""}
	if actor_id.is_empty() or mate_id.is_empty():
		return {"ok": false, "reason": "Missing valid parties."}
	if not individual_defs.has(actor_id) or not individual_defs.has(mate_id):
		return {"ok": false, "reason": "Target not present."}
	var matrix := _game_decision_relationship_matrix()
	var getter := _game_decision_relationship_getter()
	var turn := int(game_state.get("turn", 1))
	var mate_origin := str((individual_defs[mate_id] as Dictionary).get("npc_consciousness_origin_id", mate_id))
	var choice := NpcFitnessDecision.choose_action(
		mate_id,
		individual_defs,
		matrix,
		getter,
		40.0,
		35.0,
		turn,
		mate_origin
	)
	var best_repro := -999.0
	var reason := "They would rather save their own opportunities for now."
	for item in choice.get("alternatives", []) as Array:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var alt := item as Dictionary
		if str(alt.get("type", "")) != "reproduce":
			continue
		if str(alt.get("target_id", "")) != actor_id:
			continue
		best_repro = float(alt.get("score", -999.0))
		reason = str(alt.get("reason", reason))
		break
	# Opening: distant kin default to cooperating; close kin may still refuse.
	var pair_r := _game_decision_relationship_get(matrix, actor_id, mate_id)
	if player_desk_mode == "opening" and pair_r <= 0.08:
		return {"ok": true, "reason": "Distant kin is willing to try."}
	var threshold := 0.015 if pair_r <= 0.08 else 0.045
	if player_desk_mode == "opening":
		threshold *= 0.35
	if best_repro < threshold:
		return {
			"ok": false,
			"reason": "They refused after weighing interests (%s)." % reason,
		}
	return {"ok": true, "reason": reason}


func _game_living_descendant_count() -> int:
	var depths := _game_protagonist_descendant_depths()
	var count := 0
	for key in depths.keys():
		var iid := str(key)
		if int(depths[iid]) <= 0:
			continue
		if individual_defs.has(iid) and bool((individual_defs[iid] as Dictionary).get("alive", true)):
			count += 1
	return count


func _game_note_growth_action() -> void:
	game_state["growth_actions"] = int(game_state.get("growth_actions", 0)) + 1
	game_state["pending_help"] = true


func _game_update_objectives(log_completions: bool = true) -> void:
	if not bool(game_state.get("started", false)) or bool(game_state.get("ended", false)):
		return
	# Opening campaign: when curriculum progress exists, stages advance by beat.
	if game_state.has("curriculum"):
		_curriculum_sync_stage(log_completions)
		return
	var stage := clampi(int(game_state.get("unlocked_stage", 0)), 0, FitnessGameRules.MAX_CAMPAIGN_STAGE)
	var turn := int(game_state.get("turn", 1))
	var entered := int(game_state.get("stage_entered_turn", turn))
	var turns_in_stage := maxi(0, turn - entered)
	var growth_actions := int(game_state.get("growth_actions", 0))
	var next_stage := stage

	match stage:
		0:
			if (bool(game_state.get("tested_help", false)) or growth_actions >= 1) and turn >= 2:
				next_stage = 1
		1:
			if growth_actions >= 3 or (bool(game_state.get("tested_help", false)) and turn >= 4):
				next_stage = 2
		2:
			if bool(game_state.get("tested_reproduction", false)):
				next_stage = 3
		3:
			if _game_living_descendant_count() >= 1:
				next_stage = 4
		4:
			if bool(game_state.get("viewed_fitness", false)) or turns_in_stage >= 1 or _research_has_technology("tech_genetic_diffusion"):
				next_stage = 5
		5:
			if bool(game_state.get("viewed_inbreeding", false)) or turns_in_stage >= 1 or _research_has_technology("tech_pairing_calculation"):
				next_stage = 6
		6:
			if bool(game_state.get("tested_outsider", false)):
				next_stage = 7
		_:
			pass

	if next_stage > stage:
		for unlocked in range(stage + 1, next_stage + 1):
			game_state["unlocked_stage"] = unlocked
			game_state["objective_stage"] = unlocked
			game_state["stage_entered_turn"] = turn
		game_state["action_points"] = int(game_state.get("action_points", 0)) + 2
		if individual_defs.has(population_protagonist_id):
			var body := individual_defs[population_protagonist_id] as Dictionary
			body["energy"] = float(body.get("energy", 0.0)) + 18.0
			individual_defs[population_protagonist_id] = body
		game_state["energy"] = _game_player_energy()
		if log_completions:
			var line := CampaignSpine.desk_line(next_stage, false)
			_game_log_event("New on desk: %s" % line)
		if game_fitness_panel != null:
			game_fitness_panel.visible = true
	if int(game_state.get("continuation_count", 0)) >= 3 and not bool(game_state.get("victory", false)):
		game_state["victory"] = true
		game_state["game_over"] = false
		game_state["unlocked_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE
		_game_log_event("Three consciousness continuations are established.")


func _curriculum_progress() -> Dictionary:
	return OpeningCampaignCurriculum.normalize_progress(game_state.get("curriculum", {}) as Dictionary)


func _curriculum_save(progress: Dictionary) -> void:
	game_state["curriculum"] = OpeningCampaignCurriculum.normalize_progress(progress)


func _curriculum_note_event(event: String, amount: int = 1, context: Dictionary = {}) -> void:
	var before := _curriculum_progress()
	var progress := OpeningCampaignCurriculum.note_event(before, event, amount, context)
	_curriculum_save(progress)
	_curriculum_sync_chapter_line(progress)
	# Defer celebration/beat change: don't compete with post-reproduction desk rebuild on the same stack.
	call_deferred("_curriculum_try_present_or_celebrate")


func _curriculum_sync_chapter_line(progress: Dictionary) -> void:
	var chapter := _opening_chapter_state().duplicate(true)
	chapter["line"] = OpeningCampaignCurriculum.desk_line(progress)
	chapter["banner"] = OpeningCampaignCurriculum.progress_summary(progress)
	if bool(progress.get("body_done", false)):
		chapter["body_done"] = true
		chapter["act"] = 3
	game_state["opening_chapter"] = chapter


func _curriculum_try_present_or_celebrate() -> void:
	if curriculum_celebrate_busy:
		return
	if player_desk_mode != "opening":
		return
	var progress := _curriculum_progress()
	if bool(progress.get("victory", false)):
		game_state["victory"] = true
		_curriculum_sync_chapter_line(progress)
		_refresh_player_interaction_screen_if_visible()
		return
	# Show lesson text for new beat first, then check if current practice is satisfied
	var beat_id := OpeningCampaignCurriculum.current_beat_id(progress)
	var shown := (progress.get("lesson_shown", {}) as Dictionary).duplicate(true)
	if not bool(shown.get(beat_id, false)):
		shown[beat_id] = true
		progress["lesson_shown"] = shown
		_curriculum_save(progress)
		_curriculum_sync_chapter_line(progress)
		if player_interaction_screen != null and player_interaction_screen.has_method("show_task_line"):
			player_interaction_screen.show_task_line(OpeningCampaignCurriculum.lesson_for_current(progress), false)
		else:
			_refresh_player_interaction_screen_if_visible()
		# Pause on lesson text before checking completion; if done, show green text
		curriculum_celebrate_busy = true
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			curriculum_celebrate_busy = false
			_curriculum_try_celebrate_if_met()
		, CONNECT_ONE_SHOT)
		return
	_curriculum_try_celebrate_if_met()


func _curriculum_try_celebrate_if_met() -> void:
	if curriculum_celebrate_busy:
		return
	var progress := _curriculum_progress()
	_curriculum_sync_chapter_line(progress)
	if not OpeningCampaignCurriculum.is_current_practice_met(progress):
		if player_interaction_screen != null and player_interaction_screen.has_method("show_task_line"):
			player_interaction_screen.show_task_line(OpeningCampaignCurriculum.desk_line(progress), false)
		return
	curriculum_celebrate_busy = true
	var line := OpeningCampaignCurriculum.practice_complete_line(progress)
	if player_interaction_screen != null and player_interaction_screen.has_method("play_practice_complete"):
		player_interaction_screen.play_practice_complete(line, OpeningCampaignCurriculum.PRACTICE_CELEBRATE_SEC)
	else:
		_game_log_event(line)
		get_tree().create_timer(OpeningCampaignCurriculum.PRACTICE_CELEBRATE_SEC).timeout.connect(_on_practice_celebrate_finished, CONNECT_ONE_SHOT)


func _on_practice_celebrate_finished() -> void:
	var was_body_done := bool(_curriculum_progress().get("body_done", false))
	var before_beat := int(_curriculum_progress().get("beat_index", 0))
	var progress := OpeningCampaignCurriculum.advance_one_practice(_curriculum_progress())
	_curriculum_save(progress)
	_curriculum_sync_chapter_line(progress)
	if bool(progress.get("body_done", false)) and not was_body_done and not bool(game_state.get("campaign_from_opening", false)):
		_game_log_event("Time is moving: [Survival] advances one year each full cycle.")
		_continue_opening_into_campaign()
	_curriculum_sync_stage(true)
	if bool(progress.get("victory", false)):
		game_state["victory"] = true
		_game_log_event("Opening mainline complete. Fitness is a score, not the finish line.")
	curriculum_celebrate_busy = false
	var after_beat := int(progress.get("beat_index", 0))
	if after_beat != before_beat:
		_opening_prepare_beat_resources(OpeningCampaignCurriculum.current_beat_id(progress))
		_refresh_player_interaction_screen_if_visible()
	else:
		if player_interaction_screen != null and player_interaction_screen.has_method("apply_survival_absorb_result"):
			player_interaction_screen.apply_survival_absorb_result(_player_interaction_snapshot())
		elif player_interaction_screen != null and player_interaction_screen.has_method("show_task_line"):
			player_interaction_screen.show_task_line(OpeningCampaignCurriculum.desk_line(progress), false)
	# If next practice is already satisfied, continue green text
	_curriculum_try_present_or_celebrate()


func _on_player_interaction_skip_task_requested() -> void:
	if player_desk_mode != "opening":
		return
	if not bool(game_state.get("started", false)):
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			_player_interaction_ensure_game_started()
	var before := _curriculum_progress()
	if bool(before.get("victory", false)):
		_game_log_event("No next task remains.")
		return
	curriculum_celebrate_busy = false
	if player_interaction_screen != null and player_interaction_screen.has_method("cancel_practice_celebrate"):
		player_interaction_screen.cancel_practice_celebrate()
	var before_lesson := OpeningCampaignCurriculum.lesson_for_current(before)
	var was_body_done := bool(before.get("body_done", false))
	var progress := OpeningCampaignCurriculum.skip_to_next_beat(before)
	# Show lesson text for new task first (don't mark as seen immediately)
	var shown := (progress.get("lesson_shown", {}) as Dictionary).duplicate(true)
	var new_id := OpeningCampaignCurriculum.current_beat_id(progress)
	var before_id := OpeningCampaignCurriculum.current_beat_id(before)
	if new_id != before_id:
		shown.erase(new_id)
	progress["lesson_shown"] = shown
	_curriculum_save(progress)
	_curriculum_sync_chapter_line(progress)
	# Sync growth effort for 'next task' too, or jumping to reproduction beat gets blocked.
	game_state["growth_actions"] = maxi(
		int(game_state.get("growth_actions", 0)),
		int((progress.get("counters", {}) as Dictionary).get("growth", 0))
	)
	if OpeningCampaignCurriculum.BEAT_ORDER.find(new_id) >= OpeningCampaignCurriculum.BEAT_ORDER.find("mate_and_breed"):
		game_state["growth_actions"] = maxi(int(game_state.get("growth_actions", 0)), 2)
	_opening_prepare_beat_resources(new_id)
	if bool(progress.get("body_done", false)) and not was_body_done and not bool(game_state.get("campaign_from_opening", false)):
		_game_log_event("Time is moving: [Survival] advances one year each full cycle.")
		_continue_opening_into_campaign()
	_curriculum_sync_stage(true)
	if bool(progress.get("victory", false)):
		game_state["victory"] = true
	_game_log_event("Current task done; jumped to next. Left: %s" % before_lesson)
	_refresh_player_interaction_screen_if_visible()
	# If new task practice is satisfied, show green completion
	_curriculum_try_present_or_celebrate()


func _curriculum_sync_stage(log_completions: bool = true) -> void:
	var progress := _curriculum_progress()
	if not bool(progress.get("body_done", false)):
		return
	var desired := OpeningCampaignCurriculum.campaign_stage(progress)
	desired = clampi(desired, 0, FitnessGameRules.MAX_CAMPAIGN_STAGE)
	var current := clampi(int(game_state.get("unlocked_stage", 0)), 0, FitnessGameRules.MAX_CAMPAIGN_STAGE)
	if desired > current:
		var turn := int(game_state.get("turn", 1))
		for unlocked in range(current + 1, desired + 1):
			game_state["unlocked_stage"] = unlocked
			game_state["objective_stage"] = unlocked
			game_state["stage_entered_turn"] = turn
		game_state["action_points"] = int(game_state.get("action_points", 0)) + 2
		if individual_defs.has(population_protagonist_id):
			var body := individual_defs[population_protagonist_id] as Dictionary
			body["energy"] = float(body.get("energy", 0.0)) + 6.0
			individual_defs[population_protagonist_id] = body
			_opening_funds_set(float(body.get("energy", _opening_funds_get())))
		if log_completions:
			_game_log_event(OpeningCampaignCurriculum.lesson_for_current(progress))
		if desired >= 4:
			game_state["viewed_fitness"] = true
		if desired >= 5:
			game_state["viewed_inbreeding"] = true
		if desired >= 7:
			game_consciousness_enabled = true
		if game_fitness_panel != null:
			game_fitness_panel.visible = true
	if bool(progress.get("victory", false)):
		game_state["victory"] = true
		game_state["game_over"] = false
		game_state["unlocked_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE


func _on_auto_demo_speed_changed(value: float) -> void:
	var speeds: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0, 16.0]
	var index := clampi(roundi(value), 0, speeds.size() - 1)
	game_auto_demo_speed = speeds[index]
	if game_auto_demo_speed_slider != null:
		game_auto_demo_speed_slider.set_value_no_signal(float(index))
	_game_update_auto_demo_speed_label()


func _toggle_auto_demo_pause() -> void:
	if not game_auto_demo_running:
		return
	game_auto_demo_paused = not game_auto_demo_paused
	if game_auto_pause_btn != null:
		game_auto_pause_btn.text = "Resume" if game_auto_demo_paused else "Pause"
		game_auto_pause_btn.queue_redraw()
	if game_auto_demo_paused:
		_game_log_event("Auto demo paused.")
	else:
		_game_log_event("Auto demo resumed.")
	_refresh_game_log()


func _set_auto_demo_controls(active: bool) -> void:
	if game_auto_demo_btn != null:
		game_auto_demo_btn.disabled = active
		game_auto_demo_btn.text = "Demo Running" if active else "Auto Demo"
		game_auto_demo_btn.queue_redraw()
	if game_auto_pause_btn != null:
		game_auto_pause_btn.disabled = not active
		if not active:
			game_auto_pause_btn.text = "Pause"
		game_auto_pause_btn.queue_redraw()


func _game_update_auto_demo_speed_label() -> void:
	if game_auto_demo_speed_lbl != null:
		game_auto_demo_speed_lbl.text = "Demo speed: %sx" % FitnessGameRules.format_number(game_auto_demo_speed)


func _refresh_game_feature_toggle_buttons() -> void:
	if population_view_toggle_buttons.has("gene_shares"):
		var gene_btn := population_view_toggle_buttons["gene_shares"] as Button
		gene_btn.set_pressed_no_signal(game_gene_shares_enabled)
	if population_view_toggle_buttons.has("all_consciousness"):
		var consciousness_btn := population_view_toggle_buttons["all_consciousness"] as Button
		consciousness_btn.set_pressed_no_signal(game_consciousness_enabled and bool(population_view_mode.get("all_consciousness", false)))
	if population_view_toggle_buttons.has("own_consciousness"):
		var own_consciousness_btn := population_view_toggle_buttons["own_consciousness"] as Button
		own_consciousness_btn.set_pressed_no_signal(game_consciousness_enabled and bool(population_view_mode.get("own_consciousness", false)))


func _set_gene_shares_feature_enabled(enabled: bool, log_change: bool = true) -> void:
	if game_gene_shares_enabled == enabled:
		return
	game_gene_shares_enabled = enabled
	_refresh_game_feature_toggle_buttons()
	if not game_gene_shares_enabled:
		population_view_mode.erase("gene_shares")
	else:
		population_view_mode["gene_shares"] = true
	if log_change:
		_game_log_event("Shareholding genes %s: %s." % [
			"ON" if game_gene_shares_enabled else "OFF",
			"future reproduction may produce shareholding offspring" if game_gene_shares_enabled else "no new shareholding offspring; existing share lines hidden for now",
		])
	_refresh_population_view_toggle_buttons()
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _toggle_gene_shares_feature() -> void:
	_set_gene_shares_feature_enabled(not game_gene_shares_enabled)


func _set_consciousness_feature_enabled(enabled: bool, log_change: bool = true) -> void:
	if game_consciousness_enabled == enabled:
		return
	game_consciousness_enabled = enabled
	if game_consciousness_enabled:
		population_view_mode["all_consciousness"] = true
	else:
		population_view_mode.erase("own_consciousness")
		population_view_mode.erase("all_consciousness")
		population_consciousness_donor_id = ""
	_refresh_game_feature_toggle_buttons()
	if log_change:
		_game_log_event("Consciousness control %s: %s." % [
			"ON" if game_consciousness_enabled else "OFF",
			"consciousness copy/transfer and faction display restored" if game_consciousness_enabled else "no new copy/transfer checks; existing consciousness data kept but hidden",
		])
	_refresh_population_view_toggle_buttons()
	_refresh_population_tree_ui()
	_refresh_game_ui()
	_save_population_state_to_disk()


func _toggle_consciousness_feature() -> void:
	_set_consciousness_feature_enabled(not game_consciousness_enabled)


func _game_scaled_delay(base_delay: float) -> float:
	return maxf(0.03, base_delay / maxf(game_auto_demo_speed, 0.5))


func _game_auto_record_step_time(elapsed_ms: float) -> void:
	game_auto_last_step_ms = elapsed_ms
	if not game_auto_demo_running:
		return
	_game_update_auto_demo_speed_label()


func _game_auto_should_show_bubbles() -> bool:
	if technology_comparison_simulation_mode:
		return false
	return true


func _game_auto_note_actor_elapsed(elapsed_ms: float) -> void:
	game_auto_last_step_ms = elapsed_ms


func _game_auto_note_system_elapsed(elapsed_ms: float) -> void:
	game_auto_last_step_ms = elapsed_ms


func _game_auto_reset_pause_state() -> void:
	game_auto_demo_paused = false
	if game_auto_pause_btn != null:
		game_auto_pause_btn.text = "Pause"


func _game_auto_wait_if_paused() -> bool:
	var auto_context := game_auto_demo_running or game_auto_demo_paused
	while game_auto_demo_running and game_auto_demo_paused and not _game_headless():
		await get_tree().process_frame
	return game_auto_demo_running if auto_context else true


func _game_auto_wait_seconds(seconds: float) -> bool:
	if technology_comparison_simulation_mode:
		return true
	if _game_headless() or seconds <= 0.001:
		return game_auto_demo_running if (game_auto_demo_running or game_auto_demo_paused) else true
	var remaining := seconds
	while remaining > 0.001:
		if not (await _game_auto_wait_if_paused()):
			return false
		var step := minf(0.03, remaining)
		await get_tree().create_timer(step).timeout
		remaining -= step
	return await _game_auto_wait_if_paused()


func _game_auto_should_yield() -> bool:
	return not _game_headless() and (game_auto_demo_running or game_turn_resolving)


func _game_view_is_being_panned() -> bool:
	for key in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_W, KEY_A, KEY_S, KEY_D]:
		if bool(population_pan_keys.get(key, false)):
			return true
	return false


func _build_population_screen() -> void:
	population_screen = _make_screen()
	var global_theme := Theme.new()
	global_theme.default_font_size = maxi(roundi(26.0 * ui_scale), UI_MIN_FONT_SIZE)
	population_screen.theme = global_theme
	add_child(population_screen)
	var margin := MarginContainer.new()
	_full(margin)
	margin.add_theme_constant_override("margin_left", roundi(24.0 * ui_scale))
	margin.add_theme_constant_override("margin_top", roundi(18.0 * ui_scale))
	margin.add_theme_constant_override("margin_right", roundi(24.0 * ui_scale))
	margin.add_theme_constant_override("margin_bottom", roundi(16.0 * ui_scale))
	population_screen.add_child(margin)
	var root := VBoxContainer.new()
	_sep(root, 10.0)
	margin.add_child(root)
	var topbar := HBoxContainer.new()
	_sep(topbar, 12.0)
	root.add_child(topbar)
	var title := _lbl("Population Pedigree Tree", 30.0, Color(0.95, 0.92, 0.88))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(title)
	var comparison_btn := _make_body_toolbar_btn("Comparison Mode")
	comparison_btn.custom_minimum_size = Vector2(170, 58)
	comparison_btn.tooltip_text = "Open tech effect comparison: left ON, right OFF."
	comparison_btn.pressed.connect(_show_technology_comparison_screen)
	topbar.add_child(comparison_btn)
	var player_ui_btn := _make_body_toolbar_btn("Player Interaction Screen")
	player_ui_btn.custom_minimum_size = Vector2(230, 58)
	player_ui_btn.tooltip_text = "Open desk."
	player_ui_btn.pressed.connect(_show_player_desk_menu.bind(player_ui_btn))
	player_ui_btn.mouse_entered.connect(_show_player_desk_menu.bind(player_ui_btn))
	topbar.add_child(player_ui_btn)
	population_back_btn = _make_body_toolbar_btn("Quit Game")
	population_back_btn.custom_minimum_size = Vector2(150, 58)
	population_back_btn.pressed.connect(func() -> void:
		get_tree().quit()
	)
	topbar.add_child(population_back_btn)
	var research_btn := _make_body_toolbar_btn("Enter Tech Tree")
	research_btn.custom_minimum_size = Vector2(170, 58)
	research_btn.pressed.connect(_show_research_tree_screen)
	topbar.add_child(research_btn)
	var save_btn := _make_body_toolbar_btn("Save")
	save_btn.custom_minimum_size = Vector2(156, 58)
	save_btn.pressed.connect(_save_population_state_to_disk)
	topbar.add_child(save_btn)
	var reset_btn := _make_body_toolbar_btn("Quick Reset")
	reset_btn.custom_minimum_size = Vector2(190, 58)
	reset_btn.pressed.connect(_reset_population_from_button)
	topbar.add_child(reset_btn)
	var acceptance_btn := _make_body_toolbar_btn("Acceptance Scenario")
	acceptance_btn.custom_minimum_size = Vector2(170, 58)
	acceptance_btn.tooltip_text = "Pick a sample scenario for tech tree, view toggles, and simulation metrics."
	acceptance_btn.pressed.connect(_show_acceptance_scenario_menu.bind(acceptance_btn))
	acceptance_btn.mouse_entered.connect(_show_acceptance_scenario_menu.bind(acceptance_btn))
	topbar.add_child(acceptance_btn)
	acceptance_cheat_btn = _make_body_toolbar_btn("Acceptance Cheat: OFF")
	acceptance_cheat_btn.toggle_mode = true
	acceptance_cheat_btn.custom_minimum_size = Vector2(210, 58)
	acceptance_cheat_btn.tooltip_text = "When ON: life desk can force stages, refill AP, allow negative resources, force reproduction. OFF uses normal rules."
	acceptance_cheat_btn.toggled.connect(_on_acceptance_cheat_toggled)
	topbar.add_child(acceptance_cheat_btn)
	_refresh_acceptance_cheat_button()
	population_desc_lbl = _lbl("", 15.0, Color(0.72, 0.78, 0.86))
	population_desc_lbl.text = "Biological pedigree rules: male=square, female=circle (square/round corners here), generational tiers, parent-child links. Click a node to select and edit."
	population_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(population_desc_lbl)
	population_family_editor_panel = PanelContainer.new()
	population_family_editor_panel.add_theme_stylebox_override("panel", _S(Color(0.09, 0.10, 0.16, 0.96), Color(0.42, 0.48, 0.64, 0.88), 1, 12))
	root.add_child(population_family_editor_panel)
	var editor_box := VBoxContainer.new()
	_sep(editor_box, 8.0)
	population_family_editor_panel.add_child(editor_box)
	var row1 := HBoxContainer.new()
	_sep(row1, 8.0)
	editor_box.add_child(row1)
	population_name_edit = LineEdit.new()
	population_name_edit.placeholder_text = "Individual name"
	population_name_edit.custom_minimum_size = Vector2(230, 54)
	row1.add_child(population_name_edit)
	population_sex_opt = OptionButton.new()
	population_sex_opt.custom_minimum_size = Vector2(130, 54)
	population_sex_opt.add_item("Male")
	population_sex_opt.set_item_metadata(0, "M")
	population_sex_opt.add_item("Female")
	population_sex_opt.set_item_metadata(1, "F")
	population_sex_opt.add_item("Unknown")
	population_sex_opt.set_item_metadata(2, "U")
	row1.add_child(population_sex_opt)
	population_generation_opt = OptionButton.new()
	population_generation_opt.custom_minimum_size = Vector2(150, 54)
	for g in range(1, 9):
		population_generation_opt.add_item("Gen %d" % g)
		population_generation_opt.set_item_metadata(g - 1, g)
	row1.add_child(population_generation_opt)
	population_age_spin = SpinBox.new()
	population_age_spin.min_value = 0.0
	population_age_spin.max_value = 120.0
	population_age_spin.step = 1.0
	population_age_spin.suffix = " y"
	population_age_spin.custom_minimum_size = Vector2(150, 54)
	row1.add_child(population_age_spin)
	var add_btn := _make_body_toolbar_btn("Add Individual")
	add_btn.pressed.connect(_create_population_member)
	row1.add_child(add_btn)
	var apply_btn := _make_body_toolbar_btn("Apply Attributes")
	apply_btn.pressed.connect(_apply_population_member_meta)
	row1.add_child(apply_btn)
	var row2 := HBoxContainer.new()
	_sep(row2, 8.0)
	editor_box.add_child(row2)
	var del_btn := _make_body_toolbar_btn("Delete Individual")
	del_btn.pressed.connect(_delete_population_member)
	row2.add_child(del_btn)
	var row3 := HBoxContainer.new()
	_sep(row3, 8.0)
	editor_box.add_child(row3)
	var tidy_btn := _make_body_toolbar_btn("Auto Layout")
	tidy_btn.custom_minimum_size = Vector2(145, 52)
	tidy_btn.pressed.connect(_auto_arrange_population_tree)
	row3.add_child(tidy_btn)
	var zoom_out_btn := _make_grid_toolbar_btn("Zoom Out")
	zoom_out_btn.custom_minimum_size = Vector2(100, 52)
	zoom_out_btn.pressed.connect(_zoom_population_view.bind(0.892857))
	row3.add_child(zoom_out_btn)
	var zoom_in_btn := _make_grid_toolbar_btn("Zoom In")
	zoom_in_btn.custom_minimum_size = Vector2(100, 52)
	zoom_in_btn.pressed.connect(_zoom_population_view.bind(1.12))
	row3.add_child(zoom_in_btn)
	var view_reset_btn := _make_grid_toolbar_btn("Reset View")
	view_reset_btn.custom_minimum_size = Vector2(140, 52)
	view_reset_btn.pressed.connect(_reset_population_view)
	row3.add_child(view_reset_btn)
	population_status_lbl = _lbl("", 13.0, Color(0.74, 0.80, 0.88))
	population_status_lbl.text = "Tip: click a node to select."
	row3.add_child(population_status_lbl)
	population_coefficient_row = HBoxContainer.new()
	_sep(population_coefficient_row, 8.0)
	editor_box.add_child(population_coefficient_row)
	var average_inbreeding_label := _lbl("Population average inbreeding:", 14.0, Color(0.78, 0.82, 0.90))
	population_coefficient_row.add_child(average_inbreeding_label)
	population_average_inbreeding_edit = LineEdit.new()
	population_average_inbreeding_edit.placeholder_text = "0, 0.05, or 1/20"
	population_average_inbreeding_edit.text = _format_population_coefficient(population_average_inbreeding)
	population_average_inbreeding_edit.custom_minimum_size = Vector2(240, 54)
	population_average_inbreeding_edit.text_submitted.connect(func(_text: String) -> void:
		_apply_population_average_inbreeding()
	)
	population_coefficient_row.add_child(population_average_inbreeding_edit)
	var apply_average_inbreeding_btn := _make_body_toolbar_btn("Apply Coefficient")
	apply_average_inbreeding_btn.pressed.connect(_apply_population_average_inbreeding)
	population_coefficient_row.add_child(apply_average_inbreeding_btn)
	var average_inbreeding_hint := _lbl("No common ancestor: background inbreeding F=input, kinship R=2F; individuals without parents also use this background F", 13.0, Color(0.68, 0.74, 0.84))
	population_coefficient_row.add_child(average_inbreeding_hint)
	var workspace_row := HBoxContainer.new()
	_sep(workspace_row, 12.0)
	workspace_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	workspace_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(workspace_row)
	var view_panel := PanelContainer.new()
	view_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view_panel.clip_contents = true
	view_panel.add_theme_stylebox_override("panel", _S(Color(0.06, 0.07, 0.12, 0.96), Color(0.34, 0.40, 0.54, 0.84), 1, 12))
	workspace_row.add_child(view_panel)
	var view_content := Control.new()
	_full(view_content)
	view_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view_panel.add_child(view_content)
	population_viewport = view_content
	# Keep the large pannable tree from becoming the panel's minimum UI size.
	var tree_canvas := Control.new()
	_full(tree_canvas)
	tree_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	population_viewport.add_child(tree_canvas)
	population_tree_view = FamilyTreeView.new()
	population_tree_view.size = Vector2(3200.0, 2200.0)
	population_tree_view.position = Vector2.ZERO
	population_tree_view.mouse_filter = Control.MOUSE_FILTER_STOP
	population_tree_view.gui_input.connect(_on_population_tree_gui_input)
	tree_canvas.add_child(population_tree_view)
	strategy_plane_view = StrategyPlaneView.new()
	strategy_plane_view.visible = false
	strategy_plane_view.z_index = 850
	strategy_plane_view.individual_selected.connect(_on_strategy_plane_individual_selected)
	_full(strategy_plane_view)
	population_viewport.add_child(strategy_plane_view)
	_build_population_view_toggle_panel(population_viewport)
	_build_research_effect_toggle_panel(population_viewport)
	_build_objective_overlay(population_viewport)
	game_fitness_panel = PanelContainer.new()
	game_fitness_panel.custom_minimum_size = Vector2(380.0 * ui_scale, 0.0)
	game_fitness_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	game_fitness_panel.add_theme_stylebox_override("panel", _S(Color(0.09, 0.10, 0.16, 0.97), Color(0.42, 0.48, 0.64, 0.88), 1, 12))
	workspace_row.add_child(game_fitness_panel)
	var fitness_scroll := ScrollContainer.new()
	fitness_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fitness_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	fitness_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fitness_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	game_fitness_panel.add_child(fitness_scroll)
	var fitness_margin := MarginContainer.new()
	fitness_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fitness_margin.add_theme_constant_override("margin_left", roundi(18.0 * ui_scale))
	fitness_margin.add_theme_constant_override("margin_top", roundi(18.0 * ui_scale))
	fitness_margin.add_theme_constant_override("margin_right", roundi(18.0 * ui_scale))
	fitness_margin.add_theme_constant_override("margin_bottom", roundi(18.0 * ui_scale))
	fitness_scroll.add_child(fitness_margin)
	var fitness_box := VBoxContainer.new()
	fitness_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sep(fitness_box, 10.0)
	fitness_margin.add_child(fitness_box)
	_build_campaign_side_panel(fitness_box)
	fitness_box.add_child(HSeparator.new())
	game_auto_demo_btn = _make_body_toolbar_btn("Auto Demo")
	game_auto_demo_btn.pressed.connect(_game_run_auto_demo)
	fitness_box.add_child(game_auto_demo_btn)
	game_auto_pause_btn = _make_body_toolbar_btn("Pause")
	game_auto_pause_btn.disabled = true
	game_auto_pause_btn.pressed.connect(_toggle_auto_demo_pause)
	fitness_box.add_child(game_auto_pause_btn)
	game_auto_demo_speed_lbl = _lbl("Demo speed: 1x", 14.0, Color(0.78, 0.84, 0.94))
	fitness_box.add_child(game_auto_demo_speed_lbl)
	game_auto_demo_speed_slider = HSlider.new()
	game_auto_demo_speed_slider.min_value = 0.0
	game_auto_demo_speed_slider.max_value = 5.0
	game_auto_demo_speed_slider.step = 1.0
	game_auto_demo_speed_slider.tick_count = 6
	game_auto_demo_speed_slider.ticks_on_borders = true
	game_auto_demo_speed_slider.value = 1.0
	game_auto_demo_speed_slider.custom_minimum_size = Vector2(300.0 * ui_scale, 42.0 * ui_scale)
	game_auto_demo_speed_slider.value_changed.connect(_on_auto_demo_speed_changed)
	fitness_box.add_child(game_auto_demo_speed_slider)
	_game_update_auto_demo_speed_label()
	fitness_box.add_child(HSeparator.new())
	fitness_box.add_child(_lbl("Event Log", 14.0, Color(0.66, 0.72, 0.82)))
	game_log = RichTextLabel.new()
	game_log.fit_content = false
	game_log.custom_minimum_size = Vector2(300.0 * ui_scale, 360.0 * ui_scale)
	game_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	game_log.scroll_active = true
	game_log.bbcode_enabled = false
	_fs(game_log, 13.0)
	fitness_box.add_child(game_log)
	population_node_context_menu = PopupMenu.new()
	population_node_context_menu.id_pressed.connect(_on_population_node_context_menu_id_pressed)
	population_screen.add_child(population_node_context_menu)
	acceptance_scenario_menu = PopupMenu.new()
	acceptance_scenario_menu.id_pressed.connect(_on_acceptance_scenario_menu_id_pressed)
	population_screen.add_child(acceptance_scenario_menu)
	player_desk_menu = PopupMenu.new()
	player_desk_menu.id_pressed.connect(_on_player_desk_menu_id_pressed)
	population_screen.add_child(player_desk_menu)
	population_rename_dialog = ConfirmationDialog.new()
	population_rename_dialog.title = "Rename Individual"
	var rename_box := VBoxContainer.new()
	_sep(rename_box, 8.0)
	population_rename_dialog.add_child(rename_box)
	var rename_hint := _wlbl("Enter individual name; leave blank to show code only.", 14.0, Color(0.78, 0.82, 0.90))
	rename_box.add_child(rename_hint)
	population_rename_line_edit = LineEdit.new()
	population_rename_line_edit.placeholder_text = "e.g. Player, Eldest, Subject A"
	population_rename_line_edit.custom_minimum_size = Vector2(380, 58)
	rename_box.add_child(population_rename_line_edit)
	population_rename_dialog.confirmed.connect(_on_population_rename_dialog_confirmed)
	population_screen.add_child(population_rename_dialog)
	_set_population_view_transform()


func _build_research_tree_screen() -> void:
	research_tree_screen = _make_screen()
	var global_theme := Theme.new()
	global_theme.default_font_size = maxi(roundi(26.0 * ui_scale), UI_MIN_FONT_SIZE)
	research_tree_screen.theme = global_theme
	add_child(research_tree_screen)
	var margin := MarginContainer.new()
	_full(margin)
	margin.add_theme_constant_override("margin_left", roundi(24.0 * ui_scale))
	margin.add_theme_constant_override("margin_top", roundi(18.0 * ui_scale))
	margin.add_theme_constant_override("margin_right", roundi(24.0 * ui_scale))
	margin.add_theme_constant_override("margin_bottom", roundi(16.0 * ui_scale))
	research_tree_screen.add_child(margin)
	var root := VBoxContainer.new()
	_sep(root, 10.0)
	margin.add_child(root)
	var topbar := HBoxContainer.new()
	_sep(topbar, 12.0)
	root.add_child(topbar)
	var title := _lbl("Tech Tree Screen", 30.0, Color(0.95, 0.92, 0.88))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(title)
	var back_btn := _make_body_toolbar_btn("Back")
	back_btn.custom_minimum_size = Vector2(128, 58)
	back_btn.pressed.connect(_on_research_tree_back_pressed)
	topbar.add_child(back_btn)
	research_show_all_btn = _make_body_toolbar_btn("Show All")
	research_show_all_btn.custom_minimum_size = Vector2(168, 58)
	research_show_all_btn.pressed.connect(_toggle_research_show_all_nodes)
	topbar.add_child(research_show_all_btn)
	var explanation_panel := PanelContainer.new()
	explanation_panel.add_theme_stylebox_override("panel", _S(Color(0.055, 0.065, 0.095, 0.94), Color(0.32, 0.46, 0.66, 0.84), 1, 10))
	root.add_child(explanation_panel)
	var explanation_margin := MarginContainer.new()
	explanation_margin.add_theme_constant_override("margin_left", roundi(14.0 * ui_scale))
	explanation_margin.add_theme_constant_override("margin_right", roundi(14.0 * ui_scale))
	explanation_margin.add_theme_constant_override("margin_top", roundi(8.0 * ui_scale))
	explanation_margin.add_theme_constant_override("margin_bottom", roundi(8.0 * ui_scale))
	explanation_panel.add_child(explanation_margin)
	research_explanation_lbl = _wlbl("Click a tech node to see why it appeared and what's still missing.", 16.0, Color(0.82, 0.88, 0.98))
	research_explanation_lbl.custom_minimum_size = Vector2(0.0, roundi(96.0 * ui_scale))
	explanation_margin.add_child(research_explanation_lbl)
	research_tree_editor = ResearchTreeEditor.new()
	research_tree_editor.technology_selected.connect(_on_research_technology_selected)
	research_tree_editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	research_tree_editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(research_tree_editor)
	_refresh_research_tree_visibility()


func _on_research_tree_back_pressed() -> void:
	if player_desk_mode == "opening":
		_show_player_interaction_screen()
		return
	_show_population_family()


func _toggle_research_show_all_nodes() -> void:
	research_show_all_nodes = not research_show_all_nodes
	_refresh_research_tree_visibility()


func _on_research_technology_selected(technology_id: String) -> void:
	research_selected_technology_id = technology_id
	_refresh_research_explanation()


func _research_technology_name(technology_id: String) -> String:
	return ResearchUnlockRegistry.technology_name(technology_id)


func _research_technology_reason(technology_id: String, metrics: Dictionary, visible_ids: Array[String]) -> String:
	var alive_count := int(metrics.get("alive_count", 0))
	var reproductive_count := int(metrics.get("reproductive_count", 0))
	var child_count := int(metrics.get("child_count", 0))
	var juvenile_count := int(metrics.get("juvenile_count", 0))
	var protagonist_child_count := int(metrics.get("protagonist_child_count", 0))
	var protagonist_lineage_relative_count := int(metrics.get("protagonist_lineage_relative_count", 0))
	var unrelated_opposite_17_40_count := int(metrics.get("unrelated_opposite_17_40_count", 0))
	var outsider_count := int(metrics.get("outsider_count", 0))
	var low_fertility_count := int(metrics.get("low_fertility_count", 0))
	var damaged_count := int(metrics.get("damaged_count", 0))
	var copied_count := int(metrics.get("copied_count", 0))
	var departed_count := int(metrics.get("departed_count", 0))
	var active_faction_count := int(metrics.get("active_faction_count", 0))
	var controlled_by_protagonist := int(metrics.get("controlled_by_protagonist", 0))
	var max_age := int(metrics.get("max_age", 0))
	var protagonist_age := int(metrics.get("protagonist_age", 0))
	var max_inbreeding := float(metrics.get("max_inbreeding", 0.0))
	var average_inbreeding := float(metrics.get("average_inbreeding", 0.0))
	var average_energy := float(metrics.get("average_energy", 0.0))
	var max_death_risk := float(metrics.get("max_death_risk", 0.0))
	var protagonist_death_risk := float(metrics.get("protagonist_death_risk", 0.0))
	var protagonist_energy := float(metrics.get("protagonist_energy", 0.0))
	var max_relationship := float(metrics.get("max_relationship", 0.0))
	var protagonist_selected := bool(metrics.get("protagonist_selected", false))
	var started := bool(metrics.get("started", false))
	var turn := int(metrics.get("turn", 0))
	match technology_id:
		"tech_body_maintenance":
			return "Basic survival tools; always visible."
		"tech_bloodline_mapping":
			return "Protagonist needs a child and 7 kin connected by parent-child lines. Now: children %d/1, kin network %d/7." % [protagonist_child_count, protagonist_lineage_relative_count]
		"tech_personality_computation":
			return "Need a selected protagonist or game started. Now: %s." % ("Met" if protagonist_selected or started else "Protagonist not selected yet")
		"tech_metabolic_scheduling":
			return "Appears when resources become a problem: avg resources < 50, or turn >= 4, or population >= 8. Now: resources %s, turn %d, pop %d." % [FitnessGameRules.format_number(average_energy), turn, alive_count]
		"tech_tissue_repair":
			return "Appears when body wear shows: damaged >= 2, or max age >= 35, or yearly death risk >= 1%%. Now: damaged %d, max age %d, max risk %s%%." % [damaged_count, max_age, FitnessGameRules.format_number(max_death_risk * 100.0)]
		"tech_developmental_shaping":
			return "Enough children/juveniles before growth intervention makes sense. Now: children %d/2, juveniles %d/2." % [child_count, juvenile_count]
		"tech_pairing_calculation":
			return "Needs bloodline mapping and 3 unrelated living opposite-sex individuals aged 17-40 near protagonist. Now: bloodline mapping %s, unrelated fertile opposite-sex %d/3." % ["Visible" if visible_ids.has("tech_bloodline_mapping") else "Not visible", unrelated_opposite_17_40_count]
		"tech_resource_internalization":
			return "After resource pressure grows: metabolic scheduling visible and avg resources < 42 or pop >= 12. Now: metabolic scheduling %s, resources %s, pop %d." % ["Visible" if visible_ids.has("tech_metabolic_scheduling") else "Not visible", FitnessGameRules.format_number(average_energy), alive_count]
		"tech_environmental_adaptation":
			return "When environment/outsider differences affect survival: outsiders >= 2, or pop >= 14, or resources < 44. Now: outsiders %d, pop %d, resources %s." % [outsider_count, alive_count, FitnessGameRules.format_number(average_energy)]
		"tech_aging_control":
			return "When aging is a clear threat: tissue repair visible and max age >= 45, protagonist >= 42, or death risk >= 2%%. Now: tissue repair %s, max age %d, protagonist age %d, max risk %s%%." % ["Visible" if visible_ids.has("tech_tissue_repair") else "Not visible", max_age, protagonist_age, FitnessGameRules.format_number(max_death_risk * 100.0)]
		"tech_embryo_craft":
			return "When pairing becomes a steady fertility issue: pairing calculation visible and children >= 3 or fertile individuals >= 5. Now: pairing calc %s, children %d, fertile %d." % ["Visible" if visible_ids.has("tech_pairing_calculation") else "Not visible", child_count, reproductive_count]
		"tech_gamete_engineering":
			return "When inbreeding or low fertility pressure builds: max F >= 0.08, low fertility >= 2, or avg F >= 0.04. Now: max F %s, low fertility %d, avg F %s." % [FitnessGameRules.format_number(max_inbreeding), low_fertility_count, FitnessGameRules.format_number(average_inbreeding)]
		"tech_external_gestation":
			return "When age, health, or fertility limits reproduction. Now: max age %d, damaged %d, low fertility %d." % [max_age, damaged_count, low_fertility_count]
		"tech_genetic_direction_control":
			return "When birth outcomes need guidance: children >= 5, or max F >= 0.12, or max kinship >= 0.5. Now: children %d, max F %s, max kinship %s." % [child_count, FitnessGameRules.format_number(max_inbreeding), FitnessGameRules.format_number(max_relationship)]
		"tech_parental_recombination":
			return "When more genetic contributors appear: fertile >= 5, outsiders >= 2, or pop >= 12. Now: fertile %d, outsiders %d, pop %d." % [reproductive_count, outsider_count, alive_count]
		"tech_genetic_diffusion":
			return "When population genetic structure spreads: outsiders >= 2, pop >= 16, or avg F >= 0.06. Now: outsiders %d, pop %d, avg F %s." % [outsider_count, alive_count, FitnessGameRules.format_number(average_inbreeding)]
		"tech_lineage_maintenance":
			return "When lineage needs maintenance: genetic diffusion visible and pop >= 20 or consciousness factions exist. Now: genetic diffusion %s, pop %d, factions %d." % ["Visible" if visible_ids.has("tech_genetic_diffusion") else "Not visible", alive_count, active_faction_count]
		"tech_body_part_engineering":
			return "When aging control isn't enough: max age >= 55 or death risk >= 4%%. Now: max age %d, max risk %s%%." % [max_age, FitnessGameRules.format_number(max_death_risk * 100.0)]
		"tech_neural_interface":
			return "When body repair meets protagonist issues: tissue repair visible, protagonist selected, and age/damage pressure. Now: tissue repair %s, protagonist %s, max age %d, damaged %d." % ["Visible" if visible_ids.has("tech_tissue_repair") else "Not visible", "Selected" if protagonist_selected else "Not selected", max_age, damaged_count]
		"tech_carrier_engineering":
			return "When consciousness needs a carrier: body-part engineering visible and external gestation or protagonist death risk >= 3%%. Now: body-part engineering %s, external gestation %s, protagonist risk %s%%." % ["Visible" if visible_ids.has("tech_body_part_engineering") else "Not visible", "Visible" if visible_ids.has("tech_external_gestation") else "Not visible", FitnessGameRules.format_number(protagonist_death_risk * 100.0)]
		"tech_self_inscription":
			return "After personality computation and neural interface: protagonist can record self. Now: personality computation %s, neural interface %s." % ["Visible" if visible_ids.has("tech_personality_computation") else "Not visible", "Visible" if visible_ids.has("tech_neural_interface") else "Not visible"]
		"tech_consciousness_copy":
			return "After self-inscription with enough pop/resources. Now: self-inscription %s, pop %d/8, protagonist resources %s/60, controlled bodies %d." % ["Visible" if visible_ids.has("tech_self_inscription") else "Not visible", alive_count, FitnessGameRules.format_number(protagonist_energy), controlled_by_protagonist]
		"tech_consciousness_migration":
			return "When original body death pressure nears: protagonist >= 45, death risk >= 3%%, or carrier engineering visible. Now: protagonist age %d, risk %s%%, carrier engineering %s." % [protagonist_age, FitnessGameRules.format_number(protagonist_death_risk * 100.0), "Visible" if visible_ids.has("tech_carrier_engineering") else "Not visible"]
		"tech_consciousness_negotiation":
			return "After consciousness copy or transfer-out. Now: copies %d, departed bodies %d." % [copied_count, departed_count]
		"tech_group_mind":
			return "After multiple consciousness factions or protagonist controls multiple bodies. Now: factions %d/2, protagonist bodies %d/3." % [active_faction_count, controlled_by_protagonist]
		_:
			return "No dedicated explanation for this node yet."


func _refresh_research_explanation() -> void:
	if research_explanation_lbl == null:
		return
	if research_selected_technology_id.is_empty():
		research_explanation_lbl.text = "Click a tech node to see why it appeared and what's still missing."
		return
	var visible_ids := _research_visible_technology_ids()
	var state_text := "Visibility conditions met" if visible_ids.has(research_selected_technology_id) else "Visibility conditions not met"
	var mode_text := "Showing all nodes; visibility still judged by actual scene." if research_show_all_nodes else "Normal display mode."
	var progress := int(research_progress_cycles.get(research_selected_technology_id, 0))
	var required_cycles := ResearchUnlockRegistry.required_cycles()
	var period_cost := ResearchUnlockRegistry.research_period_cost(research_selected_technology_id)
	research_explanation_lbl.text = "%s | Cycle %s | Progress %d/%d | Total resources %s | %s | %s\nFunction: %s\nImpact: %s\n%s" % [
		_research_technology_name(research_selected_technology_id),
		FitnessGameRules.format_number(period_cost),
		progress,
		required_cycles,
		FitnessGameRules.format_number(ResearchUnlockRegistry.research_cost(research_selected_technology_id)),
		state_text,
		mode_text,
		ResearchUnlockRegistry.effect_description(research_selected_technology_id),
		ResearchUnlockRegistry.main_screen_impact(research_selected_technology_id),
		_research_technology_reason(research_selected_technology_id, _research_scene_metrics(), visible_ids),
	]


func _research_lineage_connected_relative_count(base_id: String) -> int:
	if base_id.is_empty() or not individual_defs.has(base_id):
		return 0
	var visited: Dictionary = {base_id: true}
	var frontier: Array[String] = [base_id]
	while not frontier.is_empty():
		var current_id: String = frontier.pop_front()
		var current: Dictionary = individual_defs[current_id] as Dictionary
		for parent_id in [str(current.get("father", "")), str(current.get("mother", ""))]:
			if parent_id.is_empty() or not individual_defs.has(parent_id) or visited.has(parent_id):
				continue
			visited[parent_id] = true
			frontier.append(parent_id)
		for key in individual_defs.keys():
			var child_id := str(key)
			if visited.has(child_id):
				continue
			var child := individual_defs[child_id] as Dictionary
			if str(child.get("father", "")) == current_id or str(child.get("mother", "")) == current_id:
				visited[child_id] = true
				frontier.append(child_id)
	return maxi(0, visited.size() - 1)


func _research_scene_metrics() -> Dictionary:
	var alive_count := 0
	var reproductive_count := 0
	var child_count := 0
	var juvenile_count := 0
	var protagonist_child_count := 0
	var protagonist_lineage_relative_count := 0
	var unrelated_opposite_17_40_count := 0
	var outsider_count := 0
	var low_fertility_count := 0
	var damaged_count := 0
	var copied_count := 0
	var departed_count := 0
	var max_age := 0
	var max_inbreeding := 0.0
	var total_energy := 0.0
	var max_death_risk := 0.0
	var active_factions: Dictionary = {}
	var controlled_by_protagonist := 0
	var protagonist_age := 0
	var protagonist_death_risk := 0.0
	var protagonist_energy := 0.0
	var protagonist_selected := not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id)
	var relationship_matrix := _build_additive_relationship_matrix() if not individual_defs.is_empty() else {}
	if protagonist_selected:
		protagonist_lineage_relative_count = _research_lineage_connected_relative_count(population_protagonist_id)
	for item in individual_defs.values():
		var info: Dictionary = FitnessGameRules.ensure_member_state(item as Dictionary)
		var iid := str(info.get("id", ""))
		var alive := bool(info.get("alive", true))
		var age := int(info.get("age", 0))
		var fertility := float(info.get("fertility", 1.0))
		var health := float(info.get("health", 1.0))
		var energy := float(info.get("energy", 0.0))
		var own_inbreeding := _game_member_own_inbreeding(iid)
		if alive:
			alive_count += 1
			total_energy += energy
			if age >= 15 and age <= 50 and fertility >= 0.25:
				reproductive_count += 1
			if age <= 12:
				juvenile_count += 1
			if fertility < 0.72:
				low_fertility_count += 1
			if health < 0.90:
				damaged_count += 1
			var death_risk := FitnessGameRules.yearly_death_probability(info, own_inbreeding, float(game_state.get("survival_allocation", 35.0)))
			max_death_risk = maxf(max_death_risk, death_risk)
			if iid == population_protagonist_id:
				protagonist_age = age
				protagonist_death_risk = death_risk
				protagonist_energy = energy
		max_age = maxi(max_age, age)
		max_inbreeding = maxf(max_inbreeding, own_inbreeding)
		if not str(info.get("father", "")).is_empty() or not str(info.get("mother", "")).is_empty():
			child_count += 1
		if protagonist_selected and (str(info.get("father", "")) == population_protagonist_id or str(info.get("mother", "")) == population_protagonist_id):
			protagonist_child_count += 1
		if bool(info.get("is_outsider", false)) or str(info.get("population_origin", "")) == "introduced":
			outsider_count += 1
		if not str(info.get("copied_consciousness_from", "")).is_empty():
			copied_count += 1
			active_factions[str(info.get("controller_faction_id", iid))] = true
		if bool(info.get("consciousness_departed", false)):
			departed_count += 1
		if protagonist_selected and _population_is_in_protagonist_consciousness(iid):
			controlled_by_protagonist += 1
	var average_energy := total_energy / float(maxi(1, alive_count))
	var average_inbreeding := _game_average_inbreeding()
	var max_relationship := 0.0
	for a_key in individual_defs.keys():
		var a_id := str(a_key)
		for b_key in individual_defs.keys():
			var b_id := str(b_key)
			if a_id >= b_id:
				continue
			max_relationship = maxf(max_relationship, _relationship_matrix_get(relationship_matrix, a_id, b_id))
	if protagonist_selected:
		var protagonist := individual_defs[population_protagonist_id] as Dictionary
		var protagonist_sex := str(protagonist.get("sex", "U"))
		for key in individual_defs.keys():
			var iid := str(key)
			if iid == population_protagonist_id:
				continue
			var info := individual_defs[iid] as Dictionary
			if not bool(info.get("alive", true)):
				continue
			var age := int(info.get("age", 0))
			if age < 17 or age > 40:
				continue
			var sex := str(info.get("sex", "U"))
			if protagonist_sex == "U" or sex == "U" or sex == protagonist_sex:
				continue
			if _relationship_matrix_get(relationship_matrix, population_protagonist_id, iid) <= 0.0001:
				unrelated_opposite_17_40_count += 1
	return {
		"alive_count": alive_count,
		"reproductive_count": reproductive_count,
		"child_count": child_count,
		"juvenile_count": juvenile_count,
		"protagonist_child_count": protagonist_child_count,
		"protagonist_lineage_relative_count": protagonist_lineage_relative_count,
		"unrelated_opposite_17_40_count": unrelated_opposite_17_40_count,
		"outsider_count": outsider_count,
		"low_fertility_count": low_fertility_count,
		"damaged_count": damaged_count,
		"copied_count": copied_count,
		"departed_count": departed_count,
		"active_faction_count": active_factions.size(),
		"controlled_by_protagonist": controlled_by_protagonist,
		"max_age": max_age,
		"max_inbreeding": max_inbreeding,
		"average_inbreeding": average_inbreeding,
		"average_energy": average_energy,
		"max_death_risk": max_death_risk,
		"max_relationship": max_relationship,
		"protagonist_selected": protagonist_selected,
		"protagonist_age": protagonist_age,
		"protagonist_death_risk": protagonist_death_risk,
		"protagonist_energy": protagonist_energy,
		"started": bool(game_state.get("started", false)),
		"turn": int(game_state.get("turn", 0)),
	}


func _research_visible_technology_ids() -> Array[String]:
	var m := _research_scene_metrics()
	var ids: Array[String] = []
	var alive_count := int(m.get("alive_count", 0))
	var reproductive_count := int(m.get("reproductive_count", 0))
	var child_count := int(m.get("child_count", 0))
	var juvenile_count := int(m.get("juvenile_count", 0))
	var protagonist_child_count := int(m.get("protagonist_child_count", 0))
	var protagonist_lineage_relative_count := int(m.get("protagonist_lineage_relative_count", 0))
	var unrelated_opposite_17_40_count := int(m.get("unrelated_opposite_17_40_count", 0))
	var outsider_count := int(m.get("outsider_count", 0))
	var low_fertility_count := int(m.get("low_fertility_count", 0))
	var damaged_count := int(m.get("damaged_count", 0))
	var copied_count := int(m.get("copied_count", 0))
	var departed_count := int(m.get("departed_count", 0))
	var active_faction_count := int(m.get("active_faction_count", 0))
	var controlled_by_protagonist := int(m.get("controlled_by_protagonist", 0))
	var max_age := int(m.get("max_age", 0))
	var protagonist_age := int(m.get("protagonist_age", 0))
	var max_inbreeding := float(m.get("max_inbreeding", 0.0))
	var average_inbreeding := float(m.get("average_inbreeding", 0.0))
	var average_energy := float(m.get("average_energy", 0.0))
	var max_death_risk := float(m.get("max_death_risk", 0.0))
	var protagonist_death_risk := float(m.get("protagonist_death_risk", 0.0))
	var protagonist_energy := float(m.get("protagonist_energy", 0.0))
	var max_relationship := float(m.get("max_relationship", 0.0))
	var protagonist_selected := bool(m.get("protagonist_selected", false))
	var started := bool(m.get("started", false))
	var turn := int(m.get("turn", 0))
	ids.append("tech_body_maintenance")
	if protagonist_child_count >= 1 and protagonist_lineage_relative_count >= 7:
		ids.append("tech_bloodline_mapping")
	if protagonist_selected or started:
		ids.append("tech_personality_computation")
	if started and (average_energy < 50.0 or turn >= 4 or alive_count >= 8):
		ids.append("tech_metabolic_scheduling")
	if started and (damaged_count >= 2 or max_age >= 35 or max_death_risk >= 0.010):
		ids.append("tech_tissue_repair")
	if child_count >= 2 or juvenile_count >= 2:
		ids.append("tech_developmental_shaping")
	if ids.has("tech_bloodline_mapping") and unrelated_opposite_17_40_count >= 3:
		ids.append("tech_pairing_calculation")
	if ids.has("tech_metabolic_scheduling") and (average_energy < 42.0 or alive_count >= 12):
		ids.append("tech_resource_internalization")
	if (ids.has("tech_metabolic_scheduling") or ids.has("tech_developmental_shaping")) and (outsider_count >= 2 or alive_count >= 14 or average_energy < 44.0):
		ids.append("tech_environmental_adaptation")
	if ids.has("tech_tissue_repair") and (max_age >= 45 or max_death_risk >= 0.020 or protagonist_age >= 42):
		ids.append("tech_aging_control")
	if ids.has("tech_pairing_calculation") and (child_count >= 3 or started and reproductive_count >= 5):
		ids.append("tech_embryo_craft")
	if ids.has("tech_embryo_craft") and (max_inbreeding >= 0.08 or low_fertility_count >= 2 or average_inbreeding >= 0.04):
		ids.append("tech_gamete_engineering")
	if ids.has("tech_embryo_craft") and (max_age >= 38 or damaged_count >= 2 or low_fertility_count >= 2):
		ids.append("tech_external_gestation")
	if ids.has("tech_gamete_engineering") and (child_count >= 5 or max_inbreeding >= 0.12 or max_relationship >= 0.50):
		ids.append("tech_genetic_direction_control")
	if ids.has("tech_gamete_engineering") and (reproductive_count >= 5 or outsider_count >= 2 or alive_count >= 12):
		ids.append("tech_parental_recombination")
	if ids.has("tech_aging_control") and (max_age >= 55 or max_death_risk >= 0.040):
		ids.append("tech_body_part_engineering")
	if ids.has("tech_tissue_repair") and (protagonist_selected and (max_age >= 35 or damaged_count >= 2)):
		ids.append("tech_neural_interface")
	if (ids.has("tech_genetic_direction_control") or ids.has("tech_parental_recombination")) and (outsider_count >= 2 or alive_count >= 16 or average_inbreeding >= 0.06):
		ids.append("tech_genetic_diffusion")
	if ids.has("tech_body_part_engineering") and (ids.has("tech_external_gestation") or protagonist_death_risk >= 0.030):
		ids.append("tech_carrier_engineering")
	if ids.has("tech_neural_interface") and ids.has("tech_personality_computation"):
		ids.append("tech_self_inscription")
	if ids.has("tech_self_inscription") and (alive_count >= 8 and (protagonist_energy >= 60.0 or controlled_by_protagonist > 0)):
		ids.append("tech_consciousness_copy")
	if ids.has("tech_self_inscription") and (protagonist_age >= 45 or protagonist_death_risk >= 0.030 or ids.has("tech_carrier_engineering")):
		ids.append("tech_consciousness_migration")
	if (ids.has("tech_consciousness_copy") and copied_count > 0) or (ids.has("tech_consciousness_migration") and departed_count > 0):
		ids.append("tech_consciousness_negotiation")
	if ids.has("tech_genetic_diffusion") and (alive_count >= 20 or active_faction_count > 0):
		ids.append("tech_lineage_maintenance")
	if ids.has("tech_consciousness_negotiation") and (active_faction_count >= 2 or controlled_by_protagonist >= 3):
		ids.append("tech_group_mind")
	if ids.has("tech_group_mind") and ids.has("tech_genetic_diffusion"):
		ids.append("tech_lineage_maintenance")
	# Scene conditions can't skip tech arrows: only visible/researchable when prerequisites are settled (including root nodes).
	var researched := _researched_technology_ids()
	var filtered: Array[String] = []
	var seen: Dictionary = {}
	for tech_id in ids:
		var id := str(tech_id)
		if seen.has(id):
			continue
		if not ResearchUnlockRegistry.prerequisites_satisfied(id, researched):
			continue
		seen[id] = true
		filtered.append(id)
	# Root nodes always visible (no prerequisites) so scene conditions don't miss the start.
	for root_id in ResearchUnlockRegistry.root_technology_ids():
		if seen.has(root_id):
			continue
		seen[root_id] = true
		filtered.append(root_id)
	return filtered


func _research_effect_signature() -> String:
	return "%d|%d|%s|%s|%s" % [
		int(game_state.get("turn", 0)),
		individual_defs.size(),
		str(game_state.get("started", false)),
		population_protagonist_id,
		population_selected_id,
	]


func _research_effect_lookup() -> Dictionary:
	var signature := _research_effect_signature()
	if signature != research_effect_cache_signature:
		research_effect_cache_signature = signature
		research_effect_cache_lookup.clear()
		for technology_id in _research_visible_technology_ids():
			research_effect_cache_lookup[str(technology_id)] = true
	return research_effect_cache_lookup


func _research_has_technology(technology_id: String) -> bool:
	return research_active_effect_ids.has(technology_id)


func _research_invalidate_effect_cache() -> void:
	research_effect_cache_signature = ""


func _research_effect_columns() -> Array[Dictionary]:
	return [
		{
			"title": "Accessible / Realistic",
			"items": [
				{"id": "tech_body_maintenance", "label": "Body Maintenance"},
				{"id": "tech_metabolic_scheduling", "label": "Metabolic Scheduling"},
				{"id": "tech_tissue_repair", "label": "Tissue Repair"},
				{"id": "tech_developmental_shaping", "label": "Developmental Shaping"},
				{"id": "tech_resource_internalization", "label": "Resource Internalization"},
				{"id": "tech_environmental_adaptation", "label": "Environmental Adaptation"},
				{"id": "tech_aging_control", "label": "Aging Control"},
				{"id": "tech_embryo_craft", "label": "Embryo Craft"},
				{"id": "tech_gamete_engineering", "label": "Gamete Engineering"},
				{"id": "tech_external_gestation", "label": "External Gestation"},
			],
		},
		{
			"title": "Obscure / Wired In",
			"items": [
				{"id": "tech_neural_interface", "label": "Neural Interface"},
				{"id": "tech_genetic_direction_control", "label": "Genetic Direction Control"},
				{"id": "tech_parental_recombination", "label": "Parental Recombination"},
				{"id": "tech_body_part_engineering", "label": "Body-Part Engineering"},
				{"id": "tech_carrier_engineering", "label": "Carrier Engineering"},
				{"id": "tech_consciousness_copy", "label": "Consciousness Copy"},
				{"id": "tech_consciousness_migration", "label": "Consciousness Migration"},
				{"id": "tech_lineage_maintenance", "label": "Lineage Maintenance"},
			],
		},
		{
			"title": "Not Implemented",
			"items": [
				{"id": "tech_personality_computation", "label": "Personality Computation"},
				{"id": "tech_group_mind", "label": "Group Mind"},
			],
		},
	]


func _make_research_effect_toggle_btn(label: String, technology_id: String, disabled: bool) -> Button:
	var button := Button.new()
	button.text = label
	button.toggle_mode = true
	button.disabled = disabled
	button.custom_minimum_size = Vector2(roundi(168.0 * ui_scale), roundi(36.0 * ui_scale))
	_fs(button, 10.0)
	_fc(button, Color(0.86, 0.90, 0.96) if not disabled else Color(0.50, 0.52, 0.58))
	var normal_border := Color(0.32, 0.40, 0.56, 0.92) if not disabled else Color(0.20, 0.22, 0.28, 0.70)
	button.add_theme_stylebox_override("normal", _S(Color(0.065, 0.075, 0.105, 0.90), normal_border, 1, 7))
	button.add_theme_stylebox_override("hover", _S(Color(0.10, 0.13, 0.18, 0.96), Color(0.52, 0.72, 0.96, 0.98), 1, 7))
	button.add_theme_stylebox_override("pressed", _S(Color(0.12, 0.22, 0.16, 0.98), Color(0.42, 0.94, 0.52, 1.0), 2, 7))
	button.tooltip_text = ResearchUnlockRegistry.main_screen_impact(technology_id)
	if not disabled:
		button.pressed.connect(_toggle_research_effect.bind(technology_id))
	return button


func _build_research_effect_toggle_panel(parent: Control) -> void:
	research_effect_toggle_panel = PanelContainer.new()
	research_effect_toggle_panel.name = "ResearchEffectTogglePanel"
	research_effect_toggle_panel.z_index = 910
	research_effect_toggle_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	research_effect_toggle_panel.anchor_left = 0.0
	research_effect_toggle_panel.anchor_right = 0.0
	research_effect_toggle_panel.anchor_top = 1.0
	research_effect_toggle_panel.anchor_bottom = 1.0
	research_effect_toggle_panel.offset_left = roundi(10.0 * ui_scale)
	research_effect_toggle_panel.offset_right = roundi(640.0 * ui_scale)
	research_effect_toggle_panel.offset_top = roundi(-410.0 * ui_scale)
	research_effect_toggle_panel.offset_bottom = roundi(-14.0 * ui_scale)
	var panel_style := _S(Color(0.035, 0.045, 0.07, 0.78), Color(0.35, 0.48, 0.64, 0.75), 1, 10)
	panel_style.content_margin_left = roundi(8.0 * ui_scale)
	panel_style.content_margin_right = roundi(8.0 * ui_scale)
	panel_style.content_margin_top = roundi(8.0 * ui_scale)
	panel_style.content_margin_bottom = roundi(8.0 * ui_scale)
	research_effect_toggle_panel.add_theme_stylebox_override("panel", panel_style)
	parent.add_child(research_effect_toggle_panel)
	var root := VBoxContainer.new()
	_sep(root, 6.0)
	research_effect_toggle_panel.add_child(root)
	var title := _lbl("Tech Effect Toggles (all OFF by default)", 12.0, Color(0.95, 0.88, 0.62))
	root.add_child(title)
	var columns := HBoxContainer.new()
	_sep(columns, 8.0)
	root.add_child(columns)
	var column_defs := _research_effect_columns()
	for column_index in range(column_defs.size()):
		var column := column_defs[column_index] as Dictionary
		var box := VBoxContainer.new()
		_sep(box, 4.0)
		columns.add_child(box)
		var header := _lbl(str(column.get("title", "")), 11.0, Color(0.62, 0.78, 0.96))
		box.add_child(header)
		var disabled_column := column_index == 2
		for item in column.get("items", []) as Array:
			var def := item as Dictionary
			var technology_id := str(def.get("id", ""))
			var button := _make_research_effect_toggle_btn(str(def.get("label", technology_id)), technology_id, disabled_column)
			box.add_child(button)
			research_effect_toggle_buttons[technology_id] = button
	_refresh_research_effect_toggle_buttons()


func _toggle_research_effect(technology_id: String) -> void:
	if technology_id.is_empty():
		return
	if research_active_effect_ids.has(technology_id):
		research_active_effect_ids.erase(technology_id)
	else:
		research_active_effect_ids[technology_id] = true
		research_progress_cycles.erase(technology_id)
	_research_invalidate_effect_cache()
	_refresh_research_effect_toggle_buttons()
	_refresh_game_ui()
	_refresh_population_tree_ui()
	if population_status_lbl != null:
		population_status_lbl.text = "Tech effect %s: %s" % [
			"ON" if research_active_effect_ids.has(technology_id) else "OFF",
			_research_technology_name(technology_id),
		]
	_save_population_state_to_disk()


func _refresh_research_effect_toggle_buttons() -> void:
	for key in research_effect_toggle_buttons.keys():
		var technology_id := str(key)
		var button := research_effect_toggle_buttons[technology_id] as Button
		if button == null:
			continue
		button.set_pressed_no_signal(research_active_effect_ids.has(technology_id))


func _refresh_research_tree_visibility() -> void:
	if research_tree_editor == null:
		return
	_research_invalidate_effect_cache()
	research_tree_editor.set_visible_node_ids(_research_visible_technology_ids())
	research_tree_editor.set_show_all_nodes(research_show_all_nodes)
	if research_show_all_btn != null:
		research_show_all_btn.text = "Restore Normal View" if research_show_all_nodes else "Show All"
	_refresh_research_explanation()
	_refresh_population_view_toggle_buttons()


func _research_visible_technology_lookup() -> Array[String]:
	if research_show_all_nodes:
		return ResearchUnlockRegistry.all_view_technology_ids()
	return _research_visible_technology_ids()


func _researched_technology_ids() -> Array[String]:
	var result: Array[String] = []
	for key in research_active_effect_ids.keys():
		result.append(str(key))
	return result


func _population_view_unlocked(mode: String) -> bool:
	if research_show_all_nodes:
		return true
	if mode == "gene_shares":
		return true
	# View = curriculum need path OR tech path.
	var need_flags := OpeningCampaignCurriculum.views_unlocked_by_need(_curriculum_progress())
	if mode == "own_consciousness" and not game_consciousness_enabled and not bool(need_flags.get(mode, false)):
		return false
	return ResearchUnlockRegistry.can_use_view_with_need(mode, _researched_technology_ids(), need_flags)


func _make_population_view_toggle_btn(label: String, mode: String, hint: String) -> Button:
	var button := Button.new()
	button.text = label
	button.toggle_mode = true
	button.tooltip_text = hint
	button.custom_minimum_size = Vector2(roundi(150.0 * ui_scale), roundi(42.0 * ui_scale))
	_fs(button, 12.0)
	_fc(button, Color(0.86, 0.90, 0.96))
	button.add_theme_stylebox_override("normal", _S(Color(0.07, 0.08, 0.12, 0.88), Color(0.28, 0.38, 0.52, 0.86), 1, 8))
	button.add_theme_stylebox_override("hover", _S(Color(0.11, 0.14, 0.20, 0.94), Color(0.52, 0.72, 0.96, 0.95), 1, 8))
	button.add_theme_stylebox_override("pressed", _S(Color(0.14, 0.24, 0.34, 0.98), Color(0.35, 0.85, 1.0, 1.0), 2, 8))
	button.pressed.connect(_set_population_view_mode.bind(mode))
	return button


func _build_population_view_toggle_panel(parent: Control) -> void:
	population_view_toggle_panel = PanelContainer.new()
	population_view_toggle_panel.name = "PopulationViewTogglePanel"
	population_view_toggle_panel.z_index = 900
	population_view_toggle_panel.position = Vector2(roundi(10.0 * ui_scale), roundi(16.0 * ui_scale))
	population_view_toggle_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := _S(Color(0.035, 0.045, 0.07, 0.72), Color(0.30, 0.45, 0.62, 0.70), 1, 10)
	panel_style.content_margin_left = roundi(6.0 * ui_scale)
	panel_style.content_margin_right = roundi(6.0 * ui_scale)
	panel_style.content_margin_top = roundi(6.0 * ui_scale)
	panel_style.content_margin_bottom = roundi(6.0 * ui_scale)
	population_view_toggle_panel.add_theme_stylebox_override("panel", panel_style)
	parent.add_child(population_view_toggle_panel)
	var box := VBoxContainer.new()
	_sep(box, 5.0)
	population_view_toggle_panel.add_child(box)
	var view_defs: Array[Dictionary] = [
		{"mode": "kinship_self", "label": "Kinship to Me", "hint": "Show each individual's kinship to current consciousness baseline"},
		{"mode": "kinship_selected", "label": "Kinship to Selection", "hint": "Show each individual's kinship to current selection"},
		{"mode": "own_inbreeding", "label": "Own Inbreeding", "hint": "Show each individual's own inbreeding coefficient"},
		{"mode": "own_consciousness", "label": "My Consciousness", "hint": "Show bodies controlled by protagonist consciousness"},
		{"mode": "all_consciousness", "label": "Consciousness Factions", "hint": "Toggle consciousness control; when ON shows all consciousness factions"},
		{"mode": "gene_shares", "label": "Shareholding Genes", "hint": "Toggle shareholding gene sources; when ON shows share arrows and allows shareholding offspring"},
		{"mode": "fitness", "label": "Fitness", "hint": "Show fitness with each individual as baseline"},
		{"mode": "resource", "label": "Resources", "hint": "Show each individual's current resources"},
		{"mode": "health", "label": "Health", "hint": "Show each individual's current health"},
		{"mode": "fertility", "label": "Fertility", "hint": "Show each individual's current fertility"},
		{"mode": "strategy_plane", "label": "Strategy Plane", "hint": "Show niche tendency from heritable strategy parameters"},
	]
	for item: Dictionary in view_defs:
		var mode := str(item.get("mode", ""))
		var button := _make_population_view_toggle_btn(str(item.get("label", "")), mode, str(item.get("hint", "")))
		box.add_child(button)
		population_view_toggle_buttons[mode] = button
	_refresh_population_view_toggle_buttons()


func _set_population_view_mode(mode: String) -> void:
	if not _population_view_unlocked(mode):
		if population_status_lbl != null:
			population_status_lbl.text = ResearchUnlockRegistry.locked_view_hint(mode)
		_refresh_population_view_toggle_buttons()
		return
	if mode == "gene_shares":
		_toggle_gene_shares_feature()
		return
	if mode == "all_consciousness":
		_toggle_consciousness_feature()
		return
	if mode == "own_consciousness" and not game_consciousness_enabled:
		_set_consciousness_feature_enabled(true, false)
	if mode == "kinship_self":
		population_view_mode.erase("kinship_selected")
	elif mode == "kinship_selected":
		population_view_mode.erase("kinship_self")
	if population_view_mode.has(mode):
		population_view_mode.erase(mode)
	else:
		population_view_mode[mode] = true
	if mode == "fitness":
		game_state["viewed_fitness"] = true
		_game_update_objectives(false)
	if mode == "own_inbreeding":
		game_state["viewed_inbreeding"] = true
		_game_update_objectives(false)
	if population_view_mode.has(mode):
		_curriculum_note_event("view_%s" % mode)
	population_coefficient_mode = ""
	population_coefficient_base_id = ""
	population_coefficient_values.clear()
	population_view_values.clear()
	_refresh_population_view_toggle_buttons()
	_refresh_population_tree_ui()
	_refresh_strategy_plane_view()


func _refresh_population_view_toggle_buttons() -> void:
	var visible_tech_ids := _research_visible_technology_lookup()
	for key in population_view_toggle_buttons.keys():
		var mode := str(key)
		var button := population_view_toggle_buttons[mode] as Button
		if button == null:
			continue
		var unlocked := _population_view_unlocked(mode)
		button.disabled = not unlocked
		var use_hint := ResearchUnlockRegistry.view_use_hint(mode)
		button.tooltip_text = use_hint if unlocked else "%s\n%s" % [use_hint, ResearchUnlockRegistry.locked_view_hint(mode)]
		if not unlocked and population_view_mode.has(mode):
			population_view_mode.erase(mode)
		if mode == "gene_shares":
			button.set_pressed_no_signal(game_gene_shares_enabled)
		elif mode == "all_consciousness":
			button.set_pressed_no_signal(game_consciousness_enabled)
		else:
			button.set_pressed_no_signal(population_view_mode.has(mode))


func _refresh_strategy_plane_view() -> void:
	if strategy_plane_view == null:
		return
	strategy_plane_view.visible = population_view_mode.has("strategy_plane")
	if strategy_plane_view.visible:
		strategy_plane_view.set_data(individual_defs, population_protagonist_id, population_selected_id)


func _on_strategy_plane_individual_selected(individual_id: String) -> void:
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return
	population_selected_id = individual_id
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_refresh_game_ui()


func _return_to_menu() -> void:
	if menu_scene_path.is_empty():
		return
	get_tree().change_scene_to_file(menu_scene_path)


func _show_research_tree_screen() -> void:
	# Opening and main game share one entry: real tech tree (three lanes + prerequisite arrows).
	if population_screen != null:
		population_screen.visible = false
	if player_interaction_screen != null:
		player_interaction_screen.visible = false
	if technology_comparison_screen != null:
		technology_comparison_screen.visible = false
	if research_tree_screen != null:
		research_tree_screen.visible = true
		_refresh_research_tree_visibility()
	_game_log_event("Tech tree: Growth / Reproduction / Consciousness. Root nodes without prerequisites first; others need arrow prerequisites.")


func _hide_all_player_surfaces() -> void:
	if population_screen != null:
		population_screen.visible = false
	if research_tree_screen != null:
		research_tree_screen.visible = false
	if player_interaction_screen != null:
		player_interaction_screen.visible = false
	if technology_comparison_screen != null:
		technology_comparison_screen.visible = false


func _build_player_interaction_screen() -> void:
	player_interaction_screen = PlayerInteractionScreen.new()
	_full(player_interaction_screen)
	player_interaction_screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_interaction_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	player_interaction_screen.visible = false
	player_interaction_screen.back_requested.connect(_on_player_interaction_back_requested)
	player_interaction_screen.research_requested.connect(_show_research_tree_screen)
	player_interaction_screen.individual_selected.connect(_on_player_interaction_individual_selected)
	player_interaction_screen.action_requested.connect(_on_player_interaction_action_requested)
	player_interaction_screen.research_action_requested.connect(_on_player_interaction_research_action_requested)
	player_interaction_screen.cheat_mode_toggled.connect(_set_acceptance_cheat_enabled)
	player_interaction_screen.survival_tick_requested.connect(_on_player_interaction_survival_tick)
	player_interaction_screen.desk_pause_changed.connect(_on_player_desk_pause_changed)
	player_interaction_screen.desk_speed_changed.connect(_on_player_desk_speed_changed)
	player_interaction_screen.campaign_enter_requested.connect(_enter_campaign_from_opening)
	player_interaction_screen.skip_task_requested.connect(_on_player_interaction_skip_task_requested)
	if player_interaction_screen.has_signal("practice_celebrate_finished"):
		player_interaction_screen.practice_celebrate_finished.connect(_on_practice_celebrate_finished)
	if player_interaction_screen.has_signal("desk_view_toggled"):
		player_interaction_screen.desk_view_toggled.connect(_on_desk_view_toggled)
	if player_interaction_screen.has_signal("task_jump_requested"):
		player_interaction_screen.task_jump_requested.connect(_on_opening_task_jump_requested)
	add_child(player_interaction_screen)


func _build_technology_comparison_screen() -> void:
	technology_comparison_screen = TechnologyComparisonScreen.new()
	_full(technology_comparison_screen)
	technology_comparison_screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	technology_comparison_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	technology_comparison_screen.visible = false
	technology_comparison_screen.close_requested.connect(_show_population_family)
	technology_comparison_screen.set_main_step_callback(Callable(self, "_technology_comparison_step_with_main_logic"))
	add_child(technology_comparison_screen)


func _show_player_desk_menu(anchor: Control) -> void:
	if player_desk_menu == null or anchor == null:
		return
	player_desk_menu.clear()
	player_desk_menu.add_item("Open Desk", 0)
	player_desk_menu.add_item("Restart Desk", 1)
	var rect := anchor.get_global_rect()
	player_desk_menu.position = Vector2i(rect.position + Vector2(0.0, rect.size.y + 4.0))
	player_desk_menu.popup()


func _on_player_desk_menu_id_pressed(id: int) -> void:
	match id:
		0:
			_show_full_player_desk()
		1:
			_start_opening_chapter_desk()
		_:
			pass


func _show_full_player_desk() -> void:
	# Main path is the opening salvage table, not the cluttered 'main desk'.
	_start_opening_chapter_desk_continue()


func _start_opening_chapter_desk() -> void:
	player_desk_mode = "opening"
	research_show_all_nodes = false
	desk_view_modes.clear()
	game_state["announced_view_unlocks"] = {}
	_set_acceptance_cheat_enabled(false, false)
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		var default_pid := _find_default_protagonist_id()
		if not default_pid.is_empty():
			_set_population_protagonist(default_pid)
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Desk: no default protagonist yet; running survival with test funds.")
		_player_interaction_ensure_opening_test_funds()
		_opening_chapter_begin()
	else:
		if not bool(game_state.get("started", false)):
			_game_start()
		_player_interaction_ensure_opening_test_funds()
		_opening_chapter_begin()
		_game_log_event("Desk: protagonist %s. Items arrive gradually." % str((individual_defs[population_protagonist_id] as Dictionary).get("name", population_protagonist_id)))
	_show_player_interaction_screen()


func _start_opening_chapter_desk_continue() -> void:
	## Don't reset chapter: return to the same salvage table.
	player_desk_mode = "opening"
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		var default_pid := _find_default_protagonist_id()
		if not default_pid.is_empty():
			_set_population_protagonist(default_pid)
	if not bool(game_state.get("started", false)):
		_player_interaction_ensure_game_started()
	_player_interaction_ensure_opening_test_funds()
	if _opening_chapter_state().is_empty() or not game_state.has("opening_chapter"):
		_opening_chapter_begin()
	_show_player_interaction_screen()


func _opening_chapter_begin() -> void:
	var baseline := 0.0
	if not population_protagonist_id.is_empty():
		baseline = _calculate_population_fitness(_game_fitness_origin_id())
	var progress := OpeningCampaignCurriculum.default_progress()
	_curriculum_save(progress)
	game_state["opening_chapter"] = {
		"act": 1,
		"survival_count": 0,
		"work_count": 0,
		"growth_count": 0,
		"body_done": false,
		"done": false,
		"baseline_fitness": baseline,
		"ending_fitness": baseline,
		"banner": OpeningCampaignCurriculum.progress_summary(progress),
		"line": OpeningCampaignCurriculum.lesson_for_current(progress),
	}
	game_state["campaign_from_opening"] = false
	game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), OpeningCampaignCurriculum.MAX_TURNS_FOR_CAMPAIGN)
	game_state["announced_view_unlocks"] = {}
	desk_view_modes.clear()
	_opening_funds_set(_opening_funds_read_body_or_default())
	_game_log_event("Start. Fitness baseline %s. Mainline unfolds slowly on this desk." % _format_population_coefficient(baseline))
	_game_log_event(OpeningCampaignCurriculum.lesson_for_current(progress))
	# Show current task from zero after start; green text 3s if already satisfied
	call_deferred("_curriculum_try_present_or_celebrate")


func _opening_funds_read_body_or_default() -> float:
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		var body := individual_defs[population_protagonist_id] as Dictionary
		if body.has("energy"):
			return float(body.get("energy", FitnessGameRules.DEFAULT_ENERGY))
	return FitnessGameRules.DEFAULT_ENERGY


func _opening_funds_get() -> float:
	if game_state.has("opening_desk_funds"):
		return float(game_state.get("opening_desk_funds", FitnessGameRules.DEFAULT_ENERGY))
	return _opening_funds_read_body_or_default()


func _opening_funds_set(amount: float) -> void:
	# Ledger is the opening desk's source of truth; normalize must not drop this key.
	game_state["opening_desk_funds"] = float(amount)
	game_state["energy"] = float(amount)
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		var body := individual_defs[population_protagonist_id] as Dictionary
		body["energy"] = float(amount)
		individual_defs[population_protagonist_id] = body


func _opening_funds_add(delta: float) -> float:
	var next_amount := _opening_funds_get() + delta
	_opening_funds_set(next_amount)
	return next_amount


func _opening_chapter_state() -> Dictionary:
	var state := game_state.get("opening_chapter", {}) as Dictionary
	if state.is_empty():
		return OpeningChapterRules.default_state(0.0)
	return state


func _opening_chapter_note(kind: String) -> void:
	if player_desk_mode != "opening":
		return
	match kind:
		"survival":
			_curriculum_note_event("survival")
			_curriculum_note_event("funds_above", 1, {"funds": _opening_funds_get()})
		"work":
			_curriculum_note_event("work")
			_curriculum_note_event("funds_above", 1, {"funds": _opening_funds_get()})
		"growth":
			_curriculum_note_event("growth")
		_:
			pass


func _continue_opening_into_campaign() -> void:
	## Continuous salvage: time verbs appear without changing desk or opening a new scene.
	if not bool(game_state.get("started", false)):
		if not _player_interaction_ensure_game_started():
			return
	var progress := _curriculum_progress()
	progress["body_done"] = true
	_curriculum_save(progress)
	game_state["campaign_from_opening"] = true
	game_state["unlocked_stage"] = maxi(0, OpeningCampaignCurriculum.campaign_stage(progress))
	game_state["objective_stage"] = int(game_state.get("unlocked_stage", 0))
	game_state["stage_entered_turn"] = int(game_state.get("turn", 1))
	game_state["growth_actions"] = maxi(int(game_state.get("growth_actions", 0)), int((progress.get("counters", {}) as Dictionary).get("growth", 0)))
	game_state["pending_help"] = true
	game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), OpeningCampaignCurriculum.MAX_TURNS_FOR_CAMPAIGN)
	player_desk_mode = "opening"
	var chapter := _opening_chapter_state().duplicate(true)
	chapter["body_done"] = true
	chapter["act"] = 3
	chapter["line"] = OpeningCampaignCurriculum.desk_line(progress)
	chapter["banner"] = OpeningCampaignCurriculum.progress_summary(progress)
	game_state["opening_chapter"] = chapter
	_game_update_objectives(false)
	_refresh_game_ui()
	_refresh_player_interaction_screen_if_visible()


func _enter_campaign_from_opening() -> void:
	## Legacy signal compat: continue salvage only, never switch to main desk.
	_continue_opening_into_campaign()
	player_desk_mode = "opening"
	_show_player_interaction_screen()


func _player_interaction_ensure_opening_test_funds() -> void:
	var start_funds := 28.0
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_opening_funds_set(start_funds)
		return
	var body := individual_defs[population_protagonist_id] as Dictionary
	if not body.has("energy"):
		body["energy"] = start_funds
		individual_defs[population_protagonist_id] = body
		_opening_funds_set(start_funds)
		_refresh_game_ui()
		return
	# Opening: tight starting funds if not seeded yet; don't start too rich.
	if not bool(game_state.get("opening_funds_seeded", false)):
		body["energy"] = start_funds
		individual_defs[population_protagonist_id] = body
		_opening_funds_set(start_funds)
		game_state["opening_funds_seeded"] = true
		_refresh_game_ui()
	else:
		game_state["opening_funds_seeded"] = true
		_opening_funds_set(float(body.get("energy", start_funds)))


func _on_player_interaction_back_requested() -> void:
	# Mainline stays on opening desk; don't send player back to kin graph/main desk.
	if player_desk_mode == "opening":
		_game_log_event("Mainline is on this desk. Tech tree from desk button; pedigree pool isn't where this run sends you.")
		_refresh_player_interaction_screen_if_visible()
		return
	_show_population_family()


func _show_player_interaction_screen() -> void:
	_hide_all_player_surfaces()
	if player_interaction_screen != null:
		player_interaction_screen.visible = true
		# set_data queues deferred rebuild to avoid stack contention on desk entry.
		player_interaction_screen.set_data(_player_interaction_snapshot())


func _show_technology_comparison_screen() -> void:
	_hide_all_player_surfaces()
	if technology_comparison_screen != null:
		technology_comparison_screen.visible = true
		technology_comparison_screen.set_data(_player_interaction_snapshot())


func _technology_comparison_step_with_main_logic(state: Dictionary, technology_id: String, active: bool) -> Dictionary:
	var saved := _technology_comparison_capture_main_state()
	technology_comparison_simulation_mode = true
	var comparison_rng_seed := int(state.get("comparison_rng_seed", 741103))
	var comparison_rng_step := int(state.get("comparison_rng_step", 0))
	seed(comparison_rng_seed + comparison_rng_step * 104729)
	_technology_comparison_load_state_into_main(state, technology_id, active)
	game_state["game_over"] = false
	game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), int(game_state.get("turn", 1)) + 120)
	var phase := str(state.get("comparison_phase", "player"))
	var result: Dictionary
	match phase:
		"npc":
			result = await _technology_comparison_step_one_npc(state)
		"settle":
			game_state["npc_acted_turn"] = int(game_state.get("turn", 1))
			await _game_advance_turn()
			result = _technology_comparison_export_state_from_main(state)
			result["comparison_phase"] = "player"
			result["comparison_npc_queue"] = []
			result["comparison_npc_processed"] = {}
			result["comparison_action_counts"] = {}
		_:
			_game_demo_keep_running_body_alive()
			await _game_run_auto_player_action()
			result = _technology_comparison_export_state_from_main(state)
			result["comparison_phase"] = "npc"
			result["comparison_npc_queue"] = _technology_comparison_npc_queue()
			result["comparison_npc_processed"] = {}
			result["comparison_action_counts"] = _technology_comparison_default_action_counts()
	result["comparison_rng_seed"] = comparison_rng_seed
	result["comparison_rng_step"] = comparison_rng_step + 1
	_technology_comparison_restore_main_state(saved)
	technology_comparison_simulation_mode = false
	randomize()
	return result


func _technology_comparison_capture_main_state() -> Dictionary:
	return {
		"individual_defs": individual_defs.duplicate(true),
		"game_state": game_state.duplicate(true),
		"current_individual_id": current_individual_id,
		"population_selected_id": population_selected_id,
		"population_protagonist_id": population_protagonist_id,
		"population_protagonist_baseline_fitness": population_protagonist_baseline_fitness,
		"population_consciousness_donor_id": population_consciousness_donor_id,
		"population_average_inbreeding": population_average_inbreeding,
		"research_active_effect_ids": research_active_effect_ids.duplicate(true),
		"research_progress_cycles": research_progress_cycles.duplicate(true),
		"game_gene_shares_enabled": game_gene_shares_enabled,
		"game_consciousness_enabled": game_consciousness_enabled,
		"game_turn_resolving": game_turn_resolving,
		"game_auto_demo_running": game_auto_demo_running,
		"game_auto_demo_paused": game_auto_demo_paused,
		"game_npc_playback_delay": game_npc_playback_delay,
		"game_defer_population_tree_refresh": game_defer_population_tree_refresh,
		"game_population_tree_refresh_pending": game_population_tree_refresh_pending,
		"game_member_inbreeding_dirty": game_member_inbreeding_dirty,
		"population_layout_dirty_ids": population_layout_dirty_ids.duplicate(true),
	}


func _technology_comparison_restore_main_state(saved: Dictionary) -> void:
	individual_defs = (saved.get("individual_defs", {}) as Dictionary).duplicate(true)
	game_state = (saved.get("game_state", FitnessGameRules.default_state()) as Dictionary).duplicate(true)
	current_individual_id = str(saved.get("current_individual_id", ""))
	population_selected_id = str(saved.get("population_selected_id", ""))
	population_protagonist_id = str(saved.get("population_protagonist_id", ""))
	population_protagonist_baseline_fitness = float(saved.get("population_protagonist_baseline_fitness", 0.0))
	population_consciousness_donor_id = str(saved.get("population_consciousness_donor_id", ""))
	population_average_inbreeding = float(saved.get("population_average_inbreeding", 0.0))
	research_active_effect_ids = (saved.get("research_active_effect_ids", {}) as Dictionary).duplicate(true)
	research_progress_cycles = (saved.get("research_progress_cycles", {}) as Dictionary).duplicate(true)
	game_gene_shares_enabled = bool(saved.get("game_gene_shares_enabled", false))
	game_consciousness_enabled = bool(saved.get("game_consciousness_enabled", false))
	game_turn_resolving = bool(saved.get("game_turn_resolving", false))
	game_auto_demo_running = bool(saved.get("game_auto_demo_running", false))
	game_auto_demo_paused = bool(saved.get("game_auto_demo_paused", false))
	game_npc_playback_delay = float(saved.get("game_npc_playback_delay", 0.75))
	game_defer_population_tree_refresh = bool(saved.get("game_defer_population_tree_refresh", false))
	game_population_tree_refresh_pending = bool(saved.get("game_population_tree_refresh_pending", false))
	game_member_inbreeding_dirty = bool(saved.get("game_member_inbreeding_dirty", true))
	population_layout_dirty_ids = (saved.get("population_layout_dirty_ids", {}) as Dictionary).duplicate(true)
	_research_invalidate_effect_cache()


func _technology_comparison_load_state_into_main(state: Dictionary, technology_id: String, active: bool) -> void:
	individual_defs.clear()
	var members := state.get("members", {}) as Dictionary
	for key in members.keys():
		var iid := str(key)
		if iid.is_empty():
			continue
		var info := FitnessGameRules.ensure_member_state((members[iid] as Dictionary).duplicate(true))
		info["id"] = iid
		individual_defs[iid] = info
	population_protagonist_id = str(state.get("protagonist_id", ""))
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		population_protagonist_id = _technology_comparison_first_alive_id()
	population_selected_id = str(state.get("selected_id", population_protagonist_id))
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		population_selected_id = population_protagonist_id
	current_individual_id = str(state.get("current_id", population_selected_id))
	if current_individual_id.is_empty() or not individual_defs.has(current_individual_id):
		current_individual_id = population_selected_id
	population_average_inbreeding = clampf(float(state.get("population_average_inbreeding", population_average_inbreeding)), 0.0, 0.5)
	game_state = FitnessGameRules.normalize_state((state.get("game_state", {}) as Dictionary).duplicate(true))
	game_state["started"] = true
	game_state["ended"] = false
	game_state["game_over"] = false
	game_state["victory"] = false
	game_state["unlocked_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE
	game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), int(game_state.get("turn", 1)) + 120)
	game_state["npc_acted_turn"] = mini(int(game_state.get("npc_acted_turn", 0)), int(game_state.get("turn", 1)) - 1)
	game_state["energy"] = _game_player_energy()
	if str(game_state.get("consciousness_origin_id", "")).is_empty():
		game_state["consciousness_origin_id"] = population_protagonist_id
	var base_effect_ids := state.get("active_research_effect_ids", []) as Array
	research_active_effect_ids.clear()
	research_progress_cycles = (state.get("research_progress_cycles", {}) as Dictionary).duplicate(true)
	for effect_item in base_effect_ids:
		var effect_id := str(effect_item)
		if not effect_id.is_empty() and effect_id != technology_id:
			research_active_effect_ids[effect_id] = true
	if active and not technology_id.is_empty():
		research_active_effect_ids[technology_id] = true
		research_progress_cycles.erase(technology_id)
	game_gene_shares_enabled = bool(state.get("gene_shares_enabled", false))
	if technology_id == "tech_parental_recombination":
		game_gene_shares_enabled = active
	game_consciousness_enabled = bool(state.get("consciousness_enabled", false))
	if _technology_comparison_is_consciousness_technology(technology_id):
		game_consciousness_enabled = active
	game_turn_resolving = false
	game_auto_demo_running = false
	game_auto_demo_paused = false
	game_npc_playback_delay = 0.0
	game_defer_population_tree_refresh = false
	game_population_tree_refresh_pending = false
	game_member_inbreeding_dirty = true
	population_layout_dirty_ids.clear()
	_research_invalidate_effect_cache()


func _technology_comparison_export_state_from_main(previous_state: Dictionary) -> Dictionary:
	var result := previous_state.duplicate(true)
	var members: Dictionary = {}
	for key in individual_defs.keys():
		var iid := str(key)
		members[iid] = (individual_defs[iid] as Dictionary).duplicate(true)
	result["members"] = members
	result["turn"] = int(game_state.get("turn", int(previous_state.get("turn", 1))))
	result["game_state"] = game_state.duplicate(true)
	result["current_id"] = current_individual_id
	result["selected_id"] = population_selected_id
	result["protagonist_id"] = population_protagonist_id
	var fitness_origin_id := _game_fitness_origin_id()
	result["fitness_origin_id"] = fitness_origin_id
	result["protagonist_fitness"] = _calculate_population_fitness(fitness_origin_id)
	result["population_average_inbreeding"] = population_average_inbreeding
	result["gene_shares_enabled"] = game_gene_shares_enabled
	result["consciousness_enabled"] = game_consciousness_enabled
	result["active_research_effect_ids"] = research_active_effect_ids.keys()
	result["research_progress_cycles"] = research_progress_cycles.duplicate(true)
	result["events"] = (game_state.get("log", []) as Array).duplicate(true)
	return result


func _technology_comparison_default_action_counts() -> Dictionary:
	return {
		"self_care": 0,
		"help": 0,
		"reproduce": 0,
		"recruit_outsider": 0,
		"transfer": 0,
		"copy_consciousness": 0,
		"rest": 0,
	}


func _technology_comparison_npc_queue() -> Array:
	var queue: Array = []
	for iid in _game_alive_ids():
		if iid != population_protagonist_id:
			queue.append(iid)
	return queue


func _technology_comparison_step_one_npc(previous_state: Dictionary) -> Dictionary:
	var queue := (previous_state.get("comparison_npc_queue", []) as Array).duplicate()
	var processed := (previous_state.get("comparison_npc_processed", {}) as Dictionary).duplicate(true)
	var action_counts := (previous_state.get("comparison_action_counts", _technology_comparison_default_action_counts()) as Dictionary).duplicate(true)
	game_defer_population_tree_refresh = true
	game_population_tree_refresh_pending = false
	var acted := false
	while not queue.is_empty() and not acted:
		var actor_id := str(queue.pop_front())
		acted = await _technology_comparison_run_one_npc(actor_id, processed, action_counts)
	var result := _technology_comparison_export_state_from_main(previous_state)
	if queue.is_empty():
		_technology_comparison_log_npc_summary(action_counts)
		if not population_layout_dirty_ids.is_empty():
			_auto_arrange_population_tree_incremental()
		game_state["npc_acted_turn"] = int(game_state.get("turn", 1))
		game_npc_active_id = ""
		game_npc_active_target_id = ""
		game_npc_active_action = ""
		game_defer_population_tree_refresh = false
		game_population_tree_refresh_pending = false
		result = _technology_comparison_export_state_from_main(previous_state)
		result["comparison_phase"] = "settle"
	else:
		result["comparison_phase"] = "npc"
	result["comparison_npc_queue"] = queue
	result["comparison_npc_processed"] = processed
	result["comparison_action_counts"] = action_counts
	return result


func _technology_comparison_log_npc_summary(action_counts: Dictionary) -> void:
	_game_log_event("Other individuals this round: self-care %d, help %d, reproduce %d, outsider %d, transfer %d, copy %d, rest %d." % [
		int(action_counts.get("self_care", 0)),
		int(action_counts.get("help", 0)),
		int(action_counts.get("reproduce", 0)),
		int(action_counts.get("recruit_outsider", 0)),
		int(action_counts.get("transfer", 0)),
		int(action_counts.get("copy_consciousness", 0)),
		int(action_counts.get("rest", 0)),
	])


func _technology_comparison_run_one_npc(actor_id: String, processed: Dictionary, action_counts: Dictionary) -> bool:
	if processed.has(actor_id) or not individual_defs.has(actor_id):
		return false
	var actor_started_ms := Time.get_ticks_msec()
	var actor := individual_defs[actor_id] as Dictionary
	if not bool(actor.get("alive", true)):
		return false
	processed[actor_id] = true
	var current_turn := int(game_state.get("turn", 1))
	var allocation := _game_sync_allocations()
	var matrix := _game_decision_relationship_matrix()
	var relationship_getter := _game_decision_relationship_getter()
	var fitness_origin_id := str(actor.get("npc_consciousness_origin_id", actor_id))
	var choice := NpcFitnessDecision.choose_action(
		actor_id,
		individual_defs,
		matrix,
		relationship_getter,
		40.0,
		35.0,
		current_turn,
		fitness_origin_id
	)
	choice = _game_choose_research_aware_action(actor_id, choice, matrix, relationship_getter, 40.0, 35.0, fitness_origin_id)
	choice = _game_apply_ecological_context_to_choice(actor_id, choice, matrix)
	choice = _game_choose_unlocked_action(choice)
	var should_evaluate_copy := _game_action_type_unlocked("copy_consciousness") and float(actor.get("energy", 0.0)) >= _game_copy_energy_cost()
	if _game_alive_ids().size() >= 80:
		var gene := FitnessGameRules.normalize_strategy_gene(actor.get("strategy_gene", {}))
		should_evaluate_copy = should_evaluate_copy and (int(actor.get("age", 0)) >= 32 or float(gene["copy"]) >= 1.15)
	if should_evaluate_copy:
		var copy_choice := ConsciousnessInheritanceRules.best_copy_for_actor(
			actor_id,
			individual_defs,
			matrix,
			relationship_getter
		)
		var copy_bonus := _game_ecological_action_bonus(actor_id, {"type": "copy_consciousness", "target_id": str(copy_choice.get("recipient_id", ""))}, matrix)
		if bool(copy_choice.get("allowed", false)) and float(copy_choice.get("score", -999.0)) + copy_bonus > float(choice.get("score", -999.0)):
			choice = {
				"type": "copy_consciousness",
				"target_id": str(copy_choice.get("recipient_id", "")),
				"score": float(copy_choice.get("score", 0.0)) + copy_bonus,
				"energy_cost": _game_copy_energy_cost(),
				"copy_evaluation": copy_choice,
				"reason": "Copy payoff beats other actions this round and recipient gene share is protected",
			}
	var action_type := str(choice.get("type", "rest"))
	var target_id := str(choice.get("target_id", ""))
	var actor_name := str(actor.get("name", actor_id))
	var score := float(choice.get("score", 0.0))
	var reason := str(choice.get("reason", ""))
	await _game_present_npc_choice(actor_id, target_id, choice)
	match action_type:
		"self_care":
			actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_help_energy_cost())
			actor["health"] = clampf(float(actor.get("health", 1.0)) + _game_self_treatment_health_gain() * 0.56, 0.0, 1.0)
			actor["fertility"] = clampf(float(actor.get("fertility", 1.0)) + 0.03, 0.0, 1.0)
			individual_defs[actor_id] = actor
			action_counts["self_care"] = int(action_counts.get("self_care", 0)) + 1
			_game_log_event("%s turn: self-preservation (expected fitness gain %.2f). %s." % [actor_name, score, reason])
		"help":
			if individual_defs.has(target_id):
				var target := individual_defs[target_id] as Dictionary
				actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_help_energy_cost())
				target["health"] = clampf(float(target.get("health", 1.0)) + _game_help_treatment_health_gain() * 0.45, 0.0, 1.0)
				target["fertility"] = clampf(float(target.get("fertility", 1.0)) + 0.02, 0.0, 1.0)
				individual_defs[actor_id] = actor
				individual_defs[target_id] = target
				action_counts["help"] = int(action_counts.get("help", 0)) + 1
				_game_log_event("%s turn: care for %s (expected fitness gain %.2f). %s." % [
					actor_name,
					str(target.get("name", target_id)),
					score,
					reason,
				])
		"reproduce":
			if not individual_defs.has(target_id):
				action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
				_game_log_event("%s turn: planned reproduction but target no longer exists." % actor_name)
			else:
				var mate := individual_defs[target_id] as Dictionary
				var mate_can_reproduce := (
					_game_reproductive_age_with_research(mate)
					and float(mate.get("energy", 0.0)) >= _game_reproduction_energy_cost()
				)
				if not mate_can_reproduce:
					action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
					_game_log_event("%s turn: proposed reproduction to %s but target state or resources insufficient." % [
						actor_name,
						_game_member_name(target_id),
					])
				elif float(actor.get("energy", 0.0)) < _game_reproduction_energy_cost():
					action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
					_game_log_event("%s turn: planned reproduction with %s but own resources insufficient." % [
						actor_name,
						_game_member_name(target_id),
					])
				else:
					var child_inbreeding := float(choice.get("child_inbreeding", 0.0))
					var probability := _game_reproduction_probability(actor, mate, child_inbreeding, allocation.z)
					actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_reproduction_energy_cost())
					mate["energy"] = maxf(0.0, float(mate.get("energy", 60.0)) - _game_reproduction_energy_cost())
					individual_defs[actor_id] = actor
					individual_defs[target_id] = mate
					if randf() <= probability:
						var child_name := _game_create_npc_child(actor_id, target_id, child_inbreeding, matrix)
						action_counts["reproduce"] = int(action_counts.get("reproduce", 0)) + 1
						_game_log_event("%s reproduced with %s; born %s (score %.2f)." % [
							actor_name,
							_game_member_name(target_id),
							child_name,
							score,
						])
					else:
						action_counts["reproduce"] = int(action_counts.get("reproduce", 0)) + 1
						_game_log_event("%s tried reproduction with %s but failed this time (chance %s%%)." % [
							actor_name,
							_game_member_name(target_id),
							FitnessGameRules.format_number(probability * 100.0),
						])
		"recruit_outsider":
			actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_recruit_outsider_energy_cost(current_turn))
			individual_defs[actor_id] = actor
			var outsider_name := _game_create_outsider_for_actor(actor_id)
			action_counts["recruit_outsider"] = int(action_counts.get("recruit_outsider", 0)) + 1
			_game_log_event("%s turn: accepted %s (expected fitness gain %.2f). %s." % [
				actor_name,
				outsider_name,
				score,
				reason,
			])
		"transfer":
			if target_id == population_protagonist_id:
				action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
				_game_log_event("%s turn: wanted transfer to player body but player declined; gave up." % actor_name)
			elif processed.has(target_id) or not individual_defs.has(target_id):
				action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
				_game_log_event("%s turn: consciousness transfer deferred because recipient already acted." % actor_name)
			else:
				var target := individual_defs[target_id] as Dictionary
				actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_transfer_energy_cost())
				actor["alive"] = false
				actor["health"] = 0.0
				actor["consciousness_departed"] = true
				target["previous_consciousness_ended"] = true
				target["npc_consciousness_origin_id"] = str(actor.get("npc_consciousness_origin_id", actor_id))
				individual_defs[actor_id] = actor
				individual_defs[target_id] = target
				_game_distribute_inherited_resources(actor_id, matrix)
				processed[target_id] = true
				action_counts["transfer"] = int(action_counts.get("transfer", 0)) + 1
				_game_log_event("%s turn: consciousness transferred to %s; original body died, recipient's native consciousness ended (identity %s)." % [
					actor_name,
					_game_member_name(target_id),
					FitnessGameRules.format_number(float(choice.get("identity", 0.0))),
				])
		"copy_consciousness":
			if target_id == population_protagonist_id and _game_is_blocked_single_protagonist_recipient(target_id):
				action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
				_game_log_event("%s turn: wanted copy into protagonist's only body but protagonist can't be sole recipient." % actor_name)
			elif _game_attempt_consciousness_copy(actor_id, target_id, false, false):
				action_counts["copy_consciousness"] = int(action_counts.get("copy_consciousness", 0)) + 1
			else:
				action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
		_:
			action_counts["rest"] = int(action_counts.get("rest", 0)) + 1
			var current_resource := float(actor.get("energy", 60.0))
			actor["energy"] = current_resource + _game_rest_resource_gain()
			individual_defs[actor_id] = actor
			_game_log_event("%s turn: resting (best feasible gain %.2f). %s." % [actor_name, score, reason])
	game_population_tree_refresh_pending = true
	if _game_auto_should_yield():
		await get_tree().process_frame
	_game_auto_note_actor_elapsed(float(Time.get_ticks_msec() - actor_started_ms))
	return true


func _technology_comparison_first_alive_id() -> String:
	for key in individual_defs.keys():
		var iid := str(key)
		if bool((individual_defs[iid] as Dictionary).get("alive", true)):
			return iid
	return str(individual_defs.keys()[0]) if not individual_defs.is_empty() else ""


func _technology_comparison_is_consciousness_technology(technology_id: String) -> bool:
	return [
		"tech_neural_interface",
		"tech_self_inscription",
		"tech_consciousness_copy",
		"tech_consciousness_migration",
		"tech_consciousness_negotiation",
		"tech_group_mind",
		"tech_carrier_engineering",
	].has(technology_id)


func _on_acceptance_cheat_toggled(pressed: bool) -> void:
	_set_acceptance_cheat_enabled(pressed)


func _set_acceptance_cheat_enabled(enabled: bool, log_change: bool = true) -> void:
	if game_acceptance_cheat_enabled == enabled:
		_refresh_acceptance_cheat_button()
		return
	game_acceptance_cheat_enabled = enabled
	if not game_acceptance_cheat_enabled:
		game_allow_negative_resource_spend_for_current_action = false
	_refresh_acceptance_cheat_button()
	_refresh_player_interaction_screen_if_visible()
	if log_change:
		_game_log_event("Acceptance cheat %s: force stage/refill budget/negative resources/force reproduction %s." % [
			"ON" if game_acceptance_cheat_enabled else "OFF",
			"enabled" if game_acceptance_cheat_enabled else "disabled",
		])
	_save_population_state_to_disk()


func _refresh_acceptance_cheat_button() -> void:
	if acceptance_cheat_btn == null:
		return
	acceptance_cheat_btn.set_pressed_no_signal(game_acceptance_cheat_enabled)
	acceptance_cheat_btn.text = "Acceptance Cheat: ON" if game_acceptance_cheat_enabled else "Acceptance Cheat: OFF"
	if game_acceptance_cheat_enabled:
		acceptance_cheat_btn.add_theme_stylebox_override("normal", _S(Color(0.42, 0.22, 0.10, 0.96), Color(0.96, 0.62, 0.28, 0.95), 2, 10))
		acceptance_cheat_btn.add_theme_stylebox_override("pressed", _S(Color(0.50, 0.26, 0.12, 0.98), Color(1.0, 0.72, 0.34, 1.0), 2, 10))
	else:
		acceptance_cheat_btn.add_theme_stylebox_override("normal", _S(Color(0.15, 0.18, 0.24, 0.96), Color(0.50, 0.56, 0.70, 0.86), 1, 10))
		acceptance_cheat_btn.add_theme_stylebox_override("pressed", _S(Color(0.20, 0.24, 0.33, 0.98), Color(0.70, 0.78, 0.96, 1.0), 1, 10))


func _on_player_interaction_individual_selected(individual_id: String) -> void:
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return
	population_selected_id = individual_id
	_refresh_population_editor_options()
	_refresh_game_mate_options()


func _on_player_interaction_action_requested(action_type: String, target_id: String) -> void:
	if not target_id.is_empty() and individual_defs.has(target_id):
		population_selected_id = target_id
		_refresh_population_editor_options()
		_refresh_game_mate_options()
	if action_type == "research":
		_show_research_tree_screen()
		return
	# Opening desk: legacy verbs skip hard gates; curriculum handles gradual unlock.
	if player_desk_mode == "opening" and action_type in ["work", "growth_fund", "growth", "give", "reproduce", "negotiate", "outsider", "recruit_outsider", "copy_consciousness", "transfer", "research"]:
		if not bool(game_state.get("started", false)):
			if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
				_player_interaction_ensure_game_started()
		var opening_before_act := int(_opening_chapter_state().get("act", 1))
		var before_beat := int(_curriculum_progress().get("beat_index", 0))
		match action_type:
			"work":
				_player_interaction_do_work()
				_opening_chapter_note("work")
			"growth_fund":
				_player_interaction_do_growth_fund()
				_opening_chapter_note("growth")
				_game_note_growth_action()
			"growth":
				_player_interaction_do_growth(target_id)
				_opening_chapter_note("growth")
				_game_note_growth_action()
			"give":
				_player_interaction_do_give(target_id)
				_curriculum_note_event("give")
				game_state["pending_help"] = true
				game_state["tested_help"] = true
			"reproduce", "negotiate":
				game_last_created_child_id = ""
				_player_interaction_do_negotiate(target_id)
				_curriculum_note_event("reproduce_attempt")
				game_state["pending_reproduction"] = true
				if not game_last_created_child_id.is_empty():
					_curriculum_note_event("reproduce_success")
					game_state["tested_reproduction"] = true
			"copy_consciousness":
				_player_interaction_do_consciousness_copy(target_id)
				# Opening practice counts attempts; refusal counts as tried.
				_curriculum_note_event("copy")
				if int(game_state.get("continuation_count", 0)) > 0:
					_curriculum_note_event("continuation", int(game_state.get("continuation_count", 0)))
			"transfer":
				_player_interaction_do_consciousness_transfer(target_id)
				_curriculum_note_event("transfer")
				if int(game_state.get("continuation_count", 0)) > 0:
					_curriculum_note_event("continuation", int(game_state.get("continuation_count", 0)))
			"outsider", "recruit_outsider":
				_player_interaction_do_recruit_outsider()
				if bool(game_state.get("tested_outsider", false)):
					_curriculum_note_event("outsider")
			"research":
				_show_research_tree_screen()
				return
		var after_beat := int(_curriculum_progress().get("beat_index", 0))
		if after_beat != before_beat:
			_refresh_player_interaction_screen_if_visible()
			return
		_refresh_opening_or_full_desk(action_type, opening_before_act)
		return
	if not _player_interaction_ensure_game_started():
		_refresh_player_interaction_screen_if_visible()
		return
	var opening_before_act2 := int(_opening_chapter_state().get("act", 1))
	match action_type:
		"work":
			_player_interaction_do_work()
			if player_desk_mode == "opening":
				_opening_chapter_note("work")
		"growth_fund":
			_player_interaction_do_growth_fund()
			if player_desk_mode == "opening":
				_opening_chapter_note("growth")
		"growth":
			_player_interaction_do_growth(target_id)
		"give":
			_player_interaction_do_give(target_id)
		"reproduce", "negotiate":
			_player_interaction_do_negotiate(target_id)
		"copy_consciousness":
			_player_interaction_do_consciousness_copy(target_id)
		"transfer":
			_player_interaction_do_consciousness_transfer(target_id)
		"outsider", "recruit_outsider":
			_game_recruit_outsider()
		_:
			_game_log_event("This action has no implemented effect yet.")
	_refresh_opening_or_full_desk(action_type, opening_before_act2)


func _refresh_opening_or_full_desk(action_type: String, before_act: int) -> void:
	if player_desk_mode != "opening" or player_interaction_screen == null or not player_interaction_screen.visible:
		_refresh_player_interaction_screen_if_visible()
		return
	var chapter := _opening_chapter_state()
	var after_act := int(chapter.get("act", 1))
	# Beat change, time advance, key salvage: full desk rebuild. Same beat: light refresh.
	if after_act != before_act or action_type in ["outsider", "recruit_outsider", "reproduce", "negotiate"]:
		_refresh_player_interaction_screen_if_visible()
		return
	var desk_action := action_type
	if action_type == "growth_fund":
		desk_action = "growth"
	if player_interaction_screen.has_method("apply_opening_desk_result"):
		player_interaction_screen.apply_opening_desk_result(_player_interaction_snapshot(), desk_action)
	else:
		_refresh_player_interaction_screen_if_visible()


func _on_player_interaction_survival_tick() -> void:
	if player_desk_mode != "opening":
		return
	# Opening survival must deduct funds: even before Start/no protagonist, full refresh can't reset badge to 100.
	if not bool(game_state.get("started", false)):
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			_player_interaction_ensure_game_started()
		elif not game_state.has("opening_desk_funds"):
			_opening_funds_set(FitnessGameRules.DEFAULT_ENERGY)
	_player_interaction_do_survival_tick()
	_opening_chapter_note("survival")
	# Each survival cycle = one year; after body_done counts toward next_turn practice.
	if bool(game_state.get("started", false)) and not population_protagonist_id.is_empty():
		_opening_apply_one_year_aging()
		var body_done := bool(_curriculum_progress().get("body_done", false)) or bool(_opening_chapter_state().get("body_done", false))
		# Time beat onward counts next_turn so 'let a year pass' can be practiced.
		var beat_id := OpeningCampaignCurriculum.current_beat_id(_curriculum_progress())
		var time_idx := OpeningCampaignCurriculum.BEAT_ORDER.find("time_flow")
		var cur_idx := OpeningCampaignCurriculum.BEAT_ORDER.find(beat_id)
		if body_done or cur_idx >= time_idx:
			_curriculum_note_event("next_turn")
	# Cultist-style: snap only lightly refreshes funds/age, no full rebuild.
	if player_interaction_screen != null and player_interaction_screen.has_method("apply_survival_absorb_result"):
		player_interaction_screen.apply_survival_absorb_result(_player_interaction_snapshot())
	else:
		_refresh_player_interaction_screen_if_visible()


func _opening_apply_one_year_aging() -> void:
	## Opening desk only: each survival cycle advances one year always, without full turn resolution.
	var allocation := _game_sync_allocations()
	var deaths: Array[String] = []
	for key in individual_defs.keys():
		var iid := str(key)
		var info := FitnessGameRules.ensure_member_state(individual_defs[iid] as Dictionary)
		if not bool(info.get("alive", true)):
			individual_defs[iid] = info
			continue
		var own_inbreeding := _game_member_own_inbreeding(iid)
		var member_survival_allocation := allocation.y if iid == population_protagonist_id else 35.0
		var resource_shortfall := float(info.get("resource_shortfall", 0.0))
		info["age"] = int(info.get("age", 0)) + 1
		var survival_probability := _game_yearly_survival_probability(info, own_inbreeding, member_survival_allocation)
		# Opening mainline: protagonist temporarily immune to random death to avoid RNG loss mid-tutorial.
		if player_desk_mode == "opening" and iid == population_protagonist_id:
			survival_probability = 1.0
		if randf() > survival_probability:
			info["alive"] = false
			info["health"] = 0.0
			deaths.append(str(info.get("name", iid)))
		else:
			var maintenance := _game_health_maintenance_loss(own_inbreeding)
			info["health"] = clampf(
				float(info.get("health", 1.0)) - maintenance - resource_shortfall * 0.055 + member_survival_allocation * 0.0012,
				0.05,
				1.0
			)
		individual_defs[iid] = info
	game_state["turn"] = int(game_state.get("turn", 1)) + 1
	if deaths.is_empty():
		_game_log_event("One year passed.")
	else:
		_game_log_event("One year passed; %s died." % ", ".join(PackedStringArray(deaths)))
	_game_check_end_conditions()


func _opening_desk_years_from_survival() -> void:
	# Legacy call compat: light age increment instead.
	_opening_apply_one_year_aging()
	_curriculum_note_event("next_turn")
	if player_interaction_screen != null and player_interaction_screen.visible:
		if player_interaction_screen.has_method("apply_survival_absorb_result"):
			player_interaction_screen.apply_survival_absorb_result(_player_interaction_snapshot())
		else:
			_refresh_player_interaction_screen_if_visible()


func _on_player_desk_pause_changed(paused: bool) -> void:
	game_auto_demo_paused = paused
	if game_auto_pause_btn != null:
		game_auto_pause_btn.text = "Resume" if game_auto_demo_paused else "Pause"
		game_auto_pause_btn.queue_redraw()


func _on_player_desk_speed_changed(speed: float) -> void:
	game_auto_demo_speed = speed
	var speeds: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0, 16.0]
	var best := 1
	var best_diff := absf(speeds[1] - speed)
	for i in range(speeds.size()):
		var diff := absf(speeds[i] - speed)
		if diff < best_diff:
			best_diff = diff
			best = i
	if game_auto_demo_speed_slider != null:
		game_auto_demo_speed_slider.set_value_no_signal(float(best))
	_game_update_auto_demo_speed_label()


func _on_player_interaction_research_action_requested(technology_id: String) -> void:
	_player_interaction_research_technology(technology_id)
	if player_desk_mode == "opening":
		_curriculum_note_event("research_cycle")
		game_state["viewed_fitness"] = true
	_refresh_player_interaction_screen_if_visible()


func _player_interaction_research_technology(technology_id: String) -> void:
	if technology_id.is_empty():
		_game_log_event("No technology selected.")
		return
	if research_active_effect_ids.has(technology_id):
		_game_log_event("%s already researched." % _research_technology_name(technology_id))
		return
	var researched := _researched_technology_ids()
	if not ResearchUnlockRegistry.prerequisites_satisfied(technology_id, researched) and not research_show_all_nodes:
		var missing: Array[String] = []
		for pid in ResearchUnlockRegistry.direct_prerequisites(technology_id):
			if not researched.has(pid):
				missing.append(_research_technology_name(pid))
		_desk_set_result("'%s' can't be invested yet. %s" % [
			_research_technology_name(technology_id),
			ResearchStoryArchive.condition(technology_id),
		])
		_game_log_event("Tech locked: %s (%s)" % [
			_research_technology_name(technology_id),
			"、".join(PackedStringArray(missing)) if not missing.is_empty() else "prerequisites incomplete",
		])
		return
	if not _player_interaction_ensure_game_started():
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first to invest resources in research.")
		return
	var cost := ResearchUnlockRegistry.research_period_cost(technology_id)
	if player_desk_mode == "opening":
		# Opening research doesn't need big savings; cycle cost lowered, still from living/body ledger.
		cost = maxf(0.0, cost * 0.35)
	var required_cycles := ResearchUnlockRegistry.required_cycles()
	var previous_cycles := clampi(int(research_progress_cycles.get(technology_id, 0)), 0, required_cycles)
	var body := individual_defs[population_protagonist_id] as Dictionary
	var energy := float(body.get("energy", 0.0))
	if player_desk_mode == "opening":
		energy = _opening_funds_get()
		var after_funds := energy - cost
		_opening_funds_set(after_funds)
		energy = after_funds
		body["energy"] = energy
	else:
		body["energy"] = energy - cost
	individual_defs[population_protagonist_id] = body
	game_state["energy"] = _game_player_energy()
	var next_cycles := mini(required_cycles, previous_cycles + 1)
	research_progress_cycles[technology_id] = next_cycles
	if next_cycles >= required_cycles:
		research_active_effect_ids[technology_id] = true
		research_progress_cycles.erase(technology_id)
		_research_invalidate_effect_cache()
		_refresh_research_effect_toggle_buttons()
		_refresh_game_ui()
		_refresh_population_tree_ui()
		_game_log_event(ResearchStoryArchive.completion_banner(technology_id))
		if player_desk_mode == "opening":
			_desk_set_result(ResearchStoryArchive.completion_banner(technology_id))
		# Refresh desk after completion so newly unlocked downstream tech cards appear.
		_refresh_player_interaction_screen_if_visible()
	else:
		_game_log_event(ResearchStoryArchive.progress_banner(technology_id, next_cycles, required_cycles))
		if player_desk_mode == "opening":
			_desk_set_result(ResearchStoryArchive.progress_banner(technology_id, next_cycles, required_cycles))
	_refresh_research_explanation()
	_save_population_state_to_disk()


func _player_interaction_ensure_game_started() -> bool:
	if bool(game_state.get("started", false)):
		return true
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Right-click an individual in pedigree pool and set as protagonist.")
		return false
	_game_start()
	return bool(game_state.get("started", false))


func _player_interaction_do_work() -> void:
	if player_desk_mode == "opening":
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			var body := individual_defs[population_protagonist_id] as Dictionary
			if not bool(body.get("alive", true)):
				_game_log_event("Body is dead; odd jobs unavailable.")
				return
		var gain := PlayerInteractionScreen.OPENING_WORK_GAIN
		var now := _opening_funds_add(gain)
		_game_log_event("Odd jobs earned %s. Funds now %s." % [
			FitnessGameRules.format_number(gain),
			FitnessGameRules.format_number(now),
		])
		_refresh_game_ui()
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first.")
		return
	_game_gather_resources()


func _player_interaction_do_growth_fund() -> void:
	if player_desk_mode == "opening":
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			var body := individual_defs[population_protagonist_id] as Dictionary
			if not bool(body.get("alive", true)):
				_desk_set_result("Body is dead; can't grow.")
				return
		var treatment_cost := PlayerInteractionScreen.OPENING_GROWTH_COST
		var now := _opening_funds_add(-treatment_cost)
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			var body2 := individual_defs[population_protagonist_id] as Dictionary
			body2["health"] = clampf(float(body2.get("health", 1.0)) + 0.10, 0.0, 1.0)
			body2["fertility"] = clampf(float(body2.get("fertility", 1.0)) + 0.10, 0.0, 1.0)
			individual_defs[population_protagonist_id] = body2
			_desk_set_result("Growth done: body stronger. Living costs slightly down, now %s." % FitnessGameRules.format_number(now))
		else:
			_desk_set_result("Growth done. Living costs now %s." % FitnessGameRules.format_number(now))
		_refresh_population_tree_ui()
		_refresh_game_ui()
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first.")
		return
	var body3 := individual_defs[population_protagonist_id] as Dictionary
	if not bool(body3.get("alive", true)):
		_game_log_event("Body is dead; funds can't restore it.")
		return
	var treatment_cost2 := _game_help_energy_cost()
	var energy := float(body3.get("energy", 0.0))
	if energy < treatment_cost2 and not game_allow_negative_resource_spend_for_current_action:
		_game_log_event("Not enough funds.")
		return
	_game_treat_self()


func _player_interaction_do_survival_tick() -> void:
	# Opening survival: light living costs; pressure is body and time, not saving.
	var cost := PlayerInteractionScreen.OPENING_SURVIVAL_COST
	var before := _opening_funds_get()
	var after := before - cost
	_opening_funds_set(after)
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Survival cost %s → now %s." % [
			FitnessGameRules.format_number(cost),
			FitnessGameRules.format_number(after),
		])
		_refresh_game_ui()
		return
	var body := individual_defs[population_protagonist_id] as Dictionary
	if not bool(body.get("alive", true)):
		_game_log_event("Survival still ticking but body is gone. Living costs now %s." % FitnessGameRules.format_number(after))
		_refresh_game_ui()
		return
	var shortfall := 0.0 if before >= cost else clampf((cost - maxf(before, 0.0)) / maxf(0.001, cost), 0.0, 1.0)
	if shortfall > 0.0 or after < 0.0:
		var health_before := float(body.get("health", 1.0))
		var hurt := maxf(shortfall, 0.25 if after < 0.0 else 0.0)
		body["health"] = clampf(health_before - hurt * 0.08, 0.05, 1.0)
		individual_defs[population_protagonist_id] = body
		_game_log_event("Survival cost %s → now %s. Insufficient/negative; body damaged: health %s%% → %s%%." % [
			FitnessGameRules.format_number(cost),
			FitnessGameRules.format_number(after),
			FitnessGameRules.format_number(health_before * 100.0),
			FitnessGameRules.format_number(float(body.get("health", 1.0)) * 100.0),
		])
	else:
		_game_log_event("Survival cost %s. Remaining %s." % [
			FitnessGameRules.format_number(cost),
			FitnessGameRules.format_number(after),
		])
	_refresh_game_ui()


func _player_interaction_do_growth(target_id: String) -> void:
	if player_desk_mode == "opening":
		_player_interaction_do_opening_body_growth(target_id)
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first.")
		return
	if target_id == population_protagonist_id or target_id.is_empty():
		var body := individual_defs[population_protagonist_id] as Dictionary
		var health := float(body.get("health", 1.0))
		var energy := float(body.get("energy", 0.0))
		if health < 0.92 and energy >= _game_help_energy_cost():
			_game_treat_self()
		else:
			_game_gather_resources()
		return
	population_selected_id = target_id
	_game_help_selected_member()


func _player_interaction_do_opening_body_growth(target_id: String) -> void:
	## Opening growth path: drag body into slot, not big spending.
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_desk_set_result("Need a body first.")
		return
	var tid := target_id
	if tid.is_empty() or not individual_defs.has(tid):
		tid = population_protagonist_id
	var body := individual_defs[tid] as Dictionary
	if not bool(body.get("alive", true)):
		_desk_set_result("Target gone; can't grow.")
		return
	body["health"] = clampf(float(body.get("health", 1.0)) + 0.12, 0.0, 1.0)
	body["fertility"] = clampf(float(body.get("fertility", 1.0)) + 0.12, 0.0, 1.0)
	individual_defs[tid] = body
	# growth_actions counted by outer _game_note_growth_action.
	var effort_preview := _opening_growth_effort() + 1
	if tid == population_protagonist_id:
		_desk_set_result("Growth done: you're stronger and more fertile (growth effort will reach %d)." % effort_preview)
	else:
		_desk_set_result("Growth done: %s is stronger (growth effort will reach %d)." % [
			str(body.get("name", tid)),
			effort_preview,
		])
	_refresh_population_tree_ui()
	_refresh_game_ui()


func _player_interaction_do_give(target_id: String) -> void:
	if target_id.is_empty() or not individual_defs.has(target_id):
		_game_log_event("Select someone to help first.")
		return
	population_selected_id = target_id
	_game_help_selected_member()


func _player_interaction_do_negotiate(target_id: String) -> void:
	if target_id.is_empty() or not individual_defs.has(target_id):
		_desk_set_result("Drag a mate card into [Reproduce] first.")
		_game_log_event("Select a mate candidate first.")
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_desk_set_result("Need a body first.")
		_game_log_event("Select protagonist first.")
		return
	if player_desk_mode == "opening":
		_player_interaction_do_opening_reproduce(target_id)
		return
	# Specifying both parents is required for desk reproduction; force stage/budget/negative/force success only with acceptance cheat.
	if game_acceptance_cheat_enabled:
		_player_interaction_unlock_stage_for_test(1)
		_player_interaction_prepare_test_budget(2, _game_reproduction_energy_cost())
	game_forced_reproduction_actor_id = population_protagonist_id
	game_forced_reproduction_mate_id = target_id
	game_last_created_child_id = ""
	game_allow_negative_resource_spend_for_current_action = game_acceptance_cheat_enabled
	_game_attempt_reproduction(game_acceptance_cheat_enabled)
	game_allow_negative_resource_spend_for_current_action = false
	game_forced_reproduction_actor_id = ""
	game_forced_reproduction_mate_id = ""
	population_selected_id = game_last_created_child_id if not game_last_created_child_id.is_empty() and individual_defs.has(game_last_created_child_id) else target_id
	_refresh_population_editor_options()
	_refresh_game_mate_options()


func _opening_recruit_outsider_cost() -> float:
	# Opening: recruitment barely needs savings; environmental adaptation halves cost again.
	var cost := PlayerInteractionScreen.OPENING_RECRUIT_COST
	if _research_has_technology("tech_environmental_adaptation"):
		cost *= 0.5
	return cost


func _opening_reproduce_cost() -> float:
	# Reproduction barely costs funds; gate is growth effort.
	var cost := PlayerInteractionScreen.OPENING_REPRODUCE_COST
	if _research_has_technology("tech_embryo_craft"):
		cost *= 0.5
	if _research_has_technology("tech_external_gestation"):
		cost *= 0.5
	return cost


func _opening_growth_effort() -> int:
	return maxi(0, int(game_state.get("growth_actions", 0)))


func _desk_set_result(text: String) -> void:
	game_state["desk_result"] = text
	_game_log_event(text)


func _player_interaction_do_recruit_outsider() -> void:
	## Opening desk recruitment: spend funds for low-kinship mate; no stage 6 gate.
	if player_desk_mode != "opening":
		_game_recruit_outsider()
		return
	if not bool(game_state.get("started", false)):
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			_player_interaction_ensure_game_started()
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_desk_set_result("Need a body first to recruit a mate.")
		return
	var cost := _opening_recruit_outsider_cost()
	var funds := _opening_funds_get()
	if funds + 0.0001 < cost and not game_acceptance_cheat_enabled:
		_desk_set_result("Living costs too low to recruit (need %s, have %s). Occasional [Work] helps." % [
			FitnessGameRules.format_number(cost),
			FitnessGameRules.format_number(funds),
		])
		return
	_opening_funds_add(-cost)
	var iid := _next_individual_id()
	if iid.is_empty():
		_opening_funds_add(cost)
		_desk_set_result("Recruitment failed: couldn't assign individual ID.")
		return
	var protagonist := individual_defs[population_protagonist_id] as Dictionary
	var outsider_generation := maxi(1, int(protagonist.get("generation", 1)))
	var order := 1
	for item in individual_defs.values():
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var info := item as Dictionary
		if int(info.get("generation", 1)) == outsider_generation:
			order = maxi(order, int(info.get("order", 1)) + 1)
	var outsider_sex := "F"
	var protagonist_sex := str(protagonist.get("sex", "U"))
	if protagonist_sex == "F":
		outsider_sex = "M"
	elif protagonist_sex == "M":
		outsider_sex = "F"
	else:
		outsider_sex = "F" if randi() % 2 == 0 else "M"
	var reference_age := int(protagonist.get("age", 24))
	var body_profile := FitnessGameRules.random_independent_body_profile()
	# Opening recruitment must be mate-ready: age locked to reproductive window so 49+ aren't filtered.
	var recruit_age := FitnessGameRules.random_outsider_age(reference_age)
	recruit_age = clampi(recruit_age, 18, 42)
	var outsider := {
		"id": iid,
		"name": "Mate %d" % order,
		"sex": outsider_sex,
		"generation": outsider_generation,
		"order": order,
		"father": "",
		"mother": "",
		"x": 300.0 + float(order) * 380.0,
		"y": _population_generation_row_y(outsider_generation),
		"age": recruit_age,
		"is_outsider": true,
		"population_origin": "introduced",
		"health": float(body_profile.get("health", 1.0)),
		"alive": true,
		"fertility": float(body_profile.get("fertility", 1.0)),
		"energy": float(body_profile.get("energy", 60.0)),
		"born_turn": int(game_state.get("turn", 1)),
		"own_inbreeding": 0.0,
		"strategy_gene": body_profile.get("strategy_gene", FitnessGameRules.random_strategy_gene()),
	}
	individual_defs[iid] = FitnessGameRules.ensure_member_state(outsider)
	game_member_inbreeding_dirty = true
	game_state["pending_outsider"] = true
	game_state["tested_outsider"] = true
	game_state["last_recruited_id"] = iid
	population_selected_id = iid
	_desk_set_result("Recruitment success: %s (%dy) cost %s. Drag into [Reproduce] to try." % [
		str(outsider.get("name", iid)),
		int(outsider.get("age", 0)),
		FitnessGameRules.format_number(cost),
	])
	# Don't sync-split desk / layout kin tree: defer refresh to avoid slot-click crash.
	_opening_defer_population_side_effects()


func _player_interaction_do_opening_reproduce(target_id: String) -> void:
	game_last_created_child_id = ""
	var actor_id := population_protagonist_id
	if actor_id.is_empty() or not individual_defs.has(actor_id) or not individual_defs.has(target_id):
		_desk_set_result("Missing valid body or mate.")
		return
	var actor := individual_defs[actor_id] as Dictionary
	var mate := individual_defs[target_id] as Dictionary
	if not bool(actor.get("alive", true)):
		_desk_set_result("Body is dead; can't reproduce.")
		return
	if not bool(mate.get("alive", true)):
		_desk_set_result("Mate gone; can't reproduce.")
		return
	if not _game_reproductive_age_with_research(actor):
		_desk_set_result("You're not reproductive age yet (or past it). Wait a few years.")
		return
	if not _game_reproductive_age_with_research(mate):
		_desk_set_result("%s is not reproductive age yet." % str(mate.get("name", "Mate")))
		return
	var actor_sex := str(actor.get("sex", "U"))
	var mate_sex := str(mate.get("sex", "U"))
	if actor_sex != "U" and mate_sex != "U" and actor_sex == mate_sex:
		_desk_set_result("Same-sex can't reproduce this way. Use [Recruit Mate].")
		return
	# Gate: growth effort, not savings.
	var growth_effort := _opening_growth_effort()
	var actor_health := float(actor.get("health", 1.0))
	var actor_fertility := float(actor.get("fertility", 1.0))
	if growth_effort < 2 and not game_acceptance_cheat_enabled:
		_desk_set_result("Body not ready. [Grow] at least twice first (now %d), then reproduce." % growth_effort)
		return
	if (actor_health < 0.45 or actor_fertility < 0.25) and not game_acceptance_cheat_enabled:
		_desk_set_result("Body too weak to reproduce. [Grow] more.")
		return
	var consent := _game_mate_reproduction_consent(actor_id, target_id)
	if not bool(consent.get("ok", false)):
		_desk_set_result(str(consent.get("reason", "They refused to cooperate.")))
		return
	var cost := _opening_reproduce_cost()
	var funds := _opening_funds_get()
	if funds + 0.0001 < cost and not game_acceptance_cheat_enabled:
		_desk_set_result("Living costs tight (need %s). Occasional [Work]; focus on growth and mates." % FitnessGameRules.format_number(cost))
		return
	var matrix := _game_decision_relationship_matrix()
	var pair_r := _game_decision_relationship_get(matrix, actor_id, target_id)
	var child_inbreeding := pair_r * 0.5
	var allocation := _game_sync_allocations()
	var probability := _game_reproduction_probability(actor, mate, child_inbreeding, float(allocation.z))
	# Opening slightly boosts success; higher growth effort helps; close kin still harder.
	var effort_bonus := clampf(0.08 + float(growth_effort) * 0.03, 0.08, 0.28)
	if pair_r <= 0.08:
		probability = clampf(probability * 1.35 + effort_bonus, 0.08, 0.95)
	else:
		probability = clampf(probability * 0.85 + effort_bonus * 0.5, 0.04, 0.78)
	_opening_funds_add(-cost)
	game_state["pending_reproduction"] = true
	var force_ok := game_acceptance_cheat_enabled
	# Opening first-success guarantee to avoid RNG blocking mainline.
	if not force_ok and player_desk_mode == "opening" and not bool(game_state.get("opening_first_birth_done", false)):
		force_ok = true
	if not force_ok and randf() > probability:
		_desk_set_result("Mating failed: no offspring (chance %s%%). Keep [Growing] or try another mate." % [
			FitnessGameRules.format_number(probability * 100.0),
		])
		return
	if player_desk_mode == "opening":
		game_state["opening_first_birth_done"] = true
	var roles := _population_pair_roles(actor_id, target_id)
	var father_id := str(roles.get("father", ""))
	var mother_id := str(roles.get("mother", ""))
	var generation := maxi(int(actor.get("generation", 1)), int(mate.get("generation", 1))) + 1
	var order := 1
	for item in individual_defs.values():
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var other := item as Dictionary
		if int(other.get("generation", 1)) == generation:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var iid := _next_individual_id()
	if iid.is_empty():
		_opening_funds_add(cost)
		_desk_set_result("Reproduction failed: couldn't assign child ID.")
		return
	var birth_profile := _game_inherited_birth_body_profile(actor, mate, child_inbreeding)
	var child := {
		"id": iid,
		"name": _population_default_name(generation, order),
		"sex": "M" if randi() % 2 == 0 else "F",
		"generation": generation,
		"order": order,
		"father": father_id,
		"mother": mother_id,
		"x": (float(actor.get("x", 500.0)) + float(mate.get("x", 800.0))) * 0.5,
		"y": _population_generation_row_y(generation),
		"age": 0,
		"health": float(birth_profile.get("health", 0.9)),
		"alive": true,
		"fertility": float(birth_profile.get("fertility", 0.2)),
		"energy": float(birth_profile.get("energy", 20.0)),
		"born_turn": int(game_state.get("turn", 1)),
		"own_inbreeding": child_inbreeding,
		"strategy_gene": birth_profile.get("strategy_gene", FitnessGameRules.random_strategy_gene()),
	}
	individual_defs[iid] = FitnessGameRules.ensure_member_state(child, 0)
	game_last_created_child_id = iid
	game_member_inbreeding_dirty = true
	population_selected_id = iid
	_desk_set_result("Reproduction success: %s born (cost %s). Child card on desk." % [
		str(child.get("name", iid)),
		FitnessGameRules.format_number(cost),
	])
	_opening_defer_population_side_effects()


func _player_interaction_prepare_test_budget(action_cost: int, energy_cost: float) -> void:
	if not game_acceptance_cheat_enabled:
		return
	game_state["action_points"] = maxi(int(game_state.get("action_points", 0)), action_cost)
	_game_log_event("Acceptance cheat: AP topped to at least %d; can deduct with insufficient resources." % action_cost)


func _player_interaction_unlock_stage_for_test(stage: int) -> void:
	if not game_acceptance_cheat_enabled:
		return
	if int(game_state.get("unlocked_stage", 0)) < stage:
		game_state["unlocked_stage"] = stage
		game_state["objective_stage"] = maxi(int(game_state.get("objective_stage", 0)), stage)
		_game_log_event("Acceptance cheat: temporarily opened stage %d for slot verification." % stage)


func _player_interaction_do_consciousness_copy(target_id: String) -> void:
	if target_id.is_empty() or not individual_defs.has(target_id):
		_game_log_event("Select a consciousness copy recipient first.")
		return
	if player_desk_mode == "opening":
		game_consciousness_enabled = true
		if int(game_state.get("unlocked_stage", 0)) < 7:
			game_state["unlocked_stage"] = 7
			game_state["objective_stage"] = 7
	if not _game_action_type_unlocked("copy_consciousness"):
		_game_log_event("Consciousness copy not unlocked yet.")
		return
	if _game_is_blocked_single_protagonist_recipient(target_id):
		_game_log_event("Protagonist's only body can't be copy recipient.")
		return
	population_selected_id = target_id
	population_consciousness_donor_id = population_protagonist_id
	_game_attempt_consciousness_copy(population_protagonist_id, target_id, true)


func _player_interaction_do_consciousness_transfer(target_id: String) -> void:
	if target_id.is_empty() or not individual_defs.has(target_id):
		_game_log_event("Select a consciousness transfer recipient first.")
		return
	if player_desk_mode == "opening":
		game_consciousness_enabled = true
		if int(game_state.get("unlocked_stage", 0)) < 7:
			game_state["unlocked_stage"] = 7
			game_state["objective_stage"] = 7
	if not _game_action_type_unlocked("transfer"):
		_game_log_event("Consciousness transfer not unlocked yet.")
		return
	population_selected_id = target_id
	_game_attempt_consciousness_transfer(target_id)


func _player_interaction_select_mate(target_id: String) -> bool:
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first.")
		return false
	population_selected_id = population_protagonist_id
	_refresh_population_editor_options()
	_refresh_game_mate_options()
	if game_mate_opt == null:
		_game_log_event("Mate selector not initialized.")
		return false
	for index in range(game_mate_opt.get_item_count()):
		if str(game_mate_opt.get_item_metadata(index)) == target_id:
			game_mate_opt.select(index)
			return true
	_game_log_event("%s can't be protagonist's mate right now." % _game_member_name(target_id))
	return false


func _refresh_player_interaction_screen_if_visible() -> void:
	## Desk actions sync-destroy clicked button nodes → crash. Defer rebuild one frame.
	if player_interaction_screen == null or not is_instance_valid(player_interaction_screen):
		return
	if not player_interaction_screen.visible:
		return
	if player_desk_refresh_queued:
		return
	player_desk_refresh_queued = true
	call_deferred("_deferred_refresh_player_interaction_screen")


func _deferred_refresh_player_interaction_screen() -> void:
	player_desk_refresh_queued = false
	if player_interaction_screen == null or not is_instance_valid(player_interaction_screen):
		return
	if not player_interaction_screen.visible:
		return
	player_interaction_screen.set_data(_player_interaction_snapshot())


func _opening_defer_population_side_effects() -> void:
	## After opening desk pop change, kin tree relayout deferred; never sync-split tree on successful birth.
	if player_desk_mode != "opening":
		return
	call_deferred("_opening_defer_population_side_effects_again")


func _opening_defer_population_side_effects_again() -> void:
	if player_desk_mode != "opening":
		return
	call_deferred("_opening_apply_population_side_effects")


func _opening_apply_population_side_effects() -> void:
	if player_desk_mode != "opening":
		return
	# Opening mainline on desk: don't relayout/rebuild kin tree (crash when attaching child to parents).
	# Data written to individual_defs; return to pool to layout tree.
	game_member_inbreeding_dirty = true
	if game_energy_lbl != null:
		game_energy_lbl.text = "Funds: %s" % FitnessGameRules.format_number(_game_player_energy())
	if game_selected_member_lbl != null and not population_selected_id.is_empty() and individual_defs.has(population_selected_id):
		var selected := individual_defs[population_selected_id] as Dictionary
		game_selected_member_lbl.text = "Selected: %s | %dy | resources %s | health %s%% | fertility %s%% | %s" % [
			str(selected.get("name", population_selected_id)),
			int(selected.get("age", 0)),
			FitnessGameRules.format_number(float(selected.get("energy", 0.0))),
			FitnessGameRules.format_number(float(selected.get("health", 1.0)) * 100.0),
			FitnessGameRules.format_number(float(selected.get("fertility", 1.0)) * 100.0),
			"Alive" if bool(selected.get("alive", true)) else "Dead",
		]


func _player_interaction_snapshot() -> Dictionary:
	if game_member_inbreeding_dirty:
		_game_refresh_member_own_inbreeding()
	var matrix := _game_decision_relationship_matrix()
	var origin_id := _game_fitness_origin_id()
	if origin_id.is_empty() or not individual_defs.has(origin_id):
		origin_id = population_protagonist_id
	var members: Array[Dictionary] = []
	for key in individual_defs.keys():
		var iid := str(key)
		members.append(_player_interaction_member_snapshot(iid, matrix, origin_id))
	var relatives := _player_interaction_top_relatives(members)
	var children := _player_interaction_children(members)
	var candidates := _player_interaction_mate_candidates(members)
	var controlled := _player_interaction_controlled_members(members)
	var opening_state := _opening_chapter_state().duplicate(true)
	var progress := _curriculum_progress()
	if progress.is_empty() or not game_state.has("curriculum"):
		progress = OpeningCampaignCurriculum.default_progress()
		_curriculum_save(progress)
	_announce_newly_needed_views(progress)
	var body_done := bool(progress.get("body_done", false)) or bool(opening_state.get("body_done", false)) or bool(game_state.get("campaign_from_opening", false))
	var dredge := OpeningCampaignCurriculum.dredge_flags(progress)
	# Legacy save compat: if curriculum lacks body_done but chapter ended, campaign salvage fills elements (no advance button)
	if body_done and not bool(dredge.get("give", false)) and int(game_state.get("unlocked_stage", 0)) >= 1:
		dredge = CampaignSpine.dredge_flags(
			int(opening_state.get("act", 1)),
			true,
			int(game_state.get("unlocked_stage", 0)),
			bool(game_state.get("victory", false))
		)
	dredge["next_turn"] = false
	# Force child cards when biological children exist so 'born but not on desk' can't happen.
	if not children.is_empty():
		dredge["child_cards"] = true
	# Force mate cards when mates exist so 'recruited but not on desk' can't happen.
	if not candidates.is_empty():
		dredge["mate_card"] = true
	opening_state["line"] = OpeningCampaignCurriculum.desk_line(progress)
	opening_state["banner"] = OpeningCampaignCurriculum.progress_summary(progress)
	opening_state["body_done"] = body_done
	return {
		"protagonist_id": population_protagonist_id,
		"selected_id": population_selected_id,
		"protagonist": _player_interaction_member_snapshot(population_protagonist_id, matrix, origin_id) if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id) else {},
		"members": members,
		"children": children,
		"relatives": relatives,
		"candidates": candidates,
		"controlled": controlled,
		"stats": _player_interaction_stats(members, candidates),
		"research": _player_interaction_research_summary(),
		"active_research_effect_ids": research_active_effect_ids.keys(),
		"research_progress_cycles": research_progress_cycles.duplicate(true),
		"game_state": game_state.duplicate(true),
		"population_average_inbreeding": population_average_inbreeding,
		"gene_shares_enabled": game_gene_shares_enabled,
		"consciousness_enabled": game_consciousness_enabled,
		"acceptance_cheat_enabled": game_acceptance_cheat_enabled,
		"desk_mode": player_desk_mode,
		"desk_paused": game_auto_demo_paused,
		"desk_speed": game_auto_demo_speed,
		"opening_funds": _opening_funds_get() if player_desk_mode == "opening" else (
			_game_player_energy() if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id) else FitnessGameRules.DEFAULT_ENERGY
		),
		"opening_chapter": opening_state,
		"curriculum": progress,
		"dredge": dredge,
		"desk_view_modes": desk_view_modes.duplicate(true),
		"desk_view_unlocks": _desk_view_unlock_flags(progress, body_done),
		"task_list": OpeningCampaignCurriculum.task_list_entries(),
		"desk_result": str(game_state.get("desk_result", "")),
		"opening_recruit_cost": _opening_recruit_outsider_cost(),
		"opening_reproduce_cost": _opening_reproduce_cost(),
	}


func _desk_view_unlock_flags(progress: Dictionary, _body_done: bool) -> Dictionary:
	## Desk views: opening 'need' unlock OR tech research complete.
	var researched := _researched_technology_ids()
	var need_flags := OpeningCampaignCurriculum.views_unlocked_by_need(progress)
	var flags: Dictionary = {}
	for mode in ResearchUnlockRegistry.VIEW_ORDER_EARLY_TO_LATE:
		flags[mode] = ResearchUnlockRegistry.can_use_view_with_need(mode, researched, need_flags)
	return flags


func _announce_newly_needed_views(progress: Dictionary) -> void:
	## New beat need-views: banner on first appearance and auto-open once so numbers appear on cards.
	var announced: Dictionary = (game_state.get("announced_view_unlocks", {}) as Dictionary).duplicate(true)
	var lines: PackedStringArray = []
	var revealed: Array[String] = []
	for mode in OpeningCampaignCurriculum.newly_needed_views(progress):
		if bool(announced.get(mode, false)):
			continue
		if not OpeningCampaignCurriculum.view_unlocked_by_need(mode, progress):
			continue
		announced[mode] = true
		desk_view_modes[mode] = true
		revealed.append(mode)
		lines.append(OpeningCampaignCurriculum.view_need_reveal_line(mode))
		if mode == "fitness":
			game_state["viewed_fitness"] = true
		if mode == "own_inbreeding":
			game_state["viewed_inbreeding"] = true
		if mode == "own_consciousness" or mode == "all_consciousness":
			game_consciousness_enabled = true
	game_state["announced_view_unlocks"] = announced
	if lines.is_empty():
		return
	var joined := " ".join(lines)
	game_state["desk_result"] = joined
	_game_log_event(joined)
	# Defer practice logging to avoid recursive refresh in snapshot.
	call_deferred("_note_revealed_view_practices", revealed)


func _note_revealed_view_practices(modes: Array[String]) -> void:
	for mode in modes:
		_curriculum_note_event("view_%s" % mode)


func _seed_announced_views_before_current_beat(progress: Dictionary) -> void:
	## Task jump: earlier beat views count as prompted; only current beat's new views get banner.
	var announced: Dictionary = {}
	var beat_idx := clampi(int(progress.get("beat_index", 0)), 0, OpeningCampaignCurriculum.BEAT_ORDER.size() - 1)
	for i in range(beat_idx):
		var beat_id := OpeningCampaignCurriculum.BEAT_ORDER[i]
		for mode in OpeningCampaignCurriculum.VIEW_NEED_BY_BEAT.get(beat_id, []) as Array:
			announced[str(mode)] = true
	game_state["announced_view_unlocks"] = announced


func _on_desk_view_toggled(mode: String) -> void:
	# Desk already toggled switch; sync only, don't toggle again.
	if player_interaction_screen != null:
		desk_view_modes = player_interaction_screen.desk_view_modes.duplicate(true)
	elif desk_view_modes.has(mode):
		desk_view_modes.erase(mode)
	else:
		desk_view_modes[mode] = true
	if mode == "fitness":
		game_state["viewed_fitness"] = true
	if mode == "own_inbreeding":
		game_state["viewed_inbreeding"] = true
	# Log curriculum practice when opening (enabling) a view.
	if bool(desk_view_modes.get(mode, false)):
		_curriculum_note_event("view_%s" % mode)


func _on_opening_task_jump_requested(beat_id: String) -> void:
	if player_desk_mode != "opening":
		player_desk_mode = "opening"
	# Task list button click sync-split desk crashes.
	call_deferred("_load_opening_task_scenario", str(beat_id))


func _load_opening_task_scenario(beat_id: String) -> void:
	if OpeningCampaignCurriculum.BEAT_ORDER.find(beat_id) < 0:
		_game_log_event("Unknown task: %s" % beat_id)
		return
	curriculum_celebrate_busy = false
	if player_interaction_screen != null and player_interaction_screen.has_method("cancel_practice_celebrate"):
		player_interaction_screen.cancel_practice_celebrate()
	_set_acceptance_cheat_enabled(false, false)
	_opening_build_standard_cast(beat_id)
	var progress := OpeningCampaignCurriculum.progress_jumped_to_beat(beat_id)
	_curriculum_save(progress)
	# Align growth effort gate with curriculum count so reproduction beat isn't blocked.
	game_state["growth_actions"] = maxi(
		int(game_state.get("growth_actions", 0)),
		int((progress.get("counters", {}) as Dictionary).get("growth", 0))
	)
	game_state["started"] = true
	game_state["ended"] = false
	game_state["game_over"] = false
	game_state["victory"] = false
	game_state["campaign_from_opening"] = bool(progress.get("body_done", false))
	game_state["opening_funds_seeded"] = true
	game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), OpeningCampaignCurriculum.MAX_TURNS_FOR_CAMPAIGN)
	game_state["stage_entered_turn"] = int(game_state.get("turn", 1))
	_opening_grant_techs_for_beat(beat_id)
	_seed_announced_views_before_current_beat(progress)
	if OpeningCampaignCurriculum.view_unlocked_by_need("fitness", progress) or ResearchUnlockRegistry.can_use_view("fitness", _researched_technology_ids()):
		game_state["viewed_fitness"] = true
	if OpeningCampaignCurriculum.view_unlocked_by_need("own_inbreeding", progress) or ResearchUnlockRegistry.can_use_view("own_inbreeding", _researched_technology_ids()):
		game_state["viewed_inbreeding"] = true
	if research_active_effect_ids.has("tech_self_inscription") or research_active_effect_ids.has("tech_consciousness_copy"):
		game_consciousness_enabled = true
	_research_invalidate_effect_cache()
	desk_view_modes.clear()
	# Standard scenarios show tech tree by real visibility, not forced 'show all'.
	research_show_all_nodes = false
	_opening_funds_set(PlayerInteractionScreen.OPENING_TEST_FUNDS)
	_opening_prepare_beat_resources(beat_id)
	game_state["desk_result"] = ""
	game_state["action_points"] = maxi(int(game_state.get("action_points", 0)), FitnessGameRules.DEFAULT_ACTION_POINTS)
	# After task jump, unlocked_stage aligns with curriculum beat (including negative stage before body_done).
	var desired_stage := OpeningCampaignCurriculum.campaign_stage(progress)
	game_state["unlocked_stage"] = maxi(0, desired_stage)
	game_state["objective_stage"] = int(game_state.get("unlocked_stage", 0))
	var chapter := {
		"act": 3 if bool(progress.get("body_done", false)) else 1,
		"survival_count": int((progress.get("counters", {}) as Dictionary).get("survival", 0)),
		"work_count": int((progress.get("counters", {}) as Dictionary).get("work", 0)),
		"growth_count": int((progress.get("counters", {}) as Dictionary).get("growth", 0)),
		"body_done": bool(progress.get("body_done", false)),
		"done": false,
		"baseline_fitness": _calculate_population_fitness(_game_fitness_origin_id()) if not population_protagonist_id.is_empty() else 0.0,
		"ending_fitness": 0.0,
		"banner": OpeningCampaignCurriculum.progress_summary(progress),
		"line": OpeningCampaignCurriculum.desk_line(progress),
	}
	game_state["opening_chapter"] = chapter
	player_desk_mode = "opening"
	player_desk_refresh_queued = false
	_game_log_event("Loaded task standard scenario: %s" % OpeningCampaignCurriculum.beat_title(beat_id))
	_game_log_event(OpeningCampaignCurriculum.lesson_for_current(progress))
	_refresh_game_ui()
	_refresh_population_tree_ui()
	_show_player_interaction_screen()
	call_deferred("_curriculum_try_present_or_celebrate")


func _opening_grant_techs_for_beat(beat_id: String) -> void:
	## Grant tech the task standard scenario should have completed along arrow paths; don't skip upstream.
	research_active_effect_ids.clear()
	research_progress_cycles.clear()
	var targets: Array[String] = []
	match beat_id:
		"fitness_research":
			# Research just opened: no pre-granted tech. Only root nodes without prerequisites on desk/tree.
			targets = []
		"inbreeding_pressure":
			targets = ["tech_body_maintenance", "tech_bloodline_mapping"]
		"new_blood":
			targets = [
				"tech_body_maintenance", "tech_bloodline_mapping", "tech_metabolic_scheduling",
				"tech_personality_computation", "tech_pairing_calculation",
			]
		"consciousness_net":
			targets = [
				"tech_body_maintenance", "tech_tissue_repair", "tech_neural_interface",
				"tech_personality_computation", "tech_self_inscription",
				"tech_consciousness_copy", "tech_consciousness_migration",
				"tech_bloodline_mapping", "tech_genetic_diffusion",
			]
		_:
			targets = []
	for tech_id in ResearchUnlockRegistry.prerequisite_closure(targets):
		research_active_effect_ids[tech_id] = true


func _opening_build_standard_cast(beat_id: String) -> void:
	## Build complete standard population for task jump to avoid missing cards/people slot errors.
	var beat_idx := OpeningCampaignCurriculum.BEAT_ORDER.find(beat_id)
	individual_defs.clear()
	game_member_inbreeding_dirty = true
	population_protagonist_id = ""
	population_selected_id = ""
	current_individual_id = ""
	population_consciousness_donor_id = ""
	research_progress_cycles.clear()
	# Keep tech needed for this beat; clear rest, loader fills back.
	research_active_effect_ids.clear()
	game_gene_shares_enabled = false
	game_consciousness_enabled = false
	_acceptance_member({"id": "i_f", "name": "Father", "sex": "M", "generation": 1, "order": 1, "age": 48, "energy": 40.0, "health": 0.92, "fertility": 0.7})
	_acceptance_member({"id": "i_m", "name": "Mother", "sex": "F", "generation": 1, "order": 2, "age": 46, "energy": 42.0, "health": 0.94, "fertility": 0.72})
	_acceptance_member({
		"id": "i_p", "name": "I-1", "sex": "M", "generation": 2, "order": 1,
		"father": "i_f", "mother": "i_m", "age": 22, "energy": 28.0, "health": 1.0, "fertility": 1.0,
	})
	# Close kin: full siblings, R≈0.5
	_acceptance_member({
		"id": "i_r", "name": "Close kin", "sex": "F", "generation": 2, "order": 2,
		"father": "i_f", "mother": "i_m", "age": 26, "energy": 36.0, "health": 0.96, "fertility": 0.9,
	})
	population_protagonist_id = "i_p"
	population_selected_id = "i_p"
	current_individual_id = "i_p"
	game_state["consciousness_origin_id"] = "i_p"
	game_state["turn"] = 8 + maxi(0, beat_idx)
	if beat_idx >= OpeningCampaignCurriculum.BEAT_ORDER.find("mate_and_breed"):
		_acceptance_member({
			"id": "i_mate", "name": "Mate-ready", "sex": "F", "generation": 2, "order": 5,
			"age": 24, "energy": 34.0, "health": 0.98, "fertility": 0.95,
			"is_outsider": true, "population_origin": "introduced",
		})
	if beat_idx >= OpeningCampaignCurriculum.BEAT_ORDER.find("raise_children"):
		_acceptance_member({
			"id": "i_c1", "name": "Child A", "sex": "M", "generation": 3, "order": 1,
			"father": "i_p", "mother": "i_mate" if individual_defs.has("i_mate") else "",
			"age": 6, "energy": 20.0, "health": 0.9, "fertility": 0.2,
		})
		_acceptance_member({
			"id": "i_c2", "name": "Child B", "sex": "F", "generation": 3, "order": 2,
			"father": "i_p", "mother": "i_mate" if individual_defs.has("i_mate") else "",
			"age": 4, "energy": 18.0, "health": 0.88, "fertility": 0.15,
		})
	if beat_idx >= OpeningCampaignCurriculum.BEAT_ORDER.find("new_blood"):
		_acceptance_member({
			"id": "i_out", "name": "Outsider", "sex": "M", "generation": 2, "order": 8,
			"age": 28, "energy": 30.0, "health": 0.95, "fertility": 0.9,
		})
	_game_refresh_member_own_inbreeding()
	population_protagonist_baseline_fitness = _calculate_population_fitness("i_p")


func _player_interaction_member_snapshot(iid: String, matrix: Dictionary, origin_id: String) -> Dictionary:
	if iid.is_empty() or not individual_defs.has(iid):
		return {}
	var info := individual_defs[iid] as Dictionary
	var relationship := 1.0 if iid == origin_id else _game_decision_relationship_get(matrix, origin_id, iid)
	var inbreeding := _game_member_own_inbreeding(iid)
	return {
		"id": iid,
		"name": str(info.get("name", iid)),
		"sex": str(info.get("sex", "U")),
		"generation": int(info.get("generation", 1)),
		"order": int(info.get("order", 1)),
		"father": str(info.get("father", "")),
		"mother": str(info.get("mother", "")),
		"x": float(info.get("x", 0.0)),
		"y": float(info.get("y", 0.0)),
		"age": int(info.get("age", 0)),
		"alive": bool(info.get("alive", true)),
		"health": clampf(float(info.get("health", 1.0)), 0.0, 1.0),
		"fertility": clampf(float(info.get("fertility", 1.0)), 0.0, 1.0),
		"energy": float(info.get("energy", 0.0)),
		"gene_contributions": (info.get("gene_contributions", []) as Array).duplicate(true),
		"relationship": relationship,
		"inbreeding": inbreeding,
		"own_inbreeding": inbreeding,
		"fitness": _calculate_population_fitness_with_matrix(iid, matrix),
		"risk": _individual_death_risk_label(info, inbreeding),
		"controller_faction_id": str(info.get("controller_faction_id", iid)),
		"consciousness_departed": bool(info.get("consciousness_departed", false)),
	}


func _player_interaction_top_relatives(members: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in members:
		if str(item.get("id", "")) == population_protagonist_id:
			continue
		if not bool(item.get("alive", true)):
			continue
		if float(item.get("relationship", 0.0)) <= 0.0001:
			continue
		var copy := item.duplicate(true)
		copy["tag"] = "Key Close Kin"
		# Don't show R on card face; numbers only after unlocking view and opening.
		result.append(copy)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := float(a.get("relationship", 0.0))
		var rb := float(b.get("relationship", 0.0))
		if absf(ra - rb) > 0.0001:
			return ra > rb
		return float(a.get("fitness", 0.0)) > float(b.get("fitness", 0.0))
	)
	return result


func _player_interaction_children(members: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if population_protagonist_id.is_empty():
		return result
	for item in members:
		if str(item.get("id", "")) == population_protagonist_id:
			continue
		if str(item.get("father", "")) != population_protagonist_id and str(item.get("mother", "")) != population_protagonist_id:
			continue
		var copy := item.duplicate(true)
		copy["tag"] = "Offspring"
		result.append(copy)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var turn_a := int((individual_defs[str(a.get("id", ""))] as Dictionary).get("born_turn", 0)) if individual_defs.has(str(a.get("id", ""))) else 0
		var turn_b := int((individual_defs[str(b.get("id", ""))] as Dictionary).get("born_turn", 0)) if individual_defs.has(str(b.get("id", ""))) else 0
		if turn_a != turn_b:
			return turn_a > turn_b
		return int(a.get("age", 0)) < int(b.get("age", 0))
	)
	return result


func _player_interaction_mate_candidates(members: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return result
	var protagonist := individual_defs[population_protagonist_id] as Dictionary
	var protagonist_sex := str(protagonist.get("sex", "U"))
	var matrix := _game_decision_relationship_matrix()
	for item in members:
		var iid := str(item.get("id", ""))
		if iid.is_empty() or iid == population_protagonist_id or not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		if not bool(info.get("alive", true)):
			continue
		if not _game_reproductive_age_with_research(info):
			continue
		var sex := str(info.get("sex", "U"))
		if protagonist_sex != "U" and sex != "U" and protagonist_sex == sex:
			continue
		var pair_r := _game_decision_relationship_get(matrix, population_protagonist_id, iid)
		var expected_child_r := 0.5 * (1.0 + pair_r)
		var is_outsider := bool(info.get("is_outsider", false)) or str(info.get("population_origin", "")) == "introduced"
		# Fitness score still reference; opening desk prioritizes 'suitable mates' = low kinship / outsiders.
		var fitness_score := expected_child_r * clampf(float(info.get("fertility", 1.0)), 0.0, 1.0) * clampf(float(info.get("health", 1.0)), 0.0, 1.0)
		var copy := item.duplicate(true)
		copy["tag"] = "Mate-ready" if is_outsider or pair_r <= 0.08 else "Close-kin mating"
		copy["candidate_score"] = fitness_score
		copy["expected_child_r"] = expected_child_r
		copy["pair_inbreeding"] = pair_r * 0.5
		copy["is_outsider"] = is_outsider
		copy["relationship"] = pair_r
		result.append(copy)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		# 0) just selected/recruited first 1) outsiders 2) lower kinship 3) better body
		var prefer := population_selected_id
		if prefer.is_empty():
			prefer = str(game_state.get("last_recruited_id", ""))
		var ap := 1 if str(a.get("id", "")) == prefer else 0
		var bp := 1 if str(b.get("id", "")) == prefer else 0
		if ap != bp:
			return ap > bp
		var ao := 1 if bool(a.get("is_outsider", false)) else 0
		var bo := 1 if bool(b.get("is_outsider", false)) else 0
		if ao != bo:
			return ao > bo
		var ra := float(a.get("relationship", 0.0))
		var rb := float(b.get("relationship", 0.0))
		if absf(ra - rb) > 0.0001:
			return ra < rb
		return float(a.get("candidate_score", 0.0)) > float(b.get("candidate_score", 0.0))
	)
	return result


func _player_interaction_controlled_members(members: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not game_consciousness_enabled:
		return result
	var protagonist_faction := _population_protagonist_consciousness_faction_id()
	for item in members:
		var iid := str(item.get("id", ""))
		if iid.is_empty() or iid == population_protagonist_id:
			continue
		if str(item.get("controller_faction_id", iid)) != protagonist_faction:
			continue
		var copy := item.duplicate(true)
		copy["tag"] = "Controlled body"
		copy["reason"] = "Part of your consciousness network; usable for copy/transfer/resource routing."
		result.append(copy)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("fitness", 0.0)) > float(b.get("fitness", 0.0))
	)
	return result


func _player_interaction_stats(members: Array[Dictionary], candidates: Array[Dictionary]) -> Dictionary:
	var alive_count := 0
	var reproductive_count := 0
	var total_energy := 0.0
	var faction_lookup: Dictionary = {}
	for item in members:
		if not bool(item.get("alive", true)):
			continue
		alive_count += 1
		total_energy += float(item.get("energy", 0.0))
		var iid := str(item.get("id", ""))
		if not iid.is_empty() and individual_defs.has(iid) and _game_reproductive_age_with_research(individual_defs[iid] as Dictionary):
			reproductive_count += 1
		var faction_id := str(item.get("controller_faction_id", iid))
		if game_consciousness_enabled and not faction_id.is_empty() and faction_id != iid:
			faction_lookup[faction_id] = true
	var average_energy := total_energy / float(maxi(1, alive_count))
	var pressure := "Low"
	if alive_count >= 50 or average_energy < 24.0:
		pressure = "High"
	elif alive_count >= 30 or average_energy < 42.0:
		pressure = "Medium"
	return {
		"total_count": members.size(),
		"alive_count": alive_count,
		"reproductive_count": reproductive_count,
		"candidate_count": candidates.size(),
		"average_inbreeding": _game_average_inbreeding(),
		"average_energy": average_energy,
		"resource_pressure": pressure,
		"faction_count": faction_lookup.size(),
	}


func _player_interaction_research_summary() -> Array[Dictionary]:
	## Desk research cards: only nodes with all arrow prerequisites settled; opening starts with root nodes only.
	var result: Array[Dictionary] = []
	var researched := _researched_technology_ids()
	var researched_lookup: Dictionary = {}
	for rid in researched:
		researched_lookup[rid] = true
	var required_cycles := ResearchUnlockRegistry.required_cycles()
	var ordered := ResearchUnlockRegistry.all_technology_ids()
	ordered.sort_custom(func(a: String, b: String) -> bool:
		var la := ResearchUnlockRegistry.LANE_ORDER.find(ResearchUnlockRegistry.technology_lane(a))
		var lb := ResearchUnlockRegistry.LANE_ORDER.find(ResearchUnlockRegistry.technology_lane(b))
		if la != lb:
			return la < lb
		var pa := ResearchUnlockRegistry.direct_prerequisites(a).size()
		var pb := ResearchUnlockRegistry.direct_prerequisites(b).size()
		if pa != pb:
			return pa < pb
		return a < b
	)
	for id in ordered:
		var done := researched_lookup.has(id)
		var progress := required_cycles if done else clampi(int(research_progress_cycles.get(id, 0)), 0, required_cycles)
		var period_cost := ResearchUnlockRegistry.research_period_cost(id)
		var prereq_ids := ResearchUnlockRegistry.direct_prerequisites(id)
		var prereq_names: Array[String] = []
		var prereq_ok := ResearchUnlockRegistry.prerequisites_satisfied(id, researched)
		for pid in prereq_ids:
			prereq_names.append(_research_technology_name(pid))
		var next_names: Array[String] = []
		for nid in ResearchUnlockRegistry.direct_unlocks(id):
			next_names.append(_research_technology_name(nid))
		var view_names: Array[String] = []
		for mode in ResearchUnlockRegistry.views_unlocked_by(id):
			view_names.append(ResearchUnlockRegistry.view_label(mode))
		# available = prerequisites settled and incomplete (roots have none, available at opening).
		var available := prereq_ok and not done
		var dossier := ResearchStoryArchive.dossier(id)
		result.append({
			"id": id,
			"name": _research_technology_name(id),
			"designation": str(dossier.get("designation", "")),
			"whisper": str(dossier.get("whisper", "")),
			"story": str(dossier.get("story", "")),
			"condition_story": str(dossier.get("condition", "")),
			"after_story": str(dossier.get("after", "")),
			"period_cost": period_cost,
			"required_cycles": required_cycles,
			"progress_cycles": progress,
			"done": done,
			"available": available,
			"prereq_ok": prereq_ok,
			"lane": ResearchUnlockRegistry.technology_lane(id),
			"era": ResearchUnlockRegistry.technology_era(id),
			"era_name": ResearchUnlockRegistry.technology_era_name(id),
			"prerequisites": prereq_names,
			"unlocks": next_names,
			"unlocks_views": view_names,
			"effect": str(dossier.get("after", ResearchUnlockRegistry.effect_description(id))),
			"mechanics": ResearchUnlockRegistry.effect_description(id),
			"effect_line": ("%d/%d | per cycle %s | " % [progress, required_cycles, FitnessGameRules.format_number(period_cost)]) + (("Done | " if done else ("Investable | " if available else "Locked | ")) + str(dossier.get("whisper", ""))),
		})
	return result


func _set_population_view_transform() -> void:
	if population_tree_view == null:
		return
	population_view_zoom = clampf(population_view_zoom, 0.1, 2.8)
	population_tree_view.scale = Vector2(population_view_zoom, population_view_zoom)
	population_tree_view.position = population_view_pan


func _zoom_population_view(factor: float) -> void:
	if population_viewport == null or factor <= 0.0:
		return
	var focus := population_viewport.size * 0.5
	var before := (focus - population_view_pan) / population_view_zoom
	population_view_zoom = clampf(population_view_zoom * factor, 0.1, 2.8)
	population_view_pan = focus - before * population_view_zoom
	_set_population_view_transform()


func _reset_population_view() -> void:
	population_view_zoom = 1.0
	population_view_pan = Vector2(roundi(70.0 * ui_scale), roundi(16.0 * ui_scale))
	_set_population_view_transform()


func _fit_population_tree_to_viewport() -> void:
	# Headless regression runs have no stable viewport and Godot 4.6 can crash
	# while resolving deferred Control geometry there.
	if DisplayServer.get_name() == "headless":
		return
	if population_viewport == null or individual_defs.is_empty():
		return
	var viewport_size := population_viewport.size
	if viewport_size.x <= 4.0 or viewport_size.y <= 4.0:
		_fit_population_tree_to_viewport.call_deferred()
		return
	var node_size := Vector2(POPULATION_NODE_WIDTH * ui_scale, POPULATION_NODE_HEIGHT * ui_scale)
	var bounds := Rect2()
	var has_bounds := false
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var node_pos := Vector2(
			float(info.get("x", 220.0)) * ui_scale,
			float(info.get("y", 90.0)) * ui_scale
		)
		var node_rect := Rect2(node_pos, node_size)
		if has_bounds:
			bounds = bounds.merge(node_rect)
		else:
			bounds = node_rect
			has_bounds = true
	if not has_bounds:
		return
	# Keep one generation lane above and below the visible tree for adding relatives.
	var vertical_reserve := 260.0 * ui_scale
	bounds = Rect2(
		bounds.position - Vector2(80.0 * ui_scale, vertical_reserve),
		bounds.size + Vector2(160.0 * ui_scale, vertical_reserve * 2.0)
	)
	var margin := 48.0 * ui_scale
	var available := viewport_size - Vector2(margin * 2.0, margin * 2.0)
	if available.x <= 1.0 or available.y <= 1.0:
		return
	var fit_zoom := minf(available.x / maxf(bounds.size.x, 1.0), available.y / maxf(bounds.size.y, 1.0))
	population_view_zoom = clampf(fit_zoom, 0.1, 2.8)
	population_view_pan = viewport_size * 0.5 - bounds.get_center() * population_view_zoom
	_set_population_view_transform()


func _update_population_keyboard_pan(delta: float) -> void:
	if not (population_screen != null and population_screen.visible):
		return
	if _population_text_input_has_focus():
		population_pan_keys.clear()
		return
	var move_dir := Vector2.ZERO
	if bool(population_pan_keys.get(KEY_LEFT, false)) or bool(population_pan_keys.get(KEY_A, false)):
		move_dir.x += 1.0
	if bool(population_pan_keys.get(KEY_RIGHT, false)) or bool(population_pan_keys.get(KEY_D, false)):
		move_dir.x -= 1.0
	if bool(population_pan_keys.get(KEY_UP, false)) or bool(population_pan_keys.get(KEY_W, false)):
		move_dir.y += 1.0
	if bool(population_pan_keys.get(KEY_DOWN, false)) or bool(population_pan_keys.get(KEY_S, false)):
		move_dir.y -= 1.0
	if move_dir == Vector2.ZERO:
		return
	population_view_pan += move_dir.normalized() * population_view_pan_speed * delta
	_set_population_view_transform()


func _process(delta: float) -> void:
	_update_population_keyboard_pan(delta)


func _population_text_input_has_focus() -> bool:
	return (
		(population_name_edit != null and population_name_edit.has_focus())
		or (population_average_inbreeding_edit != null and population_average_inbreeding_edit.has_focus())
		or (population_rename_line_edit != null and population_rename_line_edit.has_focus())
		or (population_age_spin != null and population_age_spin.get_line_edit().has_focus())
	)


func _show_population_family() -> void:
	if research_tree_screen != null:
		research_tree_screen.visible = false
	if player_interaction_screen != null:
		player_interaction_screen.visible = false
	if technology_comparison_screen != null:
		technology_comparison_screen.visible = false
	if population_screen != null:
		population_screen.visible = true
	_refresh_population_view_toggle_buttons()
	_refresh_strategy_plane_view()


func _roman_generation(v: int) -> String:
	var value := maxi(1, v)
	var roman := ""
	var values := [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1]
	var symbols := ["M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"]
	for i in range(values.size()):
		while value >= int(values[i]):
			roman += str(symbols[i])
			value -= int(values[i])
	return roman


func _default_tree_position(generation: int, order: int) -> Vector2:
	return Vector2(220.0 + float(order - 1) * 380.0 + float((generation - 1) * 30.0), 90.0 + float(generation - 1) * 380.0)


func _next_individual_id() -> String:
	var max_no := 0
	for iid_key in individual_defs.keys():
		var iid := str(iid_key)
		if not iid.begins_with("i_"):
			continue
		var suffix := iid.substr(2)
		# Task scenarios use non-numeric ids like i_p/i_mate; max only pure numeric ids to avoid int('mate')=0.
		if suffix.is_valid_int():
			max_no = maxi(max_no, int(suffix))
	var candidate := "i_%d" % (max_no + 1)
	var guard := 0
	while individual_defs.has(candidate) and guard < 10000:
		max_no += 1
		candidate = "i_%d" % (max_no + 1)
		guard += 1
	return candidate


func _population_member_code(generation: int, order: int) -> String:
	return PopulationLayoutUtils.population_member_code(generation, order, Callable(self, "_roman_generation"))


func _population_is_legacy_generated_name(name_text: String) -> bool:
	return PopulationLayoutUtils.population_is_legacy_generated_name(name_text)


func _population_is_generated_code_name(name_text: String) -> bool:
	return PopulationLayoutUtils.population_is_generated_code_name(name_text)


func _population_node_title(info: Dictionary, fallback_id: String) -> String:
	var generation := int(info.get("generation", 1))
	var order := int(info.get("order", 1))
	var code := _population_member_code(generation, order)
	var display_name := str(info.get("name", "")).strip_edges()
	var title := code
	if display_name.is_empty() or display_name == code or _population_is_legacy_generated_name(display_name):
		title = code
	else:
		title = "%s\n%s" % [code, display_name]
	if not bool(info.get("alive", true)):
		title += "\n[Dead]"
	if game_consciousness_enabled:
		if bool(info.get("consciousness_departed", false)):
			title += "\n[Consciousness Departed]"
		elif bool(info.get("previous_consciousness_ended", false)):
			title += "\n[Consciousness Vessel]"
		var controller_id := str(info.get("controller_faction_id", str(info.get("id", fallback_id))))
		var self_id := str(info.get("id", fallback_id))
		if not controller_id.is_empty() and controller_id != self_id:
			title += "\nCtl:%s" % _game_member_name(controller_id)
	var iid := str(info.get("id", fallback_id))
	var view_line := _population_node_view_line(info, iid)
	if not view_line.is_empty():
		return "%s\n%s" % [title, view_line]
	if population_coefficient_mode.is_empty():
		return title
	if iid == population_coefficient_base_id:
		if population_coefficient_mode == "relationship":
			return "%s\nKinship R = 1" % title
		return "%s\n[Calculation Baseline]" % title
	var value := float(population_coefficient_values.get(iid, 0.0))
	var coefficient_label := "Pairing inbreeding F" if population_coefficient_mode == "inbreeding" else (
		"Kinship to protagonist R" if population_coefficient_base_id == population_protagonist_id else "Kinship R"
	)
	var coefficient_text := ("%.6f" % value).rstrip("0").rstrip(".")
	return "%s\n%s = %s" % [title, coefficient_label, coefficient_text]


func _refresh_population_view_values() -> void:
	population_view_values.clear()
	if population_view_mode.has("kinship_self") or population_view_mode.has("kinship_selected"):
		var matrix := _game_decision_relationship_matrix()
		var kinship_self_values: Dictionary = {}
		var kinship_selected_values: Dictionary = {}
		var self_base_id := _game_fitness_origin_id()
		if self_base_id.is_empty() or not individual_defs.has(self_base_id):
			self_base_id = population_protagonist_id
		var selected_base_id := population_selected_id if not population_selected_id.is_empty() and individual_defs.has(population_selected_id) else population_protagonist_id
		if population_view_mode.has("kinship_self") and not self_base_id.is_empty():
			for key in individual_defs.keys():
				var iid := str(key)
				kinship_self_values[iid] = 1.0 if iid == self_base_id else _game_decision_relationship_get(matrix, self_base_id, iid)
			population_view_values["kinship_self"] = kinship_self_values
		if population_view_mode.has("kinship_selected") and not selected_base_id.is_empty():
			for key in individual_defs.keys():
				var iid := str(key)
				kinship_selected_values[iid] = 1.0 if iid == selected_base_id else _game_decision_relationship_get(matrix, selected_base_id, iid)
			population_view_values["kinship_selected"] = kinship_selected_values
	if population_view_mode.has("fitness"):
		var fitness_values: Dictionary = {}
		var matrix := _game_decision_relationship_matrix()
		for key in individual_defs.keys():
			var iid := str(key)
			fitness_values[iid] = _calculate_population_fitness_with_matrix(iid, matrix)
		population_view_values["fitness"] = fitness_values
func _population_node_view_line(info: Dictionary, iid: String) -> String:
	var lines: Array[String] = []
	if population_view_mode.has("kinship_self"):
		var kinship_self_values := population_view_values.get("kinship_self", {}) as Dictionary
		if kinship_self_values.has(iid):
			lines.append("Kinship to self R = %s" % _format_population_coefficient(float(kinship_self_values.get(iid, 0.0))))
		else:
			lines.append("Kinship to self R = -")
	if population_view_mode.has("kinship_selected"):
		var kinship_selected_values := population_view_values.get("kinship_selected", {}) as Dictionary
		var base_id := population_selected_id if not population_selected_id.is_empty() and individual_defs.has(population_selected_id) else population_protagonist_id
		var base_name := _game_member_name(base_id)
		if kinship_selected_values.has(iid):
			lines.append("Kinship to %s R = %s" % [base_name, _format_population_coefficient(float(kinship_selected_values.get(iid, 0.0)))])
		else:
			lines.append("Kinship to %s R = -" % base_name)
	if population_view_mode.has("own_inbreeding"):
		lines.append("Own inbreeding F = %s" % _format_population_coefficient(_game_member_own_inbreeding(iid)))
	if population_view_mode.has("fitness"):
		var fitness_values := population_view_values.get("fitness", {}) as Dictionary
		lines.append("Fitness = %s" % _format_population_coefficient(float(fitness_values.get(iid, 0.0))))
	if population_view_mode.has("own_consciousness"):
		if _population_is_in_protagonist_consciousness(iid):
			lines.append("Protagonist consciousness control")
	if population_view_mode.has("all_consciousness"):
		if _population_member_has_active_consciousness_faction(iid, info):
			var faction_id := str(info.get("controller_faction_id", iid))
			lines.append("Consciousness source: %s" % ("Protagonist" if faction_id == _population_protagonist_consciousness_faction_id() else _game_member_name(faction_id)))
	return "\n".join(PackedStringArray(lines))


func _pedigree_order_for_relationship_matrix() -> Array[String]:
	var remaining: Array[String] = []
	for key in individual_defs.keys():
		remaining.append(str(key))
	remaining.sort_custom(func(a: String, b: String) -> bool:
		var info_a := individual_defs.get(a, {}) as Dictionary
		var info_b := individual_defs.get(b, {}) as Dictionary
		var gen_a := int(info_a.get("generation", 1))
		var gen_b := int(info_b.get("generation", 1))
		if gen_a == gen_b:
			return int(info_a.get("order", 1)) < int(info_b.get("order", 1))
		return gen_a < gen_b
	)
	var ordered: Array[String] = []
	var added: Dictionary = {}
	while not remaining.is_empty():
		var progressed := false
		for index in range(remaining.size() - 1, -1, -1):
			var iid := remaining[index]
			var info := individual_defs.get(iid, {}) as Dictionary
			var father_id := str(info.get("father", ""))
			var mother_id := str(info.get("mother", ""))
			var father_ready := father_id.is_empty() or not individual_defs.has(father_id) or added.has(father_id)
			var mother_ready := mother_id.is_empty() or not individual_defs.has(mother_id) or added.has(mother_id)
			if not father_ready or not mother_ready:
				continue
			ordered.append(iid)
			added[iid] = true
			remaining.remove_at(index)
			progressed = true
		if progressed:
			continue
		# Invalid cyclic links are treated as unknown ancestry instead of blocking the calculation.
		for iid in remaining:
			ordered.append(iid)
		remaining.clear()
	return ordered


func _relationship_matrix_key(id_a: String, id_b: String) -> String:
	return id_a + "|" + id_b


func _relationship_matrix_get(matrix: Dictionary, id_a: String, id_b: String) -> float:
	if id_a.is_empty() or id_b.is_empty():
		return 0.0
	var direct_key := _relationship_matrix_key(id_a, id_b)
	if matrix.has(direct_key):
		return float(matrix[direct_key])
	return float(matrix.get(_relationship_matrix_key(id_b, id_a), 0.0))


func _population_gene_contribution_map(info: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	var contributions := info.get("gene_contributions", []) as Array
	for item in contributions:
		var contribution := item as Dictionary
		var contributor_id := str(contribution.get("id", contribution.get("from", "")))
		if contributor_id.is_empty() or not individual_defs.has(contributor_id):
			continue
		var share := maxf(0.0, float(contribution.get("share", 0.0)))
		if share <= 0.000001:
			continue
		result[contributor_id] = float(result.get(contributor_id, 0.0)) + share
	var total := 0.0
	for key in result.keys():
		total += float(result[key])
	if total <= 0.000001:
		return {}
	for key in result.keys():
		result[key] = float(result[key]) / total
	return result


func _population_parent_contribution_map(info: Dictionary) -> Dictionary:
	var gene_map := _population_gene_contribution_map(info)
	if not gene_map.is_empty():
		return gene_map
	var result: Dictionary = {}
	var father_id := str(info.get("father", ""))
	var mother_id := str(info.get("mother", ""))
	if not father_id.is_empty() and individual_defs.has(father_id):
		result[father_id] = float(result.get(father_id, 0.0)) + 0.5
	if not mother_id.is_empty() and individual_defs.has(mother_id):
		result[mother_id] = float(result.get(mother_id, 0.0)) + 0.5
	var total := 0.0
	for key in result.keys():
		total += float(result[key])
	if total <= 0.000001:
		return {}
	for key in result.keys():
		result[key] = float(result[key]) / total
	return result


func _game_strategy_relationship_get(_matrix: Dictionary, id_a: String, id_b: String) -> float:
	if id_a.is_empty() or id_b.is_empty() or not individual_defs.has(id_a) or not individual_defs.has(id_b):
		return 0.0
	if id_a == id_b:
		return 1.0
	return FitnessGameRules.strategy_relationship(individual_defs[id_a] as Dictionary, individual_defs[id_b] as Dictionary)


func _game_decision_relationship_getter() -> Callable:
	# Fitness / NPC kinship / inbreeding all use blood kinship R. Strategy genes only bias NPC scores, never replace kinship.
	return Callable(self, "_relationship_matrix_get")


func _game_decision_relationship_matrix() -> Dictionary:
	return _build_additive_relationship_matrix()


func _game_decision_relationship_get(matrix: Dictionary, id_a: String, id_b: String) -> float:
	return _relationship_matrix_get(matrix, id_a, id_b)


func _parse_population_coefficient(text: String) -> Variant:
	var value_text := text.strip_edges()
	if value_text.is_empty():
		return null
	if value_text.contains("/"):
		var parts := value_text.split("/", false, 1)
		if parts.size() != 2 or not str(parts[0]).strip_edges().is_valid_float() or not str(parts[1]).strip_edges().is_valid_float():
			return null
		var denominator := float(str(parts[1]).strip_edges())
		if is_zero_approx(denominator):
			return null
		return float(str(parts[0]).strip_edges()) / denominator
	if not value_text.is_valid_float():
		return null
	return float(value_text)


func _format_population_coefficient(value: float) -> String:
	return ("%.6f" % value).rstrip("0").rstrip(".")


func _population_ancestor_set(individual_id: String, cache: Dictionary, visiting: Dictionary) -> Dictionary:
	if cache.has(individual_id):
		return (cache[individual_id] as Dictionary).duplicate()
	if individual_id.is_empty() or not individual_defs.has(individual_id) or visiting.has(individual_id):
		return {}
	visiting[individual_id] = true
	var ancestors := {individual_id: true}
	var info := individual_defs[individual_id] as Dictionary
	for parent_key in ["father", "mother"]:
		var parent_id := str(info.get(parent_key, ""))
		if parent_id.is_empty() or not individual_defs.has(parent_id):
			continue
		var parent_ancestors := _population_ancestor_set(parent_id, cache, visiting)
		for ancestor_id in parent_ancestors.keys():
			ancestors[ancestor_id] = true
	visiting.erase(individual_id)
	cache[individual_id] = ancestors.duplicate()
	return ancestors


func _population_has_common_ancestor(id_a: String, id_b: String, cache: Dictionary) -> bool:
	var ancestors_a := _population_ancestor_set(id_a, cache, {})
	var ancestors_b := _population_ancestor_set(id_b, cache, {})
	for ancestor_id in ancestors_a.keys():
		if ancestors_b.has(ancestor_id):
			return true
	return false


func _apply_population_average_inbreeding() -> void:
	if population_average_inbreeding_edit == null:
		return
	var parsed: Variant = _parse_population_coefficient(population_average_inbreeding_edit.text)
	if parsed == null:
		population_average_inbreeding_edit.text = _format_population_coefficient(population_average_inbreeding)
		if population_status_lbl != null:
			population_status_lbl.text = "Enter a decimal or fraction between 0 and 0.5."
		return
	var value := float(parsed)
	if value < 0.0 or value > 0.5:
		population_average_inbreeding_edit.text = _format_population_coefficient(population_average_inbreeding)
		if population_status_lbl != null:
			population_status_lbl.text = "Population average inbreeding must be between 0 and 0.5."
		return
	population_average_inbreeding = value
	game_member_inbreeding_dirty = true
	population_average_inbreeding_edit.text = _format_population_coefficient(value)
	_refresh_population_coefficient_values()
	_refresh_population_tree_ui()
	_save_population_state_to_disk()
	if population_status_lbl != null:
		population_status_lbl.text = "Applied population average inbreeding F=%s; kinship R for no-common-ancestor individuals = %s." % [
			_format_population_coefficient(value),
			_format_population_coefficient(value * 2.0),
		]


func _build_additive_relationship_matrix() -> Dictionary:
	var matrix: Dictionary = {}
	var ordered := _pedigree_order_for_relationship_matrix()
	var processed: Array[String] = []
	var ancestry_cache: Dictionary = {}
	var baseline_relationship := clampf(population_average_inbreeding * 2.0, 0.0, 1.0)
	for iid in ordered:
		var info := individual_defs.get(iid, {}) as Dictionary
		var is_outsider := str(info.get("population_origin", "initial")) == "introduced"
		var contribution_map := _population_parent_contribution_map(info)
		var valid_contribution_map: Dictionary = {}
		for contributor_key in contribution_map.keys():
			var contributor_id := str(contributor_key)
			if processed.has(contributor_id):
				valid_contribution_map[contributor_id] = float(contribution_map[contributor_id])
		for previous_id in processed:
			var previous_info := individual_defs.get(previous_id, {}) as Dictionary
			var previous_is_outsider := str(previous_info.get("population_origin", "initial")) == "introduced"
			var includes_outsider := is_outsider or previous_is_outsider
			var relationship := 0.0
			if valid_contribution_map.is_empty():
				relationship = 0.0 if includes_outsider else baseline_relationship
			else:
				for contributor_key in valid_contribution_map.keys():
					var contributor_id := str(contributor_key)
					relationship += float(valid_contribution_map[contributor_id]) * _relationship_matrix_get(matrix, contributor_id, previous_id)
				if relationship <= 0.000001 and not _population_has_common_ancestor(iid, previous_id, ancestry_cache):
					relationship = 0.0 if includes_outsider else baseline_relationship
			matrix[_relationship_matrix_key(iid, previous_id)] = relationship
			matrix[_relationship_matrix_key(previous_id, iid)] = relationship
		var own_inbreeding := 0.0
		if not is_outsider:
			if valid_contribution_map.is_empty():
				own_inbreeding = population_average_inbreeding
			else:
				for a_key in valid_contribution_map.keys():
					var a_id := str(a_key)
					for b_key in valid_contribution_map.keys():
						var b_id := str(b_key)
						if a_id == b_id:
							continue
						own_inbreeding += float(valid_contribution_map[a_id]) * float(valid_contribution_map[b_id]) * _relationship_matrix_get(matrix, a_id, b_id)
				own_inbreeding = clampf(own_inbreeding, 0.0, 1.0)
		matrix[_relationship_matrix_key(iid, iid)] = 1.0 + own_inbreeding
		processed.append(iid)
	return matrix


func _set_population_coefficient_mode(base_id: String, mode: String) -> void:
	if not individual_defs.has(base_id):
		return
	if mode != "inbreeding" and mode != "relationship":
		return
	population_coefficient_base_id = base_id
	population_coefficient_mode = mode
	_refresh_population_coefficient_values()
	_refresh_population_tree_ui()
	if population_status_lbl != null:
		var base_name := str((individual_defs[base_id] as Dictionary).get("name", base_id))
		population_status_lbl.text = (
			"Baseline %s: show pairing offspring inbreeding F with other individuals."
			if mode == "inbreeding"
			else "Baseline %s: show kinship R with other individuals."
		) % base_name


func _refresh_population_coefficient_values() -> void:
	population_coefficient_values.clear()
	if population_coefficient_mode.is_empty() or not individual_defs.has(population_coefficient_base_id):
		population_coefficient_mode = ""
		population_coefficient_base_id = ""
		return
	var matrix := _game_decision_relationship_matrix()
	for key in individual_defs.keys():
		var iid := str(key)
		if iid == population_coefficient_base_id:
			continue
		var relationship := _game_decision_relationship_get(matrix, population_coefficient_base_id, iid)
		population_coefficient_values[iid] = relationship * 0.5 if population_coefficient_mode == "inbreeding" else relationship


func _calculate_population_fitness(protagonist_id: String) -> float:
	var matrix := _game_decision_relationship_matrix()
	return _calculate_population_fitness_with_matrix(protagonist_id, matrix)


func _calculate_population_fitness_with_matrix(protagonist_id: String, matrix: Dictionary) -> float:
	if protagonist_id.is_empty() or not individual_defs.has(protagonist_id):
		return 0.0
	var fitness := 0.0
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		if not bool(info.get("alive", true)):
			continue
		if iid == protagonist_id:
			fitness += 1.0
		else:
			fitness += maxf(0.0, _game_decision_relationship_get(matrix, protagonist_id, iid))
	return fitness


func _game_fitness_origin_id() -> String:
	var origin_id := str(game_state.get("consciousness_origin_id", ""))
	if not origin_id.is_empty() and individual_defs.has(origin_id):
		return origin_id
	return population_protagonist_id


func _refresh_population_fitness_panel() -> void:
	if population_protagonist_name_lbl == null:
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		population_protagonist_id = ""
		population_protagonist_name_lbl.text = "Protagonist: not selected"
		population_fitness_baseline_lbl.text = "-"
		population_fitness_lbl.text = "-"
		population_fitness_delta_lbl.text = "-"
		return
	var info := individual_defs[population_protagonist_id] as Dictionary
	var protagonist_name := str(info.get("name", population_protagonist_id))
	var origin_id := _game_fitness_origin_id()
	var fitness := _calculate_population_fitness(origin_id)
	var origin_name := _game_member_name(origin_id)
	population_protagonist_name_lbl.text = "Current body: %s\nConsciousness origin: %s" % [protagonist_name, origin_name]
	population_fitness_lbl.text = _format_population_coefficient(fitness)
	if not bool(game_state.get("started", false)):
		population_fitness_baseline_lbl.text = "Waiting to start"
		population_fitness_delta_lbl.text = "-"
		_fc(population_fitness_delta_lbl, Color(0.90, 0.90, 0.96))
		return
	var delta := fitness - population_protagonist_baseline_fitness
	population_fitness_baseline_lbl.text = _format_population_coefficient(population_protagonist_baseline_fitness)
	population_fitness_delta_lbl.text = ("%+.6f" % delta).rstrip("0").rstrip(".")
	if delta > 0.0000005:
		_fc(population_fitness_delta_lbl, Color(0.58, 0.94, 0.66))
	elif delta < -0.0000005:
		_fc(population_fitness_delta_lbl, Color(0.96, 0.58, 0.58))
	else:
		_fc(population_fitness_delta_lbl, Color(0.90, 0.90, 0.96))


func _set_population_protagonist(individual_id: String) -> void:
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return
	if bool(game_state.get("started", false)):
		_game_log_event("Can't change protagonist after start; restart and choose again.")
		_refresh_game_ui()
		return
	for key in individual_defs.keys():
		var iid := str(key)
		var member := individual_defs[iid] as Dictionary
		member["native_consciousness_id"] = iid
		member["controller_faction_id"] = iid
		member["controller_faction_color"] = ""
		member["consciousness_origin_id"] = ""
		member["copied_consciousness_from"] = ""
		member["previous_consciousness_ended"] = false
		member["consciousness_departed"] = false
		member["copy_turn"] = 0
		individual_defs[iid] = member
	population_consciousness_donor_id = ""
	game_state["consciousness_origin_id"] = ""
	game_state["copy_count"] = 0
	game_state["transfer_count"] = 0
	game_state["continuation_count"] = 0
	population_protagonist_id = individual_id
	population_protagonist_baseline_fitness = 0.0
	population_selected_id = individual_id
	_refresh_population_editor_options()
	_set_population_coefficient_mode(individual_id, "relationship")
	_save_population_state_to_disk()
	if population_status_lbl != null:
		population_status_lbl.text = "Set %s as protagonist; you can click Start Game now." % str((individual_defs[individual_id] as Dictionary).get("name", individual_id))
	_game_log_event("Set %s as protagonist." % str((individual_defs[individual_id] as Dictionary).get("name", individual_id)))
	_refresh_game_ui()


func _game_start() -> void:
	if bool(game_state.get("started", false)):
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		if population_status_lbl != null:
			population_status_lbl.text = "Right-click an individual and choose 'Set as Protagonist'."
		_game_log_event("No protagonist selected; can't start game.")
		_refresh_game_ui()
		return
	game_state["started"] = true
	game_state["ended"] = false
	game_state["game_over"] = false
	game_state["victory"] = false
	game_state["objective_stage"] = 0
	game_state["unlocked_stage"] = 0
	game_state["stage_entered_turn"] = 1
	game_state["growth_actions"] = 0
	game_state["viewed_fitness"] = false
	game_state["viewed_inbreeding"] = false
	game_state["npc_acted_turn"] = 0
	game_state["consciousness_origin_id"] = population_protagonist_id
	game_state["transfer_count"] = 0
	game_state["copy_count"] = 0
	game_state["continuation_count"] = 0
	game_state["tested_help"] = false
	game_state["tested_outsider"] = false
	game_state["tested_reproduction"] = false
	game_state["tested_npc"] = false
	game_state["tested_transfer"] = false
	game_state["pending_help"] = false
	game_state["pending_outsider"] = false
	game_state["pending_reproduction"] = false
	game_state["pending_transfer"] = false
	game_state["turn"] = 1
	game_state["max_turns"] = FitnessGameRules.DEFAULT_MAX_TURNS
	game_state["action_points"] = FitnessGameRules.DEFAULT_ACTION_POINTS
	var protagonist_body := individual_defs[population_protagonist_id] as Dictionary
	if not protagonist_body.has("energy"):
		protagonist_body["energy"] = FitnessGameRules.DEFAULT_ENERGY
	individual_defs[population_protagonist_id] = protagonist_body
	game_state["energy"] = _game_player_energy()
	# All members present when play begins belong to the initial population.
	for member_key in individual_defs.keys():
		var member_id := str(member_key)
		var member := individual_defs[member_id] as Dictionary
		member["is_outsider"] = false
		member["population_origin"] = "initial"
		individual_defs[member_id] = member
	population_protagonist_baseline_fitness = _calculate_population_fitness(_game_fitness_origin_id())
	_game_log_event("Start. Fitness baseline %s." % _format_population_coefficient(population_protagonist_baseline_fitness))
	_game_update_objectives()
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _game_end() -> void:
	if not bool(game_state.get("started", false)) or bool(game_state.get("ended", false)):
		if game_auto_demo_running:
			game_auto_demo_running = false
			game_turn_resolving = false
			_game_auto_reset_pause_state()
			_set_auto_demo_controls(false)
			_game_log_event("Auto demo stopped.")
			_refresh_game_ui()
		return
	game_auto_demo_running = false
	game_turn_resolving = false
	_game_auto_reset_pause_state()
	_set_auto_demo_controls(false)
	game_state["ended"] = true
	game_state["game_over"] = true
	var fitness := _calculate_population_fitness(_game_fitness_origin_id())
	_game_log_event("Player ended game. Final fitness %s, change %s." % [
		_format_population_coefficient(fitness),
		_format_population_coefficient(fitness - population_protagonist_baseline_fitness),
	])
	_refresh_game_ui()
	_save_population_state_to_disk()


func _game_restart() -> void:
	if game_auto_demo_running:
		game_auto_demo_running = false
		game_turn_resolving = false
	_game_auto_reset_pause_state()
	_set_auto_demo_controls(false)
	_initialize_population_baseline()
	if population_status_lbl != null:
		population_status_lbl.text = "Restarted: select protagonist, then click Start Game."


func _reset_population_from_button() -> void:
	if game_auto_demo_running:
		game_auto_demo_running = false
		game_turn_resolving = false
	_game_auto_reset_pause_state()
	_set_auto_demo_controls(false)
	_initialize_population_baseline()


func _game_run_auto_demo() -> void:
	if game_auto_demo_running or game_turn_resolving:
		return
	game_auto_demo_running = true
	_game_auto_reset_pause_state()
	_set_auto_demo_controls(true)
	_game_update_auto_demo_speed_label()
	await get_tree().process_frame
	if _game_prepare_current_state_for_auto_demo():
		await _game_run_current_auto_demo_loop()
		return
	seed(20260615)
	_initialize_population_baseline()
	_set_auto_demo_controls(true)
	await get_tree().process_frame
	if not (await _game_demo_step("Step 1/10: Reset pedigree, select initial child as protagonist.")):
		return
	var demo_protagonist := _find_default_protagonist_id()
	if demo_protagonist.is_empty():
		demo_protagonist = "i_3"
	_set_population_protagonist(demo_protagonist)
	_game_start()
	await _game_demo_wait()

	if not (await _game_demo_step("Step 2/10: Help father, show resource cost and health recovery.")):
		return
	population_selected_id = "i_1"
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_game_demo_ensure_player_budget(1, 12.0)
	_game_help_selected_member()
	await _game_demo_wait()

	if not (await _game_demo_step("Step 3/10: Advance 5 years, play all other individuals' turns.")):
		return
	await _game_advance_turn()
	await _game_demo_wait()

	if not (await _game_demo_step("Step 4/10: Accept outsider, show independent genetic source.")):
		return
	game_state["unlocked_stage"] = maxi(2, int(game_state.get("unlocked_stage", 0)))
	var before_ids := individual_defs.keys()
	_game_demo_ensure_player_budget(2, _game_recruit_outsider_energy_cost(int(game_state.get("turn", 1))))
	_game_recruit_outsider()
	var outsider_id := _game_demo_find_new_id(before_ids)
	await _game_demo_wait()

	if not (await _game_demo_step("Step 5/10: Advance 5 years again; watch outsider decide too.")):
		return
	await _game_advance_turn()
	await _game_demo_wait()

	if not (await _game_demo_step("Step 6/10: Protagonist picks outsider; show reproduction preview and inbreeding calc.")):
		return
	population_selected_id = population_protagonist_id
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_refresh_game_mate_options()
	if outsider_id.is_empty() or not individual_defs.has(outsider_id):
		outsider_id = _game_demo_find_outsider()
	_game_demo_select_mate(outsider_id)
	_game_demo_ensure_player_budget(2, _game_reproduction_energy_cost())
	_game_attempt_reproduction()
	await _game_demo_wait()

	if not (await _game_demo_step("Step 7/10: Advance 5 years; resolve reproduction, NPC actions, aging, death.")):
		return
	await _game_advance_turn()
	await _game_demo_wait()

	if not (await _game_demo_step("Step 8/10: Prepare consciousness transfer; find genetically compatible recipient.")):
		return
	game_state["unlocked_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE
	var transfer_target := _game_demo_transfer_target()
	if transfer_target.is_empty():
		transfer_target = _game_demo_create_transfer_target()
	population_selected_id = transfer_target
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_game_demo_ensure_player_budget(ConsciousnessTransferRules.ACTION_COST, _game_transfer_energy_cost())
	await _game_demo_wait()

	if not (await _game_demo_step("Step 9/10: Execute transfer. Original body dies; remaining resources split by kinship.")):
		return
	_game_attempt_consciousness_transfer(transfer_target)
	await _game_demo_wait()

	if not (await _game_demo_step("Step 10/10: Final 5 years; confirm new body, original gene fitness, all objectives.")):
		return
	await _game_advance_turn()
	await _game_demo_wait()

	if not (await _game_demo_step("New demo: find high-protection recipient, try consciousness copy; donor keeps body, recipient joins donor faction if accepting.")):
		return
	await _game_demo_attempt_consciousness_copy()
	await _game_demo_wait()

	var extra_turn := 1
	while game_auto_demo_running and bool(game_state.get("started", false)) and not bool(game_state.get("ended", false)):
		_game_demo_keep_running_body_alive()
		game_state["game_over"] = false
		game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), int(game_state.get("turn", 1)) + 24)
		if not (await _game_demo_step("Continued demo round %d: protagonist auto-acts by fitness gradient, then others." % extra_turn)):
			return
		await _game_run_auto_player_action()
		await _game_demo_wait()
		await _game_advance_turn()
		await _game_demo_wait()
		extra_turn += 1
		if _game_headless() and extra_turn > 4:
			break

	if _game_headless():
		game_auto_demo_running = false
		_set_auto_demo_controls(false)
		_game_log_event("Auto demo test done: headless mode advanced few rounds only.")
	elif bool(game_state.get("ended", false)):
		_game_log_event("Auto demo stopped by End Game.")
	elif not game_auto_demo_running:
		_game_log_event("Auto demo stopped; current state preserved.")
	else:
		_game_log_event("Auto demo still running. Click End Game to stop.")
	if not game_auto_demo_running or bool(game_state.get("ended", false)):
		_game_auto_reset_pause_state()
		_set_auto_demo_controls(false)
	_game_log_event("Auto demo loop exited.")
	_refresh_population_tree_ui()
	_save_population_state_to_disk_for_auto_turn(true)


func _game_prepare_current_state_for_auto_demo() -> bool:
	if individual_defs.is_empty():
		_initialize_population_baseline()
	var candidate_id := population_protagonist_id
	if candidate_id.is_empty() or not individual_defs.has(candidate_id):
		if not population_selected_id.is_empty() and individual_defs.has(population_selected_id):
			candidate_id = population_selected_id
		elif not current_individual_id.is_empty() and individual_defs.has(current_individual_id):
			candidate_id = current_individual_id
		else:
			for key in individual_defs.keys():
				var iid := str(key)
				if bool((individual_defs[iid] as Dictionary).get("alive", true)):
					candidate_id = iid
					break
	if candidate_id.is_empty() or not individual_defs.has(candidate_id):
		_game_log_event("Auto demo can't continue: no usable individuals.")
		game_auto_demo_running = false
		_set_auto_demo_controls(false)
		_refresh_game_ui()
		return false
	if population_protagonist_id != candidate_id:
		_set_population_protagonist(candidate_id)
	if bool(game_state.get("ended", false)):
		game_state["ended"] = false
		game_state["game_over"] = false
	if bool(game_state.get("game_over", false)) and not bool(game_state.get("victory", false)):
		game_state["game_over"] = false
	if not bool(game_state.get("started", false)):
		_game_start()
	else:
		game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), int(game_state.get("turn", 1)) + 24)
		game_state["action_points"] = maxi(int(game_state.get("action_points", 0)), FitnessGameRules.DEFAULT_ACTION_POINTS)
		game_state["energy"] = _game_player_energy()
	_refresh_game_ui()
	_refresh_population_tree_ui()
	return bool(game_state.get("started", false)) and game_auto_demo_running


func _game_run_current_auto_demo_loop() -> void:
	_game_log_event("Auto demo continues from current state without resetting pedigree.")
	var extra_turn := 1
	while game_auto_demo_running and bool(game_state.get("started", false)) and not bool(game_state.get("ended", false)):
		_game_demo_keep_running_body_alive()
		game_state["game_over"] = false
		game_state["max_turns"] = maxi(int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)), int(game_state.get("turn", 1)) + 24)
		if not (await _game_demo_step("Continued demo round %d: protagonist auto-acts, then others one by one." % extra_turn)):
			break
		await _game_run_auto_player_action()
		await _game_demo_wait()
		await _game_advance_turn()
		await _game_demo_wait()
		extra_turn += 1
		if _game_headless() and extra_turn > 4:
			break
	if _game_headless():
		game_auto_demo_running = false
		_set_auto_demo_controls(false)
		_game_log_event("Auto demo test done: headless mode advanced few rounds only.")
	elif bool(game_state.get("ended", false)):
		_game_log_event("Auto demo stopped by End Game.")
	elif not game_auto_demo_running:
		_game_log_event("Auto demo stopped; current state preserved.")
	else:
		_game_log_event("Auto demo still running. Click End Game to stop.")
	if not game_auto_demo_running or bool(game_state.get("ended", false)):
		_game_auto_reset_pause_state()
		_set_auto_demo_controls(false)
	_game_log_event("Auto demo loop exited.")
	_refresh_population_tree_ui()
	_save_population_state_to_disk_for_auto_turn(true)


func _game_demo_step(message: String) -> bool:
	if not game_auto_demo_running:
		return false
	if not (await _game_auto_wait_if_paused()):
		return false
	_game_log_event("[Auto Demo] " + message)
	_refresh_game_ui()
	await _game_demo_wait()
	return game_auto_demo_running


func _game_demo_wait() -> void:
	if not (await _game_auto_wait_if_paused()):
		return
	var delay := _game_scaled_delay(game_auto_demo_delay)
	await _game_auto_wait_seconds(delay)


func _game_demo_ensure_player_budget(required_actions: int, required_resource: float) -> void:
	game_state["action_points"] = maxi(int(game_state.get("action_points", 0)), required_actions)
	if individual_defs.has(population_protagonist_id):
		var body := individual_defs[population_protagonist_id] as Dictionary
		body["energy"] = maxf(float(body.get("energy", 0.0)), required_resource)
		individual_defs[population_protagonist_id] = body
	game_state["energy"] = _game_player_energy()


func _game_demo_keep_running_body_alive() -> void:
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return
	var body := individual_defs[population_protagonist_id] as Dictionary
	if not bool(body.get("alive", true)):
		return
	body["health"] = maxf(float(body.get("health", 1.0)), 0.72)
	body["fertility"] = maxf(float(body.get("fertility", 1.0)), 0.5)
	body["energy"] = maxf(float(body.get("energy", 0.0)), 40.0)
	individual_defs[population_protagonist_id] = body
	game_state["energy"] = _game_player_energy()


func _game_run_auto_player_action() -> void:
	if not (await _game_auto_wait_if_paused()):
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return
	if not bool(game_state.get("started", false)) or bool(game_state.get("ended", false)):
		return
	if not bool((individual_defs[population_protagonist_id] as Dictionary).get("alive", true)):
		return
	var matrix := _game_decision_relationship_matrix()
	var relationship_getter := _game_decision_relationship_getter()
	var allocation := _game_sync_allocations()
	var choice := NpcFitnessDecision.choose_action(
		population_protagonist_id,
		individual_defs,
		matrix,
		relationship_getter,
		allocation.z,
		allocation.y,
		int(game_state.get("turn", 1)),
		_game_fitness_origin_id()
	)
	choice = _game_choose_research_aware_action(population_protagonist_id, choice, matrix, relationship_getter, allocation.z, allocation.y, _game_fitness_origin_id())
	choice = _game_apply_ecological_context_to_choice(population_protagonist_id, choice, matrix)
	choice = _game_choose_unlocked_action(choice)
	var copy_choice := ConsciousnessInheritanceRules.best_copy_for_actor(
		population_protagonist_id,
		individual_defs,
		matrix,
		relationship_getter
	)
	var copy_bonus := _game_ecological_action_bonus(population_protagonist_id, {"type": "copy_consciousness", "target_id": str(copy_choice.get("recipient_id", ""))}, matrix)
	if _game_action_type_unlocked("copy_consciousness") and bool(copy_choice.get("allowed", false)) and float(copy_choice.get("score", -999.0)) + copy_bonus > float(choice.get("score", -999.0)):
		choice = {
			"type": "copy_consciousness",
			"target_id": str(copy_choice.get("recipient_id", "")),
			"score": float(copy_choice.get("score", 0.0)) + copy_bonus,
			"energy_cost": _game_copy_energy_cost(),
			"copy_evaluation": copy_choice,
			"reason": "Consciousness copy payoff beats other actions this round and recipient gene share is protected",
		}
	var action_type := str(choice.get("type", "rest"))
	var target_id := str(choice.get("target_id", ""))
	var action_cost := _game_auto_player_action_cost(action_type)
	var energy_cost := _game_auto_player_energy_cost(action_type)
	if action_type != "rest" and not _game_action_available(action_cost, energy_cost):
		choice = {
			"type": "rest",
			"score": 0.0,
			"reason": "Best action lacks AP or body resources for now; resting",
		}
		action_type = "rest"
		target_id = ""
	await _game_present_npc_choice(population_protagonist_id, target_id, choice)
	if not (await _game_auto_wait_if_paused()):
		return
	match action_type:
		"self_care":
			population_selected_id = population_protagonist_id
			_game_help_selected_member()
			_game_log_event("Protagonist auto: self-preservation.")
		"help":
			if not target_id.is_empty() and individual_defs.has(target_id):
				population_selected_id = target_id
				_game_help_selected_member()
				_game_log_event("Protagonist auto: care for %s." % _game_member_name(target_id))
		"reproduce":
			if not target_id.is_empty() and individual_defs.has(target_id):
				population_selected_id = population_protagonist_id
				_refresh_game_mate_options()
				if _game_demo_select_mate(target_id):
					_game_attempt_reproduction()
					_game_log_event("Protagonist auto: try reproduction with %s." % _game_member_name(target_id))
		"recruit_outsider":
			_game_recruit_outsider()
			_game_log_event("Protagonist auto: accept outsider.")
		"transfer":
			if not target_id.is_empty() and individual_defs.has(target_id):
				population_selected_id = target_id
				_game_attempt_consciousness_transfer(target_id)
				_game_log_event("Protagonist auto: try consciousness transfer to %s." % _game_member_name(target_id))
		"copy_consciousness":
			if not target_id.is_empty() and individual_defs.has(target_id):
				if not _game_is_blocked_single_protagonist_recipient(target_id):
					_game_attempt_consciousness_copy(population_protagonist_id, target_id, true)
					_game_log_event("Protagonist auto: try consciousness copy to %s." % _game_member_name(target_id))
		_:
			_game_log_event("Protagonist auto: rest, waiting for better opportunity.")
	_refresh_game_ui()
	_refresh_population_tree_ui()


func _game_auto_player_action_cost(action_type: String) -> int:
	match action_type:
		"self_care", "help":
			return 1
		"reproduce", "recruit_outsider":
			return 2
		"transfer":
			return ConsciousnessTransferRules.ACTION_COST
		"copy_consciousness":
			return ConsciousnessInheritanceRules.ACTION_COST
		_:
			return 0


func _game_auto_player_energy_cost(action_type: String) -> float:
	match action_type:
		"self_care", "help":
			return _game_help_energy_cost()
		"reproduce":
			return _game_reproduction_energy_cost()
		"recruit_outsider":
			return _game_recruit_outsider_energy_cost(int(game_state.get("turn", 1)))
		"transfer":
			return _game_transfer_energy_cost()
		"copy_consciousness":
			return _game_copy_energy_cost()
		_:
			return 0.0


func _game_choose_research_aware_action(
	actor_id: String,
	choice: Dictionary,
	matrix: Dictionary,
	relationship_getter: Callable,
	reproduction_allocation: float,
	survival_allocation: float,
	fitness_origin_id: String
) -> Dictionary:
	if actor_id.is_empty() or not individual_defs.has(actor_id):
		return choice
	var alternatives: Array[Dictionary] = []
	for item in choice.get("alternatives", []) as Array:
		alternatives.append(_game_score_research_aware_alternative(
			actor_id,
			item as Dictionary,
			matrix,
			relationship_getter,
			reproduction_allocation,
			survival_allocation,
			fitness_origin_id
		))
	_game_append_research_unlocked_alternatives(
		actor_id,
		alternatives,
		matrix,
		relationship_getter,
		reproduction_allocation,
		survival_allocation,
		fitness_origin_id
	)
	if alternatives.is_empty():
		return choice
	alternatives.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
	)
	var result := alternatives[0].duplicate(true)
	result["alternatives"] = alternatives
	return result


func _game_score_research_aware_alternative(
	actor_id: String,
	alternative: Dictionary,
	matrix: Dictionary,
	relationship_getter: Callable,
	reproduction_allocation: float,
	survival_allocation: float,
	fitness_origin_id: String
) -> Dictionary:
	var result := alternative.duplicate(true)
	var actor := individual_defs[actor_id] as Dictionary
	var action_type := str(result.get("type", "rest"))
	var score := float(result.get("score", 0.0))
	var genetic_id := fitness_origin_id if not fitness_origin_id.is_empty() and individual_defs.has(fitness_origin_id) else actor_id
	match action_type:
		"self_care":
			var old_gain := 0.18
			var new_gain := _game_self_treatment_health_gain()
			var missing_health := clampf(1.0 - float(actor.get("health", 1.0)), 0.0, 1.0)
			var death_risk := 1.0 - pow(
				1.0 - _game_yearly_death_probability(actor, _game_member_own_inbreeding(actor_id), survival_allocation),
				FitnessGameRules.YEARS_PER_TURN
			)
			score += maxf(0.0, minf(new_gain, missing_health) - minf(old_gain, missing_health)) * (0.9 + death_risk * 3.0)
			score += maxf(0.0, NpcFitnessDecision.HELP_ENERGY_COST - _game_help_energy_cost()) * 0.018
		"help":
			var target_id := str(result.get("target_id", ""))
			if individual_defs.has(target_id):
				var target := individual_defs[target_id] as Dictionary
				var relationship := maxf(0.0, float(relationship_getter.call(matrix, genetic_id, target_id)))
				var old_gain := 0.18
				var new_gain := _game_help_treatment_health_gain()
				var missing_health := clampf(1.0 - float(target.get("health", 1.0)), 0.0, 1.0)
				score += relationship * maxf(0.0, minf(new_gain, missing_health) - minf(old_gain, missing_health)) * 1.8
				score += maxf(0.0, NpcFitnessDecision.HELP_ENERGY_COST - _game_help_energy_cost()) * 0.014
		"reproduce":
			var mate_id := str(result.get("target_id", ""))
			if individual_defs.has(mate_id):
				var mate := individual_defs[mate_id] as Dictionary
				var child_inbreeding := _game_decision_relationship_get(matrix, actor_id, mate_id) * 0.5
				var old_probability := FitnessGameRules.reproduction_probability(actor, mate, child_inbreeding, reproduction_allocation)
				var new_probability := _game_reproduction_probability(actor, mate, child_inbreeding, reproduction_allocation)
				var child_relationship := 0.5 * (
					maxf(0.0, float(relationship_getter.call(matrix, genetic_id, actor_id)))
					+ maxf(0.0, float(relationship_getter.call(matrix, genetic_id, mate_id)))
				)
				var quality_gain := _game_expected_child_quality_gain_from_research(child_inbreeding)
				score += (new_probability - old_probability) * maxf(0.25, child_relationship) * 2.6
				score += quality_gain * maxf(0.25, child_relationship) * 1.4
				score += maxf(0.0, NpcFitnessDecision.REPRODUCTION_ENERGY_COST - _game_reproduction_energy_cost()) * 0.020
				result["probability"] = new_probability
				result["child_inbreeding"] = child_inbreeding
		"recruit_outsider":
			score += maxf(0.0, NpcFitnessDecision.OUTSIDER_ENERGY_COST - _game_recruit_outsider_energy_cost()) * 0.018
			if _research_has_technology("tech_environmental_adaptation"):
				score += 0.14
		"transfer":
			score += maxf(0.0, NpcFitnessDecision.TRANSFER_ENERGY_COST - _game_transfer_energy_cost()) * 0.014
		"copy_consciousness":
			score += maxf(0.0, ConsciousnessInheritanceRules.ENERGY_COST - _game_copy_energy_cost()) * 0.014
		_:
			pass
	result["score"] = score
	return result


func _game_append_research_unlocked_alternatives(
	actor_id: String,
	alternatives: Array[Dictionary],
	matrix: Dictionary,
	relationship_getter: Callable,
	reproduction_allocation: float,
	survival_allocation: float,
	fitness_origin_id: String
) -> void:
	var actor := individual_defs[actor_id] as Dictionary
	var energy := float(actor.get("energy", 0.0))
	var genetic_id := fitness_origin_id if not fitness_origin_id.is_empty() and individual_defs.has(fitness_origin_id) else actor_id
	if energy >= _game_help_energy_cost() and float(actor.get("health", 1.0)) < 0.98:
		_add_or_replace_research_alternative(alternatives, {
			"type": "self_care",
			"score": 0.03 + (1.0 - float(actor.get("health", 1.0))) * 0.42 + maxf(0.0, NpcFitnessDecision.HELP_ENERGY_COST - _game_help_energy_cost()) * 0.018,
			"energy_cost": _game_help_energy_cost(),
			"reason": "Tech lowers treatment cost or raises treatment payoff",
		})
	for target_key in individual_defs.keys():
		var target_id := str(target_key)
		if target_id == actor_id:
			continue
		var target := individual_defs[target_id] as Dictionary
		if not bool(target.get("alive", true)) or float(target.get("health", 1.0)) >= 0.92:
			continue
		var relationship := maxf(0.0, float(relationship_getter.call(matrix, genetic_id, target_id)))
		if relationship <= 0.0001 or energy < _game_help_energy_cost():
			continue
		_add_or_replace_research_alternative(alternatives, {
			"type": "help",
			"target_id": target_id,
			"score": relationship * (1.0 - float(target.get("health", 1.0))) * 0.75 + maxf(0.0, NpcFitnessDecision.HELP_ENERGY_COST - _game_help_energy_cost()) * 0.012,
			"energy_cost": _game_help_energy_cost(),
			"reason": "Tech makes kin care cheaper or more effective",
		})
	if energy >= _game_reproduction_energy_cost() and _game_reproductive_age_with_research(actor):
		for mate_key in individual_defs.keys():
			var mate_id := str(mate_key)
			if mate_id == actor_id:
				continue
			var mate := individual_defs[mate_id] as Dictionary
			if not _game_reproductive_age_with_research(mate):
				continue
			var actor_sex := str(actor.get("sex", "U"))
			var mate_sex := str(mate.get("sex", "U"))
			if actor_sex != "U" and mate_sex != "U" and actor_sex == mate_sex:
				continue
			if float(mate.get("energy", 0.0)) < _game_reproduction_energy_cost():
				continue
			var child_inbreeding := _game_decision_relationship_get(matrix, actor_id, mate_id) * 0.5
			var probability := _game_reproduction_probability(actor, mate, child_inbreeding, reproduction_allocation)
			var child_relationship := 0.5 * (
				maxf(0.0, float(relationship_getter.call(matrix, genetic_id, actor_id)))
				+ maxf(0.0, float(relationship_getter.call(matrix, genetic_id, mate_id)))
			)
			var score := probability * maxf(0.25, child_relationship) * (2.0 + _game_expected_child_quality_gain_from_research(child_inbreeding))
			score += maxf(0.0, NpcFitnessDecision.REPRODUCTION_ENERGY_COST - _game_reproduction_energy_cost()) * 0.020
			score -= child_inbreeding * 0.35
			_add_or_replace_research_alternative(alternatives, {
				"type": "reproduce",
				"target_id": mate_id,
				"score": score,
				"energy_cost": _game_reproduction_energy_cost(),
				"probability": probability,
				"child_inbreeding": child_inbreeding,
				"reason": "Tech improves current pairing success, cost, or offspring quality",
			})
	if energy >= _game_recruit_outsider_energy_cost():
		var mate_scarcity := clampf(1.0 - float(_game_low_inbreeding_reproductive_mate_count(actor_id, matrix)) / 3.0, 0.0, 1.0)
		var inbreeding_load := clampf(_game_average_inbreeding() / FitnessGameRules.CRISIS_LIMIT, 0.0, 1.0)
		_add_or_replace_research_alternative(alternatives, {
			"type": "recruit_outsider",
			"score": mate_scarcity * 0.34 + inbreeding_load * 0.28 + maxf(0.0, NpcFitnessDecision.OUTSIDER_ENERGY_COST - _game_recruit_outsider_energy_cost()) * 0.018,
			"energy_cost": _game_recruit_outsider_energy_cost(),
			"reason": "Tech lowers outsider acceptance cost, easing mate and inbreeding pressure",
		})


func _add_or_replace_research_alternative(alternatives: Array[Dictionary], candidate: Dictionary) -> void:
	var candidate_type := str(candidate.get("type", ""))
	var candidate_target := str(candidate.get("target_id", ""))
	for i in range(alternatives.size()):
		var existing := alternatives[i]
		if str(existing.get("type", "")) == candidate_type and str(existing.get("target_id", "")) == candidate_target:
			if float(candidate.get("score", -999.0)) > float(existing.get("score", -999.0)):
				alternatives[i] = candidate
			return
	alternatives.append(candidate)


func _game_expected_child_quality_gain_from_research(child_inbreeding: float) -> float:
	var gain := 0.0
	if _research_has_technology("tech_developmental_shaping"):
		gain += 0.35
	if _research_has_technology("tech_embryo_craft"):
		gain += 0.35
	if _research_has_technology("tech_gamete_engineering"):
		gain += child_inbreeding * 1.60
	if _research_has_technology("tech_genetic_direction_control"):
		gain += 0.25 + child_inbreeding * 1.20
	return gain


func _game_apply_ecological_context_to_choice(actor_id: String, choice: Dictionary, matrix: Dictionary) -> Dictionary:
	var alternatives := choice.get("alternatives", []) as Array
	var best := choice.duplicate(true)
	var best_score := float(best.get("score", -999.0))
	for item in alternatives:
		var alt := item as Dictionary
		if not _game_ecological_action_feasible(actor_id, alt):
			continue
		var adjusted := float(alt.get("score", -999.0)) + _game_ecological_action_bonus(actor_id, alt, matrix)
		if adjusted > best_score:
			best = alt.duplicate(true)
			best["score"] = adjusted
			best["reason"] = str(best.get("reason", "")) + "; ecological situation raises this action's priority"
			best_score = adjusted
	return best


func _game_ecological_action_bonus(actor_id: String, choice: Dictionary, matrix: Dictionary) -> float:
	if actor_id.is_empty() or not individual_defs.has(actor_id):
		return 0.0
	var actor := individual_defs[actor_id] as Dictionary
	if not bool(actor.get("alive", true)):
		return 0.0
	var action_type := str(choice.get("type", "rest"))
	var age := float(actor.get("age", 0))
	var energy := float(actor.get("energy", 0.0))
	var own_inbreeding := _game_member_own_inbreeding(actor_id)
	var five_year_risk := 1.0 - pow(
		1.0 - _game_yearly_death_probability(actor, own_inbreeding, float(game_state.get("survival_allocation", 35.0))),
		FitnessGameRules.YEARS_PER_TURN
	)
	var mortality_pressure := clampf(five_year_risk / 0.12, 0.0, 1.0)
	var resource_surplus := clampf((energy - 45.0) / 55.0, 0.0, 1.0)
	var reproductive_clock := 0.0
	if _game_reproductive_age_with_research(actor):
		reproductive_clock = clampf((age - 24.0) / 20.0, 0.0, 1.0)
	var low_inbreeding_mates := _game_low_inbreeding_reproductive_mate_count(actor_id, matrix)
	var mate_scarcity := clampf(1.0 - float(low_inbreeding_mates) / 3.0, 0.0, 1.0)
	var population_inbreeding_load := clampf(_game_average_inbreeding() / FitnessGameRules.CRISIS_LIMIT, 0.0, 1.0)
	match action_type:
		"self_care":
			return 0.18 * mortality_pressure + 0.10 * clampf(1.0 - float(actor.get("health", 1.0)), 0.0, 1.0)
		"help":
			var target_id := str(choice.get("target_id", ""))
			if target_id.is_empty() or not individual_defs.has(target_id):
				return 0.0
			var target := individual_defs[target_id] as Dictionary
			var target_risk := 1.0 - pow(
				1.0 - _game_yearly_death_probability(target, _game_member_own_inbreeding(target_id), float(game_state.get("survival_allocation", 35.0))),
				FitnessGameRules.YEARS_PER_TURN
			)
			return 0.12 * clampf(target_risk / 0.12, 0.0, 1.0)
		"reproduce":
			var mate_id := str(choice.get("target_id", ""))
			var child_inbreeding := float(choice.get("child_inbreeding", 0.0))
			if mate_id.is_empty() or not individual_defs.has(mate_id):
				return 0.0
			var genetic_safety := clampf(1.0 - child_inbreeding / 0.18, 0.0, 1.0)
			return 0.18 * reproductive_clock + 0.12 * resource_surplus + 0.12 * genetic_safety - 0.18 * population_inbreeding_load * (1.0 - genetic_safety)
		"recruit_outsider":
			return 0.22 * mate_scarcity + 0.20 * population_inbreeding_load + 0.08 * resource_surplus
		"transfer":
			return 0.16 * mortality_pressure + 0.12 * clampf((age - 38.0) / 30.0, 0.0, 1.0)
		"copy_consciousness":
			return 0.12 * resource_surplus + 0.10 * mortality_pressure
		_:
			return 0.0


func _game_low_inbreeding_reproductive_mate_count(actor_id: String, matrix: Dictionary) -> int:
	if actor_id.is_empty() or not individual_defs.has(actor_id):
		return 0
	var actor := individual_defs[actor_id] as Dictionary
	var actor_sex := str(actor.get("sex", "U"))
	var count := 0
	for key in individual_defs.keys():
		var mate_id := str(key)
		if mate_id == actor_id:
			continue
		var mate := individual_defs[mate_id] as Dictionary
		if not _game_reproductive_age_with_research(mate):
			continue
		var mate_sex := str(mate.get("sex", "U"))
		if actor_sex != "U" and mate_sex != "U" and actor_sex == mate_sex:
			continue
		if _game_decision_relationship_get(matrix, actor_id, mate_id) * 0.5 < 0.10:
			count += 1
	return count


func _game_ecological_action_feasible(actor_id: String, choice: Dictionary) -> bool:
	if actor_id.is_empty() or not individual_defs.has(actor_id):
		return false
	var actor := individual_defs[actor_id] as Dictionary
	if not bool(actor.get("alive", true)):
		return false
	var action_type := str(choice.get("type", "rest"))
	var target_id := str(choice.get("target_id", ""))
	match action_type:
		"reproduce":
			return (
				_game_reproductive_age_with_research(actor)
				and float(actor.get("energy", 0.0)) >= _game_reproduction_energy_cost()
				and not target_id.is_empty()
				and individual_defs.has(target_id)
				and _game_reproductive_age_with_research(individual_defs[target_id] as Dictionary)
			)
		"recruit_outsider":
			return float(actor.get("energy", 0.0)) >= _game_recruit_outsider_energy_cost()
		"transfer":
			return float(actor.get("energy", 0.0)) >= _game_transfer_energy_cost() and not target_id.is_empty() and individual_defs.has(target_id)
		"copy_consciousness":
			return float(actor.get("energy", 0.0)) >= _game_copy_energy_cost() and not target_id.is_empty() and individual_defs.has(target_id)
		_:
			return false


func _game_demo_find_new_id(previous_ids: Array) -> String:
	for key in individual_defs.keys():
		if not previous_ids.has(key):
			return str(key)
	return ""


func _game_demo_find_outsider() -> String:
	for key in individual_defs.keys():
		var iid := str(key)
		if bool((individual_defs[iid] as Dictionary).get("is_outsider", false)):
			return iid
	return ""


func _game_demo_select_mate(target_id: String) -> bool:
	if game_mate_opt == null:
		return false
	for index in range(game_mate_opt.get_item_count()):
		if str(game_mate_opt.get_item_metadata(index)) == target_id:
			game_mate_opt.select(index)
			_refresh_game_reproduction_preview()
			return true
	return false


func _game_demo_transfer_target() -> String:
	var origin_id := _game_fitness_origin_id()
	var matrix := _game_decision_relationship_matrix()
	var best_id := ""
	var best_identity := -1.0
	for key in individual_defs.keys():
		var iid := str(key)
		if iid == population_protagonist_id:
			continue
		var info := individual_defs[iid] as Dictionary
		if not bool(info.get("alive", true)):
			continue
		var direct := _relationship_matrix_get(matrix, origin_id, iid)
		if direct <= 0.0001:
			continue
		var evaluation := ConsciousnessTransferRules.evaluate(
			origin_id,
			population_protagonist_id,
			iid,
			individual_defs,
			matrix,
			Callable(self, "_relationship_matrix_get"),
			_calculate_population_fitness(origin_id),
			99,
			999.0
		)
		if bool(evaluation.get("allowed", false)) and float(evaluation.get("identity", 0.0)) > best_identity:
			best_identity = float(evaluation.get("identity", 0.0))
			best_id = iid
	return best_id


func _game_demo_create_transfer_target() -> String:
	var origin_id := _game_fitness_origin_id()
	if origin_id.is_empty() or not individual_defs.has(origin_id):
		return ""
	var origin := individual_defs[origin_id] as Dictionary
	var iid := _next_individual_id()
	var generation := int(origin.get("generation", 1)) + 1
	var order := 1
	for item in individual_defs.values():
		var other := item as Dictionary
		if int(other.get("generation", 1)) == generation:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var child := {
		"id": iid,
		"name": "Demo recipient",
		"sex": "F" if str(origin.get("sex", "M")) == "M" else "M",
		"generation": generation,
		"order": order,
		"father": origin_id if str(origin.get("sex", "U")) == "M" else "",
		"mother": origin_id if str(origin.get("sex", "U")) == "F" else "",
		"x": float(origin.get("x", 600.0)) + 360.0,
		"y": _population_generation_row_y(generation),
		"age": 20,
		"health": 1.0,
		"alive": true,
		"fertility": 1.0,
		"energy": 70.0,
		"born_turn": int(game_state.get("turn", 1)),
		"own_inbreeding": 0.0,
	}
	individual_defs[iid] = FitnessGameRules.ensure_member_state(child)
	_auto_arrange_population_tree()
	return iid


func _game_demo_attempt_consciousness_copy() -> void:
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return
	_game_demo_ensure_player_budget(ConsciousnessInheritanceRules.ACTION_COST, _game_copy_energy_cost())
	var matrix := _game_decision_relationship_matrix()
	var best := ConsciousnessInheritanceRules.best_copy_for_actor(
		population_protagonist_id,
		individual_defs,
		matrix,
		_game_decision_relationship_getter()
	)
	var target_id := str(best.get("recipient_id", ""))
	if target_id.is_empty() or not bool(best.get("allowed", false)):
		target_id = _game_demo_create_copy_target()
	population_consciousness_donor_id = population_protagonist_id
	population_selected_id = target_id
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_game_demo_ensure_player_budget(ConsciousnessInheritanceRules.ACTION_COST, _game_copy_energy_cost())
	if not _game_attempt_consciousness_copy(population_protagonist_id, target_id, true):
		_game_log_event("Auto demo: copy candidate still refused; protagonist/NPC will keep trying by fitness algorithm.")


func _game_demo_create_copy_target() -> String:
	var origin_id := _game_fitness_origin_id()
	if origin_id.is_empty() or not individual_defs.has(origin_id):
		return ""
	var origin := individual_defs[origin_id] as Dictionary
	var generation := int(origin.get("generation", 1)) + 1
	var order := 1
	for item in individual_defs.values():
		var other := item as Dictionary
		if int(other.get("generation", 1)) == generation:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var iid := _next_individual_id()
	var child := {
		"id": iid,
		"name": "Copy candidate",
		"sex": "F" if str(origin.get("sex", "M")) == "M" else "M",
		"generation": generation,
		"order": order,
		"father": origin_id if str(origin.get("sex", "U")) == "M" else "",
		"mother": origin_id if str(origin.get("sex", "U")) == "F" else "",
		"x": float(origin.get("x", 600.0)) + 520.0,
		"y": _population_generation_row_y(generation),
		"age": 20,
		"health": 1.0,
		"alive": true,
		"fertility": 1.0,
		"energy": 88.0,
		"born_turn": int(game_state.get("turn", 1)),
		"own_inbreeding": 0.0,
		"population_origin": "initial",
	}
	individual_defs[iid] = FitnessGameRules.ensure_member_state(child)
	game_member_inbreeding_dirty = true
	_auto_arrange_population_tree()
	return iid


func _game_log_event(message: String) -> void:
	if game_state.is_empty():
		game_state = FitnessGameRules.default_state()
	var entries := game_state.get("log", []) as Array
	entries.append("Turn %d: %s" % [int(game_state.get("turn", 1)), message])
	while entries.size() > 80:
		entries.remove_at(0)
	game_state["log"] = entries


func _game_sync_allocations() -> Vector3:
	if game_state.is_empty():
		game_state = FitnessGameRules.default_state()
	var intelligence := float(game_state.get("intelligence_allocation", 25.0))
	var survival := float(game_state.get("survival_allocation", 35.0))
	var reproduction := float(game_state.get("reproduction_allocation", 40.0))
	if game_intelligence_spin != null:
		intelligence = game_intelligence_spin.value
	if game_survival_spin != null:
		survival = game_survival_spin.value
	if game_reproduction_spin != null:
		reproduction = game_reproduction_spin.value
	var normalized := FitnessGameRules.normalize_allocations(intelligence, survival, reproduction)
	game_state["intelligence_allocation"] = normalized.x
	game_state["survival_allocation"] = normalized.y
	game_state["reproduction_allocation"] = normalized.z
	if game_intelligence_spin != null:
		game_intelligence_spin.set_value_no_signal(normalized.x)
	if game_survival_spin != null:
		game_survival_spin.set_value_no_signal(normalized.y)
	if game_reproduction_spin != null:
		game_reproduction_spin.set_value_no_signal(normalized.z)
	return normalized


func _game_alive_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in individual_defs.keys():
		var iid := str(key)
		if bool((individual_defs[iid] as Dictionary).get("alive", true)):
			ids.append(iid)
	return ids


func _game_protagonist_descendant_depths() -> Dictionary:
	var depths: Dictionary = {}
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return depths
	var queue: Array[Dictionary] = [{"id": population_protagonist_id, "depth": 0}]
	while not queue.is_empty():
		var current := queue.pop_front() as Dictionary
		var current_id := str(current.get("id", ""))
		var current_depth := int(current.get("depth", 0))
		for item in individual_defs.values():
			var child := item as Dictionary
			var child_id := str(child.get("id", ""))
			if child_id.is_empty() or child_id == population_protagonist_id:
				continue
			if str(child.get("father", "")) != current_id and str(child.get("mother", "")) != current_id:
				continue
			var child_depth := current_depth + 1
			if depths.has(child_id) and int(depths[child_id]) <= child_depth:
				continue
			depths[child_id] = child_depth
			queue.append({"id": child_id, "depth": child_depth})
	return depths


func _game_average_inbreeding() -> float:
	var ids := _game_alive_ids()
	if ids.is_empty():
		return 0.0
	if game_member_inbreeding_dirty:
		_game_refresh_member_own_inbreeding()
	var total := 0.0
	for iid in ids:
		total += _game_member_own_inbreeding(iid)
	return total / float(ids.size())


func _game_member_own_inbreeding(individual_id: String) -> float:
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return 0.0
	return clampf(float((individual_defs[individual_id] as Dictionary).get("own_inbreeding", 0.0)), 0.0, 1.0)


func _game_refresh_member_own_inbreeding() -> void:
	if not game_member_inbreeding_dirty:
		return
	var matrix := _game_decision_relationship_matrix()
	for key in individual_defs.keys():
		var iid := str(key)
		var info := FitnessGameRules.ensure_member_state(individual_defs[iid] as Dictionary)
		if bool(info.get("is_outsider", false)) or str(info.get("population_origin", "initial")) == "introduced":
			info["own_inbreeding"] = 0.0
		else:
			var father_id := str(info.get("father", ""))
			var mother_id := str(info.get("mother", ""))
			if father_id.is_empty() or mother_id.is_empty() or not individual_defs.has(father_id) or not individual_defs.has(mother_id):
				info["own_inbreeding"] = clampf(population_average_inbreeding, 0.0, 1.0)
			else:
				info["own_inbreeding"] = clampf(_game_decision_relationship_get(matrix, father_id, mother_id) * 0.5, 0.0, 1.0)
		individual_defs[iid] = info
	game_member_inbreeding_dirty = false


func _game_selected_mate_id() -> String:
	if not game_forced_reproduction_mate_id.is_empty() and individual_defs.has(game_forced_reproduction_mate_id):
		return game_forced_reproduction_mate_id
	if game_mate_opt == null or game_mate_opt.get_selected() < 0:
		return ""
	return str(game_mate_opt.get_item_metadata(game_mate_opt.get_selected()))


func _game_reproduction_actor_id() -> String:
	if not game_forced_reproduction_actor_id.is_empty() and individual_defs.has(game_forced_reproduction_actor_id):
		var forced_actor := individual_defs[game_forced_reproduction_actor_id] as Dictionary
		if _game_reproductive_age_with_research(forced_actor) and (
			game_acceptance_cheat_enabled or _game_player_controls_body(game_forced_reproduction_actor_id)
		):
			return game_forced_reproduction_actor_id
	# Main play: only player-controlled bodies can initiate; no god-clicking NPC reproduction.
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		var protagonist := individual_defs[population_protagonist_id] as Dictionary
		if _game_reproductive_age_with_research(protagonist):
			return population_protagonist_id
	if game_consciousness_enabled:
		for key in individual_defs.keys():
			var iid := str(key)
			if not _game_player_controls_body(iid):
				continue
			var body := individual_defs[iid] as Dictionary
			if _game_reproductive_age_with_research(body):
				return iid
	return ""


func _refresh_game_mate_options() -> void:
	if game_mate_opt == null:
		return
	if int(game_state.get("unlocked_stage", 0)) < 1:
		return
	var previous := _game_selected_mate_id()
	game_mate_opt.clear()
	var actor_id := _game_reproduction_actor_id()
	if actor_id.is_empty():
		game_mate_opt.add_item("Select a living adult")
		game_mate_opt.set_item_metadata(0, "")
		return
	var actor_sex := str((individual_defs[actor_id] as Dictionary).get("sex", "U"))
	var index_to_select := 0
	for key in individual_defs.keys():
		var iid := str(key)
		if iid == actor_id:
			continue
		var info := individual_defs[iid] as Dictionary
		if not _game_reproductive_age_with_research(info):
			continue
		var mate_sex := str(info.get("sex", "U"))
		if actor_sex != "U" and mate_sex != "U" and actor_sex == mate_sex:
			continue
		var name_text := str(info.get("name", iid))
		game_mate_opt.add_item("%s (%dy)" % [name_text, int(info.get("age", 0))])
		var item_index := game_mate_opt.get_item_count() - 1
		game_mate_opt.set_item_metadata(item_index, iid)
		if iid == previous:
			index_to_select = item_index
	if game_mate_opt.get_item_count() == 0:
		game_mate_opt.add_item("No fertile mates")
		game_mate_opt.set_item_metadata(0, "")
	game_mate_opt.select(index_to_select)


func _refresh_game_reproduction_preview() -> void:
	if game_reproduction_preview_lbl == null:
		return
	if int(game_state.get("unlocked_stage", 0)) < 1:
		return
	var mate_id := _game_selected_mate_id()
	var actor_id := _game_reproduction_actor_id()
	if actor_id.is_empty() or mate_id.is_empty():
		game_reproduction_preview_lbl.text = "Select living adult and fertile mate to show preview."
		return
	var matrix := _game_decision_relationship_matrix()
	var relationship := _game_decision_relationship_get(matrix, actor_id, mate_id)
	var child_inbreeding := relationship * 0.5
	var allocation := _game_sync_allocations()
	var probability := _game_reproduction_probability(
		individual_defs[actor_id] as Dictionary,
		individual_defs[mate_id] as Dictionary,
		child_inbreeding,
		allocation.z
	)
	var chance_level := "Very high" if probability >= 0.75 else ("High" if probability >= 0.55 else ("Moderate" if probability >= 0.35 else "Low"))
	var inbreeding_level := "Safe" if child_inbreeding < 0.03 else ("Mild" if child_inbreeding < 0.1 else ("High risk" if child_inbreeding < 0.2 else "Severe"))
	var expected_health := clampf(1.0 - child_inbreeding * 0.45, 0.45, 1.0)
	var health_level := "Strong" if expected_health >= 0.85 else ("Normal" if expected_health >= 0.7 else ("Weak" if expected_health >= 0.55 else "Fragile"))
	var expected_fitness_gain := 0.0
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		expected_fitness_gain = 0.5 * (
			_game_decision_relationship_get(matrix, population_protagonist_id, actor_id)
			+ _game_decision_relationship_get(matrix, population_protagonist_id, mate_id)
		)
	game_reproduction_preview_lbl.text = "Reproduction chance: %s (%s%%)\nOffspring inbreeding: %s (F=%s)\nExpected health: %s | Fitness gain: +%s" % [
		chance_level,
		FitnessGameRules.format_number(probability * 100.0),
		inbreeding_level,
		FitnessGameRules.format_number(child_inbreeding),
		health_level,
		FitnessGameRules.format_number(expected_fitness_gain),
	]


func _refresh_game_ui() -> void:
	if game_state.is_empty():
		game_state = FitnessGameRules.default_state()
	# normalize_state drops keys outside defaults; opening funds ledger must be preserved.
	var preserved_opening_funds = null
	if game_state.has("opening_desk_funds"):
		preserved_opening_funds = float(game_state.get("opening_desk_funds", FitnessGameRules.DEFAULT_ENERGY))
	var preserved_opening_chapter = null
	if game_state.has("opening_chapter"):
		preserved_opening_chapter = (game_state.get("opening_chapter", {}) as Dictionary).duplicate(true)
	var preserved_opening_seeded := bool(game_state.get("opening_funds_seeded", false))
	var preserved_last_recruited := str(game_state.get("last_recruited_id", ""))
	var preserved_desk_result := str(game_state.get("desk_result", ""))
	game_state = FitnessGameRules.normalize_state(game_state)
	if preserved_opening_funds != null:
		game_state["opening_desk_funds"] = preserved_opening_funds
	if preserved_opening_chapter != null:
		game_state["opening_chapter"] = preserved_opening_chapter
	if preserved_opening_seeded:
		game_state["opening_funds_seeded"] = true
	if not preserved_last_recruited.is_empty():
		game_state["last_recruited_id"] = preserved_last_recruited
	if not preserved_desk_result.is_empty():
		game_state["desk_result"] = preserved_desk_result
	var unlocked_stage := clampi(int(game_state.get("unlocked_stage", 0)), 0, FitnessGameRules.MAX_CAMPAIGN_STAGE)
	var average_inbreeding := _game_average_inbreeding() if unlocked_stage >= 5 else 0.0
	if game_turn_lbl != null:
		game_turn_lbl.text = "Turn: %d/%d (%d years per turn)" % [
			int(game_state["turn"]),
			int(game_state["max_turns"]),
			FitnessGameRules.YEARS_PER_TURN,
		]
	if game_action_points_lbl != null:
		if bool(game_state.get("started", false)):
			game_action_points_lbl.text = "Action points: %d (+%d per turn, carry max %d)" % [
				int(game_state["action_points"]),
				FitnessGameRules.DEFAULT_ACTION_POINTS,
				FitnessGameRules.MAX_CARRIED_ACTION_POINTS,
			]
		else:
			game_action_points_lbl.text = "Action points: unlimited in prep phase"
	game_state["energy"] = _game_player_energy()
	if game_energy_lbl != null:
		game_energy_lbl.text = "Funds: %s" % FitnessGameRules.format_number(_game_player_energy())
	if game_crisis_lbl != null:
		game_crisis_lbl.text = "Inbreeding crisis: %s%% | avg F=%s" % [
			FitnessGameRules.format_number(_game_crisis_probability(average_inbreeding) * 100.0),
			FitnessGameRules.format_number(average_inbreeding),
		]
	if game_selected_member_lbl != null:
		if not population_selected_id.is_empty() and individual_defs.has(population_selected_id):
			var selected := individual_defs[population_selected_id] as Dictionary
			game_selected_member_lbl.text = "Selected: %s | %dy | resources %s | health %s%% | fertility %s%% | %s" % [
				str(selected.get("name", population_selected_id)),
				int(selected.get("age", 0)),
				FitnessGameRules.format_number(float(selected.get("energy", 0.0))),
				FitnessGameRules.format_number(float(selected.get("health", 1.0)) * 100.0),
				FitnessGameRules.format_number(float(selected.get("fertility", 1.0)) * 100.0),
				"Alive" if bool(selected.get("alive", true)) else "Dead",
			]
		else:
			game_selected_member_lbl.text = "Selected: none"
	var fitness := _calculate_population_fitness(_game_fitness_origin_id()) if unlocked_stage >= 4 or bool(game_state.get("victory", false)) else 0.0
	var started := bool(game_state.get("started", false))
	var ended := bool(game_state.get("ended", false))
	if population_family_editor_panel != null:
		population_family_editor_panel.visible = not started
	if population_desc_lbl != null:
		population_desc_lbl.visible = not started
	if game_fitness_panel != null:
		game_fitness_panel.visible = true
	var objective_status := _game_objective_status(unlocked_stage)
	if game_objective_lbl != null:
		game_objective_lbl.text = str(objective_status.get("title", "Select protagonist to start game"))
	if game_objective_progress_lbl != null:
		game_objective_progress_lbl.text = CampaignSpine.progress_label(
			unlocked_stage,
			started,
			bool(game_state.get("victory", false))
		)
	if game_objective_panel != null:
		game_objective_panel.position = Vector2(34.0, 470.0)
		game_objective_panel.size = Vector2(390.0, 120.0)
	if game_result_lbl != null:
		if not started:
			game_result_lbl.text = "Prep: right-click individual, choose 'Set as Protagonist', then Start Game. New needs and abilities appear over time and population."
		elif ended:
			game_result_lbl.text = "Game ended. Click Restart to restore initial state."
		elif bool(game_state.get("victory", false)):
			game_result_lbl.text = "Final goal reached. Fitness %s scores this run." % FitnessGameRules.format_number(fitness)
		elif bool(game_state.get("game_over", false)):
			game_result_lbl.text = "Game over: current consciousness body is dead."
		else:
			game_result_lbl.text = str(objective_status.get("detail", ""))
	if game_crisis_lbl != null:
		game_crisis_lbl.visible = unlocked_stage >= 5
	if game_reproduce_btn != null:
		game_reproduce_btn.visible = unlocked_stage >= 2
	if game_mate_title != null:
		game_mate_title.visible = unlocked_stage >= 2
	if game_mate_opt != null:
		game_mate_opt.visible = unlocked_stage >= 2
	if game_reproduction_preview_lbl != null:
		game_reproduction_preview_lbl.visible = unlocked_stage >= 2
	if game_outsider_btn != null:
		game_outsider_btn.visible = unlocked_stage >= 6
	if game_consciousness_lbl != null:
		game_consciousness_lbl.visible = unlocked_stage >= 7 and game_consciousness_enabled
	if game_consciousness_title != null:
		game_consciousness_title.visible = unlocked_stage >= 7 and game_consciousness_enabled
	if game_transfer_btn != null:
		game_transfer_btn.visible = unlocked_stage >= 7 and game_consciousness_enabled
	if game_help_btn != null:
		game_help_btn.visible = started and not ended
	if game_next_turn_btn != null:
		# Opening desk: time advances via [Survival] countdown, no separate button.
		game_next_turn_btn.visible = started and not ended and player_desk_mode != "opening"
	if game_allocation_title != null:
		game_allocation_title.visible = unlocked_stage >= 1
	if game_intelligence_spin != null:
		game_intelligence_spin.visible = unlocked_stage >= 1
	if game_survival_spin != null:
		game_survival_spin.visible = unlocked_stage >= 1
	if game_reproduction_spin != null:
		game_reproduction_spin.visible = unlocked_stage >= 1
	if population_fitness_lbl != null:
		population_fitness_lbl.visible = unlocked_stage >= 4 or bool(game_state.get("victory", false))
		population_fitness_lbl.text = "Fitness: %s" % FitnessGameRules.format_number(fitness)
	if population_fitness_baseline_lbl != null:
		population_fitness_baseline_lbl.visible = unlocked_stage >= 4
		population_fitness_baseline_lbl.text = "Baseline: %s" % FitnessGameRules.format_number(population_protagonist_baseline_fitness)
	if population_fitness_delta_lbl != null:
		population_fitness_delta_lbl.visible = unlocked_stage >= 4
		population_fitness_delta_lbl.text = "Change: %s" % FitnessGameRules.format_number(fitness - population_protagonist_baseline_fitness)
	if population_protagonist_name_lbl != null:
		if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
			population_protagonist_name_lbl.text = "Protagonist：%s" % str((individual_defs[population_protagonist_id] as Dictionary).get("name", population_protagonist_id))
		else:
			population_protagonist_name_lbl.text = "Protagonist: none"
	_refresh_population_view_toggle_buttons()
	_refresh_game_consciousness_preview()
	if game_start_btn != null:
		game_start_btn.disabled = started or population_protagonist_id.is_empty()
	if game_end_btn != null:
		game_end_btn.disabled = not started or ended
	if game_restart_btn != null:
		game_restart_btn.disabled = false
	if population_age_spin != null:
		population_age_spin.editable = not started
	_refresh_game_mate_options()
	_refresh_game_reproduction_preview()
	_refresh_game_log()
	_refresh_population_view_toggle_buttons()
	_refresh_strategy_plane_view()


func _refresh_game_log() -> void:
	if game_log == null:
		return
	var entries := game_state.get("log", []) as Array
	var start := maxi(0, entries.size() - 28)
	var visible_entries := entries.slice(start, entries.size())
	game_log.text = "\n".join(PackedStringArray(visible_entries))
	game_log.scroll_to_line(maxi(0, visible_entries.size() - 1))


func _game_action_available(action_cost: int, energy_cost: float) -> bool:
	if game_turn_resolving:
		_game_log_event("Other individuals' turns playing; wait for resolution.")
		return false
	if not bool(game_state.get("started", false)):
		_game_log_event("Select protagonist and click Start Game first.")
		_refresh_game_ui()
		return false
	if bool(game_state.get("ended", false)):
		_game_log_event("Game already ended; restart.")
		_refresh_game_ui()
		return false
	if bool(game_state.get("game_over", false)) and not bool(game_state.get("victory", false)):
		_game_log_event("This run has ended.")
		return false
	if int(game_state.get("action_points", 0)) < action_cost:
		_game_log_event("Not enough action points.")
		_refresh_game_ui()
		return false
	if _game_player_energy() < energy_cost and not game_allow_negative_resource_spend_for_current_action:
		_game_log_event("Current body lacks resources.")
		_refresh_game_ui()
		return false
	if _game_player_energy() < energy_cost and game_allow_negative_resource_spend_for_current_action:
		_game_log_event("Acceptance cheat: allow execution with insufficient resources; resources may go negative.")
	return true


func _game_stage_action_available(required_stage: int, action_name: String) -> bool:
	var stage := int(game_state.get("unlocked_stage", 0))
	if stage >= required_stage:
		return true
	_game_log_event("%s not unlocked yet; finish current stage objective." % action_name)
	_refresh_game_ui()
	return false


func _game_action_type_unlocked(action_type: String) -> bool:
	var stage := int(game_state.get("unlocked_stage", 0))
	match action_type:
		"reproduce":
			return stage >= 2 or player_desk_mode == "opening"
		"recruit_outsider", "outsider":
			# Opening 'Recruit Mate' available at kin investment beat, not tied to stage 6.
			return stage >= 6 or player_desk_mode == "opening"
		"transfer", "copy_consciousness":
			if player_desk_mode == "opening":
				return game_consciousness_enabled or stage >= 7
			return stage >= 7 and game_consciousness_enabled
		"next_turn":
			return true
		_:
			return true


func _opening_prepare_beat_resources(beat_id: String) -> void:
	## Top up minimum resources/toggles at key beats to avoid blocking half-finished mainline.
	if beat_id.is_empty():
		return
	if beat_id == "mate_and_breed" or OpeningCampaignCurriculum.BEAT_ORDER.find(beat_id) >= OpeningCampaignCurriculum.BEAT_ORDER.find("mate_and_breed"):
		game_state["growth_actions"] = maxi(int(game_state.get("growth_actions", 0)), 2)
	if beat_id == "consciousness_net":
		game_consciousness_enabled = true
		game_state["unlocked_stage"] = maxi(int(game_state.get("unlocked_stage", 0)), 7)
		game_state["objective_stage"] = maxi(int(game_state.get("objective_stage", 0)), 7)
		_opening_funds_set(maxf(_opening_funds_get(), 24.0))
		game_state["action_points"] = maxi(int(game_state.get("action_points", 0)), 8)
		# Ensure consciousness slots work: pre-grant self-inscription root path.
		for tech_id in ResearchUnlockRegistry.prerequisite_closure(["tech_self_inscription"] as Array[String]):
			research_active_effect_ids[tech_id] = true
		_research_invalidate_effect_cache()
	elif beat_id == "fitness_research":
		_opening_funds_set(maxf(_opening_funds_get(), 16.0))
	elif beat_id == "new_blood":
		_opening_funds_set(maxf(_opening_funds_get(), 18.0))


func _game_help_energy_cost() -> float:
	return 6.0 if _research_has_technology("tech_tissue_repair") else 12.0


func _game_reproduction_energy_cost() -> float:
	var cost := 22.0
	if _research_has_technology("tech_embryo_craft"):
		cost *= 0.5
	if _research_has_technology("tech_external_gestation"):
		cost *= 0.5
	return cost


func _game_recruit_outsider_energy_cost(turn: int = -1) -> float:
	var cost := FitnessGameRules.outsider_energy_cost(int(game_state.get("turn", 1)) if turn < 0 else turn)
	if _research_has_technology("tech_environmental_adaptation"):
		cost *= 0.5
	return cost


func _game_copy_energy_cost() -> float:
	if player_desk_mode == "opening":
		return PlayerInteractionScreen.OPENING_COPY_COST
	var cost := ConsciousnessInheritanceRules.ENERGY_COST
	if _research_has_technology("tech_neural_interface"):
		cost *= 0.5
	if _research_has_technology("tech_consciousness_copy"):
		cost *= 0.5
	return cost


func _game_transfer_energy_cost() -> float:
	if player_desk_mode == "opening":
		return PlayerInteractionScreen.OPENING_TRANSFER_COST
	var cost := ConsciousnessTransferRules.ENERGY_COST
	if _research_has_technology("tech_neural_interface"):
		cost *= 0.5
	if _research_has_technology("tech_carrier_engineering"):
		cost *= 0.5
	if _research_has_technology("tech_consciousness_migration"):
		cost *= 0.5
	return cost


func _game_resource_gather_gain() -> float:
	var gain := 24.0
	if _research_has_technology("tech_metabolic_scheduling"):
		gain *= 2.0
	if _research_has_technology("tech_resource_internalization"):
		gain *= 2.0
	return gain


func _game_rest_resource_gain() -> float:
	return 16.0 if _research_has_technology("tech_metabolic_scheduling") else 8.0


func _game_resource_income_multiplier_for_research() -> float:
	var multiplier := 1.0
	if _research_has_technology("tech_metabolic_scheduling"):
		multiplier *= 2.0
	if _research_has_technology("tech_resource_internalization"):
		multiplier *= 2.0
	if _research_has_technology("tech_environmental_adaptation"):
		multiplier *= 2.0
	return multiplier


func _game_self_treatment_health_gain() -> float:
	var gain := 0.18
	if _research_has_technology("tech_tissue_repair"):
		gain *= 2.0
	if _research_has_technology("tech_body_part_engineering"):
		gain *= 2.0
	return gain


func _game_help_treatment_health_gain() -> float:
	var gain := 0.18
	if _research_has_technology("tech_tissue_repair"):
		gain *= 2.0
	if _research_has_technology("tech_body_part_engineering"):
		gain *= 2.0
	return gain


func _game_reproductive_age_with_research(info: Dictionary) -> bool:
	if not bool(info.get("alive", true)):
		return false
	var age := int(info.get("age", 0))
	if age < 16:
		return false
	if age <= 48:
		return true
	return _research_has_technology("tech_external_gestation") and age <= 62 and float(info.get("fertility", 1.0)) >= 0.25


func _game_reproduction_probability(parent_a: Dictionary, parent_b: Dictionary, child_inbreeding: float, reproduction_allocation: float) -> float:
	if not _game_reproductive_age_with_research(parent_a) or not _game_reproductive_age_with_research(parent_b):
		return 0.0
	var health := minf(float(parent_a.get("health", 1.0)), float(parent_b.get("health", 1.0)))
	var fertility := minf(float(parent_a.get("fertility", 1.0)), float(parent_b.get("fertility", 1.0)))
	var allocation_factor := 0.28 + FitnessGameRules.reproduction_bonus(reproduction_allocation)
	var inbreeding_pressure := 2.4
	if _research_has_technology("tech_gamete_engineering"):
		inbreeding_pressure *= 0.5
	if _research_has_technology("tech_genetic_direction_control"):
		inbreeding_pressure *= 0.5
	var probability := allocation_factor * health * fertility * exp(-inbreeding_pressure * maxf(0.0, child_inbreeding))
	if _research_has_technology("tech_pairing_calculation"):
		probability *= 2.0
	if _research_has_technology("tech_embryo_craft"):
		probability *= 2.0
	if _research_has_technology("tech_external_gestation"):
		probability *= 2.0
	return clampf(probability, 0.02, 0.98)


func _game_inherit_strategy_gene(parent_a: Dictionary, parent_b: Dictionary) -> Dictionary:
	var gene_a := FitnessGameRules.normalize_strategy_gene(parent_a.get("strategy_gene", {}))
	var gene_b := FitnessGameRules.normalize_strategy_gene(parent_b.get("strategy_gene", {}))
	var mutation := 0.08
	if _research_has_technology("tech_genetic_direction_control"):
		mutation *= 0.5
	if _research_has_technology("tech_parental_recombination") and game_gene_shares_enabled:
		mutation *= 0.5
	var child := {}
	for key in FitnessGameRules.STRATEGY_KEYS:
		var parent_mean := (float(gene_a[key]) + float(gene_b[key])) * 0.5
		child[key] = clampf(parent_mean + randf_range(-mutation, mutation), FitnessGameRules.STRATEGY_MIN, FitnessGameRules.STRATEGY_MAX)
	return child


func _game_inherited_birth_body_profile(parent_a: Dictionary, parent_b: Dictionary, child_inbreeding: float) -> Dictionary:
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
	if _research_has_technology("tech_developmental_shaping"):
		minimum_health = 0.80
		minimum_fertility = 0.75
	if _research_has_technology("tech_embryo_craft"):
		minimum_health = maxf(minimum_health, 0.85)
		minimum_fertility = maxf(minimum_fertility, 0.80)
		health_noise *= 0.5
		fertility_noise *= 0.5
	if _research_has_technology("tech_gamete_engineering"):
		health_penalty *= 0.5
		fertility_penalty *= 0.5
	if _research_has_technology("tech_genetic_direction_control"):
		health_penalty *= 0.5
		fertility_penalty *= 0.5
		health_noise *= 0.5
		fertility_noise *= 0.5
	return {
		"health": clampf(base_health - child_inbreeding * health_penalty + randf_range(-health_noise, health_noise), minimum_health, 1.0),
		"fertility": clampf(base_fertility - child_inbreeding * fertility_penalty + randf_range(-fertility_noise, fertility_noise), minimum_fertility, 1.0),
		"energy": clampf((randf_range(18.0, 28.0) + randf_range(18.0, 28.0) + 23.0) / 3.0, 12.0, 35.0),
		"strategy_gene": _game_inherit_strategy_gene(parent_a, parent_b),
	}


func _game_yearly_death_probability(info: Dictionary, inbreeding: float, survival_allocation: float) -> float:
	var probability := FitnessGameRules.yearly_death_probability(info, inbreeding, survival_allocation)
	var resource_shortfall := clampf(float(info.get("resource_shortfall", 0.0)), 0.0, 1.0)
	if _research_has_technology("tech_body_maintenance"):
		probability *= 0.5
	if _research_has_technology("tech_tissue_repair") and float(info.get("health", 1.0)) < 0.90:
		probability *= 0.5
	if _research_has_technology("tech_aging_control") and int(info.get("age", 0)) >= 45:
		probability *= 0.5
	if _research_has_technology("tech_body_part_engineering") and float(info.get("health", 1.0)) < 0.70:
		probability *= 0.5
	if resource_shortfall > 0.0:
		probability *= 1.0 + resource_shortfall * 5.0
		probability = maxf(probability, 0.015 * resource_shortfall + 0.055 * resource_shortfall * resource_shortfall)
	return clampf(probability, 0.00005, 0.98)


func _game_yearly_survival_probability(info: Dictionary, inbreeding: float, survival_allocation: float) -> float:
	if not bool(info.get("alive", true)):
		return 0.0
	return 1.0 - _game_yearly_death_probability(info, inbreeding, survival_allocation)


func _game_health_maintenance_loss(own_inbreeding: float) -> float:
	var base := 0.035
	var inbreeding_term := 0.05
	if _research_has_technology("tech_body_maintenance"):
		base *= 0.5
		inbreeding_term *= 0.5
	if _research_has_technology("tech_aging_control"):
		base *= 0.5
	return base + own_inbreeding * inbreeding_term


func _game_member_resource_upkeep() -> float:
	var upkeep := FitnessGameRules.RESOURCE_SURVIVAL_INCOME
	if _research_has_technology("tech_metabolic_scheduling"):
		upkeep *= 0.5
	if _research_has_technology("tech_resource_internalization"):
		upkeep *= 0.5
	return upkeep


func _game_apply_resource_upkeep(info: Dictionary) -> float:
	var upkeep := maxf(0.001, _game_member_resource_upkeep())
	var current_resource := maxf(0.0, float(info.get("energy", 0.0)))
	var paid := minf(current_resource, upkeep)
	info["energy"] = maxf(0.0, current_resource - upkeep)
	return clampf((upkeep - paid) / upkeep, 0.0, 1.0)


func _game_crisis_probability(average_inbreeding_value: float) -> float:
	var probability := FitnessGameRules.crisis_probability(average_inbreeding_value)
	if _research_has_technology("tech_gamete_engineering"):
		probability *= 0.5
	if _research_has_technology("tech_lineage_maintenance"):
		probability *= 0.5
	return clampf(probability, 0.0, 0.78)


func _game_choose_unlocked_action(choice: Dictionary) -> Dictionary:
	if _game_action_type_unlocked(str(choice.get("type", "rest"))):
		return choice
	for item in choice.get("alternatives", []) as Array:
		var alternative := item as Dictionary
		if _game_action_type_unlocked(str(alternative.get("type", "rest"))):
			return alternative.duplicate(true)
	return {"type": "rest", "score": 0.0, "reason": "No higher-payoff action open in current stage"}


func _game_spend(action_cost: int, energy_cost: float) -> void:
	game_state["action_points"] = maxi(0, int(game_state.get("action_points", 0)) - action_cost)
	if player_desk_mode == "opening":
		_opening_funds_add(-energy_cost)
	elif not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		var body := individual_defs[population_protagonist_id] as Dictionary
		var next_energy := float(body.get("energy", 0.0)) - energy_cost
		body["energy"] = next_energy if game_allow_negative_resource_spend_for_current_action else maxf(0.0, next_energy)
		individual_defs[population_protagonist_id] = body
	game_state["energy"] = _game_player_energy()
	if game_action_points_lbl != null:
		game_action_points_lbl.text = "Action points: %d (+%d per turn, carry max %d)" % [
			int(game_state["action_points"]),
			FitnessGameRules.DEFAULT_ACTION_POINTS,
			FitnessGameRules.MAX_CARRIED_ACTION_POINTS,
		]
	if game_energy_lbl != null:
		game_energy_lbl.text = "Funds: %s" % FitnessGameRules.format_number(_game_player_energy())


func _game_player_energy() -> float:
	if player_desk_mode == "opening":
		return _opening_funds_get()
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return 0.0
	return float((individual_defs[population_protagonist_id] as Dictionary).get("energy", 0.0))


func _game_distribute_inherited_resources(deceased_id: String, matrix: Dictionary = {}) -> Dictionary:
	var result := {"total": 0.0, "distributed": 0.0, "shares": []}
	if deceased_id.is_empty() or not individual_defs.has(deceased_id):
		return result
	var deceased := individual_defs[deceased_id] as Dictionary
	var inheritance := maxf(0.0, float(deceased.get("energy", 0.0)))
	result["total"] = inheritance
	deceased["energy"] = 0.0
	individual_defs[deceased_id] = deceased
	if inheritance <= 0.0001:
		return result
	var relationship_matrix := matrix if not matrix.is_empty() else _build_additive_relationship_matrix()
	var weights: Dictionary = {}
	var denominator := 0.0
	for candidate_key in individual_defs.keys():
		var candidate_id := str(candidate_key)
		if candidate_id == deceased_id:
			continue
		var candidate := individual_defs[candidate_id] as Dictionary
		if not bool(candidate.get("alive", true)):
			continue
		var relationship := maxf(0.0, _relationship_matrix_get(relationship_matrix, deceased_id, candidate_id))
		if relationship <= 0.000001:
			continue
		weights[candidate_id] = relationship
		denominator += relationship
	if denominator <= 0.000001:
		_game_log_event("%s left %s resources at death but no living kin heirs; resources lost." % [
			_game_member_name(deceased_id),
			FitnessGameRules.format_number(inheritance),
		])
		return result
	var shares: Array = []
	for candidate_key in weights.keys():
		var candidate_id := str(candidate_key)
		var relationship := float(weights[candidate_id])
		var share := inheritance * relationship / denominator
		var candidate := individual_defs[candidate_id] as Dictionary
		candidate["energy"] = maxf(0.0, float(candidate.get("energy", 0.0))) + share
		individual_defs[candidate_id] = candidate
		shares.append({
			"id": candidate_id,
			"relationship": relationship,
			"share": share,
		})
	result["distributed"] = inheritance
	result["shares"] = shares
	var share_texts: Array[String] = []
	for share_item in shares:
		var share_info := share_item as Dictionary
		share_texts.append("%s received %s (R=%s)" % [
			_game_member_name(str(share_info.get("id", ""))),
			FitnessGameRules.format_number(float(share_info.get("share", 0.0))),
			FitnessGameRules.format_number(float(share_info.get("relationship", 0.0))),
		])
	_game_log_event("%s's %s resources inherited by kinship weight: %s." % [
		_game_member_name(deceased_id),
		FitnessGameRules.format_number(inheritance),
		"；".join(PackedStringArray(share_texts)),
	])
	return result


func _game_spend_structure_action(action_cost: int, description: String) -> bool:
	if not bool(game_state.get("started", false)):
		if population_status_lbl != null:
			population_status_lbl.text = "Prep phase: freely %s, no AP cost." % description
		return true
	if not _game_action_available(action_cost, 0.0):
		return false
	_game_spend(action_cost, 0.0)
	_game_log_event("%s, spent %d AP, %d remaining." % [
		description,
		action_cost,
		int(game_state.get("action_points", 0)),
	])
	return true


func _game_structure_action_available(action_cost: int) -> bool:
	if not bool(game_state.get("started", false)):
		return true
	return _game_action_available(action_cost, 0.0)


func _game_gene_share_contributions(parent_a_id: String, parent_b_id: String, matrix: Dictionary = {}) -> Array:
	var result: Array = []
	if not game_gene_shares_enabled:
		return result
	if parent_a_id.is_empty() or parent_b_id.is_empty() or not individual_defs.has(parent_a_id) or not individual_defs.has(parent_b_id):
		return result
	if _game_alive_ids().size() < 5:
		return result
	var scored: Array = []
	for key in individual_defs.keys():
		var candidate_id := str(key)
		if candidate_id == parent_a_id or candidate_id == parent_b_id:
			continue
		var candidate := individual_defs[candidate_id] as Dictionary
		if not bool(candidate.get("alive", true)):
			continue
		if int(candidate.get("age", 0)) < 16:
			continue
		if float(candidate.get("energy", 0.0)) < 18.0:
			continue
		var relationship_score := 0.0
		if not matrix.is_empty():
			relationship_score = (
				_game_decision_relationship_get(matrix, parent_a_id, candidate_id)
				+ _game_decision_relationship_get(matrix, parent_b_id, candidate_id)
			) * 0.5
		var energy_score := clampf(float(candidate.get("energy", 0.0)) / 120.0, 0.0, 1.0)
		var age_score := clampf(1.0 - absf(float(candidate.get("age", 30)) - 30.0) / 35.0, 0.0, 1.0)
		scored.append({
			"id": candidate_id,
			"score": relationship_score * 0.45 + energy_score * 0.35 + age_score * 0.20,
		})
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
	)
	var ids: Array[String] = [parent_a_id, parent_b_id]
	var extra_count := mini(2, scored.size())
	for i in range(extra_count):
		ids.append(str((scored[i] as Dictionary).get("id", "")))
	if ids.size() < 3:
		return result
	var shares: Array[float] = []
	if ids.size() == 3:
		shares.append_array([0.45, 0.35, 0.20])
	else:
		shares.append_array([0.40, 0.30, 0.20, 0.10])
	for i in range(ids.size()):
		result.append({
			"id": ids[i],
			"share": shares[i],
			"label": "%d%%" % roundi(shares[i] * 100.0),
		})
	return result


func _game_attempt_reproduction(force_success: bool = false) -> void:
	if not _game_stage_action_available(2, "reproduction"):
		return
	game_last_created_child_id = ""
	var mate_id := _game_selected_mate_id()
	var actor_id := _game_reproduction_actor_id()
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Right-click to select protagonist first for fitness baseline.")
		_refresh_game_ui()
		return
	if actor_id.is_empty():
		_game_log_event("Select a living individual of reproductive age.")
		_refresh_game_ui()
		return
	if mate_id.is_empty() or not individual_defs.has(mate_id):
		_game_log_event("No valid mate selected.")
		_refresh_game_ui()
		return
	if not _game_player_controls_body(actor_id) and not game_acceptance_cheat_enabled:
		_game_log_event("You can only initiate kin investment through bodies you control—not god-click others.")
		_refresh_game_ui()
		return
	var consent := _game_mate_reproduction_consent(actor_id, mate_id)
	if not bool(consent.get("ok", false)):
		_game_log_event(str(consent.get("reason", "They refused to cooperate.")))
		_desk_set_result(str(consent.get("reason", "They refused to cooperate.")))
		_refresh_game_ui()
		return
	var reproduction_cost := _game_reproduction_energy_cost()
	if not _game_action_available(2, reproduction_cost):
		return
	var allocation := _game_sync_allocations()
	var matrix := _game_decision_relationship_matrix()
	var child_inbreeding := _game_decision_relationship_get(matrix, actor_id, mate_id) * 0.5
	var probability := _game_reproduction_probability(
		individual_defs[actor_id] as Dictionary,
		individual_defs[mate_id] as Dictionary,
		child_inbreeding,
		allocation.z
	)
	_game_spend(2, reproduction_cost)
	game_state["pending_reproduction"] = true
	if not force_success and randf() > probability:
		_game_log_event("Reproduction attempt failed (chance %s%%)." % FitnessGameRules.format_number(probability * 100.0))
		_refresh_game_ui()
		_save_population_state_to_disk()
		return
	if force_success:
		_game_log_event("Acceptance cheat: forced reproduction success (original chance %s%%)." % FitnessGameRules.format_number(probability * 100.0))
	var roles := _population_pair_roles(actor_id, mate_id)
	var father_id := str(roles.get("father", ""))
	var mother_id := str(roles.get("mother", ""))
	var generation := maxi(
		int((individual_defs[actor_id] as Dictionary).get("generation", 1)),
		int((individual_defs[mate_id] as Dictionary).get("generation", 1))
	) + 1
	var order := 1
	for item in individual_defs.values():
		var other := item as Dictionary
		if int(other.get("generation", 1)) == generation:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var actor := individual_defs[actor_id] as Dictionary
	var mate := individual_defs[mate_id] as Dictionary
	var iid := _next_individual_id()
	var pos_x := (float(actor.get("x", 500.0)) + float(mate.get("x", 800.0))) * 0.5
	var birth_profile := _game_inherited_birth_body_profile(actor, mate, child_inbreeding)
	var child := {
		"id": iid,
		"name": _population_default_name(generation, order),
		"sex": "M" if randi() % 2 == 0 else "F",
		"generation": generation,
		"order": order,
		"father": father_id,
		"mother": mother_id,
		"x": pos_x,
		"y": _population_generation_row_y(generation),
		"age": 0,
		"health": float(birth_profile["health"]),
		"alive": true,
		"fertility": float(birth_profile["fertility"]),
		"energy": float(birth_profile["energy"]),
		"born_turn": int(game_state.get("turn", 1)),
		"own_inbreeding": child_inbreeding,
		"strategy_gene": birth_profile["strategy_gene"],
	}
	var gene_shares := _game_gene_share_contributions(actor_id, mate_id, matrix)
	if not gene_shares.is_empty():
		child["gene_contributions"] = gene_shares
	individual_defs[iid] = FitnessGameRules.ensure_member_state(child, 0)
	game_last_created_child_id = iid
	game_member_inbreeding_dirty = true
	population_selected_id = actor_id
	_game_log_event("Reproduction success; born %s, inbreeding F=%s." % [str(child["name"]), FitnessGameRules.format_number(child_inbreeding)])
	_auto_arrange_population_tree()
	_game_check_end_conditions()
	_refresh_game_ui()


func _game_gather_resources() -> void:
	if not _game_stage_action_available(0, "accumulate resources"):
		return
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first.")
		return
	var body := individual_defs[population_protagonist_id] as Dictionary
	if not _game_action_available(1, 0.0):
		return
	_game_spend(1, 0.0)
	body = individual_defs[population_protagonist_id] as Dictionary
	var gain := _game_resource_gather_gain()
	body["energy"] = float(body.get("energy", 0.0)) + gain
	individual_defs[population_protagonist_id] = body
	game_state["energy"] = _game_player_energy()
	_game_log_event("Current body gathered resources, gained %s, total %s." % [FitnessGameRules.format_number(gain), FitnessGameRules.format_number(_game_player_energy())])
	_refresh_game_ui()


func _game_treat_self() -> void:
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		_game_log_event("Select protagonist first.")
		return
	var body := individual_defs[population_protagonist_id] as Dictionary
	if not bool(body.get("alive", true)):
		_game_log_event("Current body is dead.")
		return
	var treatment_cost := _game_help_energy_cost()
	if not _game_action_available(1, treatment_cost):
		return
	_game_spend(1, treatment_cost)
	body = individual_defs[population_protagonist_id] as Dictionary
	body["health"] = clampf(float(body.get("health", 1.0)) + _game_self_treatment_health_gain(), 0.0, 1.0)
	body["fertility"] = clampf(float(body.get("fertility", 1.0)) + 0.06, 0.0, 1.0)
	individual_defs[population_protagonist_id] = body
	_game_note_growth_action()
	_game_log_event("Current body treated; health and fertility restored.")
	_refresh_population_tree_ui()
	_refresh_game_ui()


func _game_help_selected_member() -> void:
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		_game_log_event("Select someone to help first.")
		_refresh_game_ui()
		return
	var info := individual_defs[population_selected_id] as Dictionary
	if not bool(info.get("alive", true)):
		_game_log_event("Can't help dead individuals.")
		_refresh_game_ui()
		return
	var help_cost := _game_help_energy_cost()
	if not _game_action_available(1, help_cost):
		return
	_game_spend(1, help_cost)
	info["health"] = clampf(float(info.get("health", 1.0)) + _game_help_treatment_health_gain(), 0.0, 1.0)
	info["fertility"] = clampf(float(info.get("fertility", 1.0)) + 0.08, 0.0, 1.0)
	individual_defs[population_selected_id] = info
	game_state["pending_help"] = true
	_game_note_growth_action()
	_game_log_event("Helped %s; health and fertility restored." % str(info.get("name", population_selected_id)))
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _game_show_selected_inbreeding() -> void:
	if not _game_stage_action_available(5, "inbreeding risk"):
		return
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		_game_log_event("Select an individual first.")
		return
	game_state["viewed_inbreeding"] = true
	_set_population_coefficient_mode(population_selected_id, "inbreeding")
	_game_update_objectives()


func _game_set_selected_consciousness_donor() -> void:
	if not game_consciousness_enabled:
		_game_log_event("Consciousness control OFF; can't set consciousness copy donor.")
		return
	if not _game_stage_action_available(7, "Consciousness Copy"):
		return
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		_game_log_event("Select a living individual as consciousness donor.")
		return
	var donor := individual_defs[population_selected_id] as Dictionary
	if not bool(donor.get("alive", true)):
		_game_log_event("Dead individuals can't be consciousness donors.")
		return
	population_consciousness_donor_id = population_selected_id
	_game_log_event("Set %s as consciousness copy donor; select another body and click Copy." % _game_member_name(population_consciousness_donor_id))
	_refresh_game_consciousness_preview()


func _game_copy_consciousness_to_selected() -> void:
	if not game_consciousness_enabled:
		_game_log_event("Consciousness control OFF; can't copy consciousness.")
		return
	if not _game_stage_action_available(7, "Consciousness Copy"):
		return
	if population_consciousness_donor_id.is_empty() or not individual_defs.has(population_consciousness_donor_id):
		_game_log_event("Select a consciousness donor first.")
		return
	_game_attempt_consciousness_copy(
		population_consciousness_donor_id,
		population_selected_id,
		population_consciousness_donor_id == population_protagonist_id,
		true
	)


func _game_recruit_outsider() -> void:
	if not _game_stage_action_available(6, "Accept Outsider"):
		return
	var energy_cost := _game_recruit_outsider_energy_cost(int(game_state.get("turn", 1)))
	if not _game_action_available(2, energy_cost):
		return
	_game_spend(2, energy_cost)
	var iid := _next_individual_id()
	var outsider_generation := 1
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		outsider_generation = maxi(1, int((individual_defs[population_protagonist_id] as Dictionary).get("generation", 1)))
	var order := 1
	for item in individual_defs.values():
		var info := item as Dictionary
		if int(info.get("generation", 1)) == outsider_generation:
			order = maxi(order, int(info.get("order", 1)) + 1)
	var outsider_sex := "M" if randi() % 2 == 0 else "F"
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		var protagonist_sex := str((individual_defs[population_protagonist_id] as Dictionary).get("sex", "U"))
		if protagonist_sex == "M":
			outsider_sex = "F"
		elif protagonist_sex == "F":
			outsider_sex = "M"
	var reference_age := -1
	if not population_protagonist_id.is_empty() and individual_defs.has(population_protagonist_id):
		reference_age = int((individual_defs[population_protagonist_id] as Dictionary).get("age", -1))
	var body_profile := FitnessGameRules.random_independent_body_profile()
	var outsider := {
		"id": iid,
		"name": "Outsider %d" % order,
		"sex": outsider_sex,
		"generation": outsider_generation,
		"order": order,
		"father": "",
		"mother": "",
		"x": 300.0 + float(order) * 380.0,
		"y": _population_generation_row_y(outsider_generation),
		"age": FitnessGameRules.random_outsider_age(reference_age),
		"is_outsider": true,
		"population_origin": "introduced",
		"health": float(body_profile["health"]),
		"alive": true,
		"fertility": float(body_profile["fertility"]),
		"energy": float(body_profile["energy"]),
		"born_turn": 0,
		"own_inbreeding": 0.0,
		"strategy_gene": body_profile["strategy_gene"],
	}
	individual_defs[iid] = FitnessGameRules.ensure_member_state(outsider)
	game_state["pending_outsider"] = true
	population_selected_id = iid
	_game_log_event("Accepted %d-year-old outsider %s; own F=0, doesn't inherit group background inbreeding." % [
		int(outsider["age"]),
		str(outsider["name"]),
	])
	_auto_arrange_population_tree()
	_refresh_game_ui()


func _game_consciousness_transfer_evaluation(target_id: String) -> Dictionary:
	if not game_consciousness_enabled:
		return {"allowed": false, "reasons": ["Consciousness control OFF"]}
	if not bool(game_state.get("started", false)):
		return {"allowed": false, "reasons": ["Game not started"]}
	var origin_id := _game_fitness_origin_id()
	var matrix := _build_additive_relationship_matrix()
	return ConsciousnessTransferRules.evaluate(
		origin_id,
		population_protagonist_id,
		target_id,
		individual_defs,
		matrix,
		Callable(self, "_relationship_matrix_get"),
		_calculate_population_fitness(origin_id),
		int(game_state.get("action_points", 0)),
		_game_player_energy() * ConsciousnessTransferRules.ENERGY_COST / maxf(0.001, _game_transfer_energy_cost())
	)


func _refresh_game_consciousness_preview() -> void:
	if game_consciousness_lbl == null:
		return
	if not game_consciousness_enabled:
		game_consciousness_lbl.text = "Consciousness control OFF. Existing consciousness data kept but hidden and inactive."
		return
	if int(game_state.get("unlocked_stage", 0)) < 7:
		game_consciousness_lbl.text = "Consciousness inheritance not unlocked (after race stage)."
		return
	if not bool(game_state.get("started", false)):
		game_consciousness_lbl.text = "After start, select a living individual as candidate recipient."
		return
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		game_consciousness_lbl.text = "Select a candidate recipient."
		return
	if not population_consciousness_donor_id.is_empty() and individual_defs.has(population_consciousness_donor_id) and population_selected_id != population_consciousness_donor_id:
		var copy_action_points := int(game_state.get("action_points", 0)) if population_consciousness_donor_id == population_protagonist_id else ConsciousnessInheritanceRules.ACTION_COST
		var copy_energy := _game_player_energy() if population_consciousness_donor_id == population_protagonist_id else float((individual_defs[population_consciousness_donor_id] as Dictionary).get("energy", 0.0))
		var copy_eval := _game_consciousness_copy_evaluation(
			population_consciousness_donor_id,
			population_selected_id,
			copy_action_points,
			copy_energy
		)
		var copy_reasons := copy_eval.get("reasons", []) as Array
		game_consciousness_lbl.text = "Consciousness copy: %s -> %s\n%s | recipient protection=%s | identity=%s\nDonor gain=%.2f | recipient accept=%.2f%s" % [
			_game_member_name(population_consciousness_donor_id),
			_game_member_name(population_selected_id),
			"can copy" if bool(copy_eval.get("allowed", false)) else "will be refused",
			FitnessGameRules.format_number(float(copy_eval.get("recipient_gene_protection", 0.0))),
			FitnessGameRules.format_number(float(copy_eval.get("identity", 0.0))),
			float(copy_eval.get("donor_score", 0.0)),
			float(copy_eval.get("recipient_score", 0.0)),
			"" if copy_reasons.is_empty() else "\nReasons: " + "; ".join(PackedStringArray(copy_reasons)),
		]
		return
	if population_selected_id == population_protagonist_id:
		game_consciousness_lbl.text = "Selected body hosts consciousness; choose another individual."
		return
	var evaluation := _game_consciousness_transfer_evaluation(population_selected_id)
	var reasons := evaluation.get("reasons", []) as Array
	var result_text := "can transfer" if bool(evaluation.get("allowed", false)) else "can't transfer"
	game_consciousness_lbl.text = "%s\nDirect kinship R=%s | global vector overlap=%s | identity=%s\nRecipient expected gain=%s%s" % [
		result_text,
		FitnessGameRules.format_number(float(evaluation.get("direct_relationship", 0.0))),
		FitnessGameRules.format_number(float(evaluation.get("vector_overlap", 0.0))),
		FitnessGameRules.format_number(float(evaluation.get("identity", 0.0))),
		FitnessGameRules.format_number(float(evaluation.get("recipient_gain", 0.0))),
		"" if reasons.is_empty() else "\nReasons: " + "; ".join(PackedStringArray(reasons)),
	]


func _game_attempt_consciousness_transfer_to_selected() -> void:
	_game_attempt_consciousness_transfer(population_selected_id)


func _game_attempt_consciousness_transfer(target_id: String) -> void:
	if not game_consciousness_enabled:
		_game_log_event("Consciousness control OFF; can't transfer consciousness.")
		_refresh_game_ui()
		return
	if not _game_stage_action_available(7, "consciousness transfer"):
		return
	if target_id.is_empty() or not individual_defs.has(target_id):
		_game_log_event("Select a valid consciousness transfer recipient.")
		_refresh_game_ui()
		return
	var evaluation := _game_consciousness_transfer_evaluation(target_id)
	if not bool(evaluation.get("allowed", false)):
		var reasons := evaluation.get("reasons", []) as Array
		_game_log_event("Consciousness transfer refused: %s." % "；".join(PackedStringArray(reasons)))
		_refresh_game_ui()
		return
	var old_body_id := population_protagonist_id
	var origin_id := _game_fitness_origin_id()
	var old_body := individual_defs[old_body_id] as Dictionary
	var target := individual_defs[target_id] as Dictionary
	var old_body_name := str(old_body.get("name", old_body_id))
	var target_name := str(target.get("name", target_id))
	var transfer_matrix := _build_additive_relationship_matrix()
	_game_spend(ConsciousnessTransferRules.ACTION_COST, _game_transfer_energy_cost())
	old_body = individual_defs[old_body_id] as Dictionary
	old_body["alive"] = false
	old_body["health"] = 0.0
	old_body["consciousness_departed"] = true
	individual_defs[old_body_id] = old_body
	target["previous_consciousness_ended"] = true
	target["consciousness_origin_id"] = origin_id
	individual_defs[target_id] = target
	_game_distribute_inherited_resources(old_body_id, transfer_matrix)
	population_protagonist_id = target_id
	population_selected_id = target_id
	game_state["consciousness_origin_id"] = origin_id
	game_state["transfer_count"] = int(game_state.get("transfer_count", 0)) + 1
	game_state["continuation_count"] = int(game_state.get("continuation_count", 0)) + 1
	game_state["pending_transfer"] = true
	_set_population_coefficient_mode(origin_id, "relationship")
	_game_log_event("Consciousness moved from %s to %s; original body died immediately, recipient native consciousness ended, no copy made." % [
		old_body_name,
		target_name,
	])
	_game_update_objectives()
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _game_consciousness_copy_evaluation(donor_id: String, recipient_id: String, action_points: int = 999, energy: float = 9999.0) -> Dictionary:
	var matrix := _game_decision_relationship_matrix()
	var effective_energy := energy * ConsciousnessInheritanceRules.ENERGY_COST / maxf(0.001, _game_copy_energy_cost())
	return ConsciousnessInheritanceRules.evaluate_copy(
		donor_id,
		recipient_id,
		individual_defs,
		matrix,
		_game_decision_relationship_getter(),
		action_points,
		effective_energy
	)


func _game_attempt_consciousness_copy(donor_id: String, recipient_id: String, spend_from_player: bool = true, refresh_now: bool = true) -> bool:
	if not game_consciousness_enabled:
		_game_log_event("Consciousness control OFF; can't copy consciousness.")
		if refresh_now:
			_refresh_game_ui()
		return false
	if spend_from_player and not _game_stage_action_available(7, "Consciousness Copy"):
		return false
	if donor_id.is_empty() or recipient_id.is_empty() or not individual_defs.has(donor_id) or not individual_defs.has(recipient_id):
		_game_log_event("Consciousness copy failed: missing valid donor or recipient.")
		if refresh_now:
			_refresh_game_ui()
		return false
	if donor_id == recipient_id:
		_game_log_event("Consciousness copy failed: can't copy into self.")
		if refresh_now:
			_refresh_game_ui()
		return false
	var energy_available := _game_player_energy() if spend_from_player else float((individual_defs[donor_id] as Dictionary).get("energy", 0.0))
	var action_available := int(game_state.get("action_points", 0)) if spend_from_player else ConsciousnessInheritanceRules.ACTION_COST
	var evaluation := _game_consciousness_copy_evaluation(donor_id, recipient_id, action_available, energy_available)
	if not bool(evaluation.get("allowed", false)):
		var reasons := evaluation.get("reasons", []) as Array
		_game_log_event("Consciousness copy refused: %s." % "; ".join(PackedStringArray(reasons)))
		if refresh_now:
			_refresh_game_ui()
		return false
	if spend_from_player:
		if not _game_action_available(ConsciousnessInheritanceRules.ACTION_COST, _game_copy_energy_cost()):
			return false
		_game_spend(ConsciousnessInheritanceRules.ACTION_COST, _game_copy_energy_cost())
	else:
		var donor_body := individual_defs[donor_id] as Dictionary
		donor_body["energy"] = maxf(0.0, float(donor_body.get("energy", 0.0)) - _game_copy_energy_cost())
		individual_defs[donor_id] = donor_body
	var donor := individual_defs[donor_id] as Dictionary
	var recipient := individual_defs[recipient_id] as Dictionary
	var donor_faction := str(donor.get("controller_faction_id", donor_id))
	var faction_color := _game_ensure_controller_faction_color(donor_faction)
	recipient["previous_consciousness_ended"] = true
	recipient["controller_faction_id"] = donor_faction
	recipient["controller_faction_color"] = faction_color
	recipient["copied_consciousness_from"] = donor_id
	recipient["copy_turn"] = int(game_state.get("turn", 1))
	individual_defs[recipient_id] = recipient
	if spend_from_player:
		game_state["copy_count"] = int(game_state.get("copy_count", 0)) + 1
		game_state["continuation_count"] = int(game_state.get("continuation_count", 0)) + 1
	_game_ensure_controller_faction_color(donor_faction)
	_game_distribute_consciousness_copy_compensation(donor_id, recipient_id, float(evaluation.get("compensation_pool", 0.0)))
	_game_log_event("%s's consciousness copied to %s; recipient gene protection %s, donor gain %.2f, recipient accept %.2f." % [
		_game_member_name(donor_id),
		_game_member_name(recipient_id),
		FitnessGameRules.format_number(float(evaluation.get("recipient_gene_protection", 0.0))),
		float(evaluation.get("donor_score", 0.0)),
		float(evaluation.get("recipient_score", 0.0)),
	])
	if spend_from_player:
		_game_update_objectives()
	if refresh_now:
		_refresh_population_tree_ui()
		_save_population_state_to_disk()
	return true


func _game_distribute_consciousness_copy_compensation(donor_id: String, recipient_id: String, compensation_pool: float) -> void:
	if compensation_pool <= 0.0001 or not individual_defs.has(recipient_id):
		return
	var matrix := _game_decision_relationship_matrix()
	var weights: Dictionary = {}
	var denominator := 0.0
	for key in individual_defs.keys():
		var relative_id := str(key)
		if relative_id == donor_id or relative_id == recipient_id:
			continue
		var relative := individual_defs[relative_id] as Dictionary
		if not bool(relative.get("alive", true)):
			continue
		var relationship := maxf(0.0, _game_decision_relationship_get(matrix, recipient_id, relative_id))
		if relationship <= 0.0001:
			continue
		weights[relative_id] = relationship
		denominator += relationship
	if denominator <= 0.0001:
		return
	var texts: Array[String] = []
	for key in weights.keys():
		var relative_id := str(key)
		var share := compensation_pool * float(weights[relative_id]) / denominator
		var relative := individual_defs[relative_id] as Dictionary
		relative["energy"] = maxf(0.0, float(relative.get("energy", 0.0))) + share
		individual_defs[relative_id] = relative
		texts.append("%s +%s" % [_game_member_name(relative_id), FitnessGameRules.format_number(share)])
	if not texts.is_empty():
		_game_log_event("Consciousness copy compensation split by recipient kinship: %s." % "; ".join(PackedStringArray(texts)))


func _game_faction_origin_id(faction_id: String) -> String:
	if faction_id.is_empty():
		return ""
	if individual_defs.has(population_protagonist_id):
		var protagonist := individual_defs[population_protagonist_id] as Dictionary
		if str(protagonist.get("controller_faction_id", population_protagonist_id)) == faction_id:
			var origin_id := _game_fitness_origin_id()
			if individual_defs.has(origin_id):
				return origin_id
	if individual_defs.has(faction_id):
		var faction_body := individual_defs[faction_id] as Dictionary
		for key in ["consciousness_origin_id", "npc_consciousness_origin_id", "native_consciousness_id"]:
			var origin := str(faction_body.get(key, ""))
			if individual_defs.has(origin):
				return origin
		return faction_id
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		if str(info.get("controller_faction_id", iid)) == faction_id:
			return iid
	return ""


func _game_distribute_turn_resource_income(environment_multiplier: float, _player_intelligence_allocation: float) -> Dictionary:
	var alive_ids := _game_alive_ids()
	var alive_count := alive_ids.size()
	if alive_count <= 0:
		return {"alive_count": 0, "total_pool": 0.0, "uncapped_pool": 0.0, "base_share": 0.0}
	var pressure := clampf(
		float(maxi(0, alive_count - 1)) / float(maxi(1, FitnessGameRules.RESOURCE_CARRYING_INDIVIDUALS - 1)),
		0.0,
		1.0
	)
	var base_share := lerpf(
		FitnessGameRules.RESOURCE_FULL_RECOVERY_INCOME,
		FitnessGameRules.RESOURCE_SURVIVAL_INCOME,
		pressure
	) * environment_multiplier
	var uncapped_pool := base_share * float(alive_count)
	var survival_pool := FitnessGameRules.RESOURCE_SURVIVAL_INCOME * float(FitnessGameRules.RESOURCE_CARRYING_INDIVIDUALS) * environment_multiplier
	var total_pool := uncapped_pool
	if alive_count > FitnessGameRules.RESOURCE_CARRYING_INDIVIDUALS:
		total_pool = survival_pool
		base_share = total_pool / float(alive_count)
	var faction_members: Dictionary = {}
	for iid in alive_ids:
		var info := individual_defs[iid] as Dictionary
		var faction_id := str(info.get("controller_faction_id", iid)) if game_consciousness_enabled else iid
		if faction_id.is_empty():
			faction_id = iid
		if not faction_members.has(faction_id):
			faction_members[faction_id] = []
		var group := faction_members[faction_id] as Array
		group.append(iid)
		faction_members[faction_id] = group
	var relationship_matrix := _build_additive_relationship_matrix()
	for faction_key in faction_members.keys():
		var faction_id := str(faction_key)
		var members := faction_members[faction_id] as Array
		var faction_pool := base_share * float(members.size())
		var origin_id := _game_faction_origin_id(faction_id)
		var weights: Dictionary = {}
		var total_weight := 0.0
		for member_item in members:
			var member_id := str(member_item)
			var relation := 1.0
			if not origin_id.is_empty() and individual_defs.has(origin_id):
				relation = _game_decision_relationship_get(relationship_matrix, origin_id, member_id)
			# Everybody can forage, but bodies closer by bloodline receive priority.
			var weight := 0.45 + pow(clampf(relation, 0.0, 1.0), 2.0) * 1.55
			weights[member_id] = weight
			total_weight += weight
		if total_weight <= 0.0001:
			total_weight = float(maxi(1, members.size()))
			for member_item in members:
				weights[str(member_item)] = 1.0
		for member_item in members:
			var member_id := str(member_item)
			var member := individual_defs[member_id] as Dictionary
			var current_resource := float(member.get("energy", 60.0))
			var share := faction_pool * float(weights[member_id]) / total_weight
			member["energy"] = maxf(0.0, current_resource + share)
			individual_defs[member_id] = member
	return {
		"alive_count": alive_count,
		"total_pool": total_pool,
		"uncapped_pool": uncapped_pool,
		"base_share": base_share,
	}


func _game_is_blocked_single_protagonist_recipient(recipient_id: String) -> bool:
	if recipient_id != population_protagonist_id or population_protagonist_id.is_empty():
		return false
	var faction := ""
	if individual_defs.has(population_protagonist_id):
		faction = str((individual_defs[population_protagonist_id] as Dictionary).get("controller_faction_id", population_protagonist_id))
	var count := 0
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		if bool(info.get("alive", true)) and str(info.get("controller_faction_id", iid)) == faction:
			count += 1
	return count <= 1


func _game_run_npc_round() -> void:
	var round_started_ms := Time.get_ticks_msec()
	var current_turn := int(game_state.get("turn", 1))
	if int(game_state.get("npc_acted_turn", 0)) == current_turn:
		return
	var allocation := _game_sync_allocations()
	game_state["tested_npc"] = true
	game_defer_population_tree_refresh = true
	game_population_tree_refresh_pending = false
	var matrix := _game_decision_relationship_matrix()
	var relationship_getter := _game_decision_relationship_getter()
	var npc_ids: Array[String] = []
	for iid in _game_alive_ids():
		if iid != population_protagonist_id:
			npc_ids.append(iid)
	var processed: Dictionary = {}
	var action_counts := {
		"self_care": 0,
		"help": 0,
		"reproduce": 0,
		"recruit_outsider": 0,
		"transfer": 0,
		"copy_consciousness": 0,
		"rest": 0,
	}
	for actor_id in npc_ids:
		if not (await _game_auto_wait_if_paused()):
			game_npc_active_id = ""
			game_npc_active_target_id = ""
			game_npc_active_action = ""
			game_defer_population_tree_refresh = false
			return
		if processed.has(actor_id) or not individual_defs.has(actor_id):
			continue
		if _game_auto_should_yield():
			await get_tree().process_frame
		var actor_started_ms := Time.get_ticks_msec()
		var actor := individual_defs[actor_id] as Dictionary
		if not bool(actor.get("alive", true)):
			continue
		processed[actor_id] = true
		var fitness_origin_id := str(actor.get("npc_consciousness_origin_id", actor_id))
		var choice := NpcFitnessDecision.choose_action(
			actor_id,
			individual_defs,
			matrix,
			relationship_getter,
			40.0,
			35.0,
			current_turn,
			fitness_origin_id
		)
		choice = _game_choose_research_aware_action(actor_id, choice, matrix, relationship_getter, 40.0, 35.0, fitness_origin_id)
		if _game_view_is_being_panned():
			await get_tree().process_frame
		choice = _game_apply_ecological_context_to_choice(actor_id, choice, matrix)
		choice = _game_choose_unlocked_action(choice)
		var should_evaluate_copy := _game_action_type_unlocked("copy_consciousness") and float(actor.get("energy", 0.0)) >= _game_copy_energy_cost()
		if npc_ids.size() >= 80:
			var gene := FitnessGameRules.normalize_strategy_gene(actor.get("strategy_gene", {}))
			should_evaluate_copy = should_evaluate_copy and (int(actor.get("age", 0)) >= 32 or float(gene["copy"]) >= 1.15)
		if should_evaluate_copy:
			var copy_choice := ConsciousnessInheritanceRules.best_copy_for_actor(
				actor_id,
				individual_defs,
				matrix,
				relationship_getter
			)
			if _game_view_is_being_panned():
				await get_tree().process_frame
			var copy_bonus := _game_ecological_action_bonus(actor_id, {"type": "copy_consciousness", "target_id": str(copy_choice.get("recipient_id", ""))}, matrix)
			if bool(copy_choice.get("allowed", false)) and float(copy_choice.get("score", -999.0)) + copy_bonus > float(choice.get("score", -999.0)):
				choice = {
					"type": "copy_consciousness",
					"target_id": str(copy_choice.get("recipient_id", "")),
					"score": float(copy_choice.get("score", 0.0)) + copy_bonus,
					"energy_cost": _game_copy_energy_cost(),
					"copy_evaluation": copy_choice,
					"reason": "Copy payoff beats other actions this round and recipient gene share is protected",
				}
		var action_type := str(choice.get("type", "rest"))
		var target_id := str(choice.get("target_id", ""))
		var actor_name := str(actor.get("name", actor_id))
		var score := float(choice.get("score", 0.0))
		var reason := str(choice.get("reason", ""))
		await _game_present_npc_choice(actor_id, target_id, choice)
		if not (await _game_auto_wait_if_paused()):
			game_npc_active_id = ""
			game_npc_active_target_id = ""
			game_npc_active_action = ""
			game_defer_population_tree_refresh = false
			return
		match action_type:
			"self_care":
				actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_help_energy_cost())
				actor["health"] = clampf(float(actor.get("health", 1.0)) + _game_self_treatment_health_gain() * 0.56, 0.0, 1.0)
				actor["fertility"] = clampf(float(actor.get("fertility", 1.0)) + 0.03, 0.0, 1.0)
				individual_defs[actor_id] = actor
				action_counts["self_care"] = int(action_counts["self_care"]) + 1
				_game_log_event("%s turn: self-preservation (expected fitness gain %.2f). %s." % [actor_name, score, reason])
			"help":
				if individual_defs.has(target_id):
					var target := individual_defs[target_id] as Dictionary
					actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_help_energy_cost())
					target["health"] = clampf(float(target.get("health", 1.0)) + _game_help_treatment_health_gain() * 0.45, 0.0, 1.0)
					target["fertility"] = clampf(float(target.get("fertility", 1.0)) + 0.02, 0.0, 1.0)
					individual_defs[actor_id] = actor
					individual_defs[target_id] = target
					action_counts["help"] = int(action_counts["help"]) + 1
					_game_log_event("%s turn: care for %s (expected fitness gain %.2f). %s." % [
						actor_name,
						str(target.get("name", target_id)),
						score,
						reason,
					])
			"reproduce":
				if not individual_defs.has(target_id):
					action_counts["rest"] = int(action_counts["rest"]) + 1
					_game_log_event("%s turn: planned reproduction but target no longer exists." % actor_name)
				else:
					var mate := individual_defs[target_id] as Dictionary
					var mate_can_reproduce := (
						_game_reproductive_age_with_research(mate)
						and float(mate.get("energy", 0.0)) >= _game_reproduction_energy_cost()
					)
					if not mate_can_reproduce:
						action_counts["rest"] = int(action_counts["rest"]) + 1
						_game_log_event("%s turn: proposed reproduction to %s but target state or resources insufficient." % [
							actor_name,
							_game_member_name(target_id),
						])
					elif float(actor.get("energy", 0.0)) < _game_reproduction_energy_cost():
						action_counts["rest"] = int(action_counts["rest"]) + 1
						_game_log_event("%s turn: planned reproduction with %s but own resources insufficient." % [
							actor_name,
							_game_member_name(target_id),
						])
					else:
						var child_inbreeding := float(choice.get("child_inbreeding", 0.0))
						var probability := _game_reproduction_probability(actor, mate, child_inbreeding, allocation.z)
						actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_reproduction_energy_cost())
						mate["energy"] = maxf(0.0, float(mate.get("energy", 60.0)) - _game_reproduction_energy_cost())
						individual_defs[actor_id] = actor
						individual_defs[target_id] = mate
						if randf() <= probability:
							var child_name := _game_create_npc_child(actor_id, target_id, child_inbreeding, matrix)
							action_counts["reproduce"] = int(action_counts["reproduce"]) + 1
							_game_log_event("%s reproduced with %s; born %s (score %.2f)." % [
								actor_name,
								_game_member_name(target_id),
								child_name,
								score,
							])
						else:
							action_counts["reproduce"] = int(action_counts["reproduce"]) + 1
							_game_log_event("%s tried reproduction with %s but failed this time (chance %s%%)." % [
								actor_name,
								_game_member_name(target_id),
								FitnessGameRules.format_number(probability * 100.0),
							])
			"recruit_outsider":
				actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_recruit_outsider_energy_cost(current_turn))
				individual_defs[actor_id] = actor
				var outsider_name := _game_create_outsider_for_actor(actor_id)
				action_counts["recruit_outsider"] = int(action_counts["recruit_outsider"]) + 1
				_game_log_event("%s turn: accepted %s (expected fitness gain %.2f). %s." % [
					actor_name,
					outsider_name,
					score,
					reason,
				])
			"transfer":
				if target_id == population_protagonist_id:
					action_counts["rest"] = int(action_counts["rest"]) + 1
					_game_log_event("%s turn: wanted transfer to player body but player declined; gave up." % actor_name)
				elif processed.has(target_id) or not individual_defs.has(target_id):
					action_counts["rest"] = int(action_counts["rest"]) + 1
					_game_log_event("%s turn: consciousness transfer deferred because recipient already acted." % actor_name)
				else:
					var target := individual_defs[target_id] as Dictionary
					actor["energy"] = maxf(0.0, float(actor.get("energy", 60.0)) - _game_transfer_energy_cost())
					actor["alive"] = false
					actor["health"] = 0.0
					actor["consciousness_departed"] = true
					target["previous_consciousness_ended"] = true
					target["npc_consciousness_origin_id"] = str(actor.get("npc_consciousness_origin_id", actor_id))
					individual_defs[actor_id] = actor
					individual_defs[target_id] = target
					_game_distribute_inherited_resources(actor_id, matrix)
					processed[target_id] = true
					action_counts["transfer"] = int(action_counts["transfer"]) + 1
					_game_log_event("%s turn: consciousness transferred to %s; original body died, recipient's native consciousness ended (identity %s)." % [
						actor_name,
						_game_member_name(target_id),
						FitnessGameRules.format_number(float(choice.get("identity", 0.0))),
					])
			"copy_consciousness":
				if target_id == population_protagonist_id and _game_is_blocked_single_protagonist_recipient(target_id):
					action_counts["rest"] = int(action_counts["rest"]) + 1
					_game_log_event("%s turn: wanted copy into protagonist's only body but protagonist can't be sole recipient." % actor_name)
				elif _game_attempt_consciousness_copy(actor_id, target_id, false, false):
					action_counts["copy_consciousness"] = int(action_counts["copy_consciousness"]) + 1
				else:
					action_counts["rest"] = int(action_counts["rest"]) + 1
			_:
				action_counts["rest"] = int(action_counts["rest"]) + 1
				var current_resource := float(actor.get("energy", 60.0))
				actor["energy"] = current_resource + _game_rest_resource_gain()
				individual_defs[actor_id] = actor
				_game_log_event("%s turn: resting (best feasible gain %.2f). %s." % [actor_name, score, reason])
		game_population_tree_refresh_pending = true
		if not _game_headless():
			var step_delay := minf(0.30, _game_scaled_delay(0.30))
			if step_delay > 0.001:
				if not (await _game_auto_wait_seconds(step_delay)):
					game_npc_active_id = ""
					game_npc_active_target_id = ""
					game_npc_active_action = ""
					game_defer_population_tree_refresh = false
					return
			else:
				await get_tree().process_frame
		if _game_auto_should_yield():
			await get_tree().process_frame
		_game_auto_note_actor_elapsed(float(Time.get_ticks_msec() - actor_started_ms))
	_game_log_event("Other individuals this round: self-care %d, help %d, reproduce %d, outsider %d, transfer %d, copy %d, rest %d." % [
		int(action_counts["self_care"]),
		int(action_counts["help"]),
		int(action_counts["reproduce"]),
		int(action_counts["recruit_outsider"]),
		int(action_counts["transfer"]),
		int(action_counts["copy_consciousness"]),
		int(action_counts["rest"]),
	])
	if not population_layout_dirty_ids.is_empty():
		_auto_arrange_population_tree_incremental()
	game_state["npc_acted_turn"] = current_turn
	game_npc_active_id = ""
	game_npc_active_target_id = ""
	game_npc_active_action = ""
	game_defer_population_tree_refresh = false
	if game_population_tree_refresh_pending:
		game_population_tree_refresh_pending = false
		_refresh_population_tree_ui()
	_game_auto_record_step_time(float(Time.get_ticks_msec() - round_started_ms))


func _game_present_npc_choice(actor_id: String, target_id: String, choice: Dictionary) -> void:
	game_npc_active_id = actor_id
	game_npc_active_target_id = target_id
	game_npc_active_action = str(choice.get("type", "rest"))
	game_npc_active_score = float(choice.get("score", 0.0))
	if _game_auto_should_show_bubbles():
		_game_add_npc_action_bubble(actor_id, target_id, choice)
	var delay := _game_scaled_delay(game_npc_playback_delay)
	await _game_auto_wait_seconds(delay)


func _game_add_npc_action_bubble(actor_id: String, target_id: String, choice: Dictionary) -> void:
	if population_tree_view == null or not population_node_buttons.has(actor_id):
		return
	var actor_node := population_node_buttons[actor_id] as Button
	if actor_node == null:
		return
	var action_name := NpcFitnessDecision.action_name(str(choice.get("type", "rest")))
	var score := float(choice.get("score", 0.0))
	var reason := str(choice.get("reason", ""))
	var text := "%s\nExpected fitness gain %+.2f" % [action_name, score]
	if not target_id.is_empty():
		text += "\nTarget: %s" % _game_member_name(target_id)
	if not reason.is_empty():
		text += "\n%s" % reason
	var bubble := PanelContainer.new()
	bubble.name = "NpcActionBubble"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.z_index = 200
	bubble.custom_minimum_size = Vector2(390.0, 120.0)
	bubble.size = Vector2(390.0, 120.0)
	var bubble_style := _S(Color(0.055, 0.075, 0.12, 0.97), Color(0.18, 0.90, 0.98, 1.0), 3, 12)
	bubble_style.content_margin_left = 14.0
	bubble_style.content_margin_right = 14.0
	bubble_style.content_margin_top = 10.0
	bubble_style.content_margin_bottom = 10.0
	bubble_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	bubble_style.shadow_size = 8
	bubble.add_theme_stylebox_override("panel", bubble_style)
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(360.0, 96.0)
	_fs(label, 15.0)
	_fc(label, Color(0.94, 0.98, 1.0))
	bubble.add_child(label)
	population_tree_view.add_child(bubble)
	var bubble_size := bubble.custom_minimum_size
	var preferred_x := actor_node.position.x + actor_node.size.x * 0.5 - bubble_size.x * 0.5
	var preferred_y := actor_node.position.y - bubble_size.y - 18.0
	preferred_x = clampf(preferred_x, 20.0, maxf(20.0, population_tree_view.size.x - bubble_size.x - 20.0))
	if preferred_y < 20.0:
		preferred_y = actor_node.position.y + actor_node.size.y + 24.0
	bubble.position = Vector2(preferred_x, preferred_y)
	if not _game_headless():
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			if is_instance_valid(bubble):
				bubble.queue_free()
		)


func _game_headless() -> bool:
	return DisplayServer.get_name() == "headless"


func _game_member_name(individual_id: String) -> String:
	if individual_defs.has(individual_id):
		return str((individual_defs[individual_id] as Dictionary).get("name", individual_id))
	return individual_id


func _with_independent_body_profile(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	var body_profile := FitnessGameRules.random_independent_body_profile()
	if not result.has("health"):
		result["health"] = float(body_profile["health"])
	if not result.has("fertility"):
		result["fertility"] = float(body_profile["fertility"])
	if not result.has("energy"):
		result["energy"] = float(body_profile["energy"])
	if not result.has("strategy_gene"):
		result["strategy_gene"] = body_profile["strategy_gene"]
	return result


func _game_random_faction_color() -> String:
	var color := Color.from_hsv(randf(), randf_range(0.62, 0.82), randf_range(0.88, 1.0), 1.0)
	return color.to_html(false)


func _game_ensure_controller_faction_color(faction_id: String) -> String:
	if faction_id.is_empty():
		return ""
	var color_hex := ""
	for key in individual_defs.keys():
		var iid := str(key)
		var member := individual_defs[iid] as Dictionary
		if str(member.get("controller_faction_id", iid)) != faction_id:
			continue
		color_hex = str(member.get("controller_faction_color", ""))
		if not color_hex.is_empty():
			break
	if color_hex.is_empty():
		color_hex = _game_random_faction_color()
	for key in individual_defs.keys():
		var iid := str(key)
		var member := individual_defs[iid] as Dictionary
		if str(member.get("controller_faction_id", iid)) == faction_id:
			member["controller_faction_color"] = color_hex
			individual_defs[iid] = member
	return color_hex


func _game_sync_consciousness_faction_colors() -> void:
	var factions_needing_color: Dictionary = {}
	for key in individual_defs.keys():
		var iid := str(key)
		var member := individual_defs[iid] as Dictionary
		if not str(member.get("copied_consciousness_from", "")).is_empty():
			factions_needing_color[str(member.get("controller_faction_id", iid))] = true
	for faction_key in factions_needing_color.keys():
		_game_ensure_controller_faction_color(str(faction_key))


func _population_protagonist_consciousness_faction_id() -> String:
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return ""
	var protagonist := individual_defs[population_protagonist_id] as Dictionary
	return str(protagonist.get("controller_faction_id", population_protagonist_id))


func _population_consciousness_faction_is_active(faction_id: String) -> bool:
	if not game_consciousness_enabled:
		return false
	if faction_id.is_empty():
		return false
	for key in individual_defs.keys():
		var iid := str(key)
		var member := individual_defs[iid] as Dictionary
		if str(member.get("controller_faction_id", iid)) != faction_id:
			continue
		if not str(member.get("copied_consciousness_from", "")).is_empty():
			return true
	return false


func _population_member_has_active_consciousness_faction(iid: String, info: Dictionary) -> bool:
	var faction_id := str(info.get("controller_faction_id", iid))
	return _population_consciousness_faction_is_active(faction_id)


func _population_is_in_protagonist_consciousness(iid: String) -> bool:
	if not game_consciousness_enabled:
		return false
	if iid.is_empty() or not individual_defs.has(iid):
		return false
	var protagonist_faction := _population_protagonist_consciousness_faction_id()
	if protagonist_faction.is_empty():
		return false
	if not _population_consciousness_faction_is_active(protagonist_faction):
		return false
	var info := individual_defs[iid] as Dictionary
	return str(info.get("controller_faction_id", iid)) == protagonist_faction


func _population_color_from_text(seed_text: String) -> Color:
	var hash_value := seed_text.hash()
	var hue := float(abs(hash_value) % 360) / 360.0
	return Color.from_hsv(hue, 0.68, 0.95, 1.0)


func _population_consciousness_view_color(iid: String, info: Dictionary) -> Color:
	if not _population_member_has_active_consciousness_faction(iid, info):
		return Color.TRANSPARENT
	if _population_is_in_protagonist_consciousness(iid):
		return Color(0.96, 0.12, 0.10, 1.0)
	var faction_id := str(info.get("controller_faction_id", iid))
	var color_hex := str(info.get("controller_faction_color", ""))
	if not color_hex.is_empty():
		return Color.html(color_hex)
	return _population_color_from_text(faction_id)


func _game_create_outsider_for_actor(actor_id: String) -> String:
	if not individual_defs.has(actor_id):
		return "Outsider"
	var actor := individual_defs[actor_id] as Dictionary
	var generation := maxi(1, int(actor.get("generation", 1)))
	var order := 1
	for item in individual_defs.values():
		var other := item as Dictionary
		if int(other.get("generation", 1)) == generation:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var actor_sex := str(actor.get("sex", "U"))
	var outsider_sex := "F" if actor_sex == "M" else ("M" if actor_sex == "F" else ("M" if randi() % 2 == 0 else "F"))
	var iid := _next_individual_id()
	var body_profile := FitnessGameRules.random_independent_body_profile()
	var outsider := {
		"id": iid,
		"name": "Outsider %d" % order,
		"sex": outsider_sex,
		"generation": generation,
		"order": order,
		"father": "",
		"mother": "",
		"x": float(actor.get("x", 500.0)) + 360.0,
		"y": _population_generation_row_y(generation),
		"age": FitnessGameRules.random_outsider_age(int(actor.get("age", 28))),
		"is_outsider": true,
		"population_origin": "introduced",
		"health": float(body_profile["health"]),
		"alive": true,
		"fertility": float(body_profile["fertility"]),
		"energy": float(body_profile["energy"]),
		"born_turn": 0,
		"own_inbreeding": 0.0,
		"strategy_gene": body_profile["strategy_gene"],
	}
	individual_defs[iid] = FitnessGameRules.ensure_member_state(outsider)
	_population_mark_layout_dirty([actor_id, iid])
	return str(outsider["name"])


func _game_create_npc_child(parent_a_id: String, parent_b_id: String, child_inbreeding: float, matrix: Dictionary = {}) -> String:
	if not individual_defs.has(parent_a_id) or not individual_defs.has(parent_b_id):
		return "Unborn"
	var parent_a := individual_defs[parent_a_id] as Dictionary
	var parent_b := individual_defs[parent_b_id] as Dictionary
	var roles := _population_pair_roles(parent_a_id, parent_b_id)
	var generation := maxi(
		int(parent_a.get("generation", 1)),
		int(parent_b.get("generation", 1))
	) + 1
	var order := 1
	for item in individual_defs.values():
		var other := item as Dictionary
		if int(other.get("generation", 1)) == generation:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var iid := _next_individual_id()
	var birth_profile := _game_inherited_birth_body_profile(parent_a, parent_b, child_inbreeding)
	var child := {
		"id": iid,
		"name": _population_default_name(generation, order),
		"sex": "M" if randi() % 2 == 0 else "F",
		"generation": generation,
		"order": order,
		"father": str(roles.get("father", "")),
		"mother": str(roles.get("mother", "")),
		"x": (float(parent_a.get("x", 500.0)) + float(parent_b.get("x", 800.0))) * 0.5,
		"y": _population_generation_row_y(generation),
		"age": 0,
		"health": float(birth_profile["health"]),
		"alive": true,
		"fertility": float(birth_profile["fertility"]),
		"energy": float(birth_profile["energy"]),
		"born_turn": int(game_state.get("turn", 1)),
		"population_origin": "initial",
		"own_inbreeding": child_inbreeding,
		"strategy_gene": birth_profile["strategy_gene"],
	}
	var gene_shares := _game_gene_share_contributions(parent_a_id, parent_b_id, matrix)
	if not gene_shares.is_empty():
		child["gene_contributions"] = gene_shares
	individual_defs[iid] = FitnessGameRules.ensure_member_state(child, 0)
	game_member_inbreeding_dirty = true
	_population_mark_layout_dirty([parent_a_id, parent_b_id, iid])
	return str(child["name"])


func _game_advance_turn(years: int = -1) -> void:
	if not bool(game_state.get("started", false)):
		_game_log_event("Select protagonist and click Start Game first.")
		_refresh_game_ui()
		return
	if bool(game_state.get("ended", false)):
		return
	if bool(game_state.get("game_over", false)) and not bool(game_state.get("victory", false)):
		_game_log_event("This run has ended.")
		_refresh_game_ui()
		return
	if game_turn_resolving:
		return
	var year_count := FitnessGameRules.YEARS_PER_TURN if years < 1 else years
	game_turn_resolving = true
	var auto_demo_context := game_auto_demo_running
	_game_log_event("Player action phase ended; resolving other individuals' turns.")
	if not (await _game_auto_wait_if_paused()):
		game_turn_resolving = false
		_refresh_game_ui()
		return
	await _game_run_npc_round()
	if auto_demo_context and not game_auto_demo_running:
		game_turn_resolving = false
		_refresh_game_ui()
		return
	var system_started_ms := Time.get_ticks_msec()
	_game_refresh_member_own_inbreeding()
	if _game_auto_should_yield():
		await get_tree().process_frame
	var allocation := _game_sync_allocations()
	var deaths: Array[String] = []
	var death_ids: Array[String] = []
	var settlement_count := 0
	for key in individual_defs.keys():
		var iid := str(key)
		var info := FitnessGameRules.ensure_member_state(individual_defs[iid] as Dictionary)
		if not bool(info.get("alive", true)):
			individual_defs[iid] = info
			continue
		var own_inbreeding := _game_member_own_inbreeding(iid)
		var member_survival_allocation := allocation.y if iid == population_protagonist_id else 35.0
		var resource_shortfall := _game_apply_resource_upkeep(info)
		info["resource_shortfall"] = resource_shortfall
		for _year in range(year_count):
			info["age"] = int(info.get("age", 0)) + 1
			var survival_probability := _game_yearly_survival_probability(info, own_inbreeding, member_survival_allocation)
			if randf() > survival_probability:
				info["alive"] = false
				info["health"] = 0.0
				deaths.append(str(info.get("name", iid)))
				death_ids.append(iid)
				break
			var maintenance := _game_health_maintenance_loss(own_inbreeding)
			info["health"] = clampf(float(info.get("health", 1.0)) - maintenance - resource_shortfall * 0.055 + member_survival_allocation * 0.0012, 0.05, 1.0)
		individual_defs[iid] = info
		settlement_count += 1
		if settlement_count % 10 == 0:
			if not (await _game_auto_wait_if_paused()):
				game_turn_resolving = false
				_refresh_game_ui()
				return
			if _game_auto_should_yield():
				await get_tree().process_frame
	var inheritance_matrix := _build_additive_relationship_matrix() if not death_ids.is_empty() else {}
	if _game_auto_should_yield():
		await get_tree().process_frame
	for deceased_id in death_ids:
		if not (await _game_auto_wait_if_paused()):
			game_turn_resolving = false
			_refresh_game_ui()
			return
		_game_distribute_inherited_resources(deceased_id, inheritance_matrix)
		if _game_auto_should_yield():
			await get_tree().process_frame
	var average_inbreeding := _game_average_inbreeding()
	var crisis_probability := _game_crisis_probability(average_inbreeding)
	if randf() < crisis_probability:
		var affected := 0
		var crisis_count := 0
		for key in individual_defs.keys():
			var iid := str(key)
			var info := individual_defs[iid] as Dictionary
			if not bool(info.get("alive", true)):
				continue
			info["health"] = clampf(float(info.get("health", 1.0)) - 0.12, 0.05, 1.0)
			info["fertility"] = clampf(float(info.get("fertility", 1.0)) - 0.1, 0.1, 1.0)
			individual_defs[iid] = info
			affected += 1
			crisis_count += 1
			if crisis_count % 10 == 0:
				if not (await _game_auto_wait_if_paused()):
					game_turn_resolving = false
					_refresh_game_ui()
					return
				if _game_auto_should_yield():
					await get_tree().process_frame
		_game_log_event("Inbreeding crisis: health and fertility down for %d living individuals." % affected)
	var environment_multiplier := randf_range(0.92, 1.08)
	var environment_roll := randf()
	if environment_roll < 0.12:
		environment_multiplier *= 0.62
		_game_log_event("Famine year: environmental resource input dropped sharply.")
	elif environment_roll > 0.9:
		environment_multiplier *= 1.38
		_game_log_event("Bumper year: environmental resource input rose significantly.")
	elif environment_roll > 0.72:
		var sick_count := 0
		var disease_count := 0
		for key in individual_defs.keys():
			var iid := str(key)
			var info := individual_defs[iid] as Dictionary
			if not bool(info.get("alive", true)) or randf() > 0.35:
				continue
			info["health"] = clampf(float(info.get("health", 1.0)) - 0.1, 0.05, 1.0)
			individual_defs[iid] = info
			sick_count += 1
			disease_count += 1
			if disease_count % 10 == 0:
				if not (await _game_auto_wait_if_paused()):
					game_turn_resolving = false
					_refresh_game_ui()
					return
				if _game_auto_should_yield():
					await get_tree().process_frame
		if sick_count > 0:
			_game_log_event("Disease outbreak: health down for %d individuals." % sick_count)
	var inherited_action_points := mini(
		int(game_state.get("action_points", 0)),
		FitnessGameRules.MAX_CARRIED_ACTION_POINTS
	)
	game_state["turn"] = int(game_state.get("turn", 1)) + 1
	game_state["action_points"] = inherited_action_points + FitnessGameRules.DEFAULT_ACTION_POINTS
	var resource_report := _game_distribute_turn_resource_income(environment_multiplier * _game_resource_income_multiplier_for_research(), allocation.x)
	if _game_auto_should_yield():
		await get_tree().process_frame
	game_state["energy"] = _game_player_energy()
	if deaths.is_empty():
		_game_log_event("Population survived %d years with no deaths; pool %s/%s, per-capita base %s; current body resources restored to %s; carried %d AP plus %d new, total %d." % [
			year_count,
			FitnessGameRules.format_number(float(resource_report.get("total_pool", 0.0))),
			FitnessGameRules.format_number(float(resource_report.get("uncapped_pool", 0.0))),
			FitnessGameRules.format_number(float(resource_report.get("base_share", 0.0))),
			FitnessGameRules.format_number(float(game_state["energy"])),
			inherited_action_points,
			FitnessGameRules.DEFAULT_ACTION_POINTS,
			int(game_state["action_points"]),
		])
	else:
		_game_log_event("Over %d years %s died; pool %s/%s, per-capita base %s; current body resources restored to %s; carried %d AP plus %d new, total %d." % [
			year_count,
			", ".join(PackedStringArray(deaths)),
			FitnessGameRules.format_number(float(resource_report.get("total_pool", 0.0))),
			FitnessGameRules.format_number(float(resource_report.get("uncapped_pool", 0.0))),
			FitnessGameRules.format_number(float(resource_report.get("base_share", 0.0))),
			FitnessGameRules.format_number(float(game_state["energy"])),
			inherited_action_points,
			FitnessGameRules.DEFAULT_ACTION_POINTS,
			int(game_state["action_points"]),
		])
	_game_commit_turn_test_progress()
	_game_update_objectives()
	_game_check_end_conditions()
	game_turn_resolving = false
	_refresh_population_tree_ui()
	if _game_auto_should_yield():
		await get_tree().process_frame
	_save_population_state_to_disk_for_auto_turn()
	_game_auto_note_system_elapsed(float(Time.get_ticks_msec() - system_started_ms))


func _game_commit_turn_test_progress() -> void:
	for action_name in ["help", "outsider", "reproduction", "transfer"]:
		var pending_key: String = "pending_" + action_name
		var tested_key: String = "tested_" + action_name
		if bool(game_state.get(pending_key, false)):
			game_state[tested_key] = true
			game_state[pending_key] = false


func _game_check_end_conditions() -> void:
	if population_protagonist_id.is_empty() or not individual_defs.has(population_protagonist_id):
		return
	if bool(game_state.get("victory", false)):
		game_state["game_over"] = false
		return
	var consciousness_alive := bool((individual_defs[population_protagonist_id] as Dictionary).get("alive", true))
	if not consciousness_alive:
		var continuation_body := _game_find_alive_consciousness_body(population_protagonist_id)
		if not continuation_body.is_empty():
			var old_name := _game_member_name(population_protagonist_id)
			population_protagonist_id = continuation_body
			population_selected_id = continuation_body
			game_state["energy"] = _game_player_energy()
			_game_log_event("%s's body died; consciousness network continues in %s." % [old_name, _game_member_name(continuation_body)])
			_refresh_population_editor_options()
			return
	if not consciousness_alive or int(game_state.get("turn", 1)) > int(game_state.get("max_turns", FitnessGameRules.DEFAULT_MAX_TURNS)):
		game_state["game_over"] = true
		game_state["victory"] = false
		_game_log_event("Current body died with no continuation body, or objectives not met in time.")


func _game_find_alive_consciousness_body(dead_body_id: String) -> String:
	if not game_consciousness_enabled:
		return ""
	if dead_body_id.is_empty() or not individual_defs.has(dead_body_id):
		return ""
	var dead_body := individual_defs[dead_body_id] as Dictionary
	var faction_id := str(dead_body.get("controller_faction_id", dead_body_id))
	var best_id := ""
	var best_score := -INF
	for key in individual_defs.keys():
		var iid := str(key)
		if iid == dead_body_id:
			continue
		var info := individual_defs[iid] as Dictionary
		if not bool(info.get("alive", true)) or str(info.get("controller_faction_id", iid)) != faction_id:
			continue
		var age := float(info.get("age", 0))
		var score := float(info.get("health", 1.0)) * 2.0 + float(info.get("fertility", 1.0)) + float(info.get("energy", 0.0)) / 100.0 - age / 100.0
		if score > best_score:
			best_score = score
			best_id = iid
	return best_id


func _population_shift_all_generations(delta: int) -> void:
	if delta == 0:
		return
	for iid_key in individual_defs.keys():
		var iid := str(iid_key)
		var info := individual_defs[iid] as Dictionary
		info["generation"] = maxi(1, int(info.get("generation", 1)) + delta)
		individual_defs[iid] = info


func _population_default_name(generation: int, order: int) -> String:
	return PopulationLayoutUtils.population_default_name(generation, order, Callable(self, "_roman_generation"))


func _population_selected_option_value(opt: OptionButton) -> String:
	if opt == null or opt.get_selected() < 0:
		return ""
	return str(opt.get_item_metadata(opt.get_selected()))


func _set_option_by_value(opt: OptionButton, target: String) -> void:
	if opt == null:
		return
	for i in range(opt.get_item_count()):
		if str(opt.get_item_metadata(i)) == target:
			opt.select(i)
			return
	if opt.get_item_count() > 0:
		opt.select(0)


func _refresh_population_editor_options() -> void:
	if population_father_opt != null:
		population_father_opt.clear()
		population_father_opt.add_item("Paternal: none")
		population_father_opt.set_item_metadata(0, "")
	if population_mother_opt != null:
		population_mother_opt.clear()
		population_mother_opt.add_item("Maternal: none")
		population_mother_opt.set_item_metadata(0, "")
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var iid := str(info.get("id", ""))
		if iid.is_empty():
			continue
		if population_father_opt != null:
			population_father_opt.add_item("Paternal candidate: " + str(info.get("name", iid)))
			population_father_opt.set_item_metadata(population_father_opt.get_item_count() - 1, iid)
		if population_mother_opt != null:
			population_mother_opt.add_item("Maternal candidate: " + str(info.get("name", iid)))
			population_mother_opt.set_item_metadata(population_mother_opt.get_item_count() - 1, iid)
	if individual_defs.has(population_selected_id):
		var info := individual_defs[population_selected_id] as Dictionary
		if population_name_edit != null:
			population_name_edit.text = str(info.get("name", population_selected_id))
		_set_option_by_value(population_sex_opt, str(info.get("sex", "U")))
		_set_option_by_value(population_generation_opt, str(int(info.get("generation", 1))))
		if population_age_spin != null:
			population_age_spin.set_value_no_signal(float(info.get("age", 0)))
		if population_father_opt != null:
			_set_option_by_value(population_father_opt, str(info.get("father", "")))
		if population_mother_opt != null:
			_set_option_by_value(population_mother_opt, str(info.get("mother", "")))


func _individual_node_style(info: Dictionary, selected: bool, current: bool, hover: bool) -> StyleBoxFlat:
	var sex := str(info.get("sex", "U"))
	var base := Color(0.16, 0.34, 0.64, 0.97)
	if sex == "F":
		base = Color(0.67, 0.27, 0.48, 0.97)
	elif sex != "M":
		base = Color(0.38, 0.34, 0.48, 0.97)
	if not bool(info.get("alive", true)):
		base = base.darkened(0.42)
	if hover:
		base = base.lightened(0.12)
	var inbreeding := float(info.get("_visual_inbreeding", 0.0))
	var border := Color(0.42, 0.72, 0.98, 0.98)
	if inbreeding >= 0.2:
		border = Color(0.96, 0.20, 0.18, 1.0)
	elif inbreeding >= 0.1:
		border = Color(0.98, 0.52, 0.14, 1.0)
	elif inbreeding >= 0.03:
		border = Color(0.94, 0.78, 0.20, 1.0)
	if not bool(info.get("alive", true)):
		border = Color(0.46, 0.46, 0.50, 0.9)
	var corner := 10 if sex == "M" else 36
	var style := _S(base, border, 3 if inbreeding >= 0.1 else 2, corner)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 38.0
	style.content_margin_bottom = 60.0
	return style


func _add_individual_outer_frame(node: Button, sex: String, frame_name: String, color: Color, expansion: float, glow: bool = false) -> void:
	var frame := Panel.new()
	frame.name = frame_name
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.show_behind_parent = true
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = -expansion
	frame.offset_top = -expansion
	frame.offset_right = expansion
	frame.offset_bottom = expansion
	var corner := roundi((16.0 if sex == "M" else 44.0) + expansion * 0.55)
	var frame_style := _S(Color(0.0, 0.0, 0.0, 0.0), color, 6, corner)
	if glow:
		frame_style.shadow_color = Color(color.r, color.g, color.b, 0.62)
		frame_style.shadow_size = 8
	frame.add_theme_stylebox_override("panel", frame_style)
	node.add_child(frame)


func _add_protagonist_frame(node: Button, sex: String) -> void:
	_add_individual_outer_frame(node, sex, "ProtagonistFrame", Color(0.96, 0.12, 0.10, 1.0), 11.0, true)


func _add_selection_frame(node: Button, sex: String, outside_protagonist: bool) -> void:
	var expansion := 23.0 if outside_protagonist else 11.0
	_add_individual_outer_frame(node, sex, "SelectionFrame", Color(1.0, 0.86, 0.12, 1.0), expansion)


func _add_consciousness_faction_frame(node: Button, sex: String, color_hex: String) -> void:
	if color_hex.is_empty():
		return
	var color := Color.html(color_hex)
	_add_individual_outer_frame(node, sex, "ConsciousnessFactionFrame", color, 35.0, true)


func _individual_age_stage(info: Dictionary) -> String:
	if not bool(info.get("alive", true)):
		return "Dead"
	var age := int(info.get("age", 0))
	if age < 16:
		return "Juvenile %dy" % age
	if age <= 48:
		return "Fertile %dy" % age
	if age <= 70:
		return "Middle-aged %dy" % age
	return "Elder %dy" % age


func _individual_death_risk_label(info: Dictionary, inbreeding: float) -> String:
	if not bool(info.get("alive", true)):
		return "Dead"
	var survival_allocation := float(game_state.get("survival_allocation", 35.0))
	var death_probability := _game_yearly_death_probability(info, inbreeding, survival_allocation)
	var risk_level := "Safe"
	if death_probability >= 0.08:
		risk_level = "Critical"
	elif death_probability >= 0.02:
		risk_level = "Danger"
	elif death_probability >= 0.005:
		risk_level = "Caution"
	return "%s %s%%" % [risk_level, FitnessGameRules.format_number(death_probability * 100.0)]


func _population_tree_pos_from_global(global_pos: Vector2) -> Vector2:
	if population_tree_view == null:
		return global_pos
	return population_tree_view.get_global_transform_with_canvas().affine_inverse() * global_pos


func _population_node_anchor(iid: String, side: String) -> Vector2:
	var node_pos := Vector2.ZERO
	var sz := Vector2(roundi(POPULATION_NODE_WIDTH * ui_scale), roundi(POPULATION_NODE_HEIGHT * ui_scale))
	if population_node_buttons.has(iid):
		var node := population_node_buttons[iid] as Button
		if node != null:
			node_pos = node.position
			sz = node.custom_minimum_size
	elif individual_defs.has(iid):
		var info := individual_defs[iid] as Dictionary
		node_pos = Vector2(
			roundi(float(info.get("x", 220.0)) * ui_scale),
			roundi(float(info.get("y", 90.0)) * ui_scale)
		)
	else:
		return Vector2.ZERO
	if side == "left":
		return node_pos + Vector2(-POPULATION_DOT_RADIUS, sz.y * 0.5)
	if side == "right":
		return node_pos + Vector2(sz.x + POPULATION_DOT_RADIUS, sz.y * 0.5)
	if side == "top":
		return node_pos + Vector2(sz.x * 0.5, 0.0)
	return node_pos + Vector2(sz.x * 0.5, sz.y)


func _population_all_dot_points() -> Array:
	var pts: Array = []
	for iid_key in population_node_buttons.keys():
		var iid := str(iid_key)
		pts.append(_population_node_anchor(iid, "left"))
		pts.append(_population_node_anchor(iid, "right"))
	return pts


func _population_find_dot_target(tree_pos: Vector2, exclude_id: String = "", capture_radius: float = 48.0) -> Dictionary:
	var best: Dictionary = {}
	var best_d := capture_radius
	for iid_key in population_node_buttons.keys():
		var iid := str(iid_key)
		if iid == exclude_id:
			continue
		for side in ["left", "right"]:
			var pt := _population_node_anchor(iid, side)
			var d := tree_pos.distance_to(pt)
			if d <= best_d:
				best_d = d
				best = {"id": iid, "side": side, "point": pt}
	return best


func _population_distance_to_segment(point: Vector2, a: Vector2, b: Vector2) -> float:
	return PopulationLayoutUtils.population_distance_to_segment(point, a, b)


func _population_pair_roles(id_a: String, id_b: String) -> Dictionary:
	var sex_a := "U"
	var sex_b := "U"
	if individual_defs.has(id_a):
		sex_a = str((individual_defs[id_a] as Dictionary).get("sex", "U"))
	if individual_defs.has(id_b):
		sex_b = str((individual_defs[id_b] as Dictionary).get("sex", "U"))
	var father := id_a
	var mother := id_b
	if sex_a == "F" and sex_b == "M":
		father = id_b
		mother = id_a
	elif sex_a == "M" and sex_b == "F":
		father = id_a
		mother = id_b
	elif sex_a == "F" and sex_b != "F":
		father = id_b
		mother = id_a
	elif sex_b == "F" and sex_a != "F":
		father = id_a
		mother = id_b
	return {"father": father, "mother": mother}


func _population_family_key(father_id: String, mother_id: String) -> String:
	return father_id + "|" + mother_id


func _population_make_family_guide(father_id: String, mother_id: String) -> Dictionary:
	var has_father := not father_id.is_empty() and population_node_buttons.has(father_id)
	var has_mother := not mother_id.is_empty() and population_node_buttons.has(mother_id)
	if not has_father and not has_mother:
		return {}
	var couple_left := Vector2.ZERO
	var couple_right := Vector2.ZERO
	var parent_mid := Vector2.ZERO
	if has_father and has_mother:
		var father_center := _population_node_anchor(father_id, "top") + Vector2(0.0, POPULATION_NODE_HALF_HEIGHT)
		var mother_center := _population_node_anchor(mother_id, "top") + Vector2(0.0, POPULATION_NODE_HALF_HEIGHT)
		var left_id := father_id
		var right_id := mother_id
		if father_center.x > mother_center.x:
			left_id = mother_id
			right_id = father_id
		couple_left = _population_node_anchor(left_id, "right")
		couple_right = _population_node_anchor(right_id, "left")
		parent_mid = (couple_left + couple_right) * 0.5
	elif has_father:
		parent_mid = _population_node_anchor(father_id, "bottom")
	else:
		parent_mid = _population_node_anchor(mother_id, "bottom")
	var child_tops: Array = []
	for info_item in individual_defs.values():
		var child := info_item as Dictionary
		if str(child.get("father", "")) != father_id or str(child.get("mother", "")) != mother_id:
			continue
		var child_id := str(child.get("id", ""))
		if child_id.is_empty() or not population_node_buttons.has(child_id):
			continue
		var top_pt := _population_node_anchor(child_id, "top")
		if top_pt != Vector2.ZERO:
			child_tops.append(top_pt)
	var sibling_y := parent_mid.y + 142.0
	var existing_x1 := parent_mid.x
	var existing_x2 := parent_mid.x
	if not child_tops.is_empty():
		sibling_y = _population_family_sibling_y(parent_mid, child_tops, father_id, mother_id)
		for top_pt_item in child_tops:
			var top_pt := top_pt_item as Vector2
			existing_x1 = minf(existing_x1, top_pt.x)
			existing_x2 = maxf(existing_x2, top_pt.x)
	var endpoint_extension := 120.0
	var x1 := existing_x1 - endpoint_extension
	var x2 := existing_x2 + endpoint_extension
	return {
		"father": father_id,
		"mother": mother_id,
		"couple_left": couple_left,
		"couple_right": couple_right,
		"parent_mid": parent_mid,
		"trunk": Vector2(parent_mid.x, sibling_y),
		"y": sibling_y,
		"x1": x1,
		"x2": x2,
		"existing_x1": existing_x1,
		"existing_x2": existing_x2,
		"has_children": not child_tops.is_empty(),
		"left_used": false,
		"right_used": false,
		"show_sib": true
	}


func _population_ensure_family_guide(father_id: String, mother_id: String) -> String:
	var key := _population_family_key(father_id, mother_id)
	if not population_manual_family_guides.has(key):
		var guide := _population_make_family_guide(father_id, mother_id)
		if not guide.is_empty():
			population_manual_family_guides[key] = guide
	else:
		var guide := population_manual_family_guides[key] as Dictionary
		guide["show_sib"] = true
		population_manual_family_guides[key] = guide
	_population_update_family_guide_by_children(key)
	return key


func _population_update_family_guide_by_children(family_key: String) -> void:
	if family_key.is_empty() or not population_manual_family_guides.has(family_key):
		return
	var guide := population_manual_family_guides[family_key] as Dictionary
	var father_id := str(guide.get("father", ""))
	var mother_id := str(guide.get("mother", ""))
	var refreshed := _population_make_family_guide(father_id, mother_id)
	if refreshed.is_empty():
		return
	for field in [
		"couple_left",
		"couple_right",
		"parent_mid",
		"trunk",
		"y",
		"x1",
		"x2",
		"existing_x1",
		"existing_x2",
		"has_children",
	]:
		guide[field] = refreshed.get(field)
	guide["left_used"] = false
	guide["right_used"] = false
	guide["show_sib"] = true
	population_manual_family_guides[family_key] = guide


func _population_begin_link_drag(source_id: String, source_side: String, source_point: Vector2) -> void:
	population_link_dragging = true
	population_link_source_id = source_id
	population_link_source_side = source_side
	population_link_mouse_tree_pos = source_point
	_update_population_editor_overlay()


func _population_finish_link_drag(tree_pos: Vector2) -> void:
	var source_id := population_link_source_id
	population_link_dragging = false
	population_link_source_id = ""
	population_link_source_side = ""
	if source_id.is_empty():
		_update_population_editor_overlay()
		return
	var target := _population_find_dot_target(tree_pos, source_id, population_link_snap_radius)
	if target.is_empty():
		_update_population_editor_overlay()
		return
	var target_id := str(target.get("id", ""))
	if target_id.is_empty() or target_id == source_id:
		_update_population_editor_overlay()
		return
	var roles := _population_pair_roles(source_id, target_id)
	var father_id := str(roles.get("father", ""))
	var mother_id := str(roles.get("mother", ""))
	population_manual_active_family_key = _population_ensure_family_guide(father_id, mother_id)
	_update_population_editor_overlay()


func _population_try_begin_child_spawn(tree_pos: Vector2) -> bool:
	var best_key := ""
	var best_side := ""
	var best_d := 72.0
	for key_item in population_manual_family_guides.keys():
		var key := str(key_item)
		_population_update_family_guide_by_children(key)
		if not population_manual_family_guides.has(key):
			continue
		var guide := population_manual_family_guides[key] as Dictionary
		if not bool(guide.get("show_sib", true)):
			continue
		var y := float(guide.get("y", 0.0))
		var left_pt := Vector2(float(guide.get("x1", 0.0)), y)
		var right_pt := Vector2(float(guide.get("x2", 0.0)), y)
		if not bool(guide.get("left_used", false)):
			var dl := tree_pos.distance_to(left_pt)
			if dl <= best_d:
				best_d = dl
				best_key = key
				best_side = "left"
		if not bool(guide.get("right_used", false)):
			var dr := tree_pos.distance_to(right_pt)
			if dr <= best_d:
				best_d = dr
				best_key = key
				best_side = "right"
	if best_key.is_empty():
		return false
	if not _game_structure_action_available(2):
		if population_status_lbl != null:
			population_status_lbl.text = "Creating child costs 2 AP; advance turn to restore AP."
		return true
	population_manual_active_family_key = best_key
	population_child_spawn_dragging = true
	population_child_spawn_family_key = best_key
	population_child_spawn_side = best_side
	population_child_spawn_mouse_tree_pos = tree_pos
	_update_population_editor_overlay()
	return true


func _population_try_activate_family_from_line(tree_pos: Vector2) -> bool:
	var threshold := 16.0
	for fam_item in _collect_family_groups().values():
		var fam := fam_item as Dictionary
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		if father_id.is_empty() and mother_id.is_empty():
			continue
		var guide := _population_make_family_guide(father_id, mother_id)
		if guide.is_empty():
			continue
		var parent_mid := guide.get("parent_mid", Vector2.ZERO) as Vector2
		var y := float(guide.get("y", parent_mid.y + 142.0))
		var couple_left := guide.get("couple_left", Vector2.ZERO) as Vector2
		var couple_right := guide.get("couple_right", Vector2.ZERO) as Vector2
		var x1 := float(guide.get("existing_x1", parent_mid.x))
		var x2 := float(guide.get("existing_x2", parent_mid.x))
		var hit := false
		if (couple_left != Vector2.ZERO or couple_right != Vector2.ZERO) and _population_distance_to_segment(tree_pos, couple_left, couple_right) <= threshold:
			hit = true
		if not hit and _population_distance_to_segment(tree_pos, parent_mid, Vector2(parent_mid.x, y)) <= threshold:
			hit = true
		if not hit and _population_distance_to_segment(tree_pos, Vector2(x1, y), Vector2(x2, y)) <= threshold:
			hit = true
		if not hit:
			continue
		population_manual_active_family_key = _population_ensure_family_guide(father_id, mother_id)
		_update_population_editor_overlay()
		return true
	return false


func _population_create_child_for_family(family_key: String, tree_pos: Vector2, spawn_side: String) -> void:
	if family_key.is_empty() or not population_manual_family_guides.has(family_key):
		return
	if not _game_spend_structure_action(2, "manual child creation"):
		return
	var guide := population_manual_family_guides[family_key] as Dictionary
	var father_id := str(guide.get("father", ""))
	var mother_id := str(guide.get("mother", ""))
	var generation := 1
	if not father_id.is_empty() and individual_defs.has(father_id):
		generation = maxi(generation, int((individual_defs[father_id] as Dictionary).get("generation", 1)) + 1)
	if not mother_id.is_empty() and individual_defs.has(mother_id):
		generation = maxi(generation, int((individual_defs[mother_id] as Dictionary).get("generation", 1)) + 1)
	var order := 1
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		if int(info.get("generation", 1)) == generation:
			order = maxi(order, int(info.get("order", 1)) + 1)
	var spawn_x := tree_pos.x
	if spawn_side == "left":
		spawn_x = float(guide.get("x1", spawn_x))
	elif spawn_side == "right":
		spawn_x = float(guide.get("x2", spawn_x))
	var iid := _next_individual_id()
	var child_sex := "M" if (order % 2) == 1 else "F"
	var child_name := _population_default_name(generation, order)
	var matrix := _build_additive_relationship_matrix()
	var child_inbreeding := clampf(_relationship_matrix_get(matrix, father_id, mother_id) * 0.5, 0.0, 1.0)
	var father := individual_defs[father_id] as Dictionary
	var mother := individual_defs[mother_id] as Dictionary
	var birth_profile := _game_inherited_birth_body_profile(father, mother, child_inbreeding)
	individual_defs[iid] = FitnessGameRules.ensure_member_state({
		"id": iid,
		"name": child_name,
		"sex": child_sex,
		"generation": generation,
		"order": order,
		"father": father_id,
		"mother": mother_id,
		"x": clampf((spawn_x - POPULATION_NODE_HALF_WIDTH) / ui_scale, 20.0, 3200.0),
		"y": clampf(tree_pos.y / ui_scale, 20.0, 1800.0),
		"age": 0,
		"health": float(birth_profile["health"]),
		"fertility": float(birth_profile["fertility"]),
		"energy": float(birth_profile["energy"]),
		"born_turn": int(game_state.get("turn", 1)),
		"own_inbreeding": child_inbreeding,
		"strategy_gene": birth_profile["strategy_gene"],
	}, 0)
	game_member_inbreeding_dirty = true
	population_selected_id = iid
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_population_update_family_guide_by_children(family_key)
	_game_update_objectives()
	_game_check_end_conditions()
	_update_population_editor_overlay()
	_save_population_state_to_disk()


func _population_finish_child_spawn(tree_pos: Vector2) -> void:
	var key := population_child_spawn_family_key
	var side := population_child_spawn_side
	population_child_spawn_dragging = false
	population_child_spawn_family_key = ""
	population_child_spawn_side = ""
	if not key.is_empty():
		_population_create_child_for_family(key, tree_pos, side)
	_update_population_editor_overlay()


func _population_finish_manual_drawing(clear_active_family: bool = true) -> void:
	population_link_dragging = false
	population_link_source_id = ""
	population_link_source_side = ""
	population_child_spawn_dragging = false
	population_child_spawn_family_key = ""
	population_child_spawn_side = ""
	if clear_active_family:
		population_manual_active_family_key = ""
	_update_population_editor_overlay()


func _update_population_editor_overlay() -> void:
	if population_tree_view == null:
		return
	var editing_active := population_link_dragging or population_child_spawn_dragging or not population_manual_active_family_key.is_empty()
	var dots: Array = _population_all_dot_points() if population_link_dragging else []
	var guides: Array = []
	if editing_active and not population_manual_active_family_key.is_empty() and population_manual_family_guides.has(population_manual_active_family_key):
		_population_update_family_guide_by_children(population_manual_active_family_key)
		guides.append((population_manual_family_guides[population_manual_active_family_key] as Dictionary).duplicate(true))
	var preview_active := population_link_dragging and not population_link_source_id.is_empty()
	var preview_from := Vector2.ZERO
	if preview_active:
		preview_from = _population_node_anchor(population_link_source_id, population_link_source_side)
	var child_preview_active := population_child_spawn_dragging and not population_child_spawn_family_key.is_empty() and population_manual_family_guides.has(population_child_spawn_family_key)
	var child_preview_from := Vector2.ZERO
	if child_preview_active:
		var child_guide := population_manual_family_guides[population_child_spawn_family_key] as Dictionary
		var y := float(child_guide.get("y", 0.0))
		child_preview_from = Vector2(float(child_guide.get("x1", 0.0)), y) if population_child_spawn_side == "left" else Vector2(float(child_guide.get("x2", 0.0)), y)
	population_tree_view.set_editor_overlay(
		dots,
		preview_active,
		preview_active,
		preview_from,
		population_link_mouse_tree_pos,
		guides,
		child_preview_active,
		child_preview_from,
		population_child_spawn_mouse_tree_pos
	)


func _population_gene_contribution_links() -> Array:
	var result: Array = []
	if not game_gene_shares_enabled:
		return result
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var child_id := str(info.get("id", ""))
		if child_id.is_empty():
			continue
		var contributions := info.get("gene_contributions", []) as Array
		for item in contributions:
			var contribution := item as Dictionary
			var from_id := str(contribution.get("id", contribution.get("from", "")))
			if from_id.is_empty() or not individual_defs.has(from_id):
				continue
			var share := float(contribution.get("share", 0.0))
			if share <= 0.0:
				continue
			result.append({
				"from": from_id,
				"to": child_id,
				"share": share,
				"label": str(contribution.get("label", "")),
			})
	return result


func _refresh_population_tree_ui() -> void:
	if technology_comparison_simulation_mode:
		return
	if population_tree_view == null:
		return
	if game_defer_population_tree_refresh:
		game_population_tree_refresh_pending = true
		return
	if not population_coefficient_mode.is_empty():
		_refresh_population_coefficient_values()
	if not population_view_mode.is_empty():
		_refresh_population_view_values()
	_refresh_strategy_plane_view()
	if game_member_inbreeding_dirty:
		_game_refresh_member_own_inbreeding()
	_game_sync_consciousness_faction_colors()
	for ch in population_tree_view.get_children():
		ch.queue_free()
	population_node_buttons.clear()
	var centers: Dictionary = {}
	var links: Array = []
	var anchors_map: Dictionary = {}
	var family_groups: Dictionary = {}
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var iid := str(info.get("id", ""))
		if iid.is_empty():
			continue
		var generation := int(info.get("generation", 1))
		var order := int(info.get("order", 1))
		var auto_code := _population_member_code(generation, order)
		var current_name := str(info.get("name", "")).strip_edges()
		if current_name.is_empty() or _population_is_legacy_generated_name(current_name) or _population_is_generated_code_name(current_name):
			info["name"] = auto_code
			individual_defs[iid] = info
		if not info.has("x") or not info.has("y"):
			var fallback := _default_tree_position(generation, order)
			info["x"] = fallback.x
			info["y"] = fallback.y
			individual_defs[iid] = info
		var own_inbreeding := _game_member_own_inbreeding(iid)
		var risk_text := _individual_death_risk_label(info, own_inbreeding)
		var visual_info := info.duplicate()
		visual_info["_visual_inbreeding"] = own_inbreeding
		var faction_id := str(info.get("controller_faction_id", iid))
		var faction_color := str(info.get("controller_faction_color", ""))
		var faction_label := "Protagonist" if faction_id == _population_protagonist_consciousness_faction_id() else _game_member_name(faction_id)
		var faction_text := "Consciousness display OFF" if not game_consciousness_enabled else ("Native consciousness" if not _population_member_has_active_consciousness_faction(iid, info) else "Consciousness source: " + faction_label)
		var node := Button.new()
		node.name = iid
		node.text = _population_node_title(info, iid)
		node.tooltip_text = "%s | %s | health %s%% | fertility %s%% | inbreeding F=%s | death risk: %s | %s" % [
			str(info.get("name", iid)),
			_individual_age_stage(info),
			FitnessGameRules.format_number(float(info.get("health", 1.0)) * 100.0),
			FitnessGameRules.format_number(float(info.get("fertility", 1.0)) * 100.0),
			FitnessGameRules.format_number(own_inbreeding),
			risk_text,
			faction_text,
		]
		node.focus_mode = Control.FOCUS_NONE
		node.custom_minimum_size = Vector2(roundi(POPULATION_NODE_WIDTH * ui_scale), roundi(POPULATION_NODE_HEIGHT * ui_scale))
		node.position = Vector2(roundi(float(info.get("x", 220.0)) * ui_scale), roundi(float(info.get("y", 90.0)) * ui_scale))
		_fs(node, 14.0)
		node.add_theme_stylebox_override("normal", _individual_node_style(visual_info, iid == population_selected_id, iid == population_protagonist_id, false))
		node.add_theme_stylebox_override("hover", _individual_node_style(visual_info, iid == population_selected_id, iid == population_protagonist_id, true))
		node.gui_input.connect(_on_population_node_gui_input.bind(iid))
		population_tree_view.add_child(node)
		var node_sex := str(info.get("sex", "U"))
		if game_consciousness_enabled:
			if population_view_mode.has("all_consciousness") and _population_member_has_active_consciousness_faction(iid, info):
				_add_individual_outer_frame(node, node_sex, "ConsciousnessViewFrame", _population_consciousness_view_color(iid, info), 35.0, true)
			elif not faction_color.is_empty():
				_add_consciousness_faction_frame(node, node_sex, faction_color)
			if population_view_mode.has("own_consciousness") and _population_is_in_protagonist_consciousness(iid) and iid != population_protagonist_id:
				_add_individual_outer_frame(node, node_sex, "OwnConsciousnessFrame", Color(0.96, 0.12, 0.10, 1.0), 35.0, true)
		if iid == population_protagonist_id:
			_add_protagonist_frame(node, node_sex)
		if iid == game_npc_active_id:
			_add_individual_outer_frame(node, node_sex, "NpcActorFrame", Color(0.12, 0.92, 0.98, 1.0), 17.0, true)
		elif iid == game_npc_active_target_id:
			_add_individual_outer_frame(node, node_sex, "NpcTargetFrame", Color(0.72, 0.42, 1.0, 1.0), 17.0, true)
		var status_overlay := IndividualStatusOverlay.new()
		status_overlay.configure(
			float(info.get("health", 1.0)),
			float(info.get("fertility", 1.0)),
			_individual_age_stage(info),
			risk_text,
			bool(info.get("alive", true)),
			own_inbreeding,
			float(info.get("energy", 0.0)),
			"",
			population_view_mode.has("resource"),
			population_view_mode.has("health"),
			population_view_mode.has("fertility")
		)
		node.add_child(status_overlay)
		population_node_buttons[iid] = node
		var center_pt := node.position + node.custom_minimum_size * 0.5
		centers[iid] = center_pt
		anchors_map[iid] = {"center": center_pt, "top": node.position + Vector2(node.custom_minimum_size.x * 0.5, 0.0), "bottom": node.position + Vector2(node.custom_minimum_size.x * 0.5, node.custom_minimum_size.y), "left": node.position + Vector2(-POPULATION_DOT_RADIUS, node.custom_minimum_size.y * 0.5), "right": node.position + Vector2(node.custom_minimum_size.x + POPULATION_DOT_RADIUS, node.custom_minimum_size.y * 0.5)}
		var left_dot_center := _population_node_anchor(iid, "left")
		var right_dot_center := _population_node_anchor(iid, "right")
		var left_hot := PopulationDotHotspot.new()
		left_hot.individual_id = iid
		left_hot.side = "left"
		left_hot.custom_minimum_size = Vector2(56.0, 56.0)
		left_hot.position = left_dot_center - Vector2(28.0, 28.0)
		left_hot.z_index = 50
		left_hot.activated.connect(_on_population_dot_hotspot_activated)
		population_tree_view.add_child(left_hot)
		var right_hot := PopulationDotHotspot.new()
		right_hot.individual_id = iid
		right_hot.side = "right"
		right_hot.custom_minimum_size = Vector2(56.0, 56.0)
		right_hot.position = right_dot_center - Vector2(28.0, 28.0)
		right_hot.z_index = 50
		right_hot.activated.connect(_on_population_dot_hotspot_activated)
		population_tree_view.add_child(right_hot)
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var child_id := str(info.get("id", ""))
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		if father_id.is_empty() and mother_id.is_empty():
			continue
		var fam_key := father_id + "|" + mother_id
		if not family_groups.has(fam_key):
			family_groups[fam_key] = {"father": father_id, "mother": mother_id, "children": []}
		var fam_entry := family_groups[fam_key] as Dictionary
		var kids := fam_entry.get("children", []) as Array
		kids.append(child_id)
		fam_entry["children"] = kids
		family_groups[fam_key] = fam_entry
		if not father_id.is_empty():
			links.append({"from": father_id, "to": child_id})
		if not mother_id.is_empty():
			links.append({"from": mother_id, "to": child_id})
	var families: Array = []
	for fam_item in family_groups.values():
		var fam := (fam_item as Dictionary).duplicate(true)
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		var has_father := not father_id.is_empty() and anchors_map.has(father_id)
		var has_mother := not mother_id.is_empty() and anchors_map.has(mother_id)
		var parent_mid := Vector2.ZERO
		if has_father and has_mother:
			var father_center := (anchors_map[father_id] as Dictionary).get("center", Vector2.ZERO) as Vector2
			var mother_center := (anchors_map[mother_id] as Dictionary).get("center", Vector2.ZERO) as Vector2
			var left_id := father_id if father_center.x <= mother_center.x else mother_id
			var right_id := mother_id if left_id == father_id else father_id
			var couple_left := (anchors_map[left_id] as Dictionary).get("right", Vector2.ZERO) as Vector2
			var couple_right := (anchors_map[right_id] as Dictionary).get("left", Vector2.ZERO) as Vector2
			parent_mid = (couple_left + couple_right) * 0.5
		elif has_father:
			parent_mid = (anchors_map[father_id] as Dictionary).get("bottom", Vector2.ZERO) as Vector2
		elif has_mother:
			parent_mid = (anchors_map[mother_id] as Dictionary).get("bottom", Vector2.ZERO) as Vector2
		var child_tops: Array = []
		for child_item in fam.get("children", []) as Array:
			var child_id := str(child_item)
			if anchors_map.has(child_id):
				child_tops.append((anchors_map[child_id] as Dictionary).get("top", Vector2.ZERO) as Vector2)
		if parent_mid != Vector2.ZERO and not child_tops.is_empty():
			fam["sibling_y"] = _population_family_sibling_y(parent_mid, child_tops, father_id, mother_id)
		if not _population_large_layout_active() or _population_family_has_focus_or_alive_member(fam):
			families.append(fam)
	population_tree_view.set_graph(links, centers, families, anchors_map, {}, _population_gene_contribution_links())
	for key in population_manual_family_guides.keys():
		_population_update_family_guide_by_children(str(key))
	_update_population_editor_overlay()
	_refresh_population_fitness_panel()
	_refresh_game_ui()


func _on_population_tree_gui_input(event: InputEvent) -> void:
	if population_tree_view == null or population_viewport == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var tree_pos := _population_tree_pos_from_global(mb.global_position)
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_population_finish_manual_drawing(true)
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if _population_try_begin_child_spawn(tree_pos):
				accept_event()
				return
			if _population_try_activate_family_from_line(tree_pos):
				accept_event()
				return
		var zoom_dir := 0
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			zoom_dir = 1
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			zoom_dir = -1
		if zoom_dir == 0:
			return
		var mouse_pos := population_viewport.get_local_mouse_position()
		var before := (mouse_pos - population_view_pan) / population_view_zoom
		population_view_zoom *= 1.12 if zoom_dir > 0 else 0.892857
		population_view_zoom = clampf(population_view_zoom, 0.1, 2.8)
		population_view_pan = mouse_pos - before * population_view_zoom
		_set_population_view_transform()
		accept_event()


func _input(event: InputEvent) -> void:
	if not (population_screen != null and population_screen.visible):
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		var key := key_event.physical_keycode
		if key == KEY_NONE:
			key = key_event.keycode
		if [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_W, KEY_A, KEY_S, KEY_D].has(key):
			if _population_text_input_has_focus():
				population_pan_keys.erase(key)
				return
			population_pan_keys[key] = key_event.pressed
			accept_event()
			return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var tree_pos := _population_tree_pos_from_global(mm.global_position)
		if not population_dragging_id.is_empty():
			if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				_population_finish_node_drag()
				return
			_population_move_dragged_node(tree_pos)
			accept_event()
			return
		if population_link_dragging:
			var snap_target := _population_find_dot_target(tree_pos, population_link_source_id, population_link_snap_radius)
			if not snap_target.is_empty():
				population_link_mouse_tree_pos = snap_target.get("point", tree_pos) as Vector2
			else:
				population_link_mouse_tree_pos = tree_pos
			_update_population_editor_overlay()
			accept_event()
			return
		if population_child_spawn_dragging:
			population_child_spawn_mouse_tree_pos = tree_pos
			_update_population_editor_overlay()
			accept_event()
			return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var tree_pos := _population_tree_pos_from_global(mb.global_position)
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			if not population_dragging_id.is_empty():
				_population_finish_node_drag()
				accept_event()
				return
			if population_link_dragging:
				_population_finish_link_drag(tree_pos)
				accept_event()
				return
			if population_child_spawn_dragging:
				_population_finish_child_spawn(tree_pos)
				accept_event()
				return
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if population_link_dragging or population_child_spawn_dragging or not population_manual_active_family_key.is_empty():
				_population_finish_manual_drawing(true)
				accept_event()
				return


func _on_population_node_selected(individual_id: String) -> void:
	population_selected_id = individual_id
	if population_view_mode.has("kinship_selected"):
		_set_population_coefficient_mode(individual_id, "relationship")
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	if bool(game_state.get("started", false)) and not bool(game_state.get("ended", false)):
		_show_player_interaction_screen()


func _on_population_node_gui_input(event: InputEvent, individual_id: String) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			population_node_context_target_id = individual_id
			population_selected_id = individual_id
			_refresh_population_editor_options()
			_refresh_population_tree_ui()
			if population_node_context_menu != null:
				_population_prepare_node_context_menu(individual_id)
				population_node_context_menu.position = Vector2i(mb.global_position)
				population_node_context_menu.popup()
			accept_event()
			return
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			population_dragging_id = individual_id
			var node := population_node_buttons.get(individual_id, null) as Button
			if node != null:
				population_drag_offset = _population_tree_pos_from_global(mb.global_position) - node.position
			population_drag_moved = false
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed and population_dragging_id == individual_id:
			_population_finish_node_drag()
			accept_event()


func _population_move_dragged_node(tree_pos: Vector2) -> void:
	var individual_id := population_dragging_id
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return
	var node := population_node_buttons.get(individual_id, null) as Button
	if node == null:
		return
	var next_position := tree_pos - population_drag_offset
	if node.position.distance_to(next_position) > 0.5:
		population_drag_moved = true
	node.position = next_position
	var info := individual_defs[individual_id] as Dictionary
	info["x"] = node.position.x / ui_scale
	info["y"] = node.position.y / ui_scale
	individual_defs[individual_id] = info
	for child in population_tree_view.get_children():
		if child is PopulationDotHotspot:
			var hotspot := child as PopulationDotHotspot
			if hotspot.individual_id == individual_id:
				hotspot.position = _population_node_anchor(individual_id, hotspot.side) - Vector2(28.0, 28.0)
	_refresh_population_graph_lines_only()


func _population_finish_node_drag() -> void:
	if population_dragging_id.is_empty():
		return
	var finished_id := population_dragging_id
	var moved := population_drag_moved
	population_dragging_id = ""
	population_drag_offset = Vector2.ZERO
	if moved:
		_refresh_population_tree_ui()
		_save_population_state_to_disk()
	else:
		_on_population_node_selected(finished_id)
	population_drag_moved = false


func _population_prepare_node_context_menu(individual_id: String) -> void:
	if population_node_context_menu == null:
		return
	population_node_context_menu.clear()
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		population_node_context_menu.add_item("Rename", POPULATION_NODE_MENU_RENAME)
		return
	var info := individual_defs[individual_id] as Dictionary
	var father_id := str(info.get("father", ""))
	var mother_id := str(info.get("mother", ""))
	if father_id.is_empty() and mother_id.is_empty():
		population_node_context_menu.add_item("Create parents for this individual", POPULATION_NODE_MENU_CREATE_PARENTS)
	elif father_id.is_empty():
		population_node_context_menu.add_item("Create father for this individual", POPULATION_NODE_MENU_CREATE_FATHER)
	elif mother_id.is_empty():
		population_node_context_menu.add_item("Create mother for this individual", POPULATION_NODE_MENU_CREATE_MOTHER)
	population_node_context_menu.add_item("Create spouse for this individual", POPULATION_NODE_MENU_CREATE_SPOUSE)
	population_node_context_menu.add_separator()
	population_node_context_menu.add_item("Set as protagonist", POPULATION_NODE_MENU_SET_PROTAGONIST)
	if game_consciousness_enabled:
		population_node_context_menu.add_item("Set as consciousness copy donor", POPULATION_NODE_MENU_SET_CONSCIOUSNESS_DONOR)
		if bool(game_state.get("started", false)) and individual_id != population_protagonist_id:
			population_node_context_menu.add_item("Try consciousness transfer to this individual", POPULATION_NODE_MENU_TRANSFER_CONSCIOUSNESS)
		if bool(game_state.get("started", false)) and not population_consciousness_donor_id.is_empty() and individual_id != population_consciousness_donor_id:
			if not _game_is_blocked_single_protagonist_recipient(individual_id):
				population_node_context_menu.add_item("Copy donor consciousness to this individual", POPULATION_NODE_MENU_COPY_DONOR_CONSCIOUSNESS)
	population_node_context_menu.add_separator()
	population_node_context_menu.add_item("Calculate inbreeding from this individual", POPULATION_NODE_MENU_CALCULATE_INBREEDING)
	population_node_context_menu.add_item("Calculate kinship from this individual", POPULATION_NODE_MENU_CALCULATE_RELATIONSHIP)
	population_node_context_menu.add_separator()
	population_node_context_menu.add_item("Rename", POPULATION_NODE_MENU_RENAME)


func _on_population_dot_hotspot_activated(individual_id: String, side: String) -> void:
	if individual_id.is_empty() or side.is_empty():
		return
	_population_begin_link_drag(individual_id, side, _population_node_anchor(individual_id, side))


func _create_population_member() -> void:
	if not _game_spend_structure_action(1, "Add Individual"):
		return
	var iid := _next_individual_id()
	var sex := _population_selected_option_value(population_sex_opt)
	if sex.is_empty():
		sex = "U"
	var generation := int(_population_selected_option_value(population_generation_opt))
	if generation <= 0:
		generation = 1
	var order := 1
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		if int(info.get("generation", 1)) == generation:
			order = maxi(order, int(info.get("order", 1)) + 1)
	var nm := _population_default_name(generation, order)
	if population_name_edit != null and not population_name_edit.text.strip_edges().is_empty():
		nm = population_name_edit.text.strip_edges()
	var pos := _default_tree_position(generation, order)
	var body_profile := FitnessGameRules.random_independent_body_profile()
	individual_defs[iid] = FitnessGameRules.ensure_member_state({
		"id": iid,
		"name": nm,
		"sex": sex,
		"generation": generation,
		"order": order,
		"father": "",
		"mother": "",
		"x": pos.x,
		"y": pos.y,
		"age": FitnessGameRules.random_founder_age(),
		"health": float(body_profile["health"]),
		"fertility": float(body_profile["fertility"]),
		"energy": float(body_profile["energy"]),
		"strategy_gene": body_profile["strategy_gene"],
	})
	game_member_inbreeding_dirty = true
	population_selected_id = iid
	_auto_arrange_population_tree()


func _apply_population_member_meta() -> void:
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		return
	var info := individual_defs[population_selected_id] as Dictionary
	if population_name_edit != null and not population_name_edit.text.strip_edges().is_empty():
		info["name"] = population_name_edit.text.strip_edges()
	var sex := _population_selected_option_value(population_sex_opt)
	if not sex.is_empty():
		info["sex"] = sex
	if population_age_spin != null and not bool(game_state.get("started", false)):
		info["age"] = maxi(0, roundi(population_age_spin.value))
	var generation := int(_population_selected_option_value(population_generation_opt))
	if generation <= 0:
		generation = int(info.get("generation", 1))
	if generation != int(info.get("generation", 1)):
		var order := 1
		for item in individual_defs.values():
			var other := item as Dictionary
			if str(other.get("id", "")) == population_selected_id:
				continue
			if int(other.get("generation", 1)) == generation:
				order = maxi(order, int(other.get("order", 1)) + 1)
		info["generation"] = generation
		info["order"] = order
		var p := _default_tree_position(generation, order)
		info["x"] = p.x
		info["y"] = p.y
	individual_defs[population_selected_id] = info
	_population_reconcile_family_ages()
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _apply_population_parents() -> void:
	if population_father_opt == null or population_mother_opt == null:
		return
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		return
	var info := individual_defs[population_selected_id] as Dictionary
	var father := _population_selected_option_value(population_father_opt)
	var mother := _population_selected_option_value(population_mother_opt)
	if father == population_selected_id:
		father = ""
	if mother == population_selected_id:
		mother = ""
	if not father.is_empty() and father == mother:
		mother = ""
	if father == str(info.get("father", "")) and mother == str(info.get("mother", "")):
		return
	if not _game_spend_structure_action(1, "edit relationships"):
		return
	info["father"] = father
	info["mother"] = mother
	var gen := int(info.get("generation", 1))
	if not father.is_empty() and individual_defs.has(father):
		gen = maxi(gen, int((individual_defs[father] as Dictionary).get("generation", 1)) + 1)
	if not mother.is_empty() and individual_defs.has(mother):
		gen = maxi(gen, int((individual_defs[mother] as Dictionary).get("generation", 1)) + 1)
	info["generation"] = gen
	individual_defs[population_selected_id] = info
	_population_reconcile_family_ages()
	game_member_inbreeding_dirty = true
	_game_refresh_member_own_inbreeding()
	_auto_arrange_population_tree()


func _move_population_node(delta: Vector2) -> void:
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		return
	var info := individual_defs[population_selected_id] as Dictionary
	var x := float(info.get("x", 220.0)) + delta.x
	var y := float(info.get("y", 90.0)) + delta.y
	info["x"] = clampf(x, 20.0, 3200.0)
	info["y"] = clampf(y, 20.0, 1800.0)
	individual_defs[population_selected_id] = info
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _delete_population_member() -> void:
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		return
	if individual_defs.size() <= 1:
		return
	if not _game_spend_structure_action(1, "Delete Individual"):
		return
	var delete_id := population_selected_id
	individual_defs.erase(delete_id)
	if population_protagonist_id == delete_id:
		population_protagonist_id = ""
		population_protagonist_baseline_fitness = 0.0
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		if str(info.get("father", "")) == delete_id:
			info["father"] = ""
		if str(info.get("mother", "")) == delete_id:
			info["mother"] = ""
		individual_defs[iid] = info
	game_member_inbreeding_dirty = true
	population_selected_id = str(individual_defs.keys()[0])
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_fit_population_tree_to_viewport()
	_save_population_state_to_disk()


func _initialize_population_baseline() -> void:
	individual_defs.clear()
	game_member_inbreeding_dirty = true
	game_state = FitnessGameRules.default_state()
	population_protagonist_id = ""
	population_protagonist_baseline_fitness = 0.0
	population_consciousness_donor_id = ""
	game_gene_shares_enabled = false
	game_consciousness_enabled = false
	research_active_effect_ids.clear()
	research_progress_cycles.clear()
	_research_invalidate_effect_cache()
	_refresh_research_effect_toggle_buttons()
	population_view_mode.erase("gene_shares")
	population_view_mode.erase("own_consciousness")
	population_view_mode.erase("all_consciousness")
	population_manual_family_guides.clear()
	population_manual_active_family_key = ""
	population_link_dragging = false
	population_link_source_id = ""
	population_link_source_side = ""
	population_child_spawn_dragging = false
	population_child_spawn_family_key = ""
	population_child_spawn_side = ""
	var father_id := _next_individual_id()
	individual_defs[father_id] = FitnessGameRules.ensure_member_state(_with_independent_body_profile({"id": father_id, "name": _population_default_name(1, 1), "sex": "M", "generation": 1, "order": 1, "father": "", "mother": "", "x": 520.0, "y": 120.0, "age": 38}))
	var mother_id := _next_individual_id()
	individual_defs[mother_id] = FitnessGameRules.ensure_member_state(_with_independent_body_profile({"id": mother_id, "name": _population_default_name(1, 2), "sex": "F", "generation": 1, "order": 2, "father": "", "mother": "", "x": 820.0, "y": 120.0, "age": 36}))
	var child_id := _next_individual_id()
	var birth_profile := _game_inherited_birth_body_profile(individual_defs[father_id] as Dictionary, individual_defs[mother_id] as Dictionary, 0.0)
	individual_defs[child_id] = FitnessGameRules.ensure_member_state({"id": child_id, "name": _population_default_name(2, 1), "sex": "M", "generation": 2, "order": 1, "father": father_id, "mother": mother_id, "x": 670.0, "y": 420.0, "age": 18, "health": float(birth_profile["health"]), "fertility": float(birth_profile["fertility"]), "energy": float(birth_profile["energy"]), "strategy_gene": birth_profile["strategy_gene"]})
	current_individual_id = child_id
	population_selected_id = child_id
	# Default pedigree: 2-1 (initial child) is default protagonist.
	population_protagonist_id = child_id
	population_protagonist_baseline_fitness = 0.0
	_reset_population_view()
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_set_population_coefficient_mode(child_id, "relationship")
	_save_population_state_to_disk()
	if population_status_lbl != null:
		population_status_lbl.text = "Initialized: parents + child 2-1 (default protagonist)."
	_refresh_game_ui()


func _find_default_protagonist_id() -> String:
	# Priority: generation 2, order 1 (default name '2-1').
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		if int(info.get("generation", 0)) == 2 and int(info.get("order", 0)) == 1:
			return iid
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		if str(info.get("name", "")) == "2-1":
			return iid
	return ""


func _load_next_acceptance_scenario() -> void:
	var scenario_count := _acceptance_scenario_names().size()
	acceptance_scenario_index = (acceptance_scenario_index + 1) % scenario_count
	_load_acceptance_scenario(acceptance_scenario_index)


func _acceptance_scenario_names() -> Array[String]:
	return [
		"Bloodline Mapping Scenario",
		"Pairing Calculation Scenario",
		"Inbreeding Crisis Scenario",
		"Consciousness Faction Scenario",
		"Resource Pressure Scenario",
		"Gene Shareholding Demo Scenario",
	]


func _show_acceptance_scenario_menu(anchor: Control) -> void:
	if acceptance_scenario_menu == null or anchor == null:
		return
	acceptance_scenario_menu.clear()
	var names := _acceptance_scenario_names()
	for i in range(names.size()):
		acceptance_scenario_menu.add_item(names[i], i)
	var rect := anchor.get_global_rect()
	acceptance_scenario_menu.position = Vector2i(rect.position + Vector2(0.0, rect.size.y + 4.0))
	acceptance_scenario_menu.popup()


func _on_acceptance_scenario_menu_id_pressed(id: int) -> void:
	acceptance_scenario_index = clampi(id, 0, _acceptance_scenario_names().size() - 1)
	_load_acceptance_scenario(acceptance_scenario_index)


func _load_acceptance_scenario(index: int) -> void:
	match index:
		0:
			_load_acceptance_lineage_scenario()
		1:
			_load_acceptance_pairing_scenario()
		2:
			_load_acceptance_inbreeding_scenario()
		3:
			_load_acceptance_consciousness_scenario()
		4:
			_load_acceptance_resource_pressure_scenario()
		_:
			_load_acceptance_gene_shares_scenario()


func _acceptance_reset(started: bool = false) -> void:
	individual_defs.clear()
	game_member_inbreeding_dirty = true
	game_auto_demo_running = false
	_game_auto_reset_pause_state()
	_set_auto_demo_controls(false)
	game_state = FitnessGameRules.default_state()
	game_state["started"] = started
	game_state["ended"] = false
	game_state["game_over"] = false
	game_state["turn"] = 6 if started else 1
	game_state["unlocked_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE if started else 0
	game_state["objective_stage"] = 6 if started else 0
	game_state["action_points"] = FitnessGameRules.DEFAULT_ACTION_POINTS
	population_protagonist_id = ""
	population_protagonist_baseline_fitness = 0.0
	population_consciousness_donor_id = ""
	population_selected_id = ""
	current_individual_id = ""
	game_gene_shares_enabled = false
	game_consciousness_enabled = false
	research_active_effect_ids.clear()
	research_progress_cycles.clear()
	_research_invalidate_effect_cache()
	_refresh_research_effect_toggle_buttons()
	population_view_mode.erase("gene_shares")
	population_view_mode.erase("own_consciousness")
	population_view_mode.erase("all_consciousness")
	population_coefficient_mode = ""
	population_coefficient_base_id = ""
	population_coefficient_values.clear()
	population_manual_family_guides.clear()
	population_manual_active_family_key = ""
	population_link_dragging = false
	population_child_spawn_dragging = false


func _acceptance_member(data: Dictionary) -> String:
	var member_data := data.duplicate(true)
	var iid := str(member_data.get("id", ""))
	if iid.is_empty():
		iid = _next_individual_id()
	member_data["id"] = iid
	if not member_data.has("name"):
		member_data["name"] = iid
	if not member_data.has("sex"):
		member_data["sex"] = "U"
	if not member_data.has("generation"):
		member_data["generation"] = 1
	if not member_data.has("order"):
		member_data["order"] = 1
	if not member_data.has("father"):
		member_data["father"] = ""
	if not member_data.has("mother"):
		member_data["mother"] = ""
	if not member_data.has("x"):
		member_data["x"] = 240.0 + float(individual_defs.size()) * 320.0
	if not member_data.has("y"):
		member_data["y"] = _population_generation_row_y(int(member_data.get("generation", 1)))
	if not member_data.has("age"):
		member_data["age"] = FitnessGameRules.random_founder_age()
	if not member_data.has("health"):
		member_data["health"] = 1.0
	if not member_data.has("fertility"):
		member_data["fertility"] = 1.0
	if not member_data.has("energy"):
		member_data["energy"] = 80.0
	individual_defs[iid] = FitnessGameRules.ensure_member_state(_with_independent_body_profile(member_data))
	return iid


func _finish_acceptance_scenario(title: String, protagonist_id: String, started: bool = false) -> void:
	if not protagonist_id.is_empty() and individual_defs.has(protagonist_id):
		population_protagonist_id = protagonist_id
		population_selected_id = protagonist_id
		current_individual_id = protagonist_id
		if started:
			game_state["consciousness_origin_id"] = protagonist_id
			population_protagonist_baseline_fitness = _calculate_population_fitness(protagonist_id)
		else:
			population_protagonist_baseline_fitness = 0.0
	_population_reconcile_family_ages()
	game_member_inbreeding_dirty = true
	_game_refresh_member_own_inbreeding()
	_game_sync_consciousness_faction_colors()
	_refresh_population_editor_options()
	if not population_protagonist_id.is_empty():
		_set_population_coefficient_mode(population_protagonist_id, "relationship")
	_auto_arrange_population_tree()
	_refresh_research_tree_visibility()
	_refresh_game_ui()
	_fit_population_tree_to_viewport()
	_set_acceptance_cheat_enabled(true, false)
	_game_log_event("Loaded acceptance scenario with acceptance cheat ON. Turn off top-bar cheat for normal play.")
	_save_population_state_to_disk()
	if population_status_lbl != null:
		population_status_lbl.text = "Acceptance scenario: %s. Cheat ON. Check tech tree/views; turn off top-bar cheat for normal play." % title


func _load_acceptance_lineage_scenario() -> void:
	_acceptance_reset(false)
	_acceptance_member({"id": "i_1", "name": "Grandfather A", "sex": "M", "generation": 1, "order": 1, "age": 70})
	_acceptance_member({"id": "i_2", "name": "Grandmother A", "sex": "F", "generation": 1, "order": 2, "age": 68})
	_acceptance_member({"id": "i_3", "name": "Grandfather B", "sex": "M", "generation": 1, "order": 3, "age": 69})
	_acceptance_member({"id": "i_4", "name": "Grandmother B", "sex": "F", "generation": 1, "order": 4, "age": 66})
	_acceptance_member({"id": "i_5", "name": "Father", "sex": "M", "generation": 2, "order": 1, "father": "i_1", "mother": "i_2", "age": 42})
	_acceptance_member({"id": "i_6", "name": "Mother", "sex": "F", "generation": 2, "order": 2, "father": "i_3", "mother": "i_4", "age": 40})
	_acceptance_member({"id": "i_7", "name": "Protagonist", "sex": "M", "generation": 3, "order": 1, "father": "i_5", "mother": "i_6", "age": 20, "energy": 90.0})
	_acceptance_member({"id": "i_8", "name": "Offspring", "sex": "F", "generation": 4, "order": 1, "father": "i_7", "mother": "", "age": 1})
	_finish_acceptance_scenario("Bloodline mapping scenario: protagonist has child and 7 direct/indirect kin", "i_7")


func _load_acceptance_pairing_scenario() -> void:
	_load_acceptance_lineage_scenario()
	for i in range(3):
		_acceptance_member({
			"id": "i_%d" % (9 + i),
			"name": "Unrelated candidate %d" % (i + 1),
			"sex": "F",
			"generation": 3,
			"order": 4 + i,
			"age": 22 + i * 4,
			"energy": 86.0,
		})
	_finish_acceptance_scenario("Pairing calculation scenario: 3 unrelated fertile opposite-sex individuals", "i_7")


func _load_acceptance_inbreeding_scenario() -> void:
	_acceptance_reset(true)
	_acceptance_member({"id": "i_1", "name": "Shared grandfather", "sex": "M", "generation": 1, "order": 1, "age": 76})
	_acceptance_member({"id": "i_2", "name": "Shared grandmother", "sex": "F", "generation": 1, "order": 2, "age": 74})
	_acceptance_member({"id": "i_3", "name": "Paternal sibling", "sex": "M", "generation": 2, "order": 1, "father": "i_1", "mother": "i_2", "age": 42})
	_acceptance_member({"id": "i_4", "name": "Maternal sibling", "sex": "F", "generation": 2, "order": 2, "father": "i_1", "mother": "i_2", "age": 40})
	_acceptance_member({"id": "i_5", "name": "Inbred child", "sex": "M", "generation": 3, "order": 1, "father": "i_3", "mother": "i_4", "age": 18, "health": 0.76, "fertility": 0.66, "energy": 70.0})
	_acceptance_member({"id": "i_6", "name": "Outsider A", "sex": "F", "generation": 3, "order": 2, "age": 24, "is_outsider": true, "population_origin": "introduced"})
	_acceptance_member({"id": "i_7", "name": "Outsider B", "sex": "F", "generation": 3, "order": 3, "age": 29, "is_outsider": true, "population_origin": "introduced"})
	population_average_inbreeding = 0.04
	if population_average_inbreeding_edit != null:
		population_average_inbreeding_edit.text = _format_population_coefficient(population_average_inbreeding)
	_finish_acceptance_scenario("Inbreeding crisis scenario: sibling-paired child to check F, health, fertility decline", "i_5", true)


func _load_acceptance_consciousness_scenario() -> void:
	_load_acceptance_pairing_scenario()
	_set_consciousness_feature_enabled(true, false)
	game_state["started"] = true
	game_state["turn"] = 8
	game_state["unlocked_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE
	game_state["objective_stage"] = FitnessGameRules.MAX_CAMPAIGN_STAGE
	game_state["consciousness_origin_id"] = "i_7"
	var faction_color := "ff334a"
	for iid in ["i_7", "i_9", "i_10"]:
		if not individual_defs.has(iid):
			continue
		var member := individual_defs[iid] as Dictionary
		member["controller_faction_id"] = "i_7"
		member["controller_faction_color"] = faction_color
		if iid != "i_7":
			member["copied_consciousness_from"] = "i_7"
			member["previous_consciousness_ended"] = true
		individual_defs[iid] = member
	game_state["copy_count"] = 2
	game_state["continuation_count"] = 2
	_finish_acceptance_scenario("Consciousness faction scenario: protagonist consciousness copied to two individuals", "i_7", true)


func _load_acceptance_resource_pressure_scenario() -> void:
	_acceptance_reset(true)
	var sexes: Array[String] = ["M", "F"]
	for i in range(18):
		var generation := 1 + int(i / 6)
		var order := 1 + i % 6
		var father_id := ""
		var mother_id := ""
		if generation > 1:
			father_id = "i_%d" % maxi(1, i - 5)
			mother_id = "i_%d" % maxi(2, i - 4)
		_acceptance_member({
			"id": "i_%d" % (i + 1),
			"name": "Resource sample %d" % (i + 1),
			"sex": sexes[i % 2],
			"generation": generation,
			"order": order,
			"father": father_id,
			"mother": mother_id,
			"age": 18 + (i % 8) * 4,
			"health": 0.72 + float(i % 4) * 0.06,
			"fertility": 0.70 + float((i + 1) % 4) * 0.05,
			"energy": 18.0 + float(i % 5) * 5.0,
		})
	game_state["turn"] = 9
	_finish_acceptance_scenario("Resource pressure scenario: high population and resource pressure for resource, health, tech checks", "i_1", true)


func _load_acceptance_gene_shares_scenario() -> void:
	_acceptance_reset(false)
	_set_gene_shares_feature_enabled(true, false)
	_acceptance_member({"id": "i_1", "name": "Contributor A", "sex": "M", "generation": 1, "order": 1, "age": 36, "x": 360.0, "y": 130.0, "energy": 92.0})
	_acceptance_member({"id": "i_2", "name": "Contributor B", "sex": "F", "generation": 1, "order": 2, "age": 34, "x": 740.0, "y": 130.0, "energy": 88.0})
	_acceptance_member({"id": "i_3", "name": "Contributor C", "sex": "M", "generation": 1, "order": 3, "age": 29, "x": 1120.0, "y": 130.0, "energy": 80.0})
	_acceptance_member({"id": "i_4", "name": "Contributor D", "sex": "F", "generation": 1, "order": 4, "age": 31, "x": 1500.0, "y": 130.0, "energy": 76.0})
	_acceptance_member({
		"id": "i_5",
		"name": "Shareholding offspring",
		"sex": "F",
		"generation": 2,
		"order": 1,
		"age": 0,
		"x": 900.0,
		"y": 560.0,
		"health": 0.94,
		"fertility": 0.91,
		"energy": 26.0,
		"own_inbreeding": 0.02,
		"gene_contributions": [
			{"id": "i_1", "share": 0.40, "label": "40%"},
			{"id": "i_2", "share": 0.30, "label": "30%"},
			{"id": "i_3", "share": 0.20, "label": "20%"},
			{"id": "i_4", "share": 0.10, "label": "10%"},
		],
	})
	population_view_mode["own_inbreeding"] = true
	_finish_acceptance_scenario("Gene shareholding demo: multiple contributors arrow to one child with gene ratios shown", "i_5")


func _create_parent_pair_for_individual(child_id: String) -> void:
	if child_id.is_empty() or not individual_defs.has(child_id):
		return
	if not _game_spend_structure_action(1, "create parent pair"):
		return
	var child := individual_defs[child_id] as Dictionary
	if int(child.get("generation", 1)) <= 1:
		_population_shift_all_generations(1)
		child = individual_defs[child_id] as Dictionary
	var parent_gen := int(child.get("generation", 1)) - 1
	var next_order := 1
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		if int(info.get("generation", 1)) == parent_gen:
			next_order = maxi(next_order, int(info.get("order", 1)) + 1)
	var child_x := float(child.get("x", 720.0))
	var child_y := float(child.get("y", 420.0))
	var child_age := int(child.get("age", 0))
	var father_id := _next_individual_id()
	individual_defs[father_id] = FitnessGameRules.ensure_member_state(_with_independent_body_profile({"id": father_id, "name": _population_default_name(parent_gen, next_order), "sex": "M", "generation": parent_gen, "order": next_order, "father": "", "mother": "", "x": clampf(child_x - 190.0, 20.0, 3200.0), "y": clampf(child_y - 400.0, 40.0, 1800.0), "age": FitnessGameRules.random_parent_age(child_age, "M")}))
	var mother_id := _next_individual_id()
	individual_defs[mother_id] = FitnessGameRules.ensure_member_state(_with_independent_body_profile({"id": mother_id, "name": _population_default_name(parent_gen, next_order + 1), "sex": "F", "generation": parent_gen, "order": next_order + 1, "father": "", "mother": "", "x": clampf(child_x + 190.0, 20.0, 3200.0), "y": clampf(child_y - 400.0, 40.0, 1800.0), "age": FitnessGameRules.random_parent_age(child_age, "F")}))
	child["father"] = father_id
	child["mother"] = mother_id
	individual_defs[child_id] = child
	game_member_inbreeding_dirty = true
	population_selected_id = child_id
	_auto_arrange_population_tree()


func _create_missing_parent_for_individual(child_id: String, parent_sex: String) -> void:
	if child_id.is_empty() or not individual_defs.has(child_id):
		return
	var child := individual_defs[child_id] as Dictionary
	if parent_sex == "M" and not str(child.get("father", "")).is_empty():
		return
	if parent_sex == "F" and not str(child.get("mother", "")).is_empty():
		return
	if not _game_spend_structure_action(1, "create missing parent"):
		return
	if int(child.get("generation", 1)) <= 1:
		_population_shift_all_generations(1)
		child = individual_defs[child_id] as Dictionary
	var parent_gen := int(child.get("generation", 1)) - 1
	var next_order := 1
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		if int(info.get("generation", 1)) == parent_gen:
			next_order = maxi(next_order, int(info.get("order", 1)) + 1)
	var iid := _next_individual_id()
	var px := float(child.get("x", 720.0)) + (-300.0 if parent_sex == "M" else 300.0)
	var py := _population_generation_row_y(parent_gen)
	individual_defs[iid] = FitnessGameRules.ensure_member_state(_with_independent_body_profile({"id": iid, "name": _population_default_name(parent_gen, next_order), "sex": parent_sex, "generation": parent_gen, "order": next_order, "father": "", "mother": "", "x": clampf(px, 20.0, 3200.0), "y": py, "age": FitnessGameRules.random_parent_age(int(child.get("age", 0)), parent_sex)}))
	if parent_sex == "M":
		child["father"] = iid
	else:
		child["mother"] = iid
	individual_defs[child_id] = child
	game_member_inbreeding_dirty = true
	population_selected_id = child_id
	_auto_arrange_population_tree()


func _create_spouse_for_individual(individual_id: String) -> void:
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return
	if not _game_spend_structure_action(1, "create spouse"):
		return
	var info := individual_defs[individual_id] as Dictionary
	var gen := maxi(1, int(info.get("generation", 1)))
	var order := 1
	for item in individual_defs.values():
		var other := item as Dictionary
		if int(other.get("generation", 1)) == gen:
			order = maxi(order, int(other.get("order", 1)) + 1)
	var self_sex := str(info.get("sex", "U"))
	var spouse_sex := "F" if self_sex == "M" else "M"
	if self_sex == "U":
		spouse_sex = "U"
	var spouse_id := _next_individual_id()
	var sx := float(info.get("x", 720.0)) + (260.0 if spouse_sex != "M" else -260.0)
	individual_defs[spouse_id] = FitnessGameRules.ensure_member_state(_with_independent_body_profile({"id": spouse_id, "name": _population_default_name(gen, order), "sex": spouse_sex, "generation": gen, "order": order, "father": "", "mother": "", "x": clampf(sx, 20.0, 3200.0), "y": _population_generation_row_y(gen), "age": FitnessGameRules.random_spouse_age(int(info.get("age", 24)))}))
	game_member_inbreeding_dirty = true
	population_selected_id = individual_id
	_auto_arrange_population_tree()
	var roles := _population_pair_roles(individual_id, spouse_id)
	population_manual_active_family_key = _population_ensure_family_guide(str(roles.get("father", "")), str(roles.get("mother", "")))
	_population_enforce_couple_line_gap()
	_refresh_population_tree_ui()
	population_manual_active_family_key = _population_ensure_family_guide(str(roles.get("father", "")), str(roles.get("mother", "")))
	_update_population_editor_overlay()


func _on_population_node_context_menu_id_pressed(id: int) -> void:
	if id == POPULATION_NODE_MENU_CREATE_PARENTS:
		_create_parent_pair_for_individual(population_node_context_target_id)
	elif id == POPULATION_NODE_MENU_CREATE_FATHER:
		_create_missing_parent_for_individual(population_node_context_target_id, "M")
	elif id == POPULATION_NODE_MENU_CREATE_MOTHER:
		_create_missing_parent_for_individual(population_node_context_target_id, "F")
	elif id == POPULATION_NODE_MENU_CREATE_SPOUSE:
		_create_spouse_for_individual(population_node_context_target_id)
	elif id == POPULATION_NODE_MENU_SET_PROTAGONIST:
		_set_population_protagonist(population_node_context_target_id)
	elif id == POPULATION_NODE_MENU_TRANSFER_CONSCIOUSNESS:
		_game_attempt_consciousness_transfer(population_node_context_target_id)
	elif id == POPULATION_NODE_MENU_SET_CONSCIOUSNESS_DONOR:
		population_consciousness_donor_id = population_node_context_target_id
		if population_status_lbl != null:
			population_status_lbl.text = "Consciousness copy donor: %s. Right-click another individual to try copy." % _game_member_name(population_consciousness_donor_id)
		_refresh_game_consciousness_preview()
	elif id == POPULATION_NODE_MENU_COPY_DONOR_CONSCIOUSNESS:
		_game_attempt_consciousness_copy(
			population_consciousness_donor_id,
			population_node_context_target_id,
			population_consciousness_donor_id == population_protagonist_id,
			true
		)
	elif id == POPULATION_NODE_MENU_CALCULATE_INBREEDING:
		_set_population_coefficient_mode(population_node_context_target_id, "inbreeding")
	elif id == POPULATION_NODE_MENU_CALCULATE_RELATIONSHIP:
		_set_population_coefficient_mode(population_node_context_target_id, "relationship")
	elif id == POPULATION_NODE_MENU_RENAME:
		_open_population_rename_dialog(population_node_context_target_id)


func _open_population_rename_dialog(individual_id: String) -> void:
	if individual_id.is_empty() or not individual_defs.has(individual_id):
		return
	population_rename_target_id = individual_id
	var info := individual_defs[individual_id] as Dictionary
	var auto_name := _population_member_code(int(info.get("generation", 1)), int(info.get("order", 1)))
	var current_name := str(info.get("name", "")).strip_edges()
	if current_name == auto_name or _population_is_legacy_generated_name(current_name):
		current_name = ""
	population_rename_line_edit.text = current_name
	population_rename_dialog.popup_centered(Vector2(320, 150))
	population_rename_line_edit.grab_focus()
	population_rename_line_edit.select_all()


func _on_population_rename_dialog_confirmed() -> void:
	if population_rename_target_id.is_empty() or not individual_defs.has(population_rename_target_id):
		return
	var info := individual_defs[population_rename_target_id] as Dictionary
	var new_name := population_rename_line_edit.text.strip_edges()
	if new_name.is_empty():
		new_name = _population_member_code(int(info.get("generation", 1)), int(info.get("order", 1)))
	info["name"] = new_name
	individual_defs[population_rename_target_id] = info
	population_selected_id = population_rename_target_id
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_save_population_state_to_disk()


func _collect_family_groups() -> Dictionary:
	var family_groups: Dictionary = {}
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var child_id := str(info.get("id", ""))
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		if father_id.is_empty() and mother_id.is_empty():
			continue
		var fam_key := father_id + "|" + mother_id
		if not family_groups.has(fam_key):
			family_groups[fam_key] = {"father": father_id, "mother": mother_id, "children": []}
		var fam_entry := family_groups[fam_key] as Dictionary
		var kids := fam_entry.get("children", []) as Array
		kids.append(child_id)
		fam_entry["children"] = kids
		family_groups[fam_key] = fam_entry
	return family_groups


func _population_family_has_focus_or_alive_member(fam: Dictionary) -> bool:
	var ids: Array[String] = []
	var father_id := str(fam.get("father", ""))
	var mother_id := str(fam.get("mother", ""))
	if not father_id.is_empty():
		ids.append(father_id)
	if not mother_id.is_empty():
		ids.append(mother_id)
	for child_item in fam.get("children", []) as Array:
		var child_id := str(child_item)
		if not child_id.is_empty():
			ids.append(child_id)
	for iid in ids:
		if iid == population_selected_id or iid == population_protagonist_id:
			return true
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		if bool(info.get("alive", true)):
			return true
	return false


func _population_rect_from_member_xy(x: float, y: float, margin: float = 0.0) -> Rect2:
	return PopulationLayoutUtils.population_rect_from_member_xy(x, y, margin)


func _population_rect_from_member(info: Dictionary, expand: float = 0.0) -> Rect2:
	return PopulationLayoutUtils.population_rect_from_member(info, expand)


func _population_segment_hits_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	return PopulationLayoutUtils.population_segment_hits_rect(a, b, rect)


func _population_family_sibling_y(parent_mid: Vector2, child_tops: Array, father_id: String, mother_id: String) -> float:
	if child_tops.is_empty():
		return parent_mid.y + 142.0
	var min_child_y := INF
	var min_x := parent_mid.x
	var max_x := parent_mid.x
	for item in child_tops:
		var point := item.get("pt", Vector2.ZERO) as Vector2 if item is Dictionary else item as Vector2
		min_child_y = minf(min_child_y, point.y)
		min_x = minf(min_x, point.x)
		max_x = maxf(max_x, point.x)
	var corridor_top := parent_mid.y + 36.0
	for parent_id in [father_id, mother_id]:
		if parent_id.is_empty() or not individual_defs.has(parent_id):
			continue
		var parent := individual_defs[parent_id] as Dictionary
		corridor_top = maxf(corridor_top, float(parent.get("y", 0.0)) + POPULATION_NODE_HEIGHT + 24.0)
	var corridor_bottom := min_child_y - 24.0
	if corridor_bottom <= corridor_top:
		return (parent_mid.y + min_child_y) * 0.5
	var preferred := clampf(parent_mid.y + 142.0, corridor_top, corridor_bottom)
	var candidates: Array[float] = [preferred]
	var offset := 16.0
	while preferred - offset >= corridor_top or preferred + offset <= corridor_bottom:
		if preferred - offset >= corridor_top:
			candidates.append(preferred - offset)
		if preferred + offset <= corridor_bottom:
			candidates.append(preferred + offset)
		offset += 16.0
	for candidate_y in candidates:
		var blocked := false
		var a := Vector2(min_x, candidate_y)
		var b := Vector2(max_x, candidate_y)
		for iid_key in individual_defs.keys():
			var iid := str(iid_key)
			var rect := _population_rect_from_member(individual_defs[iid] as Dictionary, 10.0)
			if _population_segment_hits_rect(a, b, rect):
				blocked = true
				break
		if not blocked:
			return candidate_y
	return corridor_bottom


func _population_generation_row_y(generation: int) -> float:
	return PopulationLayoutUtils.population_generation_row_y(generation)


func _population_snap_all_members_to_generation_rows() -> void:
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		info["y"] = _population_generation_row_y(int(info.get("generation", 1)))
		individual_defs[iid] = info


func _population_gene_contribution_ids(child: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	var contributions := child.get("gene_contributions", []) as Array
	for item in contributions:
		var contribution := item as Dictionary
		var contributor_id := str(contribution.get("id", contribution.get("from", "")))
		if contributor_id.is_empty() or not individual_defs.has(contributor_id) or ids.has(contributor_id):
			continue
		ids.append(contributor_id)
	return ids


func _population_arrange_gene_share_families() -> void:
	if not game_gene_shares_enabled:
		return
	var min_vertical_gap := POPULATION_NODE_HEIGHT + 95.0
	var horizontal_gap := POPULATION_NODE_WIDTH + 82.0
	for child_key in individual_defs.keys():
		var child_id := str(child_key)
		var child := individual_defs[child_id] as Dictionary
		var contributor_ids := _population_gene_contribution_ids(child)
		if contributor_ids.size() < 3:
			continue
		var child_center := float(child.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
		contributor_ids.sort_custom(func(a: String, b: String) -> bool:
			var ca := float((individual_defs[a] as Dictionary).get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
			var cb := float((individual_defs[b] as Dictionary).get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
			var da := absf(ca - child_center)
			var db := absf(cb - child_center)
			if absf(da - db) > 0.01:
				return da < db
			return ca < cb
		)
		var parent_gen := 1
		for contributor_id in contributor_ids:
			var contributor := individual_defs[contributor_id] as Dictionary
			parent_gen = maxi(parent_gen, int(contributor.get("generation", 1)))
		var child_gen := maxi(parent_gen + 1, int(child.get("generation", parent_gen + 1)))
		child["generation"] = child_gen
		var parent_y := _population_generation_row_y(parent_gen)
		var child_y := maxf(_population_generation_row_y(child_gen), parent_y + min_vertical_gap)
		var total_width := horizontal_gap * float(contributor_ids.size() - 1)
		var group_left_center := child_center - total_width * 0.5
		var current_min_center := INF
		var current_max_center := -INF
		for contributor_id in contributor_ids:
			var contributor := individual_defs[contributor_id] as Dictionary
			var cx := float(contributor.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
			current_min_center = minf(current_min_center, cx)
			current_max_center = maxf(current_max_center, cx)
		if current_min_center < INF:
			var current_center := (current_min_center + current_max_center) * 0.5
			group_left_center += (current_center - child_center) * 0.22
		group_left_center = maxf(POPULATION_NODE_HALF_WIDTH + 30.0, group_left_center)
		var max_center := 3200.0 - POPULATION_NODE_HALF_WIDTH - 30.0
		if group_left_center + total_width > max_center:
			group_left_center = maxf(POPULATION_NODE_HALF_WIDTH + 30.0, max_center - total_width)
		for i in range(contributor_ids.size()):
			var contributor_id := str(contributor_ids[i])
			var contributor := individual_defs[contributor_id] as Dictionary
			contributor["generation"] = parent_gen
			contributor["x"] = group_left_center + float(i) * horizontal_gap - POPULATION_NODE_HALF_WIDTH
			contributor["y"] = parent_y
			individual_defs[contributor_id] = contributor
		var group_center := group_left_center + total_width * 0.5
		child["x"] = clampf(group_center - POPULATION_NODE_HALF_WIDTH, 30.0, 3200.0 - POPULATION_NODE_WIDTH - 30.0)
		child["y"] = child_y
		individual_defs[child_id] = child


func _population_reconcile_family_ages() -> void:
	# Generation is a pedigree layer; age is independent, except every parent must
	# be old enough to have produced the child.
	for _pass in range(12):
		var changed := false
		for child_key in individual_defs.keys():
			var child_id := str(child_key)
			var child := individual_defs[child_id] as Dictionary
			var child_age := maxi(0, int(child.get("age", 0)))
			for parent_field in ["father", "mother"]:
				var parent_id := str(child.get(parent_field, ""))
				if parent_id.is_empty() or not individual_defs.has(parent_id):
					continue
				var parent := individual_defs[parent_id] as Dictionary
				var minimum_parent_age := child_age + FitnessGameRules.MIN_PARENT_AGE_GAP
				if int(parent.get("age", 0)) >= minimum_parent_age:
					continue
				parent["age"] = minimum_parent_age
				individual_defs[parent_id] = parent
				changed = true
		if not changed:
			break


func _population_enforce_member_spacing(min_x_distance: float = 360.0) -> void:
	var rows: Dictionary = {}
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		var generation := maxi(1, int(info.get("generation", 1)))
		if not rows.has(generation):
			rows[generation] = []
		var row := rows[generation] as Array
		row.append(iid)
		rows[generation] = row
	for row_item in rows.values():
		var row := row_item as Array
		row.sort_custom(func(a: String, b: String) -> bool:
			return float((individual_defs[a] as Dictionary).get("x", 0.0)) < float((individual_defs[b] as Dictionary).get("x", 0.0))
		)
		for i in range(1, row.size()):
			var left_id := str(row[i - 1])
			var right_id := str(row[i])
			var left := individual_defs[left_id] as Dictionary
			var right := individual_defs[right_id] as Dictionary
			var required_x := float(left.get("x", 0.0)) + min_x_distance
			if float(right.get("x", 0.0)) < required_x:
				right["x"] = required_x
				individual_defs[right_id] = right


func _population_enforce_couple_line_gap() -> void:
	var pairs: Dictionary = {}
	for fam_item in _collect_family_groups().values():
		var fam := fam_item as Dictionary
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		if not father_id.is_empty() and not mother_id.is_empty():
			pairs[_population_family_key(father_id, mother_id)] = {"father": father_id, "mother": mother_id}
	for guide_item in population_manual_family_guides.values():
		var guide := guide_item as Dictionary
		var father_id := str(guide.get("father", ""))
		var mother_id := str(guide.get("mother", ""))
		if not father_id.is_empty() and not mother_id.is_empty():
			pairs[_population_family_key(father_id, mother_id)] = {"father": father_id, "mother": mother_id}
	var node_w := POPULATION_NODE_WIDTH
	var dot_radius := POPULATION_DOT_RADIUS / maxf(ui_scale, 0.001)
	var min_visible_line := 64.0
	var max_couple_angle_radians := deg_to_rad(60.0)
	for pair_item in pairs.values():
		var pair := pair_item as Dictionary
		var father_id := str(pair.get("father", ""))
		var mother_id := str(pair.get("mother", ""))
		if not individual_defs.has(father_id) or not individual_defs.has(mother_id):
			continue
		var father := individual_defs[father_id] as Dictionary
		var mother := individual_defs[mother_id] as Dictionary
		var left_id := father_id
		var right_id := mother_id
		var left := father
		var right := mother
		if float(left.get("x", 0.0)) > float(right.get("x", 0.0)):
			left_id = mother_id
			right_id = father_id
			left = mother
			right = father
		var left_x := float(left.get("x", 0.0))
		var right_x := float(right.get("x", 0.0))
		var vertical_distance := absf(float(right.get("y", 0.0)) - float(left.get("y", 0.0)))
		var angle_safe_line := vertical_distance / tan(max_couple_angle_radians) + 1.0
		var required_line_length := maxf(min_visible_line, angle_safe_line)
		var min_x_distance := node_w + dot_radius * 2.0 + required_line_length
		if right_x - left_x < min_x_distance:
			var mid_x := (left_x + right_x + node_w) * 0.5
			left_x = clampf(mid_x - node_w * 0.5 - min_x_distance * 0.5, 20.0, 3200.0 - min_x_distance)
			right_x = left_x + min_x_distance
			left["x"] = left_x
			right["x"] = right_x
		individual_defs[left_id] = left
		individual_defs[right_id] = right


func _population_enforce_couple_line_gap_for_members(local_ids: Array[String]) -> void:
	var local_set: Dictionary = {}
	for iid in local_ids:
		if individual_defs.has(iid):
			local_set[iid] = true
	var pairs: Dictionary = {}
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		var child_id := str(info.get("id", ""))
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		if father_id.is_empty() or mother_id.is_empty():
			continue
		if local_set.has(child_id) or local_set.has(father_id) or local_set.has(mother_id):
			pairs[_population_family_key(father_id, mother_id)] = {"father": father_id, "mother": mother_id}
	for guide_item in population_manual_family_guides.values():
		var guide := guide_item as Dictionary
		var father_id := str(guide.get("father", ""))
		var mother_id := str(guide.get("mother", ""))
		if father_id.is_empty() or mother_id.is_empty():
			continue
		if local_set.has(father_id) or local_set.has(mother_id):
			pairs[_population_family_key(father_id, mother_id)] = {"father": father_id, "mother": mother_id}
	var node_w := POPULATION_NODE_WIDTH
	var dot_radius := POPULATION_DOT_RADIUS / maxf(ui_scale, 0.001)
	var min_visible_line := 64.0
	var max_couple_angle_radians := deg_to_rad(60.0)
	for pair_item in pairs.values():
		var pair := pair_item as Dictionary
		var father_id := str(pair.get("father", ""))
		var mother_id := str(pair.get("mother", ""))
		if not individual_defs.has(father_id) or not individual_defs.has(mother_id):
			continue
		var father := individual_defs[father_id] as Dictionary
		var mother := individual_defs[mother_id] as Dictionary
		var left_id := father_id
		var right_id := mother_id
		var left := father
		var right := mother
		if float(left.get("x", 0.0)) > float(right.get("x", 0.0)):
			left_id = mother_id
			right_id = father_id
			left = mother
			right = father
		var left_x := float(left.get("x", 0.0))
		var right_x := float(right.get("x", 0.0))
		var vertical_distance := absf(float(right.get("y", 0.0)) - float(left.get("y", 0.0)))
		var angle_safe_line := vertical_distance / tan(max_couple_angle_radians) + 1.0
		var required_line_length := maxf(min_visible_line, angle_safe_line)
		var min_x_distance := node_w + dot_radius * 2.0 + required_line_length
		if right_x - left_x < min_x_distance:
			var mid_x := (left_x + right_x + node_w) * 0.5
			left_x = clampf(mid_x - node_w * 0.5 - min_x_distance * 0.5, 20.0, 3200.0 - min_x_distance)
			right_x = left_x + min_x_distance
			left["x"] = left_x
			right["x"] = right_x
		individual_defs[left_id] = left
		individual_defs[right_id] = right


func _population_optimize_parent_couples(family_groups: Dictionary) -> void:
	for fam_item in family_groups.values():
		var fam := fam_item as Dictionary
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		if father_id.is_empty() or mother_id.is_empty():
			continue
		if not individual_defs.has(father_id) or not individual_defs.has(mother_id):
			continue
		var children := fam.get("children", []) as Array
		if children.is_empty():
			continue
		var father := individual_defs[father_id] as Dictionary
		var mother := individual_defs[mother_id] as Dictionary
		var child_center_x := 0.0
		var count := 0
		for child_item in children:
			var cid := str(child_item)
			if not individual_defs.has(cid):
				continue
			var child := individual_defs[cid] as Dictionary
			child_center_x += float(child.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
			count += 1
		if count <= 0:
			continue
		child_center_x /= float(count)
		father["x"] = clampf(child_center_x - 225.0, 20.0, 3200.0)
		mother["x"] = clampf(child_center_x + 35.0, 20.0, 3200.0)
		father["y"] = _population_generation_row_y(int(father.get("generation", 1)))
		mother["y"] = _population_generation_row_y(int(mother.get("generation", 1)))
		individual_defs[father_id] = father
		individual_defs[mother_id] = mother


func _population_primary_parent_for_layout(info: Dictionary) -> String:
	var father_id := str(info.get("father", ""))
	var mother_id := str(info.get("mother", ""))
	if not father_id.is_empty() and individual_defs.has(father_id):
		return father_id
	if not mother_id.is_empty() and individual_defs.has(mother_id):
		return mother_id
	return ""


func _population_collect_primary_tree() -> Dictionary:
	var children_by_parent: Dictionary = {}
	var has_parent: Dictionary = {}
	var all_ids: Array = []
	for key in individual_defs.keys():
		var iid := str(key)
		all_ids.append(iid)
		has_parent[iid] = false
	for iid in all_ids:
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		var pid := _population_primary_parent_for_layout(info)
		if pid.is_empty() or not individual_defs.has(pid):
			continue
		has_parent[iid] = true
		if not children_by_parent.has(pid):
			children_by_parent[pid] = []
		var arr := children_by_parent[pid] as Array
		arr.append(iid)
		children_by_parent[pid] = arr
	var roots: Array = []
	for iid in all_ids:
		if not bool(has_parent.get(iid, false)):
			roots.append(iid)
	return {"children_by_parent": children_by_parent, "roots": roots}


func _population_measure_member_span(member_id: String, min_gap: float, children_by_parent: Dictionary, span_cache: Dictionary) -> float:
	if span_cache.has(member_id):
		return float(span_cache[member_id])
	var children := children_by_parent.get(member_id, []) as Array
	if children.is_empty():
		span_cache[member_id] = min_gap
		return min_gap
	var total := 0.0
	for i in range(children.size()):
		var cid := str(children[i])
		total += _population_measure_member_span(cid, min_gap, children_by_parent, span_cache)
		if i < children.size() - 1:
			total += min_gap
	total = maxf(total, min_gap)
	span_cache[member_id] = total
	return total


func _population_layout_member_tree(member_id: String, center_x: float, min_gap: float, children_by_parent: Dictionary, span_cache: Dictionary, visited: Dictionary) -> void:
	if member_id.is_empty() or not individual_defs.has(member_id) or visited.has(member_id):
		return
	visited[member_id] = true
	var info := individual_defs[member_id] as Dictionary
	var gen := maxi(1, int(info.get("generation", 1)))
	info["x"] = clampf(center_x - POPULATION_NODE_HALF_WIDTH, 20.0, 3200.0)
	info["y"] = _population_generation_row_y(gen)
	individual_defs[member_id] = info
	var children := children_by_parent.get(member_id, []) as Array
	if children.is_empty():
		return
	var child_spans: Array = []
	var total_span := 0.0
	for i in range(children.size()):
		var cid := str(children[i])
		var span := _population_measure_member_span(cid, min_gap, children_by_parent, span_cache)
		child_spans.append(span)
		total_span += span
		if i < children.size() - 1:
			total_span += min_gap
	var cursor := center_x - total_span * 0.5
	for i in range(children.size()):
		var cid := str(children[i])
		var span := float(child_spans[i])
		var child_center := cursor + span * 0.5
		_population_layout_member_tree(cid, child_center, min_gap, children_by_parent, span_cache, visited)
		cursor += span + min_gap


func _population_normalize_generations() -> void:
	# Compute each generation once in parent-before-child order. Layout code must
	# only read this value; writing generations during family iteration causes
	# order-dependent skipped generations.
	for iid in _pedigree_order_for_relationship_matrix():
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		var parent_generations: Array[int] = []
		if not father_id.is_empty() and individual_defs.has(father_id):
			parent_generations.append(maxi(1, int((individual_defs[father_id] as Dictionary).get("generation", 1))))
		if not mother_id.is_empty() and individual_defs.has(mother_id):
			parent_generations.append(maxi(1, int((individual_defs[mother_id] as Dictionary).get("generation", 1))))
		if parent_generations.is_empty():
			info["generation"] = maxi(1, int(info.get("generation", 1)))
		else:
			var latest_parent_generation := parent_generations[0]
			for parent_generation in parent_generations:
				latest_parent_generation = maxi(latest_parent_generation, parent_generation)
			info["generation"] = latest_parent_generation + 1
		individual_defs[iid] = info


func _population_large_layout_active() -> bool:
	return individual_defs.size() >= POPULATION_LARGE_LAYOUT_THRESHOLD


func _population_parent_mid_for_sort(iid: String) -> float:
	if not individual_defs.has(iid):
		return 0.0
	var info := individual_defs[iid] as Dictionary
	var total := 0.0
	var count := 0
	for parent_field in ["father", "mother"]:
		var parent_id := str(info.get(parent_field, ""))
		if parent_id.is_empty() or not individual_defs.has(parent_id):
			continue
		var parent := individual_defs[parent_id] as Dictionary
		total += float(parent.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
		count += 1
	if count <= 0:
		return float(info.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
	return total / float(count)


func _auto_arrange_population_large_grid() -> void:
	var generations: Dictionary = {}
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		var gen := maxi(1, int(info.get("generation", 1)))
		if not generations.has(gen):
			generations[gen] = []
		var row := generations[gen] as Array
		row.append(iid)
		generations[gen] = row
	var generation_keys: Array[int] = []
	for gen_key in generations.keys():
		generation_keys.append(int(gen_key))
	generation_keys.sort()
	var start_x := 180.0
	var start_y := 120.0
	var max_row_count := 1
	for row_index in range(generation_keys.size()):
		var gen := generation_keys[row_index]
		var row := generations[gen] as Array
		row.sort_custom(func(a: String, b: String) -> bool:
			var pa := _population_parent_mid_for_sort(a)
			var pb := _population_parent_mid_for_sort(b)
			if absf(pa - pb) > 0.01:
				return pa < pb
			var ia := individual_defs[a] as Dictionary
			var ib := individual_defs[b] as Dictionary
			var alive_a := bool(ia.get("alive", true))
			var alive_b := bool(ib.get("alive", true))
			if alive_a != alive_b:
				return alive_a
			var age_a := int(ia.get("age", 0))
			var age_b := int(ib.get("age", 0))
			if age_a != age_b:
				return age_a > age_b
			return a < b
		)
		max_row_count = maxi(max_row_count, row.size())
		for i in range(row.size()):
			var iid := str(row[i])
			if not individual_defs.has(iid):
				continue
			var info := individual_defs[iid] as Dictionary
			info["generation"] = gen
			info["order"] = i + 1
			info["x"] = start_x + float(i) * POPULATION_LARGE_LAYOUT_X_GAP
			info["y"] = start_y + float(row_index) * POPULATION_LARGE_LAYOUT_Y_GAP
			individual_defs[iid] = info
	var required_size := Vector2(
		start_x + float(max_row_count) * POPULATION_LARGE_LAYOUT_X_GAP + 520.0,
		start_y + float(generation_keys.size()) * POPULATION_LARGE_LAYOUT_Y_GAP + 430.0
	)
	if population_tree_view != null:
		population_tree_view.size = Vector2(maxf(3200.0, required_size.x), maxf(2200.0, required_size.y))


func _auto_arrange_population_tree() -> void:
	if individual_defs.is_empty():
		return
	population_layout_dirty_ids.clear()
	population_local_layout_events = 0
	population_last_global_layout_turn = int(game_state.get("turn", 0))
	_population_reconcile_family_ages()
	_population_normalize_generations()
	if _population_large_layout_active():
		_auto_arrange_population_large_grid()
		_population_arrange_gene_share_families()
		_population_enforce_member_spacing()
		_refresh_population_editor_options()
		_refresh_population_tree_ui()
		_fit_population_tree_to_viewport()
		_save_population_state_to_disk()
		return

	# Base layout: borrow evolution-tree strategy (subtree span + recursive placement)
	# so each branch family keeps a cleaner tree structure before local refinements.
	var primary_tree := _population_collect_primary_tree()
	var children_by_parent := primary_tree.get("children_by_parent", {}) as Dictionary
	var roots := primary_tree.get("roots", []) as Array
	var min_gap := 360.0
	var root_gap := 340.0
	var span_cache: Dictionary = {}
	var root_spans: Array[float] = []
	var total_root_span := 0.0
	for i in range(roots.size()):
		var rid := str(roots[i])
		var span := _population_measure_member_span(rid, min_gap, children_by_parent, span_cache)
		root_spans.append(span)
		total_root_span += span
		if i < roots.size() - 1:
			total_root_span += root_gap
	var start_center_x := 860.0 - total_root_span * 0.5
	var cursor_x := start_center_x
	var visited: Dictionary = {}
	for i in range(roots.size()):
		var rid := str(roots[i])
		var root_span := float(root_spans[i])
		var root_center := cursor_x + root_span * 0.5
		_population_layout_member_tree(rid, root_center, min_gap, children_by_parent, span_cache, visited)
		cursor_x += root_span + root_gap
	# Any cyclic or orphaned leftovers still get a stable fallback placement.
	for key in individual_defs.keys():
		var iid := str(key)
		if visited.has(iid):
			continue
		_population_layout_member_tree(iid, cursor_x + min_gap * 0.5, min_gap, children_by_parent, span_cache, visited)
		cursor_x += min_gap + root_gap

	var gens: Dictionary = {}
	for key in individual_defs.keys():
		var iid := str(key)
		var info := individual_defs[iid] as Dictionary
		var gen := maxi(1, int(info.get("generation", 1)))
		if not gens.has(gen):
			gens[gen] = []
		var row_arr := gens[gen] as Array
		row_arr.append(iid)
		gens[gen] = row_arr
	for gen_key in gens.keys():
		var row := gens[gen_key] as Array
		row.sort_custom(func(a: String, b: String) -> bool:
			if not individual_defs.has(a) or not individual_defs.has(b):
				return a < b
			return float((individual_defs[a] as Dictionary).get("x", 0.0)) < float((individual_defs[b] as Dictionary).get("x", 0.0))
		)
		for i in range(row.size()):
			var iid := str(row[i])
			if not individual_defs.has(iid):
				continue
			var info := individual_defs[iid] as Dictionary
			info["order"] = i + 1
			individual_defs[iid] = info

	# Family refinement: center children under parents and keep sibling spacing tidy.
	var families := _collect_family_groups()
	var side_left_cursor := 220.0
	var side_right_cursor := 1500.0
	for fam_item in families.values():
		var fam := fam_item as Dictionary
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		if not _is_anomalous_family_pair(father_id, mother_id):
			_auto_layout_family(father_id, mother_id)
			continue
		var children := fam.get("children", []) as Array
		if children.is_empty():
			continue
		var parent_mid_x := 0.0
		var parent_gen := 1
		var parent_y := _population_generation_row_y(parent_gen)
		var parent_count := 0
		if individual_defs.has(father_id):
			var father := individual_defs[father_id] as Dictionary
			parent_mid_x += float(father.get("x", 860.0))
			parent_gen = maxi(parent_gen, int(father.get("generation", 1)))
			parent_count += 1
		if individual_defs.has(mother_id):
			var mother := individual_defs[mother_id] as Dictionary
			parent_mid_x += float(mother.get("x", 860.0))
			parent_gen = maxi(parent_gen, int(mother.get("generation", 1)))
			parent_count += 1
		if parent_count > 0:
			parent_mid_x /= float(parent_count)
		else:
			parent_mid_x = 860.0
		var side_right := parent_mid_x < 860.0
		var lane_x := side_right_cursor if side_right else side_left_cursor
		if side_right:
			side_right_cursor += 380.0
		else:
			side_left_cursor += 380.0
		var base_y := _population_generation_row_y(parent_gen + 1)
		for i in range(children.size()):
			var cid := str(children[i])
			if not individual_defs.has(cid):
				continue
			var child := individual_defs[cid] as Dictionary
			child["order"] = i + 1
			child["x"] = lane_x + float(i) * 360.0
			child["y"] = base_y
			individual_defs[cid] = child

	# Priority pass: keep each parent pair horizontal, close, and with a cleaner corridor between parents.
	_population_optimize_parent_couples(families)
	_population_snap_all_members_to_generation_rows()

	# Overlap pass: keep a minimum spacing within each generation row.
	for gen_key in gens.keys():
		var row := gens[gen_key] as Array
		row.sort_custom(func(a: String, b: String) -> bool:
			var ia := individual_defs[a] as Dictionary
			var ib := individual_defs[b] as Dictionary
			return float(ia.get("x", 0.0)) < float(ib.get("x", 0.0))
		)
		var row_min_gap := 360.0
		for i in range(1, row.size()):
			var left_id := str(row[i - 1])
			var right_id := str(row[i])
			if not individual_defs.has(left_id) or not individual_defs.has(right_id):
				continue
			var left_info := individual_defs[left_id] as Dictionary
			var right_info := individual_defs[right_id] as Dictionary
			var left_x := float(left_info.get("x", 0.0))
			var right_x := float(right_info.get("x", 0.0))
			if right_x - left_x < row_min_gap:
				right_info["x"] = left_x + row_min_gap
				individual_defs[right_id] = right_info

	# Line-occlusion pass: if a child vertical connector crosses another node,
	# nudge that child sideways and slightly downward.
	for fam_item in families.values():
		var fam := fam_item as Dictionary
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		var kids := fam.get("children", []) as Array
		if kids.is_empty():
			continue
		var mid_x := 0.0
		var parent_count := 0
		var parent_gen := 1
		var parent_y := _population_generation_row_y(parent_gen)
		if not father_id.is_empty() and individual_defs.has(father_id):
			var f := individual_defs[father_id] as Dictionary
			mid_x += float(f.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
			parent_gen = maxi(parent_gen, int(f.get("generation", 1)))
			parent_count += 1
		if not mother_id.is_empty() and individual_defs.has(mother_id):
			var m := individual_defs[mother_id] as Dictionary
			mid_x += float(m.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
			parent_gen = maxi(parent_gen, int(m.get("generation", 1)))
			parent_count += 1
		if parent_count > 0:
			mid_x /= float(parent_count)
		else:
			mid_x = 860.0
		parent_y = _population_generation_row_y(parent_gen)
		var sib_y := parent_y + POPULATION_NODE_HALF_HEIGHT + 86.0 + 56.0
		for child_item in kids:
			var cid := str(child_item)
			if not individual_defs.has(cid):
				continue
			var child := individual_defs[cid] as Dictionary
			var child_top := Vector2(float(child.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH, float(child.get("y", 90.0)))
			var a := Vector2(child_top.x, sib_y)
			var b := child_top
			var blocked := false
			for other_key in individual_defs.keys():
				var oid := str(other_key)
				if oid == cid or oid == father_id or oid == mother_id:
					continue
				var other_rect := _population_rect_from_member(individual_defs[oid] as Dictionary, 6.0)
				if _population_segment_hits_rect(a, b, other_rect):
					blocked = true
					break
			if blocked:
				child["x"] = clampf(float(child.get("x", 0.0)) + (120.0 if child_top.x <= mid_x else -120.0), 20.0, 3200.0)
				individual_defs[cid] = child

	_population_resolve_layout_occlusion(10)
	_population_optimize_non_crossing_short_lines(8)
	_population_resolve_layout_occlusion(8)
	_population_optimize_parent_couples(_collect_family_groups())
	_population_snap_all_members_to_generation_rows()
	_population_enforce_couple_line_gap()
	# Couple refinement moves nodes after the general collision solver, so finish
	# with a deterministic row-spacing pass and then only allow gaps to grow.
	_population_enforce_member_spacing()
	_population_enforce_couple_line_gap()
	_population_enforce_member_spacing()
	_population_arrange_gene_share_families()
	_population_enforce_member_spacing()

	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	_fit_population_tree_to_viewport()
	_save_population_state_to_disk()


func _population_mark_layout_dirty(ids: Array) -> void:
	for item in ids:
		var iid := str(item)
		if iid.is_empty() or not individual_defs.has(iid):
			continue
		population_layout_dirty_ids[iid] = true
	population_local_layout_events += 1


func _population_local_neighborhood(seed_ids: Array, max_members: int = 24) -> Array[String]:
	var picked: Dictionary = {}
	var queue: Array[String] = []
	for item in seed_ids:
		var iid := str(item)
		if not iid.is_empty() and individual_defs.has(iid) and not picked.has(iid):
			picked[iid] = true
			queue.append(iid)
	var cursor := 0
	while cursor < queue.size() and picked.size() < max_members:
		var iid := queue[cursor]
		cursor += 1
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		for relative_id in [str(info.get("father", "")), str(info.get("mother", ""))]:
			if not relative_id.is_empty() and individual_defs.has(relative_id) and not picked.has(relative_id):
				picked[relative_id] = true
				queue.append(relative_id)
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		for other_key in individual_defs.keys():
			if picked.size() >= max_members:
				break
			var oid := str(other_key)
			if picked.has(oid):
				continue
			var other := individual_defs[oid] as Dictionary
			var same_family := (
				(not father_id.is_empty() and str(other.get("father", "")) == father_id and str(other.get("mother", "")) == mother_id)
				or str(other.get("father", "")) == iid
				or str(other.get("mother", "")) == iid
			)
			if same_family:
				picked[oid] = true
				queue.append(oid)
	var generation_rows: Dictionary = {}
	for id_key in picked.keys():
		var local_id := str(id_key)
		var gen := int((individual_defs[local_id] as Dictionary).get("generation", 1))
		generation_rows[gen] = true
	for gen_key in generation_rows.keys():
		var row: Array[String] = []
		for key in individual_defs.keys():
			var iid := str(key)
			if int((individual_defs[iid] as Dictionary).get("generation", 1)) == int(gen_key):
				row.append(iid)
		row.sort_custom(func(a: String, b: String) -> bool:
			return float((individual_defs[a] as Dictionary).get("x", 0.0)) < float((individual_defs[b] as Dictionary).get("x", 0.0))
		)
		for i in range(row.size()):
			if picked.size() >= max_members:
				break
			if not picked.has(row[i]):
				continue
			for offset in [-2, -1, 1, 2]:
				var n := i + int(offset)
				if n >= 0 and n < row.size() and not picked.has(row[n]):
					picked[row[n]] = true
					if picked.size() >= max_members:
						break
	var result: Array[String] = []
	for key in picked.keys():
		result.append(str(key))
	return result


func _population_resolve_local_member_spacing(local_ids: Array[String], min_x_distance: float = 360.0) -> void:
	var local_set: Dictionary = {}
	for iid in local_ids:
		if individual_defs.has(iid):
			local_set[iid] = true
	for _pass in range(4):
		var moved := false
		for iid_key in local_set.keys():
			var iid := str(iid_key)
			if not individual_defs.has(iid):
				continue
			var info := individual_defs[iid] as Dictionary
			var generation := int(info.get("generation", 1))
			var x := float(info.get("x", 0.0))
			for other_key in individual_defs.keys():
				var oid := str(other_key)
				if oid == iid:
					continue
				var other := individual_defs[oid] as Dictionary
				if int(other.get("generation", 1)) != generation:
					continue
				var other_x := float(other.get("x", 0.0))
				var gap := x - other_x
				if absf(gap) >= min_x_distance:
					continue
				var direction := 1.0 if gap >= 0.0 else -1.0
				x = clampf(other_x + direction * min_x_distance, 20.0, 3200.0)
				info["x"] = x
				individual_defs[iid] = info
				moved = true
		if not moved:
			break


func _auto_arrange_population_tree_local(seed_ids: Array) -> void:
	if seed_ids.is_empty():
		return
	_population_reconcile_family_ages()
	_population_normalize_generations()
	if _population_large_layout_active():
		_auto_arrange_population_large_grid()
		_population_arrange_gene_share_families()
		_population_enforce_member_spacing()
		_refresh_population_editor_options()
		return
	var local_ids := _population_local_neighborhood(seed_ids, 24)
	for iid in local_ids:
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		info["y"] = _population_generation_row_y(int(info.get("generation", 1)))
		individual_defs[iid] = info
	for iid in local_ids:
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		if not father_id.is_empty() or not mother_id.is_empty():
			_auto_layout_family(father_id, mother_id)
	for iid in local_ids:
		if not individual_defs.has(iid):
			continue
		var info := individual_defs[iid] as Dictionary
		info["y"] = _population_generation_row_y(int(info.get("generation", 1)))
		individual_defs[iid] = info
	_population_resolve_local_member_spacing(local_ids, 360.0)
	_population_enforce_couple_line_gap_for_members(local_ids)
	_population_arrange_gene_share_families()
	_population_enforce_member_spacing()
	_refresh_population_editor_options()


func _auto_arrange_population_tree_incremental() -> void:
	if population_layout_dirty_ids.is_empty():
		return
	if _population_large_layout_active():
		_population_reconcile_family_ages()
		_population_normalize_generations()
		_auto_arrange_population_large_grid()
		_population_arrange_gene_share_families()
		_population_enforce_member_spacing()
		population_layout_dirty_ids.clear()
		population_local_layout_events = 0
		population_last_global_layout_turn = int(game_state.get("turn", 0))
		return
	var dirty_ids: Array[String] = []
	for key in population_layout_dirty_ids.keys():
		dirty_ids.append(str(key))
	var current_turn := int(game_state.get("turn", 0))
	var total_members := individual_defs.size()
	var simulation_active := bool(game_state.get("started", false)) and (game_auto_demo_running or game_turn_resolving)
	var should_global := (
		not simulation_active
		and (
			dirty_ids.size() > 18
			or population_local_layout_events >= 10
			or (population_local_layout_events >= 3 and current_turn - population_last_global_layout_turn >= maxi(4, 10 - total_members / 30))
		)
	)
	if should_global:
		_auto_arrange_population_tree()
	else:
		_auto_arrange_population_tree_local(dirty_ids)
		population_layout_dirty_ids.clear()
		population_local_layout_events = 0


func _save_population_state_to_disk() -> void:
	if technology_comparison_simulation_mode:
		return
	if not game_state.is_empty():
		_game_sync_allocations()
	if not individual_defs.is_empty():
		_game_refresh_member_own_inbreeding()
	var members: Array = []
	for info_item in individual_defs.values():
		members.append((info_item as Dictionary).duplicate(true))
	var payload := {
		"individuals": members,
		"current_id": current_individual_id,
		"population_average_inbreeding": population_average_inbreeding,
		"protagonist_id": population_protagonist_id,
		"protagonist_baseline_fitness": population_protagonist_baseline_fitness,
		"consciousness_donor_id": population_consciousness_donor_id,
		"gene_shares_enabled": game_gene_shares_enabled,
		"consciousness_enabled": game_consciousness_enabled,
		"acceptance_cheat_enabled": game_acceptance_cheat_enabled,
		"active_research_effect_ids": research_active_effect_ids.keys(),
		"research_progress_cycles": research_progress_cycles.duplicate(true),
		"game_state": game_state,
	}
	var f := FileAccess.open(POPULATION_SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))


func _save_population_state_to_disk_for_auto_turn(_force_save: bool = false) -> void:
	if technology_comparison_simulation_mode:
		return
	_save_population_state_to_disk()


func _load_population_state_from_disk() -> bool:
	if not FileAccess.file_exists(POPULATION_SAVE_PATH):
		return false
	var raw := FileAccess.get_file_as_string(POPULATION_SAVE_PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var root := parsed as Dictionary
	game_state = FitnessGameRules.normalize_state(root.get("game_state", {}) as Dictionary)
	# Old saves used fitness alone as victory. Only the completed objective chain
	# may set victory now.
	if bool(game_state.get("victory", false)) and int(game_state.get("objective_stage", 0)) < 5:
		game_state["victory"] = false
	if bool(game_state.get("victory", false)):
		game_state["game_over"] = false
	if game_intelligence_spin != null:
		game_intelligence_spin.set_value_no_signal(float(game_state["intelligence_allocation"]))
		game_survival_spin.set_value_no_signal(float(game_state["survival_allocation"]))
		game_reproduction_spin.set_value_no_signal(float(game_state["reproduction_allocation"]))
	population_average_inbreeding = clampf(float(root.get("population_average_inbreeding", 0.0)), 0.0, 0.5)
	population_protagonist_id = str(root.get("protagonist_id", ""))
	population_protagonist_baseline_fitness = float(root.get("protagonist_baseline_fitness", 0.0))
	population_consciousness_donor_id = str(root.get("consciousness_donor_id", ""))
	game_gene_shares_enabled = bool(root.get("gene_shares_enabled", false))
	game_consciousness_enabled = bool(root.get("consciousness_enabled", false))
	game_acceptance_cheat_enabled = bool(root.get("acceptance_cheat_enabled", false))
	_refresh_acceptance_cheat_button()
	research_active_effect_ids.clear()
	research_progress_cycles = (root.get("research_progress_cycles", {}) as Dictionary).duplicate(true)
	for effect_item in root.get("active_research_effect_ids", []) as Array:
		var effect_id := str(effect_item)
		if not effect_id.is_empty():
			research_active_effect_ids[effect_id] = true
			research_progress_cycles.erase(effect_id)
	_research_invalidate_effect_cache()
	_refresh_research_effect_toggle_buttons()
	if game_gene_shares_enabled:
		population_view_mode["gene_shares"] = true
	else:
		population_view_mode.erase("gene_shares")
	if game_consciousness_enabled:
		population_view_mode["all_consciousness"] = true
	else:
		population_view_mode.erase("all_consciousness")
		population_view_mode.erase("own_consciousness")
	_refresh_population_view_toggle_buttons()
	if population_average_inbreeding_edit != null:
		population_average_inbreeding_edit.text = _format_population_coefficient(population_average_inbreeding)
	individual_defs.clear()
	for item in root.get("individuals", []) as Array:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var info := FitnessGameRules.ensure_member_state((item as Dictionary).duplicate(true))
		var iid := str(info.get("id", ""))
		if iid.is_empty():
			continue
		if not info.has("x") or not info.has("y"):
			var p := _default_tree_position(int(info.get("generation", 1)), int(info.get("order", 1)))
			info["x"] = p.x
			info["y"] = p.y
		individual_defs[iid] = info
	game_member_inbreeding_dirty = true
	current_individual_id = str(root.get("current_id", ""))
	if not individual_defs.has(population_protagonist_id):
		population_protagonist_id = ""
		population_protagonist_baseline_fitness = 0.0
	if population_protagonist_id.is_empty():
		var default_pid := _find_default_protagonist_id()
		if not default_pid.is_empty():
			population_protagonist_id = default_pid
			population_selected_id = default_pid
	if not individual_defs.has(population_consciousness_donor_id):
		population_consciousness_donor_id = ""
	if current_individual_id.is_empty() and not individual_defs.is_empty():
		current_individual_id = population_protagonist_id if individual_defs.has(population_protagonist_id) else str(individual_defs.keys()[0])
	if population_selected_id.is_empty() or not individual_defs.has(population_selected_id):
		population_selected_id = current_individual_id
	_refresh_population_editor_options()
	_refresh_population_tree_ui()
	return not individual_defs.is_empty()


func _population_node_rect_xy(x: float, y: float, expand: float = 0.0) -> Rect2:
	return PopulationLayoutUtils.population_node_rect_xy(x, y, expand)


func _population_any_overlap() -> bool:
	var ids: Array[String] = []
	for key in individual_defs.keys():
		ids.append(str(key))
	for i in range(ids.size()):
		if not individual_defs.has(ids[i]):
			continue
		var a := _population_rect_from_member(individual_defs[ids[i]] as Dictionary, 14.0)
		for j in range(i + 1, ids.size()):
			if not individual_defs.has(ids[j]):
				continue
			var b := _population_rect_from_member(individual_defs[ids[j]] as Dictionary, 14.0)
			if a.intersects(b):
				return true
	return false


func _population_candidate_parent_clear(child_id: String, father_rect: Rect2, mother_rect: Rect2, trunk_x: float, trunk_top_y: float, trunk_bottom_y: float) -> bool:
	for key in individual_defs.keys():
		var iid := str(key)
		if iid == child_id:
			continue
		var info := individual_defs[iid] as Dictionary
		var rect := _population_rect_from_member(info, 14.0)
		if rect.intersects(father_rect) or rect.intersects(mother_rect):
			return false
		if _population_segment_hits_rect(Vector2(trunk_x, trunk_top_y), Vector2(trunk_x, trunk_bottom_y), rect):
			return false
		if _population_segment_hits_rect(Vector2(father_rect.end.x, father_rect.position.y + father_rect.size.y * 0.5), Vector2(mother_rect.position.x, mother_rect.position.y + mother_rect.size.y * 0.5), rect):
			return false
	return true


func _population_collect_family_segments() -> Array:
	var segments: Array = []
	var families := _collect_family_groups()
	for fam_item in families.values():
		var fam := fam_item as Dictionary
		var father_id := str(fam.get("father", ""))
		var mother_id := str(fam.get("mother", ""))
		var children := fam.get("children", []) as Array
		var has_father := not father_id.is_empty() and individual_defs.has(father_id)
		var has_mother := not mother_id.is_empty() and individual_defs.has(mother_id)
		if not has_father and not has_mother:
			continue
		var parent_mid := Vector2.ZERO
		if has_father and has_mother:
			var f := individual_defs[father_id] as Dictionary
			var m := individual_defs[mother_id] as Dictionary
			var f_center := Vector2(float(f.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH, float(f.get("y", 0.0)) + POPULATION_NODE_HALF_HEIGHT)
			var m_center := Vector2(float(m.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH, float(m.get("y", 0.0)) + POPULATION_NODE_HALF_HEIGHT)
			var left_id := father_id
			var right_id := mother_id
			if f_center.x > m_center.x:
				left_id = mother_id
				right_id = father_id
			var l := individual_defs[left_id] as Dictionary
			var r := individual_defs[right_id] as Dictionary
			var couple_left := Vector2(float(l.get("x", 0.0)) + POPULATION_NODE_WIDTH, float(l.get("y", 0.0)) + POPULATION_NODE_HALF_HEIGHT)
			var couple_right := Vector2(float(r.get("x", 0.0)), float(r.get("y", 0.0)) + POPULATION_NODE_HALF_HEIGHT)
			segments.append({"a": couple_left, "b": couple_right, "owners": [father_id, mother_id]})
			parent_mid = (couple_left + couple_right) * 0.5
		elif has_father:
			var ff := individual_defs[father_id] as Dictionary
			parent_mid = Vector2(float(ff.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH, float(ff.get("y", 0.0)) + POPULATION_NODE_HEIGHT)
		else:
			var mm := individual_defs[mother_id] as Dictionary
			parent_mid = Vector2(float(mm.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH, float(mm.get("y", 0.0)) + POPULATION_NODE_HEIGHT)
		if children.is_empty():
			continue
		var child_tops: Array = []
		for child_item in children:
			var cid := str(child_item)
			if not individual_defs.has(cid):
				continue
			var c := individual_defs[cid] as Dictionary
			child_tops.append({"id": cid, "pt": Vector2(float(c.get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH, float(c.get("y", 0.0)) )})
		if child_tops.is_empty():
			continue
		var trunk_end := parent_mid + Vector2(0.0, 86.0)
		segments.append({"a": parent_mid, "b": trunk_end, "owners": [father_id, mother_id]})
		var sib_y := _population_family_sibling_y(parent_mid, child_tops, father_id, mother_id)
		var min_x := float((child_tops[0] as Dictionary).get("pt", Vector2.ZERO).x)
		var max_x := min_x
		for item in child_tops:
			var p := (item as Dictionary).get("pt", Vector2.ZERO) as Vector2
			min_x = minf(min_x, p.x)
			max_x = maxf(max_x, p.x)
		min_x = minf(min_x, trunk_end.x)
		max_x = maxf(max_x, trunk_end.x)
		segments.append({"a": Vector2(min_x, sib_y), "b": Vector2(max_x, sib_y), "owners": [father_id, mother_id]})
		segments.append({"a": trunk_end, "b": Vector2(trunk_end.x, sib_y), "owners": [father_id, mother_id]})
		for item in child_tops:
			var cid := str((item as Dictionary).get("id", ""))
			var pt := (item as Dictionary).get("pt", Vector2.ZERO) as Vector2
			segments.append({"a": Vector2(pt.x, sib_y), "b": pt, "owners": [cid, father_id, mother_id]})
	return segments


func _population_resolve_layout_occlusion(max_passes: int = 10) -> void:
	for _pass in range(max_passes):
		var changed := false
		var ids: Array[String] = []
		for key in individual_defs.keys():
			ids.append(str(key))
		# Node overlap solve
		for i in range(ids.size()):
			if not individual_defs.has(ids[i]):
				continue
			var a_info := individual_defs[ids[i]] as Dictionary
			var a_rect := _population_rect_from_member(a_info, 12.0)
			for j in range(i + 1, ids.size()):
				if not individual_defs.has(ids[j]):
					continue
				var b_info := individual_defs[ids[j]] as Dictionary
				var b_rect := _population_rect_from_member(b_info, 12.0)
				if not a_rect.intersects(b_rect):
					continue
				b_info["x"] = clampf(float(b_info.get("x", 0.0)) + 170.0, 20.0, 3200.0)
				individual_defs[ids[j]] = b_info
				changed = true
		# Line-through-node solve
		var segments := _population_collect_family_segments()
		for seg_item in segments:
			var seg := seg_item as Dictionary
			var a := seg.get("a", Vector2.ZERO) as Vector2
			var b := seg.get("b", Vector2.ZERO) as Vector2
			var owners := seg.get("owners", []) as Array
			for iid_key in individual_defs.keys():
				var iid := str(iid_key)
				if owners.has(iid):
					continue
				var info := individual_defs[iid] as Dictionary
				var rect := _population_rect_from_member(info, 8.0)
				if not _population_segment_hits_rect(a, b, rect):
					continue
				var dir := (b - a).normalized()
				var normal := Vector2(-dir.y, dir.x)
				if normal.length() < 0.001:
					normal = Vector2(1.0, 0.0)
				var push_x := 160.0 if normal.x >= 0.0 else -160.0
				info["x"] = clampf(float(info.get("x", 0.0)) + push_x, 20.0, 3200.0)
				individual_defs[iid] = info
				changed = true
		# Keep members in the same generation on a consistent row Y to avoid slanted couples.
		for iid_key in individual_defs.keys():
			var iid := str(iid_key)
			var info := individual_defs[iid] as Dictionary
			var gen := maxi(1, int(info.get("generation", 1)))
			var row_y := _population_generation_row_y(gen)
			if absf(float(info.get("y", row_y)) - row_y) > 0.01:
				info["y"] = row_y
				individual_defs[iid] = info
				changed = true
		if not changed:
			break


func _population_overlap_pair_count() -> int:
	var ids: Array[String] = []
	for key in individual_defs.keys():
		ids.append(str(key))
	var count := 0
	for i in range(ids.size()):
		if not individual_defs.has(ids[i]):
			continue
		var a_rect := _population_rect_from_member(individual_defs[ids[i]] as Dictionary, 10.0)
		for j in range(i + 1, ids.size()):
			if not individual_defs.has(ids[j]):
				continue
			var b_rect := _population_rect_from_member(individual_defs[ids[j]] as Dictionary, 10.0)
			if a_rect.intersects(b_rect):
				count += 1
	return count


func _population_layout_metrics() -> Dictionary:
	var segments := _population_collect_family_segments()
	var total_length := 0.0
	for seg_item in segments:
		var seg := seg_item as Dictionary
		var a := seg.get("a", Vector2.ZERO) as Vector2
		var b := seg.get("b", Vector2.ZERO) as Vector2
		total_length += a.distance_to(b)
	var crossings := 0
	for i in range(segments.size()):
		var s1 := segments[i] as Dictionary
		var a1 := s1.get("a", Vector2.ZERO) as Vector2
		var b1 := s1.get("b", Vector2.ZERO) as Vector2
		var o1 := s1.get("owners", []) as Array
		for j in range(i + 1, segments.size()):
			var s2 := segments[j] as Dictionary
			var o2 := s2.get("owners", []) as Array
			var same_owner := false
			for owner in o1:
				if o2.has(owner):
					same_owner = true
					break
			if same_owner:
				continue
			var a2 := s2.get("a", Vector2.ZERO) as Vector2
			var b2 := s2.get("b", Vector2.ZERO) as Vector2
			var hit: Variant = Geometry2D.segment_intersects_segment(a1, b1, a2, b2)
			if hit == null:
				continue
			var p := hit as Vector2
			# Ignore endpoint-touch cases; focus on true crossings.
			if p.distance_to(a1) < 0.8 or p.distance_to(b1) < 0.8 or p.distance_to(a2) < 0.8 or p.distance_to(b2) < 0.8:
				continue
			crossings += 1
	return {
		"crossings": crossings,
		"length": total_length,
		"overlaps": _population_overlap_pair_count()
	}


func _population_layout_cost() -> float:
	var m := _population_layout_metrics()
	var crossings := int(m.get("crossings", 0))
	var overlaps := int(m.get("overlaps", 0))
	var total_length := float(m.get("length", 0.0))
	# Prioritize no overlap/no crossing first, then shortest length.
	return float(overlaps) * 2000000.0 + float(crossings) * 800000.0 + total_length


func _population_parent_mid_x(iid: String) -> float:
	if not individual_defs.has(iid):
		return 860.0
	var info := individual_defs[iid] as Dictionary
	var father_id := str(info.get("father", ""))
	var mother_id := str(info.get("mother", ""))
	var sum_x := 0.0
	var cnt := 0.0
	if not father_id.is_empty() and individual_defs.has(father_id):
		sum_x += float((individual_defs[father_id] as Dictionary).get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
		cnt += 1.0
	if not mother_id.is_empty() and individual_defs.has(mother_id):
		sum_x += float((individual_defs[mother_id] as Dictionary).get("x", 0.0)) + POPULATION_NODE_HALF_WIDTH
		cnt += 1.0
	if cnt > 0.0:
		return sum_x / cnt
	return float(info.get("x", 860.0)) + POPULATION_NODE_HALF_WIDTH


func _population_optimize_non_crossing_short_lines(max_passes: int = 6) -> void:
	if individual_defs.size() <= 2:
		return
	for _pass in range(max_passes):
		var changed := false
		var ids: Array[String] = []
		for key in individual_defs.keys():
			ids.append(str(key))
		ids.sort_custom(func(a: String, b: String) -> bool:
			var ga := int((individual_defs[a] as Dictionary).get("generation", 1))
			var gb := int((individual_defs[b] as Dictionary).get("generation", 1))
			if ga == gb:
				return float((individual_defs[a] as Dictionary).get("x", 0.0)) < float((individual_defs[b] as Dictionary).get("x", 0.0))
			return ga < gb
		)
		for iid in ids:
			if not individual_defs.has(iid):
				continue
			var info := individual_defs[iid] as Dictionary
			var old_x := float(info.get("x", 0.0))
			var gen := maxi(1, int(info.get("generation", 1)))
			var row_y := _population_generation_row_y(gen)
			info["y"] = row_y
			individual_defs[iid] = info
			var parent_mid_x := _population_parent_mid_x(iid)
			var candidates: Array[float] = [
				old_x,
				clampf(parent_mid_x - POPULATION_NODE_HALF_WIDTH, 20.0, 3200.0),
				clampf(old_x - 240.0, 20.0, 3200.0),
				clampf(old_x + 240.0, 20.0, 3200.0),
				clampf(old_x - 120.0, 20.0, 3200.0),
				clampf(old_x + 120.0, 20.0, 3200.0)
			]
			var best_x := old_x
			var best_cost := _population_layout_cost()
			for cx in candidates:
				if absf(cx - old_x) < 0.5:
					continue
				info["x"] = cx
				individual_defs[iid] = info
				var cost := _population_layout_cost()
				if cost + 0.01 < best_cost:
					best_cost = cost
					best_x = cx
			info["x"] = best_x
			individual_defs[iid] = info
			if absf(best_x - old_x) > 0.5:
				changed = true
		# Keep clean between passes
		_population_resolve_layout_occlusion(3)
		if not changed:
			break


func _refresh_population_graph_lines_only() -> void:
	if population_tree_view == null:
		return
	var centers: Dictionary = {}
	var anchors_map: Dictionary = {}
	for iid_key in population_node_buttons.keys():
		var iid := str(iid_key)
		var node := population_node_buttons[iid] as Button
		if node == null:
			continue
		var center_pt := node.position + node.custom_minimum_size * 0.5
		centers[iid] = center_pt
		anchors_map[iid] = {
			"center": center_pt,
			"top": node.position + Vector2(node.custom_minimum_size.x * 0.5, 0.0),
			"bottom": node.position + Vector2(node.custom_minimum_size.x * 0.5, node.custom_minimum_size.y),
			"left": node.position + Vector2(-POPULATION_DOT_RADIUS, node.custom_minimum_size.y * 0.5),
			"right": node.position + Vector2(node.custom_minimum_size.x + POPULATION_DOT_RADIUS, node.custom_minimum_size.y * 0.5)
		}
	var links: Array = []
	var families: Array = []
	for fam in _collect_family_groups().values():
		var fam_dict := (fam as Dictionary).duplicate(true)
		var father_id := str(fam_dict.get("father", ""))
		var mother_id := str(fam_dict.get("mother", ""))
		var has_father := not father_id.is_empty() and anchors_map.has(father_id)
		var has_mother := not mother_id.is_empty() and anchors_map.has(mother_id)
		var parent_mid := Vector2.ZERO
		if has_father and has_mother:
			var father_center := (anchors_map[father_id] as Dictionary).get("center", Vector2.ZERO) as Vector2
			var mother_center := (anchors_map[mother_id] as Dictionary).get("center", Vector2.ZERO) as Vector2
			var left_id := father_id if father_center.x <= mother_center.x else mother_id
			var right_id := mother_id if left_id == father_id else father_id
			parent_mid = (
				(anchors_map[left_id] as Dictionary).get("right", Vector2.ZERO) as Vector2
				+ (anchors_map[right_id] as Dictionary).get("left", Vector2.ZERO) as Vector2
			) * 0.5
		elif has_father:
			parent_mid = (anchors_map[father_id] as Dictionary).get("bottom", Vector2.ZERO) as Vector2
		elif has_mother:
			parent_mid = (anchors_map[mother_id] as Dictionary).get("bottom", Vector2.ZERO) as Vector2
		var child_tops: Array = []
		for child_item in fam_dict.get("children", []) as Array:
			var child_id := str(child_item)
			if anchors_map.has(child_id):
				child_tops.append((anchors_map[child_id] as Dictionary).get("top", Vector2.ZERO) as Vector2)
		if parent_mid != Vector2.ZERO and not child_tops.is_empty():
			fam_dict["sibling_y"] = _population_family_sibling_y(parent_mid, child_tops, father_id, mother_id)
		if not _population_large_layout_active() or _population_family_has_focus_or_alive_member(fam_dict):
			families.append(fam_dict.duplicate(true))
		for child_item in fam_dict.get("children", []) as Array:
			var child_id := str(child_item)
			if not father_id.is_empty():
				links.append({"from": father_id, "to": child_id})
			if not mother_id.is_empty():
				links.append({"from": mother_id, "to": child_id})
	population_tree_view.set_graph(links, centers, families, anchors_map, {}, _population_gene_contribution_links())
	_update_population_editor_overlay()


func _population_tree_pos_from_viewport(viewport_pos: Vector2) -> Vector2:
	if population_viewport == null:
		return viewport_pos
	var vp_local := population_viewport.get_global_transform().affine_inverse() * viewport_pos
	return (vp_local - population_view_pan) / population_view_zoom


func _population_node_dot_side(local_pos: Vector2, node_size: Vector2) -> String:
	var mid_y := node_size.y * 0.5
	var hit_radius := 22.0
	var left_center := Vector2(POPULATION_DOT_RADIUS, mid_y)
	var right_center := Vector2(node_size.x - POPULATION_DOT_RADIUS, mid_y)
	if absf(local_pos.y - mid_y) > hit_radius:
		return ""
	if local_pos.distance_to(left_center) <= hit_radius:
		return "left"
	if local_pos.distance_to(right_center) <= hit_radius:
		return "right"
	return ""


func _auto_layout_family(father_id: String, mother_id: String) -> void:
	var children: Array[String] = []
	for info_item in individual_defs.values():
		var info := info_item as Dictionary
		if str(info.get("father", "")) == father_id and str(info.get("mother", "")) == mother_id:
			children.append(str(info.get("id", "")))
	if children.is_empty():
		return
	children.sort()
	var mid_x := 0.0
	var count_parent := 0
	var parent_y := 120.0
	var parent_gen := 0
	if not father_id.is_empty() and individual_defs.has(father_id):
		var father := individual_defs[father_id] as Dictionary
		mid_x += float(father.get("x", 0.0))
		parent_y = maxf(parent_y, float(father.get("y", 120.0)))
		parent_gen = maxi(parent_gen, int(father.get("generation", 1)))
		count_parent += 1
	if not mother_id.is_empty() and individual_defs.has(mother_id):
		var mother := individual_defs[mother_id] as Dictionary
		mid_x += float(mother.get("x", 0.0))
		parent_y = maxf(parent_y, float(mother.get("y", 120.0)))
		parent_gen = maxi(parent_gen, int(mother.get("generation", 1)))
		count_parent += 1
	if count_parent > 0:
		mid_x /= float(count_parent)
	else:
		var first_child := individual_defs[children[0]] as Dictionary
		mid_x = float(first_child.get("x", 220.0))
	var child_y := parent_y + 400.0
	var spacing := 360.0
	var start_x := mid_x - spacing * (float(children.size() - 1) * 0.5)
	for i in range(children.size()):
		var cid := children[i]
		if not individual_defs.has(cid):
			continue
		var child := individual_defs[cid] as Dictionary
		child["x"] = start_x + float(i) * spacing
		child["y"] = child_y
		individual_defs[cid] = child


func _population_collect_descendants(root_id: String) -> Array[String]:
	var out: Array[String] = []
	if root_id.is_empty():
		return out
	var stack: Array[String] = [root_id]
	var visited: Dictionary = {}
	while not stack.is_empty():
		var current := str(stack.pop_back())
		if visited.has(current):
			continue
		visited[current] = true
		for info_item in individual_defs.values():
			var info := info_item as Dictionary
			var iid := str(info.get("id", ""))
			if iid.is_empty() or iid == root_id:
				continue
			if str(info.get("father", "")) == current or str(info.get("mother", "")) == current:
				if not visited.has(iid):
					out.append(iid)
					stack.append(iid)
	return out


func _population_shift_members_x(member_ids: Array[String], delta_x: float) -> void:
	if absf(delta_x) < 0.001:
		return
	for member_id in member_ids:
		if not individual_defs.has(member_id):
			continue
		var info := individual_defs[member_id] as Dictionary
		info["x"] = clampf(float(info.get("x", 0.0)) + delta_x, 20.0, 3200.0)
		individual_defs[member_id] = info


func _population_local_parent_pair_cost(child_id: String, father_id: String, mother_id: String, father_x: float, mother_x: float, parent_y: float) -> float:
	var node_w := POPULATION_NODE_WIDTH
	var node_h := POPULATION_NODE_HEIGHT
	var father_rect := _population_rect_from_member_xy(father_x, parent_y, 6.0)
	var mother_rect := _population_rect_from_member_xy(mother_x, parent_y, 6.0)
	var child := individual_defs[child_id] as Dictionary
	var child_center_x := float(child.get("x", 0.0)) + node_w * 0.5
	var child_top_y := float(child.get("y", 0.0))
	var corridor := Rect2(
		Vector2(father_x + node_w - 2.0, parent_y + node_h * 0.5 - 18.0),
		Vector2(maxf(0.0, mother_x - (father_x + node_w) + 4.0), 36.0)
	)
	var trunk_x := (father_x + node_w + mother_x) * 0.5
	var trunk_top := parent_y + POPULATION_NODE_HALF_HEIGHT
	var overlap_penalty := 0.0
	var corridor_penalty := 0.0
	var trunk_penalty := 0.0
	for other_key in individual_defs.keys():
		var oid := str(other_key)
		if oid == child_id or oid == father_id or oid == mother_id:
			continue
		var other_rect := _population_rect_from_member(individual_defs[oid] as Dictionary, 6.0)
		if father_rect.intersects(other_rect) or mother_rect.intersects(other_rect):
			overlap_penalty += 10000.0
		if corridor.size.x > 2.0 and corridor.intersects(other_rect):
			corridor_penalty += 4000.0
		if _population_segment_hits_rect(Vector2(trunk_x, trunk_top), Vector2(trunk_x, child_top_y), other_rect):
			trunk_penalty += 1400.0
	var preferred_parent_distance := POPULATION_NODE_WIDTH + POPULATION_DOT_RADIUS * 2.0 + 72.0
	var gap_penalty := absf((mother_x - father_x) - preferred_parent_distance) * 2.6
	var center_penalty := absf(trunk_x - child_center_x) * 1.1
	var vertical_penalty := absf((child_top_y - parent_y) - 400.0) * 0.45
	return overlap_penalty + corridor_penalty + trunk_penalty + gap_penalty + center_penalty + vertical_penalty


func _population_local_parent_pair_is_clear(child_id: String, father_id: String, mother_id: String, father_x: float, mother_x: float, parent_y: float) -> bool:
	var node_w := POPULATION_NODE_WIDTH
	var node_h := POPULATION_NODE_HEIGHT
	var father_rect := _population_rect_from_member_xy(father_x, parent_y, 6.0)
	var mother_rect := _population_rect_from_member_xy(mother_x, parent_y, 6.0)
	var child := individual_defs[child_id] as Dictionary
	var child_top_y := float(child.get("y", 0.0))
	var corridor := Rect2(
		Vector2(father_x + node_w - 2.0, parent_y + node_h * 0.5 - 18.0),
		Vector2(maxf(0.0, mother_x - (father_x + node_w) + 4.0), 36.0)
	)
	var trunk_x := (father_x + node_w + mother_x) * 0.5
	var trunk_top := parent_y + POPULATION_NODE_HALF_HEIGHT
	for other_key in individual_defs.keys():
		var oid := str(other_key)
		if oid == child_id or oid == father_id or oid == mother_id:
			continue
		var other_rect := _population_rect_from_member(individual_defs[oid] as Dictionary, 6.0)
		if father_rect.intersects(other_rect) or mother_rect.intersects(other_rect):
			return false
		if corridor.size.x > 2.0 and corridor.intersects(other_rect):
			return false
		if _population_segment_hits_rect(Vector2(trunk_x, trunk_top), Vector2(trunk_x, child_top_y), other_rect):
			return false
	return true


func _population_optimize_new_parent_pair(child_id: String, father_id: String, mother_id: String, original_child_x: float) -> void:
	if not individual_defs.has(child_id) or not individual_defs.has(father_id) or not individual_defs.has(mother_id):
		return
	var child := individual_defs[child_id] as Dictionary
	var child_x := float(child.get("x", 0.0))
	var child_y := float(child.get("y", 0.0))
	var best_cost := INF
	var best_valid_cost := INF
	var best_father_x := float((individual_defs[father_id] as Dictionary).get("x", child_x - 150.0))
	var best_mother_x := float((individual_defs[mother_id] as Dictionary).get("x", child_x + 150.0))
	var best_parent_y := minf(float((individual_defs[father_id] as Dictionary).get("y", 120.0)), float((individual_defs[mother_id] as Dictionary).get("y", 120.0)))
	var found_valid := false
	var parent_y_candidates := [400.0, 360.0, 440.0, 500.0, 600.0]
	var mid_offsets := [0.0, -120.0, 120.0, -240.0, 240.0, -360.0, 360.0]
	var gap_candidates := [356.0, 380.0, 420.0, 460.0, 520.0]
	for dy in parent_y_candidates:
		var candidate_parent_y := clampf(child_y - float(dy), 40.0, 1800.0)
		for mid_offset in mid_offsets:
			var mid_x := child_x + POPULATION_NODE_HALF_WIDTH + float(mid_offset)
			for gap_value in gap_candidates:
				var father_x := clampf(mid_x - float(gap_value) * 0.5 - POPULATION_NODE_HALF_WIDTH, 20.0, 3200.0)
				var mother_x := clampf(mid_x + float(gap_value) * 0.5 - POPULATION_NODE_HALF_WIDTH, 20.0, 3200.0)
				var minimum_parent_distance := POPULATION_NODE_WIDTH + POPULATION_DOT_RADIUS * 2.0 + 64.0
				if father_x + minimum_parent_distance > mother_x:
					mother_x = father_x + minimum_parent_distance
					if mother_x > 3200.0:
						continue
				var is_clear := _population_local_parent_pair_is_clear(child_id, father_id, mother_id, father_x, mother_x, candidate_parent_y)
				var cost := _population_local_parent_pair_cost(child_id, father_id, mother_id, father_x, mother_x, candidate_parent_y)
				if is_clear and cost < best_valid_cost:
					best_valid_cost = cost
					best_cost = cost
					best_father_x = father_x
					best_mother_x = mother_x
					best_parent_y = candidate_parent_y
					found_valid = true
				elif not found_valid and cost < best_cost:
					best_cost = cost
					best_father_x = father_x
					best_mother_x = mother_x
					best_parent_y = candidate_parent_y
	var father := individual_defs[father_id] as Dictionary
	var mother := individual_defs[mother_id] as Dictionary
	father["x"] = best_father_x
	father["y"] = best_parent_y
	mother["x"] = best_mother_x
	mother["y"] = best_parent_y
	individual_defs[father_id] = father
	individual_defs[mother_id] = mother
	var new_child_x := clampf((best_father_x + POPULATION_NODE_HALF_WIDTH + best_mother_x + POPULATION_NODE_HALF_WIDTH) * 0.5 - POPULATION_NODE_HALF_WIDTH, 20.0, 3200.0)
	var child_dx := new_child_x - original_child_x
	child["x"] = new_child_x
	individual_defs[child_id] = child
	_population_shift_members_x(_population_collect_descendants(child_id), child_dx)


func _is_ancestor_individual(ancestor_id: String, descendant_id: String) -> bool:
	if ancestor_id.is_empty() or descendant_id.is_empty() or ancestor_id == descendant_id:
		return false
	var stack: Array[String] = [descendant_id]
	var visited: Dictionary = {}
	while not stack.is_empty():
		var cur: String = str(stack.pop_back())
		if visited.has(cur):
			continue
		visited[cur] = true
		if not individual_defs.has(cur):
			continue
		var info := individual_defs[cur] as Dictionary
		var father_id := str(info.get("father", ""))
		var mother_id := str(info.get("mother", ""))
		if father_id == ancestor_id or mother_id == ancestor_id:
			return true
		if not father_id.is_empty():
			stack.append(father_id)
		if not mother_id.is_empty():
			stack.append(mother_id)
	return false


func _is_anomalous_family_pair(father_id: String, mother_id: String) -> bool:
	if father_id.is_empty() or mother_id.is_empty():
		return false
	if not individual_defs.has(father_id) or not individual_defs.has(mother_id):
		return false
	var gen_f := int((individual_defs[father_id] as Dictionary).get("generation", 1))
	var gen_m := int((individual_defs[mother_id] as Dictionary).get("generation", 1))
	if abs(gen_f - gen_m) >= 2:
		return true
	if _is_ancestor_individual(father_id, mother_id) or _is_ancestor_individual(mother_id, father_id):
		return true
	return false
