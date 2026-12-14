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
		var headline := _find_label(home, "초록의 회랑")
		var action := _find_label(home, "전투 시작")
		var bounds_ok := true
		for key in ["header", "chapter_selector", "character_shadow", "hero", "offer_card", "rewards_panel", "start", "status_strip", "bottom_nav", "menu_button", "left_major_button", "right_major_button"]:
			var control: Control = home.get("refs").get(key)
			bounds_ok = _within_screen(control, viewport_size, key) and bounds_ok
		for index in range(home.get("refs").get("reward_buttons").size()):
			var reward_button: Control = home.get("refs").get("reward_buttons")[index]
			bounds_ok = _within_screen(reward_button, viewport_size, "reward_%d" % index) and bounds_ok
		var refs: Dictionary = home.get("refs")
		for key in ["chapter_previous", "chapter_next", "power_panel", "wallet_row"]:
			bounds_ok = _within_screen(refs.get(key), viewport_size, key) and bounds_ok
		var wallet_row: Control = refs.get("wallet_row")
		var wallet_debug := ""
		for index in range(wallet_row.get_child_count()):
			var wallet_chip := wallet_row.get_child(index) as Control
			wallet_debug += "%s:%s " % [wallet_chip.position, wallet_chip.size]
			bounds_ok = _within_screen(wallet_chip, viewport_size, "wallet_%d" % index) and bounds_ok
		for action_group in [refs.get("left_actions"), refs.get("right_actions"), refs.get("support_buttons")]:
			for index in range(action_group.size()):
				bounds_ok = _within_screen(action_group[index] as Control, viewport_size, "action_%d" % index) and bounds_ok
		for index in range(refs.get("nav_buttons").size()):
			bounds_ok = _within_screen(refs.get("nav_buttons")[index], viewport_size, "nav_%d" % index) and bounds_ok
		var offer: Control = refs.get("offer_card")
		var offer_icon: Control = refs.get("offer_icon")
		var offer_label: Control = refs.get("offer_label")
		var offer_content_ok := Rect2(Vector2.ZERO, offer.size).encloses(Rect2(offer_icon.position, offer_icon.size)) and Rect2(Vector2.ZERO, offer.size).encloses(Rect2(offer_label.position, offer_label.size))
		var reward_title: Label = refs.get("rewards_title")
		var reward_count: Label = refs.get("progress_label")
		var rewards_panel := refs.get("rewards_panel") as Control
		var reward_icons: Array = refs.get("reward_icons", [])
		var reward_labels: Array = refs.get("reward_labels", [])
		var progress_track := refs.get("progress_track") as Control
		var reward_banner_ok := reward_title != null and reward_count != null and rewards_panel != null and progress_track != null
		if reward_banner_ok:
			var title_rect := _visible_label_rect(reward_title)
			var count_rect := _visible_label_rect(reward_count)
			var title_count_clear := not title_rect.intersects(count_rect, true)
			var title_clears_crest := title_rect.position.x > rewards_panel.get_global_rect().position.x + 36 and title_rect.end.y <= progress_track.get_global_rect().position.y
			var count_stays_inside_ribbon := reward_count.position.x + reward_count.size.x <= rewards_panel.size.x * 0.92
			var title_chest_clear := true
			var count_chest_clear := true
			var stage_labels_clear := true
			for index in range(reward_icons.size()):
				var icon_rect := (reward_icons[index] as Control).get_global_rect()
				title_chest_clear = title_chest_clear and not title_rect.intersects(icon_rect, true)
				count_chest_clear = count_chest_clear and not count_rect.intersects(icon_rect, true)
				stage_labels_clear = stage_labels_clear and index < reward_labels.size() and not icon_rect.intersects(_visible_label_rect(reward_labels[index] as Label), true)
			reward_banner_ok = title_count_clear and title_clears_crest and count_stays_inside_ribbon and title_chest_clear and count_chest_clear and stage_labels_clear
			if not reward_banner_ok:
				print("HOME_REWARD_GEOMETRY size=%s title=%s count=%s panel=%s title_count_clear=%s title_clears_crest=%s count_inside_ribbon=%s title_chest_clear=%s count_chest_clear=%s stage_labels_clear=%s" % [viewport_size, title_rect, count_rect, rewards_panel.size, title_count_clear, title_clears_crest, count_stays_inside_ribbon, title_chest_clear, count_chest_clear, stage_labels_clear])
		(refs.get("menu_button") as Button).pressed.emit()
		await process_frame
		var menu_open: bool = (refs.get("menu_overlay") as Control).visible
		(refs.get("menu_close") as Button).pressed.emit()
		await process_frame
		var menu_closed: bool = not is_instance_valid(refs.get("menu_overlay")) or not (refs.get("menu_overlay") as Control).is_inside_tree()
		var controls_ok: bool = refs.get("nav_buttons").size() == 5 and wallet_row.get_child_count() == 3 and offer_content_ok and reward_banner_ok and refs.get("left_actions").size() == 3 and refs.get("right_actions").size() == 3 and refs.get("support_buttons").size() == 2 and refs.get("reward_buttons").size() == 3 and refs.has("gear_shortcut") and refs.has("adventure_shortcut") and menu_open and menu_closed
		var text_ok := headline != null and action != null and headline.size.y >= 16 and action.size.y >= 16 and _labels_fit(home)
		var image := root.get_texture().get_image()
		var path := folder.path_join("home-%dx%d.png" % [viewport_size.x, viewport_size.y])
		var capture_error := image.save_png(path)
		var passed: bool = bounds_ok and text_ok and controls_ok and capture_error == OK
		all_passed = all_passed and passed
		print("HOME_LAYOUT size=%s pass=%s bounds=%s text=%s controls=%s rewards_no_overlap=%s ui_scale=%.2f wallets=%s headline=%s action=%s capture=%d path=%s" % [viewport_size, passed, bounds_ok, text_ok, controls_ok, reward_banner_ok, float(viewport_size.x) / 720.0, wallet_debug.strip_edges(), _label_debug(headline), _label_debug(action), capture_error, path])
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

