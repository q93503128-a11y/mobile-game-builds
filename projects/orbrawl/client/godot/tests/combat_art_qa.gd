extends SceneTree
## Run with an isolated APPDATA. Uses real viewport events, including while paused.
const Art := preload("res://scripts/combat/duel_art.gd")
const Audio := preload("res://scripts/combat/duel_audio.gd")
var scene: Node
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func _button(caption: String) -> Button:
	for node: Button in scene.ui.find_children("*", "Button", true, false):
		if node.is_visible_in_tree() and node.accessibility_name == caption:
			return node
	return null

func _tap(caption: String) -> void:
	var button := _button(caption)
	if button == null or button.disabled:
		_check(false, "Unavailable action " + caption)
		return
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = button.get_global_rect().get_center()
	for down in [true, false]:
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await process_frame

func _check_labels() -> void:
	# Recreate simultaneous parry and blade contacts at each rail corner.
	var fx: Node2D = scene.arena.fx
	var actor: Node2D = scene.arena.enemies.front()
	var origin := actor.position
	for sign_x in [-1, 1]:
		for sign_y in [-1, 1]:
			actor.position = Vector2(sign_x, sign_y) * (Art.EDGE / 2 - actor.radius)
			fx.parry(actor.position)
			for loss in [23, 6]:
				fx.hit(actor, Vector2.RIGHT, Art.CYAN, loss, false, false)
			var labels: Array = fx.effects.filter(func(f): return f.has("label"))
			_check(labels.size() == 2 and labels[0].label == "반격" and labels[1].label == "29", "Contact grouping")
			var rects: Array[Rect2] = []
			for item in labels:
				var rect := Rect2(item.at - Vector2(60, 82), Vector2(120, 116))
				_check(scene.arena.bounds.encloses(rect), "Damage outside arena")
				for previous in rects:
					_check(not previous.intersects(rect), "Damage intersects parry")
				rects.append(rect)
			fx.clear()
	actor.position = origin

func _run() -> void:
	if FileAccess.file_exists("user://orbrawl_profile.cfg"):
		push_error("Use a fresh isolated user data directory for this test.")
		quit(2)
		return
	scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	root.size = Vector2i(393, 873)
	await process_frame
	await process_frame
	var run: Node = scene.run_director
	scene._start_chapter()
	await process_frame
	await _tap("일시정지")
	_check(paused and run.state == run.RunState.PAUSED, "Pause")
	_check_labels()
	await _tap("스킬  0")
	var paused_view: Control = scene.ui.modal_root.get_child(0)
	_check(paused_view.entries.is_empty(),"empty skills")
	await _tap("장비  1")
	_check(paused_view.entries.size()==1 and paused_view.entries[0].name=="새벽의 검","starting loadout")
	await _tap("조우  0")
	_check(paused_view.entries.is_empty(),"empty visits")
	var original := Audio.enabled
	for i in 2:
		await _tap("전투 효과음   " + ("켬" if Audio.enabled else "끔"))
		_check(Audio.enabled == (original if i else not original), "Pause sound button")
	await _tap("챕터 포기")
	_check(paused and _button("포기하고 결과 보기") != null, "Confirmation")
	await _tap("계속하기")
	_check(not paused and run.state == run.RunState.FIGHTING, "Resume")
	await _tap("일시정지")
	await _tap("챕터 포기")
	await _tap("포기하고 결과 보기")
	_check(run.state == run.RunState.FINISHED and not scene.last_result.victory, "Abandon")
	await _tap("홈으로")
	_check(scene.current_view == "home", "Return after abandonment")
	if not failures.is_empty():
		quit(1)
		return
	seed(44)
	scene._start_chapter()
	var picks := 0
	var visits := 0
	for frame in 80000:
		await process_frame
		if run.state in [run.RunState.SKILL_PICK,run.RunState.EVENT]:
			for settle in 22:
				await process_frame
			var event: bool = run.state == run.RunState.EVENT
			var option: Dictionary = run.choices[0]
			if (picks == 3 and not event) or (visits==1 and event):
				var original_choices: Array = run.choices.duplicate(true)
				var pos: Vector2 = run.player.position
				await _tap("내 능력 보기")
				var book: Control = scene.ui.modal_root.get_child(0)
				await _tap(run.selected_skill_names[0])
				_check(book.inspected==0 and book.entries.size()==run.selected_skills.size(),"inspect first skill")
				await _tap("조우  %d" % visits)
				_check(book.entries.size()==visits,"inspect visits")
				await _tap("선택으로 돌아가기")
				for settle in 20: await process_frame
				_check(paused and run.choices==original_choices and run.player.position==pos,"no reroll or movement")
			await _tap(option.name)
			if event:
				visits += 1
				_check(run.state != run.RunState.EVENT, "Resolve " + option.name)
			else:
				_check(run.selected_skills.has(option.id), "Select " + option.id)
				picks += 1
			if not failures.is_empty():
				break
		if run.state == run.RunState.FINISHED:
			break
	_check(picks == 12 and visits == 6 and scene.last_result.victory and "twin" in run.selected_skills and "echo" in run.selected_skills, "Win with a complete set of choices")
	if failures.is_empty():
		await _tap("내 능력 보기")
		await _tap("조우  6")
		_check(scene.ui.screen_root.get_child(0).entries.size()==6,"result journal")
		await _tap("결과로 돌아가기")
		await _tap("구간 보상 확인")
		await create_timer(0.35).timeout
		await _tap("닫기")
		await create_timer(0.35).timeout
		await _tap("완주 보상 받기")
		var claimed := _button("수령 완료")
		_check(claimed != null and claimed.disabled, "Claim state")
		await _tap("홈으로")
		_check(scene.current_view == "home" and not paused, "Return after win")
	# Headless fixed-step sessions can close before the final audio buffer
	# has actually retired. Exercise teardown while the tree is still live.
	scene.queue_free()
	for frame in 12:
		OS.delay_msec(12)
		await process_frame
	print("COMBAT_ART_QA picks=%d failures=%s" % [picks, failures])
	quit(0 if failures.is_empty() else 1)
