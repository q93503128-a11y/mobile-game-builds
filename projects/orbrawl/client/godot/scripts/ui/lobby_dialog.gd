extends "res://scripts/ui/lobby_kit.gd"
## Read-only presentation. All transactions go through the existing GameUI signals.

signal buy
signal claim_stage(stage: int)
signal claim_chapter

# The game root synchronously redraws the current page during a claim.
var submitting := false

func _submit(request: Callable) -> void:
	submitting = true
	request.call()
	submitting = false

func present(player: Node, stages: Array, offer: bool) -> void:
	_begin("dialog", player, stages)
	if offer:
		_offer()
	else:
		_rewards()

func _close_popup() -> void:
	if is_instance_valid(popup):
		super()
		get_parent().remove_child(self)
		queue_free()

func _offer() -> void:
	var bought: bool = profile.offer_purchased
	var allowed: bool = profile.can_purchase_offer()
	var body := _folio("기사단 첫 보급", "수령 완료" if bought else "1회 한정", _offer, 514, true, true)
	var stage := _block(body, 225)
	var backdrop := _art(stage, UI + "backgrounds/night_market.png", 0, 3, 596, 218)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art(stage, "halo", 107, 3, 382, 215)
	_art(stage, "orbit", 148, 141, 300, 75)
	_icon(stage, "offer_bundle", 195, 8, 206, 184)
	if bought:
		_art(stage, "tick", 328, 117, 85, 73)
	_band(_block(body, 42), "보급품 구성", "수령 완료" if bought else "교환 시 즉시 지급")
	var loot := _block(body, 125)
	for i in 2:
		var x := 302 * i
		_tint(loot, x, 5, 294, 115, TINT)
		_icon(loot, ["currency_coin", "currency_parts"][i], x+12, 15, 90, 90)
		_print_on(loot, ["금화", "성장 재료"][i], x+113, 8, 171, 46, 27, BROWN)
		var amount := ProfileStore.OFFER_GOLD if i == 0 else ProfileStore.OFFER_PARTS
		_print_on(loot, _num(amount), x+113, 56, 171, 58, 38)
	var price := _block(body, 122)
	_print_on(price, "사용한 수정" if bought else "필요한 수정", 17, 7, 263, 50, 30)
	_icon(price, "currency_gem", 445, 6, 57, 50)
	_print_on(price, _num(ProfileStore.OFFER_COST_GEMS), 506, 4, 75, 54, 36, AMETHYST if bought or allowed else Color("#b22631"), HORIZONTAL_ALIGNMENT_RIGHT)
	var balance := "보유 수정   " + _num(profile.gems)
	if not bought and not allowed:
		balance += "   ·   %s개 부족" % _num(ProfileStore.OFFER_COST_GEMS - profile.gems)
	_print_on(price, balance, 3, 62, 590, 49, 28, BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	_sheet_button("닫기", 0, 2, _close_popup)
	var caption := "보급품 받기" if allowed else ("수령 완료" if bought else "수정 부족")
	_sheet_button(caption, 1, 2, _submit.bind(buy.emit) if allowed else Callable(), true)
	_appear(refs.popup_footer, false, 0.08)

func _rewards() -> void:
	var count := chapter.size()
	var done := clampi(profile.highest_stage_reached, 0, count)
	var h := mini(688, 197 + 143 * count)
	var body := _folio("여정 보상", "관문 %d / %d" % [done, count], _rewards, h, false, true)
	_band(_block(body, 42), "첫 돌파 보상", "관문별 1회")
	for i in count:
		var stage: Dictionary = chapter[i]
		var claim := _submit.bind(claim_stage.emit.bind(i + 1)) if profile.can_claim_stage_reward(i + 1) else Callable()
		_reward_row(body, "1-%d   %s" % [stage.room, stage.title], stage.reward, i, profile.has_claimed_stage_reward(i+1), claim)
	var bonus := {"gold": ProfileStore.CHAPTER_REWARD_GOLD, "gems": ProfileStore.CHAPTER_REWARD_GEMS}
	var can_finish: bool = profile.chapter_cleared and profile.chapter_reward_pending and not profile.chapter_reward_claimed
	_reward_row(body, "첫 완주 보상", bonus, count, profile.chapter_reward_claimed, _submit.bind(claim_chapter.emit) if can_finish else Callable(), true)
	_sheet_button("확인", 0, 1, _close_popup)

func _reward_row(body: Control, title: String, reward: Dictionary, index: int, claimed: bool, claim: Callable, clear := false) -> void:
	var row := _block(body, 143)
	_tint(row, 0, 6, 596, 137, Color("#ffd17e") if clear else (TINT if index % 2 == 0 else PALE))
	var icon: String = "gift_parcel" if clear else ["reward_chest_blue", "reward_chest_purple", "reward_chest_gold"][mini(index, 2)]
	_icon(row, icon, 6, 20, 109, 101)
	_print_on(row, title, 128, 17, 294, 53, 31, COPPER if clear else PAPER_INK)
	_loot_row(row, reward, 126, 102, true)
	if claimed:
		_art(row, "tick", 57, 75, 59, 50)
	var label := "수령 완료" if claimed else ("받기" if claim.is_valid() else "잠김")
	var key := _key(row, label, "leaf" if claim.is_valid() else "slate", 431, 29, 152, 94, claim, 27)
	if clear and claim.is_valid():
		key.accessibility_name = "첫 완주 보상 받기"
	if claim.is_valid():
		_appear(row, true, 0.09 + 0.04 * index)