func _visible_label_rect(label: Label) -> Rect2:
	var control_rect := label.get_global_rect()
	var font := label.get_theme_font("font")
	if font == null or label.text.is_empty():
		return control_rect
	var font_size := label.get_theme_font_size("font_size")
	var measured := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size)
	var transform_scale := label.get_global_transform_with_canvas().get_scale()
	var glyph_size := Vector2(measured.x * transform_scale.x, measured.y * transform_scale.y)
	var glyph_x := control_rect.position.x
	match label.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_CENTER:
			glyph_x += (control_rect.size.x - glyph_size.x) * 0.5
		HORIZONTAL_ALIGNMENT_RIGHT:
			glyph_x += control_rect.size.x - glyph_size.x
	var glyph_y := control_rect.position.y + (control_rect.size.y - glyph_size.y) * 0.5
	return Rect2(Vector2(glyph_x, glyph_y), glyph_size).grow(2.0)

func _label_debug(label: Label) -> String:
	if label == null:
		return "missing"
	return "'%s'@%s font=%d visible=%s" % [label.text, label.size, label.get_theme_font_size("font_size"), label.is_visible_in_tree()]

func _labels_fit(node: Node) -> bool:
	var fits := true
	if node is Label and (node as Label).is_visible_in_tree():
		var label := node as Label
		var minimum_width := label.get_minimum_size().x
		var minimum_height := label.get_minimum_size().y
		if label.size.x + 1.0 < minimum_width or label.size.y + 1.0 < minimum_height:
			print("HOME_TEXT_OUT text=%s size=%s required=(%.1f,%.1f)" % [label.text, label.size, minimum_width, minimum_height])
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
