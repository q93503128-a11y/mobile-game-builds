extends Control

signal start_requested
signal reward_requested
signal offer_requested
signal nav_requested(section: String)

const INK := Color("#101e38")
const NAVY := Color("#142c50")
const NAVY_LIGHT := Color("#294a76")
const GOLD := Color("#ffd35f")
const WHITE := Color("#fff9ed")
const MUTED := Color("#c9d9eb")
const CYAN := Color("#77d9f4")

var profile: Node
var chapter: Array = []
var refs: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout)

func setup(profile_data: Node, chapter_data: Array) -> void:
	profile = profile_data
	chapter = chapter_data.duplicate(true)
	_build()
	call_deferred("_layout")

func _build() -> void:
	var background := TextureRect.new()
	background.texture = load("res://assets/home/verdant_portal_background.png") as Texture2D
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var hero := TextureRect.new()
	hero.texture = load("res://assets/home/orb_knight_hero.png") as Texture2D
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hero)
	refs["hero"] = hero

	_build_header()
	_build_logo()
	_build_chapter_selector()
	_build_side_actions()
	_build_offer()
	_build_rewards()
	_build_start_action()
	_build_bottom_nav()

func _build_header() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.075, 0.15, 0.94), Color("#7594bb"), 15, 1, 5))
	add_child(panel)
	refs["header"] = panel
	var margin := _margin(panel, 7, 5, 7, 5)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 3)
	margin.add_child(stack)

	var identity := HBoxContainer.new()
	identity.add_theme_constant_override("separation", 6)
	identity.custom_minimum_size.y = 50 * _text_scale()
	var avatar := PanelContainer.new()
	avatar.custom_minimum_size = Vector2(48, 46) * _text_scale()
	avatar.add_theme_stylebox_override("panel", _style(Color("#315c98"), Color("#f3d072"), 19, 2, 2))
	avatar.add_child(_icon("avatar", Color("#70dfbd"), Vector2(33, 33)))
	identity.add_child(avatar)
	var name_box := VBoxContainer.new()
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.add_theme_constant_override("separation", 0)
	name_box.add_child(_label("초록의 기사", 21, WHITE))
	name_box.add_child(_label("Lv. 1  ·  숲의 수호자", 13, MUTED))
	identity.add_child(name_box)
	var power := PanelContainer.new()
	power.custom_minimum_size = Vector2(98, 44) * _text_scale()
	power.add_theme_stylebox_override("panel", _style(Color("#203d64"), Color("#f6c548"), 11, 1, 1))
	var power_row := HBoxContainer.new()
	power_row.alignment = BoxContainer.ALIGNMENT_CENTER
	power_row.add_theme_constant_override("separation", 3)
	power_row.add_child(_icon("power", GOLD, Vector2(28, 29)))
	var power_copy := VBoxContainer.new()
	power_copy.add_theme_constant_override("separation", -2)
	power_copy.add_child(_label("전투력", 12, GOLD))
	power_copy.add_child(_label(_number(profile.combat_power()), 17, WHITE))
	power_row.add_child(power_copy)
	power.add_child(power_row)
	identity.add_child(power)
	stack.add_child(identity)

	var wallet := HBoxContainer.new()
	wallet.add_theme_constant_override("separation", 4)
	wallet.add_child(_wallet_chip("gold", profile.gold, Color("#ffca43")))
	wallet.add_child(_wallet_chip("gem", profile.gems, Color("#d591ff")))
	wallet.add_child(_wallet_chip("parts", profile.parts, Color("#75e2a3")))
	stack.add_child(wallet)

