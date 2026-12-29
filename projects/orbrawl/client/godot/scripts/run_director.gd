extends Node

signal battle_started(snapshot: Dictionary)
signal hud_updated(snapshot: Dictionary)
signal skill_choices_available(choices: Array)
signal run_finished(result: Dictionary)

enum RunState { IDLE, FIGHTING, SKILL_PICK, PAUSED, TRANSITION, FINISHED, VICTORY_BEAT, EVENT, IMPACT_BEAT }

const Chapter := preload("res://scripts/chapter_data.gd")
const Deck := preload("res://scripts/combat/arts_deck.gd")
const Events := preload("res://scripts/combat/encounters.gd")
var events := Events.new()
var passed := []
var checkpoint := 0
var equipped := {"weapon":"dawn"}
var arena: Node2D
var chapter: Array[Dictionary] = []
var state: RunState = RunState.IDLE
var current_stage: int = 1
var best_stage: int = 0
var run_xp: int = 0
var run_level: int = 1
# XP thresholds are provisional QA pacing; Archero 2's full curve is unverified.
var xp_to_next: int = 10
var elapsed_seconds: float = 0.0
var stage_elapsed: float = 0.0
var hud_accumulator: float = 0.0
var player: Node2D
var selected_skills: Array[String] = []
var selected_skill_names: Array[String] = []
var kill_heal_chance: float = 0.0
var kill_heal_fraction: float = 0.0
var choices: Array[Dictionary] = []
var pending_stage_clear: bool = false
var settle_queued := false
var boss: Node2D
var boss_xp_paid := 0
var boss_attack_cooldown: float = 3.4
var boss_windup: float = 0.0
var boss_attack_direction := Vector2.ZERO
var boss_shot_damage: float = 0.0
var retained_rewards_on_defeat: bool = false
var earned_gold: int = 0
var earned_gems: int = 0
var earned_parts: int = 0

func configure(arena_node: Node2D) -> void:
	arena = arena_node
	chapter = Chapter.rooms()
	arena.vitality_changed.connect(_refresh_vitals)
	arena.enemy_defeated.connect(_on_enemy_defeated)
	arena.player_defeated.connect(_on_player_defeated)

func _refresh_vitals() -> void:
	if state == RunState.FIGHTING:
		hud_updated.emit(_snapshot())

var trial := false

func start_chapter(preview := "", stars := 0) -> void:
	if state == RunState.IMPACT_BEAT: return
	var roster = ProfileStore.roster
	trial = preview in roster.IDS
	var chosen: String = preview if trial else roster.active
	var rank: int = stars if trial else roster.rank_of(chosen)
	if get_tree().paused:
		get_tree().paused = false
	_reset_run_values()
	state = RunState.FIGHTING
	player = arena.begin_run(ProfileStore,equipped,chosen,rank)
	_spawn_stage(1)
	battle_started.emit(_snapshot())

func _reset_run_values() -> void:
	current_stage = 1
	best_stage = 0
	checkpoint = 0
	events = Events.new()
	passed.clear()
	run_xp = 0
	run_level = 1
	xp_to_next = 10
	elapsed_seconds = 0.0
	stage_elapsed = 0.0
	hud_accumulator = 0.0
	selected_skills.clear()
	selected_skill_names.clear()
	kill_heal_chance = 0.0
	kill_heal_fraction = 0.0
	pending_stage_clear = false
	boss = null
	boss_xp_paid = 0
	boss_attack_cooldown = 3.4
	boss_windup = 0.0
	earned_gold = 0
	earned_gems = 0
	earned_parts = 0
	choices.clear()

func _spawn_stage(index: int) -> void:
	current_stage = clampi(index, 1, chapter.size())
	stage_elapsed = 0.0
	var encounter: Dictionary = chapter[current_stage - 1]
	var specs: Array = encounter.get("enemies", [])
	var shape: String = encounter.shape if events.next_court.is_empty() else events.next_court
	events.next_court = ""
	arena.reset_encounter(specs, current_stage, shape)
	boss_xp_paid = 0
	boss_windup = 0
	boss_attack_cooldown = 3.4
	boss = null
	for enemy: Node2D in arena.enemies:
		if bool(enemy.get("is_boss")):
			boss = enemy
			break
	hud_updated.emit(_snapshot())

