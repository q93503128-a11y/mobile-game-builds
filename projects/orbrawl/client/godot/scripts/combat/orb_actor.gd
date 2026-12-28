extends RigidBody2D

var arena: Node2D
var orb_name: String = "공"
var team: String = "enemy"
var weapon_id: String = "sword"
const Art := preload("res://scripts/combat/duel_art.gd")
var portrait: Texture2D
const STREAMER := preload("res://assets/combat/cast/cloth.png")
const HP_FRAME := preload("res://assets/combat/hp.svg")
const HP_FILL := preload("res://assets/combat/blood.svg")
var trail_heading := 0.0
var flutter := 0.0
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
var guard := false
var reverse := false
var heavy := false
var rush := false
var windup := 0.0
var line := Vector2.ZERO
var rush_clock := 2.2
var hit_flash: float = 0.0
var is_active: bool = true

func configure(data: Dictionary, arena_node: Node2D, starting_velocity: Vector2) -> void:
	arena = arena_node
	guard = data.get("guard", false)
	reverse = data.get("reverse", false)
	rush = data.get("rush",false)
	heavy = data.get("elite", false)
	orb_name = str(data.get("name", "공"))
	team = str(data.get("team", "enemy"))
	weapon_id = str(data.get("weapon", "sword"))
	portrait = Art.sprite("cast/" + arena.power.kind if team == "player" else ("sentinel" if guard else Art.face_id(weapon_id)))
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
	trail_heading = last_direction.angle()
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
	# Friendly shots and the charge aura pass behind faces. Hostile shots and
	# damage captions remain in the foreground.
	z_index = 1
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
	# Acceleration is restricted to a rail contact after a lull. No homing forces.
	var limited := clampf(speed, base_speed * 0.95, base_speed * 1.40)
	if arena.last_contact > 2.4 and state.get_contact_count() > 0:
		limited = maxf(limited, base_speed * 1.25)
	if limited != speed:
		state.linear_velocity = last_direction * limited
	if team == "player" and arena.power.kind == "rico" and arena.arts.active_room:
		arena.power.integrate(state,base_speed*1.40)

func _physics_process(delta: float) -> void:
	if rush and is_active and not freeze and not arena.transitioning:
		rush_clock -= delta
		if rush_clock <= 0:
			line = position.direction_to(arena.player.position)
			windup = 0.47
			rush_clock = 3.2
		if windup > 0:
			windup -= delta
			if windup <= 0:
				linear_velocity = line * base_speed * 1.4
	hit_flash = maxf(hit_flash - delta, 0.0)
	if not freeze and is_active:
		flutter += delta * 12
		trail_heading = lerp_angle(trail_heading, last_direction.angle(), 1.0 - exp(-delta * 15))
	queue_redraw()

