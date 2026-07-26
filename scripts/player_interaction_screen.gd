class_name PlayerInteractionScreen
extends Control

signal back_requested
signal research_requested
signal comparison_requested
signal individual_selected(individual_id: String)
signal action_requested(action_type: String, target_id: String)
signal research_action_requested(technology_id: String)
signal cheat_mode_toggled(enabled: bool)

const FONT_SCALE := 1.18
const CARD_SIZE := Vector2(270.0, 360.0)
const SMALL_CARD_SIZE := Vector2(250.0, 310.0)
const SLOT_SIZE := Vector2(230.0, 230.0)
const PROCESS_SECONDS := 0.80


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
				if drag_moved:
					token_released.emit(self)
				else:
					token_clicked.emit(self)
				accept_event()
		elif event is InputEventMouseMotion and drag_active:
			var motion := event as InputEventMouseMotion
			position += motion.relative
			if motion.relative.length() > 0.25:
				drag_moved = true
			accept_event()


var data: Dictionary = {}
var built := false
var selected_id := ""
var selected_kind := "member"
var selected_action := ""
var token_positions: Dictionary = {}
var desk_tokens: Dictionary = {}
var slot_tokens: Dictionary = {}
var slot_progress: Dictionary = {}
var open_research_project_ids: Dictionary = {}
var process_tween: Tween

var desktop_area: Control
var inspector_panel: PanelContainer
var inspector_box: VBoxContainer
var message_label: Label
var cheat_btn: Button


func _ready() -> void:
	_build_ui()
	_refresh()


func set_data(next_data: Dictionary) -> void:
	data = next_data.duplicate(true)
	var preferred_id := str(data.get("selected_id", data.get("protagonist_id", "")))
	if _find_member(preferred_id).is_empty():
		preferred_id = str(data.get("protagonist_id", ""))
	selected_id = preferred_id
	selected_kind = "member"
	if not built:
		_build_ui()
	_refresh()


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
	var title := _label("生命桌面：拖卡进槽", 34, Color(0.94, 0.95, 0.98))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(title)
	message_label = _label("拖动卡牌或卡槽。把个体卡拖进合法卡槽，卡槽计时完成后触发行动。", 22, Color(0.78, 0.84, 0.92))
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(message_label)
	var pool_btn := _button("返回家谱池", Vector2(190, 58))
	pool_btn.pressed.connect(func() -> void: back_requested.emit())
	topbar.add_child(pool_btn)
	var research_btn := _button("科技树", Vector2(140, 58))
	research_btn.pressed.connect(func() -> void: research_requested.emit())
	topbar.add_child(research_btn)
	cheat_btn = _button("验收作弊：关", Vector2(210, 58))
	cheat_btn.toggle_mode = true
	cheat_btn.tooltip_text = "开启后：强开阶段、补预算、允许负资源、强制繁殖成功。关闭后走正式规则。"
	cheat_btn.toggled.connect(func(pressed: bool) -> void: cheat_mode_toggled.emit(pressed))
	topbar.add_child(cheat_btn)

	var desk_panel := PanelContainer.new()
	desk_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desk_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desk_panel.add_theme_stylebox_override("panel", _style(Color(0.025, 0.033, 0.041, 1.0), Color(0.11, 0.23, 0.27, 1.0), 2, 0))
	root.add_child(desk_panel)

	desktop_area = Control.new()
	desktop_area.clip_contents = true
	desktop_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desk_panel.add_child(desktop_area)

	inspector_panel = _panel_box(Vector2(520, 420), Color(0.040, 0.046, 0.065, 0.96), Color(0.25, 0.35, 0.52, 0.86))
	inspector_panel.position = Vector2(2620, 110)
	desktop_area.add_child(inspector_panel)
	var inspector_margin := _margin(16, 14, 16, 14)
	inspector_panel.add_child(inspector_margin)
	inspector_box = VBoxContainer.new()
	inspector_box.add_theme_constant_override("separation", 10)
	inspector_margin.add_child(inspector_box)


