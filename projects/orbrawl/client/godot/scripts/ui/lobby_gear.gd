extends "res://scripts/ui/menu_screen.gd"

const SLOT_DATA := [
	{"id": "weapon", "name": "무기", "kind": "weapon", "icon": "weapon_swords", "stats": "ATK"},
	{"id": "armor", "name": "갑옷", "kind": "armor", "icon": "armor-breastplate", "stats": "HP"},
	{"id": "ring_1", "name": "반지 I", "kind": "ring", "icon": "equipment-ring", "stats": "ATK · DEF"},
	{"id": "ring_2", "name": "반지 II", "kind": "ring", "icon": "equipment-ring", "stats": "ATK · DEF"},
	{"id": "charm_1", "name": "장신구 I", "kind": "charm", "icon": "equipment-amulet", "stats": "HP · DEF"},
	{"id": "charm_2", "name": "장신구 II", "kind": "charm", "icon": "equipment-amulet", "stats": "HP · DEF"}
]
const FILTERS := ["전체", "무기", "방어구", "장신구"]
var rack: RefCounted

var inventory_filter := "전체"

func _populate() -> void:
	if rack:
		catalog = rack.catalog()
	# Reserve space for the filter and the first two inventory rows.
	var block_h := minf(clampf(scroll.size.y * 0.57, 602, 757), scroll.size.y - 385)
	var stage := _area(canvas, 0, 0, 720, block_h)
	refs.gear_slots_panel = stage
	_art(stage, UI + "backgrounds/armory.png", 0, 0, 720, block_h).stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	_place(stage, row, 31, 10, 658, block_h - 128)
	refs.gear_slot_row = row
	refs.gear_slots = {}
	refs.gear_left_slots = _column(row, [0, 2, 4])
	var center := _area(row, 0, 0, 358, row.size.y)
	center.size_flags_horizontal = SIZE_EXPAND_FILL
	refs.gear_right_slots = _column(row, [1, 3, 5])
	var cy := row.size.y * 0.435 - maxf(0, 474 - row.size.y) * 0.21
	_art(center, "halo", 0, cy - 159, 358, 340)
	if rack:
		_show_loadout(center,cy + 88,minf(205.0,row.size.y * 0.48))
	else:
		refs.gear_hero = _float_orb(center, 179, cy + 88, minf(332, row.size.y * 0.75))
	_power(center, -3, row.size.y - 105)
	var base := block_h - 115
	_plate(stage, "panel", 15, base, 690, 109)
	for i in 3:
		var def: Array = STATS[i]
		var x := 26 + 225 * i
		_icon(stage, def[2], x + 8, base + 17, 74, 74)
		_text(stage, def[1], x + 84, base + 5, 124, 39, 27, SOFT)
		_text(stage, _short(roundi(profile.get(def[0]))), x + 84, base + 45, 124, 55, 36)
	_inventory(block_h)

func _show_loadout(center: Control, ground: float, span: float) -> void:
	const ROOT := "res://assets/combat/"
	_art(center,"orbit",0,ground - 54,358,106)
	var shadow := _art(center,"ground",48,ground - 32,249,63)
	refs.character_shadow = shadow
	var unit := _area(center,0,ground - span,358,span)
	_art(unit,ROOT+"streamer.svg",1,span * 0.55,span * 0.76,span * 0.34)
	refs.gear_hero = _icon(unit,ROOT+"portraits/knight.png",151-span/2,0,span,span)
	var id: String = rack.equipped.weapon
	var blade := _icon(unit,ROOT+rack.weapon_art(id)+".png",230,span * 0.30,span*0.86,span*0.92)
	blade.pivot_offset = Vector2(0,span * 0.46)
	blade.rotation = -1.09
	var idle := unit.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for delta in [-10,0]:
		idle.tween_property(unit,"position:y",ground - span + delta,1.08)
		idle.parallel().tween_property(shadow,"modulate:a",0.64 if delta else 1,1.08)
		idle.parallel().tween_property(blade,"rotation",-1.03 if delta else -1.09,1.08)

func _column(row: HBoxContainer, indices: Array) -> VBoxContainer:
	var column := VBoxContainer.new()
	var step := minf(154, floorf((row.size.y - 6) / 3))
	var frame := step - 14
	var name_y := step - 48
	column.add_theme_constant_override("separation", floori((row.size.y - step * 3) * 0.32))
	column.custom_minimum_size.x = 150
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(column)
	for index in indices:
		var slot: Dictionary = SLOT_DATA[index]
		var item: Dictionary = catalog.get("slots", {}).get(slot.id, {})
		var b := _hit(column, 0, 0, 150, step, _item_detail.bind(slot, item), slot.name)
		b.custom_minimum_size = Vector2(150, step)
		refs.gear_slots[slot.id] = b
		if item.is_empty():
			_art(b, "slot_basic", 75 - frame * 0.5, 0, frame, frame)
			var side := name_y - 14
			_icon(b, slot.icon, 75 - side * 0.5, 9, side, side).modulate = Color(0.63, 0.70, 0.87, 0.64)
		else:
			_tier(b, item, 78 - frame * 0.5, 0, frame - 6)
		_plate(b, "pill", 8, name_y, 134, 47, 22)
		var title: String = item.name if rack and item else slot.name
		if title.length()>5: title = title.replace(" ","")
		_text(b, title, 3, name_y, 144, 45, 27, WHITE)
	return column