func _process(delta: float) -> void:
	if state != RunState.FIGHTING:
		return
	elapsed_seconds += delta
	stage_elapsed += delta
	hud_accumulator += delta
	_update_boss_attack(delta)
	if hud_accumulator >= 0.12:
		hud_accumulator = 0.0
		hud_updated.emit(_snapshot())

func _update_boss_attack(delta: float) -> void:
	if not is_instance_valid(boss) or not bool(boss.get("is_active")) or not is_instance_valid(player):
		return
	# Pay an advance out of the existing boss XP so the second skill is
	# playable in this fight. Subtract the advance exactly once at defeat.
	if boss_xp_paid == 0 and boss.hp <= boss.max_hp * (2.0 / 3.0):
		boss_xp_paid = floori(float(boss.xp_reward) / 3)
		run_xp += boss_xp_paid
		_open_levelup_if_ready()
		if state == RunState.SKILL_PICK:
			hud_updated.emit(_snapshot())
			return
	if boss_windup > 0.0:
		boss_windup -= delta
		if boss_windup <= 0.0 and state == RunState.FIGHTING:
			arena.spawn_projectile(boss, boss_attack_direction, 275.0, boss_shot_damage, Color("#ff8850"), 102.0, arena.telegraph_origin, 12.0)
			boss_attack_cooldown = 4.8
		return
	boss_attack_cooldown -= delta
	if boss_attack_cooldown <= 0.0:
		var lead: Vector2 = arena.arts.aim_point(player) + (Vector2.ZERO if arena.arts.decoy.is_finite() else player.linear_velocity * 0.32)
		arena.arts.use_decoy()
		boss_attack_direction = (lead - boss.global_position).normalized()
		boss_shot_damage = float(boss.get("attack_power")) * 0.15
		arena.set_boss_telegraph(boss.global_position, boss_attack_direction, 0.72)
		boss_windup = 0.72

func _on_enemy_defeated(enemy: Node2D) -> void:
	if state != RunState.FIGHTING:
		return
	arena.arts.dead(enemy)
	if enemy == boss:
		arena.telegraph_left = 0
		boss_windup = 0
	var xp_value := int(enemy.get("xp_reward"))
	run_xp += xp_value - (boss_xp_paid if enemy == boss else 0)
	if kill_heal_chance > 0.0 and randf() < kill_heal_chance and is_instance_valid(player):
		player.call("restore_health_fraction", kill_heal_fraction)
	if arena.enemy_count() == 0:
		pending_stage_clear = true
		best_stage = maxi(best_stage, current_stage)
		if checkpoint < Chapter.MILESTONES.size() and current_stage == Chapter.MILESTONES[checkpoint].room:
			var reward: Dictionary = Chapter.MILESTONES[checkpoint].reward
			checkpoint += 1
			if not trial:
				ProfileStore.roster.note_checkpoint()
				earned_gold += int(reward.gold)
				if not ProfileStore.has_claimed_stage_reward(checkpoint): earned_gems += int(reward.gems)
				earned_parts += int(reward.parts)
				ProfileStore.mark_stage_cleared(checkpoint)
		arena.arts.ending()
	# A wall impact can finish several targets in one physics callback.
	# Apply the XP once per enemy, then freeze/transition outside the flush.
	if not settle_queued:
		settle_queued = true
		_settle_defeats.call_deferred()

func _settle_defeats() -> void:
	settle_queued = false
	# A bell or a counter can earn a choice on its killing frame. Stop the
	# simulation immediately. Let only the contact art and its attack sound
	# resolve before the modal takes over. Victory has its own hold.
	var link = arena.resonance
	if state == RunState.FIGHTING and run_xp>=xp_to_next and not (pending_stage_clear and current_stage==chapter.size()) \
			and not link.badge.is_empty() and link.remaining > link.HOLD-0.12:
		state = RunState.IMPACT_BEAT
		arena.fx.process_mode = Node.PROCESS_MODE_ALWAYS
		arena.audio.process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().paused = true
		hud_updated.emit(_snapshot())
		await get_tree().create_timer(0.24,true,true).timeout
		if state != RunState.IMPACT_BEAT: return
		arena.fx.process_mode = Node.PROCESS_MODE_INHERIT
		arena.audio.process_mode = Node.PROCESS_MODE_INHERIT
		state = RunState.FIGHTING
	if state == RunState.FIGHTING:
		_open_levelup_if_ready()
		hud_updated.emit(_snapshot())

