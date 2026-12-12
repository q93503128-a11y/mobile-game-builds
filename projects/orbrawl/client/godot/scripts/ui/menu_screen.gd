extends Control

signal nav_requested(section: String)
signal start_requested
signal offer_requested
signal reward_requested

const ART := "res://assets/home/capybara_review/"
const UI := "res://assets/ui/"
const FONT_PATH := "res://assets/fonts/NotoSansKR-Variable.ttf"
const EQUIPMENT_STAGE_PATH := UI + "backgrounds/equipment_loadout_stage.png"
const GROWTH_STAGE_PATH := UI + "backgrounds/growth_showcase_stage.png"
const INK := Color("#160f20")
const CREAM_INK := Color("#44240d")
const GOLD := Color("#ffdc77")
const PALE_GOLD := Color("#fff1bf")
const WHITE := Color("#fffdf8")
const MUTED := Color("#ede5f2")
const MINT := Color("#8ff0d0")
const BLUE := Color("#8dd8ff")
const RED := Color("#ff9b9b")
const SECTIONS := [
	{"id": "shop", "name": "상점", "icon": "shortcut_shop", "tile": "shop_tile"},
	{"id": "gear", "name": "장비", "icon": "shortcut_equipment", "tile": "equipment_tile"},
	{"id": "home", "name": "홈", "icon": "shortcut_home", "tile": "home_selected_tile"},
	{"id": "adventure", "name": "모험", "icon": "shortcut_adventure", "tile": "adventure_tile"},
	{"id": "growth", "name": "성장", "icon": "shortcut_growth", "tile": "growth_tile"}
]
const SHOP_CATEGORIES := [
	{"id": "chests", "name": "장비 상자", "icon": "reward_chest_blue"},
	{"id": "recommended", "name": "추천", "icon": "offer_bundle"},
	{"id": "gems", "name": "보석", "icon": "currency_gem"},
	{"id": "packages", "name": "패키지", "icon": "gift_parcel"}
]
const SLOT_DATA := [
	{"id": "weapon", "name": "무기", "kind": "weapon", "icon": "weapon_swords", "stats": "ATK"},
	{"id": "armor", "name": "갑옷", "kind": "armor", "icon": "armor-breastplate", "stats": "HP"},
	{"id": "ring_1", "name": "반지 I", "kind": "ring", "icon": "equipment-ring", "stats": "ATK · DEF"},
	{"id": "ring_2", "name": "반지 II", "kind": "ring", "icon": "equipment-ring", "stats": "ATK · DEF"},
	{"id": "charm_1", "name": "장신구 I", "kind": "charm", "icon": "equipment-amulet", "stats": "HP · DEF"},
	{"id": "charm_2", "name": "장신구 II", "kind": "charm", "icon": "equipment-amulet", "stats": "HP · DEF"}
]
const DUNGEON_DATA := [
	{"id": "gold", "name": "황금 광맥", "type": "골드 던전", "icon": "currency_coin", "art": "gold-vein.png", "tone": "#f0b84d", "copy": "황금 파수꾼과 맞서 보상을 획득하세요.", "reward": "주요 보상  ·  골드"},
	{"id": "materials", "name": "수정 동굴", "type": "강화 재료 던전", "icon": "currency_parts", "art": "crystal-grotto.png", "tone": "#7de0c6", "copy": "수정이 자라는 동굴에서 재료를 찾으세요.", "reward": "주요 보상  ·  성장 재료"},
	{"id": "boss", "name": "거대 수호자", "type": "보스 도전", "icon": "weapon_swords", "art": "guardian-arena.png", "tone": "#f58d8d", "copy": "강한 적의 패턴을 읽고 정면으로 맞서세요.", "reward": "주요 보상  ·  보스 전리품"},
	{"id": "tower", "name": "고대의 탑", "type": "장기 도전", "icon": "shortcut_adventure", "art": "ancient-tower.png", "tone": "#b89af4", "copy": "층마다 달라지는 교전을 이어갑니다.", "reward": "주요 보상  ·  층별 보상"}
]
const DUNGEON_ART_ROOT := "res://assets/ui/dungeons/"
const DUNGEON_ART_BY_ID := {
	"gold": "gold-vein.png",
	"materials": "crystal-grotto.png",
	"boss": "guardian-arena.png",
	"tower": "ancient-tower.png"
}
const RARITY_FRAME := {
	"일반": "item_common.svg", "희귀": "item_rare.svg", "영웅": "item_epic.svg", "전설": "item_legendary.svg", "S": "item_legendary.svg"
}
const ICON_PATHS := {
	"currency_coin": ART + "icons/currency_coin.png",
	"currency_gem": ART + "icons/currency_gem.png",
	"currency_parts": ART + "icons/currency_parts.png",
	"gift_parcel": ART + "icons/gift_parcel.png",
	"offer_bundle": ART + "icons/offer_bundle.png",
	"profile_orb": ART + "icons/profile_orb.png",
	"reward_chest_blue": ART + "icons/reward_chest_blue.png",
	"reward_chest_gold": ART + "icons/reward_chest_gold.png",
	"reward_chest_purple": ART + "icons/reward_chest_purple.png",
	"shortcut_shop": ART + "icons/shortcut_shop.png",
	"shortcut_equipment": ART + "icons/shortcut_equipment.png",
	"shortcut_home": ART + "icons/shortcut_home.png",
	"shortcut_adventure": ART + "icons/shortcut_adventure.png",
	"shortcut_growth": ART + "icons/shortcut_growth.png",
	"weapon_swords": ART + "icons/weapon_swords.png",
	"armor-breastplate": UI + "icons/armor-breastplate.png",
	"defense-shield": UI + "icons/defense-shield.png",
	"equipment-ring": UI + "icons/equipment-ring.png",
	"equipment-amulet": UI + "icons/equipment-amulet.png",
	"health-heart": UI + "icons/health-heart.png",
	"close_x": UI + "icons/close_x.svg"
}

var section_id := "gear"
var profile: Node
var chapter: Array = []
var review_fixture: Dictionary = {}
var refs: Dictionary = {}
var shop_category := "chests"
var inventory_filter := "전체"
var title_font: Font
var body_font: Font

func setup(section: String, profile_data: Node, chapter_data: Array, fixture: Dictionary = {}) -> void:
	section_id = section
	profile = profile_data
	chapter = chapter_data
	review_fixture = fixture
	shop_category = "chests"
	inventory_filter = "전체"
	var font_file := load(FONT_PATH) as Font
	title_font = _font_variant(font_file, 800)
	body_font = _font_variant(font_file, 650)
	_build()

func _font_variant(font_file: Font, weight: int) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = font_file
	variation.variation_opentype = {"wght": weight}
	variation.variation_embolden = 0.55 if weight < 750 else 0.8
	return variation

func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	refs.clear()
	var background := TextureRect.new()
	background.texture = load(ART + "twilight_arena.png") as Texture2D
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var shade := ColorRect.new()
	shade.color = Color(0.055, 0.025, 0.085, 0.44)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 0)
	outer.add_theme_constant_override("margin_top", 8)
	outer.add_theme_constant_override("margin_right", 0)
	outer.add_theme_constant_override("margin_bottom", 0)
	add_child(outer)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 6)
	outer.add_child(stack)
	var header := _build_header()
	stack.add_child(header)
	refs["header"] = header
	var title_bar := _build_title()
	title_bar.visible = false
	stack.add_child(title_bar)
	refs["title_bar"] = title_bar
	var scroll_frame := Control.new()
	scroll_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_child(scroll_frame)
	var scroll_back := _nine_patch("menu_panel.svg", 38)
	scroll_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll_back.visible = false
	scroll_frame.add_child(scroll_back)
	var scroll := ScrollContainer.new()
	scroll.name = "MenuScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 6
	scroll.offset_top = 6
	scroll.offset_right = -6
	scroll.offset_bottom = -6
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_frame.add_child(scroll)
	var scroll_inner := MarginContainer.new()
	scroll_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var edge_to_edge_content := ["gear", "growth"].has(section_id)
	var content_inset := 0 if edge_to_edge_content else (8 if ["shop", "adventure"].has(section_id) else 12)
	scroll_inner.add_theme_constant_override("margin_left", content_inset)
	scroll_inner.add_theme_constant_override("margin_top", 8 if edge_to_edge_content or ["shop", "adventure"].has(section_id) else 12)
	scroll_inner.add_theme_constant_override("margin_right", content_inset)
	scroll_inner.add_theme_constant_override("margin_bottom", 8 if edge_to_edge_content else 12)
	scroll.add_child(scroll_inner)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll_inner.add_child(content)
	refs["content"] = content
	refs["scroll"] = scroll
	if section_id == "shop":
		var shop_subnav := _build_shop_subnav()
		stack.add_child(shop_subnav)
		refs["shop_subnav"] = shop_subnav
	_build_content()
	var bottom_nav := _build_bottom_nav()
	stack.add_child(bottom_nav)
	refs["bottom_nav"] = bottom_nav
	var modal := Control.new()
	modal.name = "ModalRoot"
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(modal)
	refs["modal_root"] = modal

