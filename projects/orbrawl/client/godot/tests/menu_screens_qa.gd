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
		await _review_inventory_limits(viewport_size)
	await _review_reward_states()
	await _review_short_layout()
	await _review_amounts_and_input()
	await _review_transitions()
	if _profile_snapshot() != profile_before:
		_fail("The visual review changed ProfileStore data.")
	var profile_unchanged := _profile_snapshot() == profile_before
	_check(profile_unchanged, "ProfileStore remains unchanged")
	print("MENU_REVIEW profile_unchanged=%s captures=%s output=%s" % [profile_unchanged, "home + four tabs + popup families at three sizes and compact layout", output_dir])
	quit(2 if failed else 0)

func _review_home(viewport_size: Vector2i) -> void:
	var main_scene := await _new_main_scene(viewport_size)
	var ui: Control = main_scene.get("ui")
	ui.call("show_home", profile, main_scene.get("chapter"))
	await _settle()
	var home: Control = (ui.get("screen_root") as Control).get_child(0)
	var home_refs: Dictionary = home.get("refs")
	_check(home_refs.get("nav_buttons", []).size() == 5, "home nav count")
	_check_nav_selection(home_refs.get("nav_buttons", []), "home", "home")
	_assert_text_geometry(home, viewport_size, "home")
	await _capture("home", viewport_size)
	await _click_control(home_refs.menu_button)
	await _capture("home-menu", viewport_size)
	await _click_control(home_refs.menu_close)
	await _click_control(home_refs.reward_buttons[0])
	await _capture("home-rewards", viewport_size)
	_assert_text_geometry(ui.modal_root, viewport_size, "rewards")
	await _click_control(home_refs.nav_buttons[1])
	_check(main_scene.current_view == "home", "modal blocks navigation behind the scrim")
	await _click_control(_find_button(ui.modal_root, "닫기"))
	root.remove_child(main_scene)
	main_scene.free()
	await _settle()

func _review_section(section: String, viewport_size: Vector2i) -> void:
	var main_scene := await _new_main_scene(viewport_size)
	var ui: Control = main_scene.get("ui")
	var chapter: Array = main_scene.get("chapter")
	ui.call("show_section", section, profile, chapter)
	_check_images(ui.screen_root.get_child(0), section)
	await _settle()
	var live: Control = ui.screen_root.get_child(0)
	_assert_text_geometry(live, viewport_size, "live-" + section)
	await _capture("live-" + section, viewport_size)
	if section == "shop":
		_check(live.refs.product_buttons.is_empty(), "sample products absent in normal catalog")
		await _review_selection_shelf(main_scene, live, viewport_size)
		live = ui.screen_root.get_child(0)
		for category in ["gems", "packages"]:
			await _click_control(live.refs.shop_categories[category])
			_check(live.refs.box_cards.is_empty() and not live.refs.has("growth_link"), "category clears old shortcuts")
			_check(live.refs.product_buttons.is_empty() and live.refs.has("live_offer_button"), "no sample sales in " + category)
			_assert_text_geometry(live, viewport_size, "live " + category)
			await _capture("live-shop-" + category, viewport_size)
		await _click_control(live.refs.shop_categories.recommended)
		_check(live.refs.live_offer_button != null, "catalog presents the existing offer")
		await _capture("live-shop-recommended", viewport_size)
	elif section == "adventure":
		_check(live.refs.dungeon_buttons.is_empty(), "sample dungeons absent in normal campaign")
		_check(live.refs.milestones.size() == chapter.size(), "one banner per real milestone")
		_check(live.refs.milestones.back().get_global_rect().end.y <= live.refs.bottom_nav.get_global_rect().position.y, "last reward fully visible")
		await _click_control(live.refs.milestones.back())
		_check(ui.modal_root.get_child_count() > 0, "campaign rewards open existing route")
		_check_popup_geometry(ui.modal_root.get_child(0), "first clears")
		await _capture("live-adventure-rewards", viewport_size)
		await _click_control(_find_button(ui.modal_root, "닫기"))
	elif section == "gear":
		_check(live.rack != null and live.refs.inventory_item_buttons.size() == profile.armory.pieces.size(), "owned inventory")
		_check(live.rack.equipped.has("weapon"), "persistent weapon")
		await _review_gear_actions(live, viewport_size)
		await _click_control(live.refs.gear_slots.weapon)
		_check_popup_geometry(live, "live slot")
		await _capture("live-gear-detail", viewport_size)
		await _click_control(live.refs.popup_close)
		await _click_control(live.refs.box_buttons[1])
		_check(live.refs.choices.has("vesper"), "S selection catalog")
		await _click_control(live.refs.choices.vesper)
		_check(_find_button(live, "체험") != null, "rewardless preview action")
		await _capture("gear-preview",viewport_size)
		await _click_control(live.refs.popup_close)
	elif section == "growth":
		_check(live.refs.growth_costs.size()==3, "three permanent stats")
		await _click_control(live.refs.growth_rewards)
		_check_popup_geometry(live, "growth rewards")
		await _capture("growth-rewards", viewport_size)
		await _click_control(live.refs.popup_close)
		await _click_control(live.refs.growth_cards[1])
		_check_popup_geometry(live, "live stat")
		_check(not live.refs.growth_upgrade_button.disabled, "enough gold enables explicit confirmation")
		await _capture("live-growth-detail", viewport_size)
		await _click_control(live.refs.popup_close)
	ui.call("show_section", section, profile, chapter, fixture)
	_check_images(ui.screen_root.get_child(0), "demo-" + section)
	await _settle()
	var screen_root: Control = ui.get("screen_root")
	var menu: Control = screen_root.get_child(0)
	var refs: Dictionary = menu.get("refs")
	_check(refs.has("header"), section + " header exists")
	_check(refs.has("bottom_nav"), section + " nav exists")
	_check((refs.get("nav_buttons") as Array).size() == 5, section + " nav count")
	_check(str(menu.get("section_id")) == section, section + " selection")
	_check_nav_selection(refs.get("nav_buttons", []), section, section)
	_check(_within_screen(refs.get("header") as Control, viewport_size), section + " header bounds")
	_assert_text_geometry(menu, viewport_size, section)
	var header_avatar := refs.get("header_avatar") as Control
	var header_portrait := refs.get("header_portrait") as Control
	_check(_within_rect(header_portrait.get_global_rect(), header_avatar.get_global_rect()), section + " profile icon stays inside its frame")
	_check(header_portrait.get_global_rect().get_center().distance_to(header_avatar.get_global_rect().get_center()) <= 1.0, section + " profile icon is centered in its frame")
	var visible_scroll := refs.scroll as ScrollContainer
	_check(visible_scroll.get_global_rect().end.y <= refs.bottom_nav.get_global_rect().position.y, section + " fixed nav clears scroll")
	_check(visible_scroll.get_global_rect().position.y >= refs.header.get_global_rect().end.y, section + " fixed header clears scroll")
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
		var selected := ["shop", "gear", "home", "adventure", "growth"].find(section)
		await _click_control(nav[selected] as Button)
		_check(screen_root.get_child(0) == menu, section + " reselect preserves screen")
		await _click_control(nav[1 if section == "growth" else 4] as Button)
		var expected := "gear" if section == "growth" else "growth"
		_check(str(main_scene.get("current_view")) == expected, section + " nav route")
	root.remove_child(main_scene)
	main_scene.free()
	await _settle()