func _refresh() -> void:
	if not built:
		return
	_refresh_cheat_button()
	_save_existing_token_positions()
	_clear_children(desktop_area, [inspector_panel])
	desk_tokens.clear()
	slot_tokens.clear()
	slot_progress.clear()
	_build_slots()
	_build_cards()
	_refresh_inspector()


func _refresh_cheat_button() -> void:
	if cheat_btn == null:
		return
	var enabled := bool(data.get("acceptance_cheat_enabled", false))
	cheat_btn.set_pressed_no_signal(enabled)
	cheat_btn.text = "验收作弊：开" if enabled else "验收作弊：关"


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
	_build_research_project_slots()
	_make_auto_survival_token()


func _build_research_project_slots() -> void:
	_sync_open_research_projects()
	var x := 1480.0
	var y := 735.0
	var index := 0
	for key in open_research_project_ids.keys():
		var tech_id := str(key)
		var info := _research_item_by_id(tech_id)
		if info.is_empty():
			continue
		var action_id := "research_project:%s" % tech_id
		var token := _make_slot_token(action_id, "科研项目", _research_project_text(info))
		token.add_theme_stylebox_override("normal", _style(Color(0.055, 0.045, 0.075, 0.98), Color(0.74, 0.52, 1.0, 0.95), 3, 8))
		token.add_theme_stylebox_override("hover", _style(Color(0.075, 0.055, 0.105, 0.99), Color(0.92, 0.76, 1.0, 1.0), 3, 8))
		var default_pos := Vector2(x + float(index % 4) * 255.0, y + float(index / 4) * 255.0)
		_place_token(token, default_pos)
		desktop_area.add_child(token)
		_register_token(token)
		index += 1


func _sync_open_research_projects() -> void:
	var active_ids := _active_research_ids()
	for active_item in active_ids:
		open_research_project_ids.erase(str(active_item))
	var progress := data.get("research_progress_cycles", {}) as Dictionary
	for progress_key in progress.keys():
		var tech_id := str(progress_key)
		if not active_ids.has(tech_id):
			open_research_project_ids[tech_id] = true


func _research_project_text(info: Dictionary) -> String:
	return "%s\n\n放入资源卡推进\n进度 %d/%d\n每期资源 %s" % [
		str(info.get("name", info.get("id", ""))),
		int(info.get("progress_cycles", 0)),
		int(info.get("required_cycles", 7)),
		_fmt(float(info.get("period_cost", 0.0))),
	]


func _make_auto_survival_token() -> void:
	var protagonist := data.get("protagonist", {}) as Dictionary
	if protagonist.is_empty():
		return
	var token := _base_token("auto_survival", "auto", "", "", SLOT_SIZE)
	token.text = "自动生存\n\n每轮吸取资源\n资源不足会伤害身体\n\n资源 %s\n健康 %s%%" % [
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
		_add_member_card(protagonist, "自己", Vector2(430, 385), CARD_SIZE)
		_add_resource_card(float(protagonist.get("energy", 0.0)), Vector2(120.0, 650.0))

	var child_x := 760.0
	for item in data.get("children", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "子代")), Vector2(child_x, 385.0), CARD_SIZE)
		child_x += 295.0
		if child_x > 2250.0:
			break

	var x := 760.0
	for item in data.get("candidates", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "可婚配")), Vector2(x, 790.0), CARD_SIZE)
		x += 295.0
		if x > 2250.0:
			break

	x = 430.0
	for item in data.get("relatives", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "近亲")), Vector2(x, 1190.0), SMALL_CARD_SIZE)
		x += 270.0
		if x > 2250.0:
			break

	x = 430.0
	for item in data.get("controlled", []) as Array:
		var info := item as Dictionary
		_add_member_card(info, str(info.get("tag", "意识")), Vector2(x, 1530.0), SMALL_CARD_SIZE)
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
	var iid := str(info.get("id", ""))
	var token := _base_token("card:%s" % iid, "member", iid, "", size)
	token.text = _person_text(info, tag)
	token.alignment = HORIZONTAL_ALIGNMENT_LEFT
	token.add_theme_stylebox_override("normal", _style(Color(0.080, 0.095, 0.145, 0.98), _card_accent(info), 3, 12))
	token.add_theme_stylebox_override("hover", _style(Color(0.12, 0.15, 0.22, 0.99), _card_accent(info).lightened(0.15), 3, 12))
	_place_token(token, default_pos)
	desktop_area.add_child(token)
	_register_token(token)


