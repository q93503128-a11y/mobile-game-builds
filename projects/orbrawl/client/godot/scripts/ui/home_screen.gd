extends Control

signal start_requested
signal reward_requested
signal offer_requested
signal nav_requested(section: String)

const ASSET_ROOT := "res://assets/home/capybara_review/"
const ICON_ROOT := ASSET_ROOT + "icons/"
const TILE_ROOT := ASSET_ROOT + "nav_tiles/"
const FRAME_ROOT := ASSET_ROOT + "frames/"
const HOME_FONT_PATH := "res://assets/fonts/NotoSansKR-Variable.ttf"
const ICONS := {
	"orb": "profile_orb", "coin": "currency_coin", "gem": "currency_gem", "parts": "currency_parts",
	"chest_gold": "reward_chest_gold", "chest_blue": "reward_chest_blue", "chest_purple": "reward_chest_purple",
	"gift": "gift_parcel", "bundle": "offer_bundle", "shop": "shortcut_shop", "gear": "shortcut_equipment",
	"home": "shortcut_home", "adventure": "shortcut_adventure", "growth": "shortcut_growth",
	"rewards": "shortcut_rewards", "swords": "weapon_swords"
}
const TABS := [
	{"id": "shop", "name": "상점", "icon": "shop", "tile": "shop_tile"},
	{"id": "gear", "name": "장비", "icon": "gear", "tile": "equipment_tile"},
	{"id": "home", "name": "홈", "icon": "home", "tile": "home_selected_tile"},
	{"id": "adventure", "name": "모험", "icon": "adventure", "tile": "adventure_tile"},
	{"id": "growth", "name": "성장", "icon": "growth", "tile": "growth_tile"}
]
const WHITE := Color("#fff5e8")
const GOLD := Color("#ffe07a")
const INK := Color("#160b14")
const CREAM_INK := Color("#44240d")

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
	_home_font.variation_embolden = 0.8


func setup(profile_data: Node, chapter_data: Array) -> void:
	profile = profile_data
	chapter = chapter_data.duplicate(true)
	_build()
	call_deferred("_layout")


