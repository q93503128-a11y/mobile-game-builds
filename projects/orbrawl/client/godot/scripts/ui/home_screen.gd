extends "res://scripts/ui/lobby_kit.gd"

func setup(player: Node, stages: Array) -> void:
	_begin("home", player, stages)

func _build_content() -> void:
	var h := content.size.y
	_art(content, UI + "backgrounds/sunset_terrace.png", 0, -20, 720, h + 40).stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(content, "veiling", 0, 0, 720, h)
	refs.menu_button = _hit(content, 8, 35, 98, 100, _open_menu, "전체 메뉴")
	_icon(refs.menu_button, ART + "content_menu.png", 7, 8, 84, 84)
	_journey()
	var extra := h - 994
	_offer_shortcut()
	var selector := _hit(content, 108, 186 + maxf(0, extra) * 0.12, 504, 168, _route("adventure"), "챕터 정보")
	refs.chapter_selector = selector
	_art(selector, "chapter_wings", 90, 0, 324, 49)
	_text(selector, "제1장", 144, -1, 216, 45, 30, GOLD)
	_text(selector, "초록의 회랑", 36, 44, 432, 74, 57, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 10)
	var stage := _next_stage()
	var title := str(chapter[stage - 1].title) if not chapter.is_empty() else ""
	var progress := "1-%d   %s" % [chapter[stage - 1].room, title]
	_plate(selector, "pill", 77, 120, 350, 50, 24)
	_text(selector, progress, 83, 121, 303, 45, 29, GOLD)
	_art(selector, "arrow", 381, 126, 29, 36).flip_h = true
	var base := 593 + extra * 0.69
	var side := clampf(370 + extra * (0.75 if extra < 0 else 0.41), 293, 475)
	_art(content, "halo", 126, base - 304, 468, 394).modulate.a = 0.65
	refs.hero = _float_orb(content, 365, base, side)
	_glint(content, 170, base - 91, 0.24)
	_glint(content, 515, base - side * 0.57, 0.95)
	if profile.get("roster"):
		_hit(content,237,base-side*0.54,256,side*0.54,_open_cast,"캐릭터 보기")
		var cast_top := maxf(selector.position.y + selector.size.y + 5,base-182)
		refs.cast_button = _key(content,"캐릭터","sky",14,cast_top,160,92,_open_cast,28)
		if profile.roster.available(): _art(content,"tick",137,cast_top-6,44,44)
	selector.move_to_front()
	var pending_stage := 0
	for i in chapter.size():
		if profile.can_claim_stage_reward(i + 1):
			pending_stage = i + 1
			break
	_stage_loot(stage, pending_stage, h - 332 - extra * 0.12)
	var launch := _hit(content, 164, h - 236, 392, 142, start_requested.emit, "전투 시작")
	refs.start = launch
	_art(launch, "key_launch", 0, 0, 392, 142)
	_icon(launch, "weapon_swords", 32, 16, 92, 92)
	_text(launch, "전투 시작", 121, 14, 250, 91, 50, Color("#411e15"), HORIZONTAL_ALIGNMENT_CENTER, 0)
	refs.left_major_button = _major(12, h - 238, "성장", "growth", "shortcut_growth")
	refs.right_major_button = _major(567, h - 238, "모험", "adventure", "shortcut_adventure")
	refs.status_strip = _area(content, 16, h - 80, 688, 64)
	_art(refs.status_strip, "guide", 0, 0, 688, 64)
	_icon(refs.status_strip, "shortcut_rewards", 14, 6, 52, 52)
	_text(refs.status_strip, "여정 안내", 70, 5, 122, 50, 28, GOLD)
	var guide := "다음 목표   " + progress
	if profile.chapter_cleared:
		guide = "첫 완주 보상을 수령하세요" if profile.chapter_reward_pending else "제1장 완주   ·   다시 도전하기"
	if pending_stage > 0:
		guide = "1-%d 보상을 수령하세요" % chapter[pending_stage - 1].room
	refs.status_message = _text(refs.status_strip, guide, 218, 6, 455, 50, 28, WHITE, HORIZONTAL_ALIGNMENT_LEFT)

