extends SceneTree


func _initialize() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null)
	var app := packed.instantiate()
	root.add_child(app)
	await process_frame

	app._set_population_protagonist("i_3")
	app._game_start()
	assert(int(app.game_state.get("unlocked_stage", -1)) == 0)
	assert(not app._game_action_type_unlocked("reproduce"))
	assert(app.game_fitness_panel.visible)
	assert(app.game_auto_demo_btn.visible)
	assert(app.game_auto_demo_speed_slider != null)
	assert(is_equal_approx(float(app.game_auto_demo_speed_slider.value), 1.0))
	app._on_auto_demo_speed_changed(2.0)
	assert(is_equal_approx(float(app.game_auto_demo_speed), 2.0))
	app.game_auto_demo_running = true
	app._game_stop_auto_demo()
	assert(not app.game_auto_demo_running)
	assert(bool(app.game_state.get("started", false)))
	assert(not bool(app.game_state.get("ended", false)))
	var protagonist := app.individual_defs[app.population_protagonist_id] as Dictionary
	protagonist["energy"] = 40.0
	protagonist["health"] = 0.55
	app.individual_defs[app.population_protagonist_id] = protagonist
	var action_points_before := int(app.game_state.get("action_points", 0))
	app._game_gather_resources()
	assert(float((app.individual_defs[app.population_protagonist_id] as Dictionary).get("energy", 0.0)) > 40.0)
	assert(int(app.game_state.get("action_points", 0)) == action_points_before - 1)
	app._game_treat_self()
	assert(float((app.individual_defs[app.population_protagonist_id] as Dictionary).get("health", 0.0)) > 0.55)

	app.game_state["tested_help"] = true
	app._game_update_objectives(false)
	assert(int(app.game_state.get("unlocked_stage", -1)) == 1)
	assert(app._game_action_type_unlocked("reproduce"))
	assert(not app._game_action_type_unlocked("recruit_outsider"))
	app._refresh_game_ui()
	assert(app.game_reproduce_btn.visible)

	app.game_state["tested_reproduction"] = true
	app._game_update_objectives(false)
	assert(int(app.game_state.get("unlocked_stage", -1)) == 2)
	assert(app._game_action_type_unlocked("recruit_outsider"))

	app.game_state["tested_outsider"] = true
	app._game_update_objectives(false)
	assert(int(app.game_state.get("unlocked_stage", -1)) == 3)
	assert(app._game_action_type_unlocked("copy_consciousness"))

	app.game_state["continuation_count"] = 3
	app._game_update_objectives(false)
	assert(bool(app.game_state.get("victory", false)))

	var rules_script: Script = load("res://scripts/fitness_game_rules.gd") as Script
	var migrated: Dictionary = rules_script.normalize_state({"objective_stage": 2, "transfer_count": 1})
	assert(int(migrated.get("unlocked_stage", -1)) == 2)
	assert(int(migrated.get("continuation_count", -1)) == 1)

	print("PASS: staged progression and continuation victory")
	quit(0)
