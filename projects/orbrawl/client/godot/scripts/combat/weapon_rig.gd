extends Node2D

var orb: Node2D
var arena: Node2D
var weapon_id: String = "sword"
var elapsed: float = 0.0
var angle: float = 0.0
const Art := preload("res://scripts/combat/duel_art.gd")
const SWING := preload("res://assets/combat/swing.svg")
var texture: Texture2D
var reach := 0.0
var dual := false
var echo := false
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
	var hero: bool = orb.team == "player"
	angle = -3.78 if hero else 1.1
	var key := weapon
	if weapon == "dagger" or (not hero and weapon == "sword"):
		key = "fang"
	texture = Art.sprite(key)
	dual = weapon == "dagger"

func apply_run_skill(skill: Dictionary) -> void:
	dual = dual or skill.id == "twin"
	echo = echo or skill.id == "echo"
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
	var previous := angle
	match weapon_id:
		"sword", "dagger":
			var dagger := weapon_id == "dagger"
			angle += (8.0 if dagger else 4.6) * speed_scale * delta
			reach = (91.0 if dagger else (147.0 if orb.team == "player" else 127.0)) * reach_scale
			_swing(previous, 0.25 if dagger else 0.48, 52.0 if dagger else 78.0, 0.62 if dagger else 1.0)
		"hammer":
			angle += 2.55 * speed_scale * delta
			reach = 159.0 * reach_scale
			_swing(previous, 0.78, 175.0, 1.62)
		"spear", "bow":
			var target := _nearest_opponent()
			if target:
				angle = (target.global_position - orb.global_position).angle()
				if weapon_id == "spear":
					thrust = maxf(sin(elapsed * TAU * 0.95), 0.0)
					reach = (91.0 + thrust * 75.0) * reach_scale
					if thrust > 0.62:
						_swing(angle, 0.62, 94.0, 1.12)
				else:
					reach = 97.0
					if shot_cooldown <= 0.0:
						var damage := float(orb.attack_power) * 0.22 * damage_scale * 0.95
						arena.spawn_projectile(orb, Vector2.from_angle(angle), 488.0, damage, weapon_tint(), 48.0)
						shot_cooldown = 1.32 / speed_scale
	rotation = angle
	queue_redraw()

func _swing(previous: float, cooldown: float, force: float, strength: float) -> void:
	var samples := clampi(ceili(absf(angle - previous) / 0.07), 1, 16)
	for target: Node2D in _opponents():
		if not target.is_active or hit_cooldowns.has(target.get_instance_id()):
			continue
		var point := orb.to_local(target.global_position)
		for i in range(samples + 1):
			var heading := lerpf(previous, angle, float(i) / samples)
			if _touches(point, heading, target.radius) or (dual and _touches(point, heading + PI, target.radius)):
				hit_cooldowns[target.get_instance_id()] = cooldown
				var damage := float(orb.attack_power) * 0.35 * damage_scale * strength
				target.take_weapon_hit(damage, orb, point.normalized() * force, weapon_tint())
				if echo:
					arena.charge_blade()
				break

func _grip() -> float:
	return float(orb.radius) * 0.68

func _touches(point: Vector2, heading: float, radius: float) -> bool:
	# Same local space as the sprite. The hammer head is much wider than its shaft.
	var p := point.rotated(-heading)
	var grip := _grip()
	var width := 6.0 if weapon_id == "spear" else (5.0 if weapon_id == "hammer" else 9.0)
	if weapon_id == "hammer":
		var length := reach - grip
		var head := Rect2(grip + length * 0.6, -length * 0.24, length * 0.34, length * 0.48)
		if p.distance_to(p.clamp(head.position, head.end)) <= radius:
			return true
	var nearest := Vector2(clampf(p.x, grip, reach - width), 0)
	return p.distance_to(nearest) <= radius + width

func can_parry(at: Vector2, arrow_radius: float) -> bool:
	if weapon_id != "sword" or orb.freeze or not orb.is_active:
		return false
	var local := orb.to_local(at)
	# A catch outside the disc is a parry. Never undo a body hit.
	if local.length() <= orb.radius + arrow_radius:
		return false
	return _touches(local, angle, arrow_radius) or (dual and _touches(local, angle + PI, arrow_radius))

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

func weapon_tint() -> Color:
	if orb.team == "player":
		return Art.CYAN
	match weapon_id:
		"hammer": return Color("#f5a4ff")
		"spear": return Color("#ffb34e")
		"bow": return Color("#ceff75")
		_: return Color("#ff6978")

func _draw() -> void:
	if not texture or reach <= 0 or orb.freeze:
		return
	var start := _grip()
	var length := reach - start
	var height := length * texture.get_height() / texture.get_width()
	var box := Rect2(start, -height * 0.5, length, height)
	var tint := weapon_tint()
	var rotating := weapon_id == "sword" or weapon_id == "hammer" or weapon_id == "dagger"
	for side in (2 if dual else 1):
		draw_set_transform(Vector2.ZERO, PI * side)
		if rotating:
			# Draw a curved brush mark ending at the blade tip. Brightness
			# reflects the real number of wall charges, never extra reach.
			var power := 0.0
			if orb.team == "player":
				power = float(arena.volley.charge) / arena.volley.CHARGES
			var extent := reach * 1.19
			var sweep := Rect2(0, -extent, extent, extent)
			draw_texture_rect(SWING, sweep, false, Color(tint, 0.56 + 0.43 * power))
			var halo := 20.0 + power * 28
			draw_texture_rect(Art.GLOW, Rect2(reach - halo - 7, -halo, halo * 2, halo * 2), false, Color(tint, 0.54 + power * 0.5))
		elif weapon_id == "spear" and thrust > 0.3:
			draw_texture_rect(Art.WAKE, Rect2(start, -24, length, 48), false, Color(tint, thrust * 0.75))
		elif weapon_id == "bow" and shot_cooldown < 0.32:
			var windup := 1.0 - shot_cooldown / 0.32
			draw_texture_rect(Art.WAKE, Rect2(reach + 130, 13, -162, -26), false, Color(tint, windup * 0.75))
			draw_texture_rect(Art.GLOW, Rect2(reach - 36, -36, 72, 72), false, Color(tint, windup))
		draw_texture_rect(texture, box, false)
		if echo:
			draw_texture_rect(Art.GLOW, Rect2(reach - 46, -18, 36, 36), false, Color("#ffffc7cc"))
