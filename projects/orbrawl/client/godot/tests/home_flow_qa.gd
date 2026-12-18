extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(450, 800)
	var main_scene: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await process_frame
	await process_frame
	await process_frame
	var ui: Control = main_scene.get("ui")
	var screen_root: Control = ui.get("screen_root")
	var home: Control = screen_root.get_child(0)
	var refs: Dictionary = home.get("refs")

	(refs.get("offer_card") as Button).emit_signal("pressed")
	await process_frame
	if _find_label(ui.get("modal_root"), "기사단 첫 보급") == null:
		_fail("Offer card did not open its existing offer view.")
		return
	_press_labeled_button(ui.get("modal_root"), "닫기")
	await process_frame
	print("HOME_FLOW offer=open pass=true")

	home.get("refs").get("reward_buttons")[0].emit_signal("pressed")
	await process_frame
	if _find_label(ui.get("modal_root"), "여정 보상") == null:
		_fail("Reward shortcut did not open the existing rewards view.")
		return
	_press_labeled_button(ui.get("modal_root"), "닫기")
	await process_frame
	print("HOME_FLOW rewards=open pass=true")

	var tabs: Array = home.get("refs").get("nav_buttons")
	(tabs[1] as Button).emit_signal("pressed")
	await process_frame
	if str(main_scene.get("current_view")) != "gear":
		_fail("Gear tab did not route through the existing navigation.")
		return
	print("HOME_FLOW navigation=gear pass=true")

	main_scene.call("_return_home")
	await process_frame
	home = screen_root.get_child(0)
	refs = home.get("refs")
	(refs.get("menu_button") as Button).pressed.emit()
	await process_frame
	if not (refs.get("menu_overlay") as Control).visible:
		_fail("Content menu did not open.")
		return
	(refs.get("menu_buttons")[3] as Button).pressed.emit()
	await process_frame
	if str(main_scene.get("current_view")) != "adventure":
		_fail("Content menu did not route to the existing adventure view.")
		return
	print("HOME_FLOW content_menu=adventure pass=true")

	main_scene.call("_return_home")
	await process_frame
	home = screen_root.get_child(0)
	refs = home.get("refs")
	(refs.get("left_major_button") as Button).pressed.emit()
	await process_frame
	if str(main_scene.get("current_view")) != "growth":
		_fail("Left major home shortcut did not route to the existing growth view.")
		return
	print("HOME_FLOW major_shortcut=growth pass=true")

	main_scene.call("_return_home")
	await process_frame
	home = screen_root.get_child(0)
	refs = home.get("refs")
	(refs.get("start") as Button).emit_signal("pressed")
	await process_frame
	if str(main_scene.get("current_view")) != "battle":
		_fail("Start button did not launch the existing chapter flow.")
		return
	print("HOME_FLOW start=battle pass=true")
	quit(0)

func _press_labeled_button(node: Node, target: String) -> bool:
	if node is Button and ((node as Button).text == target or (node as Button).accessibility_name == target):
		(node as Button).emit_signal("pressed")
		return true
	for child in node.get_children():
		if _press_labeled_button(child, target):
			return true
	return false

func _find_label(node: Node, target: String) -> Label:
	if node is Label and (node as Label).text == target:
		return node as Label
	for child in node.get_children():
		var found := _find_label(child, target)
		if found != null:
			return found
	return null

func _fail(message: String) -> void:
	push_error("HOME_FLOW_FAIL: " + message)
	quit(2)
