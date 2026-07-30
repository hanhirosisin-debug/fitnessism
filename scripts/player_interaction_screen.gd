class_name PlayerInteractionScreen
extends Control

signal back_requested
signal research_requested
signal comparison_requested
signal individual_selected(individual_id: String)
signal action_requested(action_type: String, target_id: String)
signal research_action_requested(technology_id: String)
signal cheat_mode_toggled(enabled: bool)
signal survival_tick_requested
signal desk_pause_changed(paused: bool)
signal desk_speed_changed(speed: float)
signal campaign_enter_requested
signal skip_task_requested
signal practice_celebrate_finished
signal desk_view_toggled(mode: String)
signal task_jump_requested(beat_id: String)

const ResearchUnlockRegistry = preload("res://scripts/research_unlock_registry.gd")
const ResearchStoryArchive = preload("res://scripts/research_story_archive.gd")

const FONT_SCALE := 1.18
const CARD_SIZE := Vector2(210.0, 300.0)
const SMALL_CARD_SIZE := Vector2(250.0, 310.0)
const SLOT_SIZE := Vector2(210.0, 210.0)
const PROCESS_SECONDS := 0.80
const OPENING_PROCESS_SECONDS := 1.6
const OPENING_SURVIVAL_SECONDS := 5.0
## Funds are light friction; growth and breeding carry the load.
const OPENING_SURVIVAL_COST := 2.0
const OPENING_GROWTH_COST := 2.0
const OPENING_TEST_FUNDS := 32.0
const OPENING_WORK_GAIN := 6.0
const OPENING_RECRUIT_COST := 4.0
const OPENING_REPRODUCE_COST := 2.0
## Opening consciousness ops stay cheap so late acts don't soft-lock on 38/45 resource gates.
const OPENING_COPY_COST := 8.0
const OPENING_TRANSFER_COST := 10.0
const DESK_SPEEDS: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0, 16.0]
const CARD_OVERLAP_GAP := 14.0
const CARD_SPAWN_STEP := Vector2(230.0, 320.0)


class RingProgress:
	extends Control

	var value := 0.0:
		set(v):
			value = clampf(v, 0.0, 1.0)
			queue_redraw()

	var track_color := Color(0.12, 0.18, 0.22, 0.95)
	var fill_color := Color(0.45, 0.88, 0.98, 0.98)
	var line_width := 7.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.46
		draw_arc(center, radius, 0.0, TAU, 72, track_color, line_width, true)
		if value > 0.001:
			draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + value * TAU, 72, fill_color, line_width, true)


class DeskToken:
	extends Button

	signal token_clicked(token: DeskToken)
	signal token_released(token: DeskToken)

	var token_key := ""
	var token_kind := ""
	var payload_id := ""
	var action_id := ""
	var drag_active := false
	var drag_moved := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index != MOUSE_BUTTON_LEFT:
				return
			if mb.pressed:
				drag_active = true
				drag_moved = false
				move_to_front()
				accept_event()
			else:
				if not drag_active:
					return
				drag_active = false
				# Defer emit: caller may hide/disable this button synchronously and crash on _gui_input return.
				if drag_moved:
					call_deferred("_emit_token_released")
				else:
					call_deferred("_emit_token_clicked")
				accept_event()
		elif event is InputEventMouseMotion and drag_active:
			var motion := event as InputEventMouseMotion
			position += motion.relative
			if motion.relative.length() > 0.25:
				drag_moved = true
			accept_event()

	func _emit_token_released() -> void:
		if is_instance_valid(self):
			token_released.emit(self)

	func _emit_token_clicked() -> void:
		if is_instance_valid(self):
			token_clicked.emit(self)


var data: Dictionary = {}
var built := false
var selected_id := ""
var selected_kind := "member"
var selected_action := ""
var token_positions: Dictionary = {}
var token_home_positions: Dictionary = {}  # home positions for tool/individual cards
var desk_tokens: Dictionary = {}
var slot_tokens: Dictionary = {}
var slot_progress: Dictionary = {}
var slot_rings: Dictionary = {}
var slot_timer_labels: Dictionary = {}
var slot_drop_panels: Dictionary = {}
var slot_held_icons: Dictionary = {}
var process_tween: Tween  # legacy full-desk tween; opening uses slot_process_tweens
var slot_process_tweens: Dictionary = {}  # action_id -> Tween
var slot_fly_tweens: Dictionary = {}  # action_id -> Tween
var absorb_tween: Tween
var opening_survival_tween: Tween
var opening_survival_progress := 0.0
var last_desk_mode := ""
var survival_fund_held := false
var survival_absorbing := false
var desk_paused := false
var desk_speed := 1.0
var desk_speed_index := 1
var texture_cache: Dictionary = {}
var committed_token_keys: Dictionary = {}  # action_id -> token_key (Cultist-style: hide from desk while committed to slot)
var committed_token_homes: Dictionary = {}  # action_id -> Vector2 home position before commit

var desktop_area: Control
var desk_backdrop: TextureRect
var inspector_panel: PanelContainer
var inspector_box: VBoxContainer
var message_label: Label
var cheat_btn: Button
var title_label: Label
var back_btn: Button
var research_btn: Button
var skip_task_btn: Button
var quit_btn: Button
var pause_btn: Button
var normal_speed_btn: Button
var fast_speed_btn: Button
var status_health_lbl: Button
var status_daylight_lbl: Button
var status_speed_lbl: Label
var bottom_bar: PanelContainer
var ending_panel: PanelContainer
var act_banner_lbl: Label
var practice_celebrate_tween: Tween
var practice_celebrate_active := false
var task_list_btn: Button
var task_list_panel: PanelContainer
var task_list_box: VBoxContainer
var desk_view_panel: PanelContainer
var desk_view_buttons: Dictionary = {}
var desk_view_modes: Dictionary = {}
var desk_view_unlocks: Dictionary = {}
var desk_rebuild_queued := false


func _ready() -> void:
	_build_ui()
	_rebuild_desk_now()
	set_process(true)


func _process(_delta: float) -> void:
	_refresh_slot_timers()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		match key.keycode:
			KEY_SPACE:
				_toggle_desk_pause()
				get_viewport().set_input_as_handled()
			KEY_N:
				_set_desk_speed_index(1)
				get_viewport().set_input_as_handled()
			KEY_M:
				_set_desk_speed_index(maxi(desk_speed_index, 2) if desk_speed_index < 2 else mini(desk_speed_index + 1, DESK_SPEEDS.size() - 1))
				get_viewport().set_input_as_handled()


func set_data(next_data: Dictionary) -> void:
	data = next_data.duplicate(true)
	var mode := str(data.get("desk_mode", "full"))
	var opening := mode == "opening"
	desk_view_modes = (data.get("desk_view_modes", {}) as Dictionary).duplicate(true)
	desk_view_unlocks = (data.get("desk_view_unlocks", {}) as Dictionary).duplicate(true)
	if data.has("desk_paused"):
		desk_paused = bool(data.get("desk_paused", false))
	if data.has("desk_speed"):
		_sync_desk_speed_from_value(float(data.get("desk_speed", 1.0)))
	if mode != last_desk_mode:
		# Clear pre-selection on opening switch so inspector doesn't pop on an empty desk.
		if opening:
			selected_id = ""
			selected_kind = ""
			_clear_opening_token_positions()
			survival_fund_held = false
			survival_absorbing = false
			slot_held_icons.clear()
		else:
			survival_fund_held = false
			survival_absorbing = false
			slot_held_icons.clear()
		last_desk_mode = mode
		opening_survival_progress = 0.0
	if not opening:
		_stop_opening_survival_loop(true)
		var preferred_id := str(data.get("selected_id", data.get("protagonist_id", "")))
		if _find_member(preferred_id).is_empty():
			preferred_id = str(data.get("protagonist_id", ""))
		selected_id = preferred_id
		selected_kind = "member"
	elif selected_kind == "member" and _find_member(selected_id).is_empty():
		selected_id = ""
		selected_kind = ""
	if not built:
		_build_ui()
	_ensure_bottom_chrome()
	# Never tear down desk synchronously in set_data: breed/recruit actions often mutate data in the signal stack.
	_queue_desk_rebuild()
	_refresh_bottom_chrome()
	_apply_desk_time_scale()


func _queue_desk_rebuild() -> void:
	if desk_rebuild_queued:
		return
	desk_rebuild_queued = true
	call_deferred("_flush_desk_rebuild")


func _flush_desk_rebuild() -> void:
	desk_rebuild_queued = false
	if not is_inside_tree():
		return
	# Never tear down desk mid-drag.
	if _any_desk_token_dragging():
		_queue_desk_rebuild()
		return
	_rebuild_desk_now()


func _any_desk_token_dragging() -> bool:
	for key in desk_tokens.keys():
		var token := desk_tokens[key] as DeskToken
		if token != null and is_instance_valid(token) and token.drag_active:
			return true
	return false


func _refresh() -> void:
	## Public entry: always queue deferred rebuild to avoid crashes from tearing down nodes in the signal stack.
	_queue_desk_rebuild()


func _rebuild_desk_now() -> void:
	if not built:
		return
	var keep_task_list_open := task_list_panel != null and is_instance_valid(task_list_panel) and task_list_panel.visible
	_capture_opening_survival_progress()
	_refresh_mode_chrome()
	_refresh_cheat_button()
	_save_existing_token_positions()
	_clear_children(desktop_area, [inspector_panel, desk_backdrop])
	ending_panel = null
	act_banner_lbl = null
	desk_view_panel = null
	desk_view_buttons.clear()
	task_list_panel = null
	task_list_box = null
	desk_tokens.clear()
	slot_tokens.clear()
	slot_progress.clear()
	slot_rings.clear()
	slot_timer_labels.clear()
	slot_drop_panels.clear()
	committed_token_keys.clear()
	committed_token_homes.clear()
	_kill_all_slot_process_tweens()
	_ensure_desk_backdrop()
	# On rebuild, clear held icons on non-survival slots so cooldown finish doesn't leave coins stuck and lock the slot.
	var keep_survival := survival_fund_held and slot_held_icons.has("survival")
	var survival_icon := str(slot_held_icons.get("survival", ""))
	slot_held_icons.clear()
	if keep_survival and not survival_icon.is_empty():
		slot_held_icons["survival"] = survival_icon
	var opening := str(data.get("desk_mode", "full")) == "opening"
	if opening:
		_build_opening_start()
		_refresh_inspector()
		_refresh_bottom_chrome()
		if keep_task_list_open:
			_ensure_task_list_panel()
			if task_list_panel != null:
				task_list_panel.visible = true
		_apply_desk_time_scale()
		return
	if inspector_panel != null:
		inspector_panel.visible = true
	_build_campaign_banner()
	_build_slots()
	_build_cards()
	_refresh_inspector()
	_refresh_bottom_chrome()
	_apply_desk_time_scale()
	if keep_task_list_open:
		_ensure_task_list_panel()
		if task_list_panel != null:
			task_list_panel.visible = true


