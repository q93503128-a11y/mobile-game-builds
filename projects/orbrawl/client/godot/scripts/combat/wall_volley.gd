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
var bonus := 0
var volley_hits := {}
var planted := false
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
	bonus = 0
	volley_hits = {}
	planted = false
	pulse = 0
	visible = false

func install(point: Vector2) -> void:
	if not turret:
		return
	var old := position
	position = point.clamp(arena.bounds.position + Vector2.ONE * 20, arena.bounds.end - Vector2.ONE * 20)
	if planted and arena.arts.has("fort") and old.distance_to(position) > 70:
		arena.arts.fire(old, old.direction_to(position), "fort", 0.18)
	planted = true
	shots = mini(shots + 2, 6)
	cooldown = minf(cooldown, 0.17) if visible else 0.17
	visible = true

func special() -> void:
	pulse = 0.42
	if salvo:
		if bonus <= 6: bonus += 3
		cooldown = minf(cooldown, 0.09)
		visible = planted

func add_charge() -> void:
	charge = mini(charge + 1, CHARGES)

func _physics_process(delta: float) -> void:
	if not arena.visible or arena.transitioning or not is_instance_valid(arena.player) or arena.enemy_count() == 0:
		return
	var hero: Node2D = arena.player
	var power := float(hero.attack_power)
	if charge == CHARGES:
		charge = 0
		var aim := intercept(hero.position, WAVE_SPEED)
		arena.spawn_projectile(hero, aim, WAVE_SPEED, power * 0.26, Art.CYAN, 68.0, hero.position, 17.0 * arena.arts.special_width(), "wave")
		arena.fx.burst(hero.position + aim * float(hero.radius), Art.CYAN, 0.70, aim.angle())
		arena.arts.special()
	pulse = maxf(pulse - delta, 0)
	if not planted or shots + bonus <= 0:
		return
	cooldown -= delta
	var speed: float = 485 * arena.arts.arrow_speed()
	var bolt := intercept(position, speed)
	# Keep three-shot volleys together. A bank used to refill the basic
	# queue faster than it emptied, starving the skill indefinitely.
	var rapid := bonus > 0
	var marker: Vector2 = arena.arts.bell_target() if not rapid else Vector2.INF
	if marker.is_finite() and position.distance_to(marker) > 1:
		bolt = position.direction_to(marker)
	rotation = bolt.angle()
	queue_redraw()
	if cooldown <= 0:
		var kite: bool = not rapid and arena.arts.live("tail") and not arena.arts.live("kite") and not arena.arts.flags.get("wide_bolt",false)
		if kite: arena.arts.flags.wide_bolt = true
		var shot: Node2D = arena.spawn_projectile(hero, bolt, speed, power * 0.105, Art.GOLD, 28.0, position, 12 if kite else 7, "salvo" if rapid else "bolt")
		if rapid:
			# Each group of three keeps its own tally even after the mount moves.
			if bonus % 3 == 0: volley_hits = {"count":0}
			if shot: shot.salvo_group = volley_hits
			bonus -= 1
		else: shots -= 1
		cooldown = 0.10 if rapid and bonus % 3 != 0 else 0.27
		arena.fx.burst(position + bolt * 36, Art.GOLD, 0.52, bolt.angle())
		visible = shots + bonus > 0

func intercept(origin: Vector2, speed: float) -> Vector2:
	var target: RigidBody2D
	for enemy: RigidBody2D in arena.enemies:
		if enemy.is_active and (target == null or origin.distance_squared_to(enemy.position) < origin.distance_squared_to(target.position)):
			target = enemy
	if not target: return Vector2.RIGHT
	var at := target.position
	var extent: Vector2 = arena.bounds.end - Vector2.ONE * float(target.radius)
	for i in 6:
		var lead := target.position + target.linear_velocity * origin.distance_to(at) / speed
		# Fold the predicted point across each rail without steering either body.
		at = extent - ((lead + extent).posmodv(extent * 4) - extent * 2).abs()
	return (at - origin).normalized()

func _draw() -> void:
	var draw_back := clampf(cooldown / 0.27, 0.0, 1.0)
	draw_texture_rect(Art.GLOW, Rect2(-63, -63, 126, 126), false, Color(Art.GOLD, 0.92 - 0.4 * draw_back))
	draw_texture_rect(MOUNT, Rect2(-29, -29, 58, 58), false)
	draw_texture_rect(SHOOTER, Rect2(-26 - 8 * pow(draw_back, 3), -36, 72, 72), false)
