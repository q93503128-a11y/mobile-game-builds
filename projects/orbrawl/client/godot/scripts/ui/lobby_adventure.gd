extends "res://scripts/ui/menu_screen.gd"

# Milestone artwork only. Encounter stats and rewards come from the game.
const SCENES := {
	3: ["materials", "grove", "ranger"],
	12: ["story", "twins", "sentinel"],
	24: ["boss", "crown", "warden"]
}

func _populate() -> void:
	var banners: Array = catalog.get("dungeons", [])
	refs.dungeon_buttons = []
	if banners.is_empty():
		_story()
		return
	var compact := scroll.size.y < 1120
	var gap := 9 if compact else 18
	var top := 291.0 if compact else 300.0
	var h := clampf((scroll.size.y - top - 6) / 4.0 - gap, 140, 232)
	_chapter_banner(264)
	for card in banners:
		var b := _hit(canvas, 19, top, 682, h, _detail.bind(card), card.name)
		refs.dungeon_buttons.append(b)
		_horizon(b, card.id, UI + "dungeons/" + str(card.art))
		_text(b, card.name, 23, 4 if compact else 13, 345, 44 if compact else 68, 34 if compact else 45, GOLD, HORIZONTAL_ALIGNMENT_LEFT, 8)
		_text(b, card.type, 27, 48 if compact else 81, 320, 38 if compact else 45, 27 if compact else 29, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		_plate(b, "pill", 22, h - 54 if compact else h - 69, 334, 48 if compact else 52, 24)
		_icon(b, card.icon, 24, h - 55 if compact else h - 70, 54, 47 if compact else 53)
		_text(b, card.reward, 81, h - 54 if compact else h - 69, 275, 47 if compact else 50, 27, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		_art(b, "lock", 610, 17, 50, 59)
		top += h + gap
	_fit(top + 6)

func _horizon(b: Control, key: String, art: String) -> void:
	_art(b, "horizon_" + key, 8, 8, b.size.x - 16, b.size.y - 16)
	var landscape := _art(b, art, 335, 8, b.size.x - 343, b.size.y - 16)
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var feather := ShaderMaterial.new()
	feather.shader = preload("res://assets/ui/atlas_rpg/horizon.gdshader")
	landscape.material = feather
	_art(b, "edge", 0, 0, b.size.x, b.size.y)

func _chapter_banner(h: float) -> void:
	var panel := _area(canvas, 19, 18, 682, h)
	refs.chapter_panel = panel
	_horizon(panel, "story", "res://assets/home/verdant_portal_background.png")
	_float_orb(panel, 522, h * 0.69, minf(248, h * 0.87), false)
	var done := clampi(profile.highest_stage_reached, 0, chapter.size())
	_text(panel, "제1장  초록의 회랑", 24, 13, 366, 58, 38, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	refs.status_message = _text(panel, "관문 돌파   %d / %d" % [done, chapter.size()], 26, 73, 350, 46, 29, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	_track(panel, 25, (h - 264) * 0.5 + 123, 298, float(done) / maxi(1, chapter.size()))
	refs.chapter_reward = _key(panel, "보상", "sky", 20, h-107, 135, 92, reward_requested.emit, 30)
	refs.chapter_start = _key(panel, "전투 시작", "sun", 163, h-107, 193, 92, start_requested.emit, 31)
	if profile.chapter_reward_pending or _pending_claim():
		_glint(panel, 123, h-113, 0.18)

func _pending_claim() -> bool:
	for i in chapter.size():
		if profile.can_claim_stage_reward(i+1):
			return true
	return false

func _story() -> void:
	var gap := clampf(floorf(scroll.size.y * 0.016), 12, 24)
	var head := clampf(floorf(scroll.size.y * 0.259), 264, 340)
	_chapter_banner(head)
	var top := 18 + head + gap
	_art(canvas, "shelf", 0, top, 720, 73)
	_text(canvas, "여정 보상", 120, top, 480, 68, 36, GOLD)
	top += 73 + gap
	var available := scroll.size.y - top - 2
	var h := clampf(floorf(available / maxi(1, chapter.size()) - gap), 157, 305)
	refs.milestones = []
	for i in chapter.size():
		_milestone(i, top, h)
		top += h + gap
	_fit(top-gap+10)

func _milestone(i: int, top: float, h: float) -> void:
	var stage: Dictionary = chapter[i]
	var ready: bool = profile.can_claim_stage_reward(i + 1)
	var claimed: bool = profile.has_claimed_stage_reward(i + 1)
	var current: bool = i + 1 == _next_stage() and not profile.chapter_cleared
	var label := "다음 목표" if current else ("보스" if stage.kind == "boss" else "일반")
	if claimed or ready:
		label = "수령 완료" if claimed else "수령 가능"
	var title := "1-%d   %s" % [stage.room, stage.title]
	var row := _hit(canvas, 19, top, 682, h, reward_requested.emit, title + " 보상 " + label)
	refs.milestones.append(row)
	var scene: Array = SCENES.get(stage.room, SCENES[3])
	_horizon(row, scene[0], KIT + "road_" + scene[1] + ".svg")
	_guards(row, scene[2], h)
	var compact := h < 200
	var pad := 4.0 if compact else floorf((h-175) * 0.30)
	_text(row, title, 25, pad, 382, 50 if compact else 65, 35 if compact else 43, GOLD, HORIZONTAL_ALIGNMENT_LEFT, 8)
	var y := pad + (51 if compact else 68)
	_plate(row, "pill", 22, y, 237, 43 if compact else 55, 20)
	var badge := "tick" if claimed else ("spark" if ready or current else "lock")
	_icon(row, KIT + badge + ".svg", 31, y+2, 50, 37 if compact else 47)
	_text(row, label, 89, y, 163, 41 if compact else 52, 27 if compact else 30, MINT if ready or claimed else WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	var line := h-6.0 if compact else h-pad
	_loot_row(row, stage.reward, 26, line-26)
	var chest := _icon(row, ["reward_chest_blue", "reward_chest_purple", "reward_chest_gold"][mini(2, i)], 553, h-115, 117, 106)
	if ready:
		_glint(row, 620, h-110, 0.28)
	elif claimed:
		chest.modulate = Color(0.80,0.78,0.90)
		_art(row, "tick", 605, h-69, 63, 55)
	_art(row, "arrow", 629, 17, 30, 39).flip_h = true

func _guards(row: Control, face_id: String, h: float) -> void:
	var pair := face_id == "sentinel"
	var side := minf(128 if pair else 180, h * (0.54 if pair else 0.70))
	var ground := h * 0.83
	for i in (2 if pair else 1):
		var x := (544 if i == 0 else 453) if pair else 501
		var foot := ground - (h * 0.18 if pair and i == 0 else 0.0)
		_art(row, "ground", x-side*0.57, foot-side*0.13, side*1.14, side*0.28)
		_icon(row, "res://assets/combat/portraits/" + face_id + ".png", x-side*0.5, foot-side, side, side)

func _detail(card: Dictionary) -> void:
	var body := _dialog(card.name, 621, _detail.bind(card))
	var banner := _block(body, 260)
	var art := _art(banner, UI + "dungeons/" + str(card.art), 7, 7, 594, 246)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(banner, "edge", 0, 0, 608, 260)
	_text(_block(body, 56), card.copy, 2, 0, 604, 54, 28)
	var row := _block(body, 118)
	_plate(row, "paper", 0, 0, 608, 118)
	_icon(row, card.icon, 44, 15, 94, 84)
	_text(row, card.reward, 151, 18, 417, 75, 34, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
	var choices := _block(body, 147)
	_text(choices, "난이도 미리보기", 2, 0, 604, 49, 28, SOFT)
	for i in 3:
		_key(choices, ["일반", "정예", "극한"][i], "slate", i * 204, 59, 198, 86)
	_key(refs.popup_footer, "입장 불가", "slate", 2, 4, 283, 94)
	_key(refs.popup_footer, "확인", "sun", 303, 4, 303, 94, _close_popup)
