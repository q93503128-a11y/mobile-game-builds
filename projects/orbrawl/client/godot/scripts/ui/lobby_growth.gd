extends "res://scripts/ui/menu_screen.gd"

func _growth_data() -> Dictionary:
	var stats := []
	for i in rack.ATTRIBUTES.size():
		var key: String = rack.ATTRIBUTES[i]
		var level: int = rack.trained[key]
		var delta: int = rack.TRAIN[i] if level < rack.LIMIT else 0
		stats.append({"level":level, "increase":delta, "next":roundi(profile.get(key))+delta,
			"cost":rack.price(key).x, "revision":rack.revision})
	var milestones := []
	var last := float(rack.GOALS.back())
	for goal in rack.GOALS:
		milestones.append({"label":"%d회" % goal, "progress":goal/last, "icon":rack.BOXES[int(goal==last)]})
	return {"stats":stats, "milestones":milestones, "progress":rack.total_training()/last}

func _populate() -> void:
	if rack: catalog = _growth_data()
	var preview := catalog.has("stats")
	var compact := scroll.size.y < 975
	var band := 178.0 if compact else 229.0
	var stage_h := clampf(scroll.size.y - band - 491, 228 if compact else 265, 636)
	var stage := _area(canvas, 0, 0, 720, stage_h)
	refs.growth_stage = stage
	var background := _art(stage, UI + "backgrounds/starlight.png", 0, 0, 720, stage_h)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(stage, "halo", 121, 0, 478, stage_h - 50)
	var orb_width := minf(423, stage_h * 0.77)
	refs.growth_hero = _float_orb(stage, 360, stage_h * (0.53 if stage_h < 320 else 0.64), orb_width)
	_glint(stage, 151, stage_h * 0.27, 0.17)
	_glint(stage, 526, stage_h * 0.51, 0.8)
	_power(stage, 178, stage_h - 91)
	if preview:
		_rewards(stage_h, compact)
	else:
		_overview(stage_h, compact)
	refs.growth_cards = []
	refs.growth_emblems = {}
	refs.growth_card_upgrade_buttons = []
	for i in 3:
		var def: Array = STATS[i]
		var data: Dictionary = catalog.stats[def[3]] if preview else {}
		_stat_card(def, data, 17 + i * 232, stage_h + band)
	_fit(stage_h + band + 477)