func _build_header() -> Control:
	var header := Control.new()
	header.custom_minimum_size.y = 124
	var plate := _nine_patch("header_plate.svg", 42)
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(plate)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	header.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	margin.add_child(row)
	var compact_header := DisplayServer.window_get_size().x <= 360
	var profile_panel := HBoxContainer.new()
	profile_panel.custom_minimum_size.x = 240
	profile_panel.add_theme_constant_override("separation", 7)
	row.add_child(profile_panel)
	var avatar := Control.new()
	avatar.custom_minimum_size = Vector2(76, 76)
	var avatar_frame := _nine_patch("avatar_frame.svg", 42)
	avatar_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar.add_child(avatar_frame)
	var portrait_size := 64.0
	var portrait := _icon("profile_orb", Vector2(portrait_size, portrait_size))
	portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var portrait_inset := 4.0 if compact_header else 5.0
	portrait.offset_left = portrait_inset
	portrait.offset_top = portrait_inset
	portrait.offset_right = -portrait_inset
	portrait.offset_bottom = -portrait_inset
	avatar.add_child(portrait)
	refs["header_avatar"] = avatar
	refs["header_portrait"] = portrait
	profile_panel.add_child(avatar)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 0)
	identity.add_child(_label("초록의 기사", 14 if compact_header else 17, WHITE, HORIZONTAL_ALIGNMENT_LEFT, false))
	var power_row := HBoxContainer.new()
	power_row.add_theme_constant_override("separation", 3)
	var power_icon := _icon("weapon_swords", Vector2(22, 22))
	power_row.add_child(power_icon)
	var power_label := _label(_format_number(int(profile.call("combat_power"))), 15, GOLD)
	power_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	power_row.add_child(power_label)
	identity.add_child(power_row)
	profile_panel.add_child(identity)
	var wallet := HBoxContainer.new()
	wallet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wallet.add_theme_constant_override("separation", 4)
	row.add_child(wallet)
	for item: Dictionary in [
		{"icon": "currency_gem", "value": int(profile.get("gems")), "tint": Color("#e3b4ff")},
		{"icon": "currency_coin", "value": int(profile.get("gold")), "tint": GOLD},
		{"icon": "currency_parts", "value": int(profile.get("parts")), "tint": MINT}
	]:
		wallet.add_child(_wallet_chip(item))
	refs["wallet"] = wallet
	return header

func _wallet_chip(item: Dictionary) -> Button:
	var button := _transparent_button()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 50
	var plate := _nine_patch("currency_chip.svg", 38)
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(plate)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 4
	row.offset_right = -4
	row.add_theme_constant_override("separation", 1)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	row.add_child(_icon(str(item.icon), Vector2(34, 34)))
	var amount := _label(_format_short(int(item.value)), 15, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(amount)
	button.pressed.connect(func() -> void: offer_requested.emit())
	return button

func _build_title() -> Control:
	var title_bar := Control.new()
	title_bar.custom_minimum_size.y = 136
	var back := _nine_patch("nav_rail.svg", 40)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_bar.add_child(back)
	var line := HBoxContainer.new()
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 16
	line.offset_right = -16
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_bar.add_child(line)
	line.add_child(_icon(_section_icon(section_id), Vector2(42, 42)))
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 0)
	copy.add_child(_label(_section_title(section_id), 22, PALE_GOLD))
	copy.add_child(_label(_section_subtitle(section_id), 10, MUTED))
	line.add_child(copy)
	return title_bar

func _build_bottom_nav() -> Control:
	var rail := Control.new()
	rail.custom_minimum_size.y = 192
	var plate := _nine_patch("nav_rail.svg", 36)
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(plate)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 3
	row.offset_top = 3
	row.offset_right = -3
	row.offset_bottom = -3
	row.add_theme_constant_override("separation", 0)
	rail.add_child(row)
	var buttons: Array[Button] = []
	for tab: Dictionary in SECTIONS:
		var selected := str(tab.id) == section_id
		var button := _transparent_button()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.x = 90
		var tile_name := "home_selected_tile" if selected else str(tab.tile)
		if str(tab.id) == "home" and not selected:
			tile_name = "shop_tile"
		var tile := _texture(ART + "nav_tiles/" + tile_name + ".png", TextureRect.STRETCH_SCALE)
		tile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(tile)
		var icon := _icon(str(tab.icon), Vector2(76, 76))
		icon.position = Vector2(0, 8 if selected else 16)
		button.add_child(icon)
		var name_color := PALE_GOLD if selected else WHITE
		var label := _label(str(tab.name), 18 if selected else 16, name_color, HORIZONTAL_ALIGNMENT_CENTER, true)
		label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_left = 2
		label.offset_right = -2
		label.offset_top = -94 if selected else -88
		label.offset_bottom = -40
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(label)
		var tab_id := str(tab.id)
		button.pressed.connect(func() -> void: nav_requested.emit(tab_id))
		row.add_child(button)
		buttons.append(button)
	refs["nav_buttons"] = buttons
	return rail

func _build_shop_subnav() -> Control:
	var rail := Control.new()
	rail.name = "ShopCategoryRail"
	rail.custom_minimum_size.y = 112
	rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var plate := _nine_patch("shop_category_rail.svg", 38)
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(plate)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8
	row.offset_top = 8
	row.offset_right = -8
	row.offset_bottom = -8
	row.add_theme_constant_override("separation", 4)
	rail.add_child(row)
	var category_buttons: Dictionary = {}
	for item: Dictionary in SHOP_CATEGORIES:
		var category_button := _category_button(item, shop_category == str(item.id))
		category_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		category_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var category_id := str(item.id)
		category_button.pressed.connect(func() -> void: _select_shop_category(category_id))
		row.add_child(category_button)
		category_buttons[category_id] = category_button
	refs["shop_categories"] = category_buttons
	return rail

func _build_content() -> void:
	var content: VBoxContainer = refs.content
	match section_id:
		"shop":
			_build_shop(content)
		"gear":
			_build_gear(content)
		"adventure":
			_build_adventure(content)
		"growth":
			_build_growth(content)

