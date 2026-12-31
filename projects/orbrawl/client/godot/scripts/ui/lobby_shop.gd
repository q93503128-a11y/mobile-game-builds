extends "res://scripts/ui/menu_screen.gd"

signal box_requested(index: int, item_id: String)

const CATEGORIES := [
	["chests", "장비 상자", "reward_chest_blue"], ["recommended", "추천", "offer_bundle"],
	["gems", "보석", "currency_gem"], ["packages", "패키지", "gift_parcel"]
]
var shop_category := "chests"

func _rail_height() -> float:
	return 113

func _populate() -> void:
	var rail := _area(content, 0, scroll.size.y, 720, 108)
	refs.shop_subnav = rail
	_refresh()

func _choose(key: String) -> void:
	if key != shop_category:
		shop_category = key
		_refresh()
		_appear(canvas, false)

func _refresh() -> void:
	scroll.scroll_vertical = 0
	_clear_children(canvas)
	var rail: Control = refs.shop_subnav
	_clear_children(rail)
	_art(rail, "market_oak", 0, 0, 720, 108)
	refs.shop_categories = {}
	refs.box_cards = []
	refs.weapon_samples = []
	refs.product_buttons = []
	refs.draw_controls = []
	refs.erase("live_offer_button")
	refs.erase("chest_result_button")
	refs.erase("growth_link")
	refs.erase("progress_track")
	var active: Array
	for i in CATEGORIES.size():
		var entry: Array = CATEGORIES[i]
		var chosen: bool = shop_category == entry[0]
		if chosen:
			active = entry
		var b := _hit(rail, 4 + i * 178, 6, 178, 96, _choose.bind(entry[0]), entry[1])
		_art(b, "market_active" if chosen else "market_idle", 0, 0, 178, 96)
		_text(b, entry[1], 16, 0, 146, 88, 29, BROWN if chosen else Color("#e2cabb"), HORIZONTAL_ALIGNMENT_CENTER, 0 if chosen else 4)
		refs.shop_categories[entry[0]] = b
	var products: Array = catalog.get(shop_category, [])
	var chests := shop_category == "chests" and products.size() > 1
	# On shorter viewports one swipe trades the section heading for the result action.
	var scrolling_chests := chests and scroll.size.y < 1172
	var shelf_h := 111 if scrolling_chests else (64 if scroll.size.y < 935 else 80)
	_art(canvas, "shelf", 0, 8, 720, shelf_h - 8)
	_text(canvas, active[1], 126, 8, 468, shelf_h - 12, 38, GOLD)
	var y := float(shelf_h)
	if shop_category == "chests" and rack and products.is_empty():
		_selection_shelf(y)
		return
	var recommended := shop_category == "recommended"
	if products.is_empty() or (products.size() == 1 and not recommended):
		var h := maxf(285, scroll.size.y - 534)
		var note := "현재 판매 중인 %s 없음" % active[1] if products.is_empty() and not recommended else ""
		_market(y, h, active[2], note)
		y += h + 5
	if recommended or products.is_empty():
		_offer_banner(y, recommended)
		y += 426
	if chests:
		# Reuse the catalog's item set; never imply draw rates or a pity counter.
		var preview: Array = []
		for item in products:
			preview.append_array(item.preview)
		if preview.size() > 0 and preview.size() <= 6:
			var strip_h := 70 if scroll.size.y < 880 else 145
			var stage := _area(canvas, 0, y, 720, strip_h)
			var background := _art(stage, UI + "backgrounds/night_market.png", 0, 0, 720, strip_h)
			background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			if strip_h < 100:
				_preview(stage, preview, 360, 2, 64)
			else:
				_text(stage, "구성 미리보기", 130, 0, 460, 50, 31, GOLD)
				_preview(stage, preview, 360, 51, 79)
			y += strip_h
	var card_height := 410.0
	if scrolling_chests:
		card_height = maxf(292, ceilf((scroll.size.y - y) * 0.5) - 8)
	for item in products:
		_product(item, y, card_height)
		y += card_height + 8
	if shop_category == "chests" and catalog.has("chest_result"):
		refs.chest_result_button = _key(canvas, "상자 결과 보기", "sky", 76, y, 568, 94, _result)
		_icon(refs.chest_result_button, "gift_parcel", 99, 9, 69, 69)
		y += 97
	_fit(y + 14)