func _check_nav_selection(nav_buttons: Array, active_section: String, context: String) -> void:
	var ids := ["shop", "gear", "home", "adventure", "growth"]
	if nav_buttons.size() != ids.size():
		return
	for index in range(ids.size()):
		var button := nav_buttons[index] as Button
		var tile := button.get_child(0) as TextureRect if button.get_child_count() > 0 else null
		if tile == null or tile.texture == null:
			_fail(context + " nav tile texture is missing")
			continue
		var expected := "tab_lit.svg" if ids[index] == active_section else "tab_rest.svg"
		var icon := button.get_child(1) as TextureRect
		_check(absf(icon.get_global_rect().get_center().x - button.get_global_rect().get_center().x) < 1.1, context + " nav icon is centered")
		var active: bool = ids[index] == active_section
		_check(button.size.x == (224 if active else 124), context + " active tab expands")
		var labels := button.find_children("*", "Label", true, false)
		_check(labels.size() == int(active) and (not active or labels[0].text == button.accessibility_name), context + " selected label only")
		_check(tile.texture.resource_path.ends_with(expected), context + " highlights only the selected tab")

func _review_selection_shelf(main: Node, shop: Control, viewport_size: Vector2i) -> void:
	var refs: Dictionary = shop.refs
	var screen: Control = main.ui.screen_root
	var boxes: Array = profile.armory.boxes.duplicate()
	var revision: int = profile.armory.revision
	_check(refs.box_cards.size() == 2 and refs.draw_controls.is_empty(), "two owned box families without draws")
	_check(refs.weapon_samples.size() == 6, "S weapons visible")
	for card in refs.box_cards:
		_assert_tree_inside(card, card, "owned box layout")
	await _click_control(_find_button(shop, "S 선택 상자 획득처"))
	_check_popup_geometry(shop, "sources")
	await _capture("live-box-sources", viewport_size)
	await _cancel()
	var browse := _find_button(shop, "장비 선택 상자 장비 보기")
	_check(browse.get_global_rect().end.y <= refs.shop_subnav.get_global_rect().position.y + 1, "both boxes visible before scrolling")
	shop.scroll.ensure_control_visible(browse)
	await _settle()
	_check(browse.get_global_rect().end.y <= refs.shop_subnav.get_global_rect().position.y + 1, "last box action above categories")
	if shop.scroll.scroll_vertical > 0:
		await _capture("live-box-scroll", viewport_size)
	await _click_control(browse)
	var gear: Control = screen.get_child(0)
	_check(main.current_view == "gear" and gear.refs.has("choices"), "owned chest opens the gear catalogue")
	if gear.refs.has("choices"):
		_check(gear.refs.choices.has("dawn") and not gear.refs.choices.has("mirror"), "ordinary family only")
		_check_popup_geometry(gear, "box list")
		await _capture("live-box-options", viewport_size)
		await _click_control(_find_button(gear, "S 계열"))
		_check(gear.refs.choices.has("mirror") and not gear.refs.choices.has("dawn"), "box switch updates family")
		_check_popup_geometry(gear, "S box list")
		await _capture("live-box-rare", viewport_size)
		await _cancel()
	await _click_control(gear.refs.nav_buttons[0])
	var market: Control = screen.get_child(0)
	var weapon: Button = market.refs.weapon_samples.back()
	var name_text := weapon.accessibility_name
	await _click_control(weapon)
	gear = screen.get_child(0)
	_check(main.current_view == "gear" and _find_button(gear, "체험") != null, "inspect S item with zero boxes")
	if gear.refs.has("popup_panel"):
		var labels: Array[Label] = []
		_collect_labels(gear.refs.popup_panel, labels)
		_check(labels.any(func(label: Label) -> bool: return label.text == name_text), "weapon matches tapped preview")
		_check_popup_geometry(gear, "S weapon preview")
		await _capture("live-box-weapon", viewport_size)
		await _cancel()
	await _click_control(gear.refs.nav_buttons[0])
	market = screen.get_child(0)
	if viewport_size == Vector2i(393, 873):
		await _click_control(_find_button(market, "장비 선택 상자 획득처"))
		await _click_control(_find_button(market.refs.popup_panel, "모험"))
		_check(main.current_view == "adventure" and not is_instance_valid(market), "source link replaces the shop with adventure")
		await _click_control(screen.get_child(0).refs.nav_buttons[0])
		market = screen.get_child(0)
	await _click_control(market.refs.growth_link)
	_check(main.current_view == "growth", "cumulative track goes to growth")
	await _click_control(screen.get_child(0).refs.nav_buttons[0])
	_check(profile.armory.boxes == boxes and profile.armory.revision == revision, "inspection never spends a box")