func _build_ui() -> void:
	if built:
		return
	built = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var bg := ColorRect.new()
	bg.color = Color(0.014, 0.018, 0.026, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var topbar := HBoxContainer.new()
	topbar.custom_minimum_size = Vector2(0.0, 86.0)
	topbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_theme_constant_override("separation", 14)
	root.add_child(topbar)
	var title_label_text := "Life Desk: drag cards into slots"
	title_label = _label(title_label_text, 34, Color(0.94, 0.95, 0.98))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(title_label)
	message_label = _label("Drag cards or slots. Drop individual cards into valid slots; actions fire when the timer completes.", 22, Color(0.78, 0.84, 0.92))
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(message_label)
	back_btn = _button("Back to list", Vector2(190, 58))
	back_btn.pressed.connect(func() -> void: back_requested.emit())
	topbar.add_child(back_btn)
	skip_task_btn = _button("Next task", Vector2(160, 58))
	skip_task_btn.tooltip_text = "Skip the current task and advance."
	skip_task_btn.pressed.connect(func() -> void: skip_task_requested.emit())
	skip_task_btn.visible = false
	topbar.add_child(skip_task_btn)
	task_list_btn = _button("Task list", Vector2(160, 58))
	task_list_btn.tooltip_text = "Open task list; jump to each task's standard setup."
	task_list_btn.pressed.connect(_toggle_task_list_panel)
	task_list_btn.visible = false
	topbar.add_child(task_list_btn)
	research_btn = _button("Tech Tree", Vector2(140, 58))
	research_btn.pressed.connect(func() -> void: research_requested.emit())
	topbar.add_child(research_btn)
	cheat_btn = _button("QA Cheat: OFF", Vector2(210, 58))
	cheat_btn.toggle_mode = true
	cheat_btn.tooltip_text = "On: force stages, top up budget, allow negative resources, force breeding success. Off: normal rules."
	cheat_btn.toggled.connect(func(pressed: bool) -> void: cheat_mode_toggled.emit(pressed))
	topbar.add_child(cheat_btn)
	quit_btn = _button("Quit game", Vector2(170, 58))
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	quit_btn.visible = false
	topbar.add_child(quit_btn)

	var desk_panel := PanelContainer.new()
	desk_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desk_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desk_panel.add_theme_stylebox_override("panel", _style(Color(0.025, 0.033, 0.041, 1.0), Color(0.11, 0.23, 0.27, 1.0), 2, 0))
	root.add_child(desk_panel)

	desktop_area = Control.new()
	desktop_area.clip_contents = false
	desktop_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desk_panel.add_child(desktop_area)
	_ensure_desk_backdrop()

	inspector_panel = _panel_box(Vector2(520, 420), Color(0.040, 0.046, 0.065, 0.96), Color(0.25, 0.35, 0.52, 0.86))
	inspector_panel.position = Vector2(2620, 110)
	desktop_area.add_child(inspector_panel)
	var inspector_margin := _margin(16, 14, 16, 14)
	inspector_panel.add_child(inspector_margin)
	inspector_box = VBoxContainer.new()
	inspector_box.add_theme_constant_override("separation", 10)
	inspector_margin.add_child(inspector_box)

	_ensure_bottom_chrome()


func _clear_opening_token_positions() -> void:
	var doomed: Array[String] = []
	for key in token_positions.keys():
		var k := str(key)
		if (
			k.begins_with("slot:")
			or k.begins_with("job:")
			or k.begins_with("resource:")
			or k.begins_with("card:")
			or k.begins_with("research:")
			or k.begins_with("story:")
		):
			doomed.append(k)
	for k in doomed:
		token_positions.erase(k)
		token_home_positions.erase(k)


func _build_campaign_banner() -> void:
	# Campaign desk skips chapter banner; hints use bottom bar / quiet labels.
	pass


func _build_opening_start() -> void:
	_capture_opening_survival_progress()
	_stop_opening_survival_loop(false)
	survival_absorbing = false
	if absorb_tween != null and absorb_tween.is_valid():
		absorb_tween.kill()
	absorb_tween = null

	var chapter := data.get("opening_chapter", {}) as Dictionary
	var flags := data.get("dredge", {}) as Dictionary
	if flags.is_empty():
		flags = {
			"work": true, "survival": true, "growth": true, "body": true, "funds": true, "job": true,
		}
	_hide_ending_panel()
	_refresh_act_banner()
	_build_desk_view_toggles()
	_ensure_task_list_panel()

	# Reuse existing elements: slots and cards appear gradually with progress.
	var slots: Array[Dictionary] = []
	if bool(flags.get("work", true)):
		slots.append({"id": "work", "label": "Work", "hint": "Drop Menial Labor", "icon": "res://assets/slots/work.png"})
	if bool(flags.get("survival", true)):
		var survival_hint := "Each full cycle = absorb funds and advance one year" if bool((data.get("opening_chapter", {}) as Dictionary).get("body_done", false)) else "Auto-absorbs funds; each cycle also advances one year"
		slots.append({"id": "survival", "label": "Survival", "hint": survival_hint, "icon": "res://assets/slots/survival.png"})
	if bool(flags.get("growth", true)):
		slots.append({"id": "growth", "label": "Growth", "hint": "Drop body (primary) or funds", "icon": "res://assets/slots/growth.png"})
	if bool(flags.get("give", false)):
		slots.append({"id": "give", "label": "Give", "hint": "Drop kin or self", "icon": "res://assets/slots/give.png"})
	if bool(flags.get("reproduce", false)):
		var breed_cost := float(data.get("opening_reproduce_cost", OPENING_REPRODUCE_COST))
		slots.append({
			"id": "reproduce",
			"label": "Breed",
			"hint": "Drop mate candidate | costs %s" % _fmt(breed_cost),
			"icon": "res://assets/slots/reproduce.png",
		})
	if bool(flags.get("research_slot", false)):
		slots.append({"id": "research", "label": "Research", "hint": "Drop tech card to advance", "icon": "res://assets/slots/research.png"})
	if bool(flags.get("outsider", false)):
		var recruit_cost := float(data.get("opening_recruit_cost", OPENING_RECRUIT_COST))
		slots.append({
			"id": "outsider",
			"label": "Recruit",
			"hint": "Costs %s funds" % _fmt(recruit_cost),
			"icon": "res://assets/slots/outsider.png",
		})
	if bool(flags.get("consciousness", false)):
		slots.append({"id": "copy_consciousness", "label": "Copy Mind", "hint": "Drop recipient", "icon": "res://assets/slots/give.png"})
		slots.append({"id": "transfer", "label": "Transfer Mind", "hint": "Drop recipient", "icon": "res://assets/slots/reproduce.png"})

	for i in range(slots.size()):
		var slot := slots[i] as Dictionary
		var action_id := str(slot.get("id", ""))
		var token := _make_verb_slot(
			action_id,
			str(slot.get("label", action_id)),
			str(slot.get("hint", "")),
			str(slot.get("icon", "")),
			action_id == "survival"
		)
		var row := i / 6
		var col := i % 6
		_place_token(token, Vector2(100.0 + float(col) * 240.0, 130.0 + float(row) * 230.0), true)
		desktop_area.add_child(token)
		_register_token(token)

	var protagonist := data.get("protagonist", {}) as Dictionary
	var funds := float(data.get("opening_funds", protagonist.get("energy", OPENING_TEST_FUNDS)))
	if bool(flags.get("job", true)):
		_add_opening_job_card(Vector2(100.0, 620.0))
	if bool(flags.get("body", true)) and not protagonist.is_empty():
		_add_opening_body_card(protagonist, Vector2(360.0, 590.0))
	if bool(flags.get("funds", true)):
		_add_opening_daylight_card(funds, Vector2(640.0, 620.0))

	# Existing individual/research cards: add a little each time
	var card_x := 100.0
	var card_y := 980.0
	if bool(flags.get("relative_card", false)):
		var relatives := data.get("relatives", []) as Array
		var mate_id := ""
		if bool(flags.get("mate_card", false)):
			var cands := data.get("candidates", []) as Array
			if not cands.is_empty():
				mate_id = str((cands[0] as Dictionary).get("id", ""))
		if not relatives.is_empty():
			var rel := relatives[0] as Dictionary
			# Don't show the same person as both kin and mate card.
			if str(rel.get("id", "")) != mate_id:
				_add_member_card(rel, "Kin", Vector2(card_x, card_y), CARD_SIZE)
				card_x += 280.0
	if bool(flags.get("mate_card", false)):
		var candidates := data.get("candidates", []) as Array
		# Cap at 2 mate cards: prefer freshly recruited over task-preset 'Mate'.
		var shown_ids: Dictionary = {}
		var shown := 0
		var prefer_id := str(data.get("selected_id", ""))
		if prefer_id.is_empty():
			prefer_id = str((data.get("game_state", {}) as Dictionary).get("last_recruited_id", ""))
		if not prefer_id.is_empty():
			for item in candidates:
				var info := item as Dictionary
				if str(info.get("id", "")) != prefer_id:
					continue
				_add_member_card(info, str(info.get("tag", "Mate")), Vector2(card_x, card_y), CARD_SIZE)
				shown_ids[prefer_id] = true
				card_x += 280.0
				shown += 1
				break
		for item in candidates:
			if shown >= 2:
				break
			var info := item as Dictionary
			var cid := str(info.get("id", ""))
			if cid.is_empty() or shown_ids.has(cid):
				continue
			_add_member_card(info, str(info.get("tag", "Mate")), Vector2(card_x, card_y), CARD_SIZE)
			shown_ids[cid] = true
			card_x += 280.0
			shown += 1
	if bool(flags.get("child_cards", false)):
		var children := data.get("children", []) as Array
		var shown := 0
		for item in children:
			if shown >= 2:
				break
			_add_member_card(item as Dictionary, "Offspring", Vector2(card_x, card_y), CARD_SIZE)
			card_x += 280.0
			shown += 1
	if bool(flags.get("research_card", false)) or bool(flags.get("research_slot", false)):
		_build_opening_research_cards()

	if inspector_panel != null:
		inspector_panel.visible = not selected_id.is_empty() or selected_kind in ["resource", "job", "member", "research"]
	_resolve_all_card_positions()
	_refresh_desk_result_banner()
	_start_opening_survival_loop()


func _resolve_all_card_positions() -> void:
	# Post-rebuild layout: system placement only; don't override player drag stacks.
	var cards: Array[DeskToken] = []
	for key in desk_tokens.keys():
		var token := desk_tokens[key] as DeskToken
		if _is_layout_card(token):
			cards.append(token)
	for token in cards:
		_resolve_card_position(token)
		token_home_positions[token.token_key] = token.position
		token_positions[token.token_key] = token.position


func _add_opening_call_button(key: String, title: String, subtitle: String, pos: Vector2, is_pool: bool) -> void:
	var token := _make_illustrated_card(
		key,
		"call_pool" if is_pool else "call_research",
		"pool" if is_pool else "research",
		title,
		subtitle,
		"res://assets/cards/job.png" if is_pool else "res://assets/cards/daylight.png",
		Vector2(220.0, 120.0),
		Color(0.55, 0.72, 0.55) if is_pool else Color(0.62, 0.55, 0.82)
	)
	_place_token(token, pos, true)
	desktop_area.add_child(token)
	_register_token(token)


func _ensure_act_banner() -> void:
	if act_banner_lbl != null and is_instance_valid(act_banner_lbl):
		return
	# Cultist-style: one quiet hint, no chapter title.
	act_banner_lbl = _label("", 22, Color(0.78, 0.82, 0.88))
	act_banner_lbl.position = Vector2(100.0, 48.0)
	act_banner_lbl.size = Vector2(1600.0, 56.0)
	act_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	act_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	act_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desktop_area.add_child(act_banner_lbl)


func _refresh_act_banner() -> void:
	if practice_celebrate_active:
		return
	var chapter := data.get("opening_chapter", {}) as Dictionary
	var curriculum := data.get("curriculum", {}) as Dictionary
	var line := str(chapter.get("line", ""))
	if not curriculum.is_empty():
		if line.is_empty():
			line = str(chapter.get("banner", ""))
	elif bool(chapter.get("body_done", false)):
		var gs := data.get("game_state", {}) as Dictionary
		var stage := int(gs.get("unlocked_stage", 0))
		if bool(gs.get("victory", false)):
			line = "Three consciousness continuations hold. Fitness is a verdict, not the finish line."
		else:
			match stage:
				0:
					line = "[Survival] countdown is time itself. One cycle, the pool ages a year."
				1:
					line = "[Give] arrives. A kin card joins the desk."
				2:
					line = "[Recruit] first, then [Breed]. Kin is not the preferred choice."
				3:
					line = "Offspring surface on the desk."
				4:
					line = "Research cards are draggable. Fitness lives in the inspector."
				5:
					line = "Inbreeding pressure rises. Watch F on the cards."
				6:
					line = "[Recruit] arrives."
				7:
					line = "Consciousness slots await copy and transfer."
				_:
					pass
	# Standing goals live in top bar only; avoid duplicating desk banner.
	_apply_task_line_visual(line, false)
	_refresh_desk_result_banner()


func _refresh_desk_result_banner() -> void:
	## Action results (success/failure reasons) use desk banner, not the top-bar task line.
	_ensure_act_banner()
	if act_banner_lbl == null or not is_instance_valid(act_banner_lbl):
		return
	var result := str(data.get("desk_result", ""))
	if result.is_empty():
		var gs := data.get("game_state", {}) as Dictionary
		result = str(gs.get("desk_result", ""))
	if result.is_empty():
		act_banner_lbl.text = ""
		act_banner_lbl.visible = false
		return
	act_banner_lbl.visible = true
	act_banner_lbl.text = result
	act_banner_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.48))
	act_banner_lbl.position = Vector2(100.0, 48.0)
	act_banner_lbl.size = Vector2(1600.0, 56.0)


func show_task_line(text: String, completed: bool = false) -> void:
	if practice_celebrate_active and not completed:
		return
	_apply_task_line_visual(text, completed)


func play_practice_complete(text: String, duration: float = 1.2) -> void:
	cancel_practice_celebrate()
	practice_celebrate_active = true
	_apply_task_line_visual(text, true)
	practice_celebrate_tween = create_tween()
	practice_celebrate_tween.tween_interval(maxf(0.1, duration))
	practice_celebrate_tween.tween_callback(func() -> void:
		practice_celebrate_active = false
		practice_celebrate_tween = null
		practice_celebrate_finished.emit()
	)


func cancel_practice_celebrate() -> void:
	if practice_celebrate_tween != null and is_instance_valid(practice_celebrate_tween):
		practice_celebrate_tween.kill()
	practice_celebrate_tween = null
	practice_celebrate_active = false
	_refresh_desk_result_banner()


func _apply_task_line_visual(text: String, completed: bool) -> void:
	# Top bar = task; desk banner holds action results; don't clear here.
	if message_label == null or text.is_empty():
		return
	message_label.text = text
	message_label.add_theme_color_override(
		"font_color",
		Color(0.42, 0.92, 0.55) if completed else Color(0.78, 0.84, 0.92)
	)


func _build_opening_ending(chapter: Dictionary) -> void:
	# Kept for extreme failure only; no longer offers 'Enter main desk'.
	_hide_ending_panel()
	ending_panel = PanelContainer.new()
	ending_panel.z_index = 90
	ending_panel.position = Vector2(420.0, 140.0)
	ending_panel.size = Vector2(980.0, 520.0)
	ending_panel.add_theme_stylebox_override("panel", _style(Color(0.03, 0.04, 0.06, 0.98), Color(0.95, 0.72, 0.35, 0.95), 2, 16))
	desktop_area.add_child(ending_panel)
	var margin := _margin(28, 24, 28, 24)
	ending_panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)
	var ending := str(chapter.get("ending_text", "The desk countdown begins to take time."))
	var body := _label(ending, 24, Color(0.92, 0.93, 0.96))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body)
	var cont := _button("Continue", Vector2(160, 56))
	cont.pressed.connect(func() -> void:
		_hide_ending_panel()
		campaign_enter_requested.emit()
	)
	box.add_child(cont)
	var back := _button("Lineage pool", Vector2(160, 56))
	back.pressed.connect(func() -> void: back_requested.emit())
	box.add_child(back)


func _hide_ending_panel() -> void:
	if ending_panel != null and is_instance_valid(ending_panel):
		ending_panel.queue_free()
	ending_panel = null


func _add_opening_job_card(default_pos: Vector2) -> void:
	var token := _make_illustrated_card(
		"job:menial",
		"job",
		"menial",
		"Menial",
		"Drag into [Work]",
		"res://assets/cards/job.png",
		Vector2(200.0, 280.0),
		Color(0.70, 0.78, 0.88)
	)
	_place_token(token, default_pos, true)
	desktop_area.add_child(token)
	_register_token(token)
	_resolve_card_position(token)
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position


func _add_opening_body_card(info: Dictionary, default_pos: Vector2) -> void:
	var iid := str(info.get("id", ""))
	var subtitle := _body_card_subtitle(info)
	var token := _make_illustrated_card(
		"card:%s" % iid,
		"member",
		iid,
		"This body",
		subtitle,
		"res://assets/cards/body.png",
		CARD_SIZE,
		Color(0.72, 0.82, 0.96)
	)
	_place_token(token, default_pos, true)
	desktop_area.add_child(token)
	_register_token(token)
	_resolve_card_position(token)
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position


func _add_opening_daylight_card(amount: float, default_pos: Vector2) -> void:
	var token := _make_illustrated_card(
		"resource:player",
		"resource",
		"player_resource",
		"Funds",
		_fmt(amount),
		"res://assets/cards/daylight.png",
		Vector2(190.0, 260.0),
		Color(0.98, 0.72, 0.22),
		true
	)
	_place_token(token, default_pos, true)
	desktop_area.add_child(token)
	_register_token(token)
	_resolve_card_position(token)
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position
	# Force-refresh badge after card creation so display matches opening_funds.
	_update_funds_card_amount(amount)


func _capture_opening_survival_progress() -> void:
	var progress := slot_progress.get("survival", null) as ProgressBar
	if progress != null and is_instance_valid(progress):
		opening_survival_progress = clampf(float(progress.value), 0.0, 1.0)


func _start_opening_survival_loop() -> void:
	_stop_opening_survival_loop(false)
	if str(data.get("desk_mode", "full")) != "opening" or not visible:
		return
	if survival_absorbing:
		return
	# Cultist Time: cycle starts with absorb into slot, then countdown; slot contents spent at end.
	if survival_fund_held:
		_put_icon_in_drop("survival", "res://assets/cards/daylight.png", "Funds")
		_run_survival_countdown()
	else:
		_begin_survival_absorb()


func _begin_survival_absorb() -> void:
	if survival_absorbing:
		return
	survival_absorbing = true
	_set_message("Survival begins absorbing funds…")
	var funds_card := desk_tokens.get("resource:player", null) as DeskToken
	_animate_card_into_drop(
		funds_card,
		"survival",
		"res://assets/cards/daylight.png",
		"Funds",
		func() -> void:
			survival_fund_held = true
			survival_absorbing = false
			slot_held_icons["survival"] = "res://assets/cards/daylight.png"
			opening_survival_progress = 0.0
			_put_icon_in_drop("survival", "res://assets/cards/daylight.png", "Funds")
			# Update badge immediately on absorb (don't wait for backend) so it doesn't stick at 100.
			var preview := float(data.get("opening_funds", OPENING_TEST_FUNDS)) - OPENING_SURVIVAL_COST
			data["opening_funds"] = preview
			if data.has("protagonist") and typeof(data["protagonist"]) == TYPE_DICTIONARY:
				(data["protagonist"] as Dictionary)["energy"] = preview
			_update_funds_card_amount(preview)
			if status_daylight_lbl != null:
				status_daylight_lbl.text = "Funds %s" % _fmt(preview)
			survival_tick_requested.emit()
			# Act transition may rebuild desk and start countdown; stop at chapter end.
			var chapter := data.get("opening_chapter", {}) as Dictionary
			if bool(chapter.get("done", false)) or int(chapter.get("act", 1)) >= 5:
				return
			if opening_survival_tween != null and opening_survival_tween.is_valid():
				return
			_run_survival_countdown()
	)


