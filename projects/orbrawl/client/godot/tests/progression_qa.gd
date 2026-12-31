extends "res://tests/cast_flow_qa.gd"
## Only use a fresh user directory. Add -- png with the graphical renderer
## to save native-size frames to TEMP. Button input goes through the viewport.

class FullDiskProfile extends Save:
	func _save_profile() -> Error:
		return ERR_FILE_CANT_WRITE

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	call_deferred("_verify")

func capture(key: String) -> void:
	if "png" not in OS.get_cmdline_user_args(): return
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	check(image.get_size() == root.size,"native pixels")
	check(image.save_png(OS.get_environment("TEMP")+"/"+key+".png")==OK,key)

func press(title: String) -> void:
	var b := button(title)
	if b == null or b.disabled:
		print("Missing action ",title)
		capture("error")
		quit(2)
		await process_frame
		return
	await tap(b)

func verify_receipt(view: Control, title: String, amount: String) -> void:
	var labels := []
	for line: Label in view.refs.popup_panel.find_children("*","Label",true,false):
		if line.is_visible_in_tree(): labels.append(line.text)
	check(title in labels and amount in labels, "receipt " + title + " " + amount)

func check_sheet(view: Control, key: String) -> void:
	var refs: Dictionary = view.refs
	var scroll: ScrollContainer = refs.popup_scroll
	var footer: Control = refs.popup_footer
	var close: Control = refs.popup_close
	check(scroll.get_v_scroll_bar().max_value <= scroll.size.y + 1, key + " all effects fit")
	check(scroll.get_global_rect().end.y <= footer.get_global_rect().position.y, key + " fixed actions")
	check(footer.get_global_rect().end.y < close.get_global_rect().position.y, key + " separate dismiss")
	check(view.get_global_rect().encloses(refs.popup_panel.get_global_rect()), key + " safe bounds")
	var overflow := []
	var scale_x := float(root.size.x) / root.get_visible_rect().size.x
	for label: Label in refs.popup_panel.find_children("*", "Label", true, false):
		var allocated: Vector2 = label.get_meta("allocated")
		var required := label.get_combined_minimum_size()
		if label.get_theme_font_size("font_size") * scale_x * label.get_global_transform().get_scale().x < 11.99:
			overflow.append("small " + label.text)
		for peer in label.get_parent().get_children():
			if peer is Label and peer.get_index() < label.get_index() and label.get_rect().intersects(peer.get_rect()):
				overflow.append(label.text + " / " + peer.text)
		if required.x > allocated.x + 1 or required.y > allocated.y + 1:
			overflow.append("%s %s>%s" % [label.text,required,allocated])
	check(overflow.is_empty(), key + " label overflow " + str(overflow))

func verify_sheets(view: Control) -> void:
	# No high-rank pieces, box grants or synthetic balances on the real rack.
	var original = view.rack
	var file := FileAccess.get_file_as_string(Save.SAVE_PATH)
	var sample := preload("res://scripts/progression.gd").new()
	view.rack = sample
	for id in sample.ITEMS:
		view._preview(id)
		await wait_frames(20)
		check_sheet(view, id)
		if id == "hive":
			await wait_frames()
			capture("armor")
	var ring := sample._give("burr", sample.STEPS.size()-1)
	view._owned(ring)
	await wait_frames()
	capture("legend")
	check_sheet(view, "S legend")
	verify_receipt(view, "전설 +3", "전설 적용됨")
	await press("반지 II 장착")
	check_sheet(view, "empty slot")
	capture("empty")
	await press("돌아가기")
	await press("합성")
	check_sheet(view, "max grade")
	check(button("합성 완료").disabled, "cannot exceed last recipe")
	sample.levels.weapon = sample.LIMIT
	view._owned(sample.worn.weapon)
	await wait_frames()
	await press("슬롯 강화")
	check_sheet(view, "max level")
	check(button("최고 레벨").disabled, "cannot exceed slot limit")
	view._close_popup()
	view.rack = original
	check(file == FileAccess.get_file_as_string(Save.SAVE_PATH), "inspections do not write")

func verify_pairs(view: Control, ids: Array) -> void:
	for id in ids:
		await tap(view.refs.choices[id])
		capture("pair_"+id)
		check(view.refs.popup_scroll.get_v_scroll_bar().max_value <= view.refs.popup_scroll.size.y+1,"visible pairing "+id)
		await press("목록")

