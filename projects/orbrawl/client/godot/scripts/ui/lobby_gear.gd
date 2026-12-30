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
const PAIR_HEIGHT := 132

var inventory_filter := "전체"
var family := 0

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
	family = index
	var title := "S 선택 상자" if family else "장비 선택 상자"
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
			var b := _hit(grid,x,134*(line + floori(float(i)/columns)),step-2,132,_preview.bind(item.id),item.name)
			_tier(b,item,step/2-49,0,96)
			if item.rare: _text(b,"S",step/2-55,0,32,38,26,GOLD)
			if rack.equipped.values().has(item.id): _art(b,"tick",step/2+13,54,40,40)
			_text(b,item.name,0,90,step-2,41,26)
			refs.choices[item.id] = b
		line += ceili(float(ids.size())/columns)
	var guide := _block(body,55)
	_text(guide,"장비를 눌러 효과를 확인하고 체험하세요",0,0,608,51,28,MINT)
	for i in 2:
		_key(refs.popup_footer,["일반 계열","S 계열"][i],"sun" if i == index else "slate",i*308,4,299,94,_open_box.bind(i))

func _headline(body: Control, item: Dictionary, subtitle: String) -> void:
	var head := _block(body, 190)
	_art(head, "halo", 4, 0, 203, 189)
	_tier(head, item, 25, 12, 164)
	var color: Color = RANK_COLOR[item.rarity]
	var grade: String = ("S 계열   " if item.rare else "") + item.get("grade","에픽")
	_text(head,grade,223,21,380,67,36,color,HORIZONTAL_ALIGNMENT_LEFT)
	_text(head,subtitle,223,92,380,66,29,MINT,HORIZONTAL_ALIGNMENT_LEFT)
	_effect(body, item)