func _add_research_card(info: Dictionary, default_pos: Vector2) -> void:
	var tech_id := str(info.get("id", ""))
	var token := _base_token("research:%s" % tech_id, "research", tech_id, "", Vector2(230.0, 290.0))
	token.text = "%s\n\n%s\n进度 %d/%d\n每期资源 %s" % [
		str(info.get("name", tech_id)),
		str(info.get("effect", "")),
		int(info.get("progress_cycles", 0)),
		int(info.get("required_cycles", 7)),
		_fmt(float(info.get("period_cost", 0.0))),
	]
	token.alignment = HORIZONTAL_ALIGNMENT_CENTER
	token.add_theme_stylebox_override("normal", _style(Color(0.10, 0.08, 0.13, 0.98), Color(0.72, 0.52, 1.0, 0.95), 3, 48))
	token.add_theme_stylebox_override("hover", _style(Color(0.16, 0.12, 0.20, 0.99), Color(0.90, 0.72, 1.0, 1.0), 3, 48))
	_place_token(token, default_pos)
	desktop_area.add_child(token)
	_register_token(token)


func _add_resource_card(amount: float, default_pos: Vector2) -> void:
	var token := _base_token("resource:player", "resource", "player_resource", "", Vector2(210.0, 250.0))
	token.text = "资源\n\nx%s" % _fmt(amount)
	token.alignment = HORIZONTAL_ALIGNMENT_CENTER
	token.add_theme_stylebox_override("normal", _style(Color(0.13, 0.10, 0.035, 0.98), Color(0.98, 0.72, 0.22, 0.98), 3, 18))
	token.add_theme_stylebox_override("hover", _style(Color(0.18, 0.13, 0.045, 0.99), Color(1.0, 0.86, 0.38, 1.0), 3, 18))
	_place_token(token, default_pos)
	desktop_area.add_child(token)
	_register_token(token)


func _make_slot_token(action_id: String, title: String, hint: String) -> DeskToken:
	var token := _base_token("slot:%s" % action_id, "slot", "", action_id, SLOT_SIZE)
	token.text = "%s\n\n%s\n\n拖卡放入" % [title, hint]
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


func _place_token(token: DeskToken, default_pos: Vector2) -> void:
	token.position = token_positions.get(token.token_key, default_pos) as Vector2


func _register_token(token: DeskToken) -> void:
	desk_tokens[token.token_key] = token
	if token.token_kind == "slot":
		slot_tokens[token.action_id] = token
	token.token_clicked.connect(_on_token_clicked)
	token.token_released.connect(_on_token_released)


func _on_token_clicked(token: DeskToken) -> void:
	if token.token_kind == "slot":
		_start_slot_process(token.action_id, selected_id, selected_kind)
		return
	selected_id = token.payload_id
	selected_kind = token.token_kind
	selected_action = ""
	if selected_kind == "member":
		individual_selected.emit(selected_id)
	_refresh_inspector()
	_set_message("已选中：%s。现在可以拖进卡槽，或点一个卡槽。" % _selected_name())