func _review_shop(menu: Control, ui: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var buttons: Array = refs.get("product_buttons", [])
	_check(buttons.size() >= 2, "fixture chest product cards")
	for product_card in buttons:
		_assert_tree_inside(product_card as Control, product_card as Control, "shop product card contents")
	var draw_controls: Array = refs.get("draw_controls", [])
	_check(draw_controls.size() == buttons.size() * 2, "each fixture chest presents one and ten draw samples")
	for draw_control in draw_controls:
		_check((draw_control as Button).disabled, "draw sample buttons do not perform purchases")
	var category_rail := refs.get("shop_subnav") as Control
	_check(category_rail != null and _within_screen(category_rail, viewport_size), "shop categories stay in the fixed lower rail")
	_check(category_rail != null and category_rail.get_global_rect().position.y > (refs.get("scroll") as Control).get_global_rect().position.y, "shop category rail follows the scroll content")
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
		_check(category_rail.get_global_rect().position.y >= result_button.get_global_rect().end.y - 1.0, "last shop action clear of categories")
		if refs.scroll.scroll_vertical > 0:
			await _capture("shop-scroll", viewport_size)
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
	for category in ["gems", "packages"]:
		await _click_control(refs.shop_categories[category])
		_assert_text_geometry(menu, viewport_size, "shop-" + category)
		await _capture("shop-" + category, viewport_size)
	var recommended_button := refs.shop_categories.recommended as Button
	await _settle()
	await _click_control(recommended_button)
	_check(str(menu.get("shop_category")) == "recommended", "shop category selection")
	await _capture("shop-recommended", viewport_size)
	if refs.get("live_offer_button") is Button:
		await _click_control(refs.get("live_offer_button") as Button)
		_check((ui.get("modal_root") as Control).get_child_count() > 0, "existing offer flow opens")
		_assert_text_geometry(ui.modal_root, viewport_size, "offer")
		await _capture("shop-live-offer", viewport_size)
		var close_offer := _find_button(ui.get("modal_root"), "닫기")
		if close_offer != null:
			await _click_control(close_offer)

func _review_gear_actions(view: Control, size: Vector2i) -> void:
	var refs: Dictionary = view.refs
	var worn: int = view.rack.worn.weapon
	_check(refs.inventory_item_buttons[0].get_meta("piece") == worn, "equal grades show equipped first")
	await _click_control(refs.gear_order)
	_check_popup_geometry(view, "gear order")
	await _capture("gear-order", size)
	await _click_control(refs.sort_options[1])
	_check(refs.inventory_item_buttons[0].get_meta("piece") == view.rack.serial, "newest first by instance")
	await _click_control(refs.gear_order)
	await _click_control(refs.filters["방어구"])
	_check(refs.inventory_item_buttons.is_empty(), "empty armor filter")
	await _click_control(refs.gear_order)
	await _click_control(_find_button(view, "초기화"))
	_check(refs.inventory_item_buttons[0].get_meta("piece") == worn and refs.inventory_item_buttons.size() == 2, "order and filter reset")
	await _click_control(refs.merge)
	_check_popup_geometry(view, "gear merge list")
	_check(refs.picker_rows.size() == 1, "mounted sword is target, never material")
	await _capture("gear-merge", size)
	await _click_control(refs.picker_rows[0])
	_check(_find_button(view, "장비 합성") != null, "merge leads to confirmation")
	await _click_control(refs.popup_close)
	await _click_control(refs.upgrade_picker)
	_check_popup_geometry(view, "gear slot list")
	await _capture("gear-upgrades", size)
	await _click_control(refs.picker_rows[0])
	_check(_find_button(view, "슬롯 강화") != null, "upgrade leads to confirmation")
	await _click_control(refs.popup_close)

func _review_gear(menu: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var slots: Dictionary = refs.get("gear_slots")
	_check(slots.size() == 6, "six gear slots")
	var hero: Control = refs.get("gear_hero")
	var slot_row := refs.get("gear_slot_row") as HBoxContainer
	_check(hero != null and slot_row != null and hero.get_parent().get_parent() == slot_row, "gear portrait is centered between the two slot columns")
	_check(hero != null and hero.is_visible_in_tree() and hero.size.x > 0 and hero.size.y > 0, "gear hero receives visible layout space")
	var slots_panel := refs.get("gear_slots_panel") as Control
	var left_slots := refs.get("gear_left_slots") as VBoxContainer
	var right_slots := refs.get("gear_right_slots") as VBoxContainer
	_check(left_slots != null and left_slots.get_child_count() == 3, "three gear slots on the left")
	_check(right_slots != null and right_slots.get_child_count() == 3, "three gear slots on the right")
	_check(slot_row.get_global_rect().end.y <= slots_panel.get_global_rect().end.y - 108, "gear slots stay above the profile stat strip")
	if hero != null and left_slots != null and right_slots != null:
		var hero_rect := hero.get_global_rect()
		for slot_card in left_slots.get_children():
			_check((slot_card as Control).get_global_rect().get_center().x < hero_rect.get_center().x, "left equipment stays left of the orb")
		for slot_card in right_slots.get_children():
			_check((slot_card as Control).get_global_rect().get_center().x > hero_rect.get_center().x, "right equipment stays right of the orb")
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
	_check((inventory_grid as GridContainer).columns == 5, "inventory uses the reference five-column grid")
	var menu_scroll := refs.get("scroll") as ScrollContainer
	if inventory.size() >= 6:
		var first_item := (inventory[0] as Control).get_global_rect()
		var second_item := (inventory[1] as Control).get_global_rect()
		var fifth_item := (inventory[4] as Control).get_global_rect()
		var sixth_item := (inventory[5] as Control).get_global_rect()
		_check(first_item.size.x > 45 and second_item.size.x > 45, "inventory cells remain touchable at five columns")
		_check(second_item.position.x > first_item.position.x and is_equal_approx(second_item.position.y, first_item.position.y), "inventory uses aligned five-column rows")
		_check(fifth_item.position.x > first_item.position.x and is_equal_approx(fifth_item.position.y, first_item.position.y), "first inventory row has five columns")
		_check(sixth_item.position.y > first_item.position.y, "sixth item wraps to the next row")
	if not inventory.is_empty():
		(refs.get("scroll") as ScrollContainer).ensure_control_visible(inventory[0] as Control)
		await _settle()
		await _click_control(inventory[0] as Button)
		_check(refs.has("popup_body"), "inventory item detail opens")
		_check_popup_geometry(menu, "inventory detail")
		await _capture("gear-inventory", viewport_size)
		await _close_menu_popup(menu, refs)
	await _click_control(refs.gear_order)
	await _click_control(refs.filters["장신구"])
	_check(refs.inventory_item_buttons.size() == 4, "filter selects rings and charms")
	await _click_control(refs.gear_order)
	await _click_control(refs.filters["전체"])
	_check(refs.inventory_item_buttons.size() == 6, "filter restores inventory")
	var nav_before := (refs.get("bottom_nav") as Control).get_global_rect()
	menu_scroll.scroll_vertical = 0
	await process_frame
	var scroll_bar := menu_scroll.get_v_scroll_bar()
	if scroll_bar.max_value > scroll_bar.page + 1.0:
		var scroll_before := menu_scroll.scroll_vertical
		menu_scroll.scroll_vertical = mini(roundi(scroll_bar.max_value), scroll_before + 120)
		await _settle()
		_check(menu_scroll.scroll_vertical > scroll_before, "gear content has a working vertical scroll range")
	else:
		var scroll_content := menu_scroll.get_child(0) as Control
		_check(scroll_content.size.y <= menu_scroll.size.y + 4.0, "gear inventory fits on the tall viewport without scrolling")
	_check((refs.get("bottom_nav") as Control).get_global_rect() == nav_before, "gear bottom navigation position remains fixed")

func _review_adventure(main_scene: Node, menu: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var dungeons: Array = refs.get("dungeon_buttons", [])
	_check(dungeons.size() == 4, "four review dungeon cards")
	if dungeons.size() >= 4:
		var first_card := (dungeons[0] as Control).get_global_rect()
		var second_card := (dungeons[1] as Control).get_global_rect()
		var third_card := (dungeons[2] as Control).get_global_rect()
		_check(first_card.size.x > 200 and second_card.size.x > 200, "dungeon cards receive usable width")
		_check(second_card.position.y > first_card.position.y and third_card.position.y > second_card.position.y, "dungeons follow the source vertical banner list")
		_check((dungeons[1] as Control).get_global_rect().position.x == first_card.position.x, "adventure banners share one left edge")
	var chapter_panel := refs.get("chapter_panel") as Control
	_check(chapter_panel != null and chapter_panel.get_global_rect().size.x > 300, "main chapter uses a wide illustrated banner")
	_check(chapter_panel != null and not dungeons.is_empty() and chapter_panel.get_global_rect().position.y < (dungeons[0] as Control).get_global_rect().position.y, "main chapter precedes the challenge banners")
	_check(chapter_panel != null and chapter_panel.size.y <= 320.0, "main chapter banner keeps the reference list density")
	if chapter_panel != null and not dungeons.is_empty():
		_check((dungeons[0] as Control).get_index() == chapter_panel.get_index() + 1, "adventure banners start immediately after the chapter banner")
	if not dungeons.is_empty():
		for dungeon_card in dungeons:
			_check((dungeon_card as Control).size.y <= 235.0, "dungeon banner follows the compact reference row height")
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
		var background: WeakRef = weakref(menu.artwork["res://assets/home/verdant_portal_background.png"])
		await _click_control(start)
		_check(background.get_ref() == null, "chapter entry releases lobby textures")
		_check(str(main_scene.get("current_view")) == "battle", "chapter start routes to existing combat")
		_check(quit_on_go_back, "launching battle restores the original back policy")
		main_scene.call("_return_home")
		await _settle()

func _review_growth(menu: Control, refs: Dictionary, viewport_size: Vector2i) -> void:
	var cards: Array = refs.get("growth_cards", [])
	_check(cards.size() == 3, "three growth stat cards")
	var stage := refs.get("growth_stage") as Control
	var hero := refs.get("growth_hero") as Control
	_check(stage != null and stage.is_visible_in_tree(), "growth character showcase is visible")
	_check(hero != null and hero.size.x > 0 and hero.size.y > 0, "growth character receives visible layout space")
	if cards.size() == 3:
		var first := (cards[0] as Control).get_global_rect()
		var second := (cards[1] as Control).get_global_rect()
		var third := (cards[2] as Control).get_global_rect()
		_check(second.position.x > first.position.x and third.position.x > second.position.x, "growth cards follow the reference HP, ATK, DEF row")
		_check(is_equal_approx(first.position.y, second.position.y) and is_equal_approx(second.position.y, third.position.y), "all three growth cards share one row")
	var costs: Array = refs.growth_costs
	_check(costs.size() == 3, "all stats have a price inside the card")
	for i in cards.size():
		_check(costs[i].get_parent() == cards[i] and not costs[i].text.is_empty(), "each price belongs to its own touch target")
		_check(not cards[i].disabled, "tap opens a stat review without spending")
	for growth_card in cards:
		_assert_tree_inside(growth_card as Control, growth_card as Control, "growth card contents")
	if refs.has("growth_milestone_labels"):
		var milestone_labels := refs.get("growth_milestone_labels") as Control
		var milestone_panel := refs.get("growth_milestones_panel") as Control
		_check(milestone_labels.get_global_rect().end.y <= milestone_panel.get_global_rect().end.y - 4, "growth reward labels fit inside their panel")
		var progress_fill := refs.get("growth_progress_fill") as Control
		_check(progress_fill != null and progress_fill.size.x > 0, "growth reward track renders fixture progress")
	if not cards.is_empty():
		(refs.get("scroll") as ScrollContainer).ensure_control_visible(cards[0] as Control)
		await _settle()
		await _click_control(cards[0] as Button)
		_check(refs.has("popup_body"), "growth detail opens")
		_check_popup_geometry(menu, "growth detail")
		await _capture("growth-detail", viewport_size)
		var upgrade: Button = refs.get("growth_upgrade_button")
		_check(upgrade != null and upgrade.disabled, "visual fixture does not apply an upgrade")
		await _close_menu_popup(menu, refs)

# Use an unmounted profile to exercise a long bag and upgrade limits.
# No synthetic piece is ever placed in the player's armory.
func _review_inventory_limits(viewport_size: Vector2i) -> void:
	var main := await _new_main_scene(viewport_size)
	var data := preload("res://scripts/profile_store.gd").new()
	var rack = data.armory
	var occupied := {"marlin":"weapon", "china":"armor", "burr":"ring_1",
		"eye":"ring_2", "pouch":"charm_1", "silver":"charm_2"}
	for id in rack.ITEMS:
		var uid: int = rack._give(id, rack.serial % rack.STEPS.size())
		if occupied.has(id):
			rack.worn[occupied[id]] = uid
			rack.levels[occupied[id]] = rack.LIMIT if id == "marlin" else 7
	rack.boxes = [107, 1]
	rack._sync()
	main.ui.armory = rack
	main.ui.show_section("gear", data, main.chapter)
	await _settle()
	var gear: Control = main.ui.screen_root.get_child(0)
	var refs: Dictionary = gear.refs
	_assert_text_geometry(gear, viewport_size, "full inventory")
	_check(refs.inventory_item_buttons.size() == rack.pieces.size(), "all unique gear instances")
	var slots: Rect2 = refs.gear_slot_row.get_global_rect()
	var rail: Rect2 = refs.gear_order.get_global_rect()
	var nav: Rect2 = refs.bottom_nav.get_global_rect()
	var scroll: ScrollContainer = refs.scroll
	_check(rail.end.y <= scroll.get_global_rect().position.y + 1, "inventory starts below commands")
	_check(scroll.get_global_rect().end.y <= nav.position.y + 1, "bag ends above navigation")
	await _capture("bag-full", viewport_size)
	var wheel := InputEventMouseButton.new()
	wheel.position = scroll.get_global_rect().get_center()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	root.push_input(wheel, true)
	await process_frame
	wheel.pressed = false
	root.push_input(wheel, true)
	await _settle()
	_check(scroll.scroll_vertical > 0 and not is_instance_valid(gear.popup), "scroll over a gear icon without activating it")
	scroll.scroll_vertical = ceili(scroll.get_v_scroll_bar().max_value)
	await _settle()
	_check(scroll.scroll_vertical > 0, "long bag scrolls")
	_check(rail == refs.gear_order.get_global_rect() and slots == refs.gear_slot_row.get_global_rect() and nav == refs.bottom_nav.get_global_rect(), "only items move")
	_check(_within_rect(refs.inventory_item_buttons.back().get_global_rect(), scroll.get_global_rect()), "last gear is reachable")
	_check(_within_rect(refs.scroll_grip.get_global_rect(), scroll.get_global_rect()), "grip tracks inventory")
	await _click_control(refs.inventory_item_buttons.back())
	_check(is_instance_valid(gear.popup), "last gear reachable by input")
	_check_popup_geometry(gear, "last gear")
	await _click_control(refs.popup_close)
	await _click_control(refs.upgrade_picker)
	_check(refs.picker_rows.size() == 6, "all equipped slots visible")
	_check_popup_geometry(gear, "six slots")
	_check(_within_rect(refs.picker_rows.back().get_global_rect(), refs.popup_scroll.get_global_rect()), "last upgrade visible without scrolling")
	await _capture("gear-six", viewport_size)
	await _click_control(refs.popup_close)
	data.gold = 0
	rack.trained.max_hp = rack.LIMIT
	main.ui.show_section("growth", data, main.chapter)
	await _settle()
	var growth: Control = main.ui.screen_root.get_child(0)
	_assert_text_geometry(growth, viewport_size, "capped growth")
	_check(growth.refs.growth_costs[0].text == "최고 레벨", "cap hides unpayable cost")
	await _capture("growth-cap", viewport_size)
	await _click_control(growth.refs.growth_cards[0])
	_check(_find_button(growth, "영구 강화") == null, "no confirmation above cap")
	await _click_control(growth.refs.popup_close)
	await _click_control(growth.refs.growth_cards[1])
	_check(growth.refs.growth_upgrade_button.disabled and growth.refs.growth_upgrade_button.accessibility_name == "골드 부족", "insufficient gold")
	_check_popup_geometry(growth, "insufficient gold")
	await _click_control(growth.refs.popup_close)
	await _click_control(growth.refs.growth_rewards)
	_check_popup_geometry(growth, "earned rewards")
	await _capture("growth-earned", viewport_size)
	root.remove_child(main)
	main.free()
	data.free()
	await _settle()

func _review_reward_states() -> void:
	# This stand-alone profile never enters the tree or invokes a save method.
	var data := preload("res://scripts/profile_store.gd").new()
	var viewport_size := Vector2i(393, 873)
	var main := await _new_main_scene(viewport_size)
	var ui: Control = main.ui
	data.highest_stage_reached = 3
	data.reward_eligible_through = 3
	data.claimed_stage_rewards.append_array([1, 2])
	data.chapter_cleared = true
	data.chapter_reward_pending = true
	data.offer_purchased = true
	data.armory.trained.attack = data.armory.GOALS.back()
	ui.armory = data.armory
	ui.show_section("shop", data, main.chapter)
	await _settle()
	_assert_text_geometry(ui.screen_root.get_child(0), viewport_size, "completed growth link")
	await _capture("shop-max-growth", viewport_size)
	ui.show_section("adventure", data, main.chapter)
	await _settle()
	_assert_text_geometry(ui.screen_root.get_child(0), viewport_size, "cleared campaign")
	await _capture("journey-complete", viewport_size)
	ui.show_rewards(data, main.chapter)
	await _settle()
	_check(_find_button(ui.modal_root, "첫 완주 보상 받기") != null, "pending first clear action")
	await _capture("journey-pending", viewport_size)
	await _cancel()
	for caption in ["1-24 보상", "첫 완주 보상", "여정 보상 완료"]:
		ui.show_home(data, main.chapter)
		await _settle()
		var home: Control = ui.screen_root.get_child(0)
		var strip: Button = home.refs.stage_loot
		_assert_text_geometry(home, viewport_size, "reward state")
		_check(strip.disabled == (caption == "여정 보상 완료"), "only pending reward is actionable")
		var labels: Array[Label] = []
		_collect_labels(strip, labels)
		_check(labels.any(func(label: Label) -> bool: return label.text == caption), "reward strip shows " + caption)
		if not data.has_claimed_stage_reward(3):
			data.claimed_stage_rewards.append(3)
		else:
			data.chapter_reward_pending = false
			data.chapter_reward_claimed = true
	ui.show_offer(data)
	await _settle()
	var done := _find_button(ui.modal_root, "수령 완료")
	_check(done != null and done.disabled, "claimed offer cannot be purchased again")
	await _capture("shop-receipt", viewport_size)
	await _cancel()
	data.offer_purchased = false
	data.gems = 0
	ui.show_offer(data)
	await _settle()
	var blocked := _find_button(ui.modal_root, "수정 부족")
	_check(blocked != null and blocked.disabled, "cannot exchange with insufficient gems")
	_assert_text_geometry(ui.modal_root, viewport_size, "insufficient gems")
	await _capture("shop-short", viewport_size)
	await _cancel()
	root.remove_child(main)
	main.free()
	data.free()
	await _settle()

func _review_short_layout() -> void:
	# A 9:16 Android surface with a cutout and gesture area can have just
	# 1180 usable design units. Recreate that aspect on desktop as well.
	var viewport_size := Vector2i(450, 735)
	var main := await _new_main_scene(viewport_size)
	var ui: Control = main.ui
	for section in ["home", "shop", "gear", "adventure", "growth"]:
		for preview in [false, true]:
			if section == "home" and preview:
				continue
			ui.show_section(section, profile, main.chapter, fixture if preview else {})
			await _settle()
			var view: Control = ui.screen_root.get_child(0)
			var refs: Dictionary = view.refs
			var name := ("compact-demo-" if preview else "compact-live-") + str(section)
			_assert_text_geometry(view, viewport_size, name)
			var nav_y: float = refs.bottom_nav.get_global_rect().position.y
			if section == "shop":
				var last: Control = refs.product_buttons.back() if preview else refs.box_cards.back()
				refs.scroll.scroll_vertical = ceili(refs.scroll.get_v_scroll_bar().max_value)
				await _settle()
				_check(last.get_global_rect().end.y <= refs.shop_subnav.get_global_rect().position.y + 1, name + " last product clears the fixed rail")
			elif section == "gear" and not preview:
				var gear_scroll: ScrollContainer = refs.scroll
				_check(gear_scroll.clip_contents and gear_scroll.get_global_rect().end.y <= nav_y + 1, "inventory clips above navigation")
				gear_scroll.scroll_vertical = ceili(gear_scroll.get_v_scroll_bar().max_value)
				await _settle()
				_check(refs.inventory_item_buttons.back().get_global_rect().end.y <= nav_y + 1, "last item scrolls fully above navigation")
			elif section != "home":
				_check(view.canvas.get_global_rect().end.y <= nav_y + 1, name + " content clears navigation")
			else:
				_check(refs.rewards_panel.get_global_rect().end.y <= refs.chapter_selector.get_global_rect().position.y, name + " heading clears rewards")
			await _capture(name, viewport_size)
	root.remove_child(main)
	main.free()
	await _settle()

func _review_amounts_and_input() -> void:
	var viewport_size := Vector2i(320, 700)
	var main := await _new_main_scene(viewport_size)
	var ui: Control = main.ui
	# Unmounted stress data, never saved. Direct dialog signals below have
	# no transaction listeners, even if input protection regresses.
	var data := preload("res://scripts/profile_store.gd").new()
	data.gems = 999999
	data.gold = 999999999
	data.parts = 1234567890
	data.base_attack = 999999999
	data.base_defense = 123456789
	data.base_hp = 99999999
	data.reward_eligible_through = 3
	for section in ["home", "shop", "gear", "adventure", "growth"]:
		ui.show_section(section, data, main.chapter)
		await _settle()
		var page: Control = ui.screen_root.get_child(0)
		_assert_text_geometry(page, viewport_size, section + " large values")
		_check(page._short(data.gems) == "999K" and page._short(data.gold) == "999M", "no rounding into the next magnitude")
		_check(page._short(10000) == "10K" and page._short(data.parts) == "1.23B", "compact amount boundaries")
		_check(page.refs.wallet_row.get_child(1).accessibility_name == "금화 999,999,999", "wallet retains the exact amount")
		_check_touch_targets(page, float(viewport_size.x) / root.get_visible_rect().size.x)
		if section in ["gear", "growth"]:
			await _capture("stress-" + section, viewport_size)
		if section == "growth":
			await _click_control(page.refs.growth_cards[1])
			_assert_text_geometry(page, viewport_size, "large stat detail")
			await _capture("stress-detail", viewport_size)
			await _click_control(page.refs.popup_close)
	for offer in [true, false]:
		var sheet := preload("res://scripts/ui/lobby_dialog.gd").new()
		ui.modal_root.add_child(sheet)
		sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var calls := []
		sheet.buy.connect(func() -> void: calls.append("offer"))
		sheet.claim_stage.connect(func(stage: int) -> void: calls.append(stage))
		sheet.present(data, main.chapter, offer)
		await RenderingServer.frame_post_draw
		var action := _find_button(sheet, "보급품 받기" if offer else "받기")
		_check(action != null and action.get_parent().modulate.a < 1.0, "action is still entering")
		if action:
			await _tap(action)
			_check(calls.is_empty(), "invisible action rejects early tap")
			await _settle()
			await _tap(action)
			_check(calls.size() == 1, "visible action accepts exactly one tap")
		sheet._close_popup()
	root.remove_child(main)
	main.free()
	data.free()
	await _settle()

func _check_touch_targets(parent: Control, scale: float) -> void:
	for child in parent.get_children():
		if child is Control and child.is_visible_in_tree():
			if child is Button and not child.disabled:
				var pixels: Vector2 = child.get_global_rect().size * scale
				_check(minf(pixels.x, pixels.y) >= 39.9, "320px touch target " + child.accessibility_name + " " + str(pixels))
			_check_touch_targets(child, scale)

# Inspect the same frame as the navigation call. Waiting for animations
# here would miss temporarily blank art on a tab's first visit.
func _check_images(view: Control, context: String) -> void:
	for type in ["TextureRect", "NinePatchRect"]:
		for target in view.find_children("*", type, true, false):
			_check(target.texture is Texture2D, "%s missing art on %s" % [context, target.get_path()])

func _review_transitions() -> void:
	var original_back := quit_on_go_back
	var main_scene := await _new_main_scene(Vector2i(450, 800))
	var ui: Control = main_scene.ui
	var screen: Control = ui.screen_root
	var home: Control = screen.get_child(0)
	var terrace := "res://assets/ui/backgrounds/sunset_terrace.png"
	var backdrop: WeakRef = weakref(home.artwork[terrace])
	_check(not home.artwork.has("res://assets/ui/backgrounds/armory.png"), "home skips unvisited gear textures")
	_check(not quit_on_go_back, "the lobby owns Back only while mounted")
	await _tap(home.refs.chapter_selector)
	await _settle()
	_check(main_scene.current_view == "adventure", "chapter label opens adventure")
	await _tap(screen.get_child(0).refs.nav_buttons[0])
	await _settle()
	var shop: Control = screen.get_child(0)
	_check(backdrop.get_ref() != null and shop.artwork.get(terrace) == backdrop.get_ref(), "tabs share the mounted lobby artwork")
	for key in ["gems", "packages", "recommended"]:
		await _tap(shop.refs.shop_categories[key])
	await _tap(shop.refs.nav_buttons[0])
	await _settle()
	_check(screen.get_child(0) == shop and shop.shop_category == "recommended", "rapid category changes preserve last selection on reselect")
	await _tap(shop.refs.live_offer_button)
	await _settle()
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _settle()
	_check(ui.modal_root.get_child_count() == 0 and main_scene.current_view == "shop", "one system Back closes only the shared offer")
	await _cancel()
	_check(main_scene.current_view == "home", "cancel returns to home")
	await _tap(screen.get_child(0).refs.menu_button)
	await _settle()
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _settle()
	_check(not is_instance_valid(screen.get_child(0).popup), "system Back closes the home menu")
	for target in ["home", "adventure"]:
		main_scene.call("_navigate", target)
		await _settle()
		var view: Control = screen.get_child(0)
		var line: Label = view.refs.status_message
		var original := line.text
		ui.toast("완주 보상을 수령했습니다.")
		await _settle()
		_check(line.text == "완주 보상을 수령했습니다.", "completion uses the status line on " + target)
		_assert_text_geometry(view, root.size, "completion " + target)
		await create_timer(1.6).timeout
		_check(line.text == original, "normal status returns on " + target)
	main_scene.call("_navigate", "shop")
	ui.call("show_section", "shop", profile, main_scene.chapter, fixture)
	await _settle()
	shop = screen.get_child(0)
	_check(shop.refs.scroll_grip.visible, "short catalog shows the scroll affordance")
	# Navigate before the next frame can settle a wheel or resize event.
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = shop.refs.product_buttons[0].get_global_rect().get_center()
	root.push_input(wheel, true)
	_check(shop.scroll.scroll_vertical > 0, "wheel scrolled the short catalog")
	root.size = Vector2i(440, 800)
	await process_frame
	await _tap(shop.refs.nav_buttons[1])
	await _settle()
	_check(main_scene.current_view == "gear" and not is_instance_valid(shop), "no stale scroll after resize and tab change")
	root.size = Vector2i(450, 800)
	main_scene.call("_navigate", "shop")
	ui.call("show_section", "shop", profile, main_scene.chapter, fixture)
	await _settle()
	shop = screen.get_child(0)
	shop.refs.scroll.ensure_control_visible(shop.refs.chest_result_button)
	await _settle()
	var old_bar: VScrollBar = shop.refs.scroll.get_v_scroll_bar()
	var fraction := old_bar.value / maxf(1, old_bar.max_value - old_bar.page)
	_check(fraction > 0.5, "chest result scrolls towards the end")
	await _tap(shop.refs.chest_result_button)
	await _settle()
	root.size = Vector2i(420, 800)
	await _settle()
	_check(is_instance_valid(shop.popup), "detail survives resize")
	await _cancel()
	var bar: VScrollBar = shop.refs.scroll.get_v_scroll_bar()
	_check(bar.value > 0 and absf(bar.value - fraction * (bar.max_value - bar.page)) <= 1, "resize restores list position behind modal")
	_check(not is_instance_valid(shop.popup) and main_scene.current_view == "shop", "cancel closes local modal only")
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _settle()
	_check(main_scene.current_view == "home", "system Back from tab returns to home")
	root.remove_child(main_scene)
	main_scene.free()
	_check(original_back == quit_on_go_back, "lobby restores previous Back policy")
	await _settle()

func _cancel() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)
	await _settle()

func _new_main_scene(viewport_size: Vector2i) -> Node:
	var scene: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	_check_images(scene.ui.screen_root.get_child(0), "home")
	root.size = viewport_size
	await _settle()
	return scene

func _settle() -> void:
	await create_timer(0.28).timeout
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
	await _tap(control)
	await _settle()

func _tap(control: Control) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = control.get_global_rect().get_center()
	event.pressed = true
	root.push_input(event, true)
	await process_frame
	event.pressed = false
	root.push_input(event, true)
	await process_frame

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
	_assert_text_geometry(refs.popup_panel, root.size, name)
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
		"offer_purchased": profile.get("offer_purchased"), "chapter_cleared": profile.chapter_cleared,
		"eligible": profile.reward_eligible_through, "pending": profile.chapter_reward_pending,
		"claimed": profile.chapter_reward_claimed, "boxes": profile.armory.boxes.duplicate(),
		"revision": profile.armory.revision
	}

func _find_button(node: Node, target: String) -> Button:
	if node is Button and ((node as Button).text == target or (node as Button).accessibility_name == target):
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
	var pixel_scale := float(viewport_size.x) / root.get_visible_rect().size.x
	for label in labels:
		if not label.is_visible_in_tree() or label.text.strip_edges().is_empty():
			continue
		var font_size := label.get_theme_font_size("font_size")
		var physical_font_size := float(font_size) * pixel_scale * label.get_global_transform().get_scale().x
		_check(physical_font_size >= 12.0, section + " readable rendered text size")
		var allocated: Vector2 = label.get_meta("allocated", label.size)
		_check(label.size.x <= allocated.x + 2, section + " text width " + label.text)
		var required_height := label.get_theme_font("font").get_height(font_size) * label.get_line_count()
		_check(label.size.y + 2.0 >= required_height, section + " label line fits its control")
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var required_width := label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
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
	if parent.has_meta("rank_icon"):
		var icon: Control = parent.get_meta("rank_icon")
		_check(parent.get_global_rect().get_center().distance_to(icon.get_global_rect().get_center()) <= 1.0, section + " centered rarity icon")
	var hits: Array[Control] = []
	var symbols: Array[Control] = []
	for element in parent.get_children():
		if element is Button and element.is_visible_in_tree() and not element.disabled:
			hits.append(element)
		if element is TextureRect and element.has_meta("pictogram"):
			symbols.append(element)
	for i in hits.size():
		for j in range(i + 1, hits.size()):
			# Siblings share a parent. Transforming touching edges separately can
			# manufacture a fractional overlap when the safe canvas is scaled.
			_check(not hits[i].get_rect().intersects(hits[j].get_rect()), section + " adjacent button targets " + hits[i].accessibility_name + "/" + hits[j].accessibility_name)
	var siblings: Array[Label] = []
	for child in parent.get_children():
		if child is Label and (child as Label).is_visible_in_tree():
			siblings.append(child as Label)
	for label in siblings:
		var ink := label.get_rect()
		var font := label.get_theme_font("font")
		var extents := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size"))
		var delta := ink.size - extents
		if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			ink.position.x += delta.x * 0.5
		elif label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			ink.position.x += delta.x
		ink.position.y += delta.y * 0.5
		ink.size = extents
		for obstacle in symbols + hits:
			_check(not ink.intersects(obstacle.get_rect()), section + " text clears icon or target " + label.text + " / " + obstacle.name)
	for left_index in range(siblings.size()):
		for right_index in range(left_index + 1, siblings.size()):
			var left_rect := siblings[left_index].get_rect()
			var right_rect := siblings[right_index].get_rect()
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
