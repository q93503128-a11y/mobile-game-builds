extends "res://scripts/ui/menu_screen.gd"

const CARD_HEIGHT := 338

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
	var full := scroll.size.y
	var compact := full < 1050
	var band := 201 if compact else 254
	var margin := clampf(full * 0.038, 26, 58)
	var stage_h := floorf(full - band - CARD_HEIGHT - margin)
	var background := _art(canvas, UI+"backgrounds/starlight.png", 0, 0, 720, full)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(canvas, "growth_sky", 0, 0, 720, full)
	var display := _area(canvas, 0, 0, 720, stage_h)
	refs.growth_stage = display
	var ground := stage_h * 0.72
	var width := minf(444, (ground - (90 if compact else 113)) / 0.60)
	_art(display, "halo", 360-width*0.70, maxf(78, ground-width*0.95), width*1.40, width*1.40)
	refs.growth_hero = _float_orb(display, 360, ground, width, false)
	_glint(display, 161, ground*0.55, 0.17)
	_glint(display, 506, ground*0.76, 0.8)
	var top := floorf(ground + (stage_h-ground-64)*0.5)
	_art(display, "crest", 252, top, 216, 69)
	_text(display, _short(profile.combat_power()), 316, top+6, 131, 53, 32, GOLD)
	var heading := "누적 강화  %d회" % rack.total_training() if rack else "능력치 성장"
	refs.status_message = _text(display, heading, 110, 23 if compact else 52, 490, 68, 38)
	if rack:
		var preview := _hit(display, 601, 8, 112, 116, _reward_list, "누적 보상 보기")
		_icon(preview, "reward_chest_gold", 16, 0, 80, 72)
		_text(preview, "보상", 0, 72, 112, 42, 27)
		refs.growth_rewards = preview
	if catalog.has("stats"):
		_rewards(stage_h, band)
	else:
		_overview(stage_h, compact)
	refs.growth_cards = []
	refs.growth_emblems = {}
	refs.growth_costs = []
	for i in STATS.size():
		var def: Array = STATS[i]
		var data: Dictionary = catalog.stats[def[3]] if catalog.has("stats") else {}
		_stat_card(def, data, 31 + i*226, stage_h + band)
	_fit(full)

