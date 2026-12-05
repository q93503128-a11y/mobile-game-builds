extends SceneTree

const RESOLUTIONS := [Vector2i(320, 700), Vector2i(393, 873), Vector2i(450, 800)]
const SECTIONS := ["shop", "gear", "adventure", "growth"]

var failed := false
var fixture: Dictionary
var output_dir := ""
var profile: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	output_dir = _qa_folder()
	fixture = (load("res://tests/ui_review_fixture.gd").new() as RefCounted).call("build")
	profile = root.get_node("ProfileStore")
	var profile_before := _profile_snapshot()
	for viewport_size: Vector2i in RESOLUTIONS:
		root.size = viewport_size
		await _review_home(viewport_size)
		for section in SECTIONS:
			await _review_section(str(section), viewport_size)
	if _profile_snapshot() != profile_before:
		_fail("The visual review changed ProfileStore data.")
	var profile_unchanged := _profile_snapshot() == profile_before
	_check(profile_unchanged, "ProfileStore remains unchanged")
	print("MENU_REVIEW profile_unchanged=%s captures=%s output=%s" % [profile_unchanged, "home + four tabs + popup families at three sizes", output_dir])
	quit(2 if failed else 0)

func _review_home(viewport_size: Vector2i) -> void:
	var main_scene := await _new_main_scene(viewport_size)
	var ui: Control = main_scene.get("ui")
	ui.call("show_home", profile, main_scene.get("chapter"))
	await _settle()
	var home: Control = (ui.get("screen_root") as Control).get_child(0)
	var home_refs: Dictionary = home.get("refs")
	_check(home_refs.get("nav_buttons", []).size() == 5, "home nav count")
	await _capture("home", viewport_size)
	root.remove_child(main_scene)
	main_scene.free()
	await _settle()

func _review_section(section: String, viewport_size: Vector2i) -> void:
	var main_scene := await _new_main_scene(viewport_size)
	var ui: Control = main_scene.get("ui")
	var chapter: Array = main_scene.get("chapter")
	ui.call("show_section", section, profile, chapter, fixture)
	await _settle()
	var screen_root: Control = ui.get("screen_root")
	var menu: Control = screen_root.get_child(0)
	var refs: Dictionary = menu.get("refs")
	_check(refs.has("header"), section + " header exists")
	_check(refs.has("bottom_nav"), section + " nav exists")
	_check((refs.get("nav_buttons") as Array).size() == 5, section + " nav count")
	_check(str(menu.get("section_id")) == section, section + " selection")
	_check(_within_screen(refs.get("header") as Control, viewport_size), section + " header bounds")
	_assert_text_geometry(menu, viewport_size, section)
	var header_avatar := refs.get("header_avatar") as Control
	var header_portrait := refs.get("header_portrait") as Control
	_check(_within_rect(header_portrait.get_global_rect(), header_avatar.get_global_rect()), section + " profile icon stays inside its frame")
	_check(header_portrait.get_global_rect().get_center().distance_to(header_avatar.get_global_rect().get_center()) <= 1.0, section + " profile icon is centered in its frame")
	_assert_tree_inside(refs.get("title_bar") as Control, refs.get("title_bar") as Control, section + " title bar contents")
	_check(_within_screen(refs.get("bottom_nav") as Control, viewport_size), section + " nav bounds")
	await _capture(section, viewport_size)
	match section:
		"shop": await _review_shop(menu, ui, refs, viewport_size)
		"gear": await _review_gear(menu, refs, viewport_size)
		"adventure": await _review_adventure(main_scene, menu, refs, viewport_size)
		"growth": await _review_growth(menu, refs, viewport_size)
	if section == "adventure":
		main_scene.call("_navigate", "adventure")
		await _settle()
		menu = screen_root.get_child(0)
		refs = menu.get("refs")
	if refs.has("nav_buttons"):
		var nav: Array = refs.get("nav_buttons")
		await _click_control(nav[4] as Button)
		_check(str(main_scene.get("current_view")) == "growth", section + " nav route")
	root.remove_child(main_scene)
	main_scene.free()
	await _settle()

