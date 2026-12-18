extends Node2D

signal enemy_defeated(enemy: Node2D)
signal player_defeated
signal body_collision
signal arena_changed

var bounds := Rect2(-Vector2(280, 270), Vector2(560, 540))
var player: Node2D
var enemies: Array[Node2D] = []
var projectiles: Array[Node2D] = []
var sparks: Array[Dictionary] = []
var stage_index: int = 1
var door_open: bool = false
var transitioning: bool = false
var telegraph_origin := Vector2.ZERO
var telegraph_direction := Vector2.ZERO
var telegraph_left: float = 0.0

func _ready() -> void:
	z_index = 0
	queue_redraw()

func configure_for_viewport(view_size: Vector2) -> void:
	var side := minf(view_size.x - 58.0, minf(view_size.y * 0.445, 570.0))
	side = maxf(side, 390.0)
	var width := minf(view_size.x - 42.0, side * 1.045)
	position = Vector2(view_size.x * 0.5, view_size.y * 0.50)
	bounds = Rect2(Vector2(-width * 0.5, -side * 0.5), Vector2(width, side))
	_rebuild_walls()
	queue_redraw()

func _rebuild_walls() -> void:
	for child in get_children():
		if child is StaticBody2D:
			child.queue_free()
	var t := 18.0
	_add_wall(Vector2(bounds.position.x + bounds.size.x * 0.5, bounds.position.y - t * 0.5 + 2), Vector2(bounds.size.x + t, t))
	_add_wall(Vector2(bounds.position.x + bounds.size.x * 0.5, bounds.end.y + t * 0.5 - 2), Vector2(bounds.size.x + t, t))
	_add_wall(Vector2(bounds.position.x - t * 0.5 + 2, bounds.position.y + bounds.size.y * 0.5), Vector2(t, bounds.size.y))
	_add_wall(Vector2(bounds.end.x + t * 0.5 - 2, bounds.position.y + bounds.size.y * 0.5), Vector2(t, bounds.size.y))

