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

func _dismiss(x: float, width: float) -> void:
	_key(refs.popup_footer, "닫기", "slate", x, 4, width, 94, _close_popup)

func _offer() -> void:
	var body := _dialog("기사단 첫 보급", 580, _offer)
	var stage := _block(body, 311)
	_art(stage, "halo", 65, 0, 478, 311)
	_art(stage, "orbit", 80, 155, 448, 111)
	_icon(stage, "offer_bundle", 163, 0, 282, 226)
	_text(stage, "한 번 한정", 10, 251, 588, 52, 32, GOLD)
	var loot := _block(body, 142)
	_plate(loot, "paper", 0, 0, 608, 142)
	for i in 2:
		var x := 27 + 280 * i
		_icon(loot, ["currency_coin", "currency_parts"][i], x, 22, 96, 96)
		_text(loot, ["금화", "성장 재료"][i], x + 108, 13, 157, 42, 27, BROWN, HORIZONTAL_ALIGNMENT_LEFT, 0)
		var amount := ProfileStore.OFFER_GOLD if i == 0 else ProfileStore.OFFER_PARTS
		_text(loot, _num(amount), x + 108, 57, 157, 63, 39, INK, HORIZONTAL_ALIGNMENT_LEFT, 0)
	if profile.offer_purchased:
		_art(stage, "tick", 340, 143, 96, 87)
	var price := _block(body, 88)
	var caption := "필요한 수정   %s" % _num(ProfileStore.OFFER_COST_GEMS)
	if profile.offer_purchased:
		caption = "이미 수령한 상품입니다"
	elif profile.gems < ProfileStore.OFFER_COST_GEMS:
		caption += "   ·   수정 부족"
	_text(price, caption, 4, 2, 600, 72, 33)
	_dismiss(2, 219)
	var allowed: bool = profile.can_purchase_offer()
	_key(refs.popup_footer, "수령 완료" if profile.offer_purchased else "보급품 받기", "sun" if allowed else "slate", 238, 4, 368, 94, _submit.bind(buy.emit) if allowed else Callable(), 34)

func _rewards() -> void:
	var clear: bool = profile.chapter_cleared
	var body := _dialog("여정 보상", chapter.size() * 185 + (108 if clear else 0), _rewards)
	for i in chapter.size():
		var row := _block(body, 173)
		var stage: Dictionary = chapter[i]
		_plate(row, "paper", 0, 0, 608, 173)
		_icon(row, ["reward_chest_blue", "reward_chest_purple", "reward_chest_gold"][mini(i, 2)], 18, 29, 112, 105)
		_text(row, "1-%d   %s" % [stage.room, stage.title], 136, 22, 286, 53, 29, INK, HORIZONTAL_ALIGNMENT_LEFT, 0)
		_loot_row(row, stage.reward, 132, 112, true)
		var allowed: bool = profile.can_claim_stage_reward(i + 1)
		var claimed_stage: bool = profile.has_claimed_stage_reward(i + 1)
		if claimed_stage:
			_art(row, "tick", 72, 89, 59, 51)
		var state := "수령 완료" if claimed_stage else "잠김"
		_key(row, "받기" if allowed else state, "leaf" if allowed else "slate", 431, 42, 156, 92, _submit.bind(claim_stage.emit.bind(i + 1)) if allowed else Callable(), 27)
		if allowed:
			_appear(row, true, 0.10 + 0.06 * i)
	if clear:
		var claimed: bool = profile.chapter_reward_claimed
		_key(_block(body, 96), "완주 보상 수령 완료" if claimed else "첫 완주 보상 받기", "slate" if claimed else "sun", 14, 1, 580, 94, Callable() if claimed else _submit.bind(claim_chapter.emit))
	_dismiss(133, 342)
