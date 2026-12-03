extends SceneTree

const RESOLUTIONS := [Vector2i(320, 700), Vector2i(393, 873), Vector2i(450, 800)]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var all_passed := true
	var folder := _qa_folder()
	for viewport_size: Vector2i in RESOLUTIONS:
		root.size = viewport_size
		var main_scene: Node = load("res://scenes/Main.tscn").instantiate()
		root.add_child(main_scene)
		await process_frame
		await process_frame
		await process_frame
		var ui := main_scene.get("ui") as Control
		var screen_root := ui.get("screen_root") as Control
		var home := screen_root.get_child(0) as Control
		var headline := _find_label(home, "ORBRAWL")
		var action := _find_label(home, "전투 시작")
		var bounds_ok := true
		for key in ["header", "logo", "chapter_selector", "character_shadow", "hero", "offer_card", "rewards_panel", "start", "bottom_nav"]:
			var control: Control = home.get("refs").get(key)
			bounds_ok = _within_screen(control, viewport_size, key) and bounds_ok
		for index in range(home.get("refs").get("reward_buttons").size()):
			var reward_button: Control = home.get("refs").get("reward_buttons")[index]
			bounds_ok = _within_screen(reward_button, viewport_size, "reward_%d" % index) and bounds_ok
		var refs: Dictionary = home.get("refs")
		for key in ["chapter_previous", "chapter_next", "power_panel"]:
			bounds_ok = _within_screen(refs.get(key), viewport_size, key) and bounds_ok
		for index in range(refs.get("nav_buttons").size()):
			bounds_ok = _within_screen(refs.get("nav_buttons")[index], viewport_size, "nav_%d" % index) and bounds_ok
		var offer: Control = refs.get("offer_card")
		var offer_content_ok := Rect2(Vector2.ZERO, offer.size).encloses((refs.get("offer_icon") as Control).get_rect()) and Rect2(Vector2.ZERO, offer.size).encloses((refs.get("offer_label") as Control).get_rect())
		var controls_ok: bool = refs.get("nav_buttons").size() == 5 and offer_content_ok and not refs.has("left_actions") and not refs.has("right_actions") and not refs.has("gear_shortcut") and not refs.has("adventure_shortcut")
		var text_ok := headline != null and action != null and headline.size.y >= 16 and action.size.y >= 16 and _labels_fit(home)
		var image := root.get_texture().get_image()
		var path := folder.path_join("home-%dx%d.png" % [viewport_size.x, viewport_size.y])
		var capture_error := image.save_png(path)
		var passed: bool = bounds_ok and text_ok and controls_ok and capture_error == OK
		all_passed = all_passed and passed
		print("HOME_LAYOUT size=%s pass=%s bounds=%s text=%s controls=%s ui_scale=%.2f headline=%s action=%s capture=%d path=%s" % [viewport_size, passed, bounds_ok, text_ok, controls_ok, home.call("_text_scale"), _label_debug(headline), _label_debug(action), capture_error, path])
		main_scene.queue_free()
		await process_frame
	quit(0 if all_passed else 2)

func _within_screen(control: Control, viewport_size: Vector2i, key: String) -> bool:
	var rect := control.get_global_rect()
	var pixel_scale := float(viewport_size.x) / 720.0
	rect.position *= pixel_scale
	rect.size *= pixel_scale
	if rect.position.x < -1 or rect.position.y < -1 or rect.end.x > float(viewport_size.x) + 2 or rect.end.y > float(viewport_size.y) + 2:
		print("HOME_BOUNDS_OUT key=%s rect=%s viewport=%s" % [key, rect, viewport_size])
		return false
	return true

func _find_label(node: Node, target: String) -> Label:
	if node is Label and (node as Label).text == target:
		return node as Label
	for child in node.get_children():
		var found := _find_label(child, target)
		if found != null:
			return found
	return null

func _label_debug(label: Label) -> String:
	if label == null:
		return "missing"
	return "'%s'@%s font=%d visible=%s" % [label.text, label.size, label.get_theme_font_size("font_size"), label.is_visible_in_tree()]

func _labels_fit(node: Node) -> bool:
	var fits := true
	if node is Label and (node as Label).is_visible_in_tree():
		var label := node as Label
		var minimum_width := label.get_minimum_size().x
		if label.size.x + 1.0 < minimum_width:
			print("HOME_TEXT_OUT text=%s width=%.1f required=%.1f" % [label.text, label.size.x, minimum_width])
			fits = false
	for child in node.get_children():
		fits = _labels_fit(child) and fits
	return fits

func _qa_folder() -> String:
	var temp_root := OS.get_environment("TEMP")
	if temp_root.is_empty():
		temp_root = OS.get_user_data_dir()
	var folder := temp_root.path_join("orbrawl_qa")
	DirAccess.make_dir_recursive_absolute(folder)
	return folder
