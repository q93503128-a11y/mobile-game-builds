extends SceneTree


var main_scene: Node
var run: Node
var arena: Node2D
var seen_stages: Array[int] = []
var player_ids: Array[int] = []
var enemy_counts: Array[int] = []
var boss_flags: Array[bool] = []
var skill_choice_sizes: Array[int] = []
var skill_stages: Array[int] = []
var skill_order: Array[String] = ["twin", "echo"]
var combat_pick := false
var visits: Array[int] = []
var battle_capture_started: bool = false
var finished: bool = false
var probe_count: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if OS.get_cmdline_user_args().has("--turret"):
		skill_order = ["turret", "salvo"]
	if FileAccess.file_exists("user://orbrawl_profile.cfg"):
		push_error("Use an empty isolated APPDATA directory")
		quit(2)
		return
	root.size = Vector2i(450, 800)
	main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await process_frame
	await process_frame
	run = main_scene.get_node("RunDirector")
	arena = main_scene.get_node("Arena") as Node2D
	run.hud_updated.connect(_on_hud_updated)
	run.skill_choices_available.connect(_on_skill_choices)
	run.run_finished.connect(_on_run_finished)
	var timeout := Timer.new()
	timeout.wait_time = 1200.0
	timeout.one_shot = true
	timeout.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(timeout)
	timeout.timeout.connect(_on_timeout)
	timeout.start()
	var probe := Timer.new()
	probe.wait_time = 15.0
	probe.one_shot = false
	probe.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(probe)
	probe.timeout.connect(_on_probe)
	probe.start()
	seed(44)
	main_scene.call("_start_chapter")

func _on_hud_updated(snapshot: Dictionary) -> void:
	var stage := int(snapshot.get("stage_index", 0))
	if stage <= 0:
		return
	var player: Node2D = arena.get("player") as Node2D
	var player_id := player.get_instance_id() if is_instance_valid(player) else 0
	if seen_stages.is_empty() or seen_stages.back() != stage:
		seen_stages.append(stage)
		player_ids.append(player_id)
		enemy_counts.append(int(snapshot.get("enemy_count", 0)))
		boss_flags.append(bool(snapshot.get("boss", false)))
		print("QA_STAGE index=%d enemies=%d boss=%s player=%d local=%s global=%s hp=%.1f" % [stage, enemy_counts.back(), boss_flags.back(), player_id, player.position if is_instance_valid(player) else Vector2.ZERO, player.global_position if is_instance_valid(player) else Vector2.ZERO, float(snapshot.get("player_hp", 0.0))])
	if stage == 1 and not battle_capture_started:
		battle_capture_started = true
		call_deferred("_capture_battle")

func _on_skill_choices(options: Array) -> void:
	if run.state == run.RunState.EVENT:
		visits.append(run.current_stage)
		assert(options.size()==2 and paused)
	else:
		skill_choice_sizes.append(options.size())
		skill_stages.append(run.current_stage)
		combat_pick = combat_pick or arena.enemy_count() > 0
	call_deferred("_capture_skill_and_choose")

func _capture_skill_and_choose() -> void:
	await create_timer(0.35, true).timeout
	if run.state == run.RunState.SKILL_PICK:
		_save_capture("skill-choice-450x800.png")
		for id in skill_order:
			for i in run.choices.size():
				if run.choices[i].id == id:
					run.choose_skill(i)
					return
	run.choose_skill(0)

func _capture_battle() -> void:
	await create_timer(0.35, true).timeout
	if finished or not is_instance_valid(main_scene):
		return
	var error := _save_capture("battle-450x800.png")
	print("QA_BATTLE_CAPTURE error=%s" % error)

func _on_run_finished(result: Dictionary) -> void:
	finished = true
	print("QA_RESULT %s" % JSON.stringify(result))
	call_deferred("_capture_result", result.duplicate(true))