func _verify() -> void:
	if FileAccess.file_exists(Save.SAVE_PATH):
		push_error("Use a clean isolated profile")
		quit(2)
		return
	profile = root.get_node("ProfileStore")
	var old := ConfigFile.new()
	old.set_value("player","attack",71)
	old.set_value("wallet","gems",785)
	old.set_value("progress","claimed_stage_rewards",[1])
	check(old.save(Save.SAVE_PATH)==OK,"legacy seed")
	profile._load_profile()
	var rack = profile.armory
	check(profile.attack==71 and rack.worn.weapon==1,"legacy sword included once")
	check(profile.gems==785 and profile.has_claimed_stage_reward(1),"legacy balance and claims")
	scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	await wait_frames()
	await tap(scene.ui._lobby().refs.nav_buttons[1])
	var view = scene.ui._lobby()
	capture("inventory")
	await verify_sheets(view)
	await tap(view.refs.box_buttons[0])
	capture("choose")
	await verify_pairs(view,["shears","hall","spool","eye","heron","balsam","silver"])
	await tap(view.refs.choices.fault)
	capture("hammer")
	var stale: int = rack.revision
	await press("상자 1개로 획득")
	check_sheet(view, "acquired")
	capture("acquired")
	verify_receipt(view, "장비 획득", "+8")
	check(rack.boxes[0]==4 and rack.pieces.size()==3,"one choice")
	check(not profile.change_gear("choose","fault",0,stale),"stale request")
	await press("무기 교체")
	check_sheet(view, "compare")
	capture("compare")
	await press("장착")
	check(rack.equipped.weapon=="fault","equip hammer")
	await tap(view.refs.gear_slots.weapon)
	check_sheet(view, "worn")
	capture("worn")
	await press("슬롯 강화")
	check_sheet(view, "upgrade")
	capture("upgrade")
	var gold: int = profile.gold
	await press("슬롯 강화")
	check_sheet(view, "upgraded")
	capture("upgraded")
	verify_receipt(view, "슬롯 강화 성공", "+10")
	verify_receipt(view, "변경 전  +8", "추천 조합")
	check(profile.gold==gold-150 and profile.parts==178 and profile.attack==73,"paid slot upgrade")
	await tap(view.refs.popup_close)
	await tap(view.refs.inventory_item_buttons[1])
	check_sheet(view, "bag")
	capture("bag")
	await press("합성")
	check_sheet(view, "forge")
	capture("forge")
	await press("장비 합성")
	check_sheet(view, "forged")
	capture("forged")
	verify_receipt(view, "합성 성공", "+10")
	check(rack.pieces.size()==2 and rack.pieces[2].step==1,"fusion")
	await press("합성 되돌리기")
	check_sheet(view, "undo")
	capture("undo")
	await press("합성 되돌리기")
	check_sheet(view, "returned")
	capture("returned")
	verify_receipt(view, "재료 반환", "+8")
	verify_receipt(view, "변경 전  +10", "에픽")
	check(rack.pieces.size()==3 and rack.pieces[2].step==0,"split")
	await press("합성")
	await press("장비 합성")
	await press("무기 교체")
	await press("장착")
	check(profile.attack==75 and rack.levels.weapon==1,"transfer slot level")
	await tap(view.refs.box_buttons[1])
	await verify_pairs(view,["marlin","magpie","burr","pouch"])
	await tap(view.refs.choices.vesper)
	check(button("상자 부족").disabled,"no S chest")
	var disk := FileAccess.get_file_as_string(Save.SAVE_PATH)
	await press("체험")
	check(scene.run_director.trial and scene.arena.arts.weapon_item=="vesper","preview S hammer")
	scene._abandon_chapter()
	scene._return_home()
	await wait_frames()
	check(rack.equipped.weapon=="dawn" and disk==FileAccess.get_file_as_string(Save.SAVE_PATH),"no trial writes")
	await tap(scene.ui._lobby().refs.nav_buttons[4])
	view = scene.ui._lobby()
	for i in [1,0,2]:
		await tap(view.refs.growth_cards[i])
		if i == 1: capture("training")
		await press("영구 강화")
		capture("trained%d"%i)
	check(rack.boxes[0]==5 and profile.gold==gold-1050,"training reward paid once")
	await wait_frames(110)
	capture("growth")
	var uid: int = 0
	for pair in [["keeper","armor"],["reverb","ring_1"],["reverb","ring_2"],["wind","charm_1"],["silver","charm_2"]]:
		check(profile.change_gear("choose",pair[0],0,rack.revision),"receive "+pair[0])
		uid = rack.serial
		check(profile.change_gear("equip",pair[1],uid,rack.revision),"equip "+pair[1])
		if pair[1] == "ring_1":
			check(not profile.change_gear("equip","ring_2",uid,rack.revision),"same instance blocked")
	check(not profile.change_gear("fuse","",rack.worn.ring_1,rack.revision),"never consume equipped ring")
	check(not profile.change_gear("choose","fault",0,rack.revision),"empty box")
	check(not profile.change_gear("equip","weapon",uid,rack.revision),"wrong category")
	check(not profile.change_gear("remove","weapon",rack.worn.weapon,rack.revision),"cannot unequip weapon")
	var saved_gold: int = profile.gold
	profile.gold = 0
	check(not profile.change_gear("train","attack",0,rack.revision),"gold guard")
	profile.gold = saved_gold
	profile.parts = 0
	check(not profile.change_gear("upgrade","armor",rack.worn.armor,rack.revision),"parts guard")
	profile._load_profile()
	var restored := Save.new()
	restored._load_profile()
	check(restored.armory.worn==rack.worn and restored.armory.pieces==rack.pieces,"instance reload")
	check(restored.attack==81 and restored.defense==32 and restored.max_hp==615.0,"sum all slots")
	check(restored.base_attack==71 and restored.parts==178 and restored.gold==saved_gold,"no derived writes")
	check(restored.gems==785 and restored.has_claimed_stage_reward(1),"legacy progress survived")
	restored.free()
	await tap(view.refs.nav_buttons[1])
	view = scene.ui._lobby()
	capture("gear")
	await tap(view.refs.gear_slots.ring_2)
	check_sheet(view, "ring")
	capture("ring")
	check(view._partners("reverb").all(func(p: Array) -> bool: return not p[3]),"sword has no reverb interaction")
	check(view._partners("shears").back()[3],"equipped partner for dagger")
	check(view._partners("hall").back()[3],"equipped partner for bow")
	check(view._partners("balsam").map(func(p: Array): return p[0]) == ["silver","pouch"],"no redundant seed")
	check(view._partners("burr").front()[0]=="magpie" and view._partners("pouch").size()==2,"staff links")
	check(view._partners("vesper").size()==1 and view._partners("fault").size()==2,"knot extends only fault")
	await tap(view.refs.popup_close)
	await tap(view.refs.box_buttons[0])
	await tap(view.refs.choices.hall)
	check_sheet(view, "pair_equipped")
	capture("pair_equipped")
	await tap(view.refs.popup_close)
	await tap(view.refs.nav_buttons[2])
	await tap(scene.ui._lobby().refs.start)
	var orb = scene.arena.player
	check(not scene.run_director.trial and scene.arena.arts.weapon_item=="dawn","normal weapon restored")
	check(orb.attack_power==profile.attack and orb.hp==profile.max_hp and orb.defense==profile.defense,"battle snapshot")
	check(scene.arena.arts.gear.count("reverb")==2 and scene.arena.arts.gear.size()==6,"both equipped instances")
	capture("battle")
	scene._abandon_chapter()
	scene._return_home()
	check(rack.boxes==[0,0],"no checkpoint")
	var after: int = profile.gold
	profile.finish_run(1,false,false)
	check(rack.boxes==[0,0] and profile.gold==after,"no retention")
	profile.finish_run(2,false,true)
	check(rack.boxes==[2,0],"defeat retains cleared checkpoints")
	check(profile.gold==after+100 and profile.gems==785,"repeat only for claimed checkpoint")
	check(profile.claim_stage_reward(2, Save.Chapter.MILESTONES[1].reward),"manual first reward")
	check(not profile.claim_stage_reward(2, Save.Chapter.MILESTONES[1].reward),"no duplicate manual claim")
	profile.finish_run(3,true,true)
	profile._load_profile()
	check(rack.boxes==[4,1],"clear and reload")
	check(profile.gold==after+500 and profile.gems==788 and profile.parts==178,"no repeat gems or unclaimed parts")
	check(profile.change_gear("choose","mirror",0,rack.revision),"S selection")
	check(not profile.change_gear("choose","vesper",0,rack.revision),"S costs its own box")
	var blocked := FullDiskProfile.new()
	check(not blocked.change_gear("choose","fault",0,blocked.armory.revision),"failed save")
	check(blocked.armory.boxes==[5,0] and blocked.armory.pieces.size()==2,"restore chest")
	check(not blocked.change_gear("train","defense",0,blocked.armory.revision),"failed training save")
	check(blocked.defense==27 and blocked.gold==13800,"refund cost")
	blocked.free()
	_recipes()
	print("GEAR_QA checks=%d failures=%d size=%s" % [checks,failures,root.size])
	quit(2 if failures else 0)

func _recipes() -> void:
	var test := preload("res://scripts/progression.gd").new()
	var wallet := Vector2i(999999,9999)
	test.boxes[0] = 4
	for i in 4: test.apply("choose","dawn",0,wallet)
	for uid in [1,4]:
		for i in 2: check(test.apply("fuse","",uid,wallet).x==0,"promote")
	check(test.pieces.size()==2 and test.material(1)==4,"two epic +2")
	test.apply("fuse","",1,wallet)
	check(test.describe(1).rarity=="전설" and test.bonus().x==14,"legend line")
	test.apply("split","",1,wallet)
	check(test.pieces.size()==2 and test.material(1)>0 and test.bonus().x==4,"reverse legend")
	for i in test.LIMIT: test.apply("train","attack",0,wallet)
	check(test.boxes==[3,1] and test.apply("train","attack",0,wallet).x<0,"milestones and cap")
