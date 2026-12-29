extends Node2D

@onready var armory := ProfileStore.armory
var arena: Node2D
var run_director: Node
var ui: Control
var chapter: Array[Dictionary] = []
var current_view: String = "home"
var last_result: Dictionary = {}
var qa_auto_pick: bool = false
var retained_rewards_on_defeat: bool = true
var user_args: PackedStringArray = PackedStringArray()

func _ready() -> void:
	chapter = load("res://scripts/chapter_data.gd").encounters()
	user_args = OS.get_cmdline_user_args()
	qa_auto_pick = user_args.has("--qa-auto-pick")
	arena = Node2D.new()
	arena.name = "Arena"
	arena.set_script(load("res://scripts/combat/arena.gd"))
	add_child(arena)
	arena.call("configure_for_viewport", get_viewport().get_visible_rect().size)
	arena.visible = false

	run_director = Node.new()
	run_director.name = "RunDirector"
	run_director.set_script(load("res://scripts/run_director.gd"))
	add_child(run_director)
	run_director.call("configure", arena)
	run_director.set("retained_rewards_on_defeat", true)

	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)
	ui = Control.new()
	ui.set_script(load("res://scripts/ui/game_ui.gd"))
	ui.set("armory", armory)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas.add_child(ui)

	ui.start_requested.connect(_start_chapter)
	ui.trial_requested.connect(_start_chapter)
	ui.gear_trial_requested.connect(_try_equipment)
	ui.reward_requested.connect(_open_rewards)
	ui.offer_requested.connect(_open_offer)
	ui.purchase_requested.connect(_purchase_offer)
	ui.claim_stage_requested.connect(_claim_stage_reward)
	ui.claim_chapter_requested.connect(_claim_chapter_reward)
	ui.skill_selected.connect(_choose_skill)
	ui.pause_requested.connect(_pause_chapter)
	ui.combat_audio = arena.audio
	ui.resume_requested.connect(_resume_chapter)
	ui.abandon_requested.connect(_abandon_chapter)
	ui.return_home_requested.connect(_return_home)
	ui.nav_requested.connect(_navigate)
	run_director.battle_started.connect(_on_battle_started)
	run_director.hud_updated.connect(_on_battle_updated)
	run_director.skill_choices_available.connect(_on_skill_choices)
	run_director.run_finished.connect(_on_run_finished)
	get_viewport().size_changed.connect(_on_viewport_changed)
	ui.call("show_home", ProfileStore, chapter)
	call_deferred("_capture_home_if_requested")
	if _should_fit_portrait_window():
		call_deferred("_fit_portrait_window")
	if user_args.has("--qa-auto-start"):
		var start_timer := get_tree().create_timer(0.45, true)
		start_timer.timeout.connect(_start_chapter)

func _capture_home_if_requested() -> void:
	for arg in user_args:
		if arg.begins_with("--capture-home="):
			await get_tree().create_timer(0.35, true).timeout
			_capture_image(arg.trim_prefix("--capture-home="), true)
			return

func _should_fit_portrait_window() -> bool:
	if DisplayServer.get_name() == "headless" or OS.get_name() in ["Android", "iOS"]:
		return false
	if OS.get_cmdline_args().has("--script"):
		return false
	for argument in user_args:
		if argument.begins_with("--qa-") or argument.begins_with("--capture-result="):
			return false
	return true

func _fit_portrait_window() -> void:
	var window := get_window()
	var screen_index := DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(screen_index)
	if usable.size.x <= 0 or usable.size.y <= 0:
		return
	var available := usable.size - Vector2i(24, 64)
	var target_height := maxi(available.y, 1)
	var target_width := roundi(float(target_height) * 9.0 / 16.0)
	if target_width > available.x:
		target_width = maxi(available.x, 1)
		target_height = roundi(float(target_width) * 16.0 / 9.0)
	window.min_size = Vector2i(mini(target_width, 320), mini(target_height, 568))
	window.size = Vector2i(target_width, target_height)
	window.position = usable.position + (usable.size - window.size) / 2

func _capture_image(path: String, quit_after: bool = false) -> void:
	if path.is_empty():
		return
	await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	var error := image.save_png(path)
	print("ORBRAWL_CAPTURE path=%s size=%s error=%s" % [path, image.get_size(), error])
	if quit_after:
		get_tree().quit()