func _add_wall(center: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	shape_node.shape = shape
	wall.add_child(shape_node)
	add_child(wall)
	wall.position = center

func begin_run(profile: Node) -> Node2D:
	clear_combatants()
	if is_instance_valid(player):
		player.queue_free()
	player = _new_orb({
		"name": "초록의 기사",
		"team": "player",
		"weapon": "sword",
		"hp": profile.max_hp,
		"attack": profile.attack,
		"defense": profile.defense,
		"radius": 29.0,
		"speed": 210.0,
		"color": "#58cbaa"
	}, Vector2(-bounds.size.x * 0.25, bounds.size.y * 0.21), Vector2(0.9, -0.44))
	arena_changed.emit()
	return player

func reset_encounter(specs: Array, next_stage: int) -> void:
	clear_enemies_and_projectiles()
	stage_index = next_stage
	door_open = false
	transitioning = false
	telegraph_left = 0.0
	var player_start := Vector2(-bounds.size.x * 0.25, bounds.size.y * 0.20)
	if is_instance_valid(player):
		var player_dir := Vector2(0.84, -0.54).normalized()
		player.call("reset_motion", player_start, player_dir * float(player.get("base_speed") if player.get("base_speed") != null else 210.0))
	for i in range(specs.size()):
		var spec: Dictionary = specs[i].duplicate(true)
		var is_boss := bool(spec.get("boss", false))
		var x_side := 1.0 if i % 2 == 0 else 0.86
		var y_side := -0.22 if i % 2 == 0 else 0.28
		var start := Vector2(bounds.size.x * 0.25 * x_side, bounds.size.y * y_side)
		if is_boss:
			start = Vector2(bounds.size.x * 0.25, -bounds.size.y * 0.20)
		var direction := (player_start - start).normalized()
		if specs.size() > 1:
			direction = direction.rotated(-0.12 if i == 0 else 0.12)
		var speed := float(spec.get("speed", 190.0))
		var enemy := _new_orb(spec, start, direction * speed)
		enemies.append(enemy)
	arena_changed.emit()
	queue_redraw()

func _new_orb(data: Dictionary, local_position: Vector2, velocity: Vector2) -> Node2D:
	var actor := RigidBody2D.new()
	actor.set_script(load("res://scripts/combat/orb_actor.gd"))
	actor.call("configure", data, self, velocity)
	add_child(actor)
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
	door_open = false
	transitioning = false
	queue_redraw()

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

func spawn_projectile(source: Node2D, direction: Vector2, speed: float, damage: float, tint: Color, force: float) -> void:
	var projectile := Node2D.new()
	projectile.set_script(load("res://scripts/combat/projectile.gd"))
	add_child(projectile)
	projectile.position = to_local(source.global_position) + direction.normalized() * (float(source.get("radius")) + 12.0)
	projectile.call("configure", self, source, direction, speed, damage, tint, force)
	projectiles.append(projectile)

func on_actor_defeated(actor: Node2D) -> void:
	if actor == player:
		player_defeated.emit()
		return
	enemies.erase(actor)
	enemy_defeated.emit(actor)
	actor.call_deferred("queue_free")
	queue_redraw()

func on_body_contact(a: Node2D, b: Node2D) -> void:
	var point := (a.global_position + b.global_position) * 0.5
	show_hit_spark(point, Color("#9fe9dd"), 0.35)
	body_collision.emit()

func show_hit_spark(world_position: Vector2, tint: Color, power: float = 1.0) -> void:
	sparks.append({"position": to_local(world_position), "time": 0.18, "duration": 0.18, "color": tint, "power": power})
	queue_redraw()

func set_boss_telegraph(origin_world: Vector2, direction: Vector2, duration: float) -> void:
	telegraph_origin = to_local(origin_world)
	telegraph_direction = direction.normalized()
	telegraph_left = duration
	queue_redraw()

func outside_playfield(world_position: Vector2) -> bool:
	var point := to_local(world_position)
	return not bounds.grow(90.0).has_point(point)

func transition_player(done: Callable) -> void:
	if transitioning or not is_instance_valid(player):
		done.call()
		return
	transitioning = true
	door_open = true
	telegraph_left = 0.0
	player.freeze = true
	player.linear_velocity = Vector2.ZERO
	var destination := Vector2(0, bounds.position.y + 20.0)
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
	queue_redraw()

func _process(delta: float) -> void:
	var dirty := false
	for i in range(sparks.size() - 1, -1, -1):
		sparks[i]["time"] = float(sparks[i]["time"]) - delta
		if float(sparks[i]["time"]) <= 0.0:
			sparks.remove_at(i)
		dirty = true
	if telegraph_left > 0.0:
		telegraph_left = maxf(telegraph_left - delta, 0.0)
		dirty = true
	if dirty:
		queue_redraw()

func _draw() -> void:
	var outer := bounds.grow(14.0)
	draw_rect(outer, Color(0.015, 0.055, 0.10, 0.82), true)
	draw_rect(bounds.grow(10.0), Color("#112f49"), true)
	draw_rect(bounds.grow(7.0), Color("#ad9565"), true)
	draw_rect(bounds.grow(4.0), Color("#72b89e"), true)
	draw_rect(bounds.grow(1.0), Color("#1b5266"), true)
	draw_rect(bounds, Color("#285f68"), true)
	var bands := 42
	for i in range(bands):
		var y := bounds.position.y + bounds.size.y * float(i) / bands
		var h := bounds.size.y / bands + 1
		var mix := float(i) / maxf(float(bands - 1), 1.0)
		draw_rect(Rect2(bounds.position.x + 8, y, bounds.size.x - 16, h), Color("#4e9387").lerp(Color("#164b60"), mix), true)
	draw_circle(Vector2(0, 0), minf(bounds.size.x, bounds.size.y) * 0.34, Color(0.63, 0.93, 0.76, 0.035))
	draw_circle(Vector2(0, 0), minf(bounds.size.x, bounds.size.y) * 0.21, Color(0.80, 0.96, 0.74, 0.035))
	for row in range(13):
		var y := bounds.position.y + 22.0 + float(row) * (bounds.size.y - 44.0) / 12.0
		draw_line(Vector2(bounds.position.x + 10, y), Vector2(bounds.end.x - 10, y), Color(0.91, 1.0, 0.83, 0.026), 1.0)
	for col in range(1, 8):
		var x := bounds.position.x + bounds.size.x * float(col) / 8.0
		draw_line(Vector2(x, bounds.position.y + 10), Vector2(x, bounds.end.y - 10), Color(0.91, 1.0, 0.83, 0.024), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.78))
	for i in range(5):
		var radius := 58.0 + float(i) * 48.0
		draw_arc(Vector2(0, 0), radius, 0.0, TAU, 88, Color(0.80, 0.97, 0.84, 0.25 - float(i) * 0.035), 1.8)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(bounds.grow(-8), Color(0.76, 0.96, 0.81, 0.78), false, 2.0)
	draw_rect(bounds.grow(-14), Color(0.90, 0.77, 0.50, 0.25), false, 1.0)
	_draw_arena_corners()
	draw_rect(bounds, Color("#a5eed2"), false, 3.0)
	draw_rect(bounds.grow(4.0), Color(0.24, 0.88, 0.77, 0.19), false, 4.0)
	_draw_gate()
	if telegraph_left > 0.0:
		var finish := telegraph_origin + telegraph_direction * maxf(bounds.size.x, bounds.size.y) * 0.78
		draw_line(telegraph_origin, finish, Color(1.0, 0.45, 0.52, 0.14), 30.0)
		draw_line(telegraph_origin, finish, Color(1.0, 0.70, 0.69, 0.8), 2.0)
		draw_circle(telegraph_origin, 12.0 + 10.0 * (1.0 - telegraph_left), Color(1.0, 0.54, 0.61, 0.46))
	for spark in sparks:
		var p: Vector2 = spark["position"]
		var amount := float(spark["power"])
		var fraction := clampf(float(spark["time"]) / float(spark["duration"]), 0.0, 1.0)
		var radius := 8.0 + (1.0 - fraction) * 22.0 * amount
		draw_arc(p, radius, 0, TAU, 32, Color(spark["color"], fraction), 2.4)
		for i in range(6):
			var angle := TAU * float(i) / 6.0
			draw_line(p + Vector2.RIGHT.rotated(angle) * (radius * 0.55), p + Vector2.RIGHT.rotated(angle) * (radius + 7.0 * fraction), Color(spark["color"], fraction), 2.0)

