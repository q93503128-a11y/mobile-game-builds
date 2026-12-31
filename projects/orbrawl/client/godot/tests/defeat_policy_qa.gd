extends SceneTree

var main_scene: Node
var run: Node
var arena: Node2D
var profile: Node
var after_checkpoint: bool = false
var result_seen: bool = false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if FileAccess.file_exists("user://orbrawl_profile.cfg"):
		push_error("Use an empty isolated APPDATA directory")
		quit(2)
		return
	root.size = Vector2i(450, 800)
	main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await process_frame
	await process_frame
	run = main_scene.get("run_director") as Node
	arena = main_scene.get("arena") as Node2D
	profile = root.get_node("ProfileStore")
	run.hud_updated.connect(_on_hud_updated)
	run.skill_choices_available.connect(func(_choices): run.choose_skill.call_deferred(0))
	seed(44)
	run.run_finished.connect(_on_run_finished)
	var timeout := Timer.new()
	timeout.wait_time = 300.0
	timeout.one_shot = true
	timeout.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(timeout)
	timeout.timeout.connect(_on_timeout)
	timeout.start()
	main_scene.call("_start_chapter")

func _on_hud_updated(snapshot: Dictionary) -> void:
	if int(snapshot.get("stage_index", 0)) == 4 and not after_checkpoint:
		after_checkpoint = true
		print("QA_DEFEAT_ROOM_FOUR player_hp=%.1f" % float(snapshot.get("player_hp", 0.0)))
		call_deferred("_force_defeat")

func _force_defeat() -> void:
	await process_frame
	var player: Node2D = arena.get("player") as Node2D
	var enemy: Node2D = arena.enemies[0] as Node2D if not arena.enemies.is_empty() else null
	if is_instance_valid(player) and is_instance_valid(enemy):
		player.call("take_weapon_hit", 10000.0, enemy, Vector2.ZERO, Color("#ff667d"))
	else:
		push_error("QA_DEFEAT missing actor")
		quit(2)

func _on_run_finished(result: Dictionary) -> void:
	result_seen = true
	call_deferred("_capture_and_assert", result.duplicate(true))

func _capture_and_assert(result: Dictionary) -> void:
	await create_timer(0.35, true).timeout
	RenderingServer.force_draw(false)
	var capture_error := _save_capture("defeat-result-450x800.png")
	var best_stage := int(result.get("best_stage", 0))
	var eligible_through := int(profile.get("reward_eligible_through"))
	var stage_one_claimable := bool(profile.call("can_claim_stage_reward", 1))
	var stage_two_claimable := bool(profile.call("can_claim_stage_reward", 2))
	var chapter_reward_pending := bool(profile.get("chapter_reward_pending"))
	var passed: bool = not bool(result.get("victory", true)) and after_checkpoint and best_stage == 3 and eligible_through == 1 and stage_one_claimable and not stage_two_claimable and not chapter_reward_pending and capture_error == OK and profile.armory.boxes == [6,0] and profile.gold == 13800
	print("QA_DEFEAT pass=%s result=%s eligible_through=%d stage1_claimable=%s stage2_claimable=%s chapter_reward_pending=%s capture_error=%d" % [passed, JSON.stringify(result), eligible_through, stage_one_claimable, stage_two_claimable, chapter_reward_pending, capture_error])
	quit(0 if passed else 2)

func _save_capture(file_name: String) -> int:
	if DisplayServer.get_name() == "headless":
		return ERR_UNAVAILABLE
	var texture: ViewportTexture = root.get_texture()
	if texture == null:
		return ERR_UNAVAILABLE
	return texture.get_image().save_png(_qa_path(file_name))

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
	push_error("QA_DEFEAT_TIMEOUT after_checkpoint=%s result_seen=%s" % [after_checkpoint, result_seen])
	quit(3)
