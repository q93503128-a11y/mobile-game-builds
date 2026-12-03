extends Control

signal start_requested
signal reward_requested
signal offer_requested
signal nav_requested(section: String)

const ICONS := {
	"orb": "orb_logo",
	"coin": "coin",
	"gem": "gem",
	"parts": "growth_token",
	"chest_gold": "chest_gold",
	"chest_blue": "chest_blue",
	"chest_purple": "chest_purple",
	"offer": "chest_gift",
	"shop": "shop",
	"gear": "armor",
	"home": "home",
	"adventure": "compass",
	"growth": "growth",
	"power": "swords"
}

const ICON_ROOT := "res://assets/home/icons/"
const FRAME_ROOT := "res://assets/home/frames/"
const HOME_FONT_PATH := "res://assets/fonts/NotoSansKR-Variable.ttf"

const WHITE := Color("#fff8e9")
const MUTED := Color("#c8d9eb")
const GOLD := Color("#ffd452")

var profile: Node
var chapter: Array = []
var refs: Dictionary = {}
var _home_font: FontVariation


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout)
	var source_font := load(HOME_FONT_PATH) as FontFile
	_home_font = FontVariation.new()
	_home_font.base_font = source_font
	_home_font.variation_opentype = {"wght": 900.0}
	_home_font.variation_embolden = 1.2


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

	var shadow := _svg_rect("character_shadow.svg")
	add_child(shadow)
	refs["character_shadow"] = shadow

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
	_build_offer()
	_build_rewards()
	_build_start_action()
	_build_bottom_nav()


func _build_header() -> void:
	var header := Control.new()
	_add_nine_patch(header, FRAME_ROOT + "panel_navy.svg", Vector4i(44, 44, 44, 44))
	add_child(header)
	refs["header"] = header

	var profile_row := HBoxContainer.new()
	profile_row.add_theme_constant_override("separation", 8)
	profile_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(profile_row)
	refs["profile_row"] = profile_row

	var portrait := Control.new()
	portrait.custom_minimum_size = Vector2(58, 58)
	_add_nine_patch(portrait, FRAME_ROOT + "button_gold.svg", Vector4i(42, 42, 42, 42))
	var avatar := _icon("orb", Vector2(45, 45))
	avatar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar.offset_left = 5
	avatar.offset_top = 5
	avatar.offset_right = -5
	avatar.offset_bottom = -5
	portrait.add_child(avatar)
	profile_row.add_child(portrait)

	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	identity.add_theme_constant_override("separation", -1)
	identity.mouse_filter = Control.MOUSE_FILTER_IGNORE
	identity.add_child(_label("초록의 기사", 20, WHITE))
	identity.add_child(_label("Lv. 1  ·  숲의 수호자", 12, MUTED))
	profile_row.add_child(identity)

	var power := Control.new()
	_add_nine_patch(power, FRAME_ROOT + "button_blue.svg", Vector4i(42, 42, 42, 42))
	header.add_child(power)
	refs["power_panel"] = power
	var power_row := HBoxContainer.new()
	power_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	power_row.offset_left = 8
	power_row.offset_top = 4
	power_row.offset_right = -7
	power_row.offset_bottom = -4
	power_row.alignment = BoxContainer.ALIGNMENT_CENTER
	power_row.add_theme_constant_override("separation", 4)
	power_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power.add_child(power_row)
	power_row.add_child(_icon("power", Vector2(42, 42)))
	var power_copy := VBoxContainer.new()
	power_copy.alignment = BoxContainer.ALIGNMENT_CENTER
	power_copy.add_theme_constant_override("separation", -1)
	power_copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_copy.add_child(_label("전투력", 14, GOLD))
	power_copy.add_child(_label(_number(profile.combat_power()), 20, WHITE))
	power_row.add_child(power_copy)

	var wallet_row := HBoxContainer.new()
	wallet_row.add_theme_constant_override("separation", 6)
	header.add_child(wallet_row)
	refs["wallet_row"] = wallet_row
	for item: Dictionary in [
		{"key": "coin", "value": int(profile.gold)},
		{"key": "gem", "value": int(profile.gems)},
		{"key": "parts", "value": int(profile.parts)}
	]:
		var chip := _wallet_chip(str(item.key), int(item.value))
		wallet_row.add_child(chip)


