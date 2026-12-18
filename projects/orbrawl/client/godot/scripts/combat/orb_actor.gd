extends RigidBody2D

var arena: Node2D
var orb_name: String = "공"
var team: String = "enemy"
var weapon_id: String = "sword"
var orb_color: Color = Color("#d9879e")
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
	orb_color = Color(str(data.get("color", "#d9879e")))
	radius = float(data.get("radius", 27.0))
	max_hp = float(data.get("hp", 120.0))
	hp = max_hp
	attack_power = float(data.get("attack", 42.0))
	defense = float(data.get("defense", 8.0))
	base_speed = float(data.get("speed", 210.0))
	xp_reward = int(data.get("xp", 0))
	is_boss = bool(data.get("boss", false))
	spawn_velocity = starting_velocity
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

func _process(delta: float) -> void:
	if hit_flash > 0.0:
		hit_flash = maxf(hit_flash - delta, 0.0)
		queue_redraw()

func _draw() -> void:
	var base := Color("#f3bf6d") if is_boss else orb_color
	if team == "player":
		base = Color("#58cbaa")
	var ring := Color("#ffdc9b") if is_boss else Color("#9bf0d4") if team == "player" else Color("#ffc2d1")
	var r := radius
	draw_circle(Vector2(2, 6), r + 5, Color(0.01, 0.04, 0.09, 0.39))
	draw_circle(Vector2.ZERO, r + 4, Color(0.92, 0.98, 0.88, 0.20))
	draw_circle(Vector2.ZERO, r + 2, ring)
	draw_circle(Vector2.ZERO, r, base.darkened(0.30))
	for i in range(11, 0, -1):
		var fraction := float(i) / 11.0
		var tint := base.darkened(0.15).lerp(base.lightened(0.26), 1.0 - fraction)
		draw_circle(Vector2(-r * 0.10, r * 0.07), r * fraction * 0.94, tint)
	draw_arc(Vector2.ZERO, r * 0.83, 3.28, 5.92, 44, base.darkened(0.34), 2.0)
	draw_arc(Vector2(-r * 0.14, -r * 0.20), r * 0.58, 3.45, 5.42, 36, Color(1.0, 1.0, 0.92, 0.24), 1.5)
	draw_circle(Vector2(-r * 0.35, -r * 0.43), r * 0.12, Color(1.0, 1.0, 0.92, 0.84))
	draw_circle(Vector2(-r * 0.12, -r * 0.51), r * 0.045, Color(1.0, 1.0, 0.97, 0.55))
	var eye_y := -r * 0.055
	for side in [-1.0, 1.0]:
		var eye := Vector2(side * r * 0.25, eye_y)
		draw_circle(eye, r * 0.082, Color("#173750"))
		draw_circle(eye + Vector2(-r * 0.025, -r * 0.03), r * 0.027, Color(1.0, 1.0, 1.0, 0.82))
	draw_arc(Vector2(0, r * 0.15), r * 0.19, 0.18, PI - 0.18, 20, Color("#254b5d"), 1.8)
	var crest := PackedVector2Array([
		Vector2(0, -r * 0.78), Vector2(r * 0.12, -r * 0.63),
		Vector2(0, -r * 0.49), Vector2(-r * 0.12, -r * 0.63)
	])
	if team == "player" or is_boss:
		draw_colored_polygon(crest, Color("#ffe19a") if is_boss else Color("#f4d184"))
		draw_line(Vector2(0, -r * 0.72), Vector2(0, -r * 0.56), Color("#fff5cb"), 1.2)
	if is_boss:
		for side in [-1.0, 1.0]:
			var horn := PackedVector2Array([
				Vector2(side * r * 0.53, -r * 0.45),
				Vector2(side * r * 0.84, -r * 1.08),
				Vector2(side * r * 0.19, -r * 0.77)
			])
			draw_colored_polygon(horn, Color("#b85d5b"))
			draw_polyline(PackedVector2Array([horn[0], horn[1], horn[2]]), Color("#ffd990"), 1.5, true)
	var bar_width := r * 2.1
	var bar_y := -r - 13.0
	draw_rect(Rect2(-bar_width * 0.5 - 1, bar_y - 1, bar_width + 2, 7.5), Color("#081a2b"))
	draw_rect(Rect2(-bar_width * 0.5, bar_y, bar_width, 5.5), Color("#30485a"))
	draw_rect(Rect2(-bar_width * 0.5 + 1, bar_y + 1, (bar_width - 2) * clampf(hp / maxf(max_hp, 1.0), 0.0, 1.0), 3.5), Color("#70e9b4") if team == "player" else Color("#ff718b"))
	if is_boss:
		draw_arc(Vector2.ZERO, r + 8, -PI * 0.8, PI * 0.8, 44, Color(1.0, 0.75, 0.37, 0.88), 2.2)

func take_weapon_hit(amount: float, source: Node2D, impulse: Vector2, hit_color: Color = Color("#fff0bd")) -> void:
	if not is_active or hp <= 0.0:
		return
	var mitigation := clampf(defense * 0.006, 0.0, 0.32)
	var applied := maxf(amount * (1.0 - mitigation), amount * 0.50)
	hp = maxf(hp - applied, 0.0)
	hit_flash = 0.12
	if impulse.length() > 0.0 and not freeze:
		apply_central_impulse(impulse)
	queue_redraw()
	if arena and arena.has_method("show_hit_spark"):
		arena.call("show_hit_spark", global_position, hit_color, 1.0 if is_boss else 0.7)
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
	angular_velocity = 0.0
	is_active = true

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("orbs") and arena and arena.has_method("on_body_contact"):
		arena.call("on_body_contact", self, body)
