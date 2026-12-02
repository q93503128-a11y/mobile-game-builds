extends Control

signal start_requested
signal reward_requested
signal offer_requested
signal purchase_requested
signal claim_stage_requested(stage_index: int)
signal claim_chapter_requested
signal skill_selected(choice_index: int)
signal pause_requested
signal resume_requested
signal abandon_requested
signal return_home_requested
signal nav_requested(section: String)

const INK := Color("#091d35")
const PANEL := Color("#123a5e")
const PANEL_BRIGHT := Color("#1c4c6c")
const GOLD := Color("#f1c96d")
const MINT := Color("#6ce0bb")
const WHITE := Color("#eef8f5")
const MUTED := Color("#a7c0d1")
const CYAN := Color("#77cbe2")
const RED := Color("#ff8791")

var backdrop: Control
var screen_root: Control
var modal_root: Control
var toast_label: Label
var battle_refs: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = _make_theme()
	backdrop = Control.new()
	backdrop.set_script(load("res://scripts/ui/backdrop.gd"))
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	screen_root = Control.new()
	screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen_root)
	modal_root = Control.new()
	modal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(modal_root)
	toast_label = _label("", 16, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	toast_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	toast_label.offset_top = 45
	toast_label.offset_bottom = 84
	toast_label.visible = false
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_label)

func _make_theme() -> Theme:
	var result := Theme.new()
	result.default_font = load("res://assets/fonts/GowunDodum-Regular.ttf") as Font
	result.default_font_size = 18
	result.set_color("font_color", "Label", WHITE)
	result.set_color("font_color", "Button", WHITE)
	result.set_font_size("font_size", "Label", 18)
	result.set_font_size("font_size", "Button", 18)
	return result

func show_home(profile: Node, chapter: Array) -> void:
	_clear(screen_root)
	_clear(modal_root)
	battle_refs.clear()
	backdrop.visible = true
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 8)
	screen_root.add_child(margin)
	var stack := VBoxContainer.new()
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 8)
	margin.add_child(stack)
	stack.add_child(_profile_header(profile))
	stack.add_child(_hero())
	stack.add_child(_chapter_card(profile, chapter))
	stack.add_child(_offer_banner(profile))
	var start := _button("전투 시작", true, 21)
	start.custom_minimum_size.y = 64
	start.pressed.connect(func() -> void: start_requested.emit())
	stack.add_child(start)
	stack.add_child(_bottom_nav("home"))

