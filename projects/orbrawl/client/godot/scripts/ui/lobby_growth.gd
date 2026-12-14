extends "res://scripts/ui/menu_screen.gd"

func _populate() -> void:
	var preview := catalog.has("stats")
	var stage_h := clampf(scroll.size.y - 728, 265, 636)
	var stage := _area(canvas, 0, 0, 720, stage_h)
	refs.growth_stage = stage
	var background := _art(stage, UI + "backgrounds/growth_showcase_stage.png", 0, 0, 720, stage_h)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(stage, "halo", 121, 0, 478, stage_h - 50)
	var orb_width := minf(423, stage_h * 0.77)
	refs.growth_hero = _float_orb(stage, 360, stage_h * (0.53 if stage_h < 320 else 0.64), orb_width)
	_power(stage, 178, stage_h - 91)
	if preview:
		_rewards(stage_h)
	else:
		_overview(stage_h)
	refs.growth_cards = []
	refs.growth_card_upgrade_buttons = []
	for i in 3:
		var def: Array = STATS[i]
		var data: Dictionary = catalog.stats[def[3]] if preview else {}
		_stat_card(def, data, 17 + i * 232, stage_h + 229)
	_fit(stage_h + 710)

func _overview(y: float) -> void:
	var area := _area(canvas, 15, y + 6, 690, 210)
	_plate(area, "panel", 0, 0, 690, 210)
	_icon(area, "res://assets/home/icons/growth_token.png", 30, 31, 144, 145)
	_text(area, "기사의 능력치", 187, 29, 476, 62, 38, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text(area, "능력치를 눌러 상세 정보를\n확인하세요.", 187, 92, 476, 96, 28, WHITE, HORIZONTAL_ALIGNMENT_LEFT)

func _rewards(y: float) -> void:
	var box := _area(canvas, 12, y + 5, 696, 212)
	refs.growth_milestones_panel = box
	_plate(box, "panel", 0, 0, 696, 212)
	var count := 0
	for milestone in catalog.milestones:
		if catalog.progress >= milestone.progress:
			count += 1
	_text(box, "누적 성장 보상", 27, 9, 392, 56, 34, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text(box, "%d / %d" % [count, catalog.milestones.size()], 456, 12, 206, 50, 30, WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	refs.growth_progress_fill = _track(box, 32, 104, 610, catalog.progress)
	var labels := _area(box, 0, 151, 696, 43)
	refs.growth_milestone_labels = labels
	for milestone in catalog.milestones:
		var x := 38 + float(milestone.progress) * 581
		if milestone == catalog.milestones[mini(count, catalog.milestones.size() - 1)]:
			_art(box, "halo", x - 60, 54, 120, 102)
		_icon(box, milestone.icon, x - 50, 62, 100, 87)
		if catalog.progress >= milestone.progress:
			_art(box, "tick", x + 14, 109, 47, 40)
		_text(labels, milestone.label, x - 65, 0, 130, 43, 27)

func _stat_card(def: Array, data: Dictionary, x: float, y: float) -> void:
	var b := _hit(canvas, x, y, 220, 460, _stat_detail.bind(def, data), def[1])
	refs.growth_cards.append(b)
	_art(b, "stat_" + str(def[0]), 0, 0, 220, 460)
	_text(b, def[1], 4, 8, 212, 63, 36)
	_icon(b, def[2], 45, 91, 130, 116)
	_text(b, _short(roundi(profile.get(def[0]))), 11, 208, 198, 72, 47, INK, HORIZONTAL_ALIGNMENT_CENTER, 0)
	if data.is_empty():
		_text(b, "현재 수치", 6, 293, 208, 56, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER, 0)
		_plate(b, "key_sky", 17, 354, 186, 81, 26)
		_text(b, "상세", 17, 360, 186, 58, 30)
		return
	_text(b, "Lv.%d   +%d" % [data.level, data.increase], 7, 285, 206, 44, 28, Color("#066156"), HORIZONTAL_ALIGNMENT_CENTER, 0)
	_icon(b, "currency_coin", 35, 332, 41, 41)
	_text(b, _num(data.cost), 79, 329, 115, 44, 28, BROWN if profile.gold >= data.cost else Color("#b2161c"), HORIZONTAL_ALIGNMENT_LEFT, 0)
	var upgrade := _key(b, "강화" if profile.gold >= data.cost else "골드 부족", "slate", 16, 374, 188, 68, Callable(), 27)
	upgrade.mouse_filter = MOUSE_FILTER_IGNORE
	refs.growth_card_upgrade_buttons.append(upgrade)

func _stat_detail(def: Array, data: Dictionary) -> void:
	var body := _dialog(def[1], 597 if not data.is_empty() else 405, _stat_detail.bind(def, data))
	var top := _block(body, 375)
	_showcase(top, def[2], "현재 %s   %s" % [def[1], _num(roundi(profile.get(def[0])))], str({"attack": "ATK", "defense": "DEF", "max_hp": "HP"}[def[0]]) if data.is_empty() else "강화 단계   Lv.%d" % data.level)
	if data.is_empty():
		_close_action()
		return
	var row := _block(body, 189)
	_plate(row, "paper", 0, 0, 608, 189)
	_paper_line(row, "강화 후", "%d   (+%d)" % [data.next, data.increase], 23)
	_paper_line(row, "필요 골드", _num(data.cost), 98)
	refs.growth_upgrade_button = _key(refs.popup_footer, "강화 불가", "slate", 2, 4, 283, 94)
	_key(refs.popup_footer, "확인", "sun", 303, 4, 303, 94, _close_popup)
