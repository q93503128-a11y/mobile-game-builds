extends Control
## Combat-only view. Anchored to the same safe area and canvas as the arena.
const Art := preload("res://scripts/combat/duel_art.gd")
const Sound := preload("res://scripts/combat/duel_audio.gd")
const Run := preload("res://scripts/run_director.gd")
const KIT := "res://assets/ui/atlas_rpg/"
const CURRENCY := "res://assets/home/capybara_review/icons/currency_"
const SOFT := Color("#d2d8ff")
const WARM := Color("#ff9985")
const Deck := preload("res://scripts/combat/arts_deck.gd")
const ACCENT := [Color("#87ffbc"),Art.CYAN,Color("#e3a8ff"),Art.GOLD]

var page := Control.new()
var host: Control
var ui_font := Art.typeface()
var refs := {}
var stage := 0
var mode: String
var half := 0.0
var expanded := false
var snapshot := {}
var options: Array
var account: Node
var room_count := 0

func mount(parent_ui: Control, view_mode: String) -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	host = parent_ui
	mode = view_mode
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE if mode == "field" else MOUSE_FILTER_STOP
	if mode != "field":
		if mode == "result":
			var sky := Art.Backdrop.new()
			sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			add_child(sky)
		var veil := ColorRect.new()
		veil.color = Color("#0d0b2bca") if mode != "result" else Color("#19134099")
		veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(veil)
	page.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(page)
	_layout()
	resized.connect(_layout)

func _layout() -> void:
	var rect := Art.safe_rect(size)
	if not rect.has_area():
		return
	var factor := Art.zoom(rect)
	half = rect.size.y / (2 * factor)
	page.position = Art.center(rect) - Vector2(360 * factor, 0)
	page.scale = Vector2.ONE * factor
	expanded = half > 714
	refs.clear()
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()
	match mode:
		"field": _hud()
		"pick": _pick()
		"result": _result()
		_: _pause()

func _place(node: Control, box: Rect2, parent: Control) -> void:
	node.position = box.position
	node.size = box.size
	node.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(node)

func _tex(key: String) -> Texture2D:
	if key.begins_with("@"):
		return load(KIT + key.substr(1) + ".svg")
	if key.begins_with("$"):
		return load(CURRENCY + key.substr(1) + ".png")
	return Art.sprite(key)

func _icon(key: String, box: Rect2, into: Control = page) -> TextureRect:
	var img := TextureRect.new()
	img.texture = _tex(key)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place(img, box, into)
	return img

func _surface(key: String, box: Rect2, edge: int = 28, into: Control = page) -> NinePatchRect:
	var panel := NinePatchRect.new()
	panel.texture = _tex(key)
	for side in 4:
		panel.set_patch_margin(side, edge)
	_place(panel, box, into)
	return panel

