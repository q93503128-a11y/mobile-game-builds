extends Node2D

var orb: Node2D
var arena: Node2D
var weapon_id: String = "sword"
var elapsed: float = 0.0
var angle: float = 0.0
var previous_angle: float = 0.0
var thrust: float = 0.0
var shot_cooldown: float = 0.4
var hit_cooldowns: Dictionary = {}
var reach_scale: float = 1.0
var damage_scale: float = 1.0
var speed_scale: float = 1.0

func configure(source_orb: Node2D, arena_node: Node2D, weapon: String) -> void:
	orb = source_orb
	arena = arena_node
	weapon_id = weapon
	z_index = 1
	previous_angle = angle

func apply_run_skill(skill: Dictionary) -> void:
	reach_scale *= float(skill.get("reach", 1.0))
	damage_scale *= float(skill.get("damage", 1.0))
	speed_scale *= float(skill.get("speed", 1.0))
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(orb) or not bool(orb.get("is_active")) or bool(orb.get("freeze")):
		return
	elapsed += delta
	shot_cooldown -= delta
	for id in hit_cooldowns.keys():
		hit_cooldowns[id] = maxf(float(hit_cooldowns[id]) - delta, 0.0)
		if float(hit_cooldowns[id]) <= 0.0:
			hit_cooldowns.erase(id)
	var target := _nearest_opponent()
	previous_angle = angle
	match weapon_id:
		"sword":
			angle += 4.6 * speed_scale * delta
			rotation = angle
			_check_swept_melee(previous_angle, angle, 82.0 * reach_scale, 5.0, 0.48, 78.0, 1.0)
		"dagger":
			angle += 8.0 * speed_scale * delta
			rotation = angle
			_check_swept_melee(previous_angle, angle, 58.0 * reach_scale, 4.0, 0.25, 52.0, 0.62, true)
		"hammer":
			angle += 2.55 * speed_scale * delta
			rotation = angle
			_check_swept_melee(previous_angle, angle, 88.0 * reach_scale, 9.0, 0.78, 175.0, 1.62)
		"spear":
			if target:
				var aim: Vector2 = (target.global_position - orb.global_position).normalized()
				angle = aim.angle()
				rotation = angle
				thrust = maxf(sin(elapsed * TAU * 0.95), 0.0)
				if thrust > 0.62:
					_check_line_hit(angle, 96.0 * reach_scale * (0.82 + thrust * 0.34), 6.0, 0.62, 94.0, 1.12)
			else:
				thrust = 0.0
		"bow":
			if target:
				angle = (target.global_position - orb.global_position).angle()
				rotation = angle
				if shot_cooldown <= 0.0:
					_fire_arrow(angle, 488.0, 0.95, Color("#ffe7a2"), 48.0)
					shot_cooldown = 1.32 / speed_scale
		_:
			angle += 4.0 * speed_scale * delta
			rotation = angle
	queue_redraw()

func _check_swept_melee(from_angle: float, to_angle: float, reach: float, width: float, cooldown: float, force: float, multiplier: float, dual: bool = false) -> void:
	var delta_angle := to_angle - from_angle
	var samples := clampi(int(ceil(absf(delta_angle) / 0.10)), 1, 16)
	var targets: Array = _opponents()
	for target in targets:
		if not is_instance_valid(target) or not bool(target.get("is_active")):
			continue
		if float(hit_cooldowns.get(target.get_instance_id(), 0.0)) > 0.0:
			continue
		var local_point: Vector2 = orb.to_local(target.global_position)
		var hit := false
		for i in range(samples + 1):
			var current := lerpf(from_angle, to_angle, float(i) / samples)
			if _line_hits(local_point, current, reach, width, float(target.get("radius"))):
				hit = true
			elif dual and _line_hits(local_point, current + PI, reach, width, float(target.get("radius"))):
				hit = true
			if hit:
				var dir: Vector2 = (target.global_position - orb.global_position).normalized()
				var base_damage := float(orb.get("attack_power")) * 0.35 * damage_scale * multiplier
				target.call("take_weapon_hit", base_damage, orb, dir * force, _weapon_tint())
				hit_cooldowns[target.get_instance_id()] = cooldown
				break

func _check_line_hit(target_angle: float, reach: float, width: float, cooldown: float, force: float, multiplier: float) -> void:
	var targets: Array = _opponents()
	for target in targets:
		if not is_instance_valid(target) or not bool(target.get("is_active")):
			continue
		if float(hit_cooldowns.get(target.get_instance_id(), 0.0)) > 0.0:
			continue
		var local_point: Vector2 = orb.to_local(target.global_position)
		if _line_hits(local_point, target_angle, reach, width, float(target.get("radius"))):
			var dir := Vector2.RIGHT.rotated(target_angle)
			var damage := float(orb.get("attack_power")) * 0.35 * damage_scale * multiplier
			target.call("take_weapon_hit", damage, orb, dir * force, _weapon_tint())
			hit_cooldowns[target.get_instance_id()] = cooldown

