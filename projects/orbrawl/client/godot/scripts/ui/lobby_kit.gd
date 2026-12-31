extends Control
## Lobby-only composition. All measurements belong to the same 720-unit safe canvas.
## Never install these overrides on GameUI: that theme also belongs to combat.

signal nav_requested(section: String)
signal start_requested
signal trial_requested(id: String, rank: int)
signal gear_trial_requested(loadout: Dictionary)
signal reward_requested
signal offer_requested

const ART := "res://assets/home/capybara_review/"
const UI := "res://assets/ui/"
const KIT := UI + "atlas_rpg/"
const Cast := preload("res://scripts/roster.gd")
const Dressing := preload("res://scripts/ui/dressing.gd")
const CAST_ROOT := "res://assets/combat/cast/"
var rack: RefCounted
const FONT := preload("res://assets/fonts/NotoSansKR-Variable.ttf")
const TABS := [
	["shop", "상점", "shortcut_shop"], ["gear", "장비", "shortcut_equipment"],
	["home", "홈", "shortcut_home"], ["adventure", "모험", "shortcut_adventure"],
	["growth", "성장", "shortcut_growth"]
]
const WHITE := Color("#fffdf1")
const GOLD := Color("#ffeb84")
const MINT := Color("#86ffbd")
const SOFT := Color("#c1cef7")
const INK := Color("#180f29")
const BROWN := Color("#583124")
const HEAD := 118
const FOOT := 168
const CURRENCIES := {"gold": "currency_coin", "gems": "currency_gem", "parts": "currency_parts"}
const RANK := {"전설": "legend", "영웅": "epic", "희귀": "rare"}
const RANK_COLOR := {"전설": GOLD, "영웅": Color("#ffb6ff"), "희귀": Color("#90eaff")}
const PAPER_INK := Color("#43271f")
const AMETHYST := Color("#7931bf")
const COPPER := Color("#a24712")
const TINT := Color("#f1d3a6")
const PALE := Color("#ffdfb2")

const STATS := [
	["max_hp", "체력", "health-heart", 2], ["attack", "공격력", "weapon_swords", 0],
	["defense", "방어력", "defense-shield", 1]
]

var profile: Node
var chapter: Array
var refs := {}
var section_id: String
var page: Control
var height: float
var face: FontVariation
# Only the mounted lobby and its sheets retain these textures. No static
# references survive a trip to battle. Never cache controls or player data.
var artwork: Dictionary[String, Texture2D] = {}
var _collect_art := false
var _pending_art: Dictionary[String, Array] = {}
var popup: Control
var content: Control
var _old_size: Vector2
var _relayout := false
var _previous_auto_quit := false
var active_dialog: Control
var _notice: Control

func _begin(screen: String, data: Node, stages: Array) -> void:
	section_id = screen
	profile = data
	chapter = stages
	face = FontVariation.new()
	face.base_font = FONT
	face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 900}
	face.spacing_top = -4
	face.spacing_bottom = -4
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if section_id != "dialog":
		_previous_auto_quit = get_tree().quit_on_go_back
		get_tree().quit_on_go_back = false
	resized.connect(_resize_lobby)
	_rebuild()

func _exit_tree() -> void:
	if section_id != "dialog" and not section_id.is_empty():
		get_tree().quit_on_go_back = _previous_auto_quit