func _label(caption: String, box: Rect2, pixels: int, tint := Color.WHITE, into: Control = page, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", ui_font)
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_outline_color", Art.INK)
	label.add_theme_constant_override("outline_size", maxi(5, roundi(pixels * 0.18)))
	label.add_theme_constant_override("line_spacing", -4)
	_place(label, box, into)
	label.text = caption
	return label

func _action(caption: String, box: Rect2, handler: Callable, style: String) -> Button:
	var button := Button.new()
	button.flat = true
	button.accessibility_name = caption
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_place(button, box, page)
	button.mouse_filter = MOUSE_FILTER_STOP
	button.pivot_offset = box.size * 0.5
	if style == "pause":
		_icon("pause", Rect2(6, 6, 80, 80), button)
	elif style == "socket":
		_icon("socket",Rect2(Vector2.ONE*2,box.size-Vector2.ONE*4), button)
	elif style == "choice":
		_icon("choice", Rect2(Vector2.ZERO, box.size), button)
	else:
		_surface("@" + style, Rect2(Vector2.ZERO, box.size), 27, button)
		if style.begins_with("key_"):
			_label(caption, Rect2(Vector2(0,-6), box.size), 30 if box.size.x < 300 else 34, Color.WHITE, button)
	button.button_down.connect(func() -> void: button.scale = Vector2.ONE * 0.96)
	button.button_up.connect(func() -> void: button.scale = Vector2.ONE)
	if handler.is_valid():
		button.pressed.connect(handler)
	else:
		button.disabled = true
		button.modulate = Color("#aaaaca")
	return button

func _meter(box: Rect2, key: String) -> TextureProgressBar:
	_surface("@track", box, 12)
	var bar := TextureProgressBar.new()
	bar.texture_progress = _tex(key)
	bar.max_value = 1
	bar.step = 0.0
	bar.nine_patch_stretch = true
	_place(bar, box.grow(-6), page)
	return bar

func _clock(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]

func _hud() -> void:
	if snapshot.is_empty():
		return
	stage = snapshot.stage_index
	var extra := half - 620.0
	var top := -half + 8 + extra * 0.17
	_icon("banner", Rect2(145, top, 430, 94))
	_label("1-%s   %s" % [stage, snapshot.stage_title], Rect2(172, top + 6, 376, 62), 28 if stage >= 10 or snapshot.boss else 32, Art.GOLD)
	refs.timer = _label("", Rect2(10, top + 15, 134, 58), 32)
	refs.pause = _action("일시정지", Rect2(609, top, 92, 92), host.pause_requested.emit, "pause")
	var y := top + 100 + extra * 0.22
	_icon("plaque", Rect2(16, y, 688, 116))
	_icon("knight", Rect2(30, y + 13, 90, 90))
	_label("초록의 기사", Rect2(115, y + 15, 210, 38), 26, Art.CYAN)
	refs.life = _meter(Rect2(115, y + 51, 213, 40), "blue")
	refs.hp = _label("", Rect2(115, y + 44, 213, 50), 26)
	_icon("twin", Rect2(332, y + 28, 56, 56))
	refs.enemy_icon = _icon("duelist", Rect2(0, 0, 90, 90))
	refs.partner = _icon("ranger", Rect2(620, y + 44, 65, 65))
	refs.enemy_origin = Vector2(599, y + 13)
	refs.enemy = _label("", Rect2(396, y + 15, 206, 38), 26, WARM)
	refs.enemy_life = _meter(Rect2(392, y + 51, 211, 40), "coral")
	refs.enemy_hp = _label("", Rect2(392, y + 44, 211, 50), 26)
	if expanded:
		var line := (y + 116 - 405) * 0.5
		_surface("@track", Rect2(47, line - 8, 626, 16), 7)
		for i in snapshot.stage_count:
			var x: float = 57 + 607.0 * i / maxf(1, snapshot.stage_count - 1)
			var boss_room: bool = i + 1 in [12,24]
			var size_px := 42 if boss_room else (31 if i+1 == stage else 20)
			var key := ("sentinel" if i==11 else "warden") if boss_room else ("@tick" if i+1 < stage else "charge")
			var gem := _icon(key, Rect2(x-size_px*0.5,line-size_px*0.5,size_px,size_px))
			if i + 1 > stage: gem.modulate = Color(0.49,0.48,0.73)
			if i + 1 == stage: gem.modulate = Art.GOLD
	y = 362 + extra * 0.19
	refs.level = _label("", Rect2(15, y, 112, 55), 32, Art.GOLD)
	refs.exp = _meter(Rect2(130, y + 7, 558, 42), "jade")
	refs.xp = _label("", Rect2(130, y + 1, 558, 52), 26)
	y += 63 + extra * 0.12
	var pad := extra * 0.125
	y += pad
	_icon("rack", Rect2(22, y, 676, 164))
	refs.flare = _icon("glow", Rect2(40, y + 8, 144, 144))
	_icon(snapshot.weapon_art, Rect2(58, y + 24, 111, 111))
	refs.blade = _label("검기", Rect2(167, y + 15, 207, 55), 32, Art.CYAN)
	refs.charges = []
	if snapshot.weapon != "sword":
		refs.armor = _label("", Rect2(154,y+74,244,52),26,SOFT)
	for i in (snapshot.charge_max if snapshot.weapon == "sword" else 0):
		refs.charges.append(_icon("charge", Rect2(178 + i * 64, y + 74, 57, 57)))
	refs.skills = []
	for i in 2:
		var x := 429 + i * 133
		var socket := _icon("socket", Rect2(x, y + 10, 100, 100))
		var img := _icon("dormant", Rect2(x + 10, y + 20, 80, 80))
		var caption := _label("", Rect2(x - 16, y + 105, 132, 40), 27, SOFT)
		refs.skills.append({"frame": socket, "image": img, "caption": caption})
	if expanded:
		refs.hint = _label("", Rect2(22, (y + 165 + half) / 2 - 44, 676, 80), 27, SOFT)
		refs.hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	refresh(snapshot)

func refresh(data: Dictionary) -> void:
	snapshot = data
	if stage != data.stage_index:
		_layout()
		return
	if refs.is_empty():
		return
	refs.timer.text = _clock(data.elapsed_seconds)
	refs.pause.disabled = data.state != Run.RunState.FIGHTING
	refs.life.value = data.player_hp / data.player_max_hp
	refs.hp.text = "%d / %d" % [ceili(data.player_hp), ceili(data.player_max_hp)]
	var pair: bool = data.rivals.size() > 1
	refs.partner.visible = pair
	refs.enemy_icon.position = refs.enemy_origin + (Vector2(-4, -5) if pair else Vector2.ZERO)
	refs.enemy_icon.size = Vector2.ONE * (67 if pair else 90)
	if pair:
		refs.partner.texture = Art.sprite(data.rivals[1].face)
	var total := 0.0
	var capacity := 0.0
	for rival in data.rivals:
		total += rival.hp
		capacity += rival.max_hp
	if data.rivals.is_empty():
		refs.enemy.text = "구간 돌파"
	elif pair:
		refs.enemy.text = "%s  ·  %d" % [data.stage_title,data.rivals.size()]
	else:
		refs.enemy.text = data.rivals[0].name
	if data.rivals.is_empty():
		refs.enemy_icon.texture = _tex("@tick")
	else:
		refs.enemy_icon.texture = Art.sprite(data.rivals[0].face)
	refs.enemy_life.value = total / maxf(capacity, 1)
	refs.enemy_hp.text = "%d / %d" % [ceili(total), ceili(capacity)]
	if data.rivals.is_empty():
		refs.enemy_hp.text = "완주" if stage == data.stage_count else "다음 방으로"
	refs.level.text = "Lv. %d" % data.level
	refs.exp.value = float(data.xp) / data.xp_next
	refs.xp.text = "EXP   %d / %d" % [data.xp, data.xp_next]
	refs.blade.text = "특수 발동" if data.pulse > 0 else data.weapon_name
	if refs.has("armor"):
		refs.armor.text = "보호막  %d" % ceili(data.shield) if data.shield>0 else "스킬  %d" % data.skills.size()
	refs.flare.modulate = Color(Art.CYAN, 0.14 + 0.14 * data.charge + data.pulse)
	for i in refs.charges.size():
		refs.charges[i].modulate = Color.WHITE if data.pulse > 0 or i < data.charge else Color("#6b7290")
	for i in refs.skills.size():
		var cell: Dictionary = refs.skills[i]
		if i < data.icons.size():
			var entry := Deck.card(data.icons[data.icons.size()-mini(2,data.icons.size())+i])
			cell.frame.modulate = ACCENT[entry.rank]
			cell.image.texture = _tex(entry.icon)
			cell.caption.text = entry.name
			cell.caption.add_theme_color_override("font_color", ACCENT[entry.rank])
		else:
			cell.caption.text = "Lv. %d" % (i + 2)
	if refs.has("hint"):
		refs.hint.text = data.hint

func _pick() -> void:
	var event: bool = options[0].has("event")
	_icon("wing", Rect2(42, -494, 636, 150))
	_label(options[0].event if event else "스킬 선택", Rect2(120,-478,480,94),42 if event else 53,Art.GOLD)
	if event: _icon(options[0].art,Rect2(278,-350,164,164))
	_label(options[0].quote if event else "이번 챕터에 적용할 스킬을 선택하세요", Rect2(8,-177 if event else -346,704,60),27,SOFT)
	for i in options.size():
		var skill: Dictionary = options[i]
		var top := (-75 if event else -268) + i * 228
		var row := _action(skill.name, Rect2(35,top,650,205),host.skill_selected.emit.bind(i),"choice")
		var tint: Color = ACCENT[skill.rank]
		_icon("skill_aura", Rect2(16,20,166,166),row).modulate = tint
		_icon(skill.icon,Rect2(37,40,124,124),row)
		_label(skill.name,Rect2(198,13,351,63),37,Color.WHITE,row,HORIZONTAL_ALIGNMENT_LEFT)
		_label(skill.tag,Rect2(502,18,105,57),26,tint,row,HORIZONTAL_ALIGNMENT_RIGHT)
		var detail := _label(skill.description,Rect2(198,76,427,109),27,Color("#edf1ff"),row,HORIZONTAL_ALIGNMENT_LEFT)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.modulate.a = 0
		row.position.x -= 27
		row.disabled = true
		var tween := row.create_tween().set_parallel(true)
		tween.tween_property(row, "position:x",35.0,0.18).set_delay(0.04*i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(row,"modulate:a",1,0.12).set_delay(0.04*i)
		tween.chain().tween_callback(row.set.bind("disabled",false))

func _pause() -> void:
	if mode == "abandon":
		_surface("@panel", Rect2(45,-315,630,620))
		_icon("banner", Rect2(145,-357,430,94))
		_label("도전 종료", Rect2(145,-350,430,69),39,Art.GOLD)
		_icon("knight", Rect2(292,-240,136,136))
		_label("현재 전투를 끝내고 결과를 볼까요?",Rect2(62,-94,596,70),29)
		_action("계속하기",Rect2(106,-3,508,111),host.resume_requested.emit,"key_sun")
		_action("포기하고 결과 보기",Rect2(106,135,508,111),host.abandon_requested.emit,"key_coral")
		return
	_surface("@panel",Rect2(24,-492,672,974))
	_icon("banner",Rect2(145,-533,430,94))
	_label("일시정지",Rect2(145,-527,430,69),39,Art.GOLD)
	_action("전투 효과음   " + ("켬" if Sound.enabled else "끔"),Rect2(164,-416,392,96),_toggle_sound,"key_sky")
	var ids: Array = snapshot.get("icons",[])
	_label("이번 도전의 스킬  %d" % ids.size(),Rect2(58,-311,604,55),31)
	refs.inspect = []
	for j in ids.size():
		var item := Deck.card(ids[j])
		var count := mini(7,ids.size()-floori(j/7.0)*7)
		var x := 360 - count*44 + (j%7)*88
		var tile := _action(item.name,Rect2(x,-244+90*floori(j/7.0),88,88),_describe.bind(j),"socket")
		tile.get_child(0).modulate = ACCENT[item.rank]
		_icon(item.icon,Rect2(11,11,66,66),tile)
		refs.inspect.append(tile)
	if ids.is_empty():
		_icon(snapshot.get("weapon_art","sword"),Rect2(258,-255,204,180))
	_surface("@pill",Rect2(54,-43,612,189),24)
	refs.title = _label("",Rect2(70,-35,580,54),32,Art.GOLD)
	refs.detail = _label("",Rect2(76,19,568,115),27,SOFT)
	refs.detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_describe(ids.size()-1)
	_label("돌파한 구간의 보상은 유지됩니다",Rect2(62,158,596,55),27,SOFT)
	_action("계속하기",Rect2(106,221,508,105),host.resume_requested.emit,"key_sun")
	_action("챕터 포기",Rect2(106,343,508,96),host.show_abandon_confirm,"key_slate")

func _describe(index: int) -> void:
	if index < 0:
		refs.title.text = snapshot.get("weapon_name","")
		refs.detail.text = snapshot.get("weapon_detail","")
		return
	var entry := Deck.card(snapshot.icons[index])
	refs.title.text = entry.name + "   ·   " + entry.tag
	refs.title.add_theme_color_override("font_color",ACCENT[entry.rank])
	refs.detail.text = entry.description
	for i in refs.inspect.size():
		refs.inspect[i].modulate = Color.WHITE if i == index else Color("#a1adc6")

func _toggle_sound() -> void:
	Sound.enabled = not Sound.enabled
	_layout()

func _result() -> void:
	var win: bool = snapshot.victory
	var best: int = snapshot.best_stage
	var color := Art.GOLD if win else SOFT
	_icon("wing", Rect2(42, -560, 636, 150))
	_label("제1장 완주" if win else "도전 종료", Rect2(133, -541, 454, 88), 49, color)
	_icon("@halo", Rect2(155, -441, 410, 361))
	_icon("@display_dais", Rect2(150, -239, 420, 147))
	_icon("knight", Rect2(246, -389, 228, 228))
	_surface("@panel", Rect2(42, -118, 636, 400))
	_label("초록의 회랑", Rect2(66, -102, 588, 68), 40, color)
	_label("구간 돌파   %d / %d       전투 시간   %s" % [best, room_count, _clock(snapshot.elapsed_seconds)], Rect2(54, -34, 612, 55), 27)
	var picked: Array = snapshot.get("skills",[])
	var caption := "  ·  ".join(picked.slice(-3))
	if picked.size() > 3: caption += "  외 %d개" % (picked.size()-3)
	if ui_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x > 596:
		caption = "  ·  ".join(picked.slice(-2)) + "  외 %d개" % (picked.size()-2)
	if caption:
		_label(caption, Rect2(54, 17, 612, 48), 27, Art.CYAN)
	_label("통과 구간 보상" if snapshot.get("checkpoints",0) else "첫 관문을 돌파하면 보상을 받을 수 있어요", Rect2(54, 82, 612, 47), 27, SOFT)
	for i in 3:
		var x := 79 + i * 191
		var amount: int = snapshot.get(["gold", "gems", "parts"][i], 0)
		_surface("@pill", Rect2(x, 153, 177, 74), 18)
		_icon(["$coin", "$gem", "$parts"][i], Rect2(x + 12, 158, 60, 60))
		_label(str(amount), Rect2(x + 69, 151, 93, 69), 32, Art.GOLD)
	if win:
		_action("구간 보상 확인", Rect2(85, 308, 265, 110), host.reward_requested.emit, "key_sky")
	if account.chapter_reward_claimed and win:
		_action("수령 완료", Rect2(366, 308, 270, 110), Callable(), "key_slate")
	elif win:
		_action("완주 보상 받기", Rect2(366, 308, 270, 110), host.claim_chapter_requested.emit, "key_sun")
	else:
		_action("구간 보상 확인", Rect2(85, 310, 550, 110), host.reward_requested.emit, "key_sun")
	_action("홈으로", Rect2(85, 443, 550, 103), host.return_home_requested.emit, "key_sky")
