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

# Each recommendation describes the same interaction in both directions.
# Use the individual hammer ID for a wall mark exclusive to Aftershock.
const PAIRS := {
	"dagger": {"spool":"실밥 연장", "knot":"실밥 연장", "reverb":"절단 확대"},
	"bow": {"eye":"화살 확대", "wind":"화살 가속"},
	"spear": {"eye":"창날 확대", "silver":"특수 회복"},
	"balsam": {"silver":"개화 회복", "pouch":"처치 시 싹"},
	"magpie": {"burr":"씨앗 부착", "pouch":"처치 시 싹"},
	"hammer": {"reverb":"파동 확대"},
	"fault": {"knot":"균열 연장"}
}
const FAMILIES := {"dagger":"단검", "bow":"활", "spear":"창", "hammer":"망치"}

var inventory_filter := "전체"

func _populate() -> void:
	if rack:
		catalog = rack.catalog()
	# Reserve space for the filter and the first two inventory rows.
	var block_h := minf(clampf(scroll.size.y * 0.57, 602, 757), scroll.size.y - 385)
	if rack and scroll.size.y < 1120:
		block_h = minf(block_h, maxf(518,scroll.size.y - 438))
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
	span = minf(span,ground-100)
	_art(center,"orbit",0,ground-54,358,106)
	var shadow := _art(center,"ground",48,ground-32,249,63)
	refs.character_shadow = shadow
	var unit := _model(center,0,ground-span,358,span,true)
	refs.gear_hero = unit
	refs.cast_button = _hit(center,38,ground-span,282,span,_open_cast,"캐릭터 선택")
	var top := maxf(0,ground-span-102)
	_key(center,"캐릭터","sky",78,top,202,90,_open_cast,28)
	var idle := unit.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for delta in [-10,0]:
		idle.tween_property(unit,"position:y",ground-span+delta,1.08)
		idle.parallel().tween_property(shadow,"modulate:a",0.64 if delta else 1,1.08)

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
			if rack:
				if item.rare: _text(b, "S", 2, 0, 40, 42, 31, GOLD)
				if rack.levels[slot.id]:
					_text(b, "Lv.%d" % rack.levels[slot.id], 64, 0, 86, 40, 26, MINT)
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
	if rack:
		compact = false
		_text(panel, "보유 장비  %d" % items.size(), 24, 10, 242, 70, 33, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
		refs.box_buttons = []
		for i in 2:
			var b := _hit(panel, 268 + 219*i, 0, 216, 90, _open_box.bind(i), "S 선택 상자" if i else "선택 상자")
			_plate(b, "key_sky" if i else "key_sun", 0, 2, 214, 84, 26)
			_icon(b, rack.BOXES[i], 9, 6, 76, 69)
			_text(b, ("S " if i else "") + "상자 %d" % rack.boxes[i], 79, 6, 126, 64, 27, WHITE if i else INK, HORIZONTAL_ALIGNMENT_CENTER, 5 if i else 0)
			refs.box_buttons.append(b)
	elif compact:
		_text(panel, "보유 장비", 12, 12, 143, 45, 28, GOLD)
		_text(panel, "%d개" % items.size(), 12, 57, 143, 42, 27)
	else:
		_text(panel, "보유 장비", 24, 4, 240, 66, 38, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
		_text(panel, "%d개" % items.size(), 461, 12, 228, 51, 30, WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	var tab_width := 137 if compact else 172
	var start := 156 if compact else 18
	var grid_top := 192 if rack else (103 if compact else 179)
	for i in 4:
		var label: String = FILTERS[i]
		var button := _key(panel, label, "sun" if inventory_filter == label else "slate", start + i * tab_width, 93 if rack else (8 if compact else 77), tab_width - 4, 92, _filter.bind(label), 28)
		refs.filters[label] = button
	var grid := GridContainer.new()
	grid.columns = 6 if rack and scroll.size.y < 1120 else 5
	var side := floori(690.0 / grid.columns) - 10
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 13)
	_place(panel, grid, 20, grid_top, 680, 0)
	refs.inventory_grid = grid
	refs.inventory_item_buttons = []
	for item in items:
		var category: String = {"weapon": "무기", "armor": "방어구"}.get(item.kind, "장신구")
		if inventory_filter != "전체" and inventory_filter != category:
			continue
		var b := _hit(grid, 0, 0, side, side, _item_detail.bind({}, item), item.name)
		b.custom_minimum_size = Vector2(side, side)
		_tier(b, item, 0, 0, side)
		if rack:
			if item.rare:
				_text(b, "S", 1, 0, 41, 39, 29, GOLD)
			if item.step != 0 and item.step != 3:
				var plus: int = item.step - 3 if item.step >= 3 else item.step
				_text(b, "+%d" % plus, side - 61, 0, 60, 40, 28, GOLD)
			if item.slot:
				_art(b, "tick", side - 48, side - 48, 46, 46)
		refs.inventory_item_buttons.append(b)
	var rows := ceili(grid.get_child_count() / float(grid.columns))
	if rows == 0:
		var empty := _area(panel, 0, grid_top + 9, 720, 240)
		var symbol: String = {"무기": "weapon_swords", "방어구": "armor-breastplate", "장신구": "equipment-amulet"}.get(inventory_filter, "shortcut_equipment")
		_art(empty, "halo", 198, -7, 324, 175).modulate.a = 0.52
		_art(empty, "ground", 256, 113, 208, 42)
		_icon(empty, symbol, 282, 0, 156, 139)
		var empty_copy := "보유한 장비가 없습니다" if inventory_filter == "전체" else "보유한 %s 없음" % inventory_filter
		_text(empty, empty_copy, 36, 151, 648, 56, 31, SOFT)
	panel.size.y = maxf(scroll.size.y - top, grid_top + (rows * (side + 13) + (10 if rack else 0) if rows else 250))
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
	if rack:
		if item.is_empty():
			var filter_name: String = {"weapon":"무기", "armor":"방어구"}.get(slot.kind, "장신구")
			_filter(filter_name)
			if not catalog.inventory.any(func(it: Dictionary) -> bool: return it.kind == slot.kind and it.slot == null):
				_open_box(0,slot.kind)
			else:
				scroll.call_deferred("ensure_control_visible",refs.inventory_item_buttons.front())
			return
		_owned(item.uid)
		return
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
	_text(head, rank, 225, 29, 347, 60, 38, RANK_COLOR.get(rank, WHITE), HORIZONTAL_ALIGNMENT_LEFT)
	_text(head, item.stats, 225, 100, 375, 55, 31, MINT, HORIZONTAL_ALIGNMENT_LEFT)
	var info := _block(body, 227)
	_plate(info, "paper", 0, 0, 608, 227)
	_paper_line(info, "현재 수치", item.equipped_stats, 18)
	_text(info, "고유 효과", 27, 76, 554, 44, 29, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
	_text(info, item.effect, 27, 125, 554, 87, 27, INK, HORIZONTAL_ALIGNMENT_LEFT, 0).autowrap_mode = TextServer.AUTOWRAP_WORD
	var actions := _block(body, 142)
	for i in 3:
		_key(actions, ["장착", "강화", "합성"][i], "slate", i * 204, 13, 197, 89)
	_text(actions, "장비 정보 미리보기", 0, 105, 608, 41, 27, SOFT)
	_close_action()

func _open_box(index: int, focus := "") -> void:
	var title := "S 선택 상자" if index else "장비 선택 상자"
	var body := _dialog(title, 904, _open_box.bind(index, focus))
	var top := _block(body, 147)
	_art(top,"halo",0,0,164,147)
	_icon(top,rack.BOXES[index],10,8,139,125)
	_text(top,"보유  %d개   ·   1종 선택" % rack.boxes[index],155,9,450,65,34,GOLD)
	var source := "24번 방 통과 또는 성장 12회" if index else "3 · 12번 방 통과 또는 누적 성장"
	_text(top,source,140,73,466,54,27)
	var grid := _block(body, 668)
	refs.choices = {}
	var kinds := ["weapon","armor","ring","charm"]
	if focus in kinds:
		kinds.erase(focus)
		kinds.push_front(focus)
	var line := 0
	for group in kinds:
		var ids := []
		for id in rack.ITEMS:
			if rack.family(id) == index and rack.kind(id) == group: ids.append(id)
		var columns := 3 if group in ["weapon","armor"] else 4
		var step := 608.0 / columns
		for i in ids.size():
			var item: Dictionary = rack.item(ids[i])
			var x := (i % columns) * step
			var b := _hit(grid,x,134*(line + floori(float(i)/columns)),step-2,132,_preview.bind(item.id, focus),item.name)
			_tier(b,item,step/2-49,0,96)
			if item.rare: _text(b,"S",step/2-55,0,32,38,26,GOLD)
			if rack.equipped.values().has(item.id): _art(b,"tick",step/2+13,54,40,40)
			_text(b,item.name,0,90,step-2,41,26)
			refs.choices[item.id] = b
		line += ceili(float(ids.size())/columns)
	var guide := _block(body,55)
	_text(guide,"장비를 눌러 효과를 확인하고 체험하세요",0,0,608,51,28,MINT)
	for i in 2:
		_key(refs.popup_footer,["일반 계열","S 계열"][i],"sun" if i == index else "slate",i*308,4,299,94,_open_box.bind(i,focus))

func _partners(id: String) -> Array:
	var list := []
	var equipped: Array = rack.equipped.values()
	var weapon: String = rack.equipped.weapon
	var group: String = rack.ITEMS[id][1]
	for family in PAIRS:
		var effects: Dictionary = PAIRS[family]
		if family == group or family == id:
			for key in effects:
				list.append([key, rack.ITEMS[key][0], effects[key], equipped.has(key)])
		elif effects.has(id):
			var matches: bool = family == weapon or family == rack.ITEMS[weapon][1]
			var partner: String = weapon if matches else family
			if not matches and FAMILIES.has(family):
				for candidate in rack.ITEMS:
					if rack.ITEMS[candidate][1] == family:
						partner = candidate
						break
			list.append([partner, FAMILIES.get(family, rack.ITEMS[partner][0]), effects[id], matches])
	return list

# Gear has a fixed reading order. Keep the price and actions clear of the
# scroll surface even if the text becomes longer than the mobile artboard.
const PAPER_INK := Color("#43271f")
const AMETHYST := Color("#7931bf")
const COPPER := Color("#a24712")
const TINT := Color("#f1d3a6")
const PALE := Color("#ffdfb2")
const WEAPON_TYPE := {"sword":"검", "dagger":"단검", "hammer":"망치", "spear":"창", "bow":"활", "staff":"지팡이"}

func _sheet(item: Dictionary, source: Callable, title := "", badge := "", body_height := 674) -> VBoxContainer:
	if is_instance_valid(_notice):
		_notice.hide()
	var shell := _modal_shell(source)
	var bottom := 322 + body_height
	var panel := _area(shell, 40, (height - bottom - 104) * 0.5, 640, bottom + 104)
	refs.popup_panel = panel
	_plate(panel, "folio", 0, 28, 640, bottom - 26, 83)
	var legend: bool = item.get("step", 0) >= rack.LEGEND
	_art(panel, "folio_legend" if legend else "folio_epic", 20, 0, 600, 106)
	_text(panel, item.name if title.is_empty() else title, 78, 0, 484, 63, 40, WHITE)
	var grade: String = item.get("grade", rack.STEPS[0]) if badge.is_empty() else badge
	_text(panel, grade, 244, 64, 152, 43, 27, GOLD if legend else Color("#f4d6ff"), HORIZONTAL_ALIGNMENT_CENTER, 3)
	var list := _scroller(panel, 22, 110, 596, body_height)
	refs.popup_scroll = list
	var body := VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	list.add_child(body)
	refs.popup_body = body
	refs.popup_footer = _area(panel, 22, 114 + body_height, 596, 166)
	var close := _hit(panel, 268, bottom, 104, 104, _close_popup, "닫기")
	refs.popup_close = close
	refs.popup_close_icon = _art(close, "folio_close", 9, 9, 86, 86)
	_appear(panel)
	return body

func _print_on(parent: Control, value: String, x: float, y: float, w: float, h: float, pts := 27, color := PAPER_INK, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	return _text(parent, value, x, y, w, h, pts, color, align, 0)

func _tint(parent: Control, x: float, y: float, w: float, h: float, color := TINT) -> void:
	_plate(parent, "folio_row", x, y, w, h, 8).self_modulate = color

func _band(parent: Control, title: String, note: String) -> void:
	_art(parent, "folio_band", 0, 0, 596, 42)
	_print_on(parent, title, 16, 0, 224, 42, 28, WHITE)
	_print_on(parent, note, 244, 0, 336, 42, 27, Color("#ffdfa9"), HORIZONTAL_ALIGNMENT_RIGHT)

func _sheet_button(label: String, index: int, count: int, callback: Callable, primary := false, hint := "") -> void:
	var step := 600.0 / count
	var w := minf(222, step - 18)
	var x := 298 + step * (index - (count - 1) * 0.5) - w * 0.5
	var key := _hit(refs.popup_footer, x, 72, w, 94, callback, label if hint.is_empty() else hint)
	var skin := "lime" if primary else "water"
	_plate(key, "folio_idle" if key.disabled else "folio_" + skin, 0, 0, w, 94, 26)
	var pts := 33 if label.length() < 5 else 28
	_text(key, label, 4, 0, w - 8, 83, pts, WHITE if not key.disabled else Color("#e8dfe6"), HORIZONTAL_ALIGNMENT_CENTER, 5)

func _gear_portrait(parent: Control, item: Dictionary, x: float, y: float, side: float) -> Control:
	var tile := _tier(parent, item, x, y, side)
	_art(tile, "folio_mark", -2, -2, 38, 38)
	_art(tile, "folio_" + item.kind, 2, 2, 30, 30)
	if item.rare:
		_text(tile, "S", 0, side-50, 34, 50, 34, GOLD)
	var grade: String = item.get("grade", "")
	if "+" in grade:
		_text(tile, "+" + grade.get_slice("+", 1), side-54, side-46, 50, 42, 27)
	return tile

func _identity(body: Control, item: Dictionary, level: int, receipt: Dictionary) -> void:
	var box := _block(body, 145)
	var tile := _gear_portrait(box, item, 0, 2, 132)
	if not receipt.is_empty():
		_celebrate(tile)
		_glint(box, 5, 10, 0.11)
		_glint(box, 98, 95, 0.43)
	var worn := item.get("slot") != null
	var type: String = _slot_name(item.slot) if worn else {"weapon":"무기","armor":"갑옷","ring":"반지","charm":"장신구"}[item.kind]
	if item.kind == "weapon":
		type += " · " + WEAPON_TYPE[rack.ITEMS[item.id][1]]
	var slot_value := "%d / %d" % [level, rack.LIMIT] if worn else "적용 전"
	_tint(box, 153, 10, 266, 43, Color("#342129"))
	_icon(box, "weapon_swords", 143, 6, 54, 54)
	_print_on(box, "내 전투력", 201, 10, 111, 43, 27, PALE)
	_print_on(box, _short(profile.combat_power()), 315, 8, 94, 46, 28, WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	if item.rare:
		_print_on(box, "S 계열", 430, 8, 93, 44, 27, AMETHYST)
	for i in 2:
		var x := 150 + 179 * i
		_tint(box, x, 61, 169, 75)
		_print_on(box, ["슬롯 레벨", "종류"][i], x+9, 60, 152, 38, 27, BROWN)
		_print_on(box, [slot_value, type][i], x+5, 98, 156, 38, 27, BROWN, HORIZONTAL_ALIGNMENT_RIGHT)
	if item.get("step", 0) > 0:
		var undo := _hit(box, 501, 41, 104, 100, _forge.bind(item.uid, true), "합성 되돌리기")
		_art(undo, "folio_undo", 20, 0, 64, 64)
		_print_on(undo, "되돌리기", 0, 62, 104, 38, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)

func _attributes(body: Control, item: Dictionary, level: int, receipt: Dictionary) -> void:
	var value: Vector3i = rack.contribution(item.uid, level) if item.has("uid") else rack.BASE[item.kind]
	var rows := 2 if item.kind in ["ring","charm"] else 1
	var info := _block(body, 50+44*rows)
	var status := "장착 중" if item.get("slot") != null else ("미장착" if item.has("uid") else "미리보기")
	if receipt.has("grade"):
		status = (receipt.grade + " → " + item.grade) if receipt.action != "upgrade" else ("Lv.%d → Lv.%d" % [receipt.level,level])
	_band(info, receipt.get("title", "기본 능력치"), status)
	var previous: Vector3i = receipt.get("stats", Vector3i.ZERO)
	var y := 42
	for i in 3:
		if not value[i]: continue
		_tint(info, 0, y, 596, 44, PALE if y == 42 else TINT)
		_print_on(info, ["공격력","방어력","체력"][i], 17, y, 98, 44)
		var color := Color("#ffac87") if previous[i] > value[i] else Color("#c9fa5d")
		_text(info, "+%d" % value[i], 120, y, 152, 44, 29, color, HORIZONTAL_ALIGNMENT_LEFT, 4)
		if previous[i]:
			_print_on(info, "변경 전  +%d" % previous[i], 288, y, 292, 44, 27, BROWN, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 44

# Hangul can break on every syllable. Prefer punctuation, then a balanced
# space when the actual font measurement needs two lines.
func _effect_lines(value: String, width: int, pts: int) -> String:
	if face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pts).x <= width:
		return value
	var best := INF
	var result := value
	for i in value.length():
		if value[i] != " ": continue
		var left := value.left(i)
		var right := value.substr(i+1)
		var a := face.get_string_size(left, HORIZONTAL_ALIGNMENT_LEFT, -1, pts).x
		var b := face.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, pts).x
		var score := absf(a-b) - (width if left.ends_with(".") else 0)
		if maxf(a,b) <= width and score < best:
			best = score
			result = left + "\n" + right
	return result

func _ability(body: Control, item: Dictionary) -> void:
	var info := _block(body, 181)
	var stacked: bool = item.get("slot") != null and rack.equipped.values().count(item.id) > 1
	var note := "장착 시 적용" if item.has("uid") else "체험 시 효과만 적용"
	_band(info, "장비 스킬", "효과 2중첩" if stacked else note)
	_tint(info, 0, 42, 596, 132, PALE)
	var color := COPPER if item.get("step", 0) >= rack.LEGEND else AMETHYST
	var span := ceili(face.get_string_size(item.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x) + 3
	_print_on(info, item.name, 14, 42, span, 45, 28, color)
	var x := 32 + span
	_tint(info, x, 47, 134, 37, Color("#d64445"))
	_print_on(info, "고유 효과", x, 45, 134, 40, 27, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var line := _print_on(info, _effect_lines(item.effect, 564, 27), 14, 87, 568, 85, 27)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var bonuses := _block(body, 94)
	var unlocked: bool = item.get("step", 0) >= rack.LEGEND
	for i in 2:
		var y := 47*i
		var stat: Vector3i = rack.BASE[item.kind] if i else rack.STEP[item.kind]
		var caption := "합성 단계당" if not i else ("전설 적용됨" if unlocked else "전설 해금 시")
		_tint(bonuses, 0, y, 596, 47, TINT if i else PALE)
		_art(bonuses, "folio_gem" if not i or unlocked else "folio_lock", 10, y+6, 34, 34)
		var ink := AMETHYST if not i else (COPPER if unlocked else Color("#785746"))
		_print_on(bonuses, caption, 54, y+1, 166, 44, 27, ink)
		_print_on(bonuses, _stats(stat), 227, y+1, 355, 44, 27, ink)

func _links(body: Control, item: Dictionary) -> void:
	var partners := _partners(item.id)
	var row := _block(body, 116)
	if partners.is_empty():
		_tint(row, 0, 0, 596, 106, PALE)
		_print_on(row, "슬롯 강화  ·  레벨당  " + _stats(rack.STEP[item.kind]), 15, 3, 567, 47, 27, BROWN)
		_print_on(row, "장비를 교체해도 슬롯 레벨은 유지됩니다", 15, 51, 567, 44, 27, BROWN)
		return
	_print_on(row, "추천 조합", 9, 0, 202, 40, 27, BROWN)
	if partners.any(func(link: Array) -> bool: return link[3]):
		_print_on(row, "장착 중", 405, 0, 175, 40, 27, Color("#226035"), HORIZONTAL_ALIGNMENT_RIGHT)
	var step := 596.0 / partners.size()
	for i in partners.size():
		var link: Array = partners[i]
		var x := i*step
		var ink := Color("#216042") if link[3] else PAPER_INK
		_tint(row, x, 40, step-4, 76, Color("#caf2bc") if link[3] else TINT)
		_icon(row, rack.item(link[0]).icon, x+4, 50, 52, 52)
		if link[3]: _art(row, "tick", x+23, 80, 35, 32)
		_print_on(row, link[1], x+59, 40, step-62, 38, 27, ink)
		_print_on(row, link[2], x+59, 78, step-62, 38, 27, ink)

func _detail(item: Dictionary, source: Callable, receipt := {}) -> void:
	var level: int = rack.levels.get(item.get("slot"), 0)
	var body := _sheet(item, source)
	_identity(body, item, level, receipt)
	_attributes(body, item, level, receipt)
	_ability(body, item)
	_links(body, item)
	_tint(refs.popup_footer, 0, 0, 596, 58, Color("#ead0b1"))

func _preview(id: String, focus := "") -> void:
	var item: Dictionary = rack.item(id)
	_detail(item, _preview.bind(id, focus))
	var footer: Control = refs.popup_footer
	var index: int = rack.family(id)
	var amount: int = rack.boxes[index]
	_icon(footer, rack.BOXES[index], 8, 3, 56, 52)
	_print_on(footer, "S 선택 상자" if item.rare else "장비 선택 상자", 70, 4, 173, 49, 27)
	_text(footer, "%d / 1" % amount, 245, 3, 117, 49, 28, Color("#d1ff72" if amount else "#ff8983"), HORIZONTAL_ALIGNMENT_CENTER, 4)
	_print_on(footer, "체험은 보상 없음", 371, 4, 210, 49, 27, BROWN, HORIZONTAL_ALIGNMENT_RIGHT)
	_sheet_button("목록", 0, 3, _open_box.bind(index, focus))
	_sheet_button("체험", 1, 3, _try.bind(item))
	var action := _change.bind("choose",id,0,rack.revision) if amount > 0 else Callable()
	_sheet_button("1개로 획득" if amount else "상자 부족", 2, 3, action, true, "상자 1개로 획득" if amount else "")

func _try(item: Dictionary) -> void:
	var gear: Dictionary = rack.equipped.duplicate()
	var slot: String = item.kind
	if slot in ["ring","charm"]:
		slot += "_2" if gear.has(slot+"_1") and not gear.has(slot+"_2") else "_1"
	gear[slot] = item.id
	gear_trial_requested.emit(gear)

func _stats(value: Vector3i) -> String:
	var parts := PackedStringArray()
	for i in 3:
		if value[i]: parts.append(["공격","방어","체력"][i] + " +%d" % value[i])
	return "  ".join(parts)

func _slot_name(slot: String) -> String:
	return SLOT_DATA[rack.SLOTS.find(slot)].name

func _owned(uid: int, receipt := {}) -> void:
	var entry: Dictionary = rack.describe(uid)
	_detail(entry, _owned.bind(uid, receipt), receipt)
	var footer: Control = refs.popup_footer
	if entry.slot != null:
		var slot: String = entry.slot
		if rack.levels[slot] < rack.LIMIT:
			_price_strip(slot)
		else:
			_print_on(footer, "슬롯 최고 레벨", 0, 3, 596, 51, 28, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
		var removable := slot != "weapon"
		_sheet_button("해제" if removable else "장착 중", 0, 3, _change.bind("remove",slot,uid,rack.revision) if removable else Callable())
		_sheet_button("합성", 1, 3, _forge.bind(uid, false), true)
		_sheet_button("슬롯 강화", 2, 3, _upgrade.bind(uid), true)
		return
	var slots := [entry.kind]
	if entry.kind in ["ring","charm"]: slots = [entry.kind+"_1",entry.kind+"_2"]
	var hint := "장착할 슬롯을 선택하세요" if slots.size() == 2 else "장착 전에 능력치를 비교할 수 있어요"
	_print_on(footer, hint, 0, 4, 596, 50, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	for i in slots.size():
		var slot: String = slots[i]
		var verb := "교체" if rack.worn.has(slot) else "장착"
		_sheet_button(_slot_name(slot)+" "+verb, i, slots.size()+1, _compare.bind(slot,uid))
	_sheet_button("합성", slots.size(), slots.size()+1, _forge.bind(uid, false), true)

func _price_strip(slot: String) -> void:
	var footer: Control = refs.popup_footer
	var cost: Vector2i = rack.price(slot)
	_print_on(footer, "강화", 15, 4, 74, 50)
	for i in 2:
		var x := 93 + 265*i
		var have: int = [profile.gold, profile.parts][i]
		_icon(footer, ["currency_coin","currency_parts"][i], x, 5, 47, 47)
		var ink := Color("#28561c" if have >= cost[i] else "#b12225")
		_print_on(footer, "%s / %s" % [_short(have),_num(cost[i])], x+53, 5, 205 if not i else 178, 48, 27, ink)

func _compare(slot: String, uid: int) -> void:
	var before: int = rack.worn.get(slot, 0)
	var level: int = rack.levels[slot]
	var entry: Dictionary = rack.describe(uid)
	var body := _sheet(entry, _compare.bind(slot, uid), _slot_name(slot) + " 교체" if before else _slot_name(slot) + " 장착", "Lv.%d" % level, 522)
	for current in [before, uid]:
		var row := _block(body, 261)
		var piece: Dictionary = rack.describe(current) if current else {}
		var caption := ""
		if current:
			caption = ("S 계열   " if piece.rare else "") + piece.grade
		_band(row, "장착 후" if current == uid else "현재", caption)
		_tint(row, 0, 42, 596, 209, PALE if current == uid else TINT)
		if not current:
			_print_on(row, "빈 슬롯", 0, 104, 596, 66, 34, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
			continue
		_gear_portrait(row, piece, 12, 53, 113)
		_print_on(row, piece.name, 141, 49, 439, 53, 33)
		_print_on(row, _stats(rack.contribution(current, level)), 141, 103, 439, 51, 29, Color("#23633a"))
		_print_on(row, _effect_lines(piece.effect, 562, 27), 16, 164, 564, 84, 27)
	var duplicate: bool = entry.id in rack.equipped.values() and rack.equipped.get(slot) != entry.id
	var tip := "같은 장비의 능력치와 효과가 중첩됩니다" if duplicate else "교체해도 슬롯 레벨은 유지됩니다"
	_confirm(uid, "장착", _change.bind("equip", slot, uid, rack.revision), tip)

func _confirm(uid: int, label: String, callback: Callable, tip: String, price_slot := "") -> void:
	var footer: Control = refs.popup_footer
	_tint(footer, 0, 0, 596, 58, TINT)
	if not price_slot.is_empty():
		_price_strip(price_slot)
	else:
		_print_on(footer, tip, 4, 3, 588, 52, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	_sheet_button("돌아가기", 0, 2, _owned.bind(uid))
	_sheet_button(label, 1, 2, callback, true)

func _step_preview(body: Control, entry: Dictionary, level: int, step: int, next_level: int) -> void:
	var top := _block(body, 238)
	var fusion: bool = step != entry.step
	for i in 2:
		var x := i * 302
		var rank: int = entry.step if not i else step
		var piece := entry.duplicate()
		piece.rarity = "전설" if rank >= rack.LEGEND else "영웅"
		piece.grade = rack.STEPS[rank]
		_tint(top, x, 0, 294, 230, TINT if not i else PALE)
		_gear_portrait(top, piece, x+70, 12, 154)
		var caption: String = piece.grade if fusion else "Lv.%d" % (next_level if i else level)
		_print_on(top, caption, x, 172, 294, 50, 31, BROWN if not i else Color("#206b36"), HORIZONTAL_ALIGNMENT_CENTER)
	_art(top, "arrow", 270, 74, 56, 72).flip_h = true
	var info := _block(body, 166)
	_band(info, "능력치 변화", entry.name)
	for i in 2:
		var y := 42 + 57*i
		var rank: int = step if i else entry.step
		var value: Vector3i = rack.contribution(entry.uid, next_level if i else level, rank)
		_tint(info, 0, y, 596, 57, PALE if i else TINT)
		_print_on(info, "변경 후" if i else "현재", 16, y, 154, 56, 28)
		var ink := PAPER_INK if not i else (COPPER if step < entry.step else Color("#226c32"))
		_print_on(info, _stats(value), 175, y, 403, 56, 30, ink, HORIZONTAL_ALIGNMENT_RIGHT)

func _upgrade(uid: int) -> void:
	var entry: Dictionary = rack.describe(uid)
	var slot: String = entry.slot
	var level: int = rack.levels[slot]
	var body := _sheet(entry, _upgrade.bind(uid), _slot_name(slot) + " 슬롯 강화", "", 404)
	var at_max: bool = level >= rack.LIMIT
	_step_preview(body, entry, level, entry.step, mini(level+1, rack.LIMIT))
	var cost: Vector2i = rack.price(slot)
	var can: bool = not at_max and profile.gold >= cost.x and profile.parts >= cost.y
	var label := "최고 레벨" if at_max else ("슬롯 강화" if can else "재화 부족")
	_confirm(uid, label, _change.bind("upgrade", slot, uid, rack.revision) if can else Callable(), "슬롯 최고 레벨입니다", "" if at_max else slot)

func _forge(uid: int, undo: bool) -> void:
	var entry: Dictionary = rack.describe(uid)
	var step: int = entry.step
	var next := step + (-1 if undo else 1)
	var label := "합성 되돌리기" if undo else "장비 합성"
	var body := _sheet(entry, _forge.bind(uid, undo), label, "", 492)
	var level: int = rack.levels.get(entry.slot, 0)
	var at_max: bool = next >= rack.STEPS.size()
	_step_preview(body, entry, level, step if at_max else next, level)
	var info := _block(body, 88)
	if at_max:
		_print_on(info, "최고 합성 단계", 0, 8, 596, 69, 30, COPPER, HORIZONTAL_ALIGNMENT_CENTER)
		_confirm(uid, "합성 완료", Callable(), "더 이상 합성할 수 없습니다")
		return
	var required: int = rack.ingredient(mini(step, next))
	var part := entry.duplicate()
	part.rarity = "전설" if required >= rack.LEGEND else "영웅"
	_tier(info, part, 8, 0, 76)
	_print_on(info, "반환" if undo else "소모", 98, 10, 84, 55, 28, BROWN)
	_print_on(info, entry.name + "  " + rack.STEPS[required] + "  1개", 185, 10, 398, 55, 27, PAPER_INK, HORIZONTAL_ALIGNMENT_RIGHT)
	var ready: bool = undo or rack.material(uid) != 0
	var hint := "장착하지 않은 동일 장비가 필요합니다" if not ready else ("재료를 돌려받습니다" if undo else "장착 중인 장비는 재료로 쓰지 않아요")
	_confirm(uid, label if ready else "재료 부족", _change.bind("split" if undo else "fuse", "", uid, rack.revision) if ready else Callable(), hint)

func _change(action: String, key: String, uid: int, expected: int) -> void:
	var receipt := {}
	if action == "choose":
		receipt = {"action":action, "title":"장비 획득"}
	elif action in ["fuse","split","upgrade"] and rack.pieces.has(uid):
		var previous: Dictionary = rack.describe(uid)
		var level: int = rack.levels.get(previous.slot, 0)
		var title: String = {"fuse":"합성 성공","split":"재료 반환","upgrade":"슬롯 강화 성공"}[action]
		receipt = {"action":action, "title":title, "level":level, "grade":previous.grade,
			"stats":rack.contribution(uid, level)}
	if not profile.change_gear(action,key,uid,expected):
		show_notice("저장 상태를 확인해 주세요")
		return
	_close_popup()
	if action == "choose": inventory_filter = "전체"
	_rebuild()
	if not receipt.is_empty():
		_owned(rack.serial if action == "choose" else uid, receipt)
	else:
		show_notice("장착 완료" if action == "equip" else "장착 해제")