func _run_survival_countdown() -> void:
	if str(data.get("desk_mode", "full")) != "opening" or not visible:
		return
	if opening_survival_tween != null and opening_survival_tween.is_valid():
		opening_survival_tween.kill()
	var progress := slot_progress.get("survival", null) as ProgressBar
	var start_value := clampf(opening_survival_progress, 0.0, 0.999)
	if progress != null:
		progress.value = start_value
	var remaining := OPENING_SURVIVAL_SECONDS * (1.0 - start_value)
	opening_survival_tween = create_tween()
	if progress != null:
		opening_survival_tween.tween_property(progress, "value", 1.0, remaining)
	else:
		opening_survival_tween.tween_interval(remaining)
	opening_survival_tween.tween_callback(func() -> void:
		if str(data.get("desk_mode", "full")) != "opening" or not visible:
			return
		opening_survival_progress = 0.0
		# Cycle end: funds in slot are spent, then next absorb begins.
		survival_fund_held = false
		slot_held_icons.erase("survival")
		_clear_drop_icon("survival")
		_set_message("Survival spent the funds in the slot.")
		call_deferred("_start_opening_survival_loop")
	)
	_apply_desk_time_scale()


func _ensure_opening_survival_loop() -> void:
	if str(data.get("desk_mode", "full")) != "opening" or not visible:
		return
	if survival_absorbing:
		return
	if opening_survival_tween != null and opening_survival_tween.is_valid():
		return
	_start_opening_survival_loop()


func _stop_opening_survival_loop(reset_progress: bool = false) -> void:
	_capture_opening_survival_progress()
	if opening_survival_tween != null and opening_survival_tween.is_valid():
		opening_survival_tween.kill()
	opening_survival_tween = null
	if reset_progress:
		opening_survival_progress = 0.0


func apply_survival_absorb_result(next_data: Dictionary) -> void:
	var prev_chapter := data.get("opening_chapter", {}) as Dictionary
	var prev_act := int(prev_chapter.get("act", 1))
	var prev_body_done := bool(prev_chapter.get("body_done", false))
	var funds := float(next_data.get("opening_funds", data.get("opening_funds", OPENING_TEST_FUNDS)))
	data = next_data.duplicate(true)
	data["opening_funds"] = funds
	var chapter := data.get("opening_chapter", {}) as Dictionary
	var act := int(chapter.get("act", 1))
	var body_done := bool(chapter.get("body_done", false))
	if act != prev_act or body_done != prev_body_done:
		_refresh()
		return
	survival_fund_held = true
	slot_held_icons["survival"] = "res://assets/cards/daylight.png"
	_update_funds_card_amount(funds)
	if status_daylight_lbl != null:
		status_daylight_lbl.text = "Funds %s" % _fmt(funds)
	_update_body_card_status()
	_refresh_bottom_chrome()
	if not practice_celebrate_active:
		_refresh_act_banner()
	_put_icon_in_drop("survival", "res://assets/cards/daylight.png", "Funds")
	if selected_kind in ["resource", "member", "job"]:
		_refresh_inspector()


func apply_opening_desk_result(next_data: Dictionary, finished_action: String = "") -> void:
	# Light refresh after work/growth: update numbers, return tool card, clear slot residue.
	var prev_chapter := data.get("opening_chapter", {}) as Dictionary
	var prev_act := int(prev_chapter.get("act", 1))
	var prev_body_done := bool(prev_chapter.get("body_done", false))
	var prev_stage := int((data.get("game_state", {}) as Dictionary).get("unlocked_stage", 0))
	var prev_beat := int((data.get("curriculum", {}) as Dictionary).get("beat_index", 0))
	var prev_practice := int((data.get("curriculum", {}) as Dictionary).get("practice_index", 0))
	data = next_data.duplicate(true)
	var chapter := data.get("opening_chapter", {}) as Dictionary
	var act := int(chapter.get("act", 1))
	var body_done := bool(chapter.get("body_done", false))
	var stage := int((data.get("game_state", {}) as Dictionary).get("unlocked_stage", 0))
	var beat := int((data.get("curriculum", {}) as Dictionary).get("beat_index", 0))
	var practice := int((data.get("curriculum", {}) as Dictionary).get("practice_index", 0))
	if act != prev_act or body_done != prev_body_done or stage != prev_stage or beat != prev_beat:
		if not finished_action.is_empty():
			_abort_slot_process(finished_action)
		_refresh()
		return
	if not finished_action.is_empty():
		_kill_slot_process_tween(finished_action)
		slot_held_icons.erase(finished_action)
		_clear_drop_icon(finished_action)
		var progress := slot_progress.get(finished_action, null) as ProgressBar
		if progress != null:
			progress.value = 0.0
		_release_committed_token(finished_action, true)
	_sync_opening_status_from_data()
	if practice != prev_practice:
		_refresh_act_banner()


func _sync_opening_status_from_data() -> void:
	var funds := float(data.get("opening_funds", 0.0))
	_update_funds_card_amount(funds)
	_update_body_card_status()
	_refresh_bottom_chrome()
	_refresh_act_banner()
	if selected_kind in ["resource", "member", "job"]:
		_refresh_inspector()


func _update_funds_card_amount(amount: float) -> void:
	var token := desk_tokens.get("resource:player", null) as DeskToken
	if token == null or not is_instance_valid(token):
		return
	token.set_meta("funds_amount", amount)
	var amount_text := _fmt(amount)
	var negative := amount < -0.0001
	token.tooltip_text = "Funds\n%s" % amount_text

	var badge: Label = null
	var badge_bg: Panel = null
	var sub: Label = null
	if token.has_meta("funds_badge_label"):
		badge = token.get_meta("funds_badge_label") as Label
	if token.has_meta("funds_badge_bg"):
		badge_bg = token.get_meta("funds_badge_bg") as Panel
	if token.has_meta("funds_sub_label"):
		sub = token.get_meta("funds_sub_label") as Label
	if badge_bg == null or not is_instance_valid(badge_bg):
		badge_bg = token.get_node_or_null("FundsAmountBadgeBg") as Panel
	if badge == null or not is_instance_valid(badge):
		if badge_bg != null:
			badge = badge_bg.get_node_or_null("FundsAmountBadge") as Label
	if sub == null or not is_instance_valid(sub):
		sub = token.get_node_or_null("FundsAmountSub") as Label

	# Rebuild badge if missing; never silently stick at 100.
	if badge_bg == null or not is_instance_valid(badge_bg) or badge == null or not is_instance_valid(badge):
		_ensure_funds_badge_widgets(token, amount_text, negative)
		badge_bg = token.get_meta("funds_badge_bg") as Panel
		badge = token.get_meta("funds_badge_label") as Label
		sub = token.get_meta("funds_sub_label") as Label if token.has_meta("funds_sub_label") else sub

	if badge != null and is_instance_valid(badge):
		badge.text = amount_text
		badge.add_theme_color_override(
			"font_color",
			Color(0.55, 0.08, 0.08) if negative else Color(0.08, 0.07, 0.04)
		)
	if badge_bg != null and is_instance_valid(badge_bg):
		var fill := Color(0.95, 0.45, 0.45, 0.98) if negative else Color(0.98, 0.78, 0.28, 0.98)
		badge_bg.add_theme_stylebox_override("panel", _style(fill, Color(1.0, 0.92, 0.55, 1.0), 1, 24))
	if sub != null and is_instance_valid(sub):
		sub.text = amount_text
		sub.add_theme_color_override(
			"font_color",
			Color(0.95, 0.45, 0.45) if negative else Color(0.98, 0.72, 0.22)
		)


func _ensure_funds_badge_widgets(token: DeskToken, amount_text: String, negative: bool) -> void:
	var old_bg := token.get_node_or_null("FundsAmountBadgeBg")
	if old_bg != null:
		old_bg.queue_free()
	var badge_bg := Panel.new()
	badge_bg.name = "FundsAmountBadgeBg"
	badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_bg.z_index = 20
	badge_bg.position = Vector2(token.size.x - 58.0, 10.0)
	badge_bg.size = Vector2(52, 52)
	var fill := Color(0.95, 0.45, 0.45, 0.98) if negative else Color(0.98, 0.78, 0.28, 0.98)
	badge_bg.add_theme_stylebox_override("panel", _style(fill, Color(1.0, 0.92, 0.55, 1.0), 1, 24))
	var badge := Label.new()
	badge.name = "FundsAmountBadge"
	badge.text = amount_text
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", roundi(18 * FONT_SCALE))
	badge.add_theme_color_override("font_color", Color(0.55, 0.08, 0.08) if negative else Color(0.08, 0.07, 0.04))
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	badge_bg.add_child(badge)
	token.add_child(badge_bg)
	token.set_meta("funds_badge_bg", badge_bg)
	token.set_meta("funds_badge_label", badge)
	var sub := token.get_node_or_null("FundsAmountSub") as Label
	if sub != null:
		token.set_meta("funds_sub_label", sub)


func _body_card_subtitle(info: Dictionary) -> String:
	var age_line := "%d y.o." % int(info.get("age", 0))
	# Health on body card subtitle only when Health view is on; no number clutter by default.
	if bool(desk_view_modes.get("health", false)) and _desk_view_is_unlocked("health"):
		return "%s · Health %s%%" % [age_line, _fmt(float(info.get("health", 1.0)) * 100.0)]
	return age_line


func _update_body_card_status() -> void:
	var protagonist := data.get("protagonist", {}) as Dictionary
	if protagonist.is_empty():
		return
	var iid := str(protagonist.get("id", ""))
	var token := desk_tokens.get("card:%s" % iid, null) as DeskToken
	if token == null or not is_instance_valid(token):
		return
	# Illustrated cards: never set token.text or health stacks over the art.
	token.text = ""
	var subtitle := _body_card_subtitle(protagonist)
	token.tooltip_text = "This body\n%s" % subtitle
	var sub := token.get_node_or_null("CardSubtitle") as Label
	if sub != null:
		sub.text = subtitle
		sub.visible = not subtitle.is_empty()
	elif not subtitle.is_empty():
		var sub_lbl := Label.new()
		sub_lbl.name = "CardSubtitle"
		sub_lbl.text = subtitle
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_lbl.add_theme_font_size_override("font_size", roundi(16 * FONT_SCALE))
		sub_lbl.add_theme_color_override("font_color", Color(0.72, 0.82, 0.96))
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub_lbl.anchor_left = 0.05
		sub_lbl.anchor_right = 0.95
		sub_lbl.anchor_top = 0.86
		sub_lbl.anchor_bottom = 0.97
		token.add_child(sub_lbl)


func _refresh_mode_chrome() -> void:
	var opening := str(data.get("desk_mode", "full")) == "opening"
	var flags := data.get("dredge", {}) as Dictionary
	if not opening:
		_stop_opening_survival_loop(true)
	if title_label != null:
		title_label.text = "Desk" if opening else "Desk"
	if message_label != null:
		if opening:
			message_label.visible = true
			# Task copy owned by _refresh_act_banner / show_task_line; don't overwrite here.
			if not practice_celebrate_active:
				_refresh_act_banner()
		else:
			message_label.visible = true
			message_label.text = "Drop cards into slots."
	if back_btn != null:
		back_btn.text = "Current objective"
		back_btn.tooltip_text = "Review the current objective."
	if skip_task_btn != null:
		skip_task_btn.visible = opening
		skip_task_btn.text = "Next task"
	if task_list_btn != null:
		task_list_btn.visible = opening
	if not opening and task_list_panel != null and is_instance_valid(task_list_panel):
		task_list_panel.visible = false
	if cheat_btn != null:
		cheat_btn.visible = not opening
	if research_btn != null:
		if opening:
			var has_research := bool(flags.get("research_card", false)) or bool(flags.get("research_slot", false))
			research_btn.visible = has_research
			research_btn.text = "Tech Tree"
			research_btn.tooltip_text = "Open tech tree: Growth/Breeding/Consciousness lanes; unlock via prerequisite arrows."
		else:
			research_btn.visible = true
			research_btn.text = "Tech Tree"
			research_btn.tooltip_text = "Open tech tree; check prerequisite arrows and research progress."
	if quit_btn != null:
		quit_btn.visible = opening


func _refresh_cheat_button() -> void:
	if cheat_btn == null:
		return
	var enabled := bool(data.get("acceptance_cheat_enabled", false))
	cheat_btn.set_pressed_no_signal(enabled)
	cheat_btn.text = "QA Cheat: ON" if enabled else "QA Cheat: OFF"


func _save_existing_token_positions() -> void:
	for key in desk_tokens.keys():
		var token := desk_tokens[key] as DeskToken
		if is_instance_valid(token):
			token_positions[str(key)] = token.position
	for key in slot_tokens.keys():
		var token := slot_tokens[key] as DeskToken
		if is_instance_valid(token):
			token_positions[str(key)] = token.position


func _build_slots() -> void:
	var slots := _available_slots()
	for i in range(slots.size()):
		var slot := slots[i] as Dictionary
		var action_id := str(slot.get("id", ""))
		var token := _make_slot_token(action_id, str(slot.get("label", action_id)), str(slot.get("hint", "")))
		var default_pos := Vector2(120.0 + float(i) * 265.0, 105.0)
		_place_token(token, default_pos)
		desktop_area.add_child(token)
		_register_token(token)
	_make_auto_survival_token()


func _make_auto_survival_token() -> void:
	var protagonist := data.get("protagonist", {}) as Dictionary
	if protagonist.is_empty():
		return
	var token := _base_token("auto_survival", "auto", "", "", SLOT_SIZE)
	token.text = "Survival\n\nEach cycle auto-absorbs resources\nShortfall harms the body\n\nResources %s\nHealth %s%%" % [
		_fmt(float(protagonist.get("energy", 0.0))),
		_fmt(float(protagonist.get("health", 1.0)) * 100.0),
	]
	token.add_theme_stylebox_override("normal", _style(Color(0.080, 0.065, 0.045, 0.98), Color(0.95, 0.56, 0.20, 0.95), 3, 16))
	var default_pos := Vector2(120.0, 380.0)
	_place_token(token, default_pos)
	desktop_area.add_child(token)
	_register_token(token)


func _build_cards() -> void:
	var protagonist := data.get("protagonist", {}) as Dictionary
	if not protagonist.is_empty():
		_add_member_card(protagonist, "Self", Vector2(430, 385), CARD_SIZE)
		_add_resource_card(float(protagonist.get("energy", 0.0)), Vector2(120.0, 650.0))

	var child_x := 760.0
	for item in data.get("children", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "Offspring")), Vector2(child_x, 385.0), CARD_SIZE)
		child_x += 295.0
		if child_x > 2250.0:
			break

	var x := 760.0
	for item in data.get("candidates", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "Mate")), Vector2(x, 790.0), CARD_SIZE)
		x += 295.0
		if x > 2250.0:
			break

	x = 430.0
	for item in data.get("relatives", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "Kin")), Vector2(x, 1190.0), SMALL_CARD_SIZE)
		x += 270.0
		if x > 2250.0:
			break

	x = 430.0
	for item in data.get("controlled", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "Mind")), Vector2(x, 1530.0), SMALL_CARD_SIZE)
		x += 270.0
		if x > 2250.0:
			break

	x = 1480.0
	for item in data.get("research", []) as Array:
		var info := item as Dictionary
		_add_research_card(info, Vector2(x, 385.0))
		x += 250.0
		if x > 2500.0:
			break


func _add_member_card(info: Dictionary, tag: String, default_pos: Vector2, size: Vector2) -> void:
	if info.is_empty():
		return
	if str(data.get("desk_mode", "full")) == "opening":
		_add_opening_person_card(info, tag, default_pos, size)
		return
	var iid := str(info.get("id", ""))
	var token := _base_token("card:%s" % iid, "member", iid, "", size)
	token.text = _person_text(info, tag)
	token.alignment = HORIZONTAL_ALIGNMENT_LEFT
	token.add_theme_stylebox_override("normal", _style(Color(0.080, 0.095, 0.145, 0.98), _card_accent(info), 3, 12))
	token.add_theme_stylebox_override("hover", _style(Color(0.12, 0.15, 0.22, 0.99), _card_accent(info).lightened(0.15), 3, 12))
	_place_token(token, default_pos)
	desktop_area.add_child(token)
	_register_token(token)
	_resolve_card_position(token)
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position