func _profile_header(profile: Node) -> Control:
	var wrapper := VBoxContainer.new()
	wrapper.add_theme_constant_override("separation", 7)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 9)
	row.custom_minimum_size.y = 50
	var avatar := PanelContainer.new()
	avatar.custom_minimum_size = Vector2(46, 46)
	avatar.add_theme_stylebox_override("panel", _style(Color("#267c79"), MINT, 23, 2))
	var avatar_text := _label("초", 23, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	avatar_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.add_child(avatar_text)
	row.add_child(avatar)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 0)
	identity.add_child(_label("초록의 기사", 18, WHITE))
	identity.add_child(_label("Lv. 1  ·  숲의 수호자", 12, MUTED))
	row.add_child(identity)
	var power := PanelContainer.new()
	power.add_theme_stylebox_override("panel", _style(Color("#183f60"), GOLD, 12, 1))
	var power_box := VBoxContainer.new()
	power_box.add_theme_constant_override("separation", 0)
	power_box.add_child(_label("전투력", 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	power_box.add_child(_label(_number(profile.combat_power()), 16, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	power.add_child(power_box)
	row.add_child(power)
	wrapper.add_child(row)
	var wallet := HBoxContainer.new()
	wallet.add_theme_constant_override("separation", 6)
	wallet.add_child(_wallet_chip("gold", "금화", profile.gold, Color("#f1c75f")))
	wallet.add_child(_wallet_chip("gem", "수정", profile.gems, CYAN))
	wallet.add_child(_wallet_chip("growth", "재료", profile.parts, Color("#9ad7bd")))
	wrapper.add_child(wallet)
	return wrapper

func _wallet_chip(kind: String, title: String, value: int, tint: Color) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.y = 36
	panel.add_theme_stylebox_override("panel", _style(Color(0.05, 0.14, 0.23, 0.88), Color(0.31, 0.51, 0.64, 0.45), 10, 1))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	var icon := Control.new()
	icon.set_script(load("res://scripts/ui/glyph.gd"))
	icon.set("kind", kind)
	icon.set("tint", tint)
	icon.custom_minimum_size = Vector2(19, 20)
	row.add_child(icon)
	var label := _label("%s  %s" % [title, _number(value)], 13, WHITE)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var inner := _margin(panel, 7, 3, 6, 3)
	inner.add_child(row)
	return panel

func _hero() -> Control:
	var hero := Control.new()
	hero.custom_minimum_size.y = 260
	hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var portrait := Control.new()
	portrait.set_script(load("res://scripts/ui/orb_portrait.gd"))
	portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero.add_child(portrait)
	var title := VBoxContainer.new()
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	var font_scale := _ui_font_scale()
	title.offset_top = 0
	title.offset_bottom = 90.0 * font_scale
	title.add_theme_constant_override("separation", 0)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_child(_label("CHAPTER 01", 12, MINT, HORIZONTAL_ALIGNMENT_CENTER))
	title.add_child(_label("ORBRAWL", 30, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	title.add_child(_label("운명의 결투장", 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	hero.add_child(title)
	var actions := HBoxContainer.new()
	actions.set_anchors_preset(Control.PRESET_TOP_WIDE)
	actions.offset_left = 4
	actions.offset_top = 150
	actions.offset_right = -4
	actions.offset_bottom = 198
	actions.add_theme_constant_override("separation", 8)
	var rewards := _button("단계 보상", false, 14)
	rewards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rewards.pressed.connect(func() -> void: reward_requested.emit())
	actions.add_child(rewards)
	var offer := _button("특별 보급", false, 14)
	offer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	offer.pressed.connect(func() -> void: offer_requested.emit())
	actions.add_child(offer)
	hero.add_child(actions)
	var tagline := _label("자동 반동  ·  무기 충돌  ·  연속 챕터", 12, Color("#c2dae4"), HORIZONTAL_ALIGNMENT_CENTER)
	tagline.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	tagline.offset_top = -30
	tagline.offset_bottom = -6
	tagline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(tagline)
	return hero

func _chapter_card(profile: Node, chapter: Array) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 145
	panel.add_theme_stylebox_override("panel", _style(Color("#102f4f"), Color("#82c7b2"), 17, 1))
	var inner := _margin(panel, 13, 8, 13, 8)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	inner.add_child(box)
	var head := HBoxContainer.new()
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(_label("현재 여정", 11, MINT))
	titles.add_child(_label("제1장 · 초록의 회랑", 17, WHITE))
	head.add_child(titles)
	var rewards := _button("보상 보기", false, 12)
	rewards.custom_minimum_size = Vector2(94, 34)
	rewards.pressed.connect(func() -> void: reward_requested.emit())
	head.add_child(rewards)
	box.add_child(head)
	var next_index: int = mini(int(profile.get("highest_stage_reached")) + 1, chapter.size())
	if bool(profile.get("chapter_cleared")):
		next_index = chapter.size()
	var stage_title := str(chapter[maxi(next_index - 1, 0)].get("title", "첫 대결")) if not chapter.is_empty() else "첫 대결"
	var line := HBoxContainer.new()
	line.add_child(_label("1-%d" % next_index, 15, GOLD))
	line.add_child(_label("  ·  " + stage_title, 14, WHITE))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(spacer)
	line.add_child(_label("%d / %d 구간" % [mini(profile.highest_stage_reached, chapter.size()), chapter.size()], 12, MUTED))
	box.add_child(line)
	var progress := ProgressBar.new()
	progress.custom_minimum_size.y = 9
	progress.min_value = 0
	progress.max_value = maxf(float(chapter.size()), 1.0)
	progress.value = float(mini(int(profile.get("highest_stage_reached")), chapter.size()))
	progress.show_percentage = false
	progress.add_theme_stylebox_override("background", _bar_style(Color("#092239")))
	progress.add_theme_stylebox_override("fill", _bar_style(MINT))
	box.add_child(progress)
	var stages := HBoxContainer.new()
	stages.add_theme_constant_override("separation", 5)
	for i in range(chapter.size()):
		var reached: bool = i < int(profile.get("reward_eligible_through"))
		var claimed: bool = profile.has_claimed_stage_reward(i + 1)
		var tint := MINT if claimed else GOLD if reached else Color("#628198")
		var marker := PanelContainer.new()
		marker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		marker.custom_minimum_size.y = 24
		marker.add_theme_stylebox_override("panel", _style(Color("#0c2740"), tint, 8, 1))
		marker.add_child(_label("수령" if claimed else "보상" if reached else "%02d" % (i + 1), 10, tint, HORIZONTAL_ALIGNMENT_CENTER))
		stages.add_child(marker)
	box.add_child(stages)
	return panel

func _offer_banner(profile: Node) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 81
	panel.add_theme_stylebox_override("panel", _style(Color("#173f5f"), Color("#d4ae5c"), 15, 1))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var icon := Control.new()
	icon.set_script(load("res://scripts/ui/glyph.gd"))
	icon.set("kind", "offer")
	icon.set("tint", GOLD)
	icon.custom_minimum_size = Vector2(40, 40)
	row.add_child(icon)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	text.add_child(_label("기사단 첫 보급", 15, WHITE))
	text.add_child(_label("금화 450  ·  성장 재료 12", 11, MUTED))
	text.add_child(_label("수정 %s · 한 번 한정" % _number(ProfileStore.OFFER_COST_GEMS), 11, GOLD))
	row.add_child(text)
	var detail := _button("상세", false, 12)
	detail.custom_minimum_size = Vector2(64, 38)
	detail.pressed.connect(func() -> void: offer_requested.emit())
	row.add_child(detail)
	_margin(panel, 11, 7, 11, 7).add_child(row)
	return panel

func _bottom_nav(selected: String) -> Control:
	var nav := HBoxContainer.new()
	nav.custom_minimum_size.y = 70
	nav.add_theme_constant_override("separation", 4)
	var tabs := [
		{"id": "shop", "name": "상점", "icon": "shop"},
		{"id": "gear", "name": "장비", "icon": "gear"},
		{"id": "home", "name": "홈", "icon": "home"},
		{"id": "adventure", "name": "모험", "icon": "adventure"},
		{"id": "growth", "name": "성장", "icon": "growth"},
	]
	for tab in tabs:
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 68
		var active := str(tab.id) == selected
		button.add_theme_stylebox_override("normal", _style(Color("#20526d") if active else Color("#0e2b49"), GOLD if active else Color("#54738e"), 12, 1 if not active else 2))
		button.add_theme_stylebox_override("hover", _style(Color("#285b75"), MINT, 12, 2))
		button.add_theme_stylebox_override("pressed", _style(Color("#0b2340"), GOLD, 12, 2))
		var content := VBoxContainer.new()
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_top = 3
		content.offset_bottom = -3
		content.add_theme_constant_override("separation", 0)
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon := Control.new()
		icon.set_script(load("res://scripts/ui/glyph.gd"))
		icon.set("kind", str(tab.icon))
		icon.set("tint", GOLD if active else CYAN)
		icon.custom_minimum_size = Vector2(24, 25)
		content.add_child(icon)
		var label := _label(str(tab.name), 11, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		content.add_child(label)
		button.add_child(content)
		var tab_id := str(tab.id)
		button.pressed.connect(func() -> void: nav_requested.emit(tab_id))
		nav.add_child(button)
	return nav

func show_battle(data: Dictionary) -> void:
	_clear(screen_root)
	_clear(modal_root)
	battle_refs.clear()
	backdrop.visible = false
	var battle := Control.new()
	battle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	battle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_root.add_child(battle)

	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_top = 18
	top.offset_right = -16
	top.offset_bottom = 154
	top.add_theme_stylebox_override("panel", _style(Color(0.035, 0.12, 0.21, 0.97), Color("#4f91a7"), 15, 1))
	battle.add_child(top)
	var margin := _margin(top, 13, 8, 13, 8)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	margin.add_child(box)
	var heading := HBoxContainer.new()
	var labels := VBoxContainer.new()
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.add_child(_label("초록의 회랑", 16, WHITE))
	battle_refs["stage"] = _label("1-1 · 첫 대결", 12, MUTED)
	labels.add_child(battle_refs.stage)
	heading.add_child(labels)
	var pause := _button("Ⅱ", false, 20)
	pause.custom_minimum_size = Vector2(46, 40)
	pause.pressed.connect(func() -> void: pause_requested.emit())
	heading.add_child(pause)
	box.add_child(heading)
	var hp_row := HBoxContainer.new()
	hp_row.add_child(_label("생명", 11, MUTED))
	battle_refs["hp_text"] = _label("545 / 545", 11, WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	battle_refs.hp_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_row.add_child(battle_refs.hp_text)
	box.add_child(hp_row)
	battle_refs["hp_bar"] = _new_bar(MINT, 10)
	box.add_child(battle_refs.hp_bar)
	var xp_row := HBoxContainer.new()
	battle_refs["level"] = _label("LV. 1", 11, GOLD)
	xp_row.add_child(battle_refs.level)
	battle_refs["xp_text"] = _label("EXP 0 / 10", 11, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	battle_refs.xp_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp_row.add_child(battle_refs.xp_text)
	box.add_child(xp_row)
	battle_refs["xp_bar"] = _new_bar(CYAN, 7)
	box.add_child(battle_refs.xp_bar)

	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 16
	bottom.offset_top = -174
	bottom.offset_right = -16
	bottom.offset_bottom = -14
	bottom.add_theme_stylebox_override("panel", _style(Color(0.035, 0.12, 0.21, 0.97), Color("#4f91a7"), 15, 1))
	battle.add_child(bottom)
	var bottom_inner := _margin(bottom, 13, 8, 13, 8)
	var bottom_box := VBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 4)
	bottom_inner.add_child(bottom_box)
	var enemy_row := HBoxContainer.new()
	battle_refs["enemy"] = _label("상대 1", 12, WHITE)
	battle_refs.enemy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_row.add_child(battle_refs.enemy)
	battle_refs["clock"] = _label("00:00", 12, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	enemy_row.add_child(battle_refs.clock)
	bottom_box.add_child(enemy_row)
	battle_refs["enemy_bar"] = _new_bar(RED, 8)
	bottom_box.add_child(battle_refs.enemy_bar)
	battle_refs["weapon"] = _label("무기 · 새벽의 검", 14, GOLD)
	bottom_box.add_child(battle_refs.weapon)
	battle_refs["weapon_detail"] = _label("회전 궤적이 닿을 때 실제 타격", 11, MUTED)
	bottom_box.add_child(battle_refs.weapon_detail)
	battle_refs["skills"] = _label("챕터 스킬  ·  없음", 11, MINT)
	bottom_box.add_child(battle_refs.skills)
	update_battle(data)

func update_battle(data: Dictionary) -> void:
	if not battle_refs.has("hp_bar"):
		return
	var stage := int(data.get("stage_index", 1))
	battle_refs.stage.text = "1-%d · %s" % [stage, str(data.get("stage_title", "첫 대결"))]
	var hp := float(data.get("player_hp", 1))
	var max_hp := maxf(float(data.get("player_max_hp", 1)), 1)
	battle_refs.hp_text.text = "%d / %d" % [roundi(hp), roundi(max_hp)]
	battle_refs.hp_bar.value = clampf(hp / max_hp * 1000.0, 0, 1000)
	var level := int(data.get("level", 1))
	var xp := int(data.get("xp", 0))
	var next_xp := maxi(int(data.get("xp_next", 10)), 1)
	battle_refs.level.text = "LV. %d" % level
	battle_refs.xp_text.text = "EXP %d / %d" % [xp, next_xp]
	battle_refs.xp_bar.value = clampf(float(xp) / next_xp * 1000.0, 0, 1000)
	var enemy_name := str(data.get("enemy_name", "상대"))
	var current_enemy_hp := maxf(float(data.get("enemy_hp", 0)), 0)
	var enemy_max_hp := maxf(float(data.get("enemy_max_hp", 1)), 1)
	var enemy_count := int(data.get("enemy_count", 0))
	battle_refs.enemy.text = "%s  ·  남은 %d" % ["보스" if data.get("boss", false) else enemy_name, enemy_count]
	battle_refs.enemy_bar.value = clampf(current_enemy_hp / enemy_max_hp * 1000.0, 0, 1000)
	var secs := int(data.get("elapsed_seconds", 0))
	battle_refs.clock.text = "%02d:%02d" % [secs / 60, secs % 60]
	battle_refs.weapon.text = "무기 · " + str(data.get("weapon_name", "새벽의 검"))
	battle_refs.weapon_detail.text = str(data.get("weapon_detail", "회전 궤적이 닿을 때 실제 타격"))
	var skill_names: Array = data.get("skills", [])
	battle_refs.skills.text = "챕터 스킬  ·  " + ("  ·  ".join(skill_names) if not skill_names.is_empty() else "없음")

func show_skill_choices(choices: Array) -> void:
	_clear(modal_root)
	var overlay := _modal_overlay()
	var panel := _modal_panel(overlay, 600)
	var box := _modal_content(panel, "전투의 깨달음", "경험치 레벨 업 · 하나를 선택", false)
	for i in range(choices.size()):
		var choice: Dictionary = choices[i]
		var card := _button("", false, 15)
		card.custom_minimum_size.y = 122
		card.add_theme_stylebox_override("normal", _style(Color("#174568"), Color("#62b99f"), 14, 1))
		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 12
		row.offset_top = 6
		row.offset_right = -12
		row.offset_bottom = -6
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(44, 44)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.add_theme_stylebox_override("panel", _style(Color("#21657a"), MINT, 23, 1))
		var number := _label("%02d" % (i + 1), 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(number)
		row.add_child(badge)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_theme_constant_override("separation", 1)
		copy.add_child(_label(str(choice.get("name", "강화")), 16, WHITE))
		copy.add_child(_label(str(choice.get("description", "")), 12, MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		row.add_child(copy)
		card.add_child(row)
		var picked := i
		card.pressed.connect(func() -> void: skill_selected.emit(picked))
		box.add_child(card)

func show_pause() -> void:
	_clear(modal_root)
	var overlay := _modal_overlay()
	var panel := _modal_panel(overlay, 270)
	var box := _modal_content(panel, "전투 일시정지", "챕터의 체력과 스킬은 유지됩니다.")
	box.add_child(_button("계속하기", true, 17, func() -> void: resume_requested.emit()))
	box.add_child(_button("챕터 포기", false, 15, func() -> void: show_abandon_confirm()))
	box.add_child(_button("닫기", false, 14, func() -> void: _clear(modal_root)))

func show_abandon_confirm() -> void:
	_clear(modal_root)
	var overlay := _modal_overlay()
	var panel := _modal_panel(overlay, 252)
	var box := _modal_content(panel, "챕터를 포기할까요?", "진행 중인 교전은 종료됩니다.")
	box.add_child(_button("계속 전투", false, 15, func() -> void: show_pause()))
	box.add_child(_button("포기하고 결과 보기", true, 15, func() -> void: abandon_requested.emit()))

func show_rewards(profile: Node, chapter: Array) -> void:
	_clear(modal_root)
	var overlay := _modal_overlay()
	var panel := _modal_panel(overlay, minf(640, 294 + chapter.size() * 62))
	var box := _modal_content(panel, "여정 보상", "구간 기록과 보상을 확인하세요.")
	for i in range(chapter.size()):
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _style(Color("#113857"), Color("#456a82"), 11, 1))
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 7)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(_label("1-%d  %s" % [i + 1, str(chapter[i].get("title", "전투"))], 13, WHITE))
		info.add_child(_label(_reward_text(chapter[i].get("reward", {})), 10, MUTED))
		line.add_child(info)
		var claim := _button("", true, 11)
		claim.custom_minimum_size = Vector2(82, 36)
		if profile.has_claimed_stage_reward(i + 1):
			claim.text = "수령 완료"
			claim.disabled = true
		elif profile.can_claim_stage_reward(i + 1):
			claim.text = "받기"
			var stage_id := i + 1
			claim.pressed.connect(func() -> void: claim_stage_requested.emit(stage_id))
		else:
			claim.text = "잠김"
			claim.disabled = true
		line.add_child(claim)
		_margin(row, 9, 4, 9, 4).add_child(line)
		box.add_child(row)
	if bool(profile.get("chapter_cleared")):
		var chapter_claim := _button("첫 완주 보상 받기", true, 14)
		chapter_claim.disabled = profile.chapter_reward_claimed
		chapter_claim.text = "완주 보상 수령 완료" if profile.chapter_reward_claimed else "첫 완주 보상 받기"
		chapter_claim.pressed.connect(func() -> void: claim_chapter_requested.emit())
		box.add_child(chapter_claim)
	box.add_child(_button("닫기", false, 13, func() -> void: _clear(modal_root)))

func show_offer(profile: Node) -> void:
	_clear(modal_root)
	var overlay := _modal_overlay()
	var panel := _modal_panel(overlay, 388)
	var box := _modal_content(panel, "기사단 첫 보급", "한 번 한정 · 수정으로 교환")
	var art := PanelContainer.new()
	art.custom_minimum_size.y = 115
	art.add_theme_stylebox_override("panel", _style(Color("#205879"), GOLD, 15, 2))
	var art_box := VBoxContainer.new()
	art_box.add_theme_constant_override("separation", 2)
	var glyph := Control.new()
	glyph.set_script(load("res://scripts/ui/glyph.gd"))
	glyph.set("kind", "offer")
	glyph.set("tint", GOLD)
	glyph.custom_minimum_size = Vector2(42, 40)
	glyph.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	art_box.add_child(glyph)
	art_box.add_child(_label("금화 450  ·  성장 재료 12", 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	art.add_child(art_box)
	box.add_child(art)
	box.add_child(_label("챕터 도전을 돕는 첫 보급품입니다.", 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true))
	var price := "수정 %s" % _number(ProfileStore.OFFER_COST_GEMS)
	if profile.offer_purchased:
		price = "이미 수령한 상품입니다."
	elif profile.gems < ProfileStore.OFFER_COST_GEMS:
		price = "수정이 부족합니다."
	box.add_child(_label(price, 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var purchase := _button("보급품 받기", true, 16)
	purchase.disabled = not profile.can_purchase_offer()
	purchase.pressed.connect(func() -> void: purchase_requested.emit())
	box.add_child(purchase)
	box.add_child(_button("닫기", false, 13, func() -> void: _clear(modal_root)))

func show_section(section: String, profile: Node, chapter: Array) -> void:
	if section == "shop":
		show_offer(profile)
		return
	if section == "home":
		show_home(profile, chapter)
		return
	_clear(screen_root)
	_clear(modal_root)
	backdrop.visible = true
	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 22)
	outer.add_theme_constant_override("margin_right", 22)
	outer.add_theme_constant_override("margin_top", 22)
	outer.add_theme_constant_override("margin_bottom", 8)
	screen_root.add_child(outer)
	var stack := VBoxContainer.new()
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 12)
	outer.add_child(stack)
	stack.add_child(_profile_header(profile))
	stack.add_child(_label(_section_title(section), 24, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _style(Color("#102f4f"), Color("#6bbba8"), 18, 1))
	var inner := _margin(panel, 18, 16, 18, 16)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 9)
	inner.add_child(info)
	if section == "gear":
		info.add_child(_label("전투 장비", 18, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		info.add_child(_label("무기  ·  갑옷  ·  반지 2칸  ·  장신구 2칸", 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true))
		var slots := HBoxContainer.new()
		slots.add_theme_constant_override("separation", 4)
		for slot in ["무기", "갑옷", "반지", "반지", "장신구", "장신구"]:
			var cell := PanelContainer.new()
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.custom_minimum_size.y = 66
			cell.add_theme_stylebox_override("panel", _style(Color("#1a496d"), Color("#527e98"), 9, 1))
			cell.add_child(_label(slot + "\n—", 10, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
			slots.add_child(cell)
		info.add_child(slots)
		info.add_child(_label("장비 슬롯 상세·교체 기능은 이번 범위에 포함되지 않습니다.", 12, MINT, HORIZONTAL_ALIGNMENT_CENTER, true))
	elif section == "adventure":
		info.add_child(_label("제1장 · 초록의 회랑", 19, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		info.add_child(_label("첫 교전에서 보스까지 이어지는 자동 진행", 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true))
		for i in range(chapter.size()):
			info.add_child(_label("1-%d   %s" % [i + 1, str(chapter[i].get("title", "전투"))], 13, WHITE))
		info.add_child(_button("챕터 도전", true, 17, func() -> void: start_requested.emit()))
	else:
		info.add_child(_label("기본 능력치", 19, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		info.add_child(_stat_line("공격력", profile.attack, RED))
		info.add_child(_stat_line("방어력", profile.defense, CYAN))
		info.add_child(_stat_line("생명력", roundi(profile.max_hp), MINT))
		info.add_child(_label("전투력 %s" % _number(profile.combat_power()), 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	stack.add_child(panel)
	stack.add_child(_bottom_nav(section))

func show_result(result: Dictionary, profile: Node, chapter: Array) -> void:
	_clear(screen_root)
	_clear(modal_root)
	backdrop.visible = true
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 25)
	margin.add_theme_constant_override("margin_right", 25)
	margin.add_theme_constant_override("margin_top", 55)
	margin.add_theme_constant_override("margin_bottom", 25)
	screen_root.add_child(margin)
	var stack := VBoxContainer.new()
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 12)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(stack)
	var victory := bool(result.get("victory", false))
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", _style(Color("#102f4f"), GOLD if victory else Color("#7891a5"), 22, 2))
	var inner := _margin(panel, 20, 18, 20, 18)
	var body := VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_theme_constant_override("separation", 9)
	inner.add_child(body)
	body.add_child(_label("제1장 완주" if victory else "도전 종료", 27, GOLD if victory else WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var stage_index := int(result.get("stage_index", 1))
	body.add_child(_label("초록의 회랑" if victory else "1-%d 구간에서 종료" % stage_index, 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var emblem := PanelContainer.new()
	emblem.custom_minimum_size = Vector2(112, 112)
	emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	emblem.add_theme_stylebox_override("panel", _style(Color("#1c5775"), GOLD if victory else CYAN, 56, 2))
	var emblem_label := _label("승리" if victory else "다시\n도전", 20, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	emblem_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	emblem.add_child(emblem_label)
	body.add_child(emblem)
	body.add_child(_label("최고 도달  %d / %d" % [int(result.get("best_stage", 1)), chapter.size()], 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var elapsed := int(result.get("elapsed_seconds", 0))
	body.add_child(_label("전투 시간  %02d:%02d" % [elapsed / 60, elapsed % 60], 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var reward := PanelContainer.new()
	reward.add_theme_stylebox_override("panel", _style(Color("#173f5f"), Color("#7ecbb2"), 14, 1))
	reward.add_child(_label(str(result.get("reward_text", "구간 보상은 보상함에서 확인할 수 있습니다.")), 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	body.add_child(reward)
	var claim := _button("", true, 15)
	if profile.chapter_reward_claimed:
		claim.text = "완주 보상 수령 완료"
		claim.disabled = true
	elif victory:
		claim.text = "완주 보상 받기"
		claim.pressed.connect(func() -> void: claim_chapter_requested.emit())
	else:
		claim.text = "구간 보상 확인"
		claim.pressed.connect(func() -> void: reward_requested.emit())
	body.add_child(claim)
	stack.add_child(panel)
	stack.add_child(_button("홈으로", false, 17, func() -> void: return_home_requested.emit()))

func toast(message: String) -> void:
	toast_label.text = message
	toast_label.visible = true
	var timer := get_tree().create_timer(1.7, true)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(toast_label):
			toast_label.visible = false
	)

func _modal_overlay() -> Control:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.035, 0.065, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	modal_root.add_child(overlay)
	return overlay

func _modal_panel(overlay: Control, height: float) -> PanelContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 34, 560), height)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", _style(Color("#103555"), GOLD, 20, 2))
	center.add_child(panel)
	overlay.add_child(center)
	return panel

func _modal_content(panel: Control, title: String, subtitle: String, allow_close: bool = true) -> VBoxContainer:
	var inner := _margin(panel, 16, 13, 16, 13)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	inner.add_child(box)
	var row := HBoxContainer.new()
	var heading := _label(title, 21, GOLD)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	if allow_close:
		var close := _button("×", false, 17)
		close.custom_minimum_size = Vector2(38, 34)
		close.pressed.connect(func() -> void: _clear(modal_root))
		row.add_child(close)
	box.add_child(row)
	box.add_child(_label(subtitle, 11, MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	return box

func _button(text: String, primary: bool, font_size: int = 16, callback: Callable = Callable()) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", roundi(float(font_size) * _ui_font_scale()))
	button.add_theme_color_override("font_color", WHITE)
	button.add_theme_color_override("font_hover_color", WHITE)
	button.add_theme_color_override("font_disabled_color", Color(0.62, 0.70, 0.75, 0.55))
	var fill := Color("#1b5877") if not primary else Color("#20a977")
	var border := Color("#83bfca") if not primary else Color("#b2f3d5")
	button.add_theme_stylebox_override("normal", _style(fill, border, 12, 1))
	button.add_theme_stylebox_override("hover", _style(Color("#286987") if not primary else Color("#28bf8a"), GOLD, 12, 2))
	button.add_theme_stylebox_override("pressed", _style(Color("#123d5a") if not primary else Color("#178e70"), GOLD, 12, 2))
	button.add_theme_stylebox_override("disabled", _style(Color("#253e52"), Color("#536d7d"), 12, 1))
	button.add_theme_stylebox_override("focus", _style(fill, GOLD, 12, 2))
	if callback.is_valid():
		button.pressed.connect(callback)
	return button

func _label(text: String, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", roundi(float(size) * _ui_font_scale()))
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	return label

func _margin(parent: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", left)
	inner.add_theme_constant_override("margin_top", top)
	inner.add_theme_constant_override("margin_right", right)
	inner.add_theme_constant_override("margin_bottom", bottom)
	parent.add_child(inner)
	return inner

func _style(fill: Color, border: Color, radius: int, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.shadow_color = Color(0.01, 0.045, 0.09, 0.32)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	return style

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(6)
	return style

func _new_bar(color: Color, height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = height
	bar.min_value = 0
	bar.max_value = 1000
	bar.value = 1000
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _bar_style(Color("#092239")))
	bar.add_theme_stylebox_override("fill", _bar_style(color))
	return bar

func _stat_line(name: String, value: int, tint: Color) -> Control:
	var line := HBoxContainer.new()
	line.add_child(_label(name, 15, MUTED))
	var amount := _label(_number(value), 16, tint, HORIZONTAL_ALIGNMENT_RIGHT)
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(amount)
	return line

func _section_title(section: String) -> String:
	match section:
		"gear": return "장비"
		"adventure": return "모험"
		"growth": return "성장"
		_: return "홈"

func _reward_text(reward: Variant) -> String:
	if typeof(reward) != TYPE_DICTIONARY:
		return "구간 보상"
	var parts: Array[String] = []
	if int(reward.get("gold", 0)) > 0:
		parts.append("금화 " + _number(int(reward.get("gold", 0))))
	if int(reward.get("gems", 0)) > 0:
		parts.append("수정 " + _number(int(reward.get("gems", 0))))
	if int(reward.get("parts", 0)) > 0:
		parts.append("성장 재료 " + _number(int(reward.get("parts", 0))))
	return "  ·  ".join(parts)

func _ui_font_scale() -> float:
	var screen := DisplayServer.window_get_size()
	if screen.x <= 0:
		return 1.0
	return clampf(720.0 / float(screen.x), 1.0, 1.7)

func _number(value: int) -> String:
	var raw := str(value)
	if raw.length() <= 3:
		return raw
	var pieces: Array[String] = []
	while raw.length() > 3:
		pieces.push_front(raw.substr(raw.length() - 3, 3))
		raw = raw.substr(0, raw.length() - 3)
	pieces.push_front(raw)
	return ",".join(pieces)

func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