func _wallet_chip(kind: String, value: int, color: Color) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.y = 34 * _text_scale()
	panel.add_theme_stylebox_override("panel", _style(Color(0.055, 0.13, 0.25, 0.96), Color(0.51, 0.69, 0.88, 0.62), 10, 1, 1))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 3)
	row.add_child(_icon(kind, color, Vector2(23, 23)))
	var amount := _label(_number(value), 15, WHITE)
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(amount)
	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(20, 23) * _text_scale()
	plus.add_theme_font_size_override("font_size", roundi(15 * _text_scale()))
	_button_style(plus, Color("#28bd68"), Color("#b7ffd0"), 8, 1)
	plus.pressed.connect(func() -> void: offer_requested.emit())
	row.add_child(plus)
	_margin(panel, 4, 2, 3, 2).add_child(row)
	return panel

func _build_logo() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.055, 0.13, 0.25, 0.9), Color("#d6c0ff"), 22, 2, 4))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.add_child(_icon("logo", GOLD, Vector2(33, 33)))
	var name := _label("ORBRAWL", 34, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	name.add_theme_color_override("font_outline_color", Color("#162049"))
	name.add_theme_constant_override("outline_size", 4)
	row.add_child(name)
	panel.add_child(row)
	add_child(panel)
	refs["logo"] = panel

func _build_chapter_selector() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.095, 0.18, 0.48), Color("#b8d8fa"), 17, 1, 4))
	add_child(panel)
	refs["chapter_panel"] = panel
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var previous := _arrow_button("‹")
	previous.pressed.connect(func() -> void: nav_requested.emit("adventure"))
	row.add_child(previous)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", -2)
	copy.add_child(_label("제1장  ·  초록의 회랑", 20, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var next_stage := _next_stage()
	var stage_title := str(chapter[next_stage - 1].get("title", "첫 대결")) if not chapter.is_empty() else "첫 대결"
	copy.add_child(_label("다음 교전  1-%d  ·  %s" % [next_stage, stage_title], 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(copy)
	var next := _arrow_button("›")
	next.pressed.connect(func() -> void: nav_requested.emit("adventure"))
	row.add_child(next)
	_margin(panel, 5, 4, 5, 4).add_child(row)

func _arrow_button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(32, 38) * _text_scale()
	button.add_theme_font_size_override("font_size", roundi(23 * _text_scale()))
	_button_style(button, Color(0.16, 0.34, 0.55, 0.92), Color("#9bc5eb"), 12, 1)
	return button

func _build_side_actions() -> void:
	var left := [
		_quick_button("reward", "보상", "reward"),
		_quick_button("offer", "보급", "offer")
	]
	var right := [
		_quick_button("adventure", "모험", "adventure"),
		_quick_button("gear", "장비", "gear"),
		_quick_button("growth", "성장", "growth")
	]
	refs["left_actions"] = left
	refs["right_actions"] = right
	for action in left + right:
		add_child(action)

func _quick_button(kind: String, text_value: String, action: String) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_stylebox_override("normal", _style(Color(0.045, 0.14, 0.28, 0.90), Color("#78a8d0"), 13, 1, 3))
	button.add_theme_stylebox_override("hover", _style(Color(0.09, 0.23, 0.39, 0.98), GOLD, 13, 2, 4))
	button.add_theme_stylebox_override("pressed", _style(Color("#10264a"), GOLD, 13, 2, 1))
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_top = 2
	box.offset_bottom = -2
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_icon(kind, GOLD, Vector2(34, 34)))
	box.add_child(_label(text_value, 12, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	button.add_child(box)
	button.pressed.connect(func() -> void:
		if action == "reward":
			reward_requested.emit()
		elif action == "offer":
			offer_requested.emit()
		else:
			nav_requested.emit(action)
	)
	return button

func _build_offer() -> void:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_stylebox_override("normal", _style(Color(0.14, 0.12, 0.25, 0.95), Color("#f2bc4c"), 15, 2, 5))
	button.add_theme_stylebox_override("hover", _style(Color(0.22, 0.17, 0.33, 0.98), Color("#fff0a5"), 15, 2, 5))
	button.add_theme_stylebox_override("pressed", _style(Color("#352345"), Color("#f2bc4c"), 15, 2, 1))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 4
	row.offset_top = 5
	row.offset_right = -3
	row.offset_bottom = -5
	row.add_theme_constant_override("separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_icon("offer", Color("#bc73ef"), Vector2(30, 34)))
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", -2)
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.add_child(_label("첫 보급", 14, WHITE))
	copy.add_child(_label("수정 %s" % _number(ProfileStore.OFFER_COST_GEMS), 11, GOLD))
	row.add_child(copy)
	button.add_child(row)
	button.disabled = bool(profile.get("offer_purchased"))
	button.pressed.connect(func() -> void: offer_requested.emit())
	add_child(button)
	refs["offer_card"] = button

func _build_rewards() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.045, 0.09, 0.18, 0.95), Color("#a5c5e9"), 16, 2, 5))
	add_child(panel)
	refs["rewards_panel"] = panel
	var body := _margin(panel, 7, 4, 7, 4)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	body.add_child(stack)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 3)
	heading.add_child(_icon("reward", GOLD, Vector2(20, 19)))
	var title := _label("챕터 진행 보상", 16, WHITE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var details := Button.new()
	details.text = "상세  ›"
	details.add_theme_font_size_override("font_size", roundi(12 * _text_scale()))
	details.custom_minimum_size = Vector2(54, 26) * _text_scale()
	_button_style(details, Color("#24496e"), Color("#83b3dc"), 9, 1)
	details.pressed.connect(func() -> void: reward_requested.emit())
	heading.add_child(details)
	stack.add_child(heading)
	var progress := ProgressBar.new()
	progress.show_percentage = false
	progress.custom_minimum_size.y = 6 * _text_scale()
	progress.min_value = 0
	progress.max_value = maxf(float(chapter.size()), 1.0)
	progress.value = clampf(float(profile.get("highest_stage_reached")), 0, progress.max_value)
	progress.add_theme_stylebox_override("background", _style(Color("#10213d"), Color(0.4, 0.6, 0.8, 0.4), 4, 1, 0))
	progress.add_theme_stylebox_override("fill", _style(Color("#ffd047"), Color("#fff1a0"), 4, 1, 0))
	stack.add_child(progress)
	var stages := HBoxContainer.new()
	stages.add_theme_constant_override("separation", 3)
	var count := maxi(chapter.size(), 1)
	for i in range(count):
		var index := i + 1
		var stage_button := Button.new()
		stage_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stage_button.custom_minimum_size.y = 48 * _text_scale()
		var claimed := bool(profile.call("has_claimed_stage_reward", index))
		var available := bool(profile.call("can_claim_stage_reward", index))
		var border := Color("#6fe3a6") if claimed else GOLD if available else Color("#637b99")
		var fill := Color(0.055, 0.24, 0.22, 0.96) if claimed else Color(0.24, 0.19, 0.09, 0.96) if available else Color(0.045, 0.12, 0.21, 0.96)
		_button_style(stage_button, fill, border, 9, 1)
		var stage_row := HBoxContainer.new()
		stage_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stage_row.offset_left = 2
		stage_row.offset_right = -2
		stage_row.alignment = BoxContainer.ALIGNMENT_CENTER
		stage_row.add_theme_constant_override("separation", 2)
		stage_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_row.add_child(_icon("chest", Color("#ffd05b") if i == 0 else Color("#87d6f2") if i == 1 else Color("#bd85f1"), Vector2(28, 28)))
		var status := "완료" if claimed else "받기" if available else "%02d" % index
		var label := _label("1-%d\n%s" % [index, status], 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		stage_row.add_child(label)
		stage_button.add_child(stage_row)
		stage_button.pressed.connect(func() -> void: reward_requested.emit())
		stages.add_child(stage_button)
	stack.add_child(stages)

func _build_start_action() -> void:
	var start := Button.new()
	start.focus_mode = Control.FOCUS_NONE
	start.add_theme_stylebox_override("normal", _style(Color("#ffd347"), Color("#fff3a4"), 26, 3, 9))
	start.add_theme_stylebox_override("hover", _style(Color("#ffe375"), Color("#fff7c3"), 26, 3, 10))
	start.add_theme_stylebox_override("pressed", _style(Color("#eaa72f"), Color("#fff0a0"), 26, 3, 3))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 4
	row.offset_top = 3
	row.offset_right = -4
	row.offset_bottom = -3
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_icon("power", Color("#f7ad29"), Vector2(55, 55)))
	var copy := VBoxContainer.new()
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", -3)
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := _label("전투 시작", 30, Color("#3a230b"), HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Color("#fff5cf"))
	title.add_theme_constant_override("outline_size", 1)
	copy.add_child(title)
	copy.add_child(_label("제1장 · 자동 진행", 14, Color("#694718"), HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(copy)
	start.add_child(row)
	start.pressed.connect(func() -> void: start_requested.emit())
	add_child(start)
	refs["start"] = start

	refs["gear_shortcut"] = _quick_button("gear", "장비", "gear")
	add_child(refs.gear_shortcut)
	refs["adventure_shortcut"] = _quick_button("adventure", "모험", "adventure")
	add_child(refs.adventure_shortcut)

func _build_bottom_nav() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.065, 0.13, 0.97), Color("#94b6df"), 17, 2, 7))
	add_child(panel)
	refs["bottom_nav"] = panel
	var margin := _margin(panel, 4, 3, 4, 4)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	margin.add_child(row)
	var tabs := [
		{"id":"shop", "name":"상점", "icon":"shop", "color":Color("#ee6c59")},
		{"id":"gear", "name":"장비", "icon":"gear", "color":Color("#c4b2ff")},
		{"id":"home", "name":"홈", "icon":"home", "color":Color("#ffd452")},
		{"id":"adventure", "name":"모험", "icon":"adventure", "color":Color("#64d8ef")},
		{"id":"growth", "name":"성장", "icon":"growth", "color":Color("#7ce885")}
	]
	for tab: Dictionary in tabs:
		var id := str(tab.id)
		var selected := id == "home"
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_stylebox_override("normal", _style(Color("#ffca48") if selected else Color(0.08, 0.16, 0.30, 0.98), Color("#fff0a0") if selected else Color("#5f80a7"), 13, 2 if selected else 1, 3))
		button.add_theme_stylebox_override("hover", _style(Color("#ffe071") if selected else Color("#213e68"), Color("#fff7c8") if selected else CYAN, 13, 2, 4))
		button.add_theme_stylebox_override("pressed", _style(Color("#e4a52d") if selected else Color("#102441"), GOLD, 13, 2, 1))
		var content := VBoxContainer.new()
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_top = 1
		content.offset_bottom = -1
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 0)
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(_icon(str(tab.icon), tab.color if selected else Color("#d9e7f4"), Vector2(37, 37)))
		content.add_child(_label(str(tab.name), 14, Color("#32200b") if selected else WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		button.add_child(content)
		button.pressed.connect(func() -> void: nav_requested.emit(id))
		row.add_child(button)

func _layout() -> void:
	if not refs.has("header") or size.x <= 0 or size.y <= 0:
		return
	var w := size.x
	var h := size.y
	var header: Control = refs.header
	header.position = Vector2(5, 5)
	header.size = Vector2(w - 10, h * 0.125)
	var logo: Control = refs.logo
	logo.position = Vector2(w * 0.22, h * 0.135)
	logo.size = Vector2(w * 0.56, h * 0.070)
	var chapter_panel: Control = refs.chapter_panel
	chapter_panel.position = Vector2(w * 0.075, h * 0.215)
	chapter_panel.size = Vector2(w * 0.85, h * 0.100)
	var hero: Control = refs.hero
	hero.position = Vector2(w * 0.16, h * 0.407)
	hero.size = Vector2(w * 0.68, h * 0.245)
	var side_w := minf(70.0 * _text_scale(), w * 0.16)
	var side_h := minf(65.0 * _text_scale(), h * 0.075)
	var left: Array = refs.left_actions
	for i in range(left.size()):
		var item: Control = left[i]
		item.position = Vector2(4, h * (0.325 + float(i) * 0.091))
		item.size = Vector2(side_w, side_h)
	var right: Array = refs.right_actions
	for i in range(right.size()):
		var item: Control = right[i]
		item.position = Vector2(w - side_w - 4, h * (0.325 + float(i) * 0.088))
		item.size = Vector2(side_w, side_h)
	var offer: Control = refs.offer_card
	offer.position = Vector2(5, h * 0.52)
	offer.size = Vector2(minf(104.0 * _text_scale(), w * 0.34), h * 0.086)
	var rewards: Control = refs.rewards_panel
	rewards.position = Vector2(7, h * 0.665)
	rewards.size = Vector2(w - 14, h * 0.092)
	var start: Control = refs.start
	var side_action_w := 115.0
	var start_y := h * 0.768
	var action_h := h * 0.118
	start.position = Vector2(side_action_w + 9, start_y)
	start.size = Vector2(w - side_action_w * 2.0 - 18, action_h)
	var gear: Control = refs.gear_shortcut
	gear.position = Vector2(3, start_y + (action_h - side_h) * 0.5)
	gear.size = Vector2(side_action_w, side_h)
	var adventure: Control = refs.adventure_shortcut
	adventure.position = Vector2(w - side_action_w - 3, start_y + (action_h - side_h) * 0.5)
	adventure.size = Vector2(side_action_w, side_h)
	var nav: Control = refs.bottom_nav
	nav.position = Vector2(0, h * 0.90)
	nav.size = Vector2(w, h * 0.10)

func _next_stage() -> int:
	if chapter.is_empty():
		return 1
	if bool(profile.get("chapter_cleared")):
		return chapter.size()
	return clampi(int(profile.get("highest_stage_reached")) + 1, 1, chapter.size())

func _icon(kind: String, color: Color, minimum: Vector2) -> Control:
	var icon := Control.new()
	icon.set_script(load("res://scripts/ui/home_icon.gd"))
	icon.set("kind", kind)
	icon.set("tint", color)
	icon.custom_minimum_size = minimum * _text_scale()
	return icon

func _label(text_value: String, base_size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", roundi(float(base_size) * _text_scale()))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.12, 0.82))
	label.add_theme_constant_override("outline_size", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _text_scale() -> float:
	var physical_width := float(DisplayServer.window_get_size().x)
	if physical_width <= 0:
		physical_width = 450.0
	return clampf(1.55 * sqrt(450.0 / physical_width), 1.4, 1.9)

func _button_style(button: Button, fill: Color, border: Color, radius: int, shadow: int = 3) -> void:
	button.add_theme_stylebox_override("normal", _style(fill, border, radius, 1, shadow))
	button.add_theme_stylebox_override("hover", _style(fill.lightened(0.13), border.lightened(0.12), radius, 2, shadow + 1))
	button.add_theme_stylebox_override("pressed", _style(fill.darkened(0.16), border, radius, 2, 1))
	button.add_theme_color_override("font_color", WHITE)
	button.add_theme_color_override("font_hover_color", WHITE)
	button.add_theme_color_override("font_pressed_color", WHITE)
	button.focus_mode = Control.FOCUS_NONE

func _style(fill: Color, border: Color, radius: int, width: int, shadow: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0.005, 0.018, 0.045, 0.60)
	style.shadow_size = shadow
	style.shadow_offset = Vector2(0, 3)
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.2
	return style

func _margin(parent: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
	parent.add_child(margin)
	return margin

func _number(value: int) -> String:
	var raw := str(value)
	var output := ""
	for i in range(raw.length()):
		if i > 0 and (raw.length() - i) % 3 == 0:
			output += ","
		output += raw[i]
	return output