func _add_opening_person_card(info: Dictionary, tag: String, default_pos: Vector2, size: Vector2) -> void:
	var iid := str(info.get("id", ""))
	var title := str(info.get("name", iid))
	var subtitle := "%s | %d y.o. | %s" % [
		tag,
		int(info.get("age", 0)),
		"Alive" if bool(info.get("alive", true)) else "Dead",
	]
	var token := _make_illustrated_card(
		"card:%s" % iid,
		"member",
		iid,
		title,
		subtitle,
		_member_card_art_path(tag, info),
		size,
		_card_accent(info)
	)
	token.tooltip_text = _person_text(info, tag)
	_place_token(token, default_pos, true)
	desktop_area.add_child(token)
	_register_token(token)
	_resolve_card_position(token)
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position


func _member_card_art_path(tag: String, info: Dictionary) -> String:
	var blob := "%s %s" % [tag, str(info.get("tag", ""))]
	if blob.contains("Offspring"):
		return "res://assets/cards/child.png"
	if blob.contains("Mate") or bool(info.get("is_outsider", false)):
		return "res://assets/cards/mate.png"
	if blob.contains("Kin"):
		return "res://assets/cards/kin.png"
	if str(info.get("id", "")) == str(data.get("protagonist_id", "")):
		return "res://assets/cards/body.png"
	return "res://assets/cards/kin.png"


func _add_research_card(info: Dictionary, default_pos: Vector2) -> void:
	var tech_id := str(info.get("id", ""))
	if tech_id.is_empty():
		return
	var status := "Complete" if bool(info.get("done", false)) else "In progress"
	if not bool(info.get("done", false)) and bool(info.get("available", false)):
		status = "Ready"
	var title := str(info.get("name", tech_id))
	var subtitle := "%s｜%d/%d" % [
		status,
		int(info.get("progress_cycles", 0)),
		int(info.get("required_cycles", 7)),
	]
	var border := Color(0.45, 0.82, 0.58, 0.95) if bool(info.get("done", false)) else Color(0.55, 0.78, 0.82, 0.95)
	if str(data.get("desk_mode", "full")) == "opening":
		var token := _make_illustrated_card(
			"research:%s" % tech_id,
			"research",
			tech_id,
			title,
			subtitle,
			"res://assets/cards/research.png",
			Vector2(230.0, 300.0),
			border
		)
		token.tooltip_text = "Click for details; drag into [Research]."
		_place_token(token, default_pos, true)
		desktop_area.add_child(token)
		_register_token(token)
		_resolve_card_position(token)
		token_home_positions[token.token_key] = token.position
		token_positions[token.token_key] = token.position
		return
	var token2 := _base_token("research:%s" % tech_id, "research", tech_id, "", Vector2(230.0, 300.0))
	token2.text = ResearchStoryArchive.card_body_lines(
		tech_id,
		status,
		int(info.get("progress_cycles", 0)),
		int(info.get("required_cycles", 7)),
		_fmt(float(info.get("period_cost", 0.0)))
	)
	token2.tooltip_text = "Click for details; drag into [Research]."
	token2.alignment = HORIZONTAL_ALIGNMENT_CENTER
	token2.add_theme_stylebox_override("normal", _style(Color(0.10, 0.08, 0.13, 0.98), border, 3, 48))
	token2.add_theme_stylebox_override("hover", _style(Color(0.16, 0.12, 0.20, 0.99), border.lightened(0.18), 3, 48))
	_place_token(token2, default_pos)
	desktop_area.add_child(token2)
	_register_token(token2)
	_resolve_card_position(token2)
	token_home_positions[token2.token_key] = token2.position
	token_positions[token2.token_key] = token2.position


func _build_opening_research_cards() -> void:
	### Only surface researchable nodes: root nodes or downstream with prerequisites done.
	var cards: Array[Dictionary] = []
	for item in data.get("research", []) as Array:
		var info := item as Dictionary
		if bool(info.get("done", false)):
			continue
		var available := bool(info.get("available", false))
		var progress := int(info.get("progress_cycles", 0))
		if not available and progress <= 0:
			continue
		cards.append(info)
	cards.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var la := str(a.get("lane", ""))
		var lb := str(b.get("lane", ""))
		if la != lb:
			return la < lb
		return str(a.get("name", "")) < str(b.get("name", ""))
	)
	var base_x := 1000.0
	var base_y := 980.0
	var x := base_x
	var y := base_y
	var col := 0
	for info in cards:
		_add_research_card(info, Vector2(x, y))
		y += 310.0
		if y > 1600.0:
			col += 1
			x = base_x + float(col) * 270.0
			y = base_y


func _add_resource_card(amount: float, default_pos: Vector2) -> void:
	var token := _make_illustrated_card(
		"resource:player",
		"resource",
		"player_resource",
		"Funds",
		_fmt(amount),
		"res://assets/cards/daylight.png",
		Vector2(190.0, 260.0),
		Color(0.98, 0.72, 0.22),
		true
	)
	_place_token(token, default_pos)
	desktop_area.add_child(token)
	_register_token(token)


func _make_slot_token(action_id: String, title: String, hint: String) -> DeskToken:
	var token := _base_token("slot:%s" % action_id, "slot", "", action_id, SLOT_SIZE)
	token.text = "%s\n\n%s\n\nDrop card here" % [title, hint]
	token.alignment = HORIZONTAL_ALIGNMENT_CENTER
	token.add_theme_stylebox_override("normal", _style(Color(0.055, 0.064, 0.085, 0.98), Color(0.48, 0.62, 0.86, 0.95), 3, 8))
	token.add_theme_stylebox_override("hover", _style(Color(0.070, 0.084, 0.115, 0.99), Color(0.75, 0.90, 1.0, 1.0), 3, 8))
	var progress := ProgressBar.new()
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.min_value = 0.0
	progress.max_value = 1.0
	progress.value = 0.0
	progress.anchor_left = 0.10
	progress.anchor_right = 0.90
	progress.anchor_top = 0.82
	progress.anchor_bottom = 0.92
	progress.offset_left = 0
	progress.offset_right = 0
	progress.offset_top = 0
	progress.offset_bottom = 0
	token.add_child(progress)
	slot_progress[action_id] = progress
	return token