func _try_equipment(loadout: Dictionary) -> void:
	var cast := ProfileStore.roster
	_start_chapter(cast.active, cast.rank_of(cast.active), loadout)

func _start_chapter(preview := "", stars := 0, loadout := {}) -> void:
	run_director.equipped = (armory.equipped if loadout.is_empty() else loadout).duplicate()
	current_view = "battle"
	arena.visible = true
	run_director.call("start_chapter",preview,stars)

func _on_battle_started(snapshot: Dictionary) -> void:
	arena.visible = true
	ui.call("show_battle", snapshot)

func _on_battle_updated(snapshot: Dictionary) -> void:
	ui.call("update_battle", snapshot)

func _on_skill_choices(choices: Array) -> void:
	ui.call("show_skill_choices", choices)
	if qa_auto_pick:
		var timer := get_tree().create_timer(0.4, true)
		timer.timeout.connect(func() -> void:
			if run_director.state in [run_director.RunState.SKILL_PICK,run_director.RunState.EVENT]:
				run_director.call("choose_skill", 0)
		)

func _choose_skill(index: int) -> void:
	run_director.call("choose_skill", index)

func _pause_chapter() -> void:
	if run_director.state != run_director.RunState.FIGHTING:
		return
	run_director.call("pause_run")
	ui.call("show_pause")

func _resume_chapter() -> void:
	run_director.call("resume_run")

func _abandon_chapter() -> void:
	run_director.call("abandon_run")

func _on_run_finished(result: Dictionary) -> void:
	last_result = result.duplicate(true)
	current_view = "result"
	arena.visible = false
	ui.call("show_result", last_result, ProfileStore, chapter)
	for arg in user_args:
		if arg.begins_with("--capture-result="):
			var capture_timer := get_tree().create_timer(0.25, true)
			capture_timer.timeout.connect(func() -> void: _capture_image(arg.trim_prefix("--capture-result="), true))
			break

func _return_home() -> void:
	arena.audio.silence()
	if get_tree().paused:
		get_tree().paused = false
	arena.call("clear_combatants")
	arena.visible = false
	current_view = "home"
	ui.call("show_home", ProfileStore, chapter)

func _open_rewards() -> void:
	ui.call("show_rewards", ProfileStore, chapter)

func _open_offer() -> void:
	ui.call("show_offer", ProfileStore)

func _purchase_offer() -> void:
	if ProfileStore.purchase_offer():
		ui.call("toast", "보급품을 수령했습니다.")
	else:
		ui.call("toast", "수정을 확인해 주세요.")
	_restore_view()
	ui.call("show_offer", ProfileStore)

func _claim_stage_reward(stage_index: int) -> void:
	var index := stage_index - 1
	if index < 0 or index >= chapter.size():
		return
	var reward: Dictionary = chapter[index].get("reward", {})
	if ProfileStore.claim_stage_reward(stage_index, reward):
		ui.call("toast", "구간 보상을 수령했습니다.")
	else:
		ui.call("toast", "아직 받을 수 없는 보상입니다.")
	_restore_view()
	ui.call("show_rewards", ProfileStore, chapter)

func _claim_chapter_reward() -> void:
	if ProfileStore.claim_chapter_reward():
		ui.call("toast", "완주 보상을 수령했습니다.")
	else:
		ui.call("toast", "수령할 수 있는 완주 보상이 없습니다.")
	if current_view == "result":
		ui.call("show_result", last_result, ProfileStore, chapter)
	else:
		_restore_view()

func _navigate(section: String) -> void:
	if section == "home":
		current_view = "home"
		ui.call("show_home", ProfileStore, chapter)
	else:
		current_view = section
		ui.call("show_section", section, ProfileStore, chapter)

func _restore_view() -> void:
	match current_view:
		"home":
			ui.call("show_home", ProfileStore, chapter)
		"result":
			ui.call("show_result", last_result, ProfileStore, chapter)
		"battle":
			ui.call("show_battle", run_director.call("_snapshot"))
		_:
			ui.call("show_section", current_view, ProfileStore, chapter)

func _on_viewport_changed() -> void:
	if is_instance_valid(arena):
		arena.call("configure_for_viewport", get_viewport().get_visible_rect().size)