func _on_token_released(token: DeskToken) -> void:
	token_positions[token.token_key] = token.position
	if token.token_kind == "slot" or token.token_kind == "auto":
		return
	var action_id := _slot_under_token(token)
	if action_id.is_empty():
		selected_id = token.payload_id
		selected_kind = token.token_kind
		_refresh_inspector()
		return
	selected_id = token.payload_id
	selected_kind = token.token_kind
	_refresh_inspector()
	_start_slot_process(action_id, token.payload_id, token.token_kind)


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
		_set_message(str(legal.get("reason", "这个槽不接受这张卡。")))
		return
	if action_id == "research" and payload_kind == "research":
		_open_research_project(payload_id)
		return
	selected_action = action_id
	if process_tween != null and process_tween.is_running():
		process_tween.kill()
	var progress := slot_progress.get(action_id, null) as ProgressBar
	if progress != null:
		progress.value = 0.0
	var slot := slot_tokens.get(action_id, null) as DeskToken
	if slot != null:
		slot.text = "%s\n\n%s\n\n处理中..." % [_action_name(action_id), _process_caption_for_payload(action_id, payload_id, payload_kind)]
	_set_message("【%s】开始：%s" % [_action_name(action_id), _process_caption_for_payload(action_id, payload_id, payload_kind)])
	process_tween = create_tween()
	if progress != null:
		process_tween.tween_property(progress, "value", 1.0, PROCESS_SECONDS)
	else:
		process_tween.tween_interval(PROCESS_SECONDS)
	process_tween.tween_callback(func() -> void:
		_complete_slot_process(action_id, payload_id, payload_kind)
	)


func _complete_slot_process(action_id: String, payload_id: String, payload_kind: String) -> void:
	var slot := slot_tokens.get(action_id, null) as DeskToken
	if slot != null:
		slot.text = "%s\n\n完成\n\n可继续放卡" % _action_name(action_id)
	_set_message("【%s】完成，结果已经交给家谱系统。" % _action_name(action_id))
	if action_id.begins_with("research_project:") and payload_kind == "resource":
		var technology_id := action_id.trim_prefix("research_project:")
		research_action_requested.emit(technology_id)
		return
	action_requested.emit(action_id, payload_id if payload_kind == "member" else "")


func _legal_drop(action_id: String, payload_id: String, payload_kind: String) -> Dictionary:
	if action_id == "research":
		if payload_kind == "research":
			return {"ok": true}
		return {"ok": false, "reason": "科研槽需要科技卡。拖进去后会创建一个科研项目槽。"}
	if action_id.begins_with("research_project:"):
		var technology_id := action_id.trim_prefix("research_project:")
		if _research_item_by_id(technology_id).is_empty():
			return {"ok": false, "reason": "这个科研项目已经不存在或已经完成。"}
		if payload_kind == "resource":
			return {"ok": true}
		return {"ok": false, "reason": "科研项目槽只接受资源卡。"}
	if payload_kind != "member":
		return {"ok": false, "reason": "这个槽需要个体卡。"}
	if payload_id.is_empty() or _find_member(payload_id).is_empty():
		return {"ok": false, "reason": "先选择一张有效个体卡。"}
	var member := _find_member(payload_id)
	match action_id:
		"growth", "give":
			return {"ok": true}
		"reproduce", "negotiate":
			if str(member.get("tag", "")) == "婚配候选":
				return {"ok": true}
			return {"ok": false, "reason": "生殖槽当前只接受可婚配对象。"}
		"copy_consciousness", "transfer":
			if not bool(member.get("alive", true)):
				return {"ok": false, "reason": "意识操作需要存活受体。"}
			return {"ok": true}
	return {"ok": false, "reason": "未知卡槽。"}


func _available_slots() -> Array[Dictionary]:
	var active_ids := _active_research_ids()
	var slots: Array[Dictionary] = [
		{"id": "growth", "label": "生长", "hint": "治疗 / 积累资源 / 照料"},
		{"id": "reproduce", "label": "生殖", "hint": "拖入可婚配对象，创建子代"},
		{"id": "give", "label": "给予", "hint": "向他人投入资源"},
		{"id": "research", "label": "科研", "hint": "拖入科技卡，创建项目槽"},
	]
	if active_ids.has("tech_consciousness_copy"):
		slots.append({"id": "copy_consciousness", "label": "意识复制", "hint": "复制到受体身体"})
	if active_ids.has("tech_consciousness_migration"):
		slots.append({"id": "transfer", "label": "意识迁移", "hint": "迁移并终止旧身体"})
	return slots


