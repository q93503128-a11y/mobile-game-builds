extends Node

# All balances and sample-product figures here are QA fixtures, not sourced
# ORBRAWL economy values. See docs/GODOT_VERTICAL_SLICE_V0.md.
const Chapter := preload("res://scripts/chapter_data.gd")
const SAVE_PATH := "user://orbrawl_profile.cfg"
const OFFER_COST_GEMS := 900
const OFFER_GOLD := 450
const OFFER_PARTS := 12
const CHAPTER_REWARD_GOLD := 400
const CHAPTER_REWARD_GEMS := 20

var roster := preload("res://scripts/roster.gd").new()
var armory := preload("res://scripts/progression.gd").new()
var gold: int = 13800
var gems: int = 1190
var parts: int = 180
var base_attack := 68
var base_defense := 27
var base_hp := 545.0
var attack: int:
	get: return base_attack + armory.bonus().x
var defense: int:
	get: return base_defense + armory.bonus().y
var max_hp: float:
	get: return base_hp + armory.bonus().z
var highest_stage_reached: int = 0
var reward_eligible_through: int = 0
var claimed_stage_rewards: Array[int] = []
var chapter_cleared: bool = false
var chapter_reward_pending: bool = false
var chapter_reward_claimed: bool = false
var offer_purchased: bool = false

func _ready() -> void:
	_load_profile()

func combat_power() -> int:
	return attack * 10 + defense * 10 + roundi(max_hp)

func has_claimed_stage_reward(stage_index: int) -> bool:
	return claimed_stage_rewards.has(stage_index)

func can_claim_stage_reward(stage_index: int) -> bool:
	return stage_index <= reward_eligible_through and not has_claimed_stage_reward(stage_index)

func mark_stage_cleared(stage_index: int) -> void:
	highest_stage_reached = maxi(highest_stage_reached, stage_index)
	_save_profile()

func finish_run(stage_index: int, victory: bool, retain_stage_rewards_on_defeat: bool) -> Dictionary:
	var reward := {"boxes":0, "repeat":0}
	var previous := armory.boxes.duplicate()
	var wallet := Vector2i(gold, parts)
	highest_stage_reached = maxi(highest_stage_reached, stage_index)
	if victory:
		chapter_cleared = true
		reward_eligible_through = maxi(reward_eligible_through, stage_index)
		if not chapter_reward_claimed:
			chapter_reward_pending = true
	elif retain_stage_rewards_on_defeat:
		reward_eligible_through = maxi(reward_eligible_through, stage_index)
	if stage_index > 0 and (victory or retain_stage_rewards_on_defeat):
		reward.boxes = mini(stage_index, Chapter.MILESTONES.size())
		armory.grant_checkpoints(reward.boxes)
		# Unclaimed checkpoints still use the original manual first-claim path.
		# Once claimed, a fresh clear supplies only the two upgrade resources.
		for i in reward.boxes:
			if has_claimed_stage_reward(i+1):
				var row: Dictionary = Chapter.MILESTONES[i].reward
				gold += row.gold
				parts += row.parts
				reward.repeat += 1
	if _save_profile() != OK:
		gold = wallet.x
		parts = wallet.y
		armory.boxes = previous
		return {"boxes":0, "repeat":0, "failed":true}
	return reward

func claim_stage_reward(stage_index: int, reward: Dictionary) -> bool:
	if not can_claim_stage_reward(stage_index):
		return false
	gold += int(reward.get("gold", 0))
	gems += int(reward.get("gems", 0))
	parts += int(reward.get("parts", 0))
	claimed_stage_rewards.append(stage_index)
	_save_profile()
	return true

func claim_chapter_reward() -> bool:
	if not chapter_reward_pending or chapter_reward_claimed:
		return false
	gold += CHAPTER_REWARD_GOLD
	gems += CHAPTER_REWARD_GEMS
	chapter_reward_pending = false
	chapter_reward_claimed = true
	_save_profile()
	return true

func can_purchase_offer() -> bool:
	return not offer_purchased and gems >= OFFER_COST_GEMS

func purchase_offer() -> bool:
	if not can_purchase_offer():
		return false
	gems -= OFFER_COST_GEMS
	gold += OFFER_GOLD
	parts += OFFER_PARTS
	offer_purchased = true
	_save_profile()
	return true

func change_character(action: String, id: String, expected: int) -> bool:
	var previous := ConfigFile.new()
	roster.write(previous)
	if not roster.change(action,id,expected,gems): return false
	var before := gems
	if action == "gems": gems -= roster.RICO_GEMS
	if _save_profile() == OK: return true
	roster.read(previous)
	gems = before
	return false

func change_gear(action: String, key: String, uid: int, expected: int) -> bool:
	if expected != armory.revision: return false
	var previous := ConfigFile.new()
	armory.write(previous)
	var cost := armory.apply(action,key,uid,Vector2i(gold,parts))
	if cost.x < 0: return false
	gold -= cost.x
	parts -= cost.y
	if _save_profile() == OK: return true
	armory.read(previous)
	gold += cost.x
	parts += cost.y
	return false

func _save_profile() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("wallet", "gold", gold)
	cfg.set_value("wallet", "gems", gems)
	cfg.set_value("wallet", "parts", parts)
	cfg.set_value("player", "attack", base_attack)
	cfg.set_value("player", "defense", base_defense)
	cfg.set_value("player", "max_hp", base_hp)
	cfg.set_value("progress", "highest_stage_reached", highest_stage_reached)
	cfg.set_value("progress", "reward_eligible_through", reward_eligible_through)
	cfg.set_value("progress", "claimed_stage_rewards", claimed_stage_rewards)
	cfg.set_value("progress", "chapter_cleared", chapter_cleared)
	cfg.set_value("progress", "chapter_reward_pending", chapter_reward_pending)
	cfg.set_value("progress", "chapter_reward_claimed", chapter_reward_claimed)
	cfg.set_value("shop", "offer_purchased", offer_purchased)
	roster.write(cfg)
	armory.write(cfg)
	return cfg.save(SAVE_PATH)

func _load_profile() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	roster.read(cfg)
	armory.read(cfg)
	gold = int(cfg.get_value("wallet", "gold", gold))
	gems = int(cfg.get_value("wallet", "gems", gems))
	parts = int(cfg.get_value("wallet", "parts", parts))
	base_attack = int(cfg.get_value("player", "attack", base_attack))
	base_defense = int(cfg.get_value("player", "defense", base_defense))
	base_hp = float(cfg.get_value("player", "max_hp", base_hp))
	highest_stage_reached = int(cfg.get_value("progress", "highest_stage_reached", highest_stage_reached))
	reward_eligible_through = int(cfg.get_value("progress", "reward_eligible_through", reward_eligible_through))
	var stored_claims: Variant = cfg.get_value("progress", "claimed_stage_rewards", [])
	claimed_stage_rewards.clear()
	for stage: Variant in stored_claims:
		claimed_stage_rewards.append(int(stage))
	chapter_cleared = bool(cfg.get_value("progress", "chapter_cleared", chapter_cleared))
	chapter_reward_pending = bool(cfg.get_value("progress", "chapter_reward_pending", chapter_reward_pending))
	chapter_reward_claimed = bool(cfg.get_value("progress", "chapter_reward_claimed", chapter_reward_claimed))
	offer_purchased = bool(cfg.get_value("shop", "offer_purchased", offer_purchased))
