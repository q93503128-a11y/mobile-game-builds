extends Control

signal start_requested
signal trial_requested(id: String, rank: int)
signal gear_trial_requested(loadout: Dictionary)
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

const CombatView := preload("res://scripts/ui/combat_view.gd")
const Run := preload("res://scripts/run_director.gd")
const WHITE := Color("#eef8f5")
var screen_root: Control
var modal_root: Control
var toast_label: Label
var armory: RefCounted
var field: CombatView
var combat_audio: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = _make_theme()
	screen_root = Control.new()
	screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen_root)
	modal_root = Control.new()
	modal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(modal_root)
	toast_label = Label.new()
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_override("font", CombatView.Art.typeface())
	toast_label.add_theme_font_size_override("font_size", 26)
	toast_label.add_theme_constant_override("outline_size", 6)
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

const LobbyView := preload("res://scripts/ui/lobby_kit.gd")
const LobbyDialog := preload("res://scripts/ui/lobby_dialog.gd")

func _lobby() -> LobbyView:
	return screen_root.get_child(0) as LobbyView if screen_root.get_child_count() else null

func _refresh_transaction(section: String) -> bool:
	var lobby := _lobby()
	if not lobby or lobby.section_id != section or not is_instance_valid(lobby.active_dialog):
		return false
	var dialog := lobby.active_dialog as LobbyDialog
	if not is_instance_valid(dialog) or not dialog.submitting:
		return false
	# The same account is still on the same page. Preserve filters and relative
	# scroll while updating the displayed balances from the existing model.
	lobby._rebuild()
	return true

func _mount_lobby(view: LobbyView) -> void:
	var previous := _lobby()
	if previous:
		view.artwork = previous.artwork
	_clear(screen_root)
	_clear(modal_root)
	field = null
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_root.add_child(view)
	view.start_requested.connect(start_requested.emit)
	view.trial_requested.connect(trial_requested.emit)
	view.gear_trial_requested.connect(gear_trial_requested.emit)
	view.reward_requested.connect(reward_requested.emit)
	view.offer_requested.connect(offer_requested.emit)
	view.nav_requested.connect(nav_requested.emit)

func show_home(profile: Node, chapter: Array) -> void:
	if _refresh_transaction("home"):
		return
	var home := preload("res://scripts/ui/home_screen.gd").new()
	home.rack = armory
	_mount_lobby(home)
	home.setup(profile, chapter)

func show_battle(data: Dictionary) -> void:
	_clear(screen_root)
	_clear(modal_root)
	field = CombatView.new()
	field.snapshot = data
	screen_root.add_child(field)
	field.mount(self, "field")

func update_battle(data: Dictionary) -> void:
	if not is_instance_valid(field):
		return
	if data.state in [Run.RunState.FIGHTING, Run.RunState.TRANSITION] and modal_root.get_child_count():
		_clear(modal_root)
	field.refresh(data)

func _combat_dialog(mode: String, choices: Array = []) -> void:
	_clear(modal_root)
	var dialog := CombatView.new()
	if is_instance_valid(field):
		dialog.snapshot = field.snapshot
	dialog.options = choices.duplicate(true)
	modal_root.add_child(dialog)
	dialog.mount(self, mode)

func show_skill_choices(choices: Array) -> void:
	_combat_dialog("pick", choices)

func show_pause() -> void:
	_combat_dialog("pause")

func show_abandon_confirm() -> void:
	_combat_dialog("abandon")

func _lobby_dialog(profile: Node, stages: Array, offer: bool) -> void:
	var lobby := _lobby()
	if lobby and is_instance_valid(lobby.active_dialog) and lobby.active_dialog.submitting:
		lobby.active_dialog._rebuild()
		return
	_clear(modal_root)
	var dialog := LobbyDialog.new()
	dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_root.add_child(dialog)
	dialog.buy.connect(purchase_requested.emit)
	dialog.claim_stage.connect(claim_stage_requested.emit)
	dialog.claim_chapter.connect(claim_chapter_requested.emit)
	if lobby:
		dialog.artwork = lobby.artwork
		lobby.active_dialog = dialog
		# The chapter reward returns directly to the underlying lobby.
		dialog.claim_chapter.connect(dialog._close_popup)
	dialog.present(profile, stages, offer)

func show_rewards(profile: Node, chapter: Array) -> void:
	_lobby_dialog(profile, chapter, false)

func show_offer(profile: Node) -> void:
	_lobby_dialog(profile, [], true)

const ShopView := preload("res://scripts/ui/lobby_shop.gd")
const GearView := preload("res://scripts/ui/lobby_gear.gd")

func _shop_to_gear(index: int, item_id: String) -> void:
	# Navigate through the normal route first so Back and the active tab agree.
	nav_requested.emit("gear")
	var gear := _lobby() as GearView
	if gear:
		gear.browse_box(index, item_id)

func show_section(section: String, profile: Node, chapter: Array, review_fixture: Dictionary = {}) -> void:
	if section == "home":
		show_home(profile, chapter)
		return
	if _refresh_transaction(section):
		return
	var menus := {
		"shop": ShopView,
		"gear": GearView,
		"adventure": preload("res://scripts/ui/lobby_adventure.gd"),
		"growth": preload("res://scripts/ui/lobby_growth.gd")
	}
	const MenuView := preload("res://scripts/ui/menu_screen.gd")
	var menu: MenuView = menus[section].new()
	if review_fixture.is_empty():
		menu.rack = armory
		if menu is ShopView:
			menu.box_requested.connect(_shop_to_gear)
	_mount_lobby(menu)
	menu.setup(section, profile, chapter, review_fixture)

func show_result(result: Dictionary, profile: Node, chapter: Array) -> void:
	_clear(screen_root)
	_clear(modal_root)
	field = null
	var summary := CombatView.new()
	summary.snapshot = result
	summary.account = profile
	summary.room_count = result.get("stage_count",chapter.size())
	screen_root.add_child(summary)
	summary.mount(self, "result")

func toast(message: String) -> void:
	var lobby := _lobby()
	if lobby:
		lobby.show_notice.call_deferred(message)
		return
	toast_label.text = message
	toast_label.visible = true
	var timer := get_tree().create_timer(1.7, true)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(toast_label):
			toast_label.visible = false
	)

func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