func _inventory(top: float) -> void:
	var panel := _area(canvas, 0, top, 720, scroll.size.y - top)
	refs.gear_inventory_panel = panel
	refs.filters = {}
	var compact := scroll.size.y < 1120
	var items: Array = catalog.get("inventory", [])
	if compact:
		_text(panel, "대여 장비" if rack else "보유 장비", 12, 12, 143, 45, 28, GOLD)
		_text(panel, "%d개" % items.size(), 12, 57, 143, 42, 27)
	else:
		_text(panel, "대여 장비" if rack else "보유 장비", 24, 4, 240, 66, 38, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
		_text(panel, "%d개" % items.size(), 461, 12, 228, 51, 30, WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	var tab_width := 137 if compact else 172
	var start := 156 if compact else 18
	var grid_top := 103 if compact else 179
	for i in 4:
		var label: String = FILTERS[i]
		var button := _key(panel, label, "sun" if inventory_filter == label else "slate", start + i * tab_width, 8 if compact else 77, tab_width - 4, 92, _filter.bind(label), 28)
		refs.filters[label] = button
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 13)
	_place(panel, grid, 20, grid_top, 680, 0)
	refs.inventory_grid = grid
	refs.inventory_item_buttons = []
	for item in items:
		var category: String = {"weapon": "무기", "armor": "방어구"}.get(item.kind, "장신구")
		if inventory_filter != "전체" and inventory_filter != category:
			continue
		var b := _hit(grid, 0, 0, 128, 128, _item_detail.bind({}, item), item.name)
		b.custom_minimum_size = Vector2(128, 128)
		_tier(b, item, 0, 0, 128)
		if rack:
			if item.rare:
				_text(b, "S", 1, 0, 41, 39, 29, GOLD)
			if item.id in rack.equipped.values():
				_art(b, "tick", 80, 80, 46, 46)
		refs.inventory_item_buttons.append(b)
	var rows := ceili(grid.get_child_count() / 5.0)
	if rows == 0:
		var empty := _area(panel, 0, grid_top + 9, 720, 240)
		var symbol: String = {"무기": "weapon_swords", "방어구": "armor-breastplate", "장신구": "equipment-amulet"}.get(inventory_filter, "shortcut_equipment")
		_art(empty, "halo", 198, -7, 324, 175).modulate.a = 0.52
		_art(empty, "ground", 256, 113, 208, 42)
		_icon(empty, symbol, 282, 0, 156, 139)
		var empty_copy := "보유한 장비가 없습니다" if inventory_filter == "전체" else "보유한 %s 없음" % inventory_filter
		_text(empty, empty_copy, 36, 151, 648, 56, 31, SOFT)
	panel.size.y = maxf(scroll.size.y - top, grid_top + (rows * 141 + (16 if rack else 0) if rows else 250))
	_fit(top + panel.size.y)

func _filter(value: String) -> void:
	if inventory_filter == value:
		return
	inventory_filter = value
	var old: Control = refs.gear_inventory_panel
	var top := old.position.y
	canvas.remove_child(old)
	old.queue_free()
	_inventory(top)

func _item_detail(slot: Dictionary, item: Dictionary) -> void:
	var source := _item_detail.bind(slot, item)
	if item.is_empty():
		var blank := _block(_dialog(slot.name, 386, source), 386)
		_showcase(blank, slot.icon, "장착한 장비 없음", "기본 능력치    " + str(slot.stats))
		_close_action()
		return
	var body := _dialog(item.name, 599, source)
	var head := _block(body, 200)
	_art(head, "halo", 3, 1, 209, 195)
	_tier(head, item, 27, 16, 164)
	var rank: String = item.rarity
	if rack:
		rank = "S 계열  ·  에픽" if item.rare else "에픽"
	_text(head, rank, 225, 29, 347, 60, 38, RANK_COLOR.get(rank, WHITE), HORIZONTAL_ALIGNMENT_LEFT)
	_text(head, item.stats, 225, 100, 375, 55, 31, MINT, HORIZONTAL_ALIGNMENT_LEFT)
	var info := _block(body, 227)
	_plate(info, "paper", 0, 0, 608, 227)
	_paper_line(info, "적용 기간" if rack else "현재 수치", "이번 실행 동안" if rack else item.equipped_stats, 18)
	_text(info, "고유 효과", 27, 76, 554, 44, 29, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
	_text(info, item.effect, 27, 125, 554, 87, 27, INK, HORIZONTAL_ALIGNMENT_LEFT, 0).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if rack:
		_loan(body, item)
		return
	var actions := _block(body, 142)
	for i in 3:
		_key(actions, ["장착", "강화", "합성"][i], "slate", i * 204, 13, 197, 89)
	_text(actions, "장비 정보 미리보기", 0, 105, 608, 41, 27, SOFT)
	_close_action()

func _loan(body: Control, item: Dictionary) -> void:
	var slots := [str(item.kind)]
	if item.kind in ["ring", "charm"]:
		slots = [item.kind + "_1", item.kind + "_2"]
	var actions := _block(body, 150)
	var w := 608.0 / slots.size()
	for i in slots.size():
		var slot: String = slots[i]
		var active: bool = rack.equipped.get(slot) == item.id
		var action := "해제" if active else "장착"
		var handler := _equip.bind(slot, item.id)
		if active and slot == "weapon":
			action = "장착 중"
			handler = Callable()
		var title := ("%d번 " % (i + 1) if slots.size() > 1 else "") + action
		_key(actions, title, "slate" if active else "sun", i * w, 15, w - 6, 94, handler)
	_text(actions, "대여 장비는 재화 소모 없이 교체할 수 있어요", 0, 110, 608, 40, 27, SOFT)
	_close_action()

func _equip(slot: String, id: String) -> void:
	rack.equip(slot, id)
	_close_popup()
	_rebuild()