func _make_verb_slot(action_id: String, title: String, hint: String, icon_path: String, auto_running: bool) -> DeskToken:
	var token := _base_token("slot:%s" % action_id, "slot", "", action_id, SLOT_SIZE)
	token.text = ""
	token.tooltip_text = "%s\n%s" % [title, hint]
	var radius := int(SLOT_SIZE.x * 0.5)
	var normal := _style(Color(0.045, 0.055, 0.070, 0.98), Color(0.55, 0.72, 0.82, 0.95), 3, radius)
	var hover := _style(Color(0.065, 0.080, 0.100, 0.99), Color(0.80, 0.92, 1.0, 1.0), 3, radius)
	if action_id == "survival":
		normal = _style(Color(0.080, 0.055, 0.040, 0.98), Color(0.95, 0.58, 0.28, 0.95), 3, radius)
		hover = _style(Color(0.11, 0.07, 0.045, 0.99), Color(1.0, 0.72, 0.40, 1.0), 3, radius)
	token.add_theme_stylebox_override("normal", normal)
	token.add_theme_stylebox_override("hover", hover)

	var ring := RingProgress.new()
	ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if action_id == "survival":
		ring.fill_color = Color(0.98, 0.62, 0.28, 0.98)
		ring.track_color = Color(0.22, 0.12, 0.06, 0.95)
	token.add_child(ring)
	slot_rings[action_id] = ring

	var icon := TextureRect.new()
	icon.texture = _load_texture(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.anchor_left = 0.22
	icon.anchor_right = 0.78
	icon.anchor_top = 0.18
	icon.anchor_bottom = 0.68
	icon.offset_left = 0
	icon.offset_right = 0
	icon.offset_top = 0
	icon.offset_bottom = 0
	token.add_child(icon)
	if icon.texture == null:
		var fallback := Label.new()
		fallback.text = _verb_fallback_glyph(action_id)
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fallback.add_theme_font_size_override("font_size", roundi(42 * FONT_SCALE))
		fallback.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
		fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fallback.offset_top = 24
		fallback.offset_bottom = -48
		token.add_child(fallback)

	var name_lbl := Label.new()
	name_lbl.text = title
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", roundi(22 * FONT_SCALE))
	name_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_lbl.anchor_left = 0.08
	name_lbl.anchor_right = 0.92
	name_lbl.anchor_top = 0.70
	name_lbl.anchor_bottom = 0.86
	name_lbl.offset_left = 0
	name_lbl.offset_right = 0
	name_lbl.offset_top = 0
	name_lbl.offset_bottom = 0
	token.add_child(name_lbl)

	var timer := Label.new()
	timer.text = "Running" if auto_running else ""
	timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer.add_theme_font_size_override("font_size", roundi(18 * FONT_SCALE))
	timer.add_theme_color_override("font_color", Color(0.78, 0.92, 1.0))
	timer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer.position = Vector2(20.0, -30.0)
	timer.size = Vector2(SLOT_SIZE.x - 40.0, 28.0)
	token.add_child(timer)
	slot_timer_labels[action_id] = timer

	var drop_slot := Panel.new()
	drop_slot.name = "DropSlot"
	drop_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop_slot.custom_minimum_size = Vector2(52, 52)
	drop_slot.size = Vector2(52, 52)
	drop_slot.position = Vector2(SLOT_SIZE.x - 46.0, SLOT_SIZE.y - 46.0)
	drop_slot.add_theme_stylebox_override("panel", _style(Color(0.08, 0.10, 0.14, 0.95), Color(0.70, 0.82, 0.92, 0.9), 2, 6))
	token.add_child(drop_slot)
	slot_drop_panels[action_id] = drop_slot
	if slot_held_icons.has(action_id):
		_put_icon_in_drop(action_id, str(slot_held_icons[action_id]), _action_name(action_id))
	elif action_id == "survival" and survival_fund_held:
		_put_icon_in_drop(action_id, "res://assets/cards/daylight.png", "Funds")
		slot_held_icons[action_id] = "res://assets/cards/daylight.png"

	var progress := ProgressBar.new()
	progress.visible = false
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.min_value = 0.0
	progress.max_value = 1.0
	progress.value = 0.0
	token.add_child(progress)
	slot_progress[action_id] = progress
	return token


func _make_illustrated_card(
	key: String,
	kind: String,
	payload_id: String,
	title: String,
	subtitle: String,
	texture_path: String,
	size: Vector2,
	accent: Color,
	show_stack_badge: bool = false
) -> DeskToken:
	var token := _base_token(key, kind, payload_id, "", size)
	token.text = ""
	token.tooltip_text = title if subtitle.is_empty() else "%s\n%s" % [title, subtitle]
	token.add_theme_stylebox_override("normal", _style(Color(0.06, 0.07, 0.09, 0.98), accent, 2, 10))
	token.add_theme_stylebox_override("hover", _style(Color(0.10, 0.12, 0.15, 0.99), accent.lightened(0.2), 2, 10))

	var art := TextureRect.new()
	art.texture = _load_texture(texture_path)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.anchor_left = 0.06
	art.anchor_right = 0.94
	art.anchor_top = 0.05
	art.anchor_bottom = 0.72
	art.offset_left = 0
	art.offset_right = 0
	art.offset_top = 0
	art.offset_bottom = 0
	token.add_child(art)

	var bar := ColorRect.new()
	bar.color = Color(0.04, 0.045, 0.055, 0.96)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.anchor_left = 0.0
	bar.anchor_right = 1.0
	bar.anchor_top = 0.74
	bar.anchor_bottom = 1.0
	bar.offset_left = 0
	bar.offset_right = 0
	bar.offset_top = 0
	bar.offset_bottom = 0
	token.add_child(bar)

	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", roundi(22 * FONT_SCALE))
	title_lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_lbl.anchor_left = 0.05
	title_lbl.anchor_right = 0.95
	title_lbl.anchor_top = 0.76
	title_lbl.anchor_bottom = 0.88
	title_lbl.offset_left = 0
	title_lbl.offset_right = 0
	title_lbl.offset_top = 0
	title_lbl.offset_bottom = 0
	token.add_child(title_lbl)

	if not subtitle.is_empty():
		var sub_lbl := Label.new()
		sub_lbl.name = "CardSubtitle"
		if show_stack_badge:
			sub_lbl.name = "FundsAmountSub"
		sub_lbl.text = subtitle
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_lbl.add_theme_font_size_override("font_size", roundi(16 * FONT_SCALE))
		sub_lbl.add_theme_color_override("font_color", accent)
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub_lbl.anchor_left = 0.05
		sub_lbl.anchor_right = 0.95
		sub_lbl.anchor_top = 0.86
		sub_lbl.anchor_bottom = 0.97
		sub_lbl.offset_left = 0
		sub_lbl.offset_right = 0
		sub_lbl.offset_top = 0
		sub_lbl.offset_bottom = 0
		token.add_child(sub_lbl)

	if show_stack_badge:
		var badge_text := subtitle if not subtitle.is_empty() else "0"
		badge_text = badge_text.trim_prefix("x")
		var badge_bg := Panel.new()
		badge_bg.name = "FundsAmountBadgeBg"
		badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_bg.z_index = 8
		badge_bg.position = Vector2(size.x - 58.0, 10.0)
		badge_bg.size = Vector2(48, 48)
		var badge_fill := Color(0.98, 0.78, 0.28, 0.98) if not badge_text.begins_with("-") else Color(0.95, 0.45, 0.45, 0.98)
		badge_bg.add_theme_stylebox_override("panel", _style(badge_fill, Color(1.0, 0.92, 0.55, 1.0), 1, 24))
		var badge := Label.new()
		badge.name = "FundsAmountBadge"
		badge.text = badge_text
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", roundi(18 * FONT_SCALE))
		badge.add_theme_color_override("font_color", Color(0.08, 0.07, 0.04) if not badge_text.begins_with("-") else Color(0.55, 0.08, 0.08))
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		badge_bg.add_child(badge)
		token.add_child(badge_bg)
		token.set_meta("funds_amount", float(badge_text) if badge_text.is_valid_float() else 0.0)
		token.set_meta("funds_badge_bg", badge_bg)
		token.set_meta("funds_badge_label", badge)
		var funds_sub := token.get_node_or_null("FundsAmountSub")
		if funds_sub != null:
			token.set_meta("funds_sub_label", funds_sub)

	return token


func _base_token(key: String, kind: String, payload_id: String, action_id: String, size: Vector2) -> DeskToken:
	var token := DeskToken.new()
	token.token_key = key
	token.token_kind = kind
	token.payload_id = payload_id
	token.action_id = action_id
	token.custom_minimum_size = size
	token.size = size
	token.add_theme_font_size_override("font_size", roundi(20 * FONT_SCALE))
	token.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	token.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return token


func _place_token(token: DeskToken, default_pos: Vector2, force_default: bool = false) -> void:
	if force_default or not token_positions.has(token.token_key):
		token.position = default_pos
	else:
		token.position = token_positions.get(token.token_key, default_pos) as Vector2
	token_positions[token.token_key] = token.position
	if token.token_kind not in ["slot", "auto", "call_pool", "call_research"]:
		if force_default or not token_home_positions.has(token.token_key):
			token_home_positions[token.token_key] = token.position


func _register_token(token: DeskToken) -> void:
	desk_tokens[token.token_key] = token
	if token.token_kind == "slot":
		slot_tokens[token.action_id] = token
	token.token_clicked.connect(_on_token_clicked)
	token.token_released.connect(_on_token_released)


func _on_token_clicked(token: DeskToken) -> void:
	if token == null or not is_instance_valid(token):
		return
	if token.token_kind in ["call_pool"]:
		back_requested.emit()
		return
	if token.token_kind in ["call_research"]:
		research_requested.emit()
		return
	if token.token_kind == "slot":
		# Defer slot click too: avoid tearing down desk / mutating nodes in slot _gui_input stack.
		var click_action := token.action_id
		var click_payload := selected_id
		var click_kind := selected_kind
		if click_action in ["outsider", "recruit_outsider"]:
			call_deferred("_start_slot_process", click_action, "", "system")
		else:
			call_deferred("_start_slot_process", click_action, click_payload, click_kind)
		return
	selected_id = token.payload_id
	selected_kind = token.token_kind
	selected_action = ""
	if selected_kind == "member":
		individual_selected.emit(selected_id)
	if inspector_panel != null:
		inspector_panel.visible = true
	_refresh_inspector()
	_set_message("Selected: %s. Drag into a slot, or click a slot." % _selected_name())


func _on_token_released(token: DeskToken) -> void:
	## Never hide/disable the releasing card inside DeskToken._gui_input — instant crash.
	if token == null or not is_instance_valid(token):
		return
	if token.token_kind == "slot" or token.token_kind == "auto":
		return
	var action_id := _slot_under_token(token)
	var payload_id := str(token.payload_id)
	var payload_kind := str(token.token_kind)
	var token_key := str(token.token_key)
	if action_id.is_empty():
		call_deferred("_deferred_token_dropped_on_desk", token_key, payload_id, payload_kind)
		return
	selected_id = payload_id
	selected_kind = payload_kind
	call_deferred("_deferred_token_dropped_on_slot", action_id, payload_id, payload_kind)


func _deferred_token_dropped_on_desk(token_key: String, payload_id: String, payload_kind: String) -> void:
	var token := desk_tokens.get(token_key, null) as DeskToken
	if token == null or not is_instance_valid(token):
		return
	# Player drop: clamp to desk bounds only; overlap avoidance is for system layout.
	token.position = _clamp_card_to_desk(token.position, _token_card_size(token))
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position
	selected_id = payload_id
	selected_kind = payload_kind
	if inspector_panel != null:
		inspector_panel.visible = true
	_refresh_inspector()


func _deferred_token_dropped_on_slot(action_id: String, payload_id: String, payload_kind: String) -> void:
	if action_id.is_empty():
		return
	# Rebuild may interleave: if slot is gone, don't force-start.
	if not slot_tokens.has(action_id):
		_set_message("Slot just refreshed — drag again.")
		_snap_payload_home(payload_kind, payload_id)
		return
	selected_id = payload_id
	selected_kind = payload_kind
	if inspector_panel != null:
		inspector_panel.visible = true
	_refresh_inspector()
	_start_slot_process(action_id, payload_id, payload_kind)


func _slot_under_token(token: DeskToken) -> String:
	var center := token.get_global_rect().get_center()
	for key in slot_tokens.keys():
		var slot := slot_tokens[key] as DeskToken
		if is_instance_valid(slot) and slot.get_global_rect().has_point(center):
			return str(key)
	return ""


func _start_slot_process(action_id: String, payload_id: String, payload_kind: String) -> void:
	var legal := _legal_drop(action_id, payload_id, payload_kind)
	if not bool(legal.get("ok", false)):
		_snap_payload_home(payload_kind, payload_id)
		_set_message(str(legal.get("reason", "This slot won't take that card.")))
		return
	if action_id == "research" and payload_kind == "research":
		var info := _research_item_by_id(payload_id)
		if info.is_empty():
			_snap_payload_home(payload_kind, payload_id)
			_set_message("Tech card not found.")
			return
		if bool(info.get("done", false)):
			_snap_payload_home(payload_kind, payload_id)
			_set_message("%s is already complete." % str(info.get("name", payload_id)))
			return
		if not bool(info.get("available", false)) and int(info.get("progress_cycles", 0)) <= 0:
			_snap_payload_home(payload_kind, payload_id)
			_set_message("%s prerequisites incomplete — not ready to commit." % str(info.get("name", payload_id)))
			return
	if action_id == "survival":
		_snap_payload_home(payload_kind, payload_id)
		_set_message("Survival slot auto-absorbs — can't drop manually.")
		return
	if action_id in ["outsider", "recruit_outsider"]:
		# Defer emit so parent doesn't synchronously destroy the clicked slot node.
		call_deferred("_emit_action_requested", action_id, "")
		return
	# Slot busy: reject; don't kill other slots' timers.
	if _slot_is_busy(action_id):
		_snap_payload_home(payload_kind, payload_id)
		_set_message("[%s] still processing." % _action_name(action_id))
		return
	selected_action = action_id
	var progress := slot_progress.get(action_id, null) as ProgressBar
	if progress != null:
		progress.value = 0.0
	var slot := slot_tokens.get(action_id, null) as DeskToken
	if slot != null and str(data.get("desk_mode", "full")) != "opening":
		slot.text = "%s\n\n%s\n\nProcessing..." % [_action_name(action_id), _process_caption_for_payload(action_id, payload_id, payload_kind)]
	_set_message("[%s] started: %s" % [_action_name(action_id), _process_caption_for_payload(action_id, payload_id, payload_kind)])

	var icon_path := _payload_icon_path(payload_kind)
	var source := _find_payload_token(payload_kind, payload_id)
	var duration := OPENING_PROCESS_SECONDS if str(data.get("desk_mode", "full")) == "opening" else PROCESS_SECONDS
	var opening := str(data.get("desk_mode", "full")) == "opening"

	# Claim slot immediately to block double-click during fly-in.
	slot_held_icons[action_id] = icon_path if not icon_path.is_empty() else "pending"

	# Cultist-style: returnable cards vanish from desk when committed; fund stack stays, badge pre-deducts.
	if opening and source != null:
		if payload_kind != "resource":
			_commit_token_to_slot(source, action_id)
		elif action_id == "growth":
			var growth_funds := float(data.get("opening_funds", 0.0))
			_update_funds_card_amount(growth_funds - OPENING_GROWTH_COST)
			if status_daylight_lbl != null:
				status_daylight_lbl.text = "Funds %s" % _fmt(growth_funds - OPENING_GROWTH_COST)

	var start_timer := func() -> void:
		slot_held_icons[action_id] = icon_path if not icon_path.is_empty() else "pending"
		_put_icon_in_drop(action_id, icon_path, _payload_name(payload_id, payload_kind))
		_kill_slot_process_tween(action_id)
		var tween := create_tween()
		slot_process_tweens[action_id] = tween
		if progress != null:
			tween.tween_property(progress, "value", 1.0, duration)
		else:
			tween.tween_interval(duration)
		# Never mutate tree / emit actions directly in tween callback — breeding success crashes here.
		tween.tween_callback(func() -> void:
			call_deferred("_complete_slot_process", action_id, payload_id, payload_kind)
		)
		_apply_desk_time_scale()

	if source != null and not icon_path.is_empty():
		_animate_card_into_drop(source, action_id, icon_path, _payload_name(payload_id, payload_kind), start_timer)
	else:
		start_timer.call()


func _emit_action_requested(action_id: String, payload_id: String) -> void:
	action_requested.emit(action_id, payload_id)


func _emit_research_action_requested(technology_id: String) -> void:
	research_action_requested.emit(technology_id)


func _slot_is_busy(action_id: String) -> bool:
	if action_id == "survival":
		return survival_absorbing or survival_fund_held
	if committed_token_keys.has(action_id):
		return true
	if slot_held_icons.has(action_id):
		return true
	var tween := slot_process_tweens.get(action_id, null) as Tween
	if tween != null and is_instance_valid(tween) and tween.is_running():
		return true
	return false


func _kill_slot_process_tween(action_id: String) -> void:
	var tween := slot_process_tweens.get(action_id, null) as Tween
	if tween != null and is_instance_valid(tween):
		tween.kill()
	slot_process_tweens.erase(action_id)


func _kill_all_slot_process_tweens() -> void:
	for key in slot_process_tweens.keys():
		var tween := slot_process_tweens[key] as Tween
		if tween != null and is_instance_valid(tween):
			tween.kill()
	slot_process_tweens.clear()
	for key in slot_fly_tweens.keys():
		var fly := slot_fly_tweens[key] as Tween
		if fly != null and is_instance_valid(fly):
			fly.kill()
	slot_fly_tweens.clear()


func _abort_slot_process(action_id: String) -> void:
	_kill_slot_process_tween(action_id)
	var fly := slot_fly_tweens.get(action_id, null) as Tween
	if fly != null and is_instance_valid(fly):
		fly.kill()
	slot_fly_tweens.erase(action_id)
	slot_held_icons.erase(action_id)
	_clear_drop_icon(action_id)
	_release_committed_token(action_id, true)
	var progress := slot_progress.get(action_id, null) as ProgressBar
	if progress != null:
		progress.value = 0.0


func _complete_slot_process(action_id: String, payload_id: String, payload_kind: String) -> void:
	# Desk may be queued for rebuild; completion callback clears slot and emits only — never sync tear-down.
	if not is_inside_tree():
		return
	_kill_slot_process_tween(action_id)
	var slot := slot_tokens.get(action_id, null) as DeskToken
	if slot != null and is_instance_valid(slot) and str(data.get("desk_mode", "full")) != "opening":
		slot.text = "%s\n\nDone\n\nDrop another card" % _action_name(action_id)
	slot_held_icons.erase(action_id)
	_clear_drop_icon(action_id)
	var progress := slot_progress.get(action_id, null) as ProgressBar
	if progress != null and is_instance_valid(progress):
		progress.value = 0.0
	# Opening completion uses desk green text; top bar no longer stacks '[slot] complete'.
	if str(data.get("desk_mode", "full")) != "opening":
		_set_message("[%s] complete." % _action_name(action_id))
	# Defer all action emits: parent refresh tears down nodes; never sync emit in tween/slot callback stack.
	if action_id == "research" and payload_kind == "research":
		_release_committed_token(action_id, true)
		call_deferred("_emit_research_action_requested", payload_id)
		return
	if action_id == "work":
		_release_committed_token(action_id, true)
		call_deferred("_emit_action_requested", "work", "")
		return
	if action_id == "growth" and payload_kind == "resource":
		_release_committed_token(action_id, true)
		call_deferred("_emit_action_requested", "growth_fund", "")
		return
	if action_id == "growth" and payload_kind == "member":
		_release_committed_token(action_id, true)
		call_deferred("_emit_action_requested", "growth", payload_id)
		return
	if action_id in ["outsider", "recruit_outsider"]:
		call_deferred("_emit_action_requested", action_id, "")
		return
	_release_committed_token(action_id, true)
	call_deferred("_emit_action_requested", action_id, payload_id if payload_kind == "member" else "")

func _commit_token_to_slot(token: DeskToken, action_id: String) -> void:
	if token == null or not is_instance_valid(token):
		return
	var home := token_home_positions.get(token.token_key, token.position) as Vector2
	if not token_home_positions.has(token.token_key):
		token_home_positions[token.token_key] = home
	committed_token_keys[action_id] = token.token_key
	committed_token_homes[action_id] = home
	token.drag_active = false
	# Defer hide/disable one frame to fully exit any input callback.
	token.set_deferred("visible", false)
	token.set_deferred("disabled", true)


func _release_committed_token(action_id: String, restore_visible: bool = true) -> void:
	if not committed_token_keys.has(action_id):
		return
	var key := str(committed_token_keys.get(action_id, ""))
	var home: Vector2 = Vector2.ZERO
	var has_home := false
	if committed_token_homes.has(action_id):
		home = committed_token_homes[action_id] as Vector2
		has_home = true
	elif token_home_positions.has(key):
		home = token_home_positions[key] as Vector2
		has_home = true
	committed_token_keys.erase(action_id)
	committed_token_homes.erase(action_id)
	if not restore_visible or key.is_empty():
		return
	var token := desk_tokens.get(key, null) as DeskToken
	if token == null or not is_instance_valid(token):
		return
	if has_home:
		token.position = _clamp_card_to_desk(home, _token_card_size(token))
	token.visible = true
	token.disabled = false
	# Return player card: keep position; no system avoidance.
	token_home_positions[key] = token.position
	token_positions[key] = token.position


func _snap_payload_home(payload_kind: String, payload_id: String) -> void:
	var token := _find_payload_token(payload_kind, payload_id)
	if token == null or not is_instance_valid(token):
		return
	_snap_token_home(token)


func _snap_token_home(token: DeskToken) -> void:
	if token == null or not is_instance_valid(token):
		return
	var home := token_home_positions.get(token.token_key, token.position) as Vector2
	# Snap home keeps last player drop; avoidance algorithm must not move it.
	token.position = _clamp_card_to_desk(home, _token_card_size(token))
	token_home_positions[token.token_key] = token.position
	token_positions[token.token_key] = token.position


func _is_layout_card(token: DeskToken) -> bool:
	if token == null or not is_instance_valid(token):
		return false
	if not token.visible:
		return false
	return token.token_kind not in ["slot", "auto", "call_pool", "call_research"]


func _token_card_size(token: DeskToken) -> Vector2:
	if token == null:
		return CARD_SIZE
	if token.size.x > 1.0 and token.size.y > 1.0:
		return token.size
	if token.custom_minimum_size.x > 1.0 and token.custom_minimum_size.y > 1.0:
		return token.custom_minimum_size
	return CARD_SIZE


func _allows_stack_with(a: DeskToken, b: DeskToken) -> bool:
	# Only fund stacks and matching tools stack. Individuals/tech/bodies each occupy a cell.
	if a == null or b == null:
		return false
	if a.token_kind == "resource" and b.token_kind == "resource":
		return true
	if a.token_kind == "job" and b.token_kind == "job":
		return true
	return false


func _rects_overlap(pos_a: Vector2, size_a: Vector2, pos_b: Vector2, size_b: Vector2, gap: float) -> bool:
	var a := Rect2(pos_a - Vector2(gap, gap) * 0.5, size_a + Vector2(gap, gap))
	var b := Rect2(pos_b - Vector2(gap, gap) * 0.5, size_b + Vector2(gap, gap))
	return a.intersects(b)


func _desk_card_bounds() -> Rect2:
	var margin := 24.0
	var area_size: Vector2 = Vector2(2800, 1400)
	if desktop_area != null:
		area_size = desktop_area.size
	if area_size.x < 100.0 or area_size.y < 100.0:
		area_size = Vector2(2800, 1400)
	# Reserve right side for inspector; cards must not crowd it.
	var right_reserve := 620.0
	var usable := Vector2(maxf(400.0, area_size.x - margin - right_reserve), maxf(300.0, area_size.y - margin * 2.0 - 90.0))
	return Rect2(Vector2(margin, margin + 40.0), usable)


func _clamp_card_to_desk(pos: Vector2, size: Vector2) -> Vector2:
	var bounds := _desk_card_bounds()
	var max_x := maxf(bounds.position.x, bounds.end.x - size.x)
	var max_y := maxf(bounds.position.y, bounds.end.y - size.y)
	return Vector2(clampf(pos.x, bounds.position.x, max_x), clampf(pos.y, bounds.position.y, max_y))


func _obstacle_rects_for_card(self_token: DeskToken) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for key in desk_tokens.keys():
		var other := desk_tokens[key] as DeskToken
		if other == null or other == self_token or not is_instance_valid(other) or not other.visible:
			continue
		# Slots count as obstacles: new cards must not cover verb circles.
		if other.token_kind == "slot" or other.token_kind == "auto":
			rects.append(Rect2(other.position, _token_card_size(other)))
			continue
		if not _is_layout_card(other):
			continue
		if _allows_stack_with(self_token, other):
			continue
		rects.append(Rect2(other.position, _token_card_size(other)))
	for panel in [desk_view_panel, task_list_panel, inspector_panel]:
		if panel == null or not is_instance_valid(panel) or not panel.visible:
			continue
		var ctrl := panel as Control
		if ctrl == null:
			continue
		var psize: Vector2 = ctrl.size
		if psize.x < 2.0 or psize.y < 2.0:
			psize = ctrl.custom_minimum_size
		if psize.x < 2.0 or psize.y < 2.0:
			continue
		rects.append(Rect2(ctrl.position, psize))
	return rects


func _card_position_blocked(pos: Vector2, size: Vector2, self_token: DeskToken) -> bool:
	for rect in _obstacle_rects_for_card(self_token):
		if _rects_overlap(pos, size, rect.position, rect.size, CARD_OVERLAP_GAP):
			return true
	return false


func _find_free_card_position(preferred: Vector2, size: Vector2, self_token: DeskToken) -> Vector2:
	var start := _clamp_card_to_desk(preferred, size)
	if not _card_position_blocked(start, size, self_token):
		return start
	var step_x := maxf(CARD_SPAWN_STEP.x, size.x + CARD_OVERLAP_GAP)
	var step_y := maxf(CARD_SPAWN_STEP.y, size.y + CARD_OVERLAP_GAP)
	# Spiral outward for free space: prefer right/down, like new cards appearing.
	for radius in range(1, 24):
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dy)) != radius:
					continue
				var candidate := _clamp_card_to_desk(start + Vector2(float(dx) * step_x, float(dy) * step_y), size)
				if not _card_position_blocked(candidate, size, self_token):
					return candidate
	# Fall back to desk grid scan.
	var bounds := _desk_card_bounds()
	var y := bounds.position.y + 520.0
	while y <= bounds.end.y - size.y:
		var x := bounds.position.x
		while x <= bounds.end.x - size.x:
			var grid_pos := Vector2(x, y)
			if not _card_position_blocked(grid_pos, size, self_token):
				return grid_pos
			x += step_x
		y += step_y
	return start


