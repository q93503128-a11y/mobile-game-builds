extends Node2D

const Art := preload("res://scripts/combat/duel_art.gd")
const BLAST := preload("res://assets/combat/blast.svg")
const BOLT := preload("res://assets/combat/bolt.svg")
const QUARREL := preload("res://assets/combat/quarrel.svg")
const ARROW := preload("res://assets/combat/arrow.svg")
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
var parryable := false
var previous_position: Vector2
var head: Texture2D

func configure(arena_node: Node2D, source: Node2D, direction: Vector2, speed: float, hit_damage: float, color: Color, force: float = 60.0) -> void:
	arena = arena_node
	owner_orb = source
	var friendly: bool = source.team == "player"
	target_team = "enemy" if friendly else "player"
	head = (BOLT if friendly else BLAST) if radius > 10 else (QUARREL if friendly else ARROW)
	parryable = source.weapon_id == "bow" and not friendly
	velocity = direction.normalized() * speed
	damage = hit_damage
	tint = color
	knockback = force

func _ready() -> void:
	previous_position = global_position
	z_index = 5

func _physics_process(delta: float) -> void:
	if not active or is_queued_for_deletion() or arena.transitioning or not arena.visible:
		return
	previous_position = global_position
	global_position += velocity * delta
	ttl -= delta
	if ttl <= 0.0 or (arena and arena.has_method("outside_playfield") and arena.call("outside_playfield", global_position)):
		queue_free()
		return
	if not arena or not arena.has_method("get_active_orbs"):
		return
	if parryable and arena.player.weapon_rig.can_parry(global_position, radius):
		parryable = false
		target_team = "enemy"
		owner_orb = arena.player
		velocity = -velocity
		ttl = 2.2
		tint = Color("#94faff")
		arena.fx.parry(position)
		arena.audio.play("parry")
		queue_redraw()
		return
	for orb: Node2D in arena.call("get_active_orbs"):
		if not is_instance_valid(orb) or not orb.get("is_active") or str(orb.get("team")) != target_team:
			continue
		if _segment_distance(orb.global_position, previous_position, global_position) <= float(orb.get("radius")) + radius:
			active = false
			orb.take_weapon_hit(damage, owner_orb if is_instance_valid(owner_orb) else null, velocity.normalized() * knockback, tint)
			queue_free()
			return
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, velocity.angle())
	var length := (56.0 if head == ARROW else 66.0) if radius <= 10 else 78.0
	var height := length * head.get_height() / head.get_width()
	var tip := radius - length
	draw_texture_rect(Art.WAKE, Rect2(tip - length, -height * 0.45, length * 1.6, height * 0.9), false, Color(tint, 0.82))
	draw_texture_rect(Art.GLOW, Rect2(-height, -height, height * 2, height * 2), false, Color(tint, 0.66))
	draw_texture_rect(head, Rect2(tip, -height * 0.5, length, height), false, tint if head == ARROW else Color.WHITE)

func _segment_distance(point: Vector2, start: Vector2, finish: Vector2) -> float:
	var segment := finish - start
	var weight := clampf((point - start).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
	return point.distance_to(start + segment * weight)
