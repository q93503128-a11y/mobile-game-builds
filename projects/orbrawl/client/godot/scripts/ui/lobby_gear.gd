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

const CATEGORY := {"weapon":"무기", "armor":"방어구", "ring":"장신구", "charm":"장신구"}
const COLS := 5
const CELL := 130
const GAP := 10
const RAIL := 92

var inventory_filter := "전체"
var sort_by_grade := true

func _populate() -> void:
	if rack: catalog = rack.catalog()
	# The loadout and command bar stay put. Only the bag moves.
	var stage_h := clampf(roundf(content.size.y * 0.488),508,670)
	var stage := _area(content,0,0,720,stage_h)
	refs.gear_slots_panel = stage
	_art(stage,UI+"backgrounds/armory.png",0,0,720,stage_h).stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(stage,"gear_paper",0,0,720,stage_h)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",0)
	_place(stage,row,24,12,672,stage_h-184)
	refs.gear_slot_row = row
	refs.gear_slots = {}
	refs.gear_left_slots = _column(row,[0,2,4])
	var center := _area(row,0,0,396,row.size.y)
	center.size_flags_horizontal = SIZE_EXPAND_FILL
	refs.gear_right_slots = _column(row,[1,3,5])
	_loadout(center)
	_vitals(stage,stage_h-168)
	_shortcuts(stage,stage_h-109)
	var rail := _area(content,0,stage_h,720,RAIL)
	_art(rail,"stash",0,0,720,RAIL)
	refs.gear_order = _command(rail,12,"장비 정렬과 분류",_order_dialog)
	refs.order_label = _text(refs.gear_order,"",1,19,174,48,29)
	refs.inventory_title = _text(rail,"",191,12,338,65,35)
	refs.merge = _command(rail,532,"합성할 장비 선택",_picker.bind(false) if rack else Callable())
	_text(refs.merge,"합성",0,17,176,50,31)
	scroll.position.y = stage_h + RAIL
	scroll.size.y = content.size.y - scroll.position.y
	_inventory()

func _loadout(center: Control) -> void:
	var ground := center.size.y * 0.74
	var width := minf(382, ground * 1.42)
	refs.gear_hero = _float_orb(center, 198, ground, width, false)
	refs.cast_button = _hit(center,10, 0, 376, center.size.y - 70,_open_cast,"캐릭터 선택")
	_art(center,"crest",99, center.size.y-68, 198, 64)
	_text(center,_short(profile.combat_power()),158, center.size.y-64, 119, 49,31,GOLD)

func _vitals(stage: Control, top: float) -> void:
	for i in STATS.size():
		var def: Array = STATS[i]
		var x := 52 + 212*i
		_art(stage,"statbed",x+13,top+8,179,42)
		_icon(stage,def[2],x,top,56,56)
		var stat := _text(stage,_short(roundi(profile.get(def[0]))),x+57,top+4,126,47,29)
		stat.accessibility_name = def[1] + " " + _num(roundi(profile.get(def[0])))

func _shortcuts(stage: Control, top: float) -> void:
	_art(stage,"belt",28,top+13,664,67)
	refs.box_buttons = []
	var labels := ["캐릭터","선택 상자","S 상자","강화","성장"]
	var icons := [CAST_ROOT+_chosen()+".png","reward_chest_purple","reward_chest_gold",KIT+"upgrade.svg","shortcut_growth"]
	var actions := [_open_cast,_open_box.bind(0),_open_box.bind(1),_picker.bind(true),_route("growth")]
	for i in labels.size():
		var b := _hit(stage,60+120*i,top,120,106,actions[i] if rack else Callable(),labels[i])
		_icon(b, icons[i], 27, 0, 66, 64)
		_text(b, labels[i], 0, 65, 120, 41, 27)
		if i in [1,2]:
			refs.box_buttons.append(b)
			if rack and rack.boxes[i-1] > 0:
				var count: int = rack.boxes[i-1]
				var badge_w := 43 if count < 10 else 64
				var badge := _area(b, 124-badge_w, -5, badge_w, 38)
				_art(badge, "pill", 0, 0, badge_w, 38)
				_text(badge, str(count) if count < 100 else "99+", 0, 0, badge_w, 38, 27, GOLD)
				b.accessibility_description = "%d개 보유" % rack.boxes[i-1]
		elif i == 3: refs.upgrade_picker = b

func _command(rail: Control, x: int, title: String, action: Callable) -> Button:
	var button := _hit(rail,x,0,176,RAIL,action,title)
	_art(button,"aqua",0,10,176,72)
	return button

