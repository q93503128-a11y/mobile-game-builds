extends "res://scripts/ui/lobby_kit.gd"

func setup(player: Node, stages: Array) -> void:
	_begin("home", player, stages)

func _build_content() -> void:
	var h := content.size.y
	_art(content, "veiling", 0, 0, 720, h)
	refs.menu_button = _hit(content, 8, 46, 98, 100, _open_menu, "전체 메뉴")
	_icon(refs.menu_button, ART + "content_menu.png", 7, 8, 84, 84)
	_journey()
	var extra := h - 994
	var selector := _area(content, 108, 179 + extra * 0.09, 504, 160)
	refs.chapter_selector = selector
	_text(selector, "제1장", 109, -1, 286, 43, 31, GOLD)
	_text(selector, "초록의 회랑", 75, 43, 354, 73, 54, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 10)
	for side in 2:
		var arrow := _hit(selector, 414 if side else 0, 30, 90, 100, nav_requested.emit.bind("adventure"), "챕터 정보")
		_art(arrow, "arrow", 18, 14, 54, 72).flip_h = side == 1
		refs["chapter_next" if side else "chapter_previous"] = arrow
	var stage := _next_stage()
	var title := str(chapter[stage - 1].title) if not chapter.is_empty() else ""
	var progress := "1-%d   %s" % [stage, title]
	_plate(selector, "pill", 81, 118, 342, 48, 23)
	_text(selector, progress, 85, 119, 334, 44, 29, GOLD)
	var base := h - 403 - extra * 0.28
	var side := clampf(360 + extra * 0.38, 294, 466)
	_art(content, "halo", 126, base - 304, 468, 394).modulate.a = 0.65
	refs.hero = _float_orb(content, 366, base, side)
	_glint(content, 170, base - 91, 0.24)
	_glint(content, 515, base - side * 0.57, 0.95)
	_flanks(extra)
	var dock := _area(content, 191, h - 361 - extra * 0.13, 338, 118)
	_plate(dock, "pill", 0, 23, 338, 86, 28).modulate.a = 0.8
	refs.support_buttons = [
		_shortcut(dock, 16, 0, "gift_parcel", "진척 보상", reward_requested.emit),
		_shortcut(dock, 184, 0, "shortcut_adventure", "모험", nav_requested.emit.bind("adventure"))
	]
	var launch := _hit(content, 164, h - 236, 392, 142, start_requested.emit, "전투 시작")
	refs.start = launch
	_art(launch, "key_launch", 0, 0, 392, 142)
	_icon(launch, "weapon_swords", 32, 16, 92, 92)
	_text(launch, "전투 시작", 121, 14, 250, 91, 50, Color("#411e15"), HORIZONTAL_ALIGNMENT_CENTER, 0)
	refs.left_major_button = _major(12, h - 238, "성장", "growth", "shortcut_growth")
	refs.right_major_button = _major(567, h - 238, "모험", "adventure", "shortcut_adventure")
	refs.status_strip = _area(content, 16, h - 80, 688, 64)
	_plate(refs.status_strip, "panel", 0, 0, 688, 64, 30)
	_icon(refs.status_strip, "shortcut_rewards", 14, 6, 52, 52)
	_text(refs.status_strip, "여정 안내", 73, 6, 125, 50, 28, GOLD)
	var guide := "다음 교전   " + progress
	for i in chapter.size():
		if profile.can_claim_stage_reward(i + 1):
			guide = "수령할 여정 보상이 있습니다"
			break
	_text(refs.status_strip, guide, 218, 6, 455, 50, 28, WHITE, HORIZONTAL_ALIGNMENT_LEFT)

