extends SceneTree

var main_node: Node
var profile: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if FileAccess.file_exists("user://orbrawl_profile.cfg"):
		push_error("Use an empty isolated APPDATA directory")
		quit(2)
		return
	root.size = Vector2i(320, 700)
	main_node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_node)
	await process_frame
	await process_frame
	var ui: Control = main_node.get("ui") as Control
	profile = root.get_node("ProfileStore")
	var chapter: Array[Dictionary] = load("res://scripts/chapter_data.gd").encounters()
	profile.call("finish_run", 1, false, true)
	ui.call("show_rewards", profile, chapter)
	await create_timer(0.42).timeout
	await RenderingServer.frame_post_draw
	var rewards_capture := _save_capture("rewards-320x700.png")
	var gold_before := int(profile.get("gold"))
	var claim_button := _find_button(ui, "받기")
	var claim_found: bool = claim_button != null
	var claim_enabled: bool = claim_found and not claim_button.disabled
	if claim_button:
		claim_button.pressed.emit()
	await process_frame
	await process_frame
	var reward_after := int(profile.get("gold"))
	var reward_has_claim := bool(profile.call("has_claimed_stage_reward", 1))
	var reward_claimed: bool = claim_found and claim_enabled and reward_after == gold_before + 100 and reward_has_claim
	print("QA_REWARD found=%s enabled=%s before=%d after=%d claimed=%s" % [claim_found, claim_enabled, gold_before, reward_after, reward_has_claim])
	var duplicate_blocked: bool = not bool(profile.call("claim_stage_reward", 1, chapter[0].get("reward", {})))
	var reward_persisted: bool = _find_button(ui.modal_root, "수령 완료") != null
	main_node.call("_navigate", "shop")
	var shop: Control = ui.screen_root.get_child(0)
	shop.refs.shop_categories.recommended.pressed.emit()
	await create_timer(0.32).timeout
	shop.refs.live_offer_button.pressed.emit()
	await create_timer(0.42).timeout
	await RenderingServer.frame_post_draw
	var offer_capture := _save_capture("offer-320x700.png")
	var offer_gold_before := int(profile.get("gold"))
	var offer_gems_before := int(profile.get("gems"))
	var purchase_button := _find_button(ui, "보급품 받기")
	var purchase_found: bool = purchase_button != null
	var purchase_enabled: bool = purchase_found and not purchase_button.disabled
	if purchase_button:
		purchase_button.pressed.emit()
	await process_frame
	await process_frame
	var offer_gold_after := int(profile.get("gold"))
	var offer_gems_after := int(profile.get("gems"))
	var offer_flag := bool(profile.get("offer_purchased"))
	var offer_purchased: bool = purchase_found and purchase_enabled and offer_flag and offer_gold_after == offer_gold_before + 450 and offer_gems_after == offer_gems_before - 900
	print("QA_OFFER found=%s enabled=%s before=%d/%d after=%d/%d flag=%s" % [purchase_found, purchase_enabled, offer_gold_before, offer_gems_before, offer_gold_after, offer_gems_after, offer_flag])
	await create_timer(0.32).timeout
	await RenderingServer.frame_post_draw
	var receipt := _save_capture("offer-claimed-320x700.png")
	var selection_kept: bool = ui.screen_root.get_child(0) == shop and shop.shop_category == "recommended"
	var receipt_visible := ui.modal_root.find_child("LobbyNotice", true, false) != null
	var dismiss := _find_button(ui.modal_root, "닫기")
	if dismiss:
		dismiss.pressed.emit()
	await process_frame
	var returned: bool = ui.modal_root.get_child_count() == 0 and selection_kept and shop.shop_category == "recommended"
	print("QA_RECEIPT reward_state=%s notice=%s return_to_recommended=%s" % [reward_persisted, receipt_visible, returned])
	var toast: Label = ui.get("toast_label") as Label
	if toast:
		toast.visible = false
	var deck := preload("res://scripts/combat/arts_deck.gd")
	var choices: Array = deck.deal(deck.pools("sword",[],["dawn"],false),false,[])
	ui.call("show_battle",{"stage_index":1,"stage_title":"첫 대결","boss":false,"stage_count":24,
		"level":2,"xp":0,"xp_next":19,"icons":[],"gear":["dawn"],"journal":[],"skills":[],
		"player_hp":profile.max_hp,"player_max_hp":profile.max_hp,"rivals":[],"shield":0,
		"elapsed_seconds":5,"charge":0,"charge_max":3,"pulse":0,"state":2,"hint":"",
		"weapon":"sword","weapon_name":"새벽의 검","weapon_art":"weapons/dawn"})
	ui.call("show_skill_choices", choices)
	for frame in 25: await process_frame
	var skill_capture := _save_capture("skill-choice-320x700.png")
	var demo_victory := {"victory": true, "stage_index": 24, "best_stage": 24, "stage_count": 24, "checkpoints": 3, "elapsed_seconds": 181, "gold": 510, "gems": 15, "parts": 8, "reward_text": "구간 보상 금화 510 · 완주 보상 금화 400 · 수정 20", "skills": ["날 벼리기", "빠른 손"], "icons":["atk_increase","fairys_breath"], "best_chain":12, "gear":["dawn"]}
	ui.call("show_result", demo_victory, profile, chapter)
	await process_frame
	await process_frame
	var victory_capture := _save_capture("victory-result-320x700.png")
	var passed: bool = receipt == OK and receipt_visible and returned and reward_persisted and rewards_capture == OK and offer_capture == OK and skill_capture == OK and victory_capture == OK and reward_claimed and duplicate_blocked and offer_purchased and choices.size() == 3
	print("QA_UI pass=%s reward_claim=%s duplicate_blocked=%s offer_purchase=%s skill_options=%d captures=%d/%d/%d/%d" % [passed, reward_claimed, duplicate_blocked, offer_purchased, choices.size(), rewards_capture, offer_capture, skill_capture, victory_capture])
	quit(0 if passed else 2)

func _find_button(node: Node, label: String) -> Button:
	if node is Button and ((node as Button).text == label or (node as Button).accessibility_name == label):
		return node as Button
	for child in node.get_children():
		var found := _find_button(child, label)
		if found:
			return found
	return null

func _save_capture(file_name: String) -> int:
	if DisplayServer.get_name() == "headless":
		return ERR_UNAVAILABLE
	var texture: ViewportTexture = root.get_texture()
	if texture == null:
		return ERR_UNAVAILABLE
	return texture.get_image().save_png(_qa_path(file_name))

func _qa_path(file_name: String) -> String:
	var temp_root := OS.get_environment("TEMP")
	if temp_root.is_empty():
		temp_root = OS.get_environment("TMPDIR")
	if temp_root.is_empty():
		temp_root = OS.get_user_data_dir()
	var folder := temp_root.path_join("orbrawl_qa")
	DirAccess.make_dir_recursive_absolute(folder)
	return folder.path_join(file_name)
