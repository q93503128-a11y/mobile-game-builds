extends Node2D

var arena: Node2D
var owner_orb: Node2D
var target_team: String = "enemy"
var velocity: Vector2 = Vector2.RIGHT * 420.0
var damage: float = 10.0
var radius: float = 7.0
var knockback: float = 65.0
var tint: Color = Color("#b9f5dd")
var ttl: float = 2.2
var active: bool = true
var previous_position: Vector2

func configure(arena_node: Node2D, source: Node2D, direction: Vector2, speed: float, hit_damage: float, color: Color, force: float = 60.0) -> void:
	arena = arena_node
	owner_orb = source
	target_team = "enemy" if str(source.get("team")) == "player" else "player"
	velocity = direction.normalized() * speed
	damage = hit_damage
	tint = color
	knockback = force

func _ready() -> void:
	previous_position = global_position
	z_index = 5

func _physics_process(delta: float) -> void:
	if not active:
		return
	previous_position = global_position
	global_position += velocity * delta
	ttl -= delta
	if ttl <= 0.0 or (arena and arena.has_method("outside_playfield") and arena.call("outside_playfield", global_position)):
		queue_free()
		return
	if not arena or not arena.has_method("get_active_orbs"):
		return
	for orb: Node2D in arena.call("get_active_orbs"):
		if not is_instance_valid(orb) or not orb.get("is_active") or str(orb.get("team")) != target_team:
			continue
		if _segment_distance(orb.global_position, previous_position, global_position) <= float(orb.get("radius")) + radius:
			active = false
			orb.call("take_weapon_hit", damage, owner_orb, velocity.normalized() * knockback, tint)
			if arena.has_method("show_hit_spark"):
				arena.call("show_hit_spark", global_position, tint, 0.75)
			queue_free()
			return
	queue_redraw()

func _draw() -> void:
	var length := 23.0 if radius < 9.0 else 34.0
	var dir := velocity.normalized() if velocity.length_squared() > 0.1 else Vector2.RIGHT
	draw_line(-dir * length * 0.5, dir * length * 0.5, Color(tint, 0.45), 7.0)
	draw_line(-dir * length * 0.5, dir * length * 0.5, tint, 2.5)
	draw_circle(Vector2.ZERO, radius * 0.55, Color.WHITE)

func _segment_distance(point: Vector2, start: Vector2, finish: Vector2) -> float:
	var segment := finish - start
	var weight := clampf((point - start).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
	return point.distance_to(start + segment * weight)