func _selection_shelf(top: float) -> void:
	var counts := [0, 0]
	var weapons: Array[Dictionary] = []
	for id in rack.ITEMS:
		var index: int = rack.family(id)
		counts[index] += 1
		if index == 1 and rack.kind(id) == "weapon":
			weapons.append(rack.item(id))
	# Show real cumulative growth. It never represents a draw guarantee.
	var tight := scroll.size.y < 1070
	var progress_h := 106 if tight else 146
	_growth_link(top, progress_h)
	top += progress_h
	if not weapons.is_empty():
		var strip_h := 171 if tight else 222
		var head := 46 if tight else 62
		var strip := _area(canvas, 17, top, 686, strip_h)
		_art(strip, "market_focus", 0, 0, 686, strip_h)
		_text(strip, "S 계열 무기", 158, 2 if tight else 6, 370, head-6, 28 if tight else 31, GOLD)
		var width := minf(108, 650.0 / weapons.size())
		var side := minf(width-8, strip_h*0.52)
		for i in weapons.size():
			var item := weapons[i]
			var x := 343.0 + (i - weapons.size() * 0.5) * width
			var key := _hit(strip, x, head, width, side+15, box_requested.emit.bind(1, item.id), item.name)
			_tier(key, item, (width-side)*0.5, 6, side)
			_text(key, "S", 2, side-28, 33, 40, 31, GOLD)
			refs.weapon_samples.append(key)
		top += strip_h
	# Reserve a full touch row and keep the category rail fixed below both chests.
	var gap := 10 if tight else 16
	var h := clampf(floorf((scroll.size.y - top) * 0.5) - gap, 259, 410)
	for index in [1, 0]:
		_box_card(index, counts[index], top, h)
		top += h + gap
	_fit(top)

func _growth_link(top: float, h: float) -> void:
	var total: int = rack.total_training()
	var goal: int = rack.GOALS.back()
	for target in rack.GOALS:
		if target > total:
			goal = target
			break
	var b := _hit(canvas, 12, top, 696, h-4, _route("growth"), "누적 강화 보상")
	refs.growth_link = b
	var index := int(goal == rack.GOALS.back())
	var line: String
	if total < goal:
		line = "누적 강화 %d회   ·   %s" % [goal, _box_title(index)]
	else:
		line = "누적 강화 보상 모두 획득"
	var pad := (h-106) * 0.37
	_text(b, line, 11, pad, 539, 47, 30, GOLD)
	_track(b, 17, pad+59, 512, float(total) / goal)
	_text(b, "%d / %d" % [mini(total, goal), goal], 24, pad+49, 498, 48, 28)
	var side := minf(124, h-9)
	_icon(b, rack.BOXES[index], 592-side*0.5, 0, side, side)
	if total >= goal:
		_art(b, "tick", 598, side-49, 56, 49)
	_art(b, "arrow", 653, (h-54)*0.5, 33, 47).flip_h = true

func _box_card(index: int, count: int, top: float, h: float) -> void:
	var b := _area(canvas, 19, top, 682, h)
	refs.box_cards.append(b)
	var title := _box_title(index)
	var amount: int = rack.boxes[index]
	_art(b, "shop_elite" if index else "market_crate", 0, 0, 682, h)
	var title_h := floorf(h * 0.20)
	var tight := h < 323
	_text(b, title, 48, 1, 586, title_h, 34 if tight else 40)
	var open := box_requested.emit.bind(index, "")
	var chest := _hit(b, 11, title_h, 295, h-title_h-16, open, title + " 목록")
	var art_h := chest.size.y - (46 if tight else 59)
	_icon(chest, rack.BOXES[index], 9, -4, 277, art_h)
	_glint(chest, 42, art_h * 0.40, 0.25)
	_glint(chest, 217, art_h * 0.14, 0.65)
	_plate(chest, "pill", 34, art_h, 227, 46 if tight else 54, 21)
	_text(chest, "보유  %s개" % _short(amount), 35, art_h, 225, 44 if tight else 49, 28 if tight else 30, GOLD if amount else WHITE)
	var y := h - (106 if tight else 127)
	var bubble_y := title_h + (3 if tight else 11)
	var bubble_h := y - bubble_y - (4 if tight else 14)
	_art(b, "speech", 301, bubble_y, 364, bubble_h)
	var middle := bubble_y + bubble_h * 0.5
	var line_h := 42 if tight else 51
	var action_h := 90 if tight else 99
	_text(b, "%s 장비 %d종" % [rack.STEPS[0], count], 332, middle-line_h, 320, line_h, 29 if tight else 33, Color("#ffb4ff"))
	_text(b, "원하는 1종 선택", 332, middle, 320, line_h, 27 if tight else 29)
	var help := _key(b, "획득처", "sun", 320, y, 160, action_h, _sources.bind(index), 30)
	help.accessibility_name = title + " 획득처"
	var browse := _key(b, "장비 보기", "leaf", 490, y, 171, action_h, open, 30)
	browse.accessibility_name = title + " 장비 보기"

