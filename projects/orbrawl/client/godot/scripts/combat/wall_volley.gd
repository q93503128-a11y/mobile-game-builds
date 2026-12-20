extends Node2D
## Fixed wall mount, one per arena. Aiming is sampled once per shot. The
## projectile then follows a straight line and can miss after a collision.
const Art := preload("res://scripts/combat/duel_art.gd")
const MOUNT := preload("res://assets/combat/mount.svg")
const SHOOTER := preload("res://assets/combat/shooter.svg")
const CHARGES := 3
const WAVE_SPEED := 550.0
var arena: Node2D
var charge := 0
var shots := 0
var cooldown := 0.0
var turret := false
var salvo := false
var pulse := 0.0

func start() -> void:
	charge = 0
	turret = false
	salvo = false
	disarm()

func disarm() -> void:
	shots = 0
	pulse = 0
	visible = false

func install(point: Vector2) -> void:
	if not turret:
		return
	position = point.clamp(arena.bounds.position + Vector2.ONE * 20, arena.bounds.end - Vector2.ONE * 20)
	shots += 2
	cooldown = minf(cooldown, 0.17) if visible else 0.17
	visible = true

func add_charge() -> void:
	charge = mini(charge + 1, CHARGES)

func _physics_process(delta: float) -> void:
	if not arena.visible or arena.transitioning or not is_instance_valid(arena.player) or arena.enemy_count() == 0:
		return
	var hero: Node2D = arena.player
	var power := float(hero.attack_power) * float(hero.weapon_rig.damage_scale)
	if charge == CHARGES:
		charge = 0
		var aim := _intercept(hero.position, WAVE_SPEED)
		arena.spawn_projectile(hero, aim, WAVE_SPEED, power * 0.26, Art.CYAN, 68.0, hero.position, 17.0)
		arena.fx.burst(hero.position + aim * float(hero.radius), Art.CYAN, 0.70, aim.angle())
		pulse = 0.42
		if salvo:
			shots += 3
	pulse = maxf(pulse - delta, 0)
	if shots <= 0:
		return
	cooldown -= delta
	var bolt := _intercept(position, 485)
	rotation = bolt.angle()
	queue_redraw()
	if cooldown <= 0:
		arena.spawn_projectile(hero, bolt, 485, power * 0.105, Art.GOLD, 28.0, position)
		shots -= 1
		cooldown = 0.27
		arena.fx.burst(position + bolt * 36, Art.GOLD, 0.52, bolt.angle())
		visible = shots > 0

func _intercept(origin: Vector2, speed: float) -> Vector2:
	var target: RigidBody2D
	for enemy: RigidBody2D in arena.enemies:
		if enemy.is_active and (target == null or origin.distance_squared_to(enemy.position) < origin.distance_squared_to(target.position)):
			target = enemy
	var at := target.position
	var extent := Art.EDGE * 0.5 - float(target.radius)
	for i in 6:
		var lead := target.position + target.linear_velocity * origin.distance_to(at) / speed
		# Fold the predicted point across each rail without steering either body.
		at = Vector2.ONE * extent - ((lead + Vector2.ONE * extent).posmod(extent * 4) - Vector2.ONE * extent * 2).abs()
	return (at - origin).normalized()

func _draw() -> void:
	var draw_back := clampf(cooldown / 0.27, 0.0, 1.0)
	draw_texture_rect(Art.GLOW, Rect2(-63, -63, 126, 126), false, Color(Art.GOLD, 0.92 - 0.4 * draw_back))
	draw_texture_rect(MOUNT, Rect2(-29, -29, 58, 58), false)
	draw_texture_rect(SHOOTER, Rect2(-26 - 8 * pow(draw_back, 3), -36, 72, 72), false)
