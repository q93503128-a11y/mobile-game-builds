extends "res://scripts/ui/lobby_kit.gd"
## Shared frame for the four scrollable lobby sections. Samples are injected by tests.

var catalog: Dictionary
var scroll: ScrollContainer
var canvas: Control

func setup(section: String, player: Node, stages: Array, fixture: Dictionary = {}) -> void:
	catalog = fixture.get(section, {})
	_begin(section, player, stages)

func _build_content() -> void:
	scroll = _scroller(content, 0, 0, 720, content.size.y - _rail_height())
	refs.scroll = scroll
	canvas = _area(scroll, 0, 0, 720, scroll.size.y)
	canvas.custom_minimum_size = canvas.size
	_populate()
	# Overlay a narrow grip in the gutter without reducing the card width.
	var bar := scroll.get_v_scroll_bar()
	var grip := _art(content, "scroll_grip", 705, 0, 14, 100)
	refs.scroll_grip = grip
	grip.visible = false
	bar.changed.connect(_position_grip.bind(bar, grip))
	bar.value_changed.connect(func(_value: float) -> void: _position_grip(bar, grip))

func _position_grip(bar: VScrollBar, grip: Control) -> void:
	grip.visible = bar.page > 0 and bar.max_value > bar.page + 1
	if grip.visible:
		var travel := bar.page - grip.size.y - 16
		grip.position.y = 8 + travel * bar.value / (bar.max_value - bar.page)

func _rail_height() -> float:
	return 0

func _populate() -> void:
	pass

func _fit(bottom: float) -> void:
	canvas.custom_minimum_size.y = maxf(bottom, scroll.size.y)

func _paper_line(parent: Control, name_text: String, value: String, top: float) -> void:
	_text(parent, name_text, 27, top, 164, 56, 29, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
	_text(parent, value, 193, top, 385, 56, 30, INK, HORIZONTAL_ALIGNMENT_RIGHT, 0)

func _close_action() -> void:
	_key(refs.popup_footer, "확인", "sun", 130, 4, 348, 94, _close_popup, 35)

func _showcase(parent: Control, icon: String, label: String, subtitle: String) -> void:
	_art(parent, "halo", 99, 0, 410, 295)
	_art(parent, "orbit", 114, 162, 380, 97)
	_icon(parent, icon, 193, 13, 222, 201)
	_text(parent, label, 4, 248, 600, 59, 37, GOLD)
	_text(parent, subtitle, 4, 308, 600, 56, 29)

func _power(parent: Control, x: float, y: float) -> void:
	_art(parent, "notice", x, y, 364, 91)
	_icon(parent, "weapon_swords", x + 39, y + 14, 62, 62)
	_text(parent, "전투력", x + 101, y + 20, 87, 50, 28, WHITE)
	_text(parent, _short(profile.combat_power()), x + 189, y + 10, 137, 68, 40, GOLD)