func _refresh_inspector() -> void:
	if inspector_box == null:
		return
	_clear_children(inspector_box)
	inspector_box.add_child(_label("检查", 30, Color(0.95, 0.84, 0.52)))
	if selected_kind == "research":
		_refresh_research_inspector()
		return
	if selected_kind == "resource":
		_refresh_resource_inspector()
		return
	var selected := _find_member(selected_id)
	if selected.is_empty():
		inspector_box.add_child(_empty_text("点一张桌面卡，或把卡拖进槽。"))
		return
	inspector_box.add_child(_label(str(selected.get("name", selected_id)), 30, Color(0.94, 0.95, 1.0)))
	var lines := [
		"%d岁｜%s" % [int(selected.get("age", 0)), "存活" if bool(selected.get("alive", true)) else "死亡"],
		"健康 %s%%｜生育 %s%%" % [_fmt(float(selected.get("health", 1.0)) * 100.0), _fmt(float(selected.get("fertility", 1.0)) * 100.0)],
		"资源 %s" % _fmt(float(selected.get("energy", 0.0))),
		"亲缘 R %s｜近交 F %s" % [_fmt(float(selected.get("relationship", 0.0))), _fmt(float(selected.get("inbreeding", 0.0)))],
		"适合度 %s" % _fmt(float(selected.get("fitness", 0.0))),
		"死亡风险 %s" % str(selected.get("risk", "-")),
	]
	for line in lines:
		inspector_box.add_child(_label(line, 22, Color(0.82, 0.87, 0.96)))
	var hint := _label("能做什么：拖到【生长】自救/照料，拖到【给予】投入资源，候选对象可拖到【生殖】创建子代。", 20, Color(0.86, 0.82, 0.62))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_box.add_child(hint)


func _refresh_research_inspector() -> void:
	var item := _selected_research_item()
	if item.is_empty():
		inspector_box.add_child(_empty_text("点一张科技卡。"))
		return
	inspector_box.add_child(_label(str(item.get("name", item.get("id", ""))), 30, Color(0.94, 0.95, 1.0)))
	inspector_box.add_child(_label("进度 %d/%d｜每周期资源 %s" % [
		int(item.get("progress_cycles", 0)),
		int(item.get("required_cycles", 7)),
		_fmt(float(item.get("period_cost", 0.0))),
	], 22, Color(0.95, 0.84, 0.52)))
	var body := _label(str(item.get("effect", "进入科技树查看具体效果。")), 21, Color(0.78, 0.84, 0.94))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_box.add_child(body)
	inspector_box.add_child(_label("拖进【科研】槽：投入一个周期，7/7 后才真正生效。", 22, Color(0.86, 0.82, 0.62)))


func _refresh_resource_inspector() -> void:
	var protagonist := data.get("protagonist", {}) as Dictionary
	var amount := float(protagonist.get("energy", 0.0))
	inspector_box.add_child(_label("资源卡", 30, Color(0.94, 0.95, 1.0)))
	inspector_box.add_child(_label("当前堆叠：x%s" % _fmt(amount), 24, Color(0.95, 0.84, 0.52)))
	var body := _label("这是主角当前可调动资源。拖进科研项目槽，会自动扣除该项目本周期需要的数量。", 21, Color(0.78, 0.84, 0.94))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_box.add_child(body)