func _pools() -> Array:
	return Deck.pools(arena.arts.weapon, selected_skills, arena.arts.gear, current_stage == chapter.size())

func _open_levelup_if_ready() -> void:
	if pending_stage_clear and current_stage == chapter.size():
		_complete_stage()
		return
	if run_xp >= xp_to_next and state == RunState.FIGHTING:
		run_xp -= xp_to_next
		run_level += 1
		xp_to_next = 10 + (run_level - 1) * 9
		choices = Deck.deal(_pools(),events.recommendation,passed)
		events.recommendation = false
		state = RunState.SKILL_PICK
		get_tree().paused = true
		hud_updated.emit(_snapshot())
		arena.audio.play("open")
		skill_choices_available.emit(choices)
	elif pending_stage_clear and state == RunState.FIGHTING:
		if events.prepare(current_stage,arena.arts,_pools()):
			choices = events.options.duplicate()
			state = RunState.EVENT
			get_tree().paused = true
			hud_updated.emit(_snapshot())
			arena.audio.play("open",0.87)
			skill_choices_available.emit(choices)
		else:
			_complete_stage()

func choose_skill(index: int) -> void:
	if state not in [RunState.SKILL_PICK,RunState.EVENT] or index < 0 or index >= choices.size():
		return
	var chosen: Dictionary = choices[index]
	arena.audio.play("learn")
	var event := state == RunState.EVENT
	get_tree().paused = false
	state = RunState.FIGHTING
	if event:
		var extra := events.resolve(chosen,arena.arts)
		if extra: _learn(Deck.card(extra))
	else:
		passed = choices.map(func(row): return row.id)
		passed.erase(chosen.id)
		_learn(chosen)
	choices.clear()
	if event: _complete_stage()
	else: _open_levelup_if_ready()
	hud_updated.emit(_snapshot())

func _learn(chosen: Dictionary) -> void:
	arena.arts.cards.append(chosen.id)
	selected_skills.append(str(chosen.get("id", "skill")))
	selected_skill_names.append(str(chosen.get("name", "강화")))
	kill_heal_chance = maxf(kill_heal_chance, float(chosen.get("kill_heal_chance", 0.0)))
	kill_heal_fraction = maxf(kill_heal_fraction, float(chosen.get("kill_heal_fraction", 0.0)))
	player.call("apply_run_skill", chosen)
	arena.volley.turret = selected_skills.has("turret")
	arena.volley.salvo = selected_skills.has("salvo")

func _complete_stage() -> void:
	if state != RunState.FIGHTING:
		return
	pending_stage_clear = false
	if current_stage >= chapter.size():
		# Keep the final hit visible, with no additional incoming damage.
		state = RunState.VICTORY_BEAT
		player.freeze = true
		arena.telegraph_left = 0.0
		arena.volley.disarm()
		for projectile in arena.projectiles:
			projectile.queue_free()
		get_tree().create_timer(0.48, false).timeout.connect(_end_victory)
		return
	state = RunState.TRANSITION
	hud_updated.emit(_snapshot())
	arena.transition_player(_after_transition)

func _end_victory() -> void:
	if state == RunState.VICTORY_BEAT:
		_finish_run(true)

func _after_transition() -> void:
	if state != RunState.TRANSITION:
		return
	state = RunState.FIGHTING
	_spawn_stage(current_stage + 1)

func pause_run() -> void:
	if state != RunState.FIGHTING:
		return
	state = RunState.PAUSED
	get_tree().paused = true
	hud_updated.emit(_snapshot())

func resume_run() -> void:
	if state != RunState.PAUSED:
		return
	get_tree().paused = false
	state = RunState.FIGHTING
	hud_updated.emit(_snapshot())

func abandon_run() -> void:
	if state not in [RunState.FIGHTING, RunState.PAUSED, RunState.SKILL_PICK]:
		return
	if get_tree().paused:
		get_tree().paused = false
	_finish_run(false)

func _on_player_defeated() -> void:
	if state in [RunState.FIGHTING, RunState.SKILL_PICK, RunState.PAUSED]:
		if get_tree().paused:
			get_tree().paused = false
		_finish_run(false)