func _overview(y: float, compact: bool) -> void:
	var h := 161 if compact else 210
	var middle := h * 0.5
	var area := _area(canvas, 15, y + 6, 690, h)
	_plate(area, "panel", 0, 0, 690, h)
	_icon(area, "res://assets/home/icons/growth_token.png", 31, middle - 63, 126, 126)
	_text(area, "기사의 능력치", 175, middle - 64, 490, 62, 38, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text(area, "아래 카드에서 상세 정보를 확인하세요.", 175, middle + 1, 490, 55, 27, WHITE, HORIZONTAL_ALIGNMENT_LEFT)

func _rewards(y: float, h: int) -> void:
	var box := _area(canvas, 0, y, 720, h)
	refs.growth_milestones_panel = box
	var bar_y := h - 99
	var width := 92 if h < 220 else 110
	var track_x := 21
	var track_w := 634
	refs.growth_progress_fill = _track(box, track_x, bar_y, track_w, catalog.progress)
	var labels := _area(box, 0, bar_y+33, 720, 46)
	refs.growth_milestone_labels = labels
	refs.growth_prizes = []
	var found_next := false
	for milestone in catalog.milestones:
		var x := roundf(track_x + 4 + float(milestone.progress) * (track_w-8))
		var earned: bool = catalog.progress >= milestone.progress
		var next := not earned and not found_next
		found_next = found_next or next
		var center := bar_y - width*0.47
		if next:
			_art(box, "halo", x-80, center-75, 160, 150)
		_art(box, "aqua" if not earned else "statbed", x-59, bar_y-53, 118, 44).modulate = WHITE if next or earned else Color("#b6a3db")
		var icon := _icon(box, milestone.icon, x-width/2.0, center-width*0.45, width, width*0.90)
		refs.growth_prizes.append(icon)
		if earned:
			_art(box, "tick", x+12, bar_y-47, 46, 40)
		_text(labels, milestone.label, x-62, 0, 124, 46, 31, GOLD if next else WHITE)

func _reward_list() -> void:
	var h: int = 62 + catalog.milestones.size()*115
	var body := _folio("누적 강화 보상", "%d회" % rack.total_training(), _reward_list, h, false, true)
	var heading := _block(body, 56)
	_band(heading, "강화 횟수", "도달 시 자동 획득")
	for i in catalog.milestones.size():
		var milestone: Dictionary = catalog.milestones[i]
		var row := _block(body, 115)
		_tint(row, 0, 0, 596, 105, TINT if i%2 else PALE)
		_icon(row, milestone.icon, 12, 5, 105, 95)
		_print_on(row, milestone.label, 131, 1, 97, 96, 30)
		var rare: bool = milestone.icon == rack.BOXES[1]
		_print_on(row, "S 선택 상자" if rare else "장비 선택 상자", 235, 1, 212, 96, 28, COPPER if rare else AMETHYST)
		var left: int = rack.GOALS[i] - rack.total_training()
		if left <= 0:
			_art(row, "tick", 494, 20, 65, 58)
		else:
			_print_on(row, "%d회 남음" % left, 455, 4, 131, 90, 27, BROWN, HORIZONTAL_ALIGNMENT_RIGHT)
	_sheet_button("확인", 0, 1, _close_popup)

func _stat_card(def: Array, data: Dictionary, x: float, y: float) -> void:
	var b := _hit(canvas, x, y, 206, CARD_HEIGHT, _stat_detail.bind(def, data), def[1])
	refs.growth_cards.append(b)
	_art(b, "stat_" + str(def[0]), 0, 0, 206, CARD_HEIGHT)
	var level := "Lv.%d" % data.level if not data.is_empty() else "현재 수치"
	_text(b, level, 5, 4, 196, 49, 32, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	refs.growth_emblems[def[0]] = _icon(b, def[2], 46, 60, 114, 99)
	var current := _short(roundi(profile.get(def[0])))
	var capped: bool = not data.is_empty() and data.increase == 0
	if data.is_empty() or capped:
		_print_on(b, current, 6, 159, 194, 57, 38, INK, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		var value_w := ceili(face.get_string_size(current, HORIZONTAL_ALIGNMENT_LEFT, -1, 35).x) + 3
		var bonus := "+%d" % data.increase
		var bonus_w := ceili(face.get_string_size(bonus, HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x) + 3
		var start := floorf((206-value_w-bonus_w-9)*0.5)
		_print_on(b, current, start, 159, value_w, 57, 35, INK)
		_print_on(b, bonus, start+value_w+9, 161, bonus_w, 55, 29, Color("#297617"))
	_print_on(b, def[1], 5, 216, 196, 47, 29, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	if data.is_empty() or capped:
		var state := "상세" if data.is_empty() else "최고 레벨"
		refs.growth_costs.append(_print_on(b, state, 6, 270, 194, 52, 28, BROWN, HORIZONTAL_ALIGNMENT_CENTER))
		return
	var price := _num(data.cost)
	var cost_w := ceili(face.get_string_size(price, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x) + 3
	var left := floorf((206-52-cost_w)*0.5)
	_icon(b, "currency_coin", left, 273, 46, 46)
	var color := BROWN if profile.gold >= data.cost else Color("#ad171e")
	refs.growth_costs.append(_print_on(b, price, left+52, 269, cost_w, 54, 30, color))
	b.accessibility_description = "%s, %s에서 %d, 골드 %s" % [level, current, data.next, price]

func _stat_detail(def: Array, data: Dictionary) -> void:
	var key: String = def[0]
	var source := _stat_detail.bind(def, data)
	var capped: bool = not data.is_empty() and data.increase == 0
	var can_train: bool = rack != null and not data.is_empty() and not capped and profile.gold >= data.cost
	var level := "Lv.%d" % data.level if not data.is_empty() else "현재"
	var body := _folio(def[1]+" 강화", level, source, 381)
	var head := _block(body, 206)
	_tint(head, 0, 0, 596, 194, PALE)
	_art(head, "halo", 154, -11, 288, 210)
	_icon(head, def[2], 208, 11, 180, 169)
	var change := _block(body, 172)
	_band(change, "능력치 변화", "영구 강화")
	_print_on(change, "현재", 18, 47, 174, 56, 30)
	_print_on(change, _num(roundi(profile.get(key))), 200, 47, 376, 56, 32, PAPER_INK, HORIZONTAL_ALIGNMENT_RIGHT)
	_tint(change, 0, 105, 596, 59, TINT)
	if data.is_empty() or capped:
		_print_on(change, "최고 레벨" if capped else def[1], 0, 107, 596, 54, 29, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
		_sheet_button("확인", 0, 1, _close_popup)
		return
	_print_on(change, "강화 후", 18, 106, 169, 58, 30)
	_print_on(change, "%s  (+%d)" % [_num(data.next), data.increase], 193, 106, 383, 58, 32, Color("#226534"), HORIZONTAL_ALIGNMENT_RIGHT)
	var footer: Control = refs.popup_footer
	_tint(footer, 0, 0, 596, 59)
	_icon(footer, "currency_coin", 16, 3, 53, 53)
	_print_on(footer, "필요 골드", 78, 3, 129, 52)
	_print_on(footer, _num(data.cost), 214, 3, 144, 52, 30, BROWN if profile.gold >= data.cost else Color("#bc1934"))
	_print_on(footer, "보유  " + _short(profile.gold), 359, 3, 219, 52, 27, BROWN, HORIZONTAL_ALIGNMENT_RIGHT)
	_sheet_button("취소", 0, 2, _close_popup)
	var title := "영구 강화" if can_train else ("골드 부족" if rack else "강화 불가")
	refs.growth_upgrade_button = _sheet_button(title, 1, 2, _train.bind(def,data) if can_train else Callable(), true)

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
		notice += "  ·  " + ("S 상자" if prize == rack.GOALS.size() - 1 else "상자") + " 획득"
	show_notice(notice)
