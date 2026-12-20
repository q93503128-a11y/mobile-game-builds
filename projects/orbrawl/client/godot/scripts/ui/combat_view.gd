extends Control
## Combat-only view. Anchored to the same safe area and canvas as the arena.
const Art := preload("res://scripts/combat/duel_art.gd")
const Sound := preload("res://scripts/combat/duel_audio.gd")
const Run := preload("res://scripts/run_director.gd")
const KIT := "res://assets/ui/atlas_rpg/"
const CURRENCY := "res://assets/home/capybara_review/icons/currency_"
const SOFT := Color("#d2d8ff")
const WARM := Color("#ff9985")
const SKILL_ART := {
	"twin": "twin", "echo": "echo", "turret": "shooter", "salvo": "salvo",
	"atk_increase": "fury", "fairys_breath": "wind",
	"fountain_of_life": "vital", "demon_recovery": "siphon"
}
const TYPE := {
	"twin": "회전검", "echo": "쌍월 연계", "turret": "설치", "salvo": "쇠뇌 연계",
	"atk_increase": "공격", "fairys_breath": "속도", "fountain_of_life": "회복", "demon_recovery": "회복"
}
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
	_label("1-%s   %s" % [stage, snapshot.stage_title], Rect2(166, top + 10, 388, 62), 36, Art.GOLD)
	refs.timer = _label("", Rect2(10, top + 15, 134, 58), 32)
	refs.pause = _action("일시정지", Rect2(609, top, 92, 92), host.pause_requested.emit, "pause")
	var y := top + 100 + extra * 0.22
	_icon("plaque", Rect2(16, y, 688, 116))
	_icon("knight", Rect2(42, y + 14, 86, 86))
	_label("초록의 기사", Rect2(126, y + 8, 212, 39), 27, Art.CYAN)
	refs.life = _meter(Rect2(128, y + 49, 208, 42), "blue")
	refs.hp = _label("", Rect2(130, y + 43, 204, 50), 26)
	_icon("charge", Rect2(340, y + 37, 40, 40))
	refs.enemy_icon = _icon("duelist", Rect2(592, y + 14, 86, 86))
	refs.enemy = _label("", Rect2(362, y + 8, 244, 39), 26, WARM)
	refs.enemy_life = _meter(Rect2(384, y + 49, 208, 42), "coral")
	refs.enemy_hp = _label("", Rect2(384, y + 43, 208, 50), 26)
	if expanded:
		var line := (y + 116 - 405) * 0.5
		_surface("@track", Rect2(211, line - 8, 298, 16), 7)
		for i in snapshot.stage_count:
			var x: float = 206 + 256.0 * i / maxf(1, snapshot.stage_count - 1)
			var key := "warden" if i == snapshot.stage_count - 1 else "charge"
			var gem := _icon(key, Rect2(x, line - 26, 52, 52))
			if i + 1 > stage:
				gem.modulate = Color(0.52, 0.52, 0.76)
			if i + 1 < stage:
				_icon("@tick", Rect2(x, line - 23, 46, 46))
	y = 362 + extra * 0.19
	refs.level = _label("", Rect2(15, y, 112, 55), 32, Art.GOLD)
	refs.exp = _meter(Rect2(130, y + 7, 558, 42), "jade")
	refs.xp = _label("", Rect2(130, y + 1, 558, 52), 26)
	y += 63 + extra * 0.12
	_surface("@panel", Rect2(20, y, 680, 165 + extra * 0.25))
	var pad := extra * 0.125
	_icon("echo", Rect2(41, y + 17 + pad, 128, 128))
	refs.blade = _label("반사 검기", Rect2(163, y + 12 + pad, 204, 55), 32, Art.CYAN)
	refs.charges = []
	for i in snapshot.charge_max:
		refs.charges.append(_icon("charge", Rect2(171 + i * 62, y + 75 + pad, 57, 57)))
	refs.skills = []
	for i in 2:
		var x := 383 + i * 146
		_icon("@slot_basic", Rect2(x + 19, y + 14 + pad, 96, 96))
		var img := _icon("@lock", Rect2(x + 28, y + 21 + pad, 78, 78))
		var caption := _label("", Rect2(x - 7, y + 104 + pad, 147, 40), 24, SOFT)
		refs.skills.append([img, caption])
	if expanded:
		refs.hint = _label("", Rect2(10, (y + 165 + extra * 0.25 + half) / 2 - 33, 700, 50), 26, SOFT)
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
	refs.hp.text = "%d / %d" % [ceili(data.player_hp), data.player_max_hp]
	var pair: bool = data.rivals.size() > 1
	refs.enemy_icon.visible = true
	var total := 0.0
	var capacity := 0.0
	for rival in data.rivals:
		total += rival.hp
		capacity += rival.max_hp
	if data.rivals.is_empty():
		refs.enemy.text = "구간 돌파"
	elif pair:
		refs.enemy.text = "창병 + 궁수"
	else:
		refs.enemy.text = "보스  ·  망치" if data.boss else data.rivals[0].name
	if data.rivals.is_empty():
		refs.enemy_icon.texture = _tex("@tick")
	else:
		refs.enemy_icon.texture = Art.sprite(Art.face_id(data.rivals[0].weapon))
	refs.enemy_life.value = total / maxf(capacity, 1)
	refs.enemy_hp.text = "%d / %d" % [ceili(total), capacity] if not pair else "%d  +  %d" % [ceili(data.rivals[0].hp), ceili(data.rivals[1].hp)]
	if data.rivals.is_empty():
		refs.enemy_hp.text = "완주" if stage == data.stage_count else "다음 방으로"
	refs.level.text = "Lv. %d" % data.level
	refs.exp.value = float(data.xp) / data.xp_next
	refs.xp.text = "EXP   %d / %d" % [data.xp, data.xp_next]
	refs.blade.text = "검기 발동!" if data.pulse > 0 else "반사 검기"
	for i in refs.charges.size():
		refs.charges[i].modulate = Color.WHITE if data.pulse > 0 or i < data.charge else Color("#555071")
	for i in refs.skills.size():
		var cell: Array = refs.skills[i]
		if i < data.icons.size():
			cell[0].texture = _tex(SKILL_ART[data.icons[i]])
			cell[1].text = data.skills[i]
			cell[1].add_theme_color_override("font_color", Art.GOLD)
		else:
			cell[1].text = "Lv. %d" % (i + 2)
	if refs.has("hint"):
		refs.hint.text = "벽에 세 번 튕기면 검기를 발사합니다"
		if data.icons.has("salvo"):
			refs.hint.text = "검기 발동 시 쇠뇌가 세 발 더 쏩니다"
		elif data.icons.has("echo"):
			refs.hint.text = "쌍월 적중 시 검기가 한 칸 더 충전됩니다"
		elif data.icons.has("turret"):
			refs.hint.text = "성벽에 튕길 때마다 쇠뇌가 지원 사격합니다"