func _effect(body: Control, item: Dictionary) -> void:
	var info := _block(body, 179)
	_plate(info, "paper", 0, 0, 608, 179)
	_text(info, "고유 효과", 27, 13, 554, 50, 30, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
	_text(info, item.effect, 27, 65, 554, 95, 28, INK, HORIZONTAL_ALIGNMENT_LEFT, 0).autowrap_mode = TextServer.AUTOWRAP_WORD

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

func _pair_row(body: Control, partners: Array) -> void:
	if partners.is_empty(): return
	var row := _block(body, PAIR_HEIGHT-12)
	var step := 608.0 / partners.size()
	var ready := partners.any(func(p: Array) -> bool: return p[3])
	_text(row, "추천 조합", 10, 0, 225, 44, 29, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	if ready:
		_art(row, "tick", 454, 5, 36, 33)
		_text(row, "장착 중", 490, 0, 107, 44, 26, MINT, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in partners.size():
		var link: Array = partners[i]
		var x := step*i + (step-202)*0.5
		_icon(row, rack.item(link[0]).icon, x, 52, 61, 61)
		if link[3]: _art(row, "tick", x+32, 85, 34, 31)
		_text(row, link[1], x+64, 39, 138, 43, 26, MINT if link[3] else WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		_text(row, link[2], x+64, 79, 138, 41, 25, SOFT, HORIZONTAL_ALIGNMENT_LEFT)

func _preview(id: String) -> void:
	var item: Dictionary = rack.item(id)
	var partners := _partners(id)
	var body := _dialog(item.name, 570 if partners.is_empty() else 570+PAIR_HEIGHT, _preview.bind(id))
	_headline(body, item, _stats(rack.BASE[item.kind]))
	_pair_row(body, partners)
	var note := _block(body,160)
	var box: String = "S 선택 상자" if item.rare else "장비 선택 상자"
	var amount: int = rack.boxes[rack.family(id)]
	_key(note,"목록","slate",0,1,149,90,_open_box.bind(family),27)
	_text(note,"%s  %d개 보유" % [box,amount],151,13,455,54,29,GOLD)
	_text(note,"체험은 고유 효과만 바뀌며 보상이 없어요",0,99,608,55,28,SOFT)
	_key(refs.popup_footer, "체험", "sky", 1,4,211,94,_try.bind(item))
	var action := _change.bind("choose",id,0,rack.revision) if amount > 0 else Callable()
	_key(refs.popup_footer,"상자 1개로 획득" if amount else "상자 부족","sun" if amount else "slate",224,4,383,94,action)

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

func _prize(body: Control, entry: Dictionary, level: int, receipt: Dictionary) -> void:
	var head := _block(body, 274)
	_art(head, "prism", 0, 0, 608, 274)
	_celebrate(_tier(head, entry, 42, 39, 184))
	_glint(head, 51, 35, 0.11)
	_glint(head, 189, 181, 0.43)
	_text(head, entry.name, 236, 14, 334, 70, 39, GOLD)
	var grade: String = ("S 계열   " if entry.rare else "") + entry.grade
	if receipt.action == "upgrade":
		grade = "슬롯  Lv.%d  →  Lv.%d" % [receipt.level, level]
	elif receipt.has("grade"):
		grade = receipt.grade + "  →  " + entry.grade
	_text(head, grade, 236, 81, 334, 53, 29, RANK_COLOR[entry.rarity])
	var stats := _stats(rack.contribution(entry.uid, level))
	if receipt.has("stats"):
		_text(head, receipt.stats, 230, 145, 354, 48, 27, SOFT)
		var after := Color("#ffb59e") if receipt.action == "split" else MINT
		_text(head, stats, 230, 192, 354, 59, 32, after)
	else:
		_text(head, stats, 230, 160, 354, 72, 34, MINT)
	_effect(body, entry)

func _owned(uid: int, receipt := {}) -> void:
	var entry: Dictionary = rack.describe(uid)
	var worn := entry.slot != null
	var title: String = receipt.get("title", entry.name)
	var partners := _partners(entry.id)
	var size_y := 690 if receipt.is_empty() else 756
	if not partners.is_empty(): size_y += PAIR_HEIGHT
	var body := _dialog(title, size_y, _owned.bind(uid, receipt))
	var level: int = rack.levels[entry.slot] if worn else 0
	if receipt.is_empty():
		_headline(body, entry, _stats(rack.contribution(uid, level)))
	else:
		_prize(body, entry, level, receipt)
	_pair_row(body, partners)
	var sub := _block(body, 139)
	var label := _slot_name(entry.slot) + "   Lv.%d" % level if worn else "미장착  ·  슬롯 레벨 적용 전"
	if worn and entry.kind in ["ring","charm"] and rack.equipped.values().count(entry.id)>1:
		label += "   ·   효과 2중첩"
	_text(sub,label,0,4,608,54,31,GOLD)
	var legend_bonus := "전설 해금" if entry.step >= rack.LEGEND else "전설 도달 시"
	_text(sub,legend_bonus + "    " + _stats(rack.BASE[entry.kind]),0,67,608,51,28,MINT if entry.step >= rack.LEGEND else SOFT)
	var actions := _block(body, 109)
	var can_split: bool = entry.step > 0
	_key(actions,"합성","sky",0,6,295,94,_forge.bind(uid,false))
	_key(actions,"합성 되돌리기","sky" if can_split else "slate",306,6,302,94,_forge.bind(uid,true) if can_split else Callable(),28)
	if worn:
		var removable: bool = entry.slot != "weapon"
		_key(refs.popup_footer,"해제" if removable else "장착 중","slate",0,4,216,94,_change.bind("remove",entry.slot,uid,rack.revision) if removable else Callable())
		_key(refs.popup_footer,"슬롯 강화","sun",226,4,382,94,_upgrade.bind(uid))
	else:
		var slots := [entry.kind]
		if entry.kind in ["ring","charm"]: slots = [entry.kind+"_1",entry.kind+"_2"]
		var w := 608.0/slots.size()
		for i in slots.size():
			var slot: String = slots[i]
			var verb := "교체" if rack.worn.has(slot) else "장착"
			_key(refs.popup_footer,_slot_name(slot)+" "+verb,"sun",w*i,4,w-5,94,_compare.bind(slot,uid))

func _compare(slot: String, uid: int) -> void:
	var before: int = rack.worn.get(slot,0)
	var level: int = rack.levels[slot]
	var body := _dialog(_slot_name(slot) + "   Lv.%d" % level, 529, _compare.bind(slot,uid))
	for current in [before,uid]:
		var row := _block(body,203)
		_plate(row,"paper",0,0,608,203)
		if not current:
			_text(row,"빈 슬롯",0,66,608,72,34,BROWN,HORIZONTAL_ALIGNMENT_CENTER,0)
			continue
		var piece: Dictionary = rack.describe(current)
		_tier(row,piece,23,22,159)
		_text(row, "장착 후" if current == uid else "현재",202,11,360,48,27,BROWN,HORIZONTAL_ALIGNMENT_LEFT,0)
		_text(row,piece.name + "  ·  " + piece.grade,202,62,397,61,29,INK,HORIZONTAL_ALIGNMENT_LEFT,0)
		_text(row,_stats(rack.contribution(current,level)),202,125,387,54,28,INK,HORIZONTAL_ALIGNMENT_LEFT,0)
	var row := _block(body,79)
	var id: String = rack.pieces[uid].id
	var duplicate: bool = id in rack.equipped.values() and rack.equipped.get(slot) != id
	var tip := "같은 장비의 능력치와 효과가 중첩됩니다" if duplicate else "교체해도 슬롯 강화는 유지됩니다"
	_text(row,tip,0,5,608,65,29,GOLD if duplicate else MINT)
	_confirm(uid,"장착",_change.bind("equip",slot,uid,rack.revision))

func _confirm(uid: int, label: String, callback: Callable) -> void:
	_key(refs.popup_footer,"돌아가기","sky",0,4,238,94,_owned.bind(uid))
	_key(refs.popup_footer,label,"sun" if callback.is_valid() else "slate",250,4,358,94,callback)

func _upgrade(uid: int) -> void:
	var entry: Dictionary = rack.describe(uid)
	var slot: String = entry.slot
	var level: int = rack.levels[slot]
	var body := _dialog(_slot_name(slot) + " 슬롯 강화",584,_upgrade.bind(uid))
	var top := _block(body,196)
	_tier(top,entry,34,12,169)
	var at_max: bool = level >= rack.LIMIT
	_text(top,entry.name,211,22,380,63,37,GOLD)
	_text(top,"Lv.%d   >   Lv.%d" % [level,level+1] if not at_max else "최고 레벨",211,99,380,52,31,MINT)
	var row := _block(body,249)
	_plate(row,"paper",0,0,608,249)
	_paper_line(row,"현재",_stats(rack.contribution(uid,level)),24)
	if not at_max: _paper_line(row,"강화 후",_stats(rack.contribution(uid,level+1)),96)
	_paper_line(row,"보유 재료",_num(profile.parts),166)
	var cost: Vector2i = rack.price(slot)
	var pay := _block(body,86)
	if not at_max: _cost_row(pay,cost)
	var can: bool = not at_max and profile.gold >= cost.x and profile.parts >= cost.y
	var label := "최고 레벨" if at_max else ("슬롯 강화" if can else "재화 부족")
	_confirm(uid,label,_change.bind("upgrade",slot,uid,rack.revision) if can else Callable())

func _cost_row(pay: Control, cost: Vector2i) -> void:
	_text(pay,"필요",14,13,113,58,30,SOFT)
	for i in 2:
		var x := 138 + i*240
		_icon(pay,["currency_coin","currency_parts"][i],x,9,62,61)
		var enough: bool = [profile.gold,profile.parts][i] >= cost[i]
		_text(pay,_num(cost[i]),x+69,8,142,65,32,GOLD if enough else Color("#ff868c"),HORIZONTAL_ALIGNMENT_LEFT)

func _forge(uid: int, undo: bool) -> void:
	var entry: Dictionary = rack.describe(uid)
	var step: int = entry.step
	var next: int = step + (-1 if undo else 1)
	var label := "합성 되돌리기" if undo else "장비 합성"
	var body := _dialog(label,566,_forge.bind(uid,undo))
	if next >= rack.STEPS.size():
		_headline(body,entry,"최고 합성 단계")
		_close_action()
		return
	var top := _block(body, 273)
	var level: int = rack.levels[entry.slot] if entry.slot != null else 0
	for i in 2:
		var x := i * 315
		var grade: int = [step,next][i]
		var item := entry.duplicate()
		item.rarity = "전설" if grade >= rack.LEGEND else "영웅"
		_art(top,"halo",x+12,4,268,207)
		_tier(top,item,x+61,18,171)
		_text(top,rack.STEPS[grade],x,196,293,62,33,MINT if i else WHITE)
	var info := _block(body, 180)
	_plate(info,"paper",0,0,608,180)
	var required: int = rack.ingredient(mini(step,next))
	_paper_line(info,"반환" if undo else "소모",entry.name + "  " + rack.STEPS[required] + "  1개",21)
	_paper_line(info,"변경 후",_stats(rack.contribution(uid,level,next)),99)
	var ready: bool = undo or rack.material(uid) != 0
	var note := _block(body,75)
	var hint := "장착하지 않은 동일 장비가 필요합니다" if not ready else ("재료를 돌려받습니다" if undo else "장착 중인 장비는 재료로 쓰지 않아요")
	_text(note,hint,0,6,608,57,28,MINT if ready else GOLD)
	_confirm(uid,label if ready else "재료 부족",_change.bind("split" if undo else "fuse","",uid,rack.revision) if ready else Callable())

func _change(action: String, key: String, uid: int, expected: int) -> void:
	var receipt := {}
	if action == "choose":
		receipt = {"action":action, "title":"장비 획득"}
	elif action in ["fuse","split","upgrade"] and rack.pieces.has(uid):
		var previous: Dictionary = rack.describe(uid)
		var level: int = rack.levels.get(previous.slot, 0)
		var title: String = {"fuse":"합성 성공","split":"재료 반환","upgrade":"슬롯 강화 성공"}[action]
		receipt = {"action":action, "title":title, "level":level, "grade":previous.grade,
			"stats":_stats(rack.contribution(uid, level))}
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