func _finish_run(victory: bool) -> void:
	if state == RunState.FINISHED:
		return
	state = RunState.FINISHED
	get_tree().paused = false
	var payout := {} if trial else ProfileStore.finish_run(checkpoint, victory, retained_rewards_on_defeat)
	var summary := {
		"victory": victory,
		"trial":trial, "character":arena.power.kind, "stars":arena.power.rank,
		"knots":arena.power.knots, "casts":arena.power.procs,
		"icons": selected_skills.duplicate(),
		"gear": arena.arts.gear.duplicate(),
		"journal": events.journal.duplicate(true),
		"best_chain":arena.best_chain,
		"stage_index": current_stage,
		"stage_count": chapter.size(),
		"checkpoints": checkpoint,
		"payout": payout,
		"best_stage": best_stage,
		"elapsed_seconds": floori(elapsed_seconds),
		"skills": selected_skill_names.duplicate(),
		"gold": earned_gold,
		"gems": earned_gems,
		"parts": earned_parts,
		"reward_text": _result_reward_text(victory)
	}
	arena.visible = false
	run_finished.emit(summary)

func _result_reward_text(victory: bool) -> String:
	if trial: return "체험에서는 기록과 보상이 저장되지 않아요."
	if victory:
		var chapter_reward := {"gold":ProfileStore.CHAPTER_REWARD_GOLD, "gems":ProfileStore.CHAPTER_REWARD_GEMS}
		return "구간 보상 금화 %s  ·  완주 보상 금화 %s · 수정 %s" % [earned_gold, int(chapter_reward.gold), int(chapter_reward.gems)]
	if retained_rewards_on_defeat and best_stage > 0:
		return "통과 구간 보상 금화 %s  ·  수정 %s" % [earned_gold, earned_gems]
	return "이번 도전의 구간 보상은 수령할 수 없습니다."

func _snapshot() -> Dictionary:
	var encounter: Dictionary = chapter[current_stage - 1] if not chapter.is_empty() else {}
	var title := str(encounter.get("title", "첫 대결"))
	var enemy: Node2D = arena.enemies[0] if not arena.enemies.is_empty() and is_instance_valid(arena.enemies[0]) else null
	var info: Dictionary = arena.arts.Armory.item(equipped.weapon)
	return {
		"stage_index": current_stage,
		"stage_count": chapter.size(),
		"trial":trial, "character":arena.power.kind, "stars":arena.power.rank,
		"knots":arena.power.knots, "casting":not arena.power.status.is_empty(), "casts":arena.power.procs,
		"gear": arena.arts.gear,
		"journal": events.journal,
		"chain": arena.chain_hits if arena.last_contact <= arena.LINK_WINDOW else 0,
		"damage": arena.chain_damage,
		"last_skill": arena.last_skill,
		"resonance": arena.resonance.badge, "gear_cue": arena.resonance.gear_cue,
		"ability_hint":arena.power.hint(),
		"best_chain":arena.best_chain,
		"charge": arena.volley.charge,
		"charge_max": arena.volley.CHARGES,
		"pulse": arena.volley.pulse,
		"icons": selected_skills.duplicate(),
		"rivals": arena.enemies.map(func(unit: Node2D) -> Dictionary:
			return {"name": unit.orb_name, "face": "sentinel" if unit.guard else arena.arts.Art.face_id(unit.weapon_id), "hp": unit.hp, "max_hp": unit.max_hp}),
		"stage_title": title,
		"player_hp": float(player.get("hp")) if is_instance_valid(player) else 0.0,
		"player_max_hp": float(player.get("max_hp")) if is_instance_valid(player) else 1.0,
		"level": run_level,
		"xp": run_xp,
		"xp_next": xp_to_next,
		"enemy_count": arena.enemy_count(),
		"enemy_name": str(enemy.get("orb_name")) if enemy else "상대",
		"enemy_hp": float(enemy.get("hp")) if enemy else 0.0,
		"enemy_max_hp": float(enemy.get("max_hp")) if enemy else 1.0,
		"boss": bool(enemy.get("is_boss")) if enemy else false,
		"weapon_name": info.name,
		"weapon": arena.arts.weapon,
		"weapon_art": arena.arts.Armory.weapon_art(equipped.weapon),
		"shield": arena.arts.shield,
		"hint": arena.arts.hint(),
		"weapon_detail": info.effect,
		"skills": selected_skill_names.duplicate(),
		"elapsed_seconds": roundi(elapsed_seconds),
		"state": state
	}