func _column(row: HBoxContainer, indices: Array) -> VBoxContainer:
	var column := VBoxContainer.new()
	var side := minf(132,floorf((row.size.y-18)/3))
	column.add_theme_constant_override("separation",floori((row.size.y-side*3)*0.5))
	column.custom_minimum_size.x = 138
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(column)
	for index in indices:
		var slot: Dictionary = SLOT_DATA[index]
		var item: Dictionary = catalog.get("slots",{}).get(slot.id,{})
		var b := _hit(column,0,0,138,side,_item_detail.bind(slot,item),slot.name)
		b.custom_minimum_size = Vector2(138,side)
		refs.gear_slots[slot.id] = b
		var x := (138-side)/2
		if item.is_empty():
			_art(b, "pocket", x, 0, side, side)
			_art(b, "folio_" + slot.kind, x + side*0.20, side*0.20, side*0.60, side*0.60).self_modulate = Color("#bb8e5766")
			b.accessibility_description = "빈 슬롯"
		else:
			_piece(b,item,x,0,side,true)
			b.accessibility_description = item.name
	return column

func _piece(parent: Control, item: Dictionary, x: float, y: float, side: float, mounted := false) -> void:
	var tile := _tier(parent,item,x,y,side)
	var mark := floorf(side*0.29)
	_art(tile,"stamp_"+item.kind,0,0,mark,mark)
	if not rack: return
	if mounted:
		var tag := _area(tile, mark, 0, side-mark, 39)
		_text(tag, "Lv.%d" % rack.levels[item.slot], 0, 0, tag.size.x-2, 39, 27, WHITE, HORIZONTAL_ALIGNMENT_RIGHT, 5)
	elif item.slot != null:
		_art(tile,"tick",side-43,2,42,40)
	var edge := _area(tile, 0, side-43, side, 43)
	if item.rare:
		_text(edge, "S", 0, 0, 37, 43, 33, GOLD)
	var plus: int = item.step - rack.LEGEND if item.step >= rack.LEGEND else item.step
	if plus:
		_text(edge, "+%d" % plus, side-57, 1, 52, 41, 28, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)

func _inventory() -> void:
	_clear_children(canvas)
	var panel := _area(canvas,0,0,720,scroll.size.y)
	refs.gear_inventory_panel = panel
	var items: Array = catalog.get("inventory",[]).filter(func(item: Dictionary) -> bool:
		return inventory_filter=="전체" or CATEGORY[item.kind]==inventory_filter)
	if rack: items.sort_custom(_comes_first)
	refs.order_label.text = inventory_filter if inventory_filter!="전체" else ("등급순" if sort_by_grade else "최신순")
	refs.inventory_title.text = "보유 장비  %d" % items.size()
	# Fit whole rows on the common phone ratios without stretching the art.
	var lines := maxi(2, roundi((scroll.size.y-8) / (CELL+GAP)))
	var pitch := clampi(floori((scroll.size.y-8) / lines), 126, 148)
	var side := mini(CELL, pitch-GAP)
	var inset := (720 - COLS*(CELL+GAP)+GAP)/2.0
	var grid := GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation",GAP)
	grid.add_theme_constant_override("v_separation", pitch-side)
	_place(panel,grid,inset,8,720-inset*2,0)
	refs.inventory_grid = grid
	refs.inventory_item_buttons = []
	for item: Dictionary in items:
		var b := _hit(grid,0,0,CELL,side,_item_detail.bind({},item),item.name)
		b.custom_minimum_size = Vector2(CELL,side)
		if rack:
			b.set_meta("piece", item.uid)
			b.accessibility_description = item.grade + (" · 장착 중" if item.slot != null else "")
		_piece(b,item,(CELL-side)*0.5,0,side)
		if rack and item.slot == null: b.set_meta("available",item.kind)
		refs.inventory_item_buttons.append(b)
	var rows := ceili(float(items.size())/COLS)
	if items.is_empty():
		_text(panel, "조건에 맞는 장비가 없어요", 10, 55, 700, 63, 32, SOFT)
	panel.size.y = maxf(scroll.size.y,rows*pitch+8)
	_fit(panel.size.y)

func _comes_first(a: Dictionary, b: Dictionary) -> bool:
	if sort_by_grade:
		if a.step != b.step: return a.step > b.step
		if a.rare != b.rare: return a.rare
		if (a.slot == null) != (b.slot == null): return a.slot != null
	return a.uid > b.uid