func _line_hits(point: Vector2, attack_angle: float, reach: float, width: float, target_radius: float) -> bool:
	var dir := Vector2.RIGHT.rotated(attack_angle)
	var start := dir * (float(orb.get("radius")) * 0.66)
	var finish := dir * reach
	var segment := finish - start
	var t := clampf((point - start).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
	return point.distance_to(start + segment * t) <= target_radius + width

func _fire_arrow(direction_angle: float, projectile_speed: float, multiplier: float, tint: Color, force: float) -> void:
	if arena and arena.has_method("spawn_projectile"):
		var direction := Vector2.RIGHT.rotated(direction_angle)
		var damage := float(orb.get("attack_power")) * 0.22 * damage_scale * multiplier
		arena.call("spawn_projectile", orb, direction, projectile_speed, damage, tint, force)

func _opponents() -> Array:
	if arena and arena.has_method("get_opponents"):
		return arena.call("get_opponents", str(orb.get("team")))
	return []

func _nearest_opponent() -> Node2D:
	var nearest: Node2D = null
	var best_distance := INF
	for candidate: Node2D in _opponents():
		if not is_instance_valid(candidate) or not bool(candidate.get("is_active")):
			continue
		var distance := orb.global_position.distance_squared_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = candidate
	return nearest

func _weapon_tint() -> Color:
	match weapon_id:
		"hammer": return Color("#ffd27c")
		"spear": return Color("#b8edfa")
		"bow": return Color("#ffe59c")
		"dagger": return Color("#d7c5ff")
		_: return Color("#e9f5df")

func _draw() -> void:
	if not is_instance_valid(orb):
		return
	match weapon_id:
		"sword": _draw_sword(82.0 * reach_scale, angle)
		"dagger":
			_draw_sword(58.0 * reach_scale, angle, true)
			_draw_sword(58.0 * reach_scale, angle + PI, true)
		"hammer": _draw_hammer(88.0 * reach_scale, angle)
		"spear": _draw_spear(96.0 * reach_scale * (0.82 + thrust * 0.34), angle, thrust)
		"bow": _draw_bow(64.0, angle)

func _draw_sword(reach: float, draw_angle: float, short_blade: bool = false) -> void:
	var dir := Vector2.RIGHT.rotated(draw_angle)
	var start := dir * (float(orb.get("radius")) * 0.56)
	var tip := dir * reach
	var side := dir.orthogonal()
	var blade_width := 8.0 if short_blade else 10.0
	var points := PackedVector2Array([
		start + side * blade_width * 0.45,
		start + dir * 7.0 + side * blade_width,
		tip - dir * 10.0 + side * 3.0,
		tip,
		tip - dir * 10.0 - side * 3.0,
		start + dir * 7.0 - side * blade_width
	])
	draw_line(start - dir * 2.0, start + dir * 14.0, Color("#8b633c"), 7.0)
	draw_line(start + side * 12.0, start - side * 12.0, Color("#e0b866"), 4.0)
	draw_colored_polygon(points, Color("#dfeee8"))
	draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[4], points[5], points[0]]), Color("#fff1c5"), 1.4, true)
	draw_line(start + dir * 12.0, tip - dir * 10.0, Color(1.0, 1.0, 1.0, 0.6), 1.3)

func _draw_hammer(reach: float, draw_angle: float) -> void:
	var dir := Vector2.RIGHT.rotated(draw_angle)
	var start := dir * (float(orb.get("radius")) * 0.56)
	var head := dir * reach
	draw_line(start, head, Color("#704d3c"), 8.0)
	draw_line(start, head, Color("#d0a865"), 3.0)
	var side := dir.orthogonal()
	var pts := PackedVector2Array([head - dir * 13.0 - side * 14.0, head + dir * 9.0 - side * 14.0, head + dir * 14.0 - side * 8.0, head + dir * 14.0 + side * 8.0, head + dir * 9.0 + side * 14.0, head - dir * 13.0 + side * 14.0])
	draw_colored_polygon(pts, Color("#e1b76c"))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[5], pts[0]]), Color("#fff0bf"), 2.0, true)
	draw_line(head - dir * 7.0 - side * 11.0, head - dir * 7.0 + side * 11.0, Color("#fff1c7"), 1.5)

func _draw_spear(reach: float, draw_angle: float, extension: float) -> void:
	var dir := Vector2.RIGHT.rotated(draw_angle)
	var start := dir * (float(orb.get("radius")) * 0.50)
	var tip := dir * reach
	var side := dir.orthogonal()
	draw_line(start, tip - dir * 13.0, Color("#785b47"), 5.0)
	draw_line(start, tip - dir * 13.0, Color("#b9dbe0"), 2.0)
	var points := PackedVector2Array([tip, tip - dir * 17.0 + side * 6.0, tip - dir * 12.0, tip - dir * 17.0 - side * 6.0])
	draw_colored_polygon(points, Color("#ecf5eb") if extension > 0.4 else Color("#c7d8da"))
	draw_line(start + side * 7.0, start - side * 7.0, Color("#d6b777"), 3.0)

func _draw_bow(reach: float, draw_angle: float) -> void:
	var dir := Vector2.RIGHT.rotated(draw_angle)
	var side := dir.orthogonal()
	var center := dir * (float(orb.get("radius")) * 0.62)
	draw_arc(center, reach * 0.43, draw_angle - PI * 0.44, draw_angle + PI * 0.44, 28, Color("#d5a85f"), 5.0)
	draw_line(center + side * reach * 0.30, center - side * reach * 0.30, Color("#f1e5c0"), 1.5)
	draw_line(center + dir * reach * 0.23, center + dir * reach * 0.68, Color("#d6edf0"), 3.0)