func _pick() -> void:
	_icon("wing", Rect2(42, -494, 636, 150))
	_label("스킬 선택", Rect2(160, -478, 400, 94), 53, Art.GOLD)
	_label("이번 챕터에 적용할 스킬을 선택하세요", Rect2(0, -346, 720, 56), 28, SOFT)
	for i in options.size():
		var skill: Dictionary = options[i]
		var row := _action(skill.name, Rect2(35, -268 + i * 228, 650, 205), host.skill_selected.emit.bind(i), "panel")
		var slot: String = ["legend", "epic", "rare"][i]
		_icon("@slot_" + slot, Rect2(22, 32, 139, 139), row)
		_icon(SKILL_ART[skill.id], Rect2(35, 41, 112, 112), row)
		_label(skill.name, Rect2(183, 20, 277, 60), 37, Art.GOLD, row, HORIZONTAL_ALIGNMENT_LEFT)
		_label(TYPE[skill.id], Rect2(447, 25, 172, 51), 25, Art.CYAN, row, HORIZONTAL_ALIGNMENT_RIGHT)
		var detail := _label(skill.description, Rect2(183, 82, 438, 97), 27, Color.WHITE, row, HORIZONTAL_ALIGNMENT_LEFT)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.modulate.a = 0
		row.position.x -= 27
		var tween := row.create_tween().set_parallel(true)
		tween.tween_property(row, "position:x", 35.0, 0.18).set_delay(0.04 * i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(row, "modulate:a", 1.0, 0.12).set_delay(0.04 * i)

func _pause() -> void:
	var confirm := mode == "abandon"
	_surface("@panel", Rect2(45, -315, 630, 620))
	_icon("banner", Rect2(145, -357, 430, 94))
	_label("도전 종료" if confirm else "일시정지", Rect2(145, -350, 430, 69), 39, Art.GOLD)
	if confirm:
		_icon("knight", Rect2(292, -240, 136, 136))
	else:
		_action("전투 효과음   " + ("켬" if Sound.enabled else "끔"),
			Rect2(169, -229, 382, 103), _toggle_sound, "key_sky")
	_label("현재 전투를 끝내고 결과를 볼까요?" if confirm else "클리어한 구간의 보상은 유지됩니다.", Rect2(62, -94, 596, 70), 29)
	_action("계속하기", Rect2(106, -3, 508, 111), host.resume_requested.emit, "key_sun")
	_action("포기하고 결과 보기" if confirm else "챕터 포기", Rect2(106, 135, 508, 111),
		host.abandon_requested.emit if confirm else host.show_abandon_confirm, "key_coral" if confirm else "key_slate")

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
	var caption := "   ·   ".join(snapshot.get("skills", []))
	if caption:
		_label(caption, Rect2(54, 17, 612, 48), 27, Art.CYAN)
	_label("통과 구간 보상" if best else "첫 구간 돌파 후 보상을 받을 수 있어요", Rect2(54, 82, 612, 47), 27, SOFT)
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