func _build() -> void:
	var background := _texture_asset(ASSET_ROOT + "twilight_arena.png", TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var shadow := _frame_texture("hero_ground_shadow.svg")
	add_child(shadow)
	refs["character_shadow"] = shadow
	var hero := _texture_asset("res://assets/home/orb_knight_hero.png")
	add_child(hero)
	refs["hero"] = hero

	_build_header()
	_build_rewards()
	_build_chapter_selector()
	_build_offer()
	_build_side_shortcuts()
	_build_support_actions()
	_build_side_major_actions()
	_build_start_action()
	_build_status_strip()
	_build_bottom_nav()
	_build_content_menu()


func _build_header() -> void:
	var header := Control.new()
	_add_nine_patch(header, FRAME_ROOT + "header_plate.svg", Vector4i(42, 38, 42, 38))
	add_child(header)
	refs["header"] = header
	var profile_row := Control.new()
	profile_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(profile_row)
	refs["profile_row"] = profile_row
	var portrait := Control.new()
	_add_nine_patch(portrait, FRAME_ROOT + "avatar_frame.svg", Vector4i(42, 42, 42, 42))
	profile_row.add_child(portrait)
	refs["portrait_frame"] = portrait
	var avatar := _icon("orb", Vector2(48, 48))
	portrait.add_child(avatar)
	refs["avatar"] = avatar
	var identity_name := _label("초록의 기사", 18, WHITE, HORIZONTAL_ALIGNMENT_LEFT, 4)
	profile_row.add_child(identity_name)
	refs["identity_name"] = identity_name
	var level_label := _label("Lv. 1", 13, GOLD, HORIZONTAL_ALIGNMENT_LEFT, 3)
	profile_row.add_child(level_label)
	refs["level_label"] = level_label
	var power_panel := Control.new()
	profile_row.add_child(power_panel)
	refs["power_panel"] = power_panel
	var power_icon := _icon("swords", Vector2(22, 22))
	power_panel.add_child(power_icon)
	refs["power_icon"] = power_icon
	var power_value := _label(_number(int(profile.call("combat_power"))), 16, WHITE, HORIZONTAL_ALIGNMENT_LEFT, 3)
	power_panel.add_child(power_value)
	refs["power_value"] = power_value
	var wallet_row := HBoxContainer.new()
	wallet_row.add_theme_constant_override("separation", 5)
	wallet_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(wallet_row)
	refs["wallet_row"] = wallet_row
	for item: Dictionary in [
		{"key": "gem", "value": int(profile.get("gems"))},
		{"key": "coin", "value": int(profile.get("gold"))},
		{"key": "parts", "value": int(profile.get("parts"))}
	]:
		wallet_row.add_child(_wallet_chip(str(item.key), int(item.value)))


func _wallet_chip(kind: String, value: int) -> Button:
	var button := _empty_button()
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add_nine_patch(button, FRAME_ROOT + "currency_chip.svg", Vector4i(43, 39, 43, 39))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 6
	row.offset_top = 2
	row.offset_right = -5
	row.offset_bottom = -2
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	row.add_child(_icon(kind, Vector2(34, 34)))
	var amount := _label(_wallet_number(value), 15, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(amount)
	row.add_child(_frame_texture("plus_badge.svg", Vector2(24, 24)))
	button.pressed.connect(func() -> void: offer_requested.emit())
	return button


func _build_rewards() -> void:
	var panel := Control.new()
	add_child(panel)
	refs["rewards_panel"] = panel
	var banner := _texture_asset(ASSET_ROOT + "chapter_event_banner.png")
	panel.add_child(banner)
	refs["reward_banner_art"] = banner
	var banner_button := _empty_button()
	panel.add_child(banner_button)
	banner_button.pressed.connect(func() -> void: reward_requested.emit())
	refs["reward_banner_button"] = banner_button
	var title := _label("챕터 보상", 18, Color("#fff1ad"), HORIZONTAL_ALIGNMENT_CENTER, 5)
	panel.add_child(title)
	refs["rewards_title"] = title
	var progress_label := _label("0/0", 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	panel.add_child(progress_label)
	refs["progress_label"] = progress_label
	var track := _nine_patch(FRAME_ROOT + "reward_track.svg", Vector4i(34, 22, 34, 22))
	panel.add_child(track)
	refs["progress_track"] = track
	var fill := _nine_patch(FRAME_ROOT + "reward_fill.svg", Vector4i(30, 21, 30, 21))
	panel.add_child(fill)
	refs["progress_fill"] = fill
	var reward_buttons: Array[Button] = []
	var reward_icons: Array[TextureRect] = []
	var reward_badges: Array[TextureRect] = []
	var reward_labels: Array[Label] = []
	var chest_keys: Array[String] = ["chest_gold", "chest_blue", "chest_purple"]
	var count := maxi(chapter.size(), 1)
	for index in range(count):
		var button := _empty_button()
		button.pressed.connect(func() -> void: reward_requested.emit())
		panel.add_child(button)
		var chest := _icon(chest_keys[mini(index, chest_keys.size() - 1)], Vector2(56, 56))
		button.add_child(chest)
		var badge := _frame_texture("claim_check.svg", Vector2(22, 22))
		button.add_child(badge)
		var stage_label := _label("1-%d" % (index + 1), 12, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
		panel.add_child(stage_label)
		reward_buttons.append(button)
		reward_icons.append(chest)
		reward_badges.append(badge)
		reward_labels.append(stage_label)
	refs["reward_buttons"] = reward_buttons
	refs["reward_icons"] = reward_icons
	refs["reward_badges"] = reward_badges
	refs["reward_labels"] = reward_labels
	refs["stage_count"] = count


func _build_chapter_selector() -> void:
	var selector := Control.new()
	add_child(selector)
	refs["chapter_selector"] = selector
	var chapter_number := _label("제1장", 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 4)
	selector.add_child(chapter_number)
	refs["chapter_number"] = chapter_number
	var chapter_title := _label("초록의 회랑", 34, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 6)
	selector.add_child(chapter_title)
	refs["chapter_title"] = chapter_title
	var stage_title := _label("다음 교전  1-1  ·  첫 대결", 16, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	selector.add_child(stage_title)
	refs["stage_title"] = stage_title
	var previous := _chapter_arrow("left")
	add_child(previous)
	refs["chapter_previous"] = previous
	previous.pressed.connect(func() -> void: nav_requested.emit("adventure"))
	var next := _chapter_arrow("right")
	add_child(next)
	refs["chapter_next"] = next
	next.pressed.connect(func() -> void: nav_requested.emit("adventure"))


func _chapter_arrow(direction: String) -> Button:
	var button := _empty_button()
	var icon := _frame_texture("chapter_arrow_%s.svg" % direction)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(icon)
	return button


func _build_offer() -> void:
	var offer := _empty_button()
	add_child(offer)
	refs["offer_card"] = offer
	var icon := _icon("bundle", Vector2(54, 54))
	offer.add_child(icon)
	refs["offer_icon"] = icon
	var label := _label("초보 보급품", 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 5)
	offer.add_child(label)
	refs["offer_label"] = label
	offer.set_meta("home_icon", icon)
	offer.set_meta("home_label", label)
	var purchased := bool(profile.get("offer_purchased"))
	offer.disabled = purchased
	if purchased:
		label.text = "수령 완료"
		icon.modulate = Color(0.72, 0.72, 0.78, 1.0)
	offer.pressed.connect(func() -> void: offer_requested.emit())


func _build_side_shortcuts() -> void:
	var left_actions: Array[Button] = [
		_shortcut_button("growth", "성장", "growth"),
		_shortcut_button("rewards", "보상", "rewards"),
		refs.offer_card as Button
	]
	var right_actions: Array[Button] = [
		_shortcut_button("adventure", "모험", "adventure"),
		_shortcut_button("gear", "장비", "gear"),
		_shortcut_button("shop", "상점", "shop")
	]
	for button in left_actions:
		if button.get_parent() == null:
			add_child(button)
	for button in right_actions:
		add_child(button)
	refs["left_actions"] = left_actions
	refs["right_actions"] = right_actions
	refs["growth_shortcut"] = left_actions[0]
	refs["reward_shortcut"] = left_actions[1]
	refs["adventure_shortcut"] = right_actions[0]
	refs["gear_shortcut"] = right_actions[1]


func _shortcut_button(icon_kind: String, title: String, action: String) -> Button:
	var button := _empty_button()
	var icon := _icon(icon_kind, Vector2(60, 60))
	button.add_child(icon)
	var label := _label(title, 15, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 5)
	button.add_child(label)
	button.set_meta("home_icon", icon)
	button.set_meta("home_label", label)
	button.pressed.connect(func() -> void: _activate_action(action))
	return button


func _build_support_actions() -> void:
	var reward := _shortcut_button("gift", "진척 보상", "rewards")
	var journey := _shortcut_button("adventure", "모험", "adventure")
	add_child(reward)
	add_child(journey)
	refs["support_buttons"] = [reward, journey]


func _build_side_major_actions() -> void:
	var growth := _major_shortcut(ASSET_ROOT + "growth_shortcut.png", "growth", "성장", "growth", WHITE)
	add_child(growth)
	refs["left_major_button"] = growth
	var adventure := _major_shortcut(ASSET_ROOT + "adventure_shortcut.png", "adventure", "모험", "adventure", WHITE)
	add_child(adventure)
	refs["right_major_button"] = adventure


func _major_shortcut(background_path: String, icon_kind: String, title: String, action: String, text_color: Color) -> Button:
	var button := _empty_button()
	var background := _texture_asset(background_path)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(background)
	var icon := _icon(icon_kind, Vector2(62, 62))
	button.add_child(icon)
	var label := _label(title, 17, text_color, HORIZONTAL_ALIGNMENT_CENTER, 4)
	button.add_child(label)
	button.set_meta("major_icon", icon)
	button.set_meta("major_label", label)
	button.pressed.connect(func() -> void: _activate_action(action))
	return button


func _build_start_action() -> void:
	var start := _empty_button()
	var button_art := _texture_asset(ASSET_ROOT + "primary_start_button.png")
	button_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	start.add_child(button_art)
	start.button_down.connect(func() -> void: button_art.modulate = Color(0.92, 0.82, 0.62, 1.0))
	start.button_up.connect(func() -> void: button_art.modulate = Color.WHITE)
	add_child(start)
	refs["start"] = start
	refs["start_art"] = button_art
	var sword := _icon("swords", Vector2(58, 58))
	start.add_child(sword)
	refs["start_icon"] = sword
	var title := _label("전투 시작", 35, CREAM_INK, HORIZONTAL_ALIGNMENT_LEFT, 2)
	title.add_theme_color_override("font_outline_color", Color("#fff4b7"))
	start.add_child(title)
	refs["start_title"] = title
	var detail := _label("제1장 · 다음 교전 1-1", 15, CREAM_INK, HORIZONTAL_ALIGNMENT_CENTER, 1)
	start.add_child(detail)
	refs["start_detail"] = detail
	start.pressed.connect(func() -> void: start_requested.emit())


func _build_status_strip() -> void:
	var strip := Control.new()
	_add_nine_patch(strip, FRAME_ROOT + "status_strip.svg", Vector4i(42, 32, 42, 32))
	add_child(strip)
	refs["status_strip"] = strip
	var icon := _icon("rewards", Vector2(34, 34))
	strip.add_child(icon)
	refs["status_icon"] = icon
	var message := _label("여정 안내  ·  다음 교전 1-1", 16, WHITE, HORIZONTAL_ALIGNMENT_LEFT, 3)
	strip.add_child(message)
	refs["status_message"] = message


func _build_bottom_nav() -> void:
	var nav := Control.new()
	_add_nine_patch(nav, FRAME_ROOT + "nav_rail.svg", Vector4i(36, 42, 36, 42))
	add_child(nav)
	refs["bottom_nav"] = nav
	var buttons: Array[Button] = []
	for tab: Dictionary in TABS:
		var button := _empty_button()
		var art := _texture_asset(TILE_ROOT + str(tab.tile) + ".png", TextureRect.STRETCH_SCALE)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		button.add_child(art)
		var icon := _icon(str(tab.icon), Vector2(74, 74))
		button.add_child(icon)
		var selected := str(tab.id) == "home"
		var label := _label(str(tab.name), 21, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 5)
		button.add_child(label)
		button.set_meta("nav_icon", icon)
		button.set_meta("nav_label", label)
		var tab_id := str(tab.id)
		button.pressed.connect(func() -> void: nav_requested.emit(tab_id))
		nav.add_child(button)
		buttons.append(button)
	refs["nav_buttons"] = buttons


func _build_content_menu() -> void:
	var menu_button := _empty_button()
	var icon := _texture_asset(ASSET_ROOT + "content_menu.png")
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_button.add_child(icon)
	menu_button.pressed.connect(_toggle_content_menu)
	add_child(menu_button)
	refs["menu_button"] = menu_button

	var overlay := ColorRect.new()
	overlay.color = Color(0.025, 0.015, 0.035, 0.68)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	overlay.gui_input.connect(_on_menu_overlay_input)
	add_child(overlay)
	refs["menu_overlay"] = overlay

	var panel := Control.new()
	_add_nine_patch(panel, FRAME_ROOT + "menu_panel.svg", Vector4i(70, 70, 70, 70))
	overlay.add_child(panel)
	refs["menu_panel"] = panel
	var title := _label("콘텐츠 바로가기", 22, Color("#fff1ad"), HORIZONTAL_ALIGNMENT_LEFT, 5)
	panel.add_child(title)
	refs["menu_title"] = title
	var close := _empty_button()
	var close_label := _label("×", 30, WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	close_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	close.add_child(close_label)
	close.pressed.connect(_hide_content_menu)
	panel.add_child(close)
	refs["menu_close"] = close

	var menu_buttons: Array[Button] = []
	for tab: Dictionary in TABS:
		var button := _empty_button()
		button.add_child(_icon(str(tab.icon), Vector2(40, 40)))
		button.add_child(_label(str(tab.name), 19, WHITE, HORIZONTAL_ALIGNMENT_LEFT, 4))
		var tab_id := str(tab.id)
		button.pressed.connect(func() -> void:
			_hide_content_menu()
			nav_requested.emit(tab_id)
		)
		panel.add_child(button)
		menu_buttons.append(button)
	refs["menu_buttons"] = menu_buttons


func _layout() -> void:
	if not refs.has("header") or size.x <= 0.0 or size.y <= 0.0:
		return
	var w := size.x
	var h := size.y
	var window_size := DisplayServer.window_get_size()
	var compact_width := window_size.x < 380
	var header: Control = refs.header
	header.position = Vector2(w * 0.005, h * 0.003)
	header.size = Vector2(w * 0.99, h * 0.078)

	var profile_row: Control = refs.profile_row
	profile_row.position = Vector2(w * 0.012, h * 0.005)
	profile_row.size = Vector2(w * 0.335, header.size.y - h * 0.014)
	var portrait: Control = refs.portrait_frame
	var portrait_size := minf(profile_row.size.y - 5.0, w * (0.102 if compact_width else 0.105))
	portrait.position = Vector2(0.0, (profile_row.size.y - portrait_size) * 0.5)
	portrait.size = Vector2(portrait_size, portrait_size)
	var avatar: TextureRect = refs.avatar
	avatar.position = Vector2(portrait_size * 0.12, portrait_size * 0.12)
	avatar.size = portrait.size - Vector2(portrait_size * 0.24, portrait_size * 0.24)
	var identity_x := portrait_size + w * 0.008
	var identity_width := maxf(profile_row.size.x - identity_x - 3.0, 1.0)
	var identity_name: Label = refs.identity_name
	identity_name.position = Vector2(identity_x, profile_row.size.y * 0.11)
	identity_name.size = Vector2(identity_width, profile_row.size.y * 0.42)
	identity_name.add_theme_font_size_override("font_size", roundi((14.0 if compact_width else 18.0) * _text_scale()))
	var level_label: Label = refs.level_label
	level_label.position = Vector2(identity_x, profile_row.size.y * 0.57)
	level_label.size = Vector2(identity_width * 0.37, profile_row.size.y * 0.30)
	level_label.add_theme_font_size_override("font_size", roundi((11.0 if compact_width else 13.0) * _text_scale()))
	var power_panel: Control = refs.power_panel
	power_panel.position = Vector2(identity_x + identity_width * 0.37, profile_row.size.y * 0.54)
	power_panel.size = Vector2(identity_width * 0.63, profile_row.size.y * 0.34)
	var power_icon: TextureRect = refs.power_icon
	power_icon.position = Vector2.ZERO
	power_icon.size = Vector2(power_panel.size.y, power_panel.size.y)
	var power_value: Label = refs.power_value
	power_value.position = Vector2(power_panel.size.y + 2.0, -1.0)
	power_value.size = Vector2(maxf(power_panel.size.x - power_panel.size.y - 2.0, 1.0), power_panel.size.y + 2.0)
	power_value.add_theme_font_size_override("font_size", roundi((11.0 if compact_width else 14.0) * _text_scale()))

	var wallet_row: Control = refs.wallet_row
	wallet_row.position = Vector2(w * 0.347, header.size.y * 0.14)
	wallet_row.size = Vector2(w * 0.645, header.size.y * 0.72)
	for chip in wallet_row.get_children():
		(chip as Button).custom_minimum_size.y = wallet_row.size.y
		for child in chip.get_children():
			if child is HBoxContainer:
				var row := child as HBoxContainer
				(row.get_child(1) as Label).add_theme_font_size_override("font_size", roundi((12.0 if compact_width else 15.0) * _text_scale()))
				(row.get_child(2) as TextureRect).visible = window_size.x >= 420

	var banner_width := w * 0.62
	var banner_height := banner_width / 3.15
	var banner_y := header.position.y + header.size.y + h * 0.008
	var rewards: Control = refs.rewards_panel
	rewards.position = Vector2((w - banner_width) * 0.5, banner_y)
	rewards.size = Vector2(banner_width, banner_height)
	_layout_rewards()

	var chapter_top := banner_y + banner_height + h * 0.004
	var selector: Control = refs.chapter_selector
	selector.position = Vector2(w * 0.18, chapter_top)
	selector.size = Vector2(w * 0.64, h * 0.105)
	var chapter_number: Label = refs.chapter_number
	chapter_number.position = Vector2.ZERO
	chapter_number.size = Vector2(selector.size.x, selector.size.y * 0.24)
	chapter_number.add_theme_font_size_override("font_size", roundi(16.0 * _text_scale()))
	var chapter_title: Label = refs.chapter_title
	chapter_title.position = Vector2(0.0, selector.size.y * 0.15)
	chapter_title.size = Vector2(selector.size.x, selector.size.y * 0.50)
	chapter_title.add_theme_font_size_override("font_size", roundi((29.0 if compact_width else 35.0) * _text_scale()))
	var stage_title: Label = refs.stage_title
	var next_stage := _next_stage()
	var encounter_title := str(chapter[next_stage - 1].get("title", "첫 대결")) if not chapter.is_empty() else "첫 대결"
	stage_title.text = "다음 교전  1-%d  ·  %s" % [next_stage, encounter_title]
	stage_title.position = Vector2(0.0, selector.size.y * 0.67)
	stage_title.size = Vector2(selector.size.x, selector.size.y * 0.28)
	stage_title.add_theme_font_size_override("font_size", roundi((13.0 if compact_width else 16.0) * _text_scale()))

	var arrow_size := Vector2(maxf(w * 0.12, 72.0), maxf(h * 0.06, 60.0))
	(refs.chapter_previous as Control).position = Vector2(w * 0.16, chapter_top + selector.size.y * 0.20)
	(refs.chapter_previous as Control).size = arrow_size
	(refs.chapter_next as Control).position = Vector2(w * 0.84 - arrow_size.x, chapter_top + selector.size.y * 0.20)
	(refs.chapter_next as Control).size = arrow_size

	var hero_width := w * 0.42
	(refs.hero as Control).position = Vector2((w - hero_width) * 0.5, h * 0.34)
	(refs.hero as Control).size = Vector2(hero_width, h * 0.22)
	(refs.character_shadow as Control).position = Vector2(w * 0.30, h * 0.50)
	(refs.character_shadow as Control).size = Vector2(w * 0.40, h * 0.045)

	var side_width := maxf(w * 0.15, 108.0)
	var side_height := maxf(h * 0.09, 100.0)
	for index in range(refs.left_actions.size()):
		_layout_shortcut(refs.left_actions[index] as Button, Vector2(w * 0.008, h * (0.211 + index * 0.104)), Vector2(side_width, side_height), compact_width)
	for index in range(refs.right_actions.size()):
		_layout_shortcut(refs.right_actions[index] as Button, Vector2(w - side_width - w * 0.008, h * (0.211 + index * 0.104)), Vector2(side_width, side_height), compact_width)

	var support_size := Vector2(maxf(w * 0.14, 100.0), maxf(h * 0.09, 96.0))
	var support_start := w * 0.36
	for index in range(refs.support_buttons.size()):
		var button := refs.support_buttons[index] as Button
		_layout_shortcut(button, Vector2(support_start + index * w * 0.15, h * 0.558), support_size, compact_width)

	var major_width := w * 0.16
	var major_height := major_width / 0.80
	var left_major: Button = refs.left_major_button
	left_major.position = Vector2(w * 0.018, h * 0.678)
	left_major.size = Vector2(major_width, major_height)
	_layout_major(left_major, compact_width)
	var right_major: Button = refs.right_major_button
	right_major.position = Vector2(w - major_width - w * 0.018, h * 0.678)
	right_major.size = Vector2(major_width, major_height)
	_layout_major(right_major, compact_width)

	var start: Button = refs.start
	var start_width := w * 0.51
	start.position = Vector2((w - start_width) * 0.5, h * 0.688)
	start.size = Vector2(start_width, start_width * 0.3232)
	var start_icon: TextureRect = refs.start_icon
	var start_icon_size := minf(w * 0.09, 70.0)
	start_icon.position = Vector2(start.size.x * 0.09, start.size.y * 0.16)
	start_icon.size = Vector2(start_icon_size, start_icon_size)
	var start_title: Label = refs.start_title
	start_title.position = Vector2(start.size.x * 0.25, start.size.y * 0.17)
	start_title.size = Vector2(start.size.x * 0.69, start.size.y * 0.62)
	start_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_title.add_theme_font_size_override("font_size", roundi((25.0 if compact_width else 32.0) * _text_scale()))
	var start_detail: Label = refs.start_detail
	start_detail.visible = false

	var status: Control = refs.status_strip
	status.position = Vector2(w * 0.012, h * 0.817)
	status.size = Vector2(w * 0.976, h * 0.055)
	var status_icon: TextureRect = refs.status_icon
	status_icon.position = Vector2(status.size.y * 0.20, status.size.y * 0.15)
	status_icon.size = Vector2(status.size.y * 0.66, status.size.y * 0.66)
	var status_message: Label = refs.status_message
	status_message.position = Vector2(status.size.y * 1.08, 0.0)
	status_message.size = Vector2(status.size.x - status_message.position.x - status.size.y * 0.12, status.size.y)
	status_message.add_theme_font_size_override("font_size", roundi((12.0 if compact_width else 16.0) * _text_scale()))
	status_message.text = "여정 안내  ·  제1장 초록의 회랑  ·  다음 교전 1-%d" % _next_stage()

	var nav: Control = refs.bottom_nav
	nav.position = Vector2(0.0, h * 0.88)
	nav.size = Vector2(w, h * 0.12)
	var gap := w * 0.003
	var nav_width := (w - gap * 6.0) / float(refs.nav_buttons.size())
	for index in range(refs.nav_buttons.size()):
		var button := refs.nav_buttons[index] as Button
		var selected := index == 2
		button.position = Vector2(gap + index * (nav_width + gap), -h * 0.008 if selected else h * 0.008)
		button.size = Vector2(nav_width, h * (0.128 if selected else 0.112))
		var nav_icon: TextureRect = button.get_meta("nav_icon")
		var nav_label: Label = button.get_meta("nav_label")
		var icon_size := minf(nav_width * 0.55, h * 0.06)
		nav_icon.position = Vector2((nav_width - icon_size) * 0.5, button.size.y * (0.10 if selected else 0.08))
		nav_icon.size = Vector2(icon_size, icon_size)
		nav_label.position = Vector2(2.0, button.size.y * 0.56)
		nav_label.size = Vector2(nav_width - 4.0, button.size.y * 0.36)
		nav_label.add_theme_font_size_override("font_size", roundi((14.0 if compact_width else 16.0) * _text_scale()))

	var menu_button: Control = refs.menu_button
	var menu_size := Vector2(maxf(w * 0.13, 100.0), maxf(h * 0.075, 90.0))
	menu_button.position = Vector2(w * 0.012, banner_y + banner_height * 0.26)
	menu_button.size = menu_size
	var menu_panel: Control = refs.menu_panel
	menu_panel.size = Vector2(w * 0.70, h * 0.46)
	menu_panel.position = Vector2((w - menu_panel.size.x) * 0.5, h * 0.19)
	var menu_title: Label = refs.menu_title
	menu_title.position = Vector2(menu_panel.size.x * 0.09, menu_panel.size.y * 0.035)
	menu_title.size = Vector2(menu_panel.size.x * 0.72, menu_panel.size.y * 0.12)
	menu_title.add_theme_font_size_override("font_size", roundi(21.0 * _text_scale()))
	var menu_close: Button = refs.menu_close
	menu_close.position = Vector2(menu_panel.size.x * 0.80, menu_panel.size.y * 0.025)
	menu_close.size = Vector2(menu_panel.size.x * 0.15, menu_panel.size.y * 0.12)
	var menu_row_height := menu_panel.size.y * 0.145
	var menu_top := menu_panel.size.y * 0.19
	for index in range(refs.menu_buttons.size()):
		var button := refs.menu_buttons[index] as Button
		button.position = Vector2(menu_panel.size.x * 0.10, menu_top + index * menu_row_height)
		button.size = Vector2(menu_panel.size.x * 0.80, menu_row_height)
		var icon := button.get_child(0) as TextureRect
		icon.position = Vector2(menu_panel.size.x * 0.03, menu_row_height * 0.12)
		icon.size = Vector2(menu_row_height * 0.72, menu_row_height * 0.72)
		var label := button.get_child(1) as Label
		label.position = Vector2(menu_row_height * 0.88, 0.0)
		label.size = Vector2(button.size.x - menu_row_height, menu_row_height)
		label.add_theme_font_size_override("font_size", roundi((16.0 if compact_width else 19.0) * _text_scale()))


func _layout_rewards() -> void:
	var panel: Control = refs.rewards_panel
	var panel_size := panel.size
	(refs.reward_banner_art as TextureRect).position = Vector2.ZERO
	(refs.reward_banner_art as TextureRect).size = panel_size
	(refs.reward_banner_button as Button).position = Vector2.ZERO
	(refs.reward_banner_button as Button).size = panel_size
	var title: Label = refs.rewards_title
	title.text = "보상"
	title.position = Vector2(panel_size.x * 0.67, panel_size.y * 0.24)
	title.size = Vector2(panel_size.x * 0.12, panel_size.y * 0.14)
	title.add_theme_font_size_override("font_size", roundi(14.0 * _text_scale()))
	var count := maxi(int(refs.stage_count), 1)
	var completed := clampi(int(profile.get("highest_stage_reached")), 0, count)
	var progress_label: Label = refs.progress_label
	progress_label.text = "%d/%d" % [completed, count]
	progress_label.position = Vector2(panel_size.x * 0.77, panel_size.y * 0.24)
	progress_label.size = Vector2(panel_size.x * 0.12, panel_size.y * 0.14)
	progress_label.add_theme_font_size_override("font_size", roundi(12.0 * _text_scale()))

	var track_x := panel_size.x * 0.37
	var track_width := panel_size.x * 0.49
	var track_y := panel_size.y * 0.62
	var track_height := maxf(panel_size.y * 0.10, 12.0)
	var track: NinePatchRect = refs.progress_track
	track.position = Vector2(track_x, track_y)
	track.size = Vector2(track_width, track_height)
	var fill: NinePatchRect = refs.progress_fill
	fill.visible = completed > 0
	fill.position = Vector2(track_x, track_y)
	fill.size = Vector2(maxf(track_height, track_width * float(completed) / float(count)), track_height)
	fill.size.x = minf(fill.size.x, track_width)

	var reward_buttons: Array = refs.reward_buttons
	var reward_icons: Array = refs.reward_icons
	var reward_badges: Array = refs.reward_badges
	var reward_labels: Array = refs.reward_labels
	var chest_size := minf(panel_size.x * 0.12, panel_size.y * 0.24)
	var hit_width := maxf(panel_size.x * 0.18, 100.0)
	var hit_height := maxf(panel_size.y * 0.70, 90.0)
	var interval := track_width / float(maxi(count - 1, 1))
	for index in range(count):
		var center_x := track_x + (interval * index if count > 1 else track_width * 0.5)
		var button := reward_buttons[index] as Button
		button.position = Vector2(center_x - hit_width * 0.5, panel_size.y * 0.30)
		button.size = Vector2(hit_width, hit_height)
		var icon := reward_icons[index] as TextureRect
		icon.custom_minimum_size = Vector2.ZERO
		icon.position = Vector2((hit_width - chest_size) * 0.5, panel_size.y * 0.22)
		icon.size = Vector2(chest_size, chest_size)
		var stage_index := index + 1
		var claimed := bool(profile.call("has_claimed_stage_reward", stage_index))
		var available := bool(profile.call("can_claim_stage_reward", stage_index))
		icon.modulate = Color.WHITE if claimed or available else Color(0.66, 0.59, 0.62, 1.0)
		var badge := reward_badges[index] as TextureRect
		badge.visible = claimed
		badge.position = Vector2(hit_width * 0.62, panel_size.y * 0.31)
		badge.size = Vector2(minf(chest_size * 0.36, 26.0), minf(chest_size * 0.36, 26.0))
		var stage_label := reward_labels[index] as Label
		stage_label.text = "1-%d" % stage_index
		stage_label.position = Vector2(center_x - interval * 0.36, panel_size.y * 0.78)
		stage_label.size = Vector2(interval * 0.72, panel_size.y * 0.18)
		stage_label.add_theme_font_size_override("font_size", roundi(10.0 * _text_scale()))
		button.tooltip_text = "1-%d · %s" % [stage_index, "완료" if claimed else "받기" if available else "잠김"]


func _layout_shortcut(button: Button, position_value: Vector2, size_value: Vector2, compact_width: bool) -> void:
	button.position = position_value
	button.size = size_value
	var icon: TextureRect = button.get_meta("home_icon")
	var label: Label = button.get_meta("home_label")
	var icon_size := minf(size_value.x * 0.72, size_value.y * 0.64)
	icon.position = Vector2((size_value.x - icon_size) * 0.5, size_value.y * 0.01)
	icon.size = Vector2(icon_size, icon_size)
	label.position = Vector2(0.0, icon_size * 0.88)
	label.size = Vector2(size_value.x, maxf(size_value.y - label.position.y - 3.0, 1.0))
	label.add_theme_font_size_override("font_size", roundi((12.0 if compact_width else 15.0) * _text_scale()))


func _layout_major(button: Button, compact_width: bool) -> void:
	var icon: TextureRect = button.get_meta("major_icon")
	var label: Label = button.get_meta("major_label")
	var icon_size := button.size.x * 0.42
	icon.position = Vector2((button.size.x - icon_size) * 0.5, button.size.y * 0.18)
	icon.size = Vector2(icon_size, icon_size)
	label.position = Vector2(button.size.x * 0.08, button.size.y * 0.67)
	label.size = Vector2(button.size.x * 0.84, button.size.y * 0.28)
	label.add_theme_font_size_override("font_size", roundi((12.0 if compact_width else 14.0) * _text_scale()))


func _activate_action(action: String) -> void:
	if action == "rewards":
		reward_requested.emit()
	elif action == "offer":
		offer_requested.emit()
	else:
		nav_requested.emit(action)


func _toggle_content_menu() -> void:
	var overlay: ColorRect = refs.menu_overlay
	overlay.visible = not overlay.visible


func _hide_content_menu() -> void:
	if refs.has("menu_overlay"):
		(refs.menu_overlay as ColorRect).visible = false


func _on_menu_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_hide_content_menu()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		_hide_content_menu()


func _next_stage() -> int:
	if chapter.is_empty():
		return 1
	if bool(profile.get("chapter_cleared")):
		return chapter.size()
	return clampi(int(profile.get("highest_stage_reached")) + 1, 1, chapter.size())


func _icon(kind: String, minimum: Vector2 = Vector2.ZERO) -> TextureRect:
	var image := _texture_asset(ICON_ROOT + str(ICONS.get(kind, "")) + ".png")
	image.custom_minimum_size = minimum
	return image


func _frame_texture(file_name: String, minimum: Vector2 = Vector2.ZERO) -> TextureRect:
	var image := _texture_asset(FRAME_ROOT + file_name)
	image.custom_minimum_size = minimum
	return image


func _texture_asset(path: String, stretch_mode: int = TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var image := TextureRect.new()
	image.texture = load(path) as Texture2D
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = stretch_mode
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


func _empty_button() -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		button.add_theme_color_override(color_name, Color(1.0, 1.0, 1.0, 0.0))
	return button


func _label(text_value: String, base_size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, outline_size: int = 3) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", _home_font)
	label.add_theme_font_size_override("font_size", roundi(float(base_size) * _text_scale()))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", outline_size)
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _text_scale() -> float:
	var physical_width := float(DisplayServer.window_get_size().x)
	if physical_width <= 0.0:
		physical_width = 450.0
	return clampf(1.55 * sqrt(450.0 / physical_width), 1.40, 2.30)


func _wallet_number(value: int) -> String:
	if DisplayServer.window_get_size().x >= 520:
		return _number(value)
	if value >= 1000000:
		return "%.1fM" % (float(value) / 1000000.0)
	if value >= 1000:
		return "%.1fK" % (float(value) / 1000.0)
	return str(value)


func _number(value: int) -> String:
	var raw := str(value)
	var output := ""
	for index in range(raw.length()):
		if index > 0 and (raw.length() - index) % 3 == 0:
			output += ","
		output += raw[index]
	return output