func _capture_result(result: Dictionary) -> void:
	await create_timer(0.35, true).timeout
	var error := _save_capture("result-450x800.png")
	var stages_ok := seen_stages == range(1,25)
	var same_player := player_ids.size()==24 and player_ids.count(player_ids[0])==24
	var encounters_ok := enemy_counts == [1,2,1,1,2,1,1,2,2,2,2,2,2,2,1,3,2,1,2,2,2,3,2,1]
	encounters_ok = encounters_ok and boss_flags.count(true)==2 and boss_flags[11] and boss_flags[23]
	var skills_ok := combat_pick and skill_choice_sizes.size()==12 and skill_choice_sizes.count(3)==12
	skills_ok = skills_ok and visits==[3,6,10,12,15,21] and run.run_level==13
	for id in skill_order:
		skills_ok = skills_ok and id in run.selected_skills
	print("QA_PATH skills=%s stages=%s live=%s xp=%s" % [run.get("selected_skills"), skill_stages, combat_pick, run.get("run_xp")])
	var passed := bool(result.get("victory", false)) and stages_ok and same_player and encounters_ok and skills_ok and error == OK
	print("QA_SUMMARY pass=%s stages=%s same_player=%s encounters=%s skill_choices=%s capture=%s" % [passed, seen_stages, same_player, encounters_ok, skill_choice_sizes, _qa_path("result-450x800.png")])
	quit(0 if passed else 2)

func _on_probe() -> void:
	if finished or not is_instance_valid(run):
		return
	probe_count += 1
	var snapshot: Dictionary = run.call("_snapshot")
	var player: Node2D = arena.get("player") as Node2D
	var enemy: Node2D = arena.enemies[0] as Node2D if not arena.enemies.is_empty() else null
	var rig: Node = player.get_node_or_null("WeaponRig") if is_instance_valid(player) else null
	print("QA_HEARTBEAT tick=%d game=%.1f state=%s stage=%d hp=%.1f enemies=%d enemy_hp=%.1f xp=%d p=%s pv=%s rig_active=%s rig_time=%.1f e=%s ev=%s" % [probe_count * 15, float(snapshot.get("elapsed_seconds", 0.0)), str(run.get("state")), int(snapshot.get("stage_index", 0)), float(snapshot.get("player_hp", 0.0)), int(snapshot.get("enemy_count", 0)), float(snapshot.get("enemy_hp", 0.0)), int(snapshot.get("xp", 0)), player.global_position if is_instance_valid(player) else Vector2.ZERO, player.linear_velocity if is_instance_valid(player) else Vector2.ZERO, rig.is_physics_processing() if is_instance_valid(rig) else false, float(rig.get("elapsed")) if is_instance_valid(rig) else -1.0, enemy.global_position if is_instance_valid(enemy) else Vector2.ZERO, enemy.linear_velocity if is_instance_valid(enemy) else Vector2.ZERO])
	if probe_count % 5 == 0:
		_save_capture("progress-450x800.png")

func _save_capture(file_name: String) -> int:
	if DisplayServer.get_name() == "headless":
		return ERR_UNAVAILABLE
	RenderingServer.force_draw(false)
	var texture: ViewportTexture = root.get_texture()
	if texture == null:
		return ERR_UNAVAILABLE
	var image: Image = texture.get_image()
	return image.save_png(_qa_path(file_name))

func _qa_path(file_name: String) -> String:
	var temp_root := OS.get_environment("TEMP")
	if temp_root.is_empty():
		temp_root = OS.get_environment("TMPDIR")
	if temp_root.is_empty():
		temp_root = OS.get_user_data_dir()
	var folder := temp_root.path_join("orbrawl_qa")
	DirAccess.make_dir_recursive_absolute(folder)
	return folder.path_join(file_name)

func _on_timeout() -> void:
	push_error("QA_TIMEOUT stages=%s choices=%s" % [seen_stages, skill_choice_sizes])
	quit(3)