func _resolve_card_position(token: DeskToken) -> void:
	## Find free space for system spawn/rebuild; never call for player drag.
	if not _is_layout_card(token):
		return
	var size := _token_card_size(token)
	var pos := _find_free_card_position(token.position, size, token)
	token.position = pos
	token_positions[token.token_key] = pos


func _legal_drop(action_id: String, payload_id: String, payload_kind: String) -> Dictionary:
	var opening := str(data.get("desk_mode", "full")) == "opening"
	if opening:
		match action_id:
			"work":
				if payload_kind == "job":
					return {"ok": true}
				return {"ok": false, "reason": "Work slot accepts Menial Labor only."}
			"growth":
				if payload_kind == "resource":
					return {"ok": true}
				if payload_kind == "member":
					return {"ok": true}
				return {"ok": false, "reason": "Growth slot prefers body cards; funds also accepted."}
			"survival":
				return {"ok": false, "reason": "Survival slot runs automatically — no manual drops."}
			"give":
				if payload_kind == "member":
					return {"ok": true}
				return {"ok": false, "reason": "Give requires an individual card."}
			"reproduce", "negotiate":
				if payload_kind != "member":
					return {"ok": false, "reason": "Breeding requires a mate candidate."}
				var mate := _find_member(payload_id)
				if mate.is_empty():
					return {"ok": false, "reason": "Select a valid individual card first."}
				var mate_tag := str(mate.get("tag", ""))
				if mate_tag.contains("Mate") or mate_tag.to_lower().contains("mate") or bool(mate.get("is_outsider", false)):
					return {"ok": true}
				return {"ok": false, "reason": "Breed slot accepts mate candidates only."}
			"copy_consciousness", "transfer":
				if payload_kind == "member":
					return {"ok": true}
				return {"ok": false, "reason": "Consciousness ops require a recipient card."}
			"outsider", "recruit_outsider":
				return {"ok": true}
			"research":
				if payload_kind == "research":
					return {"ok": true}
				return {"ok": false, "reason": "Research slot needs a tech card."}
		return {"ok": false, "reason": "This slot isn't dredged up yet, or can't be used this way."}
	if action_id == "research":
		if payload_kind == "research":
			return {"ok": true}
		return {"ok": false, "reason": "Research slot needs a tech card. One cycle advances when the timer ends."}
	if action_id in ["outsider", "recruit_outsider"]:
		return {"ok": true}
	if payload_kind != "member":
		return {"ok": false, "reason": "This slot requires an individual card."}
	if payload_id.is_empty() or _find_member(payload_id).is_empty():
		return {"ok": false, "reason": "Select a valid individual card first."}
	var member := _find_member(payload_id)
	match action_id:
		"growth", "give":
			return {"ok": true}
		"reproduce", "negotiate":
			var mate_tag := str(member.get("tag", ""))
			if mate_tag.contains("Mate") or mate_tag.to_lower().contains("mate") or bool(member.get("is_outsider", false)):
				return {"ok": true}
			return {"ok": false, "reason": "Breed slot currently accepts mate candidates only."}
		"copy_consciousness", "transfer":
			if not bool(member.get("alive", true)):
				return {"ok": false, "reason": "Consciousness ops require a living recipient."}
			return {"ok": true}
	return {"ok": false, "reason": "Unknown slot."}


func _available_slots() -> Array[Dictionary]:
	var active_ids := _active_research_ids()
	var stage := int((data.get("game_state", {}) as Dictionary).get("unlocked_stage", 0))
	var slots: Array[Dictionary] = [
		{"id": "growth", "label": "Growth", "hint": "Heal / gather resources / tend"},
		{"id": "give", "label": "Give", "hint": "Invest resources in another"},
	]
	if stage >= 2:
		slots.append({"id": "reproduce", "label": "Breed", "hint": "Drop mate candidate to create offspring"})
	slots.append({"id": "research", "label": "Research", "hint": "Drop tech card; advances when timer ends"})
	if stage >= 6:
		slots.append({"id": "outsider", "label": "Recruit", "hint": "Dredge new blood from outside the pool (click)"})
	if active_ids.has("tech_consciousness_copy") and stage >= 7:
		slots.append({"id": "copy_consciousness", "label": "Copy Mind", "hint": "Copy into recipient body"})
	if active_ids.has("tech_consciousness_migration") and stage >= 7:
		slots.append({"id": "transfer", "label": "Transfer Mind", "hint": "Transfer and terminate old body"})
	return slots


func _refresh_inspector() -> void:
	if inspector_box == null:
		return
	_clear_children(inspector_box)
	var opening := str(data.get("desk_mode", "full")) == "opening"
	if opening and selected_kind.is_empty() and selected_id.is_empty():
		if inspector_panel != null:
			inspector_panel.visible = false
		return
	if inspector_panel != null:
		inspector_panel.visible = true
	inspector_box.add_child(_label("Inspect", 30, Color(0.95, 0.84, 0.52)))
	if selected_kind == "research":
		_refresh_research_inspector()
		return
	if selected_kind == "resource":
		_refresh_resource_inspector()
		return
	if selected_kind == "job":
		_refresh_job_inspector()
		return
	var selected := _find_member(selected_id)
	if selected.is_empty():
		inspector_box.add_child(_empty_text("Click a desk card, or drag a card into a slot."))
		return
	if opening:
		var is_self := str(selected.get("id", "")) == str(data.get("protagonist_id", ""))
		inspector_box.add_child(_label("This body" if is_self else str(selected.get("tag", "Individual")), 30, Color(0.94, 0.95, 1.0)))
		inspector_box.add_child(_label("%s | %d y.o. | %s" % [
			str(selected.get("name", selected_id)),
			int(selected.get("age", 0)),
			"Alive" if bool(selected.get("alive", true)) else "Dead",
		], 22, Color(0.82, 0.87, 0.96)))
		# Inspector follows view toggles; don't dump numbers upfront.
		if is_self:
			if bool(desk_view_modes.get("health", false)) and _desk_view_is_unlocked("health"):
				inspector_box.add_child(_label("Health %s%%" % _fmt(float(selected.get("health", 1.0)) * 100.0), 22, Color(0.82, 0.87, 0.96)))
			inspector_box.add_child(_label("Funds %s (see funds card)" % _fmt(float(data.get("opening_funds", selected.get("energy", 0.0)))), 22, Color(0.82, 0.87, 0.96)))
		else:
			if bool(desk_view_modes.get("health", false)) and _desk_view_is_unlocked("health"):
				inspector_box.add_child(_label("Health %s%%" % _fmt(float(selected.get("health", 1.0)) * 100.0), 22, Color(0.82, 0.87, 0.96)))
			if bool(desk_view_modes.get("resource", false)) and _desk_view_is_unlocked("resource"):
				inspector_box.add_child(_label("Resources %s" % _fmt(float(selected.get("energy", 0.0))), 22, Color(0.82, 0.87, 0.96)))
			if bool(desk_view_modes.get("fertility", false)) and _desk_view_is_unlocked("fertility"):
				inspector_box.add_child(_label("Fertility %s%%" % _fmt(float(selected.get("fertility", 1.0)) * 100.0), 22, Color(0.82, 0.87, 0.96)))
			if bool(desk_view_modes.get("kinship_self", false)) and _desk_view_is_unlocked("kinship_self") and selected.has("expected_child_r"):
				inspector_box.add_child(_label("Expected offspring R %s" % _fmt(float(selected.get("expected_child_r", 0.0))), 22, Color(0.92, 0.70, 0.55)))
			if bool(desk_view_modes.get("own_inbreeding", false)) and _desk_view_is_unlocked("own_inbreeding") and selected.has("pair_inbreeding"):
				inspector_box.add_child(_label("Pair inbreeding F %s" % _fmt(float(selected.get("pair_inbreeding", 0.0))), 22, Color(0.92, 0.70, 0.55)))
		if bool(desk_view_modes.get("fitness", false)) and _desk_view_is_unlocked("fitness"):
			inspector_box.add_child(_label("Fitness %s" % _fmt(float(selected.get("fitness", 0.0))), 22, Color(0.90, 0.86, 0.55)))
		if bool(desk_view_modes.get("kinship_self", false)) and _desk_view_is_unlocked("kinship_self"):
			inspector_box.add_child(_label("Kinship R %s" % _fmt(float(selected.get("relationship", 0.0))), 22, Color(0.92, 0.70, 0.55)))
		if bool(desk_view_modes.get("own_inbreeding", false)) and _desk_view_is_unlocked("own_inbreeding"):
			inspector_box.add_child(_label("Inbreeding F %s" % _fmt(float(selected.get("inbreeding", 0.0))), 22, Color(0.92, 0.70, 0.55)))
		if is_self:
			inspector_box.add_child(_label("Drag into [Growth] to tend the body (main path); Menial into [Work] only tops up living costs.", 20, Color(0.86, 0.82, 0.62)))
		else:
			inspector_box.add_child(_label("Drag into [Give] or [Breed]. More stats need unlocked views via left toggles.", 20, Color(0.86, 0.82, 0.62)))
		return
	inspector_box.add_child(_label(str(selected.get("name", selected_id)), 30, Color(0.94, 0.95, 1.0)))
	var lines := [
		"%d y.o. | %s" % [int(selected.get("age", 0)), "Alive" if bool(selected.get("alive", true)) else "Dead"],
		"Health %s%% | Fertility %s%%" % [_fmt(float(selected.get("health", 1.0)) * 100.0), _fmt(float(selected.get("fertility", 1.0)) * 100.0)],
		"Resources %s" % _fmt(float(selected.get("energy", 0.0))),
		"Kinship R %s | Inbreeding F %s" % [_fmt(float(selected.get("relationship", 0.0))), _fmt(float(selected.get("inbreeding", 0.0)))],
		"Fitness %s" % _fmt(float(selected.get("fitness", 0.0))),
		"Death risk %s" % str(selected.get("risk", "-")),
	]
	for line in lines:
		inspector_box.add_child(_label(line, 22, Color(0.82, 0.87, 0.96)))
	var hint := _label("Actions: drag to [Growth] for self-care, [Give] to invest resources, candidates to [Breed] for offspring.", 20, Color(0.86, 0.82, 0.62))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_box.add_child(hint)


func _refresh_research_inspector() -> void:
	var item := _selected_research_item()
	if item.is_empty():
		inspector_box.add_child(_empty_text("Click a desk tech card, or open the Tech Tree."))
		return
	var tech_id := str(item.get("id", ""))
	var blocks := ResearchStoryArchive.inspector_blocks(tech_id)
	for block in blocks:
		var kind := str(block.get("kind", ""))
		var text := str(block.get("text", ""))
		if text.is_empty():
			continue
		match kind:
			"title":
				inspector_box.add_child(_label(text, 30, Color(0.94, 0.95, 1.0)))
			"motto":
				var motto := _label(text, 16, Color(0.86, 0.78, 0.55))
				motto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				inspector_box.add_child(motto)
			"section":
				var label := str(block.get("label", ""))
				inspector_box.add_child(_label(label, 18, Color(0.95, 0.84, 0.52)))
				var body := _label(text, 20, Color(0.82, 0.86, 0.94))
				body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				inspector_box.add_child(body)
			_:
				pass
	var status := "Complete" if bool(item.get("done", false)) else ("Ready" if bool(item.get("available", false)) else "Locked")
	inspector_box.add_child(_label("%s | Progress %d/%d | per cycle %s" % [
		status,
		int(item.get("progress_cycles", 0)),
		int(item.get("required_cycles", 7)),
		_fmt(float(item.get("period_cost", 0.0))),
	], 20, Color(0.92, 0.88, 0.70)))
	var prereqs: Array = item.get("prerequisites", []) as Array
	if not prereqs.is_empty():
		var pre := _label("Requires: %s" % "、".join(PackedStringArray(prereqs)), 17, Color(0.70, 0.74, 0.82))
		pre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inspector_box.add_child(pre)
	var unlocks: Array = item.get("unlocks", []) as Array
	if not unlocks.is_empty():
		var nxt := _label("May appear after: %s" % "、".join(PackedStringArray(unlocks)), 17, Color(0.70, 0.74, 0.82))
		nxt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inspector_box.add_child(nxt)
	var mech := str(item.get("mechanics", ""))
	if not mech.is_empty():
		inspector_box.add_child(_label("Effect", 18, Color(0.95, 0.84, 0.52)))
		var mech_lbl := _label(mech, 18, Color(0.78, 0.84, 0.94))
		mech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inspector_box.add_child(mech_lbl)
	inspector_box.add_child(_label("Drag into [Research] to advance; 7/7 completes. Downstream appears when prerequisites finish.", 18, Color(0.86, 0.82, 0.62)))


func _refresh_resource_inspector() -> void:
	var protagonist := data.get("protagonist", {}) as Dictionary
	var opening := str(data.get("desk_mode", "full")) == "opening"
	var amount := float(data.get("opening_funds", protagonist.get("energy", 0.0))) if opening else float(protagonist.get("energy", 0.0))
	if opening:
		inspector_box.add_child(_label("Funds", 30, Color(0.94, 0.95, 1.0)))
		inspector_box.add_child(_label("Current: %s (negative allowed)" % _fmt(amount), 24, Color(0.95, 0.84, 0.52)))
		var opening_body := _label("Living costs. Light touch. [Survival] takes a little each cycle. Progress is [Growth] and [Breed], not hoarding.", 21, Color(0.78, 0.84, 0.94))
		opening_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inspector_box.add_child(opening_body)
		return
	inspector_box.add_child(_label("Funds", 30, Color(0.94, 0.95, 1.0)))
	inspector_box.add_child(_label("Current: %s (negative allowed)" % _fmt(amount), 24, Color(0.95, 0.84, 0.52)))
	var body := _label("Funds the protagonist can spend. Tech cards in [Research] deduct per rules when the timer ends.", 21, Color(0.78, 0.84, 0.94))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_box.add_child(body)