func _build_shop(content: VBoxContainer) -> void:
	var heading := Control.new()
	heading.custom_minimum_size.y = 82
	var heading_frame := _nine_patch("shop_section_ribbon.svg", 34)
	heading_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(heading_frame)
	var category_info := _category_info(shop_category)
	var heading_label := _label(str(category_info.name), 28, PALE_GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	heading_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading_label.offset_left = 18
	heading_label.offset_right = -18
	heading_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(heading_label)
	content.add_child(heading)
	var products: Array = []
	if review_fixture.has("shop"):
		products = (review_fixture.shop as Dictionary).get(shop_category, [])
	if shop_category == "recommended" and not review_fixture.has("shop"):
		_build_live_offer(content)
	elif products.is_empty():
		var icon_name := str(category_info.icon)
		var empty_title := "사용 가능한 상품이 없습니다"
		var empty_copy := "다른 상점 구성을 선택해 주세요."
		if shop_category == "chests":
			empty_title = "장비 상자"
			empty_copy = "현재 구매할 수 있는 상자가 없습니다."
		_build_empty_state(content, empty_title, empty_copy, icon_name, 300)
	else:
		for product: Dictionary in products:
			var card := _product_card(product)
			content.add_child(card)
			var product_buttons: Array = refs.get_or_add("product_buttons", [])
			product_buttons.append(card)
	if shop_category == "chests" and not products.is_empty():
		var result_button := _image_button("상자 결과 보기", UI + "frames/button_violet.svg", 58, "gift_parcel")
		result_button.pressed.connect(func() -> void: _show_chest_result())
		content.add_child(result_button)
		refs["chest_result_button"] = result_button
	if shop_category == "recommended" and review_fixture.has("shop") and not products.is_empty():
		var live_offer := _live_offer_card()
		content.add_child(live_offer)

func _build_live_offer(content: VBoxContainer) -> void:
	var card := Control.new()
	card.custom_minimum_size.y = 290
	var card_frame := _nine_patch("item_legendary.svg", 34)
	card_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(card_frame)
	var inner := _margin(card, 16, 14, 16, 14)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	inner.add_child(box)
	box.add_child(_icon("offer_bundle", Vector2(112, 112)))
	box.add_child(_label("기사단 첫 보급", 21, PALE_GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("금화 %s   ·   성장 재료 %s" % [_format_number(int(ProfileStore.OFFER_GOLD)), _format_number(int(ProfileStore.OFFER_PARTS))], 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var price := "수정 %s" % _format_number(int(ProfileStore.OFFER_COST_GEMS))
	if bool(profile.get("offer_purchased")):
		price = "이미 수령한 상품입니다."
	elif int(profile.get("gems")) < int(ProfileStore.OFFER_COST_GEMS):
		price = "수정이 부족합니다."
	box.add_child(_label(price, 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var detail := _image_button("상품 상세", UI + "frames/button_gold.svg", 54, "offer_bundle")
	detail.pressed.connect(func() -> void: offer_requested.emit())
	box.add_child(detail)
	content.add_child(card)
	refs["live_offer_button"] = detail

func _live_offer_card() -> Control:
	var wrapper := Control.new()
	wrapper.custom_minimum_size.y = 190
	var frame := _nine_patch("item_epic.svg", 32)
	wrapper.add_child(frame)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_top = 9
	row.offset_right = -12
	row.offset_bottom = -9
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.add_child(row)
	row.add_child(_icon("offer_bundle", Vector2(116, 116)))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 4)
	text.add_child(_label("기사단 첫 보급", 19, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true))
	text.add_child(_label("금화 %s  ·  성장 재료 %s" % [_format_number(int(ProfileStore.OFFER_GOLD)), _format_number(int(ProfileStore.OFFER_PARTS))], 12, WHITE, HORIZONTAL_ALIGNMENT_LEFT, true))
	text.add_child(_label("수정 %s" % _format_number(int(ProfileStore.OFFER_COST_GEMS)), 14, GOLD))
	row.add_child(text)
	var button := _transparent_button()
	button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_theme_constant_override("margin_left", 0)
	button.pressed.connect(func() -> void: offer_requested.emit())
	wrapper.add_child(button)
	refs["live_offer_button"] = button
	var product_buttons: Array = refs.get_or_add("product_buttons", [])
	product_buttons.append(button)
	return wrapper

func _product_card(product: Dictionary) -> Button:
	if shop_category != "chests":
		return _generic_product_card(product)
	var button := _transparent_button()
	button.custom_minimum_size.y = 468
	button.clip_contents = true
	button.tooltip_text = "상품 구성 상세를 확인합니다."
	var rarity := str(product.get("rarity", "희귀"))
	var banner_filename := "shop_product_hero.svg" if rarity in ["영웅", "전설", "S"] else "shop_product_elite.svg"
	var banner := _nine_patch(banner_filename, 30)
	banner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(banner)
	var title := _label(str(product.get("name", "장비 상자")), 27, PALE_GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	title.anchor_left = 0.03
	title.anchor_top = 0.025
	title.anchor_right = 0.97
	title.anchor_bottom = 0.17
	title.offset_left = 8
	title.offset_top = 4
	title.offset_right = -8
	title.offset_bottom = -2
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(title)
	var chest := _icon(str(product.get("icon", "reward_chest_blue")), Vector2(220, 220))
	chest.anchor_left = 0.035
	chest.anchor_top = 0.22
	chest.anchor_right = 0.42
	chest.anchor_bottom = 0.69
	chest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(chest)
	var callout := _nine_patch("shop_item_callout.svg", 28)
	callout.anchor_left = 0.43
	callout.anchor_top = 0.22
	callout.anchor_right = 0.975
	callout.anchor_bottom = 0.70
	callout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(callout)
	var description_text := "장비 보상 구성" if rarity == "희귀" else "상위 장비 구성"
	var description := _label(description_text, 16, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	description.anchor_left = 0.455
	description.anchor_top = 0.245
	description.anchor_right = 0.95
	description.anchor_bottom = 0.44
	description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(description)
	var contents := _label(str(product.get("contents", "무기 · 방어구 · 장신구")), 14, PALE_GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	contents.anchor_left = 0.455
	contents.anchor_top = 0.46
	contents.anchor_right = 0.95
	contents.anchor_bottom = 0.57
	contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(contents)
	var preview_row := HBoxContainer.new()
	preview_row.anchor_left = 0.035
	preview_row.anchor_top = 0.73
	preview_row.anchor_right = 0.45
	preview_row.anchor_bottom = 0.975
	preview_row.add_theme_constant_override("separation", 2)
	preview_row.alignment = BoxContainer.ALIGNMENT_CENTER
	preview_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(preview_row)
	var preview: Array = product.get("preview", [])
	for preview_item: Dictionary in preview:
		var preview_entry := VBoxContainer.new()
		preview_entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_entry.alignment = BoxContainer.ALIGNMENT_CENTER
		preview_entry.add_theme_constant_override("separation", 0)
		preview_entry.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var preview_icon := _icon(str(preview_item.get("icon", "reward_chest_blue")), Vector2(40, 40))
		preview_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		preview_entry.add_child(preview_icon)
		var preview_label := _label(str(preview_item.get("label", "")), 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		preview_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_entry.add_child(preview_label)
		preview_row.add_child(preview_entry)
	var actions := HBoxContainer.new()
	actions.anchor_left = 0.47
	actions.anchor_top = 0.73
	actions.anchor_right = 0.975
	actions.anchor_bottom = 0.975
	actions.add_theme_constant_override("separation", 7)
	actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(actions)
	var one_price := str(product.get("price", "가격 미정"))
	var one := _shop_draw_button("1회 뽑기", one_price, "button_gold.svg")
	var ten := _shop_draw_button("10회 뽑기", "가격 미정", "shop_draw_multi.svg")
	one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(one)
	actions.add_child(ten)
	var draw_controls: Array = refs.get_or_add("draw_controls", [])
	draw_controls.append(one)
	draw_controls.append(ten)
	button.pressed.connect(func() -> void: _show_product_detail(product))
	return button

func _shop_draw_button(title: String, price: String, frame_filename: String) -> Button:
	var button := _transparent_button()
	button.custom_minimum_size = Vector2(0, 108)
	button.disabled = true
	button.tooltip_text = "시각 검수용 버튼 · 구매 기능 미연결"
	var frame := _nine_patch(frame_filename, 24)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var labels := VBoxContainer.new()
	labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	labels.offset_left = 5
	labels.offset_top = 5
	labels.offset_right = -5
	labels.offset_bottom = -5
	labels.alignment = BoxContainer.ALIGNMENT_CENTER
	labels.add_theme_constant_override("separation", 0)
	labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(labels)
	labels.add_child(_label(title, 14, INK, HORIZONTAL_ALIGNMENT_CENTER, true))
	labels.add_child(_label(price, 14, INK, HORIZONTAL_ALIGNMENT_CENTER, true))
	return button

func _generic_product_card(product: Dictionary) -> Button:
	var button := _transparent_button()
	button.custom_minimum_size.y = 430
	button.clip_contents = true
	var rarity := str(product.get("rarity", "희귀"))
	var frame := _nine_patch(_rarity_asset(rarity), 34)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 16
	layout.offset_top = 12
	layout.offset_right = -16
	layout.offset_bottom = -12
	layout.add_theme_constant_override("separation", 8)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(layout)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(row)
	var product_art := _icon(str(product.get("icon", "reward_chest_gold")), Vector2(172, 172))
	product_art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(product_art)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 5)
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rarity_tag := _label(rarity + " 상품", 13, _rarity_color(rarity), HORIZONTAL_ALIGNMENT_LEFT, true)
	copy.add_child(rarity_tag)
	copy.add_child(_label(str(product.get("name", "상품")), 20, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true))
	copy.add_child(_label(str(product.get("description", "보상 구성을 확인하세요.")), 14, MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	copy.add_child(_label(str(product.get("contents", "구성 미리보기")), 14, WHITE, HORIZONTAL_ALIGNMENT_LEFT, true))
	var preview: Array = product.get("preview", [])
	if not preview.is_empty():
		var preview_row := HBoxContainer.new()
		preview_row.add_theme_constant_override("separation", 4)
		preview_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for preview_item: Dictionary in preview:
			var preview_entry := VBoxContainer.new()
			preview_entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			preview_entry.alignment = BoxContainer.ALIGNMENT_CENTER
			preview_entry.add_theme_constant_override("separation", 1)
			preview_entry.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var preview_icon := _icon(str(preview_item.get("icon", "reward_chest_blue")), Vector2(28, 28))
			preview_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			preview_entry.add_child(preview_icon)
			var preview_label := _label(str(preview_item.get("label", "")), 12, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
			preview_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			preview_entry.add_child(preview_label)
			preview_row.add_child(preview_entry)
		copy.add_child(preview_row)
	row.add_child(copy)
	var footer := Control.new()
	footer.custom_minimum_size.y = 86
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var footer_frame := _nine_patch("content_surface.svg", 30)
	footer_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	footer_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(footer_frame)
	var price_row := HBoxContainer.new()
	price_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	price_row.offset_left = 14
	price_row.offset_top = 4
	price_row.offset_right = -14
	price_row.offset_bottom = -4
	price_row.add_theme_constant_override("separation", 10)
	price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(price_row)
	var price := _label(str(product.get("price", "가격 정보 없음")), 18, GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	price.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price_row.add_child(price)
	var detail_button := Control.new()
	detail_button.custom_minimum_size = Vector2(160, 72)
	var detail_frame := _nine_patch("button_gold.svg", 30)
	detail_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	detail_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_button.add_child(detail_frame)
	var detail_label := _label("상세 보기", 15, INK, HORIZONTAL_ALIGNMENT_CENTER)
	detail_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	detail_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_button.add_child(detail_label)
	detail_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_child(detail_button)
	layout.add_child(footer)
	button.pressed.connect(func() -> void: _show_product_detail(product))
	return button

func _select_shop_category(category: String) -> void:
	shop_category = category
	var category_buttons: Dictionary = refs.get("shop_categories", {})
	for category_id in category_buttons:
		var category_button := category_buttons[category_id] as Button
		if category_button == null or category_button.get_child_count() < 2:
			continue
		var selected := str(category_id) == shop_category
		var frame := category_button.get_child(0) as NinePatchRect
		var box := category_button.get_child(1) as VBoxContainer
		if frame != null:
			frame.texture = load(UI + "frames/" + ("button_gold.svg" if selected else "button_violet.svg")) as Texture2D
		if box != null and box.get_child_count() > 1:
			(box.get_child(1) as Label).add_theme_color_override("font_color", INK if selected else WHITE)
	var content: VBoxContainer = refs.content
	_clear_children(content)
	refs.erase("product_buttons")
	refs.erase("draw_controls")
	_build_shop(content)
	(refs.scroll as ScrollContainer).scroll_vertical = 0

func _build_gear(content: VBoxContainer) -> void:
	var showcase := Control.new()
	showcase.name = "EquipmentShowcase"
	showcase.custom_minimum_size.y = 660
	showcase.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var backdrop := _texture(EQUIPMENT_STAGE_PATH, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	showcase.add_child(backdrop)
	content.add_child(showcase)
	refs["gear_slots_panel"] = showcase

	var slot_row := HBoxContainer.new()
	slot_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	slot_row.offset_left = 10
	slot_row.offset_top = 6
	slot_row.offset_right = -10
	slot_row.offset_bottom = -112
	slot_row.add_theme_constant_override("separation", 8)
	slot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	showcase.add_child(slot_row)
	refs["gear_slot_row"] = slot_row

	var left_slots := VBoxContainer.new()
	left_slots.custom_minimum_size.x = 132
	left_slots.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_slots.alignment = BoxContainer.ALIGNMENT_CENTER
	left_slots.add_theme_constant_override("separation", 8)
	left_slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_row.add_child(left_slots)
	refs["gear_left_slots"] = left_slots
	var center_hero := Control.new()
	center_hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_row.add_child(center_hero)
	var right_slots := VBoxContainer.new()
	right_slots.custom_minimum_size.x = 132
	right_slots.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_slots.alignment = BoxContainer.ALIGNMENT_CENTER
	right_slots.add_theme_constant_override("separation", 8)
	right_slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_row.add_child(right_slots)
	refs["gear_right_slots"] = right_slots

	var hero := _texture("res://assets/home/orb_knight_hero.png")
	hero.anchor_left = 0.08
	hero.anchor_top = 0.08
	hero.anchor_right = 0.92
	hero.anchor_bottom = 0.75
	center_hero.add_child(hero)
	refs["gear_hero"] = hero
	var power_badge := Control.new()
	power_badge.anchor_left = 0.10
	power_badge.anchor_top = 0.77
	power_badge.anchor_right = 0.90
	power_badge.anchor_bottom = 0.97
	var power_frame := _nine_patch("stat_summary.svg", 32)
	power_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	power_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_badge.add_child(power_frame)
	var power_row := HBoxContainer.new()
	power_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	power_row.offset_left = 8
	power_row.offset_right = -8
	power_row.alignment = BoxContainer.ALIGNMENT_CENTER
	power_row.add_theme_constant_override("separation", 6)
	power_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_badge.add_child(power_row)
	power_row.add_child(_icon("weapon_swords", Vector2(34, 34)))
	var power_value := _label(_format_number(int(profile.call("combat_power"))), 19, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	power_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	power_row.add_child(power_value)
	center_hero.add_child(power_badge)
	refs["gear_power_badge"] = power_badge

	var slot_items: Dictionary = {}
	var fixture_slots: Dictionary = {}
	if review_fixture.has("gear"):
		fixture_slots = (review_fixture.gear as Dictionary).get("slots", {})
	var left_indices: Array[int] = [0, 2, 4]
	var right_indices: Array[int] = [1, 3, 5]
	for index in left_indices + right_indices:
		var slot: Dictionary = SLOT_DATA[index]
		var item: Dictionary = fixture_slots.get(str(slot.id), {})
		var card := _slot_card(slot, item)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var slot_info := slot.duplicate(true)
		var slot_item := item.duplicate(true)
		card.pressed.connect(func() -> void: _show_gear_detail(slot_info, slot_item))
		if index in left_indices:
			left_slots.add_child(card)
		else:
			right_slots.add_child(card)
		slot_items[str(slot.id)] = card
	refs["gear_slots"] = slot_items

	var stat_panel := Control.new()
	stat_panel.anchor_left = 0.02
	stat_panel.anchor_top = 1.0
	stat_panel.anchor_right = 0.98
	stat_panel.anchor_bottom = 1.0
	stat_panel.offset_top = -102
	stat_panel.offset_bottom = -8
	var stats_frame := _nine_patch("stat_summary.svg", 36)
	stats_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stats_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_panel.add_child(stats_frame)
	var stats_row := HBoxContainer.new()
	stats_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stats_row.offset_left = 12
	stats_row.offset_top = 5
	stats_row.offset_right = -12
	stats_row.offset_bottom = -5
	stats_row.add_theme_constant_override("separation", 8)
	stats_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_panel.add_child(stats_row)
	for stat: Dictionary in [
		{"name": "HP", "value": _format_short(roundi(float(profile.get("max_hp")))), "icon": "health-heart", "color": MINT},
		{"name": "ATK", "value": _format_number(int(profile.get("attack"))), "icon": "weapon_swords", "color": RED},
		{"name": "DEF", "value": _format_number(int(profile.get("defense"))), "icon": "defense-shield", "color": BLUE}
	]:
		var cell := HBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.alignment = BoxContainer.ALIGNMENT_CENTER
		cell.add_theme_constant_override("separation", 5)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(_icon(str(stat.icon), Vector2(38, 38)))
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		copy.add_theme_constant_override("separation", 0)
		copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var stat_name := _label(str(stat.name), 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		stat_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_child(stat_name)
		var stat_value := _label(str(stat.value), 18, stat.color, HORIZONTAL_ALIGNMENT_CENTER)
		stat_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_child(stat_value)
		cell.add_child(copy)
		stats_row.add_child(cell)
	showcase.add_child(stat_panel)
	refs["gear_stats"] = stat_panel

	var inventory := Control.new()
	inventory.name = "EquipmentInventory"
	inventory.custom_minimum_size.y = 478
	inventory.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var inventory_frame := _nine_patch("equipment_inventory_surface.svg", 34)
	inventory_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inventory_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inventory.add_child(inventory_frame)
	var inventory_body := VBoxContainer.new()
	inventory_body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inventory_body.offset_left = 14
	inventory_body.offset_top = 10
	inventory_body.offset_right = -14
	inventory_body.offset_bottom = -12
	inventory_body.add_theme_constant_override("separation", 4)
	inventory.add_child(inventory_body)
	content.add_child(inventory)
	refs["gear_inventory_panel"] = inventory
	var inventory_title := _label("보유 장비", 18, PALE_GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	inventory_title.custom_minimum_size.y = 38
	inventory_body.add_child(inventory_title)
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 2)
	inventory_body.add_child(filter_row)
	refs["inventory_filters"] = filter_row
	_build_inventory_filters(filter_row)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_body.add_child(grid)
	refs["inventory_grid"] = grid
	_build_inventory(grid)

func _slot_card(slot: Dictionary, item: Dictionary) -> Button:
	var button := _transparent_button()
	button.custom_minimum_size = Vector2(132, 136)
	button.clip_contents = true
	var rarity := str(item.get("rarity", "일반")) if not item.is_empty() else "일반"
	var frame := _nine_patch(_rarity_asset(rarity), 22)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 8
	center.offset_top = 6
	center.offset_right = -8
	center.offset_bottom = -6
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(center)
	var icon := _icon(str(item.get("icon", slot.icon)), Vector2(82, 82))
	if item.is_empty():
		icon.modulate = Color(0.55, 0.51, 0.65, 0.72)
	center.add_child(icon)
	var badge_text := "미장착"
	if not item.is_empty():
		badge_text = "Lv.%s" % str(item.get("level")) if item.has("level") else str(item.get("rarity", "일반"))
	var badge := _label(badge_text, 12, _rarity_color(rarity), HORIZONTAL_ALIGNMENT_RIGHT, true)
	badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = -74
	badge.offset_top = 4
	badge.offset_right = -7
	badge.offset_bottom = 30
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(badge)
	return button

func _build_inventory_filters(filter_row: HBoxContainer) -> void:
	_clear_children(filter_row)
	var buttons: Array[Button] = []
	for filter_name in ["전체", "무기", "방어구", "장신구"]:
		var selected := str(filter_name) == inventory_filter
		var button := _transparent_button()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 62
		if selected:
			var plate := _nine_patch("inventory_filter_active.svg", 28)
			plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(plate)
		var label := _label(str(filter_name), 15, INK if selected else WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.offset_left = 2
		label.offset_right = -2
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(label)
		var selected_filter := str(filter_name)
		button.pressed.connect(func() -> void: _select_inventory_filter(selected_filter))
		filter_row.add_child(button)
		buttons.append(button)
	refs["inventory_filter_buttons"] = buttons

func _build_inventory(grid: GridContainer) -> void:
	_clear_children(grid)
	var inventory_items: Array = []
	if review_fixture.has("gear"):
		inventory_items = (review_fixture.gear as Dictionary).get("inventory", [])
	if not inventory_items.is_empty():
		for item: Dictionary in inventory_items:
			var kind := str(item.get("kind", ""))
			if inventory_filter != "전체" and _kind_label(kind) != inventory_filter:
				continue
			var tile := _inventory_item(item)
			var selected_item := item.duplicate(true)
			tile.pressed.connect(func() -> void: _show_gear_detail({}, selected_item))
			grid.add_child(tile)
		refs["inventory_item_buttons"] = grid.get_children()
	else:
		var empty: Control = _build_empty_state(grid, "보유 장비가 없습니다", "장비 인벤토리에 표시할 항목이 없습니다.", "shortcut_equipment", 148)
		refs["inventory_empty"] = empty

func _select_inventory_filter(filter_name: String) -> void:
	inventory_filter = filter_name
	_build_inventory_filters(refs.inventory_filters as HBoxContainer)
	_build_inventory(refs.inventory_grid as GridContainer)
	(refs.scroll as ScrollContainer).scroll_vertical = 0

func _inventory_item(item: Dictionary) -> Button:
	var button := _transparent_button()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 144)
	button.clip_contents = true
	var frame := _nine_patch(_rarity_asset(str(item.get("rarity", "희귀"))), 20)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 6
	center.offset_top = 5
	center.offset_right = -6
	center.offset_bottom = -5
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(center)
	center.add_child(_icon(str(item.get("icon", "weapon_swords")), Vector2(86, 86)))
	var level_text := "Lv.%s" % str(item.get("level")) if item.has("level") else str(item.get("rarity", "희귀"))
	var level := _label(level_text, 12, _rarity_color(str(item.get("rarity", "희귀"))), HORIZONTAL_ALIGNMENT_RIGHT, true)
	level.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	level.offset_left = -74
	level.offset_top = 3
	level.offset_right = -5
	level.offset_bottom = 29
	level.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(level)
	return button

func _show_gear_detail(slot: Dictionary, item: Dictionary) -> void:
	if item.is_empty():
		_show_simple_popup("비어 있는 슬롯", "현재 장착 가능한 장비가 없습니다.", str(slot.get("icon", "shortcut_equipment")), [], 390)
		return
	var body := _open_popup(str(item.get("name", "장비 상세")), "%s   ·   %s" % [str(slot.get("name", _kind_label(str(item.get("kind", ""))))), str(item.get("rarity", "희귀"))], 760)
	var compact_popup := DisplayServer.window_get_size().x <= 360
	body.add_child(_icon(str(item.get("icon", "weapon_swords")), Vector2(120, 120) if compact_popup else Vector2(150, 150)))
	var compare := _panel("장착 비교", "현재 능력치와 선택 장비", 250 if compact_popup else 210)
	body.add_child(compare.root)
	compare.body.add_child(_label("현재  %s" % str(item.get("equipped_stats", "ATK  68  ·  DEF  27  ·  HP  545")), 13, MUTED))
	compare.body.add_child(_label("선택  %s" % str(item.get("stats", "ATK +12")), 14, PALE_GOLD))
	var effect := str(item.get("effect", "고유 효과는 이 장비 등급에서 해금됩니다."))
	body.add_child(_label(effect, 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	for action in ["장착", "강화", "합성"]:
		var button := _image_button(action, UI + "frames/button_violet.svg", 52)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = true
		_mark_disabled(button)
		actions.add_child(button)
	(refs.get("popup_footer") as VBoxContainer).add_child(actions)

func _build_adventure(content: VBoxContainer) -> void:
	var progress := _chapter_progress_panel()
	content.add_child(progress.root)
	refs["chapter_start"] = progress.button
	refs["chapter_panel"] = progress.root
	if review_fixture.has("adventure"):
		var cards: Array = (review_fixture.adventure as Dictionary).get("dungeons", DUNGEON_DATA)
		for item: Dictionary in cards:
			var card := _dungeon_card(item)
			var dungeon_info := item.duplicate(true)
			card.pressed.connect(func() -> void: _show_adventure_detail(dungeon_info))
			content.add_child(card)
			var dungeon_buttons: Array = refs.get_or_add("dungeon_buttons", [])
			dungeon_buttons.append(card)

func _chapter_progress_panel() -> Dictionary:
	var panel := Control.new()
	panel.name = "MainChapterBanner"
	panel.custom_minimum_size = Vector2(0, 310)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.clip_contents = true
	var surface := _nine_patch("adventure_chapter_banner.svg", 30)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(surface)
	var art_pane := Control.new()
	art_pane.anchor_left = 0.62
	art_pane.anchor_top = 0.055
	art_pane.anchor_right = 0.985
	art_pane.anchor_bottom = 0.945
	art_pane.clip_contents = true
	art_pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(art_pane)
	var chapter_art := _texture(ART + "twilight_arena.png", TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	chapter_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_pane.add_child(chapter_art)
	var art_shade := ColorRect.new()
	art_shade.color = Color(0.07, 0.035, 0.12, 0.16)
	art_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_pane.add_child(art_shade)
	var chapter_hero := _texture("res://assets/home/orb_knight_hero.png", TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	chapter_hero.anchor_left = 0.08
	chapter_hero.anchor_top = 0.04
	chapter_hero.anchor_right = 0.92
	chapter_hero.anchor_bottom = 0.96
	art_pane.add_child(chapter_hero)
	var next_index := mini(int(profile.get("highest_stage_reached")) + 1, chapter.size())
	if bool(profile.get("chapter_cleared")):
		next_index = chapter.size()
	var stage: Dictionary = chapter[maxi(next_index - 1, 0)] if not chapter.is_empty() else {}
	var name := str(stage.get("title", "초록의 회랑"))
	var details := MarginContainer.new()
	details.anchor_left = 0.035
	details.anchor_top = 0.09
	details.anchor_right = 0.61
	details.anchor_bottom = 0.97
	details.add_theme_constant_override("margin_left", 6)
	details.add_theme_constant_override("margin_top", 2)
	details.add_theme_constant_override("margin_right", 7)
	details.add_theme_constant_override("margin_bottom", 2)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(details)
	var details_stack := VBoxContainer.new()
	details_stack.add_theme_constant_override("separation", 2)
	details.add_child(details_stack)
	var eyebrow := _label("메인 챕터  ·  제1장", 12, GOLD, HORIZONTAL_ALIGNMENT_LEFT, false)
	details_stack.add_child(eyebrow)
	var chapter_title := _label(name, 20, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	details_stack.add_child(chapter_title)
	var stage_label := _label("1-%d  ·  교전 %d/%d" % [next_index, mini(int(profile.get("highest_stage_reached")), chapter.size()), chapter.size()], 13, WHITE, HORIZONTAL_ALIGNMENT_LEFT, false)
	details_stack.add_child(stage_label)
	var count := mini(int(profile.get("highest_stage_reached")), chapter.size())
	var progress := Control.new()
	progress.custom_minimum_size.y = 22
	progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var track := _nine_patch("reward_track.svg", 28)
	track.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.add_child(track)
	var fill := _nine_patch("reward_fill.svg", 24)
	var ratio := clampf(float(count) / maxf(float(chapter.size()), 1.0), 0.0, 1.0)
	fill.anchor_left = 0.0
	fill.anchor_top = 0.0
	fill.anchor_right = ratio
	fill.anchor_bottom = 1.0
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.add_child(fill)
	details_stack.add_child(progress)
	var actions := HBoxContainer.new()
	actions.custom_minimum_size.y = 72
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_theme_constant_override("separation", 6)
	details_stack.add_child(actions)
	var rewards_button := _image_button("보상", UI + "frames/button_violet.svg", 68, "reward_chest_gold")
	rewards_button.custom_minimum_size.y = 68
	rewards_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rewards_button.pressed.connect(func() -> void: reward_requested.emit())
	actions.add_child(rewards_button)
	var start := _image_button("시작", UI + "frames/button_gold.svg", 68, "weapon_swords")
	start.custom_minimum_size.y = 68
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(func() -> void: start_requested.emit())
	actions.add_child(start)
	return {"root": panel, "body": panel, "button": start, "reward_button": rewards_button, "progress": progress}

func _dungeon_card(item: Dictionary) -> Button:
	var button := _transparent_button()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var viewport_width := float(DisplayServer.window_get_size().x)
	if viewport_width <= 0.0:
		viewport_width = get_viewport_rect().size.x
	button.custom_minimum_size = Vector2(0, 230 if viewport_width <= 340.0 else 218)
	button.clip_contents = true
	var art_name := str(item.get("art", DUNGEON_ART_BY_ID.get(str(item.get("id", "gold")), "gold-vein.png")))
	var surface := _nine_patch("adventure_banner.svg", 30)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(surface)
	var tone := Color(str(item.get("tone", _dungeon_tone(str(item.get("id", ""))))))
	var color_wash := ColorRect.new()
	color_wash.anchor_left = 0.025
	color_wash.anchor_top = 0.06
	color_wash.anchor_right = 0.60
	color_wash.anchor_bottom = 0.94
	color_wash.color = Color(tone.r, tone.g, tone.b, 0.22)
	color_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(color_wash)
	var art_pane := Control.new()
	art_pane.anchor_left = 0.61
	art_pane.anchor_top = 0.055
	art_pane.anchor_right = 0.985
	art_pane.anchor_bottom = 0.945
	art_pane.clip_contents = true
	art_pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(art_pane)
	var art := _texture(DUNGEON_ART_ROOT + art_name, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_pane.add_child(art)
	var art_shade := ColorRect.new()
	art_shade.color = Color(0.035, 0.02, 0.07, 0.13)
	art_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_pane.add_child(art_shade)
	var info_margin := MarginContainer.new()
	info_margin.anchor_left = 0.035
	info_margin.anchor_top = 0.055
	info_margin.anchor_right = 0.60
	info_margin.anchor_bottom = 0.945
	info_margin.add_theme_constant_override("margin_left", 5)
	info_margin.add_theme_constant_override("margin_top", 1)
	info_margin.add_theme_constant_override("margin_right", 6)
	info_margin.add_theme_constant_override("margin_bottom", 1)
	info_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(info_margin)
	var info_stack := VBoxContainer.new()
	info_stack.add_theme_constant_override("separation", 0)
	info_margin.add_child(info_stack)
	var type_row := HBoxContainer.new()
	type_row.custom_minimum_size.y = 34
	type_row.add_theme_constant_override("separation", 7)
	type_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_stack.add_child(type_row)
	type_row.add_child(_icon(str(item.get("icon", "weapon_swords")), Vector2(30, 30)))
	var type_label := _label(str(item.get("type", "던전")), 14, WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	type_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_row.add_child(type_label)
	var title := _label(str(item.get("name", "도전")), 18, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	info_stack.add_child(title)
	var copy := _label(_dungeon_banner_copy(str(item.get("id", ""))), 14, WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	info_stack.add_child(copy)
	var reward_parts := str(item.get("reward", "보상 미리보기")).split("·")
	var reward_text := str(reward_parts[1]).strip_edges() if reward_parts.size() > 1 else str(reward_parts[0]).strip_edges()
	var reward := _label("보상  ·  " + reward_text, 14, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	info_stack.add_child(reward)
	return button

func _dungeon_detail_art(item: Dictionary) -> Control:
	var wrapper := Control.new()
	wrapper.custom_minimum_size = Vector2(0, 240)
	wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrapper.clip_contents = true
	var art_name := str(item.get("art", DUNGEON_ART_BY_ID.get(str(item.get("id", "gold")), "gold-vein.png")))
	var art := _texture(DUNGEON_ART_ROOT + art_name, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrapper.add_child(art)
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.025, 0.08, 0.25)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.add_child(shade)
	var frame := _nine_patch("dungeon_art_frame.svg", 28)
	var rim_colors := {"legendary": GOLD, "rare": BLUE, "epic": Color("#c593ff")}
	frame.modulate = rim_colors.get(str(item.get("frame", "rare")), WHITE)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.add_child(frame)
	var label := _label(str(item.get("type", "모험")), 16, WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	label.anchor_left = 0.0
	label.anchor_top = 1.0
	label.anchor_right = 1.0
	label.anchor_bottom = 1.0
	label.offset_left = 18
	label.offset_top = -58
	label.offset_right = -18
	label.offset_bottom = -18
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.add_child(label)
	return wrapper

func _show_adventure_detail(item: Dictionary) -> void:
	var body := _open_popup(str(item.get("name", "도전")), str(item.get("type", "모험")), 880)
	body.add_child(_dungeon_detail_art(item))
	body.add_child(_label(str(item.get("copy", "도전 정보를 확인하세요.")), 14, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	var difficulty := _panel("난이도", "도전 강도를 확인합니다.", 190)
	body.add_child(difficulty.root)
	var levels := HBoxContainer.new()
	levels.add_theme_constant_override("separation", 5)
	for level in ["일반", "정예", "극한"]:
		var chip := _image_button(level, UI + "frames/button_violet.svg", 42)
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.disabled = true
		_mark_disabled(chip)
		levels.add_child(chip)
	difficulty.body.add_child(levels)
	var rewards := _panel("보상 미리보기", "", 132)
	body.add_child(rewards.root)
	rewards.body.add_child(_label(str(item.get("reward", "주요 보상")), 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var entry := _label("입장 정보와 전투 규칙을 확인하세요.", 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true)
	body.add_child(entry)
	var enter := _image_button("도전 시작", UI + "frames/button_gold.svg", 56, "weapon_swords")
	enter.disabled = true
	_mark_disabled(enter)
	(refs.get("popup_footer") as VBoxContainer).add_child(enter)

func _build_growth(content: VBoxContainer) -> void:
	var stage := Control.new()
	stage.name = "GrowthShowcase"
	var viewport_size := DisplayServer.window_get_size()
	var compact_aspect := viewport_size.y > 0 and float(viewport_size.x) / float(viewport_size.y) > 0.55
	stage.custom_minimum_size.y = 320 if compact_aspect else 520
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var backdrop := _texture(GROWTH_STAGE_PATH, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(backdrop)
	var shadow := _texture(ART + "frames/hero_ground_shadow.svg", TextureRect.STRETCH_SCALE)
	shadow.anchor_left = 0.34
	shadow.anchor_top = 0.62
	shadow.anchor_right = 0.66
	shadow.anchor_bottom = 0.78
	stage.add_child(shadow)
	var hero := _texture("res://assets/home/orb_knight_hero.png")
	hero.anchor_left = 0.34
	hero.anchor_top = 0.21
	hero.anchor_right = 0.66
	hero.anchor_bottom = 0.74
	stage.add_child(hero)
	content.add_child(stage)
	refs["growth_stage"] = stage
	refs["growth_hero"] = hero

	if review_fixture.has("growth"):
		_build_growth_milestones(content, (review_fixture.growth as Dictionary).get("milestones", []))
	var cards := GridContainer.new()
	cards.columns = 3
	cards.add_theme_constant_override("h_separation", 8)
	cards.add_theme_constant_override("v_separation", 8)
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(cards)
	refs["growth_cards"] = []
	refs["growth_card_upgrade_buttons"] = []
	var fixture_stats: Array = []
	if review_fixture.has("growth"):
		fixture_stats = (review_fixture.growth as Dictionary).get("stats", [])
	var definitions := [
		{"id": "health", "name": "체력", "key": "max_hp", "icon": "health-heart", "color": MINT},
		{"id": "attack", "name": "공격력", "key": "attack", "icon": "weapon_swords", "color": RED},
		{"id": "defense", "name": "방어력", "key": "defense", "icon": "defense-shield", "color": BLUE}
	]
	var fixture_indices := {"attack": 0, "defense": 1, "health": 2}
	for index in range(definitions.size()):
		var definition: Dictionary = definitions[index]
		var fixture_index := int(fixture_indices.get(str(definition.id), index))
		var data: Dictionary = fixture_stats[fixture_index] if fixture_index < fixture_stats.size() else {}
		var card := _growth_card(definition, data)
		var stat_definition := definition.duplicate(true)
		var stat_fixture := data.duplicate(true)
		card.pressed.connect(func() -> void: _show_growth_detail(stat_definition, stat_fixture))
		cards.add_child(card)
		refs.growth_cards.append(card)

func _growth_card(definition: Dictionary, data: Dictionary) -> Button:
	var button := _transparent_button()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 440)
	var frame_name := "growth_stat_card.svg"
	var frame := _nine_patch(frame_name, 24)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 9
	box.offset_top = 8
	box.offset_right = -9
	box.offset_bottom = -8
	box.add_theme_constant_override("separation", 2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)
	var name_label := _label(str(definition.name), 16, CREAM_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(name_label)
	var level_label := _label("Lv.%s" % str(data.get("level", 0)) if not data.is_empty() else "현재 능력", 13, Color("#7f562d"), HORIZONTAL_ALIGNMENT_CENTER, true)
	level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(level_label)
	var icon := _icon(str(definition.icon), Vector2(72, 72))
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var current := int(profile.get(str(definition.key)))
	if str(definition.key) == "max_hp":
		current = roundi(float(profile.get("max_hp")))
	var current_label := _label(_format_short(current), 22, definition.color, HORIZONTAL_ALIGNMENT_CENTER, true)
	current_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(current_label)
	if not data.is_empty():
		var next_label := _label("다음 +%s" % str(data.get("increase", "?")), 15, Color("#4d8d5c"), HORIZONTAL_ALIGNMENT_CENTER, true)
		next_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(next_label)
		var cost_row := HBoxContainer.new()
		cost_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cost_row.alignment = BoxContainer.ALIGNMENT_CENTER
		cost_row.add_theme_constant_override("separation", 3)
		cost_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cost_row.add_child(_icon("currency_coin", Vector2(26, 26)))
		var cost_label := _label(_format_number(int(data.get("cost", 0))), 14, Color("#714716"), HORIZONTAL_ALIGNMENT_CENTER, true)
		cost_label.custom_minimum_size.x = 108
		cost_row.add_child(cost_label)
		box.add_child(cost_row)
		var upgrade := _transparent_button()
		upgrade.custom_minimum_size.y = 62
		var upgrade_frame := _nine_patch("button_gold.svg", 30)
		upgrade_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		upgrade_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		upgrade.add_child(upgrade_frame)
		var upgrade_label := _label("강화", 14, INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		upgrade_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		upgrade_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		upgrade.add_child(upgrade_label)
		upgrade.disabled = true
		upgrade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mark_disabled(upgrade)
		box.add_child(upgrade)
		refs.growth_card_upgrade_buttons.append(upgrade)
	else:
		var active_label := _label("전투 적용 중", 13, Color("#4d8d5c"), HORIZONTAL_ALIGNMENT_CENTER, true)
		active_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(active_label)
	return button

func _show_growth_detail(definition: Dictionary, data: Dictionary) -> void:
	var current := int(profile.get(str(definition.key)))
	if str(definition.key) == "max_hp":
		current = roundi(float(profile.get("max_hp")))
	var body := _open_popup(str(definition.name) + " 강화", "전투에 적용되는 능력치", 700)
	body.add_child(_icon(str(definition.icon), Vector2(120, 120)))
	var before_after := _panel("현재 / 강화 후", "", 180)
	body.add_child(before_after.root)
	before_after.body.add_child(_label("현재  %s" % _format_number(current), 15, WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	if not data.is_empty():
		before_after.body.add_child(_label("강화 후  %s   (+%s)" % [str(data.get("next", "?")), str(data.get("increase", "?"))], 15, MINT, HORIZONTAL_ALIGNMENT_CENTER))
		body.add_child(_label("강화 비용  %s 골드" % _format_number(int(data.get("cost", 0))), 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		before_after.body.add_child(_label("현재 적용 능력치만 확인할 수 있습니다.", 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true))
	var upgrade := _image_button("강화", UI + "frames/button_gold.svg", 54)
	upgrade.disabled = true
	_mark_disabled(upgrade)
	refs["growth_upgrade_button"] = upgrade
	(refs.get("popup_footer") as VBoxContainer).add_child(upgrade)

func _build_growth_milestones(content: VBoxContainer, milestones: Array) -> void:
	var panel := Control.new()
	panel.name = "GrowthRewardTrack"
	panel.custom_minimum_size.y = 176
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var plate := _nine_patch("reward_surface.svg", 32)
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(plate)
	content.add_child(panel)
	refs["growth_milestones_panel"] = panel
	var progress_value := 0.0
	if review_fixture.has("growth"):
		progress_value = float((review_fixture.growth as Dictionary).get("progress", 0.42))
	var summary := HBoxContainer.new()
	summary.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	summary.offset_left = 36
	summary.offset_top = 8
	summary.offset_right = -36
	summary.offset_bottom = 38
	summary.add_theme_constant_override("separation", 6)
	summary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(summary)
	var current_stage := 0
	for milestone: Dictionary in milestones:
		if float(milestone.get("progress", 1.0)) <= progress_value:
			current_stage += 1
	var summary_title := _label("누적 성장 보상", 16, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	summary_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.add_child(summary_title)
	var stage_progress_label := _label("%d / %d" % [current_stage, milestones.size()], 14, WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	stage_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.add_child(stage_progress_label)
	var track_area := Control.new()
	track_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	track_area.offset_left = 20
	track_area.offset_top = 40
	track_area.offset_right = -20
	track_area.offset_bottom = -8
	track_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(track_area)
	var progress_bar := Control.new()
	progress_bar.anchor_left = 0.02
	progress_bar.anchor_top = 0.40
	progress_bar.anchor_right = 0.98
	progress_bar.anchor_bottom = 0.60
	var track := _nine_patch("reward_track.svg", 28)
	track.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_bar.add_child(track)
	var fill := _nine_patch("reward_fill.svg", 24)
	fill.anchor_left = 0.0
	fill.anchor_top = 0.0
	fill.anchor_right = clampf(progress_value, 0.0, 1.0)
	fill.anchor_bottom = 1.0
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_bar.add_child(fill)
	track_area.add_child(progress_bar)
	refs["growth_progress_fill"] = fill
	for milestone: Dictionary in milestones:
		var milestone_progress := clampf(float(milestone.get("progress", 1.0)), 0.0, 1.0)
		var marker := Control.new()
		marker.anchor_left = clampf(0.02 + milestone_progress * 0.96, 0.10, 0.90)
		marker.anchor_right = marker.anchor_left
		marker.anchor_top = 0.0
		marker.anchor_bottom = 1.0
		marker.offset_left = -28
		marker.offset_right = 28
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track_area.add_child(marker)
		var reward := _icon(str(milestone.get("icon", "reward_chest_blue")), Vector2(48, 48))
		reward.position = Vector2(0, 0)
		reward.size = Vector2(56, 56)
		reward.modulate = WHITE if milestone_progress <= progress_value else Color(0.54, 0.49, 0.6, 0.78)
		marker.add_child(reward)
		var label := _label(str(milestone.get("label", "보상")), 12, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_left = -55
		label.offset_top = -34
		label.offset_right = 55
		label.offset_bottom = -2
		marker.add_child(label)
	refs["growth_milestone_labels"] = track_area

func _show_chest_result() -> void:
	var result: Dictionary = {}
	if review_fixture.has("shop"):
		result = (review_fixture.shop as Dictionary).get("chest_result", {})
	var body := _open_popup(str(result.get("title", "상자 결과")), str(result.get("subtitle", "획득 장비 미리보기")), 640)
	var rewards: Array = result.get("items", [])
	for item: Dictionary in rewards:
		var card := _result_item_card(item)
		body.add_child(card)
	if rewards.is_empty():
		body.add_child(_label("표시할 결과가 없습니다.", 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var confirm := _image_button("확인", UI + "frames/button_gold.svg", 52)
	confirm.pressed.connect(_close_popup)
	(refs.get("popup_footer") as VBoxContainer).add_child(confirm)

func _result_item_card(item: Dictionary) -> Control:
	var card := Control.new()
	card.custom_minimum_size.y = 104
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var frame := _nine_patch(_rarity_asset(str(item.get("rarity", "희귀"))), 26)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(frame)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	row.offset_top = 5
	row.offset_right = -10
	row.offset_bottom = -5
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	row.add_child(_icon(str(item.get("icon", "weapon_swords")), Vector2(68, 68)))
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 2)
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.add_child(_label(str(item.get("name", "장비")), 14, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true))
	var details := "%s 등급" % str(item.get("rarity", "희귀"))
	if item.has("stats"):
		details += "  ·  " + str(item.get("stats"))
	copy.add_child(_label(details, 12, WHITE, HORIZONTAL_ALIGNMENT_LEFT, true))
	row.add_child(copy)
	return card

func _show_product_detail(product: Dictionary) -> void:
	var body := _open_popup(str(product.get("name", "상품 상세")), str(product.get("rarity", "")), 580)
	var icon_size := Vector2(120, 120) if DisplayServer.window_get_size().x <= 360 else Vector2(154, 154)
	body.add_child(_icon(str(product.get("icon", "reward_chest_gold")), icon_size))
	body.add_child(_label(str(product.get("description", "상품 내용을 확인하세요.")), 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	body.add_child(_label(str(product.get("contents", "보상 구성")), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true))
	body.add_child(_label(str(product.get("price", "가격 정보 없음")), 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var confirm := _image_button("상품 확인", UI + "frames/button_gold.svg", 52)
	confirm.disabled = true
	_mark_disabled(confirm)
	(refs.get("popup_footer") as VBoxContainer).add_child(confirm)

func _show_simple_popup(title: String, subtitle: String, icon_name: String, lines: Array, height: float) -> void:
	var body := _open_popup(title, subtitle, height)
	body.add_child(_icon(icon_name, Vector2(128, 128)))
	for line: String in lines:
		body.add_child(_label(line, 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	var close := _image_button("닫기", UI + "frames/button_gold.svg", 52)
	close.pressed.connect(_close_popup)
	(refs.get("popup_footer") as VBoxContainer).add_child(close)

func _open_popup(title: String, subtitle: String, target_height: float) -> VBoxContainer:
	_close_popup()
	var modal: Control = refs.modal_root
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.025, 0.012, 0.045, 0.80)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_close_popup()
	)
	modal.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(center)
	var panel := Control.new()
	panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 34, 580), minf(target_height, get_viewport_rect().size.y - 50))
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_art := _nine_patch("modal_panel.svg", 42)
	panel_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(panel_art)
	refs["popup_panel"] = panel
	center.add_child(panel)
	var inner := MarginContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.add_theme_constant_override("margin_left", 16)
	inner.add_theme_constant_override("margin_top", 14)
	inner.add_theme_constant_override("margin_right", 16)
	inner.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(inner)
	var shell := VBoxContainer.new()
	shell.add_theme_constant_override("separation", 10)
	inner.add_child(shell)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 4)
	var title_label := _label(title, 19, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_label)
	var close := _transparent_button()
	close.custom_minimum_size = Vector2(92, 92)
	var close_frame := _nine_patch("close_button.svg", 22)
	close_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	close_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close.add_child(close_frame)
	var close_center := CenterContainer.new()
	close_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	close_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var close_icon := _icon("close_x", Vector2(38, 38))
	close_center.add_child(close_icon)
	close.add_child(close_center)
	close.pressed.connect(_close_popup)
	title_row.add_child(close)
	refs["popup_close"] = close
	refs["popup_close_icon"] = close_icon
	shell.add_child(title_row)
	if not subtitle.is_empty():
		shell.add_child(_label(subtitle, 11, MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var scroll := ScrollContainer.new()
	refs["popup_scroll"] = scroll
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shell.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	scroll.add_child(body)
	refs["popup_body"] = body
	var footer := VBoxContainer.new()
	footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_theme_constant_override("separation", 8)
	shell.add_child(footer)
	refs["popup_footer"] = footer
	return body

func _close_popup() -> void:
	if not refs.has("modal_root"):
		return
	var modal: Control = refs.modal_root
	for child in modal.get_children():
		modal.remove_child(child)
		child.queue_free()
	modal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in ["popup_body", "popup_scroll", "popup_panel", "popup_close", "popup_close_icon", "popup_footer"]:
		refs.erase(key)

func _panel(title: String, subtitle: String, minimum_height: float, frame_filename: String = "content_surface.svg") -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size.y = minimum_height
	var plate := _nine_patch(frame_filename, 30)
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(plate)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	root.add_child(margin)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(body)
	if not title.is_empty():
		body.add_child(_label(title, 18, PALE_GOLD, HORIZONTAL_ALIGNMENT_LEFT, true))
	if not subtitle.is_empty():
		body.add_child(_label(subtitle, 14, MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	return {"root": root, "body": body}

func _build_empty_state(parent: Control, title: String, copy: String, icon_name: String, height: float) -> Control:
	var state := Control.new()
	state.custom_minimum_size.y = height
	var frame := _nine_patch("item_epic.svg", 34)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	state.add_child(frame)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 16
	box.offset_top = 14
	box.offset_right = -16
	box.offset_bottom = -14
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 7)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	state.add_child(box)
	var art := _icon(icon_name, Vector2(114, 114))
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(art)
	box.add_child(_label(title, 17, PALE_GOLD, HORIZONTAL_ALIGNMENT_CENTER, true))
	box.add_child(_label(copy, 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER, true))
	parent.add_child(state)
	return state

func _image_button(text: String, frame_path: String, height: float, icon_name: String = "") -> Button:
	var button := _transparent_button()
	button.custom_minimum_size.y = maxf(height, 100.0)
	var frame := _nine_patch(frame_path.get_file(), 34)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	row.offset_right = -10
	row.add_theme_constant_override("separation", 6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	if not icon_name.is_empty():
		row.add_child(_icon(icon_name, Vector2(36, 36)))
	var label := _label(text, 16, INK if frame_path.ends_with("button_gold.svg") else WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	button.mouse_entered.connect(func() -> void: frame.modulate = Color(1.12, 1.08, 1.0))
	button.mouse_exited.connect(func() -> void: frame.modulate = Color.WHITE)
	button.button_down.connect(func() -> void: frame.modulate = Color(0.88, 0.84, 0.92))
	button.button_up.connect(func() -> void: frame.modulate = Color.WHITE)
	return button

func _category_button(item: Dictionary, selected: bool) -> Button:
	var button := _transparent_button()
	button.custom_minimum_size.y = 96
	var frame_path := "button_gold.svg" if selected else "button_violet.svg"
	var frame := _nine_patch(frame_path, 32)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(frame)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 2
	box.offset_top = 2
	box.offset_right = -2
	box.offset_bottom = -2
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)
	var icon := _icon(str(item.icon), Vector2(48, 48))
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	box.add_child(_label(str(item.name), 16, INK if selected else WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	return button

func _transparent_button() -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	return button

func _nine_patch(filename: String, margin: int) -> NinePatchRect:
	var frame := NinePatchRect.new()
	var frame_path := UI + "frames/" + filename
	if not FileAccess.file_exists(frame_path):
		frame_path = ART + "frames/" + filename
	frame.texture = load(frame_path) as Texture2D
	frame.patch_margin_left = margin
	frame.patch_margin_right = margin
	frame.patch_margin_top = margin
	frame.patch_margin_bottom = margin
	frame.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	frame.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	return frame

func _icon(kind: String, target_size: Vector2) -> TextureRect:
	var texture_rect := TextureRect.new()
	texture_rect.texture = load(str(ICON_PATHS.get(kind, ICON_PATHS.get("shortcut_equipment")))) as Texture2D
	texture_rect.custom_minimum_size = target_size
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return texture_rect

func _texture(path: String, stretch_mode: TextureRect.StretchMode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var texture_rect := TextureRect.new()
	texture_rect.texture = load(path) as Texture2D
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = stretch_mode
	texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return texture_rect

func _label(text: String, size: int, tint: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.add_theme_font_override("font", body_font if size <= 14 else title_font)
	label.add_theme_font_size_override("font_size", roundi(float(maxi(size, 14)) * _ui_font_scale()))
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", 2)
	label.clip_text = not wrap
	return label

func _margin(parent: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
	parent.add_child(margin)
	return margin

func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _section_title(id: String) -> String:
	match id:
		"shop": return "상점"
		"gear": return "장비"
		"adventure": return "모험"
		"growth": return "성장"
		_: return "홈"

func _section_subtitle(id: String) -> String:
	match id:
		"shop": return "장비 상자 · 추천 · 보석 · 패키지"
		"gear": return "장비와 전투 능력치"
		"adventure": return "챕터와 도전 콘텐츠"
		"growth": return "공격력 · 방어력 · 체력"
		_: return ""

func _section_icon(id: String) -> String:
	match id:
		"shop": return "shortcut_shop"
		"gear": return "shortcut_equipment"
		"adventure": return "shortcut_adventure"
		"growth": return "shortcut_growth"
		_: return "shortcut_home"

func _category_info(id: String) -> Dictionary:
	for item: Dictionary in SHOP_CATEGORIES:
		if str(item.id) == id:
			return item
	return SHOP_CATEGORIES[0]

func _dungeon_tone(id: String) -> String:
	match id:
		"gold": return "#f0b84d"
		"materials": return "#7de0c6"
		"boss": return "#f58d8d"
		"tower": return "#b89af4"
		_: return "#a98cc7"

func _dungeon_banner_copy(id: String) -> String:
	match id:
		"gold": return "황금 수호자와 전투"
		"materials": return "수정 동굴에서 재료 수집"
		"boss": return "거대 수호자에게 도전"
		"tower": return "층별 도전을 이어갑니다"
		_: return "도전 정보를 확인하세요"

func _rarity_asset(rarity: String) -> String:
	return str(RARITY_FRAME.get(rarity, "item_rare.svg"))

func _rarity_color(rarity: String) -> Color:
	match rarity:
		"일반": return Color("#d9e2e8")
		"희귀": return Color("#8dd8ff")
		"영웅": return Color("#d5a0ff")
		"전설", "S": return Color("#ffd166")
		_: return MUTED

func _kind_label(kind: String) -> String:
	match kind:
		"weapon": return "무기"
		"armor": return "방어구"
		"ring", "charm": return "장신구"
		_: return kind

func _format_number(value: int) -> String:
	var digits := str(absi(value))
	var result := ""
	for index in range(digits.length()):
		if index > 0 and (digits.length() - index) % 3 == 0:
			result += ","
		result += digits.substr(index, 1)
	return "-" + result if value < 0 else result

func _format_short(value: int) -> String:
	if value >= 1000000:
		return "%.1fM" % (float(value) / 1000000.0)
	if value >= 10000:
		return "%.1fK" % (float(value) / 1000.0)
	return _format_number(value)

func _ui_font_scale() -> float:
	var physical_width := float(DisplayServer.window_get_size().x)
	if physical_width <= 0.0:
		physical_width = float(get_viewport_rect().size.x)
	if physical_width <= 0.0:
		physical_width = 450.0
	# Menu geometry uses a 720px-wide design viewport and CanvasItems also scales it.
	# Invert that single scale for text so the final rendered size remains readable.
	return clampf(720.0 / physical_width, 0.65, 2.5)

func _mark_disabled(button: Control) -> void:
	button.modulate = Color(0.60, 0.57, 0.64, 0.86)
