extends "res://scripts/ui/menu_screen.gd"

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
	refs.shop_categories = {}
	refs.product_buttons = []
	refs.draw_controls = []
	refs.erase("live_offer_button")
	refs.erase("chest_result_button")
	var active: Array
	for i in CATEGORIES.size():
		var entry: Array = CATEGORIES[i]
		var chosen: bool = shop_category == entry[0]
		if chosen:
			active = entry
		var b := _key(rail, entry[1], "sun" if chosen else "slate", 6 + i * 178, 10, 174, 92, _choose.bind(entry[0]), 29)
		refs.shop_categories[entry[0]] = b
	_art(canvas, "shelf", 0, 8, 720, 72)
	_text(canvas, active[1], 126, 8, 468, 68, 38, GOLD)
	var y := 80.0
	var products: Array = catalog.get(shop_category, [])
	if products.is_empty() and shop_category != "recommended":
		var h := maxf(342, scroll.size.y - 534)
		_market(y, h, active[2], "현재 판매 중인 %s 없음" % active[1])
		y += h + 5
	if shop_category == "recommended" or products.is_empty():
		if shop_category == "recommended" and products.is_empty():
			var h := maxf(342, scroll.size.y - 534)
			_market(y, h, "res://assets/home/icons/chest_gift.png", "")
			y += h + 5
		_offer_banner(y)
		y += 426
	if products.size() == 1 and shop_category != "recommended":
		var h := maxf(342, scroll.size.y - 534)
		_market(y, h, active[2], "")
		y += h + 5
	elif not products.is_empty() and shop_category == "chests":
		# Reuse the catalog's item set; never imply draw rates or a pity counter.
		var preview: Array = []
		for item in products:
			preview.append_array(item.preview)
		if preview.size() > 0 and preview.size() <= 6:
			var stage := _area(canvas, 0, y, 720, 138)
			var background := _art(stage, UI + "backgrounds/night_market.png", 0, 0, 720, 138)
			background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			_text(stage, "구성 미리보기", 130, 0, 460, 50, 31, GOLD)
			_preview(stage, preview, 360, 51, 79)
			y += 145
	for item in products:
		_product(item, y)
		y += 418
	if shop_category == "chests" and catalog.has("chest_result"):
		refs.chest_result_button = _key(canvas, "상자 결과 보기", "sky", 76, y, 568, 94, _result)
		_icon(refs.chest_result_button, "gift_parcel", 121, 4, 69, 71)
		y += 97
	_fit(y + 14)

func _market(top: float, h: float, symbol: String, note: String) -> void:
	var stage := _area(canvas, 0, top, 720, h)
	var shop := _art(stage, UI + "backgrounds/night_market.png", 0, 0, 720, h - 9)
	shop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var floor_y := minf(h * 0.5 + maxf(h, 720) * 0.205, h - 103)
	var side := minf(h * 0.58, 365)
	_art(stage, "halo", 148, floor_y - side - 42, 424, side + 100)
	_art(stage, "ground", 200, floor_y - 37, 320, 70)
	_icon(stage, symbol, 360 - side * 0.5, floor_y - side, side, side)
	_glint(stage, 235, floor_y - side * 0.7, 0.6)
	_glint(stage, 471, floor_y - side * 0.86, 0.23)
	if not note.is_empty():
		_plate(stage, "pill", 111, h - 87, 498, 61, 27).modulate.a = 0.85
		_text(stage, note, 113, h - 85, 494, 56, 29)

func _offer_banner(top: float) -> void:
	var button := _hit(canvas, 20, top, 680, 410, offer_requested.emit, "기사단 첫 보급")
	refs.live_offer_button = button
	_art(button, "shop_market", 0, 0, 680, 410)
	_text(button, "기사단 첫 보급", 61, 5, 558, 71, 41)
	_icon(button, "offer_bundle", 33, 93, 266, 236)
	_plate(button, "pill", 46, 327, 253, 55, 26)
	_text(button, "한 번 한정", 46, 328, 253, 51, 30, GOLD)
	_art(button, "speech", 303, 102, 354, 153)
	for i in 2:
		_icon(button, ["currency_coin", "currency_parts"][i], 361, 120 + i * 61, 54, 54)
		_text(button, ["금화   %d" % ProfileStore.OFFER_GOLD, "성장 재료   %d" % ProfileStore.OFFER_PARTS][i], 423, 121 + i * 61, 219, 52, 29, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	_plate(button, "key_sun", 332, 278, 321, 101, 26)
	_text(button, "상세 보기", 338, 282, 310, 85, 35, BROWN, HORIZONTAL_ALIGNMENT_CENTER, 0)

func _product(item: Dictionary, top: float) -> void:
	var b := _hit(canvas, 20, top, 680, 410, _product_detail.bind(item), item.name)
	refs.product_buttons.append(b)
	var chest := shop_category == "chests"
	_art(b, "shop_myth" if item.rarity == "영웅" else "shop_elite", 0, 0, 680, 410)
	_text(b, item.name, 60, 5, 560, 71, 42)
	_icon(b, item.icon, 18, 87, 280, 206 if chest else 270)
	_art(b, "speech", 301, 96, 362, 160)
	_text(b, item.rarity + " 등급", 337, 110, 318, 59, 34, RANK_COLOR.get(item.rarity, WHITE))
	_text(b, item.contents, 337, 172, 318, 57, 27)
	if chest:
		_preview(b, item.preview, 160, 298, 81)
		for i in 2:
			var x := 325 + i * 171
			var btn := _hit(b, x, 268, 162, 117, Callable(), "뽑기 미리보기")
			btn.mouse_filter = MOUSE_FILTER_IGNORE
			_plate(btn, "key_sun" if i == 0 else "key_leaf", 0, 0, 162, 117, 26)
			_text(btn, "1회 뽑기" if i == 0 else "10회 뽑기", 4, 6, 154, 52, 29)
			_text(btn, item.price if i == 0 else "가격 미정", 4, 58, 154, 45, 27, INK, HORIZONTAL_ALIGNMENT_CENTER, 0)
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
