extends SceneTree

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	await process_frame
	var profile: Node = root.get_node("ProfileStore")
	var gold := int(profile.get("gold"))
	var gems := int(profile.get("gems"))
	var parts := int(profile.get("parts"))
	var stage_claimed := bool(profile.call("has_claimed_stage_reward", 1))
	var offer_purchased := bool(profile.get("offer_purchased"))
	var passed := gold == 14350 and gems == 290 and parts == 192 and stage_claimed and offer_purchased
	print("QA_PROFILE_READBACK pass=%s gold=%d gems=%d parts=%d stage1_claimed=%s offer_purchased=%s" % [passed, gold, gems, parts, stage_claimed, offer_purchased])
	quit(0 if passed else 2)