func _journey() -> void:
	var panel := _area(content, 112, 4, 496, 177)
	refs.rewards_panel = panel
	_art(panel, "journey", 0, 0, 496, 177)
	var hit := _hit(panel, 0, 0, 496, 55, reward_requested.emit, "여정 보상")
	var total := chapter.size()
	var done := clampi(profile.highest_stage_reached, 0, total)
	refs.rewards_title = _text(hit, "여정 보상", 101, 9, 192, 43, 31, GOLD)
	refs.progress_label = _text(hit, "%d / %d" % [done, total], 298, 11, 102, 41, 29)
	_track(panel, 55, 78, 386, float(done) / maxi(1, total))
	refs.reward_icons = []
	refs.reward_buttons = []
	refs.reward_labels = []
	for i in total:
		var center := 95 + i * (306.0 / maxi(1, total - 1))
		var b := _hit(panel, center - 62, 55, 124, 102, reward_requested.emit, "1-%d 보상" % (i + 1))
		var icon := _icon(b, ["reward_chest_blue", "reward_chest_purple", "reward_chest_gold"][mini(i, 2)], 25, 0, 74, 61)
		var label := _text(b, "1-%d" % (i + 1), 0, 64, 124, 38, 27)
		refs.reward_icons.append(icon)
		refs.reward_buttons.append(b)
		refs.reward_labels.append(label)
		if profile.has_claimed_stage_reward(i + 1):
			_art(b, "tick", 74, 22, 43, 37)
		elif profile.can_claim_stage_reward(i + 1):
			_art(b, "spark", 75, -2, 32, 42)

func _flanks(extra: float) -> void:
	var top := 310 + extra * 0.20
	var gap := 127 + extra * 0.20
	refs.gear_shortcut = _shortcut(content, 575, top + gap, "shortcut_equipment", "장비", nav_requested.emit.bind("gear"))
	refs.adventure_shortcut = _shortcut(content, 575, top, "shortcut_adventure", "모험", nav_requested.emit.bind("adventure"))
	var bought: bool = profile.offer_purchased
	var offer := _shortcut(content, 7, top + gap * 2, "offer_bundle", "수령 완료" if bought else "첫 보급", Callable() if bought else offer_requested.emit)
	refs.offer_card = offer
	refs.offer_icon = offer.get_child(0)
	refs.offer_label = offer.get_child(1)
	if bought:
		offer.modulate.a = 0.68
	refs.left_actions = [
		_shortcut(content, 7, top, "shortcut_growth", "성장", nav_requested.emit.bind("growth")),
		_shortcut(content, 7, top + gap, "shortcut_rewards", "보상", reward_requested.emit), offer
	]
	refs.right_actions = [refs.adventure_shortcut, refs.gear_shortcut,
		_shortcut(content, 575, top + gap * 2, "shortcut_shop", "상점", nav_requested.emit.bind("shop"))]

func _shortcut(parent: Node, x: float, y: float, icon: String, title: String, action: Callable) -> Button:
	var b := _hit(parent, x, y, 138, 121, action, title)
	_icon(b, icon, 26, 0, 86, 80)
	_text(b, title, 0, 81, 138, 40, 27, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 7)
	return b

func _major(x: float, y: float, title: String, route: String, symbol: String) -> Button:
	var b := _hit(content, x, y, 141, 142, nav_requested.emit.bind(route), title)
	_art(b, ART + route + "_shortcut.png", 9, 0, 123, 141)
	_icon(b, symbol, 35, 17, 71, 69)
	_text(b, title, 0, 84, 141, 43, 29)
	return b

func _open_menu() -> void:
	var body := _dialog("전체 메뉴", 532, _open_menu)
	refs.menu_overlay = popup
	refs.menu_close = refs.popup_close
	refs.menu_buttons = []
	for item in TABS:
		var row := _block(body, 96)
		var button := _key(row, item[1], "sun" if item[0] == "home" else "sky", 25, 0, 558, 96, nav_requested.emit.bind(item[0]), 35)
		_icon(button, item[2], 56, 7, 76, 73)
		refs.menu_buttons.append(button)
	_key(refs.popup_footer, "닫기", "slate", 137, 0, 334, 96, _close_popup)