func _notification(what: int) -> void:
	# Wait for the OS event to finish propagating before changing the scene tree.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and section_id != "dialog" and is_inside_tree():
		_back.call_deferred(true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (section_id != "home" or is_instance_valid(popup)):
		get_viewport().set_input_as_handled()
		_back(false)

func _back(native: bool) -> void:
	if not is_inside_tree():
		return
	if is_instance_valid(active_dialog) and active_dialog.is_inside_tree():
		active_dialog.call("_close_popup")
	elif is_instance_valid(popup):
		_close_popup()
	elif section_id != "home":
		nav_requested.emit("home")
	elif native and _previous_auto_quit:
		get_tree().quit()

func _resize_lobby() -> void:
	if is_inside_tree() and size != _old_size:
		_rebuild()

func _rebuild() -> void:
	_old_size = size
	if size.x < 1 or size.y < 1:
		return
	_relayout = is_instance_valid(page)
	var offsets := {}
	for key in ["scroll", "popup_scroll"]:
		if refs.has(key):
			var bar: VScrollBar = refs[key].get_v_scroll_bar()
			if bar.max_value > bar.page:
				offsets[key] = bar.value / (bar.max_value - bar.page)
	var dialog_source: Callable = refs.get("dialog_source", Callable())
	_clear_children(self)
	refs.clear()
	popup = null
	var safe := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var physical := DisplayServer.window_get_size()
		var usable := DisplayServer.get_display_safe_area()
		if usable.has_area() and physical.x > 0 and physical.y > 0:
			var ratio := size / Vector2(physical)
			safe = safe.intersection(Rect2(Vector2(usable.position) * ratio, Vector2(usable.size) * ratio))
		# Keep the tab captions clear of an overlaid Android gesture bar.
		# An inset already reported by the device counts towards this margin.
		if OS.get_name() == "Android":
			safe.end.y = minf(safe.end.y, size.y - safe.size.x * 0.05)
	if not safe.has_area():
		safe = Rect2(Vector2.ZERO, size)
	var factor := minf(safe.size.x / 720.0, safe.size.y / 1180.0)
	height = floorf(safe.size.y / factor)
	# Overlap decoding with layout and the other images on this page.
	# The headless renderer has no thread-safe GPU texture upload queue.
	_collect_art = DisplayServer.get_name() != "headless"
	if section_id != "dialog":
		_art(self, "sky", 0, 0, size.x, size.y).stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	page = _area(self, safe.get_center().x - 360 * factor, safe.position.y, 720, height)
	page.scale = Vector2.ONE * factor
	if section_id != "dialog":
		content = _area(page, 0, HEAD, 720, height - HEAD - FOOT)
		_build_content()
		_header()
		_nav()
		_appear(content, false)
	if dialog_source.is_valid():
		dialog_source.call()
	_finish_art()
	for key in offsets:
		if refs.has(key):
			var list: ScrollContainer = refs[key]
			list.sort_children.connect(_restore_scroll.bind(list, offsets[key]), CONNECT_ONE_SHOT)
	_relayout = false

func _restore_scroll(list: ScrollContainer, progress: float) -> void:
	var bar := list.get_v_scroll_bar()
	list.scroll_vertical = roundi(progress * maxf(0, bar.max_value - bar.page))

func _build_content() -> void:
	pass

func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _place(parent: Node, item: Control, x: float, y: float, w: float, h: float) -> void:
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.position = Vector2(x, y)
	item.size = Vector2(w, h)
	parent.add_child(item)

func _area(parent: Node, x: float, y: float, w: float, h: float) -> Control:
	var c := Control.new()
	_place(parent, c, x, y, w, h)
	return c

func _bind_art(target: Control, path: String) -> void:
	if not artwork.has(path):
		if _pending_art.has(path):
			_pending_art[path].append(target)
			return
		if _collect_art and ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
			_pending_art[path] = [target]
			return
		artwork[path] = load(path)
	target.texture = artwork[path]

func _finish_art() -> void:
	# Always collect every request before returning. No deferred work or
	# control references can survive navigation, resize or entry into battle.
	_collect_art = false
	for path in _pending_art:
		var texture := ResourceLoader.load_threaded_get(path) as Texture2D
		if texture == null:
			push_error("Could not load lobby texture " + path)
			continue
		artwork[path] = texture
		for target in _pending_art[path]:
			target.texture = texture
	_pending_art.clear()

func _art(parent: Node, key: String, x: float, y: float, w: float, h: float) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bind_art(t, key if key.begins_with("res://") else KIT + key + ".svg")
	_place(parent, t, x, y, w, h)
	return t

func _icon(parent: Node, key: String, x: float, y: float, w: float, h: float) -> TextureRect:
	var path := UI if "-" in key else ART
	if key.begins_with("res://"):
		path = key
	else:
		path += "icons/" + key + ".png"
	var t := _art(parent, path, x, y, w, h)
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.set_meta("pictogram", true)
	return t

func _plate(parent: Node, key: String, x: float, y: float, w: float, h: float, edge := 30) -> NinePatchRect:
	var surface := NinePatchRect.new()
	_bind_art(surface, KIT + key + ".svg")
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		surface.set_patch_margin(side, edge)
	_place(parent, surface, x, y, w, h)
	return surface

func _text(parent: Node, value: String, x: float, y: float, w: float, h: float, pts := 28, color := WHITE, align := HORIZONTAL_ALIGNMENT_CENTER, outline := 6) -> Label:
	var label := Label.new()
	label.text = value
	label.set_meta("allocated", Vector2(w, h))
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", face)
	label.add_theme_font_size_override("font_size", pts)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", outline)
	if outline > 0:
		label.add_theme_color_override("font_shadow_color", Color(0.05, 0.02, 0.12, 0.85))
		label.add_theme_constant_override("shadow_offset_y", 3)
		label.add_theme_constant_override("shadow_outline_size", outline - 1)
	_place(parent, label, x, y, w, h)
	return label

func _hit(parent: Node, x: float, y: float, w: float, h: float, callback: Callable, hint: String) -> Button:
	var b := Button.new()
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "pressed", "hover", "disabled", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, empty)
	b.accessibility_name = hint
	b.focus_mode = FOCUS_NONE
	_place(parent, b, x, y, w, h)
	b.mouse_filter = MOUSE_FILTER_PASS
	b.disabled = not callback.is_valid()
	if not b.disabled:
		b.pressed.connect(callback)
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		b.button_down.connect(_pressure.bind(b, true))
		b.button_up.connect(_pressure.bind(b, false))
	return b