func _refresh_job_inspector() -> void:
	inspector_box.add_child(_label("Menial", 30, Color(0.94, 0.95, 1.0)))
	var body := _label("Tool card (reusable). Leaves the desk in [Work], returns when done, trades for funds.", 21, Color(0.78, 0.84, 0.94))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_box.add_child(body)


func _person_text(info: Dictionary, tag: String) -> String:
	var lines: Array[String] = []
	lines.append(tag)
	lines.append(str(info.get("name", info.get("id", ""))))
	lines.append("%d y.o. | %s" % [int(info.get("age", 0)), "Alive" if bool(info.get("alive", true)) else "Dead"])
	# Stats hidden by default; unlock and toggle left view buttons to show.
	if bool(desk_view_modes.get("kinship_self", false)) and _desk_view_is_unlocked("kinship_self"):
		lines.append("Kinship R %s" % _fmt(float(info.get("relationship", 0.0))))
	if bool(desk_view_modes.get("kinship_selected", false)) and _desk_view_is_unlocked("kinship_selected"):
		lines.append("Kinship to selected R %s" % _fmt(float(info.get("relationship", 0.0))))
	if bool(desk_view_modes.get("own_inbreeding", false)) and _desk_view_is_unlocked("own_inbreeding"):
		lines.append("Inbreeding F %s" % _fmt(float(info.get("inbreeding", 0.0))))
	if bool(desk_view_modes.get("resource", false)) and _desk_view_is_unlocked("resource"):
		lines.append("Resources %s" % _fmt(float(info.get("energy", 0.0))))
	if bool(desk_view_modes.get("health", false)) and _desk_view_is_unlocked("health"):
		lines.append("Health %s%%" % _fmt(float(info.get("health", 1.0)) * 100.0))
	if bool(desk_view_modes.get("fertility", false)) and _desk_view_is_unlocked("fertility"):
		lines.append("Fertility %s%%" % _fmt(float(info.get("fertility", 1.0)) * 100.0))
	if bool(desk_view_modes.get("fitness", false)) and _desk_view_is_unlocked("fitness"):
		lines.append("Fitness %s" % _fmt(float(info.get("fitness", 0.0))))
	if bool(desk_view_modes.get("own_consciousness", false)) and _desk_view_is_unlocked("own_consciousness"):
		var ctrl := str(info.get("controller_faction_id", info.get("id", "")))
		var mine := str(data.get("protagonist_id", ""))
		lines.append("Mind: %s" % ("Ours" if ctrl == mine or not bool(info.get("consciousness_departed", false)) else "Departed"))
	if bool(desk_view_modes.get("all_consciousness", false)) and _desk_view_is_unlocked("all_consciousness"):
		lines.append("Faction %s" % str(info.get("controller_faction_id", "-")))
	if bool(desk_view_modes.get("strategy_plane", false)) and _desk_view_is_unlocked("strategy_plane"):
		lines.append("Strategy plane open (see chart)")
	# Mate prediction stats follow view toggles: card text only after unlock + toggle.
	if bool(desk_view_modes.get("kinship_self", false)) and _desk_view_is_unlocked("kinship_self") and info.has("expected_child_r"):
		lines.append("Expected offspring R %s" % _fmt(float(info.get("expected_child_r", 0.0))))
	if bool(desk_view_modes.get("own_inbreeding", false)) and _desk_view_is_unlocked("own_inbreeding") and info.has("pair_inbreeding"):
		lines.append("Pair inbreeding F %s" % _fmt(float(info.get("pair_inbreeding", 0.0))))
	# Don't print reason on card face — often embeds R/F and bypasses view toggles.
	return "\n".join(PackedStringArray(lines))


func _desk_view_is_unlocked(mode: String) -> bool:
	return bool(desk_view_unlocks.get(mode, false))


func _build_desk_view_toggles() -> void:
	if str(data.get("desk_mode", "full")) != "opening":
		return
	if desktop_area == null:
		return
	desk_view_panel = PanelContainer.new()
	desk_view_panel.position = Vector2(20.0, 400.0)
	desk_view_panel.z_index = 40
	desk_view_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.05, 0.07, 0.82), Color(0.30, 0.42, 0.55, 0.75), 1, 10))
	desktop_area.add_child(desk_view_panel)
	var margin := _margin(8, 8, 8, 8)
	desk_view_panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)
	box.add_child(_label("Views", 16, Color(0.78, 0.84, 0.92)))
	var tip := _label("Appear as needed. Toggle on to write numbers onto cards.", 12, Color(0.62, 0.68, 0.76))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(tip)
	# Views unlock on need or matching tech; groups by common association.
	var any_unlocked := false
	var shown_body := false
	var shown_kin := false
	var shown_mind := false
	for mode in ResearchUnlockRegistry.VIEW_ORDER_EARLY_TO_LATE:
		var unlocked := _desk_view_is_unlocked(mode)
		if not unlocked:
			continue
		if mode in ["health", "fertility", "resource"] and not shown_body:
			box.add_child(_label("— Body —", 12, Color(0.70, 0.78, 0.55)))
			shown_body = true
		if mode in ["kinship_self", "own_inbreeding", "kinship_selected", "fitness", "strategy_plane"] and not shown_kin:
			box.add_child(_label("— Kinship —", 12, Color(0.55, 0.72, 0.55)))
			shown_kin = true
		if mode in ["own_consciousness", "all_consciousness"] and not shown_mind:
			box.add_child(_label("— Mind —", 12, Color(0.72, 0.62, 0.88)))
			shown_mind = true
		any_unlocked = true
		var btn := Button.new()
		btn.toggle_mode = true
		btn.text = ResearchUnlockRegistry.view_label(mode)
		btn.tooltip_text = ResearchUnlockRegistry.view_use_hint(mode)
		btn.custom_minimum_size = Vector2(140, 36)
		btn.add_theme_font_size_override("font_size", roundi(14 * FONT_SCALE))
		btn.set_pressed_no_signal(bool(desk_view_modes.get(mode, false)))
		btn.pressed.connect(_on_desk_view_button_pressed.bind(mode))
		box.add_child(btn)
		desk_view_buttons[mode] = btn
	desk_view_panel.visible = any_unlocked


func _on_desk_view_button_pressed(mode: String) -> void:
	if not _desk_view_is_unlocked(mode):
		return
	if desk_view_modes.has(mode):
		desk_view_modes.erase(mode)
	else:
		desk_view_modes[mode] = true
	desk_view_toggled.emit(mode)
	_rebuild_member_card_texts()


func _rebuild_member_card_texts() -> void:
	for key in desk_tokens.keys():
		var token := desk_tokens[key] as DeskToken
		if token == null or not is_instance_valid(token) or token.token_kind != "member":
			continue
		var info := _find_member(token.payload_id)
		if info.is_empty():
			continue
		# Opening illustrated cards: subtitle/tooltip only; don't stack text on button body.
		var sub := token.get_node_or_null("CardSubtitle") as Label
		if sub != null:
			if str(info.get("id", "")) == str(data.get("protagonist_id", "")):
				_update_body_card_status()
			else:
				var tag2 := "Kin"
				var raw2 := str(info.get("tag", ""))
				if raw2.contains("Mate"):
					tag2 = "Mate"
				elif raw2.contains("Offspring"):
					tag2 = "Offspring"
				elif raw2.contains("Mind") or raw2.contains("Controlled"):
					tag2 = "Mind"
				sub.text = "%s | %d y.o. | %s" % [
					tag2,
					int(info.get("age", 0)),
					"Alive" if bool(info.get("alive", true)) else "Dead",
				]
				token.tooltip_text = _person_text(info, tag2)
			continue
		var tag := "Kin"
		var raw_tag := str(info.get("tag", ""))
		if raw_tag.contains("Mate"):
			tag = "Mate"
		elif raw_tag.contains("Offspring"):
			tag = "Offspring"
		elif raw_tag.contains("Mind") or raw_tag.contains("Controlled"):
			tag = "Mind"
		elif str(info.get("id", "")) == str(data.get("protagonist_id", "")):
			tag = "Self"
		token.text = _person_text(info, tag)


func _ensure_task_list_panel() -> void:
	if desktop_area == null:
		return
	if task_list_panel != null and is_instance_valid(task_list_panel):
		_rebuild_task_list_entries()
		return
	task_list_panel = PanelContainer.new()
	task_list_panel.visible = false
	task_list_panel.z_index = 95
	task_list_panel.position = Vector2(2320.0, 100.0)
	task_list_panel.size = Vector2(420.0, 980.0)
	task_list_panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.042, 0.055, 0.97), Color(0.35, 0.48, 0.62, 0.90), 2, 12))
	desktop_area.add_child(task_list_panel)
	var margin := _margin(16, 14, 16, 14)
	task_list_panel.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	root.add_child(_label("Task list", 26, Color(0.94, 0.95, 0.98)))
	var tip := _label("Click an entry to jump to that task's standard setup.", 16, Color(0.72, 0.78, 0.86))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(tip)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(380, 860)
	root.add_child(scroll)
	task_list_box = VBoxContainer.new()
	task_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	task_list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(task_list_box)
	_rebuild_task_list_entries()


func _rebuild_task_list_entries() -> void:
	if task_list_box == null:
		return
	_clear_children(task_list_box)
	var entries := data.get("task_list", []) as Array
	if entries.is_empty():
		entries = OpeningCampaignCurriculum.task_list_entries()
	var current_id := OpeningCampaignCurriculum.current_beat_id(data.get("curriculum", {}) as Dictionary)
	for item in entries:
		var info := item as Dictionary
		var beat_id := str(info.get("id", ""))
		var btn := Button.new()
		var mark := "▸ " if beat_id == current_id else ""
		btn.text = "%s%d. %s" % [mark, int(info.get("index", 0)), str(info.get("title", beat_id))]
		btn.tooltip_text = str(info.get("lesson", ""))
		btn.custom_minimum_size = Vector2(360, 52)
		btn.add_theme_font_size_override("font_size", roundi(17 * FONT_SCALE))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void: task_jump_requested.emit(beat_id))
		task_list_box.add_child(btn)


func _toggle_task_list_panel() -> void:
	_ensure_task_list_panel()
	if task_list_panel == null:
		return
	task_list_panel.visible = not task_list_panel.visible
	if task_list_panel.visible:
		_rebuild_task_list_entries()
		if inspector_panel != null:
			inspector_panel.visible = false


func _card_accent(info: Dictionary) -> Color:
	if not bool(info.get("alive", true)):
		return Color(0.55, 0.55, 0.60, 0.88)
	if str(info.get("tag", "")) == "Mate candidate":
		return Color(0.40, 0.86, 1.0, 1.0)
	if str(info.get("tag", "")) == "Offspring":
		return Color(0.55, 1.0, 0.58, 1.0)
	if str(info.get("tag", "")) == "Controlled body":
		return Color(0.92, 0.38, 1.0, 1.0)
	if str(info.get("id", "")) == str(data.get("protagonist_id", "")):
		return Color(1.0, 0.22, 0.18, 1.0)
	return Color(0.48, 0.70, 1.0, 0.95)


func _active_research_ids() -> Array:
	return data.get("active_research_effect_ids", []) as Array


func _selected_research_item() -> Dictionary:
	for item in data.get("research", []) as Array:
		var info := item as Dictionary
		if str(info.get("id", "")) == selected_id:
			return info
	return {}


func _selected_name() -> String:
	return _payload_name(selected_id, selected_kind)


func _payload_name(payload_id: String, payload_kind: String) -> String:
	if payload_kind == "research":
		for item in data.get("research", []) as Array:
			var info := item as Dictionary
			if str(info.get("id", "")) == payload_id:
				return str(info.get("name", payload_id))
		return payload_id
	if payload_kind == "resource":
		return "Funds"
	if payload_kind == "job":
		return "Menial"
	var member := _find_member(payload_id)
	return str(member.get("name", payload_id)) if not member.is_empty() else payload_id


func _research_item_by_id(technology_id: String) -> Dictionary:
	for item in data.get("research", []) as Array:
		var info := item as Dictionary
		if str(info.get("id", "")) == technology_id:
			return info
	return {}


func _find_member(member_id: String) -> Dictionary:
	if member_id.is_empty():
		return {}
	var pools := [
		[data.get("protagonist", {})],
		data.get("candidates", []) as Array,
		data.get("relatives", []) as Array,
		data.get("controlled", []) as Array,
		data.get("members", []) as Array,
	]
	for pool in pools:
		for item in pool:
			var info := item as Dictionary
			if str(info.get("id", "")) == member_id:
				return info
	return {}


func _process_caption(action_id: String) -> String:
	match action_id:
		"work":
			return "Menial labor for daylight"
		"growth":
			return "Commit funds to growth" if str(data.get("desk_mode", "full")) == "opening" else "Convert resources to survival time"
		"give":
			return "Invest resources in a relation"
		"reproduce", "negotiate":
			return "Protagonist attempts breeding with this one"
		"research":
			return "Research this tech card"
		"copy_consciousness":
			return "Weigh consent, compensation, and identity"
		"transfer":
			return "Weigh transfer gain against terminating the old body"
		"outsider", "recruit_outsider":
			return "Recruit"
	return "Processing"


func _process_caption_for_payload(action_id: String, payload_id: String, payload_kind: String) -> String:
	var payload_name := _payload_name(payload_id, payload_kind)
	match action_id:
		"work":
			return "Trade %s for funds" % payload_name
		"growth":
			if payload_kind == "resource":
				return "Commit funds to growth (applies when timer ends)"
			return "%s enters growth/tending" % payload_name
		"give":
			return "Invest resources in %s — tending for now" % payload_name
		"reproduce", "negotiate":
			return "Protagonist + %s: attempt offspring" % payload_name
		"research":
			return "Research %s: one cycle when timer ends" % payload_name
		"copy_consciousness":
			return "Copy mind into %s" % payload_name
		"transfer":
			return "Transfer mind to %s; old body dies" % payload_name
	return _process_caption(action_id)


func _action_name(action_id: String) -> String:
	match action_id:
		"work":
			return "Work"
		"survival":
			return "Survival"
		"growth":
			return "Growth"
		"give":
			return "Give"
		"reproduce", "negotiate":
			return "Breed"
		"research":
			return "Research"
		"outsider", "recruit_outsider":
			return "Recruit"
		"copy_consciousness":
			return "Copy Mind"
		"transfer":
			return "Transfer Mind"
	return action_id


func _set_message(text: String) -> void:
	# Opening top bar center is task system; action feedback must not overwrite.
	if str(data.get("desk_mode", "full")) == "opening":
		return
	if message_label != null:
		message_label.text = text