func _wallet_chip(kind: String, value: int) -> Button:
	var button := _framed_button(FRAME_ROOT + "resource_chip.svg", Vector4i(28, 24, 28, 24))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 9
	row.offset_top = 3
	row.offset_right = -8
	row.offset_bottom = -3
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	row.add_child(_icon(kind, Vector2(35, 35)))
	var amount := _label(_number(value), 18, WHITE)
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(amount)
	row.add_child(_svg_rect("plus_badge.svg", Vector2(30, 30)))
	button.pressed.connect(func() -> void: offer_requested.emit())
	return button


func _build_logo() -> void:
	var logo := Control.new()
	add_child(logo)
	refs["logo"] = logo
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.add_child(row)
	row.add_child(_icon("orb", Vector2(64, 64)))
	var wordmark := _label("ORBRAWL", 42, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	wordmark.add_theme_color_override("font_outline_color", Color("#171b51"))
	wordmark.add_theme_constant_override("outline_size", 5)
	row.add_child(wordmark)


func _build_chapter_selector() -> void:
	var selector := Control.new()
	add_child(selector)
	refs["chapter_selector"] = selector
	var copy := VBoxContainer.new()
	copy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", -2)
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selector.add_child(copy)
	copy.add_child(_label("제1장", 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var chapter_title := _label("초록의 회랑", 31, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	chapter_title.add_theme_color_override("font_outline_color", Color("#0b1b3b"))
	chapter_title.add_theme_constant_override("outline_size", 5)
	copy.add_child(chapter_title)
	var next_stage := _next_stage()
	var stage_title := str(chapter[next_stage - 1].get("title", "첫 대결")) if not chapter.is_empty() else "첫 대결"
	copy.add_child(_label("다음 교전  1-%d  ·  %s" % [next_stage, stage_title], 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER))

	var previous := _chapter_arrow("‹")
	add_child(previous)
	refs["chapter_previous"] = previous
	previous.pressed.connect(func() -> void: nav_requested.emit("adventure"))
	var next := _chapter_arrow("›")
	add_child(next)
	refs["chapter_next"] = next
	next.pressed.connect(func() -> void: nav_requested.emit("adventure"))


func _chapter_arrow(glyph: String) -> Button:
	var button := _framed_button(FRAME_ROOT + "button_blue.svg", Vector4i(42, 42, 42, 42))
	button.focus_mode = Control.FOCUS_NONE
	var label := _label(glyph, 35, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(label)
	return button


func _build_offer() -> void:
	var purchased := bool(profile.get("offer_purchased"))
	var offer := _framed_button(FRAME_ROOT + "panel_offer.svg", Vector4i(40, 40, 40, 40))
	offer.focus_mode = Control.FOCUS_NONE
	add_child(offer)
	refs["offer_card"] = offer
	var offer_icon := _icon("offer", Vector2(53, 53))
	offer.add_child(offer_icon)
	refs["offer_icon"] = offer_icon
	var offer_label := _label("초보 패키지", 11, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	offer.add_child(offer_label)
	refs["offer_label"] = offer_label
	offer.disabled = purchased
	offer.modulate = Color(0.65, 0.72, 0.83, 1.0) if purchased else Color.WHITE
	if purchased:
		offer_label.text = "수령 완료"
	offer.pressed.connect(func() -> void: offer_requested.emit())


func _build_rewards() -> void:
	var panel := Control.new()
	_add_nine_patch(panel, FRAME_ROOT + "panel_navy.svg", Vector4i(44, 44, 44, 44))
	add_child(panel)
	refs["rewards_panel"] = panel

	var title_icon := _icon("chest_gold", Vector2(30, 30))
	panel.add_child(title_icon)
	refs["rewards_title_icon"] = title_icon
	var title := _label("챕터 진척도 보상", 19, WHITE)
	panel.add_child(title)
	refs["rewards_title"] = title

	var track := _nine_patch(FRAME_ROOT + "progress_track.svg", Vector4i(24, 22, 24, 22))
	panel.add_child(track)
	refs["progress_track"] = track
	var fill := _nine_patch(FRAME_ROOT + "progress_fill.svg", Vector4i(22, 20, 22, 20))
	panel.add_child(fill)
	refs["progress_fill"] = fill

	var reward_buttons: Array[Button] = []
	var reward_icons: Array[TextureRect] = []
	var reward_labels: Array[Label] = []
	var count := maxi(chapter.size(), 1)
	for index in range(count):
		var button := _framed_button("", Vector4i.ZERO)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func() -> void: reward_requested.emit())
		panel.add_child(button)
		var chest_key: String = ["chest_gold", "chest_blue", "chest_purple"][mini(index, 2)]
		var chest := _icon(chest_key, Vector2(56, 56))
		button.add_child(chest)
		var badge := _svg_rect("claim_check.svg", Vector2(21, 21))
		button.add_child(badge)
		var stage_index := index + 1
		var stage_label := _label("1-%d\n잠김" % stage_index, 12, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		panel.add_child(stage_label)
		reward_buttons.append(button)
		reward_icons.append(chest)
		reward_labels.append(stage_label)
	refs["reward_buttons"] = reward_buttons
	refs["reward_icons"] = reward_icons
	refs["reward_labels"] = reward_labels
	refs["stage_count"] = count


func _build_start_action() -> void:
	var start := _framed_button(FRAME_ROOT + "button_gold_cta.svg", Vector4i(70, 58, 70, 58))
	start.focus_mode = Control.FOCUS_NONE
	add_child(start)
	refs["start"] = start
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start.add_child(row)
	row.add_child(_icon("power", Vector2(61, 61)))
	var title := _label("전투 시작", 36, Color("#3b270a"), HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Color("#fff0a0"))
	title.add_theme_constant_override("outline_size", 2)
	row.add_child(title)
	start.pressed.connect(func() -> void: start_requested.emit())


func _build_bottom_nav() -> void:
	var panel := Control.new()
	_add_nine_patch(panel, FRAME_ROOT + "panel_navy.svg", Vector4i(44, 44, 44, 44))
	add_child(panel)
	refs["bottom_nav"] = panel
	var tabs := [
		{"id": "shop", "name": "상점", "icon": "shop"},
		{"id": "gear", "name": "장비", "icon": "gear"},
		{"id": "home", "name": "홈", "icon": "home"},
		{"id": "adventure", "name": "모험", "icon": "adventure"},
		{"id": "growth", "name": "성장", "icon": "growth"}
	]
	var nav_buttons: Array[Button] = []
	for tab: Dictionary in tabs:
		var selected := str(tab.id) == "home"
		var frame_path := FRAME_ROOT + ("button_gold.svg" if selected else "button_blue.svg")
		var button := _framed_button(frame_path, Vector4i(42, 42, 42, 42))
		button.focus_mode = Control.FOCUS_NONE
		panel.add_child(button)
		var content := VBoxContainer.new()
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_top = 3
		content.offset_bottom = -1
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", -1)
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(_icon(str(tab.icon), Vector2(66, 66)))
		var label_color := Color("#3b270a") if selected else WHITE
		content.add_child(_label(str(tab.name), 20, label_color, HORIZONTAL_ALIGNMENT_CENTER))
		button.add_child(content)
		var tab_id := str(tab.id)
		button.pressed.connect(func() -> void: nav_requested.emit(tab_id))
		nav_buttons.append(button)
	refs["nav_buttons"] = nav_buttons


func _layout() -> void:
	if not refs.has("header") or size.x <= 0.0 or size.y <= 0.0:
		return
	var w := size.x
	var h := size.y
	var scale := _text_scale()
	var compact_width := DisplayServer.window_get_size().x < 360
	var narrow_window := DisplayServer.window_get_size().x < 500

	var header: Control = refs.header
	header.position = Vector2(5, 5)
	header.size = Vector2(w - 10, h * 0.128)
	var profile_row: Control = refs.profile_row
	profile_row.position = Vector2(11, 7)
	profile_row.size = Vector2(w * 0.56, 62)
	var power_panel: Control = refs.power_panel
	power_panel.position = Vector2(w - 205, 7)
	power_panel.size = Vector2(195, 62)
	var wallet_row: Control = refs.wallet_row
	wallet_row.position = Vector2(10, 75)
	wallet_row.size = Vector2(w - 20, 57)

	var logo: Control = refs.logo
	logo.position = Vector2(w * 0.20, h * 0.128)
	logo.size = Vector2(w * 0.60, h * 0.073)
	var chapter_selector: Control = refs.chapter_selector
	chapter_selector.position = Vector2(w * 0.17, h * 0.205)
	chapter_selector.size = Vector2(w * 0.66, h * 0.13)
	var arrow_size := Vector2(48, 57) * scale
	var previous: Control = refs.chapter_previous
	previous.position = Vector2(w * 0.085, h * 0.235)
	previous.size = arrow_size
	var next: Control = refs.chapter_next
	next.position = Vector2(w - w * 0.085 - arrow_size.x, h * 0.235)
	next.size = arrow_size

	var shadow: Control = refs.character_shadow
	shadow.position = Vector2(w * 0.31, h * 0.555)
	shadow.size = Vector2(w * 0.38, h * 0.035)
	var hero: Control = refs.hero
	var hero_width := w * (0.42 if compact_width else 0.48 if narrow_window else 0.50)
	hero.position = Vector2((w - hero_width) * 0.5, h * 0.39)
	hero.size = Vector2(hero_width, h * 0.185)

	var offer: Control = refs.offer_card
	var offer_icon: TextureRect = refs.offer_icon
	var offer_label: Label = refs.offer_label
	if compact_width:
		offer.position = Vector2(w * 0.01, h * 0.425)
		offer.size = Vector2(w * 0.28, h * 0.09)
		var icon_size := minf(32.0, minf(offer.size.x * 0.38, offer.size.y * 0.60))
		offer_icon.position = Vector2(3, (offer.size.y - icon_size) * 0.5)
		offer_icon.size = Vector2(icon_size, icon_size)
		offer_label.text = "수령 완료" if bool(profile.get("offer_purchased")) else "패키지"
		offer_label.position = Vector2(icon_size + 7, 4)
		offer_label.size = Vector2(offer.size.x - icon_size - 11, offer.size.y - 8)
		offer_label.add_theme_font_size_override("font_size", roundi(13.0 * minf(scale, 1.40)))
	else:
		offer.position = Vector2(w * 0.025, h * 0.425)
		offer.size = Vector2(w * 0.245, h * 0.088)
		offer_icon.position = Vector2(4, (offer.size.y - 50) * 0.5)
		offer_icon.size = Vector2(50, 50)
		offer_label.text = "수령 완료" if bool(profile.get("offer_purchased")) else "초보 패키지"
		offer_label.position = Vector2(52, 4)
		offer_label.size = Vector2(offer.size.x - 58, offer.size.y - 8)

	var rewards: Control = refs.rewards_panel
	rewards.position = Vector2(w * 0.035, h * 0.56)
	rewards.size = Vector2(w * 0.93, h * 0.12)
	_layout_rewards()

	var start: Control = refs.start
	start.position = Vector2(w * 0.18, h * 0.70)
	start.size = Vector2(w * 0.64, h * 0.13)

	var nav: Control = refs.bottom_nav
	nav.position = Vector2(0, h * 0.88)
	nav.size = Vector2(w, h * 0.12)
	var nav_buttons: Array = refs.nav_buttons
	var nav_width := (w - 12.0) / float(nav_buttons.size())
	for index in range(nav_buttons.size()):
		var button: Control = nav_buttons[index]
		var selected := index == 2
		button.position = Vector2(6.0 + nav_width * index, 5.0 if not selected else -7.0)
		button.size = Vector2(nav_width, nav.size.y - 10.0 + (12.0 if selected else 0.0))


func _layout_rewards() -> void:
	var panel: Control = refs.rewards_panel
	var panel_size := panel.size
	var title_icon: Control = refs.rewards_title_icon
	title_icon.position = Vector2(10, 10)
	title_icon.size = Vector2(25, 25)
	var title: Control = refs.rewards_title
	title.text = "챕터 진행\n보상"
	title.position = Vector2(38, 5)
	title.size = Vector2(190, 58)
	title.add_theme_font_size_override("font_size", roundi(16.0 * minf(_text_scale(), 1.55)))

	var chest_size := 56.0
	var first_center := 270.0
	var last_center := panel_size.x - 42.0
	var track_x := first_center
	var track_width := maxf(last_center - first_center, 1.0)
	var track_y := 73.0
	var track_height := 14.0
	var track: NinePatchRect = refs.progress_track
	track.position = Vector2(track_x, track_y)
	track.size = Vector2(track_width, track_height)
	var fill: NinePatchRect = refs.progress_fill
	var count := maxi(int(refs.stage_count), 1)
	var reached := clampf(float(profile.get("highest_stage_reached")), 0.0, float(count))
	var progress_ratio := reached / float(count)
	fill.visible = progress_ratio > 0.0
	fill.position = Vector2(track_x, track_y)
	fill.size = Vector2(maxf(track_height, track_width * progress_ratio), track_height)
	fill.size.x = minf(fill.size.x, track_width)

	var buttons: Array = refs.reward_buttons
	var icons: Array = refs.reward_icons
	var labels: Array = refs.reward_labels
	var interval := track_width / float(maxi(count - 1, 1))
	for index in range(count):
		var center_x := track_x + (interval * index if count > 1 else track_width * 0.5)
		var button: Control = buttons[index]
		button.position = Vector2(center_x - chest_size * 0.5, track_y - chest_size * 0.5)
		button.size = Vector2(chest_size, chest_size)
		var icon: TextureRect = icons[index]
		icon.position = Vector2.ZERO
		icon.size = Vector2(chest_size, chest_size)
		var stage_index := index + 1
		var claimed := bool(profile.call("has_claimed_stage_reward", stage_index))
		var available := bool(profile.call("can_claim_stage_reward", stage_index))
		icon.modulate = Color.WHITE if available or claimed else Color(0.58, 0.68, 0.80, 1.0)
		var stage_label: Label = labels[index]
		stage_label.text = "1-%d" % stage_index
		stage_label.position = Vector2(center_x - 35.0, panel_size.y - 52.0)
		stage_label.size = Vector2(70, 25)
		stage_label.add_theme_font_size_override("font_size", roundi(14.0 * minf(_text_scale(), 1.55)))
		var status := "완료" if claimed else "받기" if available else "잠김"
		button.tooltip_text = "1-%d · %s" % [stage_index, status]
		var badge: TextureRect = button.get_child(1) as TextureRect
		badge.visible = claimed
		badge.position = Vector2(chest_size - 20.0, chest_size - 20.0)
		badge.size = Vector2(20, 20)


func _next_stage() -> int:
	if chapter.is_empty():
		return 1
	if bool(profile.get("chapter_cleared")):
		return chapter.size()
	return clampi(int(profile.get("highest_stage_reached")) + 1, 1, chapter.size())


func _icon(kind: String, minimum: Vector2) -> TextureRect:
	var icon_name := str(ICONS.get(kind, ""))
	var icon := TextureRect.new()
	icon.texture = load(ICON_ROOT + icon_name + ".png") as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = minimum
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _svg_rect(file_name: String, minimum: Vector2 = Vector2.ZERO) -> TextureRect:
	var image := TextureRect.new()
	image.texture = load(FRAME_ROOT + file_name) as Texture2D
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = minimum
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image


func _nine_patch(path: String, margins: Vector4i) -> NinePatchRect:
	var frame := NinePatchRect.new()
	frame.texture = load(path) as Texture2D
	frame.patch_margin_left = margins.x
	frame.patch_margin_top = margins.y
	frame.patch_margin_right = margins.z
	frame.patch_margin_bottom = margins.w
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return frame


func _add_nine_patch(parent: Control, path: String, margins: Vector4i) -> NinePatchRect:
	var frame := _nine_patch(path, margins)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(frame)
	return frame


func _framed_button(path: String, margins: Vector4i) -> Button:
	var button := Button.new()
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color(1, 1, 1, 0))
	button.add_theme_color_override("font_hover_color", Color(1, 1, 1, 0))
	button.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 0))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if not path.is_empty():
		var frame := _add_nine_patch(button, path, margins)
		button.button_down.connect(func() -> void: frame.modulate = Color(0.82, 0.87, 0.94, 1.0))
		button.button_up.connect(func() -> void: frame.modulate = Color.WHITE)
	return button


func _label(text_value: String, base_size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", _home_font)
	label.add_theme_font_size_override("font_size", roundi(float(base_size) * _text_scale()))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.025, 0.055, 0.12, 0.88))
	label.add_theme_constant_override("outline_size", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _text_scale() -> float:
	var physical_width := float(DisplayServer.window_get_size().x)
	if physical_width <= 0.0:
		physical_width = 450.0
	return clampf(1.55 * sqrt(450.0 / physical_width), 1.40, 1.90)


func _number(value: int) -> String:
	var raw := str(value)
	var output := ""
	for index in range(raw.length()):
		if index > 0 and (raw.length() - index) % 3 == 0:
			output += ","
		output += raw[index]
	return output