func _review_shop(menu: Control, ui: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var buttons: Array = refs.get("product_buttons", [])
	_check(buttons.size() >= 2, "fixture chest product cards")
	for product_card in buttons:
		_assert_tree_inside(product_card as Control, product_card as Control, "shop product card contents")
	if not buttons.is_empty():
		await _click_control(buttons[0] as Button)
		_check(refs.has("popup_body"), "shop product detail opens")
		_check_popup_geometry(menu, "shop detail")
		await _capture("shop-detail", viewport_size)
		await _close_menu_popup(menu, refs)
	var result_button: Button = refs.get("chest_result_button")
	_check(result_button != null, "chest result preview control")
	if result_button != null:
		(refs.get("scroll") as ScrollContainer).ensure_control_visible(result_button)
		await _settle()
		await _click_control(result_button)
		_check(refs.has("popup_body"), "chest result opens")
		_check_popup_geometry(menu, "chest result")
		var result_body: VBoxContainer = refs.get("popup_body")
		for result_card in result_body.get_children():
			if result_card is Control and not result_card is Button:
				_check((result_card as Control).size.x > 220, "chest result item cards fill popup width")
				_assert_tree_inside(result_card as Control, result_card as Control, "chest result card contents")
		await _capture("shop-chest-result", viewport_size)
		await _close_menu_popup(menu, refs)
	var category_buttons: Dictionary = refs.get("shop_categories")
	var recommended_button := category_buttons.get("recommended") as Button
	(refs.get("scroll") as ScrollContainer).ensure_control_visible(recommended_button)
	await _settle()
	await _click_control(recommended_button)
	_check(str(menu.get("shop_category")) == "recommended", "shop category selection")
	if refs.get("live_offer_button") is Button:
		await _click_control(refs.get("live_offer_button") as Button)
		_check((ui.get("modal_root") as Control).get_child_count() > 0, "existing offer flow opens")
		await _capture("shop-live-offer", viewport_size)
		var close_offer := _find_button(ui.get("modal_root"), "닫기")
		if close_offer != null:
			await _click_control(close_offer)

func _review_gear(menu: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var slots: Dictionary = refs.get("gear_slots")
	_check(slots.size() == 6, "six gear slots")
	var hero: Control = refs.get("gear_hero")
	var slot_grid := refs.get("gear_slot_row") as GridContainer
	_check(hero != null and slot_grid != null and hero.get_parent() == slot_grid.get_parent(), "gear portrait and slot grid share the loadout panel")
	_check(hero != null and hero.is_visible_in_tree() and hero.size.x > 0 and hero.size.y > 0, "gear hero receives visible layout space")
	var slots_panel := refs.get("gear_slots_panel") as Control
	_check(slot_grid.columns == 2, "gear slots use a readable two-column layout")
	_check(slot_grid.get_global_rect().end.y <= slots_panel.get_global_rect().end.y - 4, "gear slots fit inside their panel")
	for slot_card in slots.values():
		_assert_tree_inside(slot_card as Control, slot_card as Control, "gear slot card contents")
	await _click_control(slots.get("weapon") as Button)
	_check(refs.has("popup_body"), "gear detail opens")
	_check_popup_geometry(menu, "gear detail")
	await _capture("gear-detail", viewport_size)
	await _close_menu_popup(menu, refs)
	var inventory: Array = refs.get("inventory_item_buttons", [])
	_check(inventory.size() >= 6, "fixture inventory grid")
	var inventory_grid := refs.get("inventory_grid") as Control
	var inventory_panel := refs.get("gear_inventory_panel") as Control
	_check(inventory_grid.get_global_rect().end.y <= inventory_panel.get_global_rect().end.y - 4, "inventory grid fits inside its panel")
	_check((inventory_grid as GridContainer).columns == 2, "inventory uses two readable columns")
	var menu_scroll := refs.get("scroll") as ScrollContainer
	if inventory.size() >= 6:
		var first_item := (inventory[0] as Control).get_global_rect()
		var second_item := (inventory[1] as Control).get_global_rect()
		var fourth_item := (inventory[3] as Control).get_global_rect()
		_check(first_item.size.x > 100 and second_item.size.x > 100, "inventory cells receive usable width")
		_check(second_item.position.x > first_item.position.x and is_equal_approx(second_item.position.y, first_item.position.y), "inventory uses aligned two-column rows")
		_check(fourth_item.position.y > first_item.position.y, "inventory wraps to its next row")
	if not inventory.is_empty():
		(refs.get("scroll") as ScrollContainer).ensure_control_visible(inventory[0] as Control)
		await _settle()
		await _click_control(inventory[0] as Button)
		_check(refs.has("popup_body"), "inventory item detail opens")
		_check_popup_geometry(menu, "inventory detail")
		await _close_menu_popup(menu, refs)
	var scroll_before := menu_scroll.scroll_vertical
	var nav_before := (refs.get("bottom_nav") as Control).get_global_rect()
	menu_scroll.scroll_vertical = mini(roundi(menu_scroll.get_v_scroll_bar().max_value), scroll_before + 120)
	await _settle()
	_check(menu_scroll.scroll_vertical > scroll_before, "gear content has a working vertical scroll range")
	_check((refs.get("bottom_nav") as Control).get_global_rect() == nav_before, "gear bottom navigation stays fixed while content scrolls")

func _review_adventure(main_scene: Node, menu: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var dungeons: Array = refs.get("dungeon_buttons", [])
	_check(dungeons.size() == 4, "four review dungeon cards")
	if dungeons.size() >= 4:
		var first_card := (dungeons[0] as Control).get_global_rect()
		var second_card := (dungeons[1] as Control).get_global_rect()
		var third_card := (dungeons[2] as Control).get_global_rect()
		_check(first_card.size.x > 200 and second_card.size.x > 200, "dungeon cards receive usable width")
		_check(second_card.position.x > first_card.position.x and is_equal_approx(second_card.position.y, first_card.position.y), "dungeons share the first two-column row")
		_check(third_card.position.y > first_card.position.y, "dungeons wrap into the next row")
	if not dungeons.is_empty():
		for dungeon_card in dungeons:
			_assert_tree_inside(dungeon_card as Control, dungeon_card as Control, "adventure card contents")
			_check(_find_texture(dungeon_card, "gold-vein.png", "crystal-grotto.png", "guardian-arena.png", "ancient-tower.png") != null, "dungeon card has an independent illustration")
		(refs.get("scroll") as ScrollContainer).ensure_control_visible(dungeons[0] as Control)
		await _settle()
		await _click_control(dungeons[0] as Button)
		_check(refs.has("popup_body"), "adventure detail opens")
		_check(_find_texture(refs.get("popup_body"), "gold-vein.png", "crystal-grotto.png", "guardian-arena.png", "ancient-tower.png") != null, "adventure popup contains its illustration")
		_check_popup_geometry(menu, "adventure detail")
		await _capture("adventure-detail", viewport_size)
		await _close_menu_popup(menu, refs)
	var start: Button = refs.get("chapter_start")
	_check(start != null, "chapter start is connected")
	_assert_tree_inside(refs.get("chapter_panel") as Control, refs.get("chapter_panel") as Control, "adventure chapter panel contents")
	if start != null:
		_check((start as Control).get_global_rect().end.y <= (refs.get("chapter_panel") as Control).get_global_rect().end.y - 4, "chapter actions fit inside the progress panel")
	if start != null:
		(refs.get("scroll") as ScrollContainer).ensure_control_visible(start)
		await _settle()
		await _click_control(start)
		_check(str(main_scene.get("current_view")) == "battle", "chapter start routes to existing combat")
		main_scene.call("_return_home")
		await _settle()

func _review_growth(menu: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var cards: Array = refs.get("growth_cards", [])
	_check(cards.size() == 3, "three growth stat cards")
	var upgrade_buttons: Array = refs.get("growth_card_upgrade_buttons", [])
	_check(upgrade_buttons.size() == 3, "growth cards show all three disabled upgrade controls")
	for upgrade_button in upgrade_buttons:
		_check((upgrade_button as Button).disabled, "fixture upgrade does not change profile data")
	_assert_tree_inside(refs.get("growth_total_panel") as Control, refs.get("growth_total_panel") as Control, "growth summary panel contents")
	for growth_card in cards:
		_assert_tree_inside(growth_card as Control, growth_card as Control, "growth card contents")
	if refs.has("growth_milestone_labels"):
		var milestone_labels := refs.get("growth_milestone_labels") as Control
		var milestone_panel := refs.get("growth_milestones_panel") as Control
		_check(milestone_labels.get_global_rect().end.y <= milestone_panel.get_global_rect().end.y - 4, "growth reward labels fit inside their panel")
		var progress_fill := refs.get("growth_progress_fill") as Control
		_check(progress_fill != null and progress_fill.size.x > 0, "growth reward track renders fixture progress")
	if not cards.is_empty():
		await _click_control(cards[0] as Button)
		_check(refs.has("popup_body"), "growth detail opens")
		_check_popup_geometry(menu, "growth detail")
		await _capture("growth-detail", viewport_size)
		var upgrade: Button = refs.get("growth_upgrade_button")
		_check(upgrade != null and upgrade.disabled, "visual fixture does not apply an upgrade")
		await _close_menu_popup(menu, refs)

func _new_main_scene(viewport_size: Vector2i) -> Node:
	var scene: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	root.size = viewport_size
	await _settle()
	return scene

func _settle() -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func _close_menu_popup(menu: Control, refs: Dictionary) -> void:
	var close := refs.get("popup_close") as Button
	if close != null:
		await _click_control(close)
	else:
		menu.call("_close_popup")
		await _settle()

func _click_control(control: Control) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = control.get_global_rect().get_center()
	event.pressed = true
	root.push_input(event, true)
	await process_frame
	event.pressed = false
	root.push_input(event, true)
	await process_frame
	await _settle()

func _capture(name: String, viewport_size: Vector2i) -> void:
	await _settle()
	var image := root.get_texture().get_image()
	var path := output_dir.path_join("ui-%s-%dx%d.png" % [name, viewport_size.x, viewport_size.y])
	var error := image.save_png(path)
	_check(error == OK, "capture " + path)
	_check(image.get_size() == viewport_size, "capture dimensions " + name)
	print("MENU_CAPTURE section=%s size=%s path=%s error=%s" % [name, image.get_size(), path, error])

func _assert_tree_inside(node: Control, bounds_owner: Control, label: String) -> void:
	var bounds := bounds_owner.get_global_rect()
	for child in node.get_children():
		if not child is Control:
			continue
		var rect := (child as Control).get_global_rect()
		var inside := rect.position.x >= bounds.position.x - 1 and rect.position.y >= bounds.position.y - 1
		inside = inside and rect.end.x <= bounds.end.x + 1 and rect.end.y <= bounds.end.y + 1
		_check(inside, label)
		if not inside:
			print("MENU_CHILD_OUT name=%s child=%s rect=%s bounds=%s" % [label, (child as Control).name, rect, bounds])
		_assert_tree_inside(child as Control, bounds_owner, label)

func _check_popup_geometry(menu: Control, name: String) -> void:
	var refs: Dictionary = menu.get("refs")
	var panel := refs.get("popup_panel") as Control
	var scroll := refs.get("popup_scroll") as Control
	var body := refs.get("popup_body") as Control
	var close := refs.get("popup_close") as Control
	var close_icon := refs.get("popup_close_icon") as Control
	var footer := refs.get("popup_footer") as Control
	_check(panel != null and panel.size.x > 400 and panel.size.y > 450, name + " popup panel has usable size")
	_check(scroll != null and scroll.size.x > 350 and scroll.size.y > 240, name + " popup scroll has usable area")
	_check(body != null and body.size.x >= scroll.size.x - 12, name + " popup content fills scroll width")
	_check(footer != null and footer.get_child_count() > 0 and footer.size.y >= 70, name + " popup action stays in a fixed footer")
	if footer != null and panel != null:
		_check(_within_rect(footer.get_global_rect(), panel.get_global_rect()), name + " popup footer stays inside the modal")
		for child in footer.get_children():
			if child is Control:
				_check(_within_rect((child as Control).get_global_rect(), panel.get_global_rect()), name + " popup action stays inside the modal")
	var scroll_bar: VScrollBar = scroll.get_v_scroll_bar() if scroll != null else null
	var body_fits := body != null and scroll != null and body.size.y <= scroll.size.y + 4
	var body_scrolls := body != null and scroll != null and scroll_bar != null and scroll_bar.max_value > scroll_bar.page + 1
	_check(body_fits or body_scrolls, name + " popup content fits or scrolls without clipping")
	if close != null and close_icon != null:
		var button_rect := close.get_global_rect()
		var icon_rect := close_icon.get_global_rect()
		var center_error := button_rect.get_center().distance_to(icon_rect.get_center())
		_check(center_error <= 2.0, name + " popup close icon is centered in its hit area")
	if panel != null and scroll != null and body != null:
		print("POPUP_GEOMETRY %s panel=%s scroll=%s body=%s" % [name, panel.size, scroll.size, body.size])

func _within_screen(control: Control, viewport_size: Vector2i) -> bool:
	var rect := control.get_global_rect()
	var scale := float(viewport_size.x) / 720.0
	rect.position *= Vector2(scale, scale)
	rect.size *= Vector2(scale, scale)
	return rect.position.x >= -1 and rect.position.y >= -1 and rect.end.x <= viewport_size.x + 2 and rect.end.y <= viewport_size.y + 2

func _within_rect(rect: Rect2, bounds: Rect2) -> bool:
	return rect.position.x >= bounds.position.x - 1 and rect.position.y >= bounds.position.y - 1 and rect.end.x <= bounds.end.x + 1 and rect.end.y <= bounds.end.y + 1

func _profile_snapshot() -> Dictionary:
	return {
		"gold": profile.get("gold"), "gems": profile.get("gems"), "parts": profile.get("parts"),
		"attack": profile.get("attack"), "defense": profile.get("defense"), "max_hp": profile.get("max_hp"),
		"highest_stage_reached": profile.get("highest_stage_reached"), "claimed_stage_rewards": profile.get("claimed_stage_rewards").duplicate(),
		"offer_purchased": profile.get("offer_purchased")
	}

func _find_button(node: Node, target: String) -> Button:
	if node is Button and (node as Button).text == target:
		return node as Button
	for child in node.get_children():
		var found := _find_button(child, target)
		if found != null:
			return found
	return null

func _find_texture(node: Node, a: String, b: String, c: String, d: String) -> TextureRect:
	if node is TextureRect:
		var texture := (node as TextureRect).texture
		if texture != null and (texture.resource_path.ends_with(a) or texture.resource_path.ends_with(b) or texture.resource_path.ends_with(c) or texture.resource_path.ends_with(d)):
			return node as TextureRect
	for child in node.get_children():
		var found := _find_texture(child, a, b, c, d)
		if found != null:
			return found
	return null

func _assert_text_geometry(root_node: Control, viewport_size: Vector2i, section: String) -> void:
	var labels: Array[Label] = []
	_collect_labels(root_node, labels)
	var pixel_scale := float(viewport_size.x) / 720.0
	for label in labels:
		if not label.is_visible_in_tree() or label.text.strip_edges().is_empty():
			continue
		var font_size := label.get_theme_font_size("font_size")
		var physical_font_size := float(font_size) * pixel_scale
		_check(physical_font_size >= 12.0, section + " readable rendered text size")
		var required_height := label.get_theme_font("font").get_height(font_size)
		_check(label.size.y + 2.0 >= required_height, section + " label line fits its control")
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var required_width := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			_check(label.size.x + 2.0 >= required_width, section + " unwrapped text fits its control: " + label.text + " width=" + str(label.size.x) + " required=" + str(required_width))
	for parent in [root_node]:
		_assert_sibling_labels_nonoverlapping(parent, section)
		for child in parent.get_children():
			if child is Control:
				_assert_sibling_labels_nonoverlapping_recursive(child as Control, section)

func _collect_labels(node: Node, output: Array[Label]) -> void:
	if node is Label:
		output.append(node as Label)
	for child in node.get_children():
		_collect_labels(child, output)

func _assert_sibling_labels_nonoverlapping_recursive(node: Control, section: String) -> void:
	_assert_sibling_labels_nonoverlapping(node, section)
	for child in node.get_children():
		if child is Control:
			_assert_sibling_labels_nonoverlapping_recursive(child as Control, section)

func _assert_sibling_labels_nonoverlapping(parent: Control, section: String) -> void:
	var siblings: Array[Label] = []
	for child in parent.get_children():
		if child is Label and (child as Label).is_visible_in_tree():
			siblings.append(child as Label)
	for left_index in range(siblings.size()):
		for right_index in range(left_index + 1, siblings.size()):
			var left_rect := siblings[left_index].get_global_rect()
			var right_rect := siblings[right_index].get_global_rect()
			if left_rect.intersects(right_rect):
				print("TEXT_RECT_OVERLAP section=%s left=%s rect=%s right=%s rect=%s" % [section, siblings[left_index].text, left_rect, siblings[right_index].text, right_rect])
			_check(not left_rect.intersects(right_rect), section + " sibling labels do not overlap: " + siblings[left_index].text + " / " + siblings[right_index].text)

func _qa_folder() -> String:
	var temp_root := OS.get_environment("TEMP")
	if temp_root.is_empty():
		temp_root = OS.get_user_data_dir()
	var folder := temp_root.path_join("orbrawl_qa").path_join("menu-redesign")
	DirAccess.make_dir_recursive_absolute(folder)
	return folder

func _check(condition: bool, name: String) -> void:
	if not condition:
		_fail(name)

func _fail(message: String) -> void:
	failed = true
	push_error("MENU_REVIEW_FAIL: " + message)