func _order_dialog() -> void:
	var body := _folio("정렬과 분류", "보유 장비", _order_dialog, 438, false, true)
	var sort_row := _block(body, 164)
	_band(sort_row, "정렬", "")
	refs.sort_options = []
	for i in 2:
		var selected := sort_by_grade == (i == 0)
		var key := _key(sort_row, ["등급순","최신순"][i], "sun" if selected else "sky", i*302, 54, 294, 96, _filter.bind(inventory_filter,i == 0))
		refs.sort_options.append(key)
	var filters := _block(body, 266)
	_band(filters, "부위", "")
	refs.filters = {}
	for i in FILTERS.size():
		var label: String = FILTERS[i]
		var skin := "sun" if inventory_filter == label else "sky"
		refs.filters[label] = _key(filters, label, skin, (i%2)*302, 54+floori(i/2.0)*102, 294, 96, _filter.bind(label,sort_by_grade))
	_sheet_button("초기화", 0, 1, _filter.bind("전체", true))

func _filter(value: String, by_grade: bool) -> void:
	if is_instance_valid(popup): _close_popup()
	inventory_filter = value
	sort_by_grade = by_grade
	scroll.scroll_vertical = 0
	_inventory()

func _picker(strengthen: bool) -> void:
	var options := []
	for item: Dictionary in catalog.inventory:
		var available: bool = item.slot != null if strengthen else rack.material(item.uid) != 0
		if available:
			options.append(item)
	var title := "강화할 슬롯" if strengthen else "합성할 장비"
	var dense := options.size() >= 4
	var row_h := 110 if dense else 145
	var height_needed := clampi((0 if dense else 119) + options.size()*row_h, 264, 660)
	var body := _folio(title, "%d개" % options.size(), _picker.bind(strengthen), height_needed, false, not dense)
	refs.picker_rows = []
	var note := "장비를 바꿔도 슬롯 레벨은 유지됩니다" if strengthen else "같은 장비의 미장착품만 소모합니다"
	if options.is_empty():
		var empty := _block(body, 255)
		_icon(empty, KIT+"upgrade.svg", 252, 16, 92, 92)
		_print_on(empty, "합성 가능한 장비가 없어요", 0, 111, 596, 60, 33, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
		_print_on(empty, "같은 장비의 미장착 재료가 필요해요", 0, 174, 596, 52, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	elif dense:
		_tint(refs.popup_footer, 0, 0, 596, 59)
		_print_on(refs.popup_footer, note, 5, 2, 586, 54, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		var guide := _block(body, 119)
		_icon(guide, KIT+"upgrade.svg", 9, 3, 101, 101)
		_print_on(guide, "강화할 부위를 고르세요" if strengthen else "등급을 올릴 장비를 고르세요", 127, 0, 458, 52, 31)
		_print_on(guide, note, 127, 54, 464, 48, 27, BROWN)
	for item: Dictionary in options:
		_picker_row(body, item, strengthen, row_h)
	_sheet_button("목록으로", 0, 1, _close_popup)

func _picker_row(body: Control, item: Dictionary, strengthen: bool, row_h: int) -> void:
	var row := _block(body, row_h)
	var action := _upgrade.bind(item.uid) if strengthen else _forge.bind(item.uid,false)
	var location := _slot_name(item.slot) if item.slot != null else "미장착"
	var b := _hit(row, 0, 0, 596, row_h-6, action, item.name+" "+location)
	refs.picker_rows.append(b)
	_tint(b, 0, 0, 596, row_h-6, PALE if item.slot != null else TINT)
	var side := mini(row_h-16, 116)
	var tile := _tier(b, item, 10, (row_h-6-side)*0.5, side)
	_art(tile, "stamp_"+item.kind, 0, 0, 0.29*side, 0.29*side)
	var x := side + 27
	var y := floori((row_h-102)*0.5)
	var color := COPPER if item.step >= rack.LEGEND else AMETHYST
	var name_text: String = ("S · " if item.rare else "") + item.name
	_print_on(b, name_text, x, y, 366-x, 48, 30, PAPER_INK)
	_print_on(b, item.grade, 367, y, 157, 48, 27, color, HORIZONTAL_ALIGNMENT_RIGHT)
	var desc: String
	if strengthen:
		var level: int = rack.levels[item.slot]
		desc = "Lv.%d  →  Lv.%d" % [level,level+1] if level < rack.LIMIT else "최고 레벨"
	else:
		if item.slot != null: location += " 장착 중"
		desc = "%s 합성" % rack.STEPS[item.step+1]
	_print_on(b, location + "    " + desc, x, y+49, 534-x, 46, 27, BROWN)
	_art(b, "arrow", 539, y+20, 43, 55).flip_h = true

func _item_detail(slot: Dictionary, item: Dictionary) -> void:
	if rack:
		if item.is_empty():
			var filter_name: String = {"weapon":"무기", "armor":"방어구"}.get(slot.kind, "장신구")
			_filter(filter_name,sort_by_grade)
			for button: Button in refs.inventory_item_buttons:
				if button.get_meta("available","") == slot.kind:
					scroll.call_deferred("ensure_control_visible",button)
					return
			_open_box(0,slot.kind)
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

func browse_box(index: int, item_id: String) -> void:
	if not rack:
		return
	if item_id.is_empty():
		_open_box(index)
	elif rack.ITEMS.has(item_id) and rack.family(item_id) == index:
		_preview(item_id)

func _open_box(index: int, focus := "") -> void:
	var groups := {"weapon": [], "armor": [], "ring": [], "charm": []}
	for id in rack.ITEMS:
		if rack.family(id) == index:
			groups[rack.kind(id)].append(id)
	var kinds := groups.keys()
	if focus in kinds:
		kinds.erase(focus)
		kinds.push_front(focus)
	var rows := 0
	for kind in kinds:
		rows += ceili(groups[kind].size() / float(_columns_for(kind)))
	var pitch := clampf(floorf((height - 508) / maxi(1, rows)), 130, 149)
	var badge := "보유 %s개" % _short(rack.boxes[index])
	var body := _folio(_box_title(index), badge, _open_box.bind(index, focus), mini(floori(height) - 380, 125 + int(pitch * rows)), index == 1, true)
	var intro := _block(body, 74)
	_icon(intro, rack.BOXES[index], 12, 1, 86, 69)
	_print_on(intro, "%s 장비 1종 선택  ·  체험 가능" % rack.STEPS[0], 110, 6, 470, 61, 31)
	refs.choices = {}
	for kind in kinds:
		var ids: Array = groups[kind]
		var columns := _columns_for(kind)
		var step := 596.0 / columns
		for start in range(0, ids.size(), columns):
			var row := _block(body, pitch)
			_tint(row, 0, 1, 596, pitch-5, TINT if kind in ["weapon","ring"] else PALE)
			var end := mini(ids.size(), start + columns)
			for i in range(start, end):
				var item: Dictionary = rack.item(ids[i])
				var x := (i - start) * step
				var b := _hit(row, x, 0, step-1, pitch-4, _preview.bind(item.id, focus), item.name)
				var side := pitch - 45
				var left := (step-side) * 0.5
				_tier(b, item, left, 2, side)
				if rack.equipped.values().has(item.id):
					_art(b, "tick", left+side-36, side-35, 40, 38)
				_print_on(b, item.name, 1, side+1, step-3, 39, 27, PAPER_INK, HORIZONTAL_ALIGNMENT_CENTER)
				refs.choices[item.id] = b
	var hint := _block(body, 51)
	var source := _box_rooms(index) + " 돌파 또는 " + ("누적 강화 %d회" % rack.GOALS.back() if index else "누적 강화 보상")
	_print_on(hint, source, 0, 0, 596, 49, 27, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 2:
		_sheet_button(["일반 계열", "S 계열"][i], i, 2, _open_box.bind(i,focus), index == i)

func _columns_for(kind: String) -> int:
	return 3 if kind in ["weapon","armor"] else 4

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
const WEAPON_TYPE := {"sword":"검", "dagger":"단검", "hammer":"망치", "spear":"창", "bow":"활", "staff":"지팡이"}

func _sheet(item: Dictionary, source: Callable, title := "", badge := "", body_height := 674) -> VBoxContainer:
	var grade: String = item.get("grade", rack.STEPS[0]) if badge.is_empty() else badge
	return _folio(item.name if title.is_empty() else title, grade, source, body_height, item.get("step", 0) >= rack.LEGEND)

func _gear_portrait(parent: Control, item: Dictionary, x: float, y: float, side: float) -> Control:
	var tile := _tier(parent, item, x, y, side)
	_art(tile, "folio_mark", -2, -2, 38, 38)
	_art(tile, "folio_" + item.kind, 2, 2, 30, 30)
	# Family and fusion rank are printed on the sheet, outside the illustration.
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
	_print_on(footer, _box_title(index), 70, 4, 173, 49, 27)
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
	_band(info, "능력치 변화", ("S 계열   " if entry.rare else "") + entry.name)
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
