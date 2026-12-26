extends "res://scripts/ui/menu_screen.gd"

func _populate() -> void:
	var banners: Array = catalog.get("dungeons", [])
	refs.dungeon_buttons = []
	if banners.is_empty():
		_story()
		return
	var compact := scroll.size.y < 1120
	var gap := 9 if compact else 18
	var top := 291.0 if compact else 300.0
	var h := clampf((scroll.size.y - top - 6) / 4.0 - gap, 140, 232)
	var chapter_card := _area(canvas, 19, 18, 682, 264)
	refs.chapter_panel = chapter_card
	_horizon(chapter_card, "story", "res://assets/home/verdant_portal_background.png")
	_icon(chapter_card, HERO, 380, 53, 272, 165)
	_story_header(chapter_card)
	_actions(chapter_card, 162)
	for card in banners:
		var b := _hit(canvas, 19, top, 682, h, _detail.bind(card), card.name)
		refs.dungeon_buttons.append(b)
		_horizon(b, card.id, UI + "dungeons/" + str(card.art))
		_text(b, card.name, 23, 4 if compact else 13, 345, 44 if compact else 68, 34 if compact else 45, GOLD, HORIZONTAL_ALIGNMENT_LEFT, 8)
		_text(b, card.type, 27, 48 if compact else 81, 320, 38 if compact else 45, 27 if compact else 29, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		_plate(b, "pill", 22, h - 54 if compact else h - 69, 334, 48 if compact else 52, 24)
		_icon(b, card.icon, 24, h - 55 if compact else h - 70, 54, 47 if compact else 53)
		_text(b, card.reward, 81, h - 54 if compact else h - 69, 275, 47 if compact else 50, 27, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		_art(b, "lock", 610, 17, 50, 59)
		top += h + gap
	_fit(top + 6)

func _horizon(b: Control, key: String, art: String) -> void:
	_art(b, "horizon_" + key, 8, 8, b.size.x - 16, b.size.y - 16)
	var landscape := _art(b, art, 335, 8, b.size.x - 343, b.size.y - 16)
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var feather := ShaderMaterial.new()
	feather.shader = preload("res://assets/ui/atlas_rpg/horizon.gdshader")
	landscape.material = feather
	_art(b, "edge", 0, 0, b.size.x, b.size.y)

func _story_header(panel: Control) -> void:
	var done := clampi(profile.highest_stage_reached, 0, chapter.size())
	_text(panel, "제1장    초록의 회랑", 24, 12, 356, 57, 36, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	refs.status_message = _text(panel, "관문   %d / %d" % [done, chapter.size()], 27, 73, 351, 45, 29, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	_track(panel, 26, 125, 214 if panel.size.y < 540 else 301, float(done) / maxi(1, chapter.size()))

func _actions(panel: Control, y: float, full := false) -> void:
	refs.chapter_reward = _key(panel, "보상", "sky", 69 if full else 21, y, 194 if full else 142, 92, reward_requested.emit)
	refs.chapter_start = _key(panel, "전투 시작" if full else "시작", "sun", 281 if full else 169, y, 330 if full else 178, 92, start_requested.emit, 33)

func _story() -> void:
	var step := clampf(floorf((scroll.size.y - 420) / maxi(1, chapter.size())), 158, 180)
	var row_height := step - 13
	var h := clampf(scroll.size.y - chapter.size() * step - 54, 371, 705)
	var card := _area(canvas, 18, 17, 684, h)
	refs.chapter_panel = card
	var view := _art(card, "res://assets/home/verdant_portal_background.png", 7, 7, 670, h - 14)
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(card, "veiling", 7, 7, 670, h - 14)
	_plate(card, "edge", 0, 0, 684, h, 29)
	_story_header(card)
	var hero_width := minf(344, h * 0.639)
	_art(card, "ground", (684 - hero_width) * 0.5, h * 0.61 - hero_width * 0.06, hero_width * 0.93, hero_width * 0.24)
	var scene_hero := _icon(card, HERO, (684 - hero_width) / 2.0, h * 0.61 - hero_width * 0.47, hero_width, hero_width * 0.57)
	var lift := scene_hero.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	lift.tween_property(scene_hero, "position:y", scene_hero.position.y - 8, 1.18)
	lift.tween_property(scene_hero, "position:y", scene_hero.position.y, 1.18)
	_actions(card, h - 105, true)
	var top := 35 + h
	for i in chapter.size():
		var stage: Dictionary = chapter[i]
		var row := _hit(canvas, 18, top, 684, row_height, reward_requested.emit, str(stage.title) + " 보상")
		var current: bool = not profile.chapter_cleared and i + 1 == _next_stage()
		var ready: bool = profile.can_claim_stage_reward(i + 1)
		if current or ready:
			_art(row, "horizon_materials" if ready else "horizon_story", 6, 6, 672, row_height - 12)
			_plate(row, "edge", 0, 0, 684, row_height, 29)
			_glint(row, 106, 19, 0.3)
		else:
			_plate(row, "panel", 0, 0, 684, row_height)
		_icon(row, ["reward_chest_blue", "reward_chest_purple", "reward_chest_gold"][mini(2, i)], 20, (row_height - 111) * 0.5, 123, 111)
		_text(row, "1-%d    %s" % [stage.room, stage.title], 158, 12, 351, 54, 35, GOLD if current else WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		var label := "다음 목표" if current else ("보스" if stage.kind == "boss" else "일반")
		if profile.has_claimed_stage_reward(i + 1):
			label = "수령 완료"
		elif ready:
			label = "수령 가능"
		_plate(row, "pill", 502, 19, 164, 58, 26)
		_text(row, label, 509, 21, 150, 51, 27, MINT if current or ready else SOFT)
		_art(row, "arrow", 615, row_height - 76, 33, 45).flip_h = true
		_loot_row(row, stage.reward, 158, row_height - 52)
		top += step
	_fit(top + 7)

func _detail(card: Dictionary) -> void:
	var body := _dialog(card.name, 621, _detail.bind(card))
	var banner := _block(body, 260)
	var art := _art(banner, UI + "dungeons/" + str(card.art), 7, 7, 594, 246)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(banner, "edge", 0, 0, 608, 260)
	_text(_block(body, 56), card.copy, 2, 0, 604, 54, 28)
	var row := _block(body, 118)
	_plate(row, "paper", 0, 0, 608, 118)
	_icon(row, card.icon, 44, 15, 94, 84)
	_text(row, card.reward, 151, 18, 417, 75, 34, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
	var choices := _block(body, 147)
	_text(choices, "난이도 미리보기", 2, 0, 604, 49, 28, SOFT)
	for i in 3:
		_key(choices, ["일반", "정예", "극한"][i], "slate", i * 204, 59, 198, 86)
	_key(refs.popup_footer, "입장 불가", "slate", 2, 4, 283, 94)
	_key(refs.popup_footer, "확인", "sun", 303, 4, 303, 94, _close_popup)