func _ensure_bottom_chrome() -> void:
	if bottom_bar != null and is_instance_valid(bottom_bar):
		return
	bottom_bar = PanelContainer.new()
	bottom_bar.name = "DeskBottomChrome"
	bottom_bar.z_index = 64
	bottom_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.offset_top = -86.0
	bottom_bar.offset_bottom = 0.0
	bottom_bar.offset_left = 0.0
	bottom_bar.offset_right = 0.0
	bottom_bar.add_theme_stylebox_override("panel", _style(Color(0.015, 0.02, 0.03, 0.98), Color(0.18, 0.28, 0.34, 0.95), 1, 0))
	add_child(bottom_bar)

	var margin := _margin(14, 10, 14, 10)
	bottom_bar.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	margin.add_child(row)

	# Bottom-left: quick focus (Cultist-style bar). Health numbers live in left view toggles.
	var health_btn := _chrome_btn("Body")
	health_btn.custom_minimum_size = Vector2(100, 46)
	health_btn.pressed.connect(func() -> void: _focus_desk_card("member"))
	row.add_child(health_btn)
	status_health_lbl = health_btn

	var funds_btn := _chrome_btn("Funds")
	funds_btn.custom_minimum_size = Vector2(130, 46)
	funds_btn.pressed.connect(func() -> void: _focus_desk_card("resource"))
	row.add_child(funds_btn)
	status_daylight_lbl = funds_btn

	var job_btn := _chrome_btn("Menial")
	job_btn.custom_minimum_size = Vector2(100, 46)
	job_btn.pressed.connect(func() -> void: _focus_desk_card("job"))
	row.add_child(job_btn)

	status_speed_lbl = _label("Speed 1x", 20, Color(0.78, 0.88, 0.96))
	status_speed_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_speed_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(status_speed_lbl)

	# Bottom-right: pause / normal / fast-forward
	pause_btn = _chrome_btn("Pause [SPACE]")
	pause_btn.pressed.connect(_toggle_desk_pause)
	row.add_child(pause_btn)
	normal_speed_btn = _chrome_btn("Normal speed [N]")
	normal_speed_btn.pressed.connect(func() -> void: _set_desk_speed_index(1))
	row.add_child(normal_speed_btn)
	fast_speed_btn = _chrome_btn("Fast-forward [M]")
	fast_speed_btn.pressed.connect(func() -> void:
		var next_index := 2 if desk_speed_index < 2 else mini(desk_speed_index + 1, DESK_SPEEDS.size() - 1)
		_set_desk_speed_index(next_index)
	)
	row.add_child(fast_speed_btn)
	_refresh_bottom_chrome()


func _focus_desk_card(kind: String) -> void:
	for key in desk_tokens.keys():
		var token := desk_tokens[key] as DeskToken
		if token == null or not is_instance_valid(token):
			continue
		if token.token_kind != kind:
			continue
		selected_id = token.payload_id
		selected_kind = token.token_kind
		if selected_kind == "member":
			individual_selected.emit(selected_id)
		if inspector_panel != null:
			inspector_panel.visible = true
		_refresh_inspector()
		token.move_to_front()
		_set_message("Selected: %s" % _selected_name())
		return
	_set_message("No matching card on the desk yet.")


func _verb_fallback_glyph(action_id: String) -> String:
	match action_id:
		"work":
			return "W"
		"survival":
			return "♥"
		"growth":
			return "+"
	return "·"


func _payload_icon_path(payload_kind: String) -> String:
	match payload_kind:
		"resource":
			return "res://assets/cards/daylight.png"
		"job":
			return "res://assets/cards/job.png"
		"member":
			return "res://assets/cards/body.png"
	return ""


func _find_payload_token(payload_kind: String, payload_id: String) -> DeskToken:
	for key in desk_tokens.keys():
		var token := desk_tokens[key] as DeskToken
		if token == null or not is_instance_valid(token):
			continue
		if token.token_kind == payload_kind and (payload_id.is_empty() or token.payload_id == payload_id):
			return token
	return null


func _animate_card_into_drop(
	source: DeskToken,
	action_id: String,
	icon_path: String,
	label_text: String,
	on_done: Callable
) -> void:
	var drop := slot_drop_panels.get(action_id, null) as Panel
	if drop == null or not is_instance_valid(drop) or desktop_area == null:
		_put_icon_in_drop(action_id, icon_path, label_text)
		if on_done.is_valid():
			on_done.call()
		return
	# Kill only this slot's fly-in; never interrupt survival absorb or other slots.
	var prev_fly := slot_fly_tweens.get(action_id, null) as Tween
	if prev_fly != null and is_instance_valid(prev_fly):
		prev_fly.kill()
	var ghost := TextureRect.new()
	ghost.texture = _load_texture(icon_path)
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.z_index = 80
	ghost.size = Vector2(72, 72)
	desktop_area.add_child(ghost)
	var start_global := Vector2.ZERO
	if source != null and is_instance_valid(source):
		start_global = source.global_position + source.size * 0.5 - ghost.size * 0.5
	else:
		start_global = drop.get_global_rect().get_center() - ghost.size * 0.5 + Vector2(80, 80)
	ghost.global_position = start_global
	var end_global := drop.get_global_rect().get_center() - ghost.size * 0.35
	var fly_seconds := 0.35
	var fly := create_tween()
	slot_fly_tweens[action_id] = fly
	if action_id == "survival":
		absorb_tween = fly
	fly.set_parallel(true)
	fly.tween_property(ghost, "global_position", end_global, fly_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fly.tween_property(ghost, "scale", Vector2(0.45, 0.45), fly_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fly.tween_property(ghost, "modulate:a", 0.85, fly_seconds)
	fly.set_parallel(false)
	fly.tween_callback(func() -> void:
		slot_fly_tweens.erase(action_id)
		if is_instance_valid(ghost):
			ghost.queue_free()
		_put_icon_in_drop(action_id, icon_path, label_text)
		if on_done.is_valid():
			on_done.call()
	)
	_apply_desk_time_scale()


func _put_icon_in_drop(action_id: String, icon_path: String, label_text: String = "") -> void:
	var drop_slot := slot_drop_panels.get(action_id, null) as Panel
	if drop_slot == null or not is_instance_valid(drop_slot):
		return
	_clear_drop_icon(action_id)
	var coin := TextureRect.new()
	coin.name = "HeldIcon"
	coin.texture = _load_texture(icon_path)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coin.offset_left = 4
	coin.offset_top = 4
	coin.offset_right = -4
	coin.offset_bottom = -4
	drop_slot.add_child(coin)
	if coin.texture == null:
		var fallback := ColorRect.new()
		fallback.name = "HeldIconFallback"
		fallback.color = Color(0.95, 0.75, 0.22, 1.0)
		fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fallback.offset_left = 8
		fallback.offset_top = 8
		fallback.offset_right = -8
		fallback.offset_bottom = -8
		drop_slot.add_child(fallback)
		var mark := Label.new()
		mark.text = label_text if not label_text.is_empty() else "·"
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.add_theme_font_size_override("font_size", roundi(14 * FONT_SCALE))
		mark.add_theme_color_override("font_color", Color(0.12, 0.1, 0.04))
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		drop_slot.add_child(mark)
	drop_slot.add_theme_stylebox_override("panel", _style(Color(0.16, 0.12, 0.04, 0.98), Color(0.98, 0.78, 0.28, 1.0), 2, 6))
	drop_slot.tooltip_text = label_text if not label_text.is_empty() else "Item in slot"


func _clear_drop_icon(action_id: String) -> void:
	var drop_slot := slot_drop_panels.get(action_id, null) as Panel
	if drop_slot == null or not is_instance_valid(drop_slot):
		return
	for child in drop_slot.get_children():
		drop_slot.remove_child(child)
		child.queue_free()
	drop_slot.add_theme_stylebox_override("panel", _style(Color(0.08, 0.10, 0.14, 0.95), Color(0.70, 0.82, 0.92, 0.9), 2, 6))
	drop_slot.tooltip_text = ""


func _put_fund_coin_in_drop(drop_slot: Panel) -> void:
	if drop_slot == null:
		return
	# Legacy call: route to generic write.
	for key in slot_drop_panels.keys():
		if slot_drop_panels[key] == drop_slot:
			_put_icon_in_drop(str(key), "res://assets/cards/daylight.png", "Funds")
			return
	_put_icon_in_drop("survival", "res://assets/cards/daylight.png", "Funds")


func _chrome_btn(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(168, 46)
	button.add_theme_font_size_override("font_size", roundi(17 * FONT_SCALE))
	button.add_theme_color_override("font_color", Color(0.12, 0.14, 0.18))
	button.add_theme_stylebox_override("normal", _style(Color(0.90, 0.93, 0.96, 0.92), Color(0.55, 0.62, 0.70, 0.7), 1, 18))
	button.add_theme_stylebox_override("hover", _style(Color(1.0, 1.0, 1.0, 0.98), Color(0.70, 0.82, 0.95, 1.0), 1, 18))
	button.add_theme_stylebox_override("pressed", _style(Color(0.72, 0.90, 0.78, 0.98), Color(0.35, 0.70, 0.45, 1.0), 1, 18))
	return button


func _refresh_bottom_chrome() -> void:
	_ensure_bottom_chrome()
	var protagonist := data.get("protagonist", {}) as Dictionary
	var funds := float(data.get("opening_funds", protagonist.get("energy", 0.0)))
	if status_health_lbl != null:
		status_health_lbl.text = "Body"
	if status_daylight_lbl != null:
		status_daylight_lbl.text = "Funds %s" % _fmt(funds)
	if status_speed_lbl != null:
		status_speed_lbl.text = "Speed %sx%s" % [_fmt(desk_speed), " · paused" if desk_paused else ""]
	if pause_btn != null:
		pause_btn.text = "Resume [SPACE]" if desk_paused else "Pause [SPACE]"
		pause_btn.add_theme_stylebox_override(
			"normal",
			_style(
				Color(0.72, 0.90, 0.78, 0.98) if desk_paused else Color(0.90, 0.93, 0.96, 0.92),
				Color(0.35, 0.70, 0.45, 1.0) if desk_paused else Color(0.55, 0.62, 0.70, 0.7),
				1,
				18
			)
		)
	if normal_speed_btn != null:
		var is_normal := absf(desk_speed - 1.0) < 0.01 and not desk_paused
		normal_speed_btn.add_theme_stylebox_override(
			"normal",
			_style(
				Color(0.78, 0.90, 1.0, 0.98) if is_normal else Color(0.90, 0.93, 0.96, 0.92),
				Color(0.35, 0.55, 0.85, 1.0) if is_normal else Color(0.55, 0.62, 0.70, 0.7),
				1,
				18
			)
		)
	if fast_speed_btn != null:
		var is_fast := desk_speed > 1.01 and not desk_paused
		fast_speed_btn.add_theme_stylebox_override(
			"normal",
			_style(
				Color(0.78, 0.90, 1.0, 0.98) if is_fast else Color(0.90, 0.93, 0.96, 0.92),
				Color(0.35, 0.55, 0.85, 1.0) if is_fast else Color(0.55, 0.62, 0.70, 0.7),
				1,
				18
			)
		)
		fast_speed_btn.text = "Fast-forward %sx [M]" % _fmt(desk_speed) if is_fast else "Fast-forward [M]"


func _toggle_desk_pause() -> void:
	desk_paused = not desk_paused
	_apply_desk_time_scale()
	_refresh_bottom_chrome()
	desk_pause_changed.emit(desk_paused)
	_set_message("Paused." if desk_paused else "Continue。")


func _set_desk_speed_index(index: int) -> void:
	desk_speed_index = clampi(index, 0, DESK_SPEEDS.size() - 1)
	desk_speed = DESK_SPEEDS[desk_speed_index]
	if desk_paused:
		desk_paused = false
		desk_pause_changed.emit(false)
	_apply_desk_time_scale()
	_refresh_bottom_chrome()
	desk_speed_changed.emit(desk_speed)
	_set_message("Speed: %sx" % _fmt(desk_speed))


func _sync_desk_speed_from_value(speed: float) -> void:
	var best := 1
	var best_diff := absf(DESK_SPEEDS[1] - speed)
	for i in range(DESK_SPEEDS.size()):
		var diff := absf(DESK_SPEEDS[i] - speed)
		if diff < best_diff:
			best_diff = diff
			best = i
	desk_speed_index = best
	desk_speed = DESK_SPEEDS[best]


func _apply_desk_time_scale() -> void:
	var scale := 0.0 if desk_paused else desk_speed
	if process_tween != null and process_tween.is_valid():
		process_tween.set_speed_scale(scale)
	if opening_survival_tween != null and opening_survival_tween.is_valid():
		opening_survival_tween.set_speed_scale(scale)
	if absorb_tween != null and absorb_tween.is_valid():
		absorb_tween.set_speed_scale(scale)
	for key in slot_process_tweens.keys():
		var tween := slot_process_tweens[key] as Tween
		if tween != null and is_instance_valid(tween):
			tween.set_speed_scale(scale)
	for key in slot_fly_tweens.keys():
		var fly := slot_fly_tweens[key] as Tween
		if fly != null and is_instance_valid(fly):
			fly.set_speed_scale(scale)


func _refresh_slot_timers() -> void:
	for key in slot_progress.keys():
		var action_id := str(key)
		var progress := slot_progress[action_id] as ProgressBar
		var ring := slot_rings.get(action_id, null) as RingProgress
		if progress != null and ring != null and is_instance_valid(ring):
			ring.value = float(progress.value)
		var timer := slot_timer_labels.get(action_id, null) as Label
		if timer == null or not is_instance_valid(timer) or progress == null:
			continue
		var duration := OPENING_SURVIVAL_SECONDS if action_id == "survival" else (
			OPENING_PROCESS_SECONDS if str(data.get("desk_mode", "full")) == "opening" else PROCESS_SECONDS
		)
		var active := action_id == "survival" or float(progress.value) > 0.001
		if not active:
			timer.text = ""
			continue
		if desk_paused:
			timer.text = "Paused"
			continue
		var remaining := (1.0 - float(progress.value)) * duration / maxf(desk_speed, 0.01)
		timer.text = "%.1f s" % remaining


func _load_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if texture_cache.has(path):
		return texture_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var loaded := load(path)
		if loaded is Texture2D:
			texture_cache[path] = loaded
			return loaded as Texture2D
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var image := Image.new()
		if image.load(abs_path) == OK:
			var tex := ImageTexture.create_from_image(image)
			texture_cache[path] = tex
			return tex
	return null


func _ensure_desk_backdrop() -> void:
	if desktop_area == null:
		return
	if desk_backdrop != null and is_instance_valid(desk_backdrop):
		if desk_backdrop.get_parent() != desktop_area:
			desktop_area.add_child(desk_backdrop)
		desktop_area.move_child(desk_backdrop, 0)
		return
	desk_backdrop = TextureRect.new()
	desk_backdrop.name = "DeskBackdrop"
	desk_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desk_backdrop.texture = _load_texture("res://assets/desk/desk_surface.jpg")
	if desk_backdrop.texture == null:
		desk_backdrop.texture = _load_texture("res://assets/desk/desk_surface.png")
	desk_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	desk_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	desk_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	desk_backdrop.z_index = -20
	desktop_area.add_child(desk_backdrop)
	desktop_area.move_child(desk_backdrop, 0)


func _clear_children(parent: Node, keep: Array = []) -> void:
	if parent == null:
		return
	for child in parent.get_children():
		if keep.has(child):
			continue
		parent.remove_child(child)
		child.queue_free()


func _empty_text(text: String) -> Label:
	var label := _label(text, 20, Color(0.58, 0.64, 0.74))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", roundi(float(size) * FONT_SCALE))
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, minimum: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = minimum
	button.add_theme_font_size_override("font_size", roundi(20 * FONT_SCALE))
	button.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
	button.add_theme_stylebox_override("normal", _style(Color(0.13, 0.16, 0.23, 0.96), Color(0.46, 0.54, 0.72, 0.88), 1, 10))
	button.add_theme_stylebox_override("hover", _style(Color(0.19, 0.23, 0.32, 0.98), Color(0.72, 0.82, 1.0, 1.0), 1, 10))
	return button


func _panel_box(minimum: Vector2, bg: Color, border: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = minimum
	panel.size = minimum
	panel.add_theme_stylebox_override("panel", _style(bg, border, 1, 14))
	return panel


func _margin(left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
	return margin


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
	return ("%.3f" % value).rstrip("0").rstrip(".")
