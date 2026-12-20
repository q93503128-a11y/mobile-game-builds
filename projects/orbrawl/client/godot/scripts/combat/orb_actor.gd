extends RigidBody2D

var arena: Node2D
var orb_name: String = "공"
var team: String = "enemy"
var weapon_id: String = "sword"
const Art := preload("res://scripts/combat/duel_art.gd")
var portrait: Texture2D
var trail := PackedVector2Array()
var last_direction := Vector2.RIGHT
var radius: float = 27.0
var max_hp: float = 120.0
var hp: float = 120.0
var attack_power: float = 42.0
var defense: float = 8.0
var base_speed: float = 210.0
var xp_reward: int = 0
var is_boss: bool = false
var spawn_velocity: Vector2 = Vector2.RIGHT * 180.0
var weapon_rig: Node2D
var hit_flash: float = 0.0
var is_active: bool = true

func configure(data: Dictionary, arena_node: Node2D, starting_velocity: Vector2) -> void:
	arena = arena_node
	orb_name = str(data.get("name", "공"))
	team = str(data.get("team", "enemy"))
	weapon_id = str(data.get("weapon", "sword"))
	portrait = Art.sprite("knight" if team == "player" else Art.face_id(weapon_id))
	radius = float(data.get("radius", 27.0))
	max_hp = float(data.get("hp", 120.0))
	hp = max_hp
	attack_power = float(data.get("attack", 42.0))
	defense = float(data.get("defense", 8.0))
	base_speed = float(data.get("speed", 210.0))
	xp_reward = int(data.get("xp", 0))
	is_boss = bool(data.get("boss", false))
	spawn_velocity = starting_velocity
	last_direction = starting_velocity.normalized()
	collision_layer = 1
	collision_mask = 1
	contact_monitor = true
	max_contacts_reported = 8
	continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	can_sleep = false
	gravity_scale = 0.0
	linear_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
	angular_damp = 0.0
	lock_rotation = true
	mass = 1.45 if is_boss else 1.0
	var material := PhysicsMaterial.new()
	material.friction = 0.0
	material.bounce = 1.0
	physics_material_override = material

func _ready() -> void:
	add_to_group("orbs")
	var shape_node := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape_node.shape = circle
	add_child(shape_node)
	linear_velocity = spawn_velocity
	body_entered.connect(_on_body_entered)
	weapon_rig = Node2D.new()
	weapon_rig.name = "WeaponRig"
	weapon_rig.set_script(load("res://scripts/combat/weapon_rig.gd"))
	add_child(weapon_rig)
	weapon_rig.call("configure", self, arena, weapon_id)
	queue_redraw()

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if freeze or not is_active:
		return
	# Only limit extreme post-contact speeds. Between contacts the direction
	# and magnitude stay constant, including on a near-grazing bounce.
	var speed := state.linear_velocity.length()
	if speed > 0.01:
		last_direction = state.linear_velocity / speed
	var limited := clampf(speed, base_speed * 0.95, base_speed * 1.40)
	if limited != speed:
		state.linear_velocity = last_direction * limited

func _physics_process(delta: float) -> void:
	hit_flash = maxf(hit_flash - delta, 0.0)
	if not freeze and is_active:
		trail.append(position)
		if trail.size() > 12:
			trail.remove_at(0)
	queue_redraw()

func _draw() -> void:
	var tint := Art.CYAN if team == "player" else Color("#ff7080")
	if not freeze:
		for i in range(1, trail.size()):
			var weight := float(i) / trail.size()
			draw_line(trail[i-1] - position, trail[i] - position, Color(tint, 0.28 * weight), radius * 1.4 * weight)
	var box := Rect2(-Vector2.ONE * radius, Vector2.ONE * radius * 2)
	draw_texture_rect(portrait, Rect2(box.position + Vector2(0, 7), box.size), false, Color(0.02, 0.03, 0.1, 0.65))
	draw_texture_rect(portrait, box, false, Color.WHITE * (1.0 + hit_flash * 10))
	if hit_flash > 0:
		draw_arc(Vector2.ZERO, radius - 2, 0, TAU, 48, Color.WHITE, 4.0, true)
	if not freeze:
		# The small meter stays inside the collision disc even at the rail.
		var start := Vector2(-radius * 0.54, radius * 0.67)
		draw_line(start, start + Vector2.RIGHT * radius * 1.08, Art.INK, 11)
		draw_line(start, start + Vector2.RIGHT * radius * 1.08 * hp / max_hp, tint, 6)

func take_weapon_hit(amount: float, _source: Node2D, impulse: Vector2, hit_color: Color = Color("#fff0bd")) -> void:
	if not is_active or hp <= 0.0 or freeze or get_tree().paused or not arena.visible:
		return
	var mitigation := clampf(defense * 0.006, 0.0, 0.32)
	var applied := maxf(amount * (1.0 - mitigation), amount * 0.50)
	hp = maxf(hp - applied, 0.0)
	hit_flash = 0.12
	if impulse.length() > 0.0 and not freeze:
		apply_central_impulse(impulse)
	queue_redraw()
	arena.hit_feedback(self, impulse.normalized(), hit_color, applied, hp <= 0.0)
	if hp <= 0.0:
		is_active = false
		if arena and arena.has_method("on_actor_defeated"):
			arena.call("on_actor_defeated", self)

func apply_run_skill(skill: Dictionary) -> void:
	var max_bonus := float(skill.get("max_hp", 0.0))
	if max_bonus > 0.0:
		max_hp *= 1.0 + max_bonus
		if bool(skill.get("full_heal", false)):
			hp = max_hp
		else:
			hp = minf(hp + max_hp * float(skill.get("heal", 0.0)), max_hp)
	if weapon_rig:
		weapon_rig.call("apply_run_skill", skill)
	queue_redraw()

func restore_health_fraction(fraction: float) -> void:
	if not is_active or fraction <= 0.0:
		return
	hp = minf(hp + max_hp * fraction, max_hp)
	queue_redraw()

func reset_motion(new_position: Vector2, new_velocity: Vector2) -> void:
	freeze = false
	sleeping = false
	position = new_position
	linear_velocity = new_velocity
	last_direction = new_velocity.normalized()
	trail.clear()
	angular_velocity = 0.0
	is_active = true

func _on_body_entered(body: Node) -> void:
	if freeze or not is_active:
		return
	if body is StaticBody2D:
		arena.wall_contact(self)
	elif body.is_in_group("orbs") and get_instance_id() < body.get_instance_id():
		arena.on_body_contact(self, body)