func _journey() -> void:
	var panel := _area(content, 112, 4, 496, 177)
	refs.rewards_panel = panel
	_art(panel, "journey", 0, 0, 496, 177)
	var total := chapter.size()
	var done := clampi(profile.highest_stage_reached, 0, total)
	var heading := _area(panel, 0, 0, 496, 55)
	refs.rewards_title = _text(heading, "여정 보상", 101, 12, 192, 43, 31, GOLD)
	refs.progress_label = _text(heading, "%d / %d" % [done, total], 298, 13, 102, 41, 29)
	_track(panel, 55, 78, 386, float(done) / maxi(1, total))
	refs.reward_icons = []
	refs.reward_buttons = []
	refs.reward_labels = []
	for i in total:
		var center := 95 + i * (306.0 / maxi(1, total - 1))
		# Title and chest open the same sheet. Divide the full ribbon into
		# adjacent targets, including the former gaps between chests.
		var left := roundf(panel.size.x * i / total)
		var right := roundf(panel.size.x * (i + 1) / total)
		var b := _hit(panel, left, 0, right - left, 168, reward_requested.emit, "여정 보상 1-%d" % chapter[i].room)
		var chest := _area(b, center - left - 62, 55, 124, 102)
		var icon := _icon(chest, ["reward_chest_blue", "reward_chest_purple", "reward_chest_gold"][mini(i, 2)], 25, 0, 74, 61)
		var label := _text(chest, "1-%d" % chapter[i].room, 0, 61, 124, 38, 27)
		refs.reward_icons.append(icon)
		refs.reward_buttons.append(b)
		refs.reward_labels.append(label)
		if profile.has_claimed_stage_reward(i + 1):
			_art(chest, "tick", 74, 22, 43, 37)
		elif profile.can_claim_stage_reward(i + 1):
			_art(chest, "spark", 75, -2, 32, 42)

func _offer_shortcut() -> void:
	var bought: bool = profile.offer_purchased
	var title := "완료" if bought else "첫 보급"
	var offer := _hit(content, 609, 26, 111, 129, offer_requested.emit, "기사단 첫 보급 정보")
	refs.offer_card = offer
	refs.offer_icon = _icon(offer, "offer_bundle", 12, 0, 87, 84)
	refs.offer_label = _text(offer, title, 0, 85, 111, 44, 27, SOFT if bought else GOLD)
	if bought:
		refs.offer_icon.modulate.a = 0.68
		_art(offer, "tick", 63, 44, 43, 37)

func _stage_loot(stage: int, pending: int, top: float) -> void:
	if chapter.is_empty():
		return
	# Pending rewards take precedence over the next goal or a replay.
	var first_clear: bool = profile.chapter_reward_pending and pending == 0
	var target := pending if pending > 0 else stage
	var claimed: bool = not first_clear and profile.has_claimed_stage_reward(target)
	var rewards: Dictionary = chapter[target - 1].reward
	var caption := "1-%d 보상" % chapter[target-1].room
	if first_clear:
		caption = "첫 완주 보상"
		rewards = {"gold": ProfileStore.CHAPTER_REWARD_GOLD, "gems": ProfileStore.CHAPTER_REWARD_GEMS}
	var ready := first_clear or pending > 0
	var visible_keys := CURRENCIES.keys().filter(func(key): return rewards.get(key, 0) > 0)
	var prefix := 216 if first_clear else 190
	var width := 325 if claimed else prefix + visible_keys.size() * 133
	var strip := _hit(content, (720 - width) * 0.5, minf(top - 8, content.size.y - 332), width, 92, reward_requested.emit if ready else Callable(), caption)
	refs.stage_loot = strip
	_plate(strip, "pill", 0, 8, width, 76, 28).modulate.a = 0.9
	if claimed:
		_art(strip, "tick", 19, 20, 54, 48)
		_text(strip, "여정 보상 완료", 79, 16, 223, 56, 30, MINT)
		return
	_text(strip, caption, 13, 17, prefix - 39, 54, 29, MINT if ready else GOLD)
	var x := prefix - 12
	for key in visible_keys:
		_icon(strip, CURRENCIES[key], x, 18, 54, 54)
		_text(strip, _short(rewards[key]), x + 59, 16, 72, 55, 32, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		x += 133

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
		var button := _key(row, item[1], "sun" if item[0] == "home" else "sky", 25, 0, 558, 96, _close_popup if item[0] == "home" else _route(item[0]), 35)
		_icon(button, item[2], 56, 7, 76, 73)
		refs.menu_buttons.append(button)
	_key(refs.popup_footer, "캐릭터", "sun", 137, 0, 334, 96, _open_cast)
