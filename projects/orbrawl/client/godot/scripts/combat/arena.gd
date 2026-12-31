extends Node2D

signal enemy_defeated(enemy: Node2D)
signal player_defeated
signal body_collision
signal arena_changed
signal vitality_changed

const Art := preload("res://scripts/combat/duel_art.gd")
const RAIL := preload("res://assets/combat/rail.svg")
const FLOOR_TILE := preload("res://assets/combat/courtyard.png")
const COURT := preload("res://assets/combat/court.svg")
const DOOR := preload("res://assets/combat/door.svg")
const GATE := preload("res://assets/combat/rift.svg")
var walls: Array[StaticBody2D] = []
var pillars: Array[StaticBody2D] = []
var bounds := Rect2(-Vector2.ONE * Art.EDGE * 0.5, Vector2.ONE * Art.EDGE)
var layer := CanvasLayer.new()
var field := Node2D.new()
var world := Node2D.new()
var fx := preload("res://scripts/combat/impact_layer.gd").new()
var power := preload("res://scripts/combat/character_power.gd").new()
var arts := preload("res://scripts/combat/field_arts.gd").new()
var resonance := preload("res://scripts/combat/resonance.gd").new()
var volley := preload("res://scripts/combat/wall_volley.gd").new()
var backdrop := Art.Backdrop.new()
var audio := preload("res://scripts/combat/duel_audio.gd").new()
var gate_phase := 0.0
var wall_guard := 0.0
var last_contact := 0.0
var chain_hits := 0
var chain_damage := 0
var best_chain := 0
var last_skill := ""
const LINK_WINDOW := 1.25
const HIT_SKILL := {"bolt":"turret","salvo":"salvo","needle":"hoop","ink":"print","shuttle":"shuttle",
	"edge":"wedge","side":"branch","kick":"kick","wheel":"teeth","seed_burst":"seed","fort":"fort"}
var bank_ready := 0.0
var recoil := Vector2.ZERO
var framing := Vector2.ZERO
var player: Node2D
var enemies: Array[Node2D] = []
var projectiles: Array[Node2D] = []
var stage_index: int = 1
var door_open: bool = false
var transitioning: bool = false
var telegraph_origin := Vector2.ZERO
var telegraph_direction := Vector2.ZERO
const WARNING := preload("res://assets/combat/aim.svg")
const SIGIL := preload("res://assets/combat/mark.svg")
var telegraph_left: float = 0.0
var telegraph_length := 0.0
var telegraph_duration := 0.0

func _ready() -> void:
	add_child(layer)
	layer.add_child(backdrop)
	backdrop.modulate = Color("#8879b8")
	add_child(audio)
	layer.add_child(field)
	field.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	field.draw.connect(_draw_field)
	visibility_changed.connect(_sync_visibility)
	_sync_visibility()
	var clip := Control.new()
	clip.position = bounds.position
	clip.size = bounds.size
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(clip)
	clip.add_child(world)
	world.position = -bounds.position
	fx.active_orbs = get_active_orbs
	world.add_child(fx)
	volley.arena = self
	world.add_child(volley)
	arts.arena = self
	world.add_child(arts)
	power.arena = self
	world.add_child(power)
	var edge := Art.EDGE
	for sign_value in [-1.0, 1.0]:
		var center: float = sign_value * (edge / 2 + 14)
		_add_wall(Vector2(center, 0), Vector2(28, edge + 56))
		_add_wall(Vector2(0, center), Vector2(edge + 56, 28))

func _sync_visibility() -> void:
	layer.visible = visible
	if not visible:
		audio.silence()
	layer.process_mode = Node.PROCESS_MODE_INHERIT if visible else Node.PROCESS_MODE_DISABLED

func configure_for_viewport(view_size: Vector2) -> void:
	# Project through a canvas layer so resizing never moves the physics walls.
	var safe := Art.safe_rect(view_size)
	var factor := Art.zoom(safe)
	var center := Art.center(safe)
	framing = center
	layer.transform = Transform2D(0, Vector2.ONE * factor, 0, center)
	backdrop.position = -center / factor - Vector2.ONE * 8
	backdrop.size = view_size / factor + Vector2.ONE * 16
	field.queue_redraw()