func _person_text(info: Dictionary, tag: String) -> String:
	var lines := []
	lines.append(tag)
	lines.append(str(info.get("name", info.get("id", ""))))
	lines.append("%d岁｜%s" % [int(info.get("age", 0)), "存活" if bool(info.get("alive", true)) else "死亡"])
	lines.append("R %s  F %s" % [_fmt(float(info.get("relationship", 0.0))), _fmt(float(info.get("inbreeding", 0.0)))])
	lines.append("资源 %s" % _fmt(float(info.get("energy", 0.0))))
	lines.append("健康 %s%%  生育 %s%%" % [
		_fmt(float(info.get("health", 1.0)) * 100.0),
		_fmt(float(info.get("fertility", 1.0)) * 100.0),
	])
	if info.has("reason"):
		lines.append(str(info.get("reason", "")))
	return "\n".join(PackedStringArray(lines))


func _card_accent(info: Dictionary) -> Color:
	if not bool(info.get("alive", true)):
		return Color(0.55, 0.55, 0.60, 0.88)
	if str(info.get("tag", "")) == "婚配候选":
		return Color(0.40, 0.86, 1.0, 1.0)
	if str(info.get("tag", "")) == "子代":
		return Color(0.55, 1.0, 0.58, 1.0)
	if str(info.get("tag", "")) == "受控身体":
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
		return "资源"
	var member := _find_member(payload_id)
	return str(member.get("name", payload_id)) if not member.is_empty() else payload_id


func _research_item_by_id(technology_id: String) -> Dictionary:
	for item in data.get("research", []) as Array:
		var info := item as Dictionary
		if str(info.get("id", "")) == technology_id:
			return info
	return {}


func _open_research_project(technology_id: String) -> void:
	var info := _research_item_by_id(technology_id)
	if info.is_empty():
		_set_message("没有找到这张科技卡对应的科研项目。")
		return
	if _active_research_ids().has(technology_id):
		_set_message("%s 已经研究完成。" % str(info.get("name", technology_id)))
		return
	open_research_project_ids[technology_id] = true
	_set_message("已创建科研项目槽：%s。现在把资源卡拖进这个项目槽。" % str(info.get("name", technology_id)))
	_refresh()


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
	if action_id.begins_with("research_project:"):
		return "向科研项目投入资源"
	match action_id:
		"growth":
			return "把资源转成生存时间"
		"give":
			return "把资源投入到关系对象"
		"reproduce", "negotiate":
			return "主角与这个对象尝试生育，完成后会直接创建/尝试子代"
		"research":
			return "把科技卡展开成一个科研项目槽"
		"copy_consciousness":
			return "评估同意、补偿和意识同一性"
		"transfer":
			return "评估迁移收益与旧身体终止"
	return "处理"


func _process_caption_for_payload(action_id: String, payload_id: String, payload_kind: String) -> String:
	var payload_name := _payload_name(payload_id, payload_kind)
	if action_id.begins_with("research_project:"):
		var technology_id := action_id.trim_prefix("research_project:")
		var info := _research_item_by_id(technology_id)
		return "向 %s 投入资源，推进一个周期" % str(info.get("name", technology_id))
	match action_id:
		"growth":
			return "%s 进入生长/照料流程" % payload_name
		"give":
			return "向 %s 投入资源，当前转化为照料" % payload_name
		"reproduce", "negotiate":
			return "主角 + %s：尝试创建子代" % payload_name
		"research":
			return "展开 %s：创建项目槽" % payload_name
		"copy_consciousness":
			return "复制意识到 %s" % payload_name
		"transfer":
			return "迁移意识到 %s，旧身体会死亡" % payload_name
	return _process_caption(action_id)


func _action_name(action_id: String) -> String:
	if action_id.begins_with("research_project:"):
		return "科研投入"
	match action_id:
		"growth":
			return "生长"
		"give":
			return "给予"
		"reproduce", "negotiate":
			return "生殖"
		"research":
			return "科研"
		"copy_consciousness":
			return "意识复制"
		"transfer":
			return "意识迁移"
	return action_id


func _set_message(text: String) -> void:
	if message_label != null:
		message_label.text = text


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