func _pressure(button: Button, pressed: bool) -> void:
	button.pivot_offset = button.size * 0.5
	var old: Tween = button.get_meta("feedback", null) if button.has_meta("feedback") else null
	if old and old.is_valid():
		old.kill()
	var tween := button.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2.ONE * (0.95 if pressed else 1.0), 0.09)
	tween.tween_property(button, "modulate", Color(0.87, 0.9, 1.0) if pressed else Color.WHITE, 0.09)
	button.set_meta("feedback", tween)

func _key(parent: Node, title: String, skin: String, x: float, y: float, w: float, h: float, action := Callable(), pts := 30) -> Button:
	var b := _hit(parent, x, y, w, h, action, title)
	_plate(b, "key_" + skin, 0, 0, w, h, 26)
	var light := skin == "slate" or skin == "sky" or skin == "coral"
	_text(b, title, 2, 0, w - 4, h - 9, pts, WHITE if light else Color("#442218"), HORIZONTAL_ALIGNMENT_CENTER, 5 if light else 0)
	return b

func _appear(node: Control, pop := true, delay := 0.0) -> void:
	if _relayout:
		return
	# The modal itself keeps blocking the page while its moving controls fade in.
	var in_popup := is_instance_valid(popup) and popup.is_ancestor_of(node)
	node.modulate.a = 0.0 if in_popup or pop else 0.55
	node.pivot_offset = node.size * 0.5
	var t := node.create_tween().set_parallel()
	t.tween_property(node, "modulate:a", 1.0, 0.13).set_delay(delay)
	if in_popup:
		node.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
		t.tween_property(node, "mouse_behavior_recursive", Control.MOUSE_BEHAVIOR_INHERITED, 0.0).set_delay(delay + 0.13)
	if pop:
		node.scale = Vector2.ONE * 0.84
		t.tween_property(node, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(delay)

func _glint(parent: Control, x: float, y: float, delay: float) -> void:
	var spark := _art(parent, "spark", x, y, 30, 38)
	spark.pivot_offset = spark.size * 0.5
	spark.scale = Vector2.ZERO
	var pulse := spark.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_interval(delay)
	pulse.tween_property(spark, "scale", Vector2.ONE, 0.34)
	pulse.tween_property(spark, "scale", Vector2.ZERO, 0.52)
	pulse.tween_interval(1.47)

func _chosen() -> String:
	return profile.roster.active if profile.get("roster") else "rowan"

func _open_cast() -> void:
	_inspect_cast(_chosen())

func _inspect_cast(id: String, level := -1) -> void:
	Dressing.sheet(self,id,level)

func _model(parent: Control, x: float, y: float, w: float, h: float, gear := false) -> Control:
	var model := _area(parent,x,y,w,h)
	Dressing.idle(model,_chosen(),rack.equipped.weapon if rack else "dawn",gear)
	return model

func _float_orb(parent: Control, x: float, ground: float, width: float, lit := true) -> Control:
	var h := width * 0.60
	if lit:
		_art(parent, "orbit", x - width * 0.65, ground - h * 0.30, width * 1.3, h * 0.62)
	var span := width * (0.86 if lit else 0.71)
	var depth := h * (0.34 if lit else 0.21)
	var shadow := _art(parent, "ground", x - width*0.03 - span*0.5, ground - depth*0.5 + h*0.01, span, depth)
	refs.character_shadow = shadow
	var hero := _model(parent, x - width * 0.5, ground - h + 12, width, h)
	var idle := hero.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for delta in [-9, 0]:
		idle.tween_property(hero, "position:y", ground - h + 12 + delta, 1.16)
		idle.parallel().tween_property(shadow, "modulate:a", 0.58 if delta else 1.0, 1.16)
	return hero

func _num(value: int) -> String:
	var raw := str(value)
	for i in range(raw.length() - 3, 0, -3):
		raw = raw.insert(i, ",")
	return raw

func _short(value: int) -> String:
	# Keep three significant digits. Never round a balance up to a purchase threshold.
	if value < 10000:
		return _num(value)
	var digits := str(value)
	var unit := floori((digits.length() - 1) / 3.0)
	var whole := digits.length() - unit * 3
	var amount := digits.left(whole)
	var decimal := digits.substr(whole, 3 - whole).rstrip("0")
	if not decimal.is_empty():
		amount += "." + decimal
	return amount + ["", "K", "M", "B", "T", "Q", "E"][unit]

func _loot_row(row: Control, reward: Dictionary, x: float, y: float, small := false) -> void:
	var side := 39 if small else 49
	var pts := 28 if small else 30
	for field in CURRENCIES:
		if reward.get(field, 0) > 0:
			_icon(row, CURRENCIES[field], x, y - side * 0.5, side, side)
			x += side + 7
			var value := _num(reward[field])
			var w := ceilf(face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pts).x) + 2
			_text(row, value, x, y - 24, w, 48, pts, BROWN if small else WHITE, HORIZONTAL_ALIGNMENT_LEFT, 0 if small else 5)
			x += w + (13 if small else 28)