func _sources(index: int) -> void:
	var body := _folio(_box_title(index), "획득처", _sources.bind(index), 491, index == 1, true)
	var intro := _block(body, 157)
	_icon(intro, rack.BOXES[index], 14, 1, 164, 149)
	_print_on(intro, "보유  %s개" % _num(rack.boxes[index]), 192, 19, 389, 57, 35)
	_print_on(intro, "상자 1개로 장비 1종 선택", 192, 78, 392, 55)
	_band(_block(body, 42), "획득 방법", "자동 지급")
	var goals := PackedStringArray()
	for step in rack.GOALS:
		if int(step == rack.GOALS.back()) == index:
			goals.append(str(step))
	var labels := ["모험", "성장"]
	var notes := [_box_rooms(index) + " 돌파 후 정산", "누적 강화 " + " · ".join(goals) + "회"]
	for i in 2:
		var row := _block(body, 118)
		_tint(row, 0, 7, 596, 106, TINT if i == 0 else PALE)
		var link := _hit(row, 0, 7, 596, 106, _route("adventure" if i == 0 else "growth"), labels[i])
		_icon(link, "shortcut_adventure" if i == 0 else "shortcut_growth", 12, 10, 88, 86)
		_print_on(link, labels[i], 115, 3, 398, 48, 30, AMETHYST)
		_print_on(link, notes[i], 115, 51, 421, 48, 27)
		_art(link, "arrow", 533, 32, 33, 44).flip_h = true
	_print_on(_block(body, 56), "체험에서는 보상을 얻을 수 없어요", 0, 3, 596, 50, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	_sheet_button("장비 보기", 0, 1, box_requested.emit.bind(index, ""), true)

func _market(top: float, h: float, symbol: String, note: String) -> void:
	var stage := _area(canvas, 0, top, 720, h)
	var shop := _art(stage, UI + "backgrounds/night_market.png", 0, 0, 720, h - 9)
	shop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Align the visible base of the art with the top ellipse, even when
	# the short crop removes most of the counter in the background.
	var side := minf(h * 0.54, 365)
	var dais_w := clampf(side * 1.29, 251, 456)
	var dais_h := dais_w * 100 / 456
	var limit := h - dais_h * 0.70 - (97 if not note.is_empty() else 24)
	var floor_y := minf(h * 0.5 + maxf(h, 720) * 0.245, limit)
	var showcase := _area(stage, 360 - dais_w * 0.5, floor_y - side, dais_w, side + dais_h * 0.70)
	if shop_category == "recommended":
		showcase = _hit(showcase, 0, 0, dais_w, showcase.size.y, offer_requested.emit, "기사단 첫 보급 상세")
	var middle := dais_w * 0.5
	_art(showcase, "halo", 0, 0, dais_w, side + dais_h * 0.5)
	_art(showcase, "display_dais", 0, side - dais_h * 0.33, dais_w, dais_h)
	_art(showcase, "ground", middle - side * 0.51, side - dais_h * 0.22, side * 1.02, dais_h * 0.5)
	var art := _icon(showcase, symbol, middle - side * 0.5, side * 0.10, side, side)
	_appear(art)
	_glint(showcase, middle - side * 0.44, side * 0.29, 0.6)
	_glint(showcase, middle + side * 0.33, side * 0.20, 0.23)
	if not note.is_empty():
		_plate(stage, "pill", 111, h - 87, 498, 61, 27).modulate.a = 0.85
		_text(stage, note, 113, h - 85, 494, 56, 29)

func _offer_banner(top: float, recommended: bool) -> void:
	var button := _hit(canvas, 20, top, 680, 410, offer_requested.emit, "기사단 첫 보급")
	refs.live_offer_button = button
	_art(button, "shop_market", 0, 0, 680, 410)
	var bought: bool = profile.offer_purchased
	var caption := "기사단 첫 보급" if recommended else "추천   ·   기사단 첫 보급"
	_text(button, caption, 61, 5, 558, 71, 39)
	_icon(button, "offer_bundle", 33, 93, 266, 236)
	_plate(button, "pill", 46, 327, 253, 55, 26)
	_text(button, "수령 완료" if bought else "한 번 한정", 46, 328, 253, 51, 30, MINT if bought else GOLD)
	if bought:
		_art(button, "tick", 222, 242, 78, 70)
	_art(button, "speech", 303, 102, 354, 153)
	for i in 2:
		_icon(button, ["currency_coin", "currency_parts"][i], 361, 120 + i * 61, 54, 54)
		_text(button, ["금화   %d" % ProfileStore.OFFER_GOLD, "성장 재료   %d" % ProfileStore.OFFER_PARTS][i], 423, 121 + i * 61, 219, 52, 29, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	if bought:
		_plate(button, "key_slate", 332, 278, 321, 101, 26)
		_text(button, "수령 내역", 338, 282, 310, 85, 35)
	else:
		_plate(button, "key_sun", 332, 278, 321, 101, 26)
		_icon(button, "currency_gem", 356, 298, 53, 53)
		var color := BROWN if profile.can_purchase_offer() else Color("#9e1e34")
		_text(button, _num(ProfileStore.OFFER_COST_GEMS), 410, 282, 98, 85, 32, color, HORIZONTAL_ALIGNMENT_CENTER, 0)
		_text(button, "상세", 518, 282, 110, 85, 32, BROWN, HORIZONTAL_ALIGNMENT_CENTER, 0)

func _product(item: Dictionary, top: float, h: float) -> void:
	var b := _hit(canvas, 20, top, 680, h, _product_detail.bind(item), item.name)
	refs.product_buttons.append(b)
	var chest := shop_category == "chests"
	_art(b, "shop_myth" if item.rarity == "영웅" else "shop_elite", 0, 0, 680, h)
	var title_h := floorf(h * 0.19)
	var actions_y := h - (116 if h < 334 else 136)
	var message_h := actions_y - title_h - 18
	var mid := title_h + 9 + message_h * 0.5
	_text(b, item.name, 60, 2, 560, title_h, 39)
	_icon(b, item.icon, 18, title_h + 5, 280, h - title_h - (114 if chest else 54))
	_art(b, "speech", 301, title_h + 9, 362, message_h)
	_text(b, item.rarity + " 등급", 337, mid - 52, 318, 48, 32, RANK_COLOR.get(item.rarity, WHITE))
	_text(b, item.contents, 337, mid, 318, 45, 27)
	if chest:
		_preview(b, item.preview, 160, h - 103, 78)
		for i in 2:
			var x := 325 + i * 171
			var btn := _hit(b, x, actions_y, 162, h - actions_y - 17, Callable(), "뽑기 미리보기")
			btn.mouse_filter = MOUSE_FILTER_IGNORE
			_plate(btn, "key_sun" if i == 0 else "key_leaf", 0, 0, 162, btn.size.y, 26)
			_text(btn, "1회 뽑기" if i == 0 else "10회 뽑기", 4, 0 if h < 334 else 6, 154, 43, 29)
			_text(btn, item.price if i == 0 else "가격 미정", 4, btn.size.y - 54, 154, 43, 27, INK, HORIZONTAL_ALIGNMENT_CENTER, 0)
			refs.draw_controls.append(btn)
	else:
		_plate(b, "key_sun", 334, 273, 318, 107, 27)
		_text(b, item.price, 334, 274, 318, 94, 34, INK, HORIZONTAL_ALIGNMENT_CENTER, 0)

func _preview(parent: Control, items: Array, center: float, top: float, side: float) -> void:
	for i in items.size():
		var x := center + (i - items.size() * 0.5) * (side + 11) + 5
		_tier(parent, items[i], x, top, side)

func _product_detail(item: Dictionary) -> void:
	var previews: Array = item.get("preview", [])
	var body := _dialog(item.name, 568 if previews.size() else 455, _product_detail.bind(item))
	var row := _block(body, 363)
	_showcase(row, item.icon, item.rarity + " 등급", item.contents)
	if previews.size():
		_preview(_block(body, 111), previews, 304, 1, 106)
	_text(_block(body, 58), "미리보기   ·   " + str(item.price), 0, 1, 608, 52, 29, SOFT)
	_close_action()

func _result() -> void:
	var result: Dictionary = catalog.chest_result
	var body := _dialog(result.title, 463, _result)
	var row := _block(body, 462)
	_art(row, "halo", 4, 0, 600, 450)
	_icon(row, "reward_chest_gold", 202, 0, 204, 167)
	for i in result.items.size():
		var item: Dictionary = result.items[i]
		var entry := _area(row, 4 + i * 200, 174, 200, 206)
		_tier(entry, item, 23, 2, 154)
		_text(entry, item.name, 0, 160, 200, 46, 29, RANK_COLOR.get(item.rarity, WHITE))
		_appear(entry, true, 0.10 + i * 0.065)
	_text(row, "획득 결과 미리보기", 7, 403, 594, 53, 29, SOFT)
	_close_action()