func _draw_arena_corners() -> void:
	var inset := 20.0
	var arm := 32.0
	var corners := [
		{"point": bounds.position + Vector2(inset, inset), "x": 1.0, "y": 1.0},
		{"point": Vector2(bounds.end.x - inset, bounds.position.y + inset), "x": -1.0, "y": 1.0},
		{"point": bounds.end - Vector2(inset, inset), "x": -1.0, "y": -1.0},
		{"point": Vector2(bounds.position.x + inset, bounds.end.y - inset), "x": 1.0, "y": -1.0}
	]
	for corner: Dictionary in corners:
		var point: Vector2 = corner.point
		var x_dir := float(corner.x)
		var y_dir := float(corner.y)
		var elbow := point + Vector2(x_dir * arm, 0)
		var elbow_y := point + Vector2(0, y_dir * arm)
		draw_line(point, elbow, Color(0.91, 0.77, 0.51, 0.50), 2.0)
		draw_line(point, elbow_y, Color(0.91, 0.77, 0.51, 0.50), 2.0)
		draw_circle(point, 4.0, Color("#e5c47c"))
		draw_circle(point, 1.6, Color("#fff0bd"))

func _draw_gate() -> void:
	var gate_center := Vector2(0, bounds.position.y + 5)
	var half_width := 42.0
	var top := bounds.position.y + 16
	var bottom := bounds.position.y + 68
	draw_rect(Rect2(-half_width - 3, top - 2, 18, bottom - top + 5), Color("#133d51"), true)
	draw_rect(Rect2(half_width - 15, top - 2, 18, bottom - top + 5), Color("#133d51"), true)
	draw_rect(Rect2(-half_width - 1, top, 4, bottom - top), Color("#d0b06b"), true)
	draw_rect(Rect2(half_width - 3, top, 4, bottom - top), Color("#d0b06b"), true)
	draw_arc(gate_center + Vector2(0, 8), half_width + 2, PI, TAU, 40, Color("#b6dfb8"), 6.0)
	draw_arc(gate_center + Vector2(0, 8), half_width - 5, PI, TAU, 40, Color("#2c6874"), 2.0)
	var crest := PackedVector2Array([Vector2(0, top - 13), Vector2(8, top - 5), Vector2(0, top + 3), Vector2(-8, top - 5)])
	draw_colored_polygon(crest, Color("#e8c879"))
	if door_open:
		draw_rect(Rect2(-half_width + 6, top + 10, half_width * 2.0 - 12, bottom - top - 10), Color(0.42, 0.92, 0.80, 0.26), true)
		for i in range(5):
			var x := lerpf(-half_width + 10, half_width - 10, float(i) / 4.0)
			draw_line(Vector2(x, bottom - 4), gate_center + Vector2(0, 5), Color(0.75, 1.0, 0.87, 0.46), 1.5)
		draw_circle(gate_center + Vector2(0, 22), 18, Color(0.70, 1.0, 0.84, 0.22))