func _next_stage() -> int:
	return 1 if profile.chapter_cleared else clampi(profile.highest_stage_reached + 1, 1, chapter.size())

func _header() -> void:
	var header := _area(page, 0, 0, 720, HEAD)
	refs.header = header
	_art(header, "hud", 0, 0, 720, HEAD)
	var identity := _hit(header, 0, 0, 291, 111, _route("gear"), "기사 장비와 능력치")
	identity.accessibility_description = "전투력 " + _num(profile.combat_power())
	refs.header_avatar = _art(identity, "face", 8, 7, 100, 100)
	refs.header_portrait = _icon(identity, CAST_ROOT+_chosen()+".png", 16, 15, 84, 84)
	var title: String = Cast.NAMES[Cast.IDS.find(_chosen())]
	if profile.get("roster"): title += "  %d성" % profile.roster.rank_of(_chosen())
	_text(identity,title,118,7,171,47,31,WHITE,HORIZONTAL_ALIGNMENT_LEFT)
	refs.power_panel = _area(identity, 117, 53, 164, 49)
	_icon(refs.power_panel, "weapon_swords", 1, 1, 44, 44)
	_text(refs.power_panel, _short(profile.combat_power()), 51, 0, 112, 46, 32, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	var row := _area(header, 294, 7, 422, 90)
	refs.wallet_row = row
	var values := [profile.gems, profile.gold, profile.parts]
	for i in 3:
		var wallet := _hit(row, i * 141, 0, 140, 90, offer_requested.emit, ["수정", "금화", "성장 재료"][i] + " " + _num(values[i]))
		wallet.tooltip_text = wallet.accessibility_name
		_plate(wallet, "pill", 10, 17, 128, 56, 26)
		_icon(wallet, ["currency_gem", "currency_coin", "currency_parts"][i], 0, 19, 47, 50)
		_text(wallet, _short(values[i]), 46, 20, 89, 48, 27)

func _route(target: String) -> Callable:
	return Callable() if target == section_id else nav_requested.emit.bind(target)

func _nav() -> void:
	var nav := _area(page, 0, height - FOOT, 720, FOOT)
	refs.bottom_nav = nav
	refs.nav_buttons = []
	var cursor := 0
	for info in TABS:
		var selected: bool = info[0] == section_id
		var w := 224 if selected else 124
		var button := _hit(nav, cursor, 0, w, FOOT, _route(info[0]), info[1])
		_art(button, "tab_lit" if selected else "tab_rest", 0, 0, w, FOOT)
		var side := 118 if selected else 100
		_icon(button, info[2], (w - side) * 0.5, -11 if selected else 30, side, side)
		if selected:
			_text(button, info[1], 0, 109, w, 49, 36)
		if selected and not _relayout:
			var symbol := button.get_child(1) as Control
			symbol.pivot_offset = symbol.size * 0.5
			var bounce := symbol.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			bounce.tween_property(symbol, "scale", Vector2.ONE, 0.21).from(Vector2.ONE * 0.75)
		refs.nav_buttons.append(button)
		cursor += w

func _scroller(parent: Control, x: float, y: float, w: float, h: float) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_place(parent, scroll, x, y, w, h)
	scroll.mouse_filter = MOUSE_FILTER_STOP
	return scroll

func _track(parent: Control, x: float, y: float, w: float, progress: float) -> Control:
	refs.progress_track = _plate(parent, "track", x, y, w, 28, 13)
	var fill := _area(parent, x + 4, y + 4, 0, 20)
	fill.clip_contents = true
	_plate(fill, "fill", 0, 0, w - 8, 20, 9)
	var length := (w - 8) * clampf(progress, 0, 1)
	if _relayout:
		fill.size.x = length
		return fill
	fill.create_tween().tween_property(fill, "size:x", length, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return fill

# These are owned selection boxes, independent of any paid draw catalogue.
func _box_title(index: int) -> String:
	return "S 선택 상자" if index else "장비 선택 상자"

func _box_rooms(index: int) -> String:
	var rooms := PackedStringArray()
	for i in chapter.size():
		if int(i == chapter.size() - 1) == index:
			rooms.append(str(chapter[i].room))
	return " · ".join(rooms) + "번 방"

func _tier(parent: Node, item: Dictionary, x: float, y: float, side: float) -> Control:
	var frame := _area(parent, x, y, side, side)
	_art(frame, "slot_" + str(RANK.get(item.get("rarity", ""), "basic")), 0, 0, side, side)
	var icon := _icon(frame, item.icon, side * 0.13, side * 0.13, side * 0.74, side * 0.74)
	frame.set_meta("rank_icon", icon)
	return frame

func _modal_shell(source: Callable, switching := false) -> Control:
	_close_popup()
	refs.dialog_source = source
	popup = Control.new()
	add_child(popup)
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.025, 0.02, 0.105, 0.80)
	_place(popup, dim, 0, 0, size.x, size.y)
	if not _relayout and not switching:
		dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.10).from(0.45)
	var shell := _area(popup, page.position.x, page.position.y, 720, height)
	shell.scale = page.scale
	return shell