func _overview(y: float, compact: bool) -> void:
	var h := 161 if compact else 210
	var middle := h * 0.5
	var area := _area(canvas, 15, y + 6, 690, h)
	_plate(area, "panel", 0, 0, 690, h)
	_icon(area, "res://assets/home/icons/growth_token.png", 31, middle - 63, 126, 126)
	_text(area, "기사의 능력치", 175, middle - 64, 490, 62, 38, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text(area, "아래 카드에서 상세 정보를 확인하세요.", 175, middle + 1, 490, 55, 27, WHITE, HORIZONTAL_ALIGNMENT_LEFT)

func _rewards(y: float, compact: bool) -> void:
	var h := 166 if compact else 212
	var box := _area(canvas, 12, y + 5, 696, h)
	refs.growth_milestones_panel = box
	_plate(box, "panel", 0, 0, 696, h)
	var count := 0
	for milestone in catalog.milestones:
		if catalog.progress >= milestone.progress:
			count += 1
	var heading := "누적 성장 보상"
	var status := "%d / %d" % [count, catalog.milestones.size()]
	if rack:
		heading = "누적 강화  %d회" % rack.total_training()
		status = "모두 획득" if count == rack.GOALS.size() else "다음  %d회 · %s" % [rack.GOALS[count], "S 선택 상자" if count == rack.GOALS.size()-1 else "선택 상자"]
	_text(box, heading, 27, 3, 300, 49, 31, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text(box, status, 332, 5, 335, 47, 27, WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	var track_y := 76 if compact else 99
	var width := 69 if compact else 98
	refs.growth_progress_fill = _track(box, 32, track_y, 610, catalog.progress)
	var labels := _area(box, 0, h - (50 if compact else 61), 696, 43)
	refs.growth_milestone_labels = labels
	refs.growth_prizes = []
	for milestone in catalog.milestones:
		var x := 38 + float(milestone.progress) * 581
		if milestone == catalog.milestones[mini(count, catalog.milestones.size() - 1)]:
			_art(box, "halo", x - 60, track_y - 41, 120, 102)
		refs.growth_prizes.append(_icon(box, milestone.icon, x - width * 0.5, track_y + 11 - width * 0.43, width, width * 0.86))
		if catalog.progress >= milestone.progress:
			_art(box, "tick", x + 14, track_y + 9, 39, 33)
		_text(labels, milestone.label, x - 65, 0, 130, 43, 27)

func _stat_card(def: Array, data: Dictionary, x: float, y: float) -> void:
	var b := _hit(canvas, x, y, 220, 460, _stat_detail.bind(def, data), def[1])
	refs.growth_cards.append(b)
	_art(b, "stat_" + str(def[0]), 0, 0, 220, 460)
	_text(b, def[1], 4, 8, 212, 63, 36)
	refs.growth_emblems[def[0]] = _icon(b, def[2], 45, 91, 130, 116)
	_text(b, _short(roundi(profile.get(def[0]))), 11, 208, 198, 72, 47, INK, HORIZONTAL_ALIGNMENT_CENTER, 0)
	if data.is_empty():
		_text(b, "현재 수치", 6, 293, 208, 56, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER, 0)
		_plate(b, "key_sky", 17, 354, 186, 81, 26)
		_text(b, "상세", 17, 360, 186, 58, 30)
		return
	if rack and data.increase == 0:
		_text(b,"Lv.%d" % data.level,8,289,204,60,31,BROWN,HORIZONTAL_ALIGNMENT_CENTER,0)
		refs.growth_card_upgrade_buttons.append(_key(b,"최고 레벨","slate",16,374,188,68,Callable(),27))
		return
	_text(b, "Lv.%d   +%d" % [data.level, data.increase], 7, 284, 206, 43, 28, Color("#066156"), HORIZONTAL_ALIGNMENT_CENTER, 0)
	_icon(b, "currency_coin", 35, 332, 41, 41)
	_text(b, _num(data.cost), 79, 329, 115, 44, 28, BROWN if profile.gold >= data.cost else Color("#b2161c"), HORIZONTAL_ALIGNMENT_LEFT, 0)
	var upgrade := _key(b, "강화" if profile.gold >= data.cost else "골드 부족", "sun" if rack and profile.gold >= data.cost else "slate", 16, 374, 188, 68, Callable(), 27)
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
	if rack and data.increase == 0:
		_paper_line(row,"현재 단계","최고 레벨",66)
		_close_action()
		return
	_paper_line(row, "강화 후", "%d   (+%d)" % [data.next, data.increase], 23)
	_paper_line(row, "필요 골드", _num(data.cost), 98)
	if rack:
		var can: bool = profile.gold >= data.cost
		_key(refs.popup_footer,"취소","sky",2,4,230,94,_close_popup)
		refs.growth_upgrade_button = _key(refs.popup_footer,"영구 강화" if can else "골드 부족","sun" if can else "slate",244,4,362,94,_train.bind(def,data) if can else Callable())
		return
	refs.growth_upgrade_button = _key(refs.popup_footer, "강화 불가", "slate", 2, 4, 283, 94)
	_key(refs.popup_footer, "확인", "sun", 303, 4, 303, 94, _close_popup)

func _train(def: Array, data: Dictionary) -> void:
	if not profile.change_gear("train",def[0],0,data.revision):
		show_notice("골드와 저장 상태를 확인하세요")
		return
	_close_popup()
	_rebuild()
	_celebrate(refs.growth_emblems[def[0]])
	var notice := "%s +%d" % [def[1], data.increase]
	var prize: int = rack.GOALS.find(rack.total_training())
	if prize >= 0:
		_celebrate(refs.growth_prizes[prize])
		notice += "  ·  " + ("S 선택 상자" if prize == rack.GOALS.size() - 1 else "선택 상자") + " 획득"
	show_notice(notice)