func _add_wall(center: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	walls.append(wall)
	wall.collision_layer = 1
	wall.collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	shape_node.shape = shape
	wall.add_child(shape_node)
	world.add_child(wall)
	wall.position = center

func begin_run(profile: Node, equipment: Dictionary, id := "rowan", rank := 0) -> Node2D:
	clear_combatants()
	audio.prepare()
	best_chain = 0
	volley.start()
	arts.start(equipment.values())
	power.start(id,rank)
	player = _new_orb({
		"name": power.Cast.NAMES[power.index],
		"team": "player",
		"weapon": arts.weapon,
		"hp": profile.max_hp,
		"attack": profile.attack,
		"defense": profile.defense,
		"radius": 37.0,
		"speed": 210.0,
		"color": "#58cbaa"
	}, Vector2(-bounds.size.x * 0.25, bounds.size.y * 0.21), Vector2(0.9, -0.44))
	arena_changed.emit()
	return player

func reset_encounter(specs: Array, next_stage: int, shape := "") -> void:
	clear_enemies_and_projectiles()
	wall_guard = 0
	stage_index = next_stage
	door_open = false
	transitioning = false
	telegraph_left = 0.0
	_set_court(shape)
	last_contact = 0
	chain_hits = 0
	chain_damage = 0
	last_skill = ""
	bank_ready = 0
	var spread := randf_range(-0.16, 0.16)
	var side := -1.0 if randf() < 0.5 else 1.0
	var player_start := bounds.size * Vector2(-0.25, side * (0.2 + spread * 0.35))
	var player_dir := (-player_start).normalized().rotated(randf_range(-0.16, 0.16))
	player.reset_motion(player_start, player_dir * player.base_speed)
	arts.enter(next_stage)
	power.enter(next_stage)
	player.weapon_rig.begin_room()
	for i in specs.size():
		var spec: Dictionary = specs[i].duplicate()
		var start := -player_start
		if i == 1:
			start = bounds.size * Vector2(0.28, 0.29 * side)
		elif i == 2:
			start = bounds.size * Vector2(-0.29, -0.33 * side)
		elif shape == "crossfire":
			start = bounds.size * Vector2(-0.29, -0.35 * side)
		var direction := (player_start - start).normalized().rotated(randf_range(-0.20, 0.20))
		var speed := float(spec.get("speed", 190.0))
		# A face-to-face opener with the weapon already moving toward the
		# first crossing. The angles stay free in every later room.
		if next_stage==1:
			player.weapon_rig.face_crossing(start-player_start, direction*speed - player_dir*float(player.base_speed))
		var enemy := _new_orb(spec, start, direction * speed)
		enemies.append(enemy)
	arena_changed.emit()
	field.queue_redraw()

func _set_court(shape: String) -> void:
	for body in pillars:
		body.queue_free()
	pillars.clear()
	var half := Vector2(Art.EDGE / 2, 202 if shape == "lane" else Art.EDGE / 2)
	bounds = Rect2(-half, half * 2)
	walls[1].position.y = -half.y - 14
	walls[3].position.y = half.y + 14
	if shape not in ["stones", "post"]:
		return
	for at in ([Vector2(-75, -18), Vector2(75, 18)] if shape == "stones" else [Vector2.ZERO]):
		var pillar := StaticBody2D.new()
		var hit := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 29.0
		hit.shape = circle
		pillar.add_child(hit)
		pillar.position = at
		world.add_child(pillar)
		pillars.append(pillar)
		var art := Sprite2D.new()
		art.texture = Art.sprite("pillar")
		art.scale = Vector2.ONE * 64 / art.texture.get_width()
		pillar.add_child(art)

func _new_orb(data: Dictionary, local_position: Vector2, velocity: Vector2) -> Node2D:
	var actor := RigidBody2D.new()
	actor.set_script(load("res://scripts/combat/orb_actor.gd"))
	actor.call("configure", data, self, velocity)
	world.add_child(actor)
	actor.position = local_position
	return actor

func clear_combatants() -> void:
	clear_enemies_and_projectiles()
	if is_instance_valid(player):
		player.queue_free()
	player = null

func clear_enemies_and_projectiles() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	for projectile in projectiles:
		if is_instance_valid(projectile):
			projectile.queue_free()
	projectiles.clear()
	power.clear_field()
	volley.disarm()
	arts.clear_field()
	resonance.reset()
	fx.clear()
	recoil = Vector2.ZERO
	layer.offset = framing
	door_open = false
	transitioning = false
	field.queue_redraw()

func get_active_orbs() -> Array[Node2D]:
	var result: Array[Node2D] = []
	if is_instance_valid(player) and bool(player.get("is_active")):
		result.append(player)
	for enemy in enemies:
		if is_instance_valid(enemy) and bool(enemy.get("is_active")):
			result.append(enemy)
	return result

func get_opponents(team: String) -> Array[Node2D]:
	var result: Array[Node2D] = []
	if team == "player":
		for enemy in enemies:
			if is_instance_valid(enemy) and bool(enemy.get("is_active")):
				result.append(enemy)
	elif is_instance_valid(player) and bool(player.get("is_active")):
		result.append(player)
	return result

func enemy_count() -> int:
	var count := 0
	for enemy in enemies:
		if is_instance_valid(enemy) and bool(enemy.get("is_active")):
			count += 1
	return count

func spawn_projectile(source: Node2D, direction: Vector2, speed: float, damage: float, tint: Color, force: float, origin := Vector2.INF, hit_radius := 7.0, kind := "") -> Node2D:
	if not visible or transitioning or get_tree().paused or projectiles.size() >= 60:
		return null
	var projectile := preload("res://scripts/combat/projectile.gd").new()
	projectile.position = origin if origin != Vector2.INF else source.position + direction.normalized() * (float(source.radius) + 9)
	projectile.radius = hit_radius
	projectile.kind = kind
	projectile.configure(self, source, direction, speed, damage, tint, force)
	world.add_child(projectile)
	if kind in ["wave","tip","bank","ink"]:
		audio.play("swish",1.14 if kind=="ink" else 0.90)
	elif kind=="arrow" or (not kind and source.weapon_id=="bow"):
		audio.play("bow",1.17 if kind=="arrow" and arts.feather.is_finite() else 1.0)
	elif kind not in ["bird","petal","comet"]:
		audio.play("bolt", 1.1 if hit_radius < 10 else 0.78)
	projectiles.append(projectile)
	projectile.tree_exiting.connect(_forget.bind(projectile), CONNECT_ONE_SHOT)
	return projectile

func _forget(projectile: Node2D) -> void:
	projectiles.erase(projectile)

func wall_contact(actor: Node2D) -> void:
	if transitioning or not visible or enemy_count() == 0:
		return
	var at := actor.position
	var remain := bounds.end - at.abs()
	if remain.x < remain.y or (is_equal_approx(remain.x, remain.y) and absf(actor.linear_velocity.x) >= absf(actor.linear_velocity.y)):
		at.x = signf(at.x) * bounds.end.x
	else:
		at.y = signf(at.y) * bounds.end.y
	var hero := actor == player
	audio.play("rail", (1.0 + 0.16 * volley.charge) if hero else 0.69)
	fx.burst(at, Art.CYAN if hero else Color("#ffbd79"), 0.52)
	if hero and wall_guard <= 0:
		wall_guard = 0.10
		arts.rail(actor, at)
		volley.install(at)
		if arts.weapon == "sword":
			charge_blade()
		power.rail(actor,at)
		if bank_primed():
			# A committed throw from the rail. No steering or automatic damage.
			bank_ready = 1.05
			var aim := volley.intercept(at, 620.0)
			var strike: Node2D = arts.fire(at, aim, "bank", 0.32, 620, 16)
			if strike:
				strike.tint = player.weapon_rig.weapon_tint()
				fx.flash("lance", at + aim * 28, 138, aim.angle())
				fx.word("벽 반격",at,strike.tint)
	elif not hero:
		power.rail(actor,at)
		arts.rail(actor, at)

func bank_primed() -> bool:
	# Introduce the bank shot at the end of the first broken chain.
	var threshold := LINK_WINDOW if stage_index == 1 else 2.5
	return arts.weapon in ["sword","hammer","spear","dagger"] and last_contact > threshold and bank_ready <= 0

func charge_blade() -> void:
	volley.add_charge()

func hit_feedback(actor: Node2D, dir: Vector2, tint: Color, amount: int, defeated: bool, origin := "") -> void:
	var hurt := actor == player
	fx.hit(actor, dir, tint, amount, hurt, defeated, origin)
	if not hurt and amount > 0:
		if last_contact > LINK_WINDOW:
			chain_hits = 0
			chain_damage = 0
			last_skill = ""
		chain_hits += 1
		chain_damage += amount
		best_chain = maxi(chain_hits,best_chain)
		var skill: String = HIT_SKILL.get(origin,"")
		if skill in arts.cards: last_skill = skill
		if chain_hits in [5,10,20]:
			audio.play("chain",1.0 if chain_hits == 5 else 1.18)
			fx.flash("link",actor.position,162)
		last_contact = 0
	recoil = dir * (6.0 if defeated else 3.2)
	if defeated:
		audio.play("burst")
	elif amount <= 0:
		audio.play("guard")
	else:
		if hurt: audio.play("hurt")
		elif origin == "sword": audio.play("blade")
		elif origin == "tip": audio.play("pierce",1.16)
		elif origin == "spear":
			var rig = player.weapon_rig
			audio.play("pierce",0.85 if rig.back or rig.boost or rig.loaded else 1.0)
		elif origin in ["bolt","needle","salvo","petal","kick","wheel","shuttle","fort","ink","edge","return","side"]:
			audio.play("scatter",1.1 if origin in ["needle","petal"] else 0.92)
		elif origin not in ["hammer","dagger","seam","seed_burst","bell"]:
			audio.play("strike")
	if not defeated:
		vitality_changed.emit()

func on_actor_defeated(actor: Node2D) -> void:
	if actor == player:
		player_defeated.emit()
		return
	enemies.erase(actor)
	enemy_defeated.emit(actor)
	actor.call_deferred("queue_free")
	field.queue_redraw()

func on_body_contact(a: Node2D, b: Node2D) -> void:
	var point := (a.global_position + b.global_position) * 0.5
	fx.burst(point, Color("#f7ebc4"), 0.5)
	power.bump(a,b)
	arts.collide(a,b)
	body_collision.emit()

func set_boss_telegraph(origin_world: Vector2, direction: Vector2, duration: float) -> void:
	telegraph_origin = to_local(origin_world)
	telegraph_direction = direction.normalized()
	telegraph_duration = duration
	telegraph_left = duration
	# Ray to the first rail, computed once when the direction locks.
	var d := telegraph_direction
	var rail := bounds.end * d.sign()
	var x := (rail.x - telegraph_origin.x) / d.x if absf(d.x) > 0.0001 else INF
	var y := (rail.y - telegraph_origin.y) / d.y if absf(d.y) > 0.0001 else INF
	telegraph_length = minf(x, y)
	field.queue_redraw()

func transition_player(done: Callable) -> void:
	if transitioning or not is_instance_valid(player):
		done.call()
		return
	transitioning = true
	volley.disarm()
	for projectile in projectiles:
		projectile.queue_free()
	audio.play("gate")
	gate_phase = 0.0
	fx.flash("portal", Vector2(0,bounds.position.y + 14),205,0,0.55)
	door_open = true
	telegraph_left = 0.0
	player.freeze = true
	player.linear_velocity = Vector2.ZERO
	var destination := Vector2(0, bounds.position.y + 9.0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(player, "position", destination, 0.78).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(player, "scale", Vector2(0.18, 0.18), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void:
		if is_instance_valid(player):
			player.scale = Vector2.ONE
			player.freeze = false
		door_open = false
		transitioning = false
		done.call()
	)
	field.queue_redraw()

func _physics_process(delta: float) -> void:
	bank_ready = maxf(0.0,bank_ready - delta)
	wall_guard = maxf(0.0, wall_guard - delta)
	if visible and not transitioning and not enemies.is_empty():
		last_contact += delta
		resonance.tick(delta)

func _process(delta: float) -> void:
	if not recoil.is_zero_approx():
		layer.offset = framing + recoil
		recoil *= -0.46
		if recoil.length() < 0.1:
			recoil = Vector2.ZERO
			layer.offset = framing
	if door_open:
		gate_phase += delta
		field.queue_redraw()
	if telegraph_left > 0.0:
		telegraph_left = maxf(telegraph_left - delta, 0.0)
		field.queue_redraw()

func _draw_field() -> void:
	field.draw_texture_rect(COURT, Rect2(-352, -352, 704, 704), false)
	field.draw_texture_rect(FLOOR_TILE,Rect2(-312,-312,624,624),false)
	if bounds.end.y < Art.EDGE / 2:
		for y in [-1, 1]:
			field.draw_texture_rect(RAIL, Rect2(-312, y * (bounds.end.y + 55) - 55, 624, 110), false)
	field.draw_texture_rect(DOOR, Rect2(-68, -bounds.end.y - 86, 136, 96), false)
	if door_open:
		var pulse := 1.0 + 0.12 * sin(gate_phase * TAU)
		field.draw_set_transform(Vector2(0, -bounds.end.y - 2), gate_phase * 2.1, Vector2.ONE * pulse)
		field.draw_texture_rect(Art.GLOW, Rect2(-120, -120, 240, 240), false, Art.CYAN)
		field.draw_texture_rect(Art.SHATTER, Rect2(-98, -98, 196, 196), false, Art.CYAN)
		field.draw_set_transform(Vector2(0, -bounds.end.y - 2), -gate_phase * 5)
		field.draw_texture_rect(GATE, Rect2(-73, -73, 146, 146), false)
		field.draw_set_transform(Vector2.ZERO)
	if telegraph_left > 0:
		var progress := 1.0 - telegraph_left / telegraph_duration
		var width := lerpf(54.0, 32.0, progress)
		field.draw_set_transform(telegraph_origin, telegraph_direction.angle())
		field.draw_texture_rect(WARNING, Rect2(0, -width * 0.5, telegraph_length, width), false)
		var spark := telegraph_length * progress
		field.draw_texture_rect(Art.GLOW, Rect2(spark - 29, -16, 58, 32), false, Color("#ffec95"))
		field.draw_set_transform(telegraph_origin, progress * PI)
		field.draw_texture_rect(SIGIL, Rect2(-40, -40, 80, 80), false)
		field.draw_set_transform(Vector2.ZERO)
