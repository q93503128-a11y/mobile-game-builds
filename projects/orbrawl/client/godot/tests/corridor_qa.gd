extends SceneTree
## Run with isolated APPDATA. No scene skips or health overrides.
const Armory := preload("res://scripts/combat/armory.gd")
const Chapter := preload("res://scripts/chapter_data.gd")
const Deck := preload("res://scripts/combat/arts_deck.gd")
var scene
var run
var draws := 0
var visits := 0
var event_log := []
var failures := []
var width := 393
var folder := ""
var pictures := false
var recording := false
var steps := 0
var choice_wait := 0
var total_ticks := 0
var peak := 0
var gap := 0
var gap_max := 0
var last_total := 0.0
var first := 0
var rooms := 0
var player_id: int
var route := []
var states := {}
var first_gap := 0
var seen_links := {}
var link_frame := 0
var cast_states := {}
var seen_hints := {}
var held := {}
var holds := 0

func _initialize() -> void:
	call_deferred("_go")

func check(ok: bool,message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func check_cast_hud(hud: Dictionary) -> void:
	var info: Dictionary = scene.ui.field.snapshot
	var state := "charging"
	if info.knots==2: state="ready"
	if info.casting: state="casting"
	if not cast_states.has(state):
		cast_states[state] = true
		check(hud.action.visible==info.casting and hud.halo.visible==(state!="charging"),"cast readout "+state)
		for gem in hud.knots: check(gem.visible!=hud.action.visible,"one charge readout")
		check(not hud.action.get_global_rect().intersects(hud.life.get_global_rect()),"cast icon covers HP")
		check(hud.action.texture!=null,"missing cast art")
		if state!="charging": snap(state)
	if hud.has("hint") and not info.ability_hint.is_empty() and not seen_hints.has(info.ability_hint):
		seen_hints[info.ability_hint] = true
		var label: Label = hud.hint
		var font := label.get_theme_font("font")
		var width := font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
		check(label.text==info.ability_hint and width<=label.size.x,"ability prompt "+label.text)
		check(not label.get_global_rect().intersects(hud.damage.get_global_rect()),"combat prompt covers damage")

func snap(caption: String) -> void:
	if pictures and not states.has(caption):
		states[caption] = true
		RenderingServer.force_draw(false)
		check(root.get_texture().get_image().save_png(folder+caption+".png")==OK,"save "+caption)

func tap_control(panel: Control, caption: String) -> void:
	for node: Button in panel.find_children("*","Button",true,false):
		if node.accessibility_name != caption: continue
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.position = node.get_global_rect().get_center()
		for down in [true,false]:
			press.pressed = down
			root.push_input(press,true)
		return
	check(false,"missing control "+caption)

func _go() -> void:
	if FileAccess.file_exists("user://orbrawl_profile.cfg"):
		push_error("Use an empty isolated APPDATA directory")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	var key := "dawn" if args.size() < 1 else args[0]
	var value := 44 if args.size()<2 else int(args[1])
	pictures = "png" in args
	recording = OS.has_feature("movie") or "--write-movie" in OS.get_cmdline_args()
	if args.size()>2: width = int(args[2])
	folder = OS.get_environment("TEMP") + "/" + key + "-" + str(value) + "-" + str(width) + "/"
	if pictures:
		DirAccess.make_dir_recursive_absolute(folder)
		root.size = Vector2i(width,{320:700,393:873,450:800}[width])
	scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	for i in 4: await process_frame
	# Seed pieces only in this isolated profile. Use real slots and bonuses
	# even for a pair of identical rings, without writing before a trial.
	var kit := [key]
	if "gear" in args:
		var start := args.find("gear")+1
		kit.append_array(Array(args.slice(start,start+5)))
		check(kit.size()==6,"full test loadout")
	for i in kit.size():
		var slot: String = Armory.SLOTS[i]
		var id: String = kit[i]
		if scene.armory.equipped.get(slot) == id: continue
		if not Armory.ITEMS.has(id):
			check(false,"invalid item "+id)
			continue
		var uid: int = scene.armory._give(id)
		check(scene.armory.apply("equip",slot,uid,Vector2i.ZERO)==Vector2i.ZERO,"equip "+slot)
	check(scene.armory.equipped.values()==kit,"complete loadout")
	if pictures or recording:
		scene._navigate("gear")
		for i in (95 if recording else 24): await process_frame
		snap("gear")
		scene._return_home()
		for i in (75 if recording else 25): await process_frame
		snap("home")
	run = scene.run_director
	route = Array(args)
	var preview := ""
	var stars := 0
	var contacts := {}
	if "trial" in args:
		var pos := args.find("trial")
		preview = args[pos+1]
		stars = int(args[pos+2])
		scene.arena.power.beat.connect(func(_id: String, step: String, _at: Vector2) -> void:
			contacts[step] = int(contacts.get(step,0))+1
			if step=="burn" and scene.arena.enemy_count()>=2:
				contacts["multi_start"] = int(contacts.get("multi_start",0))+1
		)
	seed(value)
	scene._start_chapter(preview,stars)
	player_id = run.player.get_instance_id()
	while steps < 82000 and run.state != run.RunState.FINISHED:
		await process_frame
		steps += 1
		if run.state == run.RunState.IMPACT_BEAT:
			var current := [run.player.position,run.player.hp,run.run_xp,run.elapsed_seconds]
			if held.is_empty():
				holds += 1
				held = {"state":current,"start":steps,"carry":run.run_xp-run.xp_to_next,"level":run.run_level}
				var hud: Dictionary = scene.ui.field.refs
				check(held.carry>=0 and hud.exp.value==1.0 and hud.xp.text=="레벨 업!","full XP on impact")
				check(scene.ui.field.refs.link.visible and scene.ui.field.refs.pause.disabled,"visible impact before choice")
				check(scene.arena.fx.can_process() and scene.arena.audio.can_process(),"effects continue on hit")
			check(paused and not run.player.can_process() and held.state==current,"no progress during hit hold")
			check(steps-held.start<=18,"stuck before choice")
			if steps-held.start==6: snap("payoff")
		elif run.state in [run.RunState.SKILL_PICK,run.RunState.EVENT]:
			if not held.is_empty():
				check(steps-held.start>=12 and run.state==run.RunState.SKILL_PICK,"short hold then exactly one skill pick")
				check(not scene.arena.fx.can_process() and not scene.arena.audio.can_process(),"effect pause restored")
				check(run.run_level==held.level+1 and run.run_xp==held.carry,"carry excess XP exactly once")
				check(scene.ui.field.refs.xp.text=="EXP   %d / %d" % [held.carry,run.xp_to_next],"show carried XP")
				held.clear()
			var event: bool = run.state == run.RunState.EVENT
			choice_wait += 1
			if choice_wait < (126 if recording else (42 if pictures else 1)): continue
			check(paused and run.choices.size()==(2 if event else 3),"choice count")
			if event:
				snap("event"+str(rooms))
				event_log.append(run.events.met.back())
				visits += 1
			else:
				draws += 1
				if draws in [1,4,9,12]: snap("skill"+str(draws))
				check(run.choices[0].id!=run.choices[1].id and run.choices[1].id!=run.choices[2].id and run.choices[0].id!=run.choices[2].id,"duplicate")
			var pick := 0
			var best := 999
			for i in run.choices.size():
				var index := route.find(run.choices[i].id)
				if index >= 0 and index < best:
					pick = i
					best = index
			if pictures or recording:
				var rows: Array = scene.ui.modal_root.get_child(0).refs.rows
				if rows.size() != run.choices.size():
					push_error("Missing rows")
					quit(1)
					return
				var button: Button = rows[pick]
				check(not button.disabled,"disabled choice")
				var press := InputEventMouseButton.new()
				press.button_index = MOUSE_BUTTON_LEFT
				press.position = button.get_global_rect().get_center()
				for down in [true,false]:
					press.pressed = down
					root.push_input(press,true)
			else:
				run.choose_skill(pick)
			choice_wait = 0
			if visits > 6 or draws > 16: break
		elif run.state == run.RunState.FIGHTING:
			if rooms != run.current_stage:
				if "trace" in args: print("ROOM ",run.current_stage," start ",roundi(run.elapsed_seconds)," HP ",ceili(run.player.hp))
				rooms = run.current_stage
				check(player_id == run.player.get_instance_id(),"replaced hero")
				if rooms == 22 and (pictures or recording):
					scene._pause_chapter()
					for j in (104 if recording else 9): await process_frame
					snap("pause")
					var panel: Control = scene.ui.modal_root.get_child(0)
					tap_control(panel,"장비  %d" % scene.arena.arts.gear.size())
					for j in (75 if recording else 3): await process_frame
					check(panel.category == 1,"loadout tab")
					snap("loadout")
					tap_control(panel,"조우  %d" % visits)
					for j in (90 if recording else 3): await process_frame
					check(panel.category == 2 and panel.entries.size() == visits,"journal tab")
					snap("journal")
					tap_control(panel,"계속하기")
					check(not paused and run.state==run.RunState.FIGHTING,"resume with skills")
				gap = 0
				last_total = 0
				for spec in run.chapter[rooms-1].enemies: last_total += spec.hp
			total_ticks += 1
			gap += 1
			peak = maxi(peak,scene.arena.projectiles.size())
			var total := 0.0
			for orb in scene.arena.enemies:
				total += orb.hp
			if total < last_total-0.01:
				if not first: first = total_ticks
				if rooms in [1,5,7,9,12,14,16,21,24]: snap("hit"+str(rooms))
				gap = 0
			last_total = total
			var overlay: Dictionary = scene.ui.field.refs
			if not preview.is_empty(): check_cast_hud(overlay)
			if overlay.link.visible:
				if overlay.link_id != link_frame:
					link_frame = overlay.link_id
					var label: String = overlay.link_name.text
					for caption: Label in [overlay.link_name,overlay.link_pair]:
						var font := caption.get_theme_font("font")
						var w := font.get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,caption.get_theme_font_size("font_size")).x
						check(w <= caption.size.x,"long link "+caption.text)
					check(not overlay.room_name.visible and not overlay.banner.visible,"two headings")
					check(not overlay.link.get_global_rect().intersects(overlay.pause.get_global_rect()),"link covers pause")
					seen_links[label] = int(seen_links.get(label,0)) + 1
					if "trace" in args: print("LINK ",steps," ",label," ",overlay.link_pair.text)
				if pictures and overlay.link.scale.is_equal_approx(Vector2.ONE):
					snap("link-" + overlay.link_name.text)
			if scene.arena.chain_hits >= 5 and scene.ui.field.refs.chain.visible:
				snap("combo")
			if scene.arena.fx.effects.any(func(f): return f.has("image") and f.time > 0.06 and f.time < 0.09) and rooms in [1,4,12,24]:
				snap("spark"+str(rooms))
			if rooms == 1: first_gap = maxi(gap,first_gap)
			gap_max = maxi(gap,gap_max)
			if rooms in [1,6,7,8,10,12,15,16,19,24] and absf(run.stage_elapsed-0.43)<0.012: snap("room"+str(rooms))
			if scene.arena.telegraph_left>0.2: snap("aim"+str(rooms))
			if scene.arena.arts.shield > 0: snap("shield")
			if scene.arena.arts.bells.size()>0: snap("bell")
			if scene.arena.arts.delivery_wall>=0: snap("delivery")
			if scene.arena.arts.paths.streaks: snap("cut")
			if scene.arena.volley.pulse>0.2 and rooms>=10: snap("special")
			if scene.arena.arts.rings.size()>0 and scene.arena.arts.rings[0].age>0.15: snap("ring")
			if run.stage_elapsed>97.0:
				check(false,"stalled room "+str(rooms))
				break
		elif run.state == run.RunState.TRANSITION and scene.arena.gate_phase>0.42: snap("gate")
	if pictures or recording:
		for i in (148 if recording else 34): await process_frame
		snap("result")
	check(run.state==run.RunState.FINISHED,"did not finish")
	check(run.player.hp <= 0 or run.best_stage == 24,"premature result")
	check(visits == event_log.size() and visits == run.events.met.size(),"encounter duplication")
	check(not paused and run.selected_skills.size()==scene.arena.arts.cards.size(),"stale run state")
	check(peak<=60,"shot cap")
	if run.best_stage == 24:
		check(visits==6 and draws==12 and run.checkpoint==3,"schedule")
		if preview.is_empty():
			check(run.earned_gold==510 and run.earned_gems==15 and run.earned_parts==8,"payout")
	if not preview.is_empty():
		check(run.trial and scene.arena.power.kind==preview and scene.arena.power.rank==stars,"trial identity")
		check(run.earned_gold==0 and run.earned_gems==0 and run.earned_parts==0,"trial payout")
		var account := root.get_node("ProfileStore")
		check(not account.roster.available() and account.highest_stage_reached==0 and not account.chapter_reward_pending,"trial unlock")
		check(not FileAccess.file_exists("user://orbrawl_profile.cfg"),"trial wrote profile")
		check(int(contacts.get("pair",0))<=int(contacts.get("link",0)),"receipt without interaction")
		if preview=="danhong":
			var blasts := int(contacts.get("backfire",0))
			check(blasts<=int(contacts.get("multi_start",0)) and (stars==5 or blasts==0),"second pierce requires two foes and five stars")
		print("CAST ",preview," stars=",stars," events=",contacts)
	print("HOLDS ",holds)
	print("LINKS ",seen_links)
	print("CHECK ",key," seed=",value," reached=",run.best_stage," active=",roundi(run.elapsed_seconds)," hp=",ceili(run.player.hp)," first=",first," gap1=",first_gap," longest=",gap_max," combo=",scene.arena.best_chain," peak=",peak," draws=",draws," events=",event_log," skills=",run.selected_skills," failures=",failures)
	paused = false
	scene.arena.audio.silence()
	scene.queue_free()
	# --fixed-fps can simulate 10 s in less than one audio mix buffer.
	# Give the audio server real time to retire stopped playbacks.
	for i in 14:
		OS.delay_msec(12)
		await process_frame
	quit(0 if failures.is_empty() else 1)