func _folio(title: String, badge: String, source: Callable, body_height: int, legend := false, compact := false) -> VBoxContainer:
	if is_instance_valid(_notice):
		_notice.hide()
	var shell := _modal_shell(source)
	var footer_h := 94 if compact else 166
	var bottom := 156 + body_height + footer_h
	var panel := _area(shell, 40, (height - bottom - 104) * 0.5, 640, bottom + 104)
	refs.popup_panel = panel
	_plate(panel, "folio", 0, 28, 640, bottom - 26, 83)
	_art(panel, "folio_legend" if legend else "folio_epic", 20, 0, 600, 106)
	_text(panel, title, 78, 0, 484, 63, 40, WHITE)
	_text(panel, badge, 244, 64, 152, 43, 27, GOLD if legend else Color("#f4d6ff"), HORIZONTAL_ALIGNMENT_CENTER, 3)
	var list := _scroller(panel, 22, 110, 596, body_height)
	refs.popup_scroll = list
	var body := VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	list.add_child(body)
	refs.popup_body = body
	refs.popup_footer = _area(panel, 22, 114 + body_height, 596, footer_h)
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

func _sheet_button(label: String, index: int, count: int, callback: Callable, primary := false, hint := "") -> Button:
	var step := 600.0 / count
	var w := minf(222, step - 18)
	var x := 298 + step * (index - (count - 1) * 0.5) - w * 0.5
	var key := _hit(refs.popup_footer, x, refs.popup_footer.size.y - 94, w, 94, callback, label if hint.is_empty() else hint)
	var skin := "lime" if primary else "water"
	_plate(key, "folio_idle" if key.disabled else "folio_" + skin, 0, 0, w, 94, 26)
	var pts := 33 if label.length() < 5 else 28
	_text(key, label, 4, 0, w - 8, 83, pts, WHITE if not key.disabled else Color("#e8dfe6"), HORIZONTAL_ALIGNMENT_CENTER, 5)
	return key