func _draw() -> void:
	if windup > 0:
		draw_set_transform(Vector2.ZERO,line.angle())
		draw_texture_rect(Art.sprite("aim"),Rect2(0,-20,280,40),false)
		draw_set_transform(Vector2.ZERO)
	var hero := team == "player"
	var tint := Art.CYAN if hero else Color("#ff7580")
	var box := Rect2(-Vector2.ONE * radius, Vector2.ONE * radius * 2)
	draw_texture_rect(Art.GLOW, box.grow(radius * 0.57), false, Color("#080820e0"))
	if not freeze:
		var offset := Vector2(0, radius * 0.48) if hero else Vector2.ZERO
		draw_set_transform(offset, trail_heading + 0.1 * sin(flutter))
		if hero:
			var scarf := Rect2(-radius*2.01,-17,radius*1.92,34+5*cos(flutter))
			if arena.power.knots == 2:
				draw_texture_rect(Art.GLOW,scarf.grow(15),false,Color(arena.power.tint,0.68+0.18*cos(flutter)))
			draw_texture_rect(STREAMER,scarf,false)
		else:
			draw_texture_rect(Art.WAKE, Rect2(-radius * 2.24, -radius * 0.69, radius * 2.1, radius * 1.38), false, Color(weapon_rig.weapon_tint(), 0.4))
		draw_set_transform(Vector2.ZERO)
	if hero:
		var extent := portrait.get_size() * (radius*2.1/maxf(portrait.get_width(),portrait.get_height()))
		extent *= arena.power.stretch
		box = Rect2(-extent/2,extent)
	draw_texture_rect(portrait, Rect2(box.position + Vector2(0, 5), box.size), false, Color("#080a1fad"))
	var light := hit_flash * 6
	draw_texture_rect(portrait, box, false, Color(1 + light, 1 + light, 1 + light, 0.58 if hero and arena.power.status=="slip" else 1.0))
	if guard and not freeze:
		draw_set_transform(Vector2.ZERO, weapon_rig.angle)
		draw_texture_rect(Art.sprite("guard"), Rect2(radius * 0.6, -radius, radius, radius * 2), false)
		draw_set_transform(Vector2.ZERO)
	if not freeze and hp < max_hp and hp > 0:
		var y := -radius - 14 if position.y + radius + 14 > arena.bounds.end.y else radius + 2
		var frame := Rect2(-radius, y, radius * 2, 12)
		draw_texture_rect(HP_FRAME, frame, false)
		var amount := hp / max_hp
		var fill := frame.grow_individual(-4, -3, -4, -3)
		fill.size.x *= amount
		draw_texture_rect_region(HP_FILL, fill, Rect2(Vector2.ZERO, HP_FILL.get_size() * Vector2(amount, 1)), tint)

func take_weapon_hit(amount: float, _source: Node2D, impulse: Vector2, hit_color: Color = Color("#fff0bd"), origin := "") -> void:
	if not is_active or hp <= 0.0 or freeze or get_tree().paused or not arena.visible:
		return
	if team == "player" and not arena.arts.active_room:
		return
	var mitigation := clampf(defense * 0.006, 0.0, 0.32)
	if guard and impulse.dot(Vector2.from_angle(weapon_rig.angle)) < -impulse.length() * 0.54:
		amount *= 0.42
		arena.fx.burst(position - impulse.normalized() * radius, Art.GOLD, 0.9)
	var applied := maxf(amount * (1.0 - mitigation), amount * 0.50)
	var display_hp := ceili(hp)
	if team == "player":
		var reduction: float = arena.power.defend(_source,origin=="ordinary")
		if reduction < 1.0 and arena.power.kind == "rowan" and arena.power.rank>=2: impulse *= 0.35
		applied = arena.arts.defend(applied*reduction, impulse)
	hp = maxf(hp - applied, 0.0)
	if hp <= 0 and team == "player" and arena.arts.revive():
		hp = max_hp * 0.32
		display_hp = ceili(hp)
	hit_flash = 0.12
	if impulse.length() > 0.0 and not freeze:
		apply_central_impulse(impulse)
	queue_redraw()
	arena.hit_feedback(self, impulse.normalized(), hit_color, display_hp - ceili(hp), hp <= 0.0, origin)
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
	var healing := max_hp * fraction
	if team == "player":
		healing = arena.arts.heal(healing)
	hp = minf(hp + healing, max_hp)
	queue_redraw()

func reset_motion(new_position: Vector2, new_velocity: Vector2) -> void:
	freeze = false
	sleeping = false
	position = new_position
	linear_velocity = new_velocity
	last_direction = new_velocity.normalized()
	trail_heading = last_direction.angle()
	angular_velocity = 0.0
	is_active = true

func _on_body_entered(body: Node) -> void:
	if freeze or not is_active:
		return
	if body is StaticBody2D and body in arena.pillars:
		arena.power.interrupt(self)
		arena.fx.burst(position + position.direction_to(body.position) * radius, Art.GOLD, 0.72)
	elif body is StaticBody2D:
		arena.wall_contact(self)
	elif body.is_in_group("orbs") and get_instance_id() < body.get_instance_id():
		arena.on_body_contact(self, body)