func _dialog(title: String, body_height: float, source: Callable, switching := false) -> VBoxContainer:
	var shell := _modal_shell(source, switching)
	var sheet_height := minf(height - 116, body_height + 240)
	var panel := _area(shell, 32, (height - sheet_height) * 0.5, 656, sheet_height)
	refs.popup_panel = panel
	_plate(panel, "panel", 0, 24, 656, sheet_height - 24)
	_art(panel, "title", 4, 0, 648, 92)
	_text(panel, title, 64, 4, 528, 68, 40, WHITE)
	var close := _hit(panel, 576, -6, 90, 90, _close_popup, "닫기")
	refs.popup_close = close
	refs.popup_close_icon = _art(close, "exit", 8, 8, 74, 74)
	var scroll := _scroller(panel, 24, 103, 608, sheet_height - 240)
	refs.popup_scroll = scroll
	var body := VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	scroll.add_child(body)
	refs.popup_body = body
	refs.popup_footer = _area(panel, 24, sheet_height - 124, 608, 102)
	if not switching:
		_appear(panel)
		_appear(refs.popup_footer, false, 0.08)
	return body

# Posted after the model has refreshed the view. The mounted dialog owns its
# feedback, so dismissing it cannot leave a message across the wallet or next tab.
func show_notice(message: String) -> void:
	if not is_inside_tree():
		return
	if is_instance_valid(active_dialog) and active_dialog.is_inside_tree():
		active_dialog.show_notice(message)
		return
	# Claiming the first clear closes the sheet. Reuse the page's status
	# line so the receipt never covers the chapter title or a touch target.
	if not is_instance_valid(popup) and refs.has("status_message"):
		var status: Label = refs.status_message
		var previous := status.text
		status.text = message
		status.add_theme_color_override("font_color", MINT)
		var hold := status.create_tween()
		hold.tween_interval(1.7)
		hold.tween_callback(func() -> void:
			status.text = previous
			status.add_theme_color_override("font_color", WHITE))
		return
	if is_instance_valid(_notice):
		_notice.get_parent().remove_child(_notice)
		_notice.queue_free()
	var on_sheet := is_instance_valid(popup)
	var holder: Control = refs.popup_panel.get_parent() if on_sheet else page
	var top := float(HEAD + 8)
	if on_sheet:
		top = maxf(12, refs.popup_panel.position.y - 130)
	_notice = _area(holder, 40, top, 640, 110)
	_notice.name = "LobbyNotice"
	_art(_notice, "receipt", 0, 0, 640, 110)
	_text(_notice, message, 88, 16, 464, 67, 31)
	_notice.pivot_offset = Vector2(320, 55)
	var tween := _notice.create_tween()
	tween.tween_property(_notice, "scale", Vector2.ONE, 0.19).from(Vector2(0.82, 0.82)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_notice, "modulate:a", 1.0, 0.09).from(0.0)
	tween.tween_interval(1.32)
	tween.tween_property(_notice, "modulate:a", 0.0, 0.16)
	tween.parallel().tween_property(_notice, "position:y", top - 16, 0.16)
	tween.tween_callback(_notice.queue_free)

func _block(body: Control, h: float) -> Control:
	var row := _area(body, 0, 0, 608, h)
	row.custom_minimum_size.y = h
	return row

func _close_popup() -> void:
	if is_instance_valid(popup):
		remove_child(popup)
		popup.queue_free()
		popup = null
	for key in ["popup_panel", "popup_scroll", "popup_close", "popup_close_icon", "popup_body", "popup_footer", "dialog_source"]:
		refs.erase(key)
