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
# Counterfactual width for feedback only. The real collision still uses radius.
var plain_radius := 0.0
var wind := 0
var knockback: float = 65.0
var tint: Color = Color("#b9f5dd")
var ttl: float = 2.2
var active: bool = true
var parryable := false
var previous_position: Vector2
var head: Texture2D
var kind := ""
var bounces := 0
var pierced := {}
var salvo_group := {}
var volley_id := 0
var ordinary := false
var grown := false
var origin: Vector2

func configure(arena_node: Node2D, source: Node2D, direction: Vector2, speed: float, hit_damage: float, color: Color, force: float = 60.0) -> void:
	arena = arena_node
	owner_orb = source
	var friendly: bool = source.team == "player"
	target_team = "enemy" if friendly else "player"
	head = (BOLT if friendly else BLAST) if radius > 10 else (QUARREL if friendly else ARROW)
	parryable = source.weapon_id == "bow" and not friendly
	ordinary = parryable and not source.is_boss and not source.rush
	origin = position
	match kind:
		"wave": head = Art.sprite("moonwake")
		"ghost": head = Art.sprite("lantern_flight")
		"seed": head = Art.sprite("seed")
		"bird": head = Art.sprite("courier")
		"petal": head = Art.sprite("petal")
		"tip": head = Art.sprite("fin")
		"ink": head = Art.sprite("echo")
		"bank": head = source.weapon_rig.texture
		"arrow","feather":
			head = Art.sprite("plumeshot" if kind == "feather" else "heartwood")
			wind = arena.arts.copies("wind")
		"side","kick": head = ARROW
	if kind == "comet": energize()
	velocity = direction.normalized() * speed
	damage = hit_damage
	tint = color
	knockback = force

func energize() -> void:
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = glow
	head = Art.sprite("burst/comet")

func _ready() -> void:
	previous_position = global_position
	z_index = 5 if target_team=="player" else 0

func _physics_process(delta: float) -> void:
	if not active or is_queued_for_deletion() or arena.transitioning or not arena.visible:
		return
	previous_position = global_position
	global_position += velocity * delta
	ttl -= delta
	if target_team == "enemy" and arena.arts.interact(self):
		queue_free()
		return
	if ttl <= 0.0:
		queue_free()
		return
	if not arena or not arena.has_method("get_active_orbs"):
		return
	if parryable and arena.player.weapon_rig.can_parry(global_position, radius):
		parryable = false
		target_team = "enemy"
		z_index = 0
		kind = "parry"
		owner_orb = arena.player
		velocity = -velocity
		ttl = 2.2
		tint = Color("#94faff")
		arena.fx.parry(position)
		arena.audio.play("parry")
		queue_redraw()
		return
	for orb: Node2D in arena.get_active_orbs():
		if kind == "bird" or orb.team != target_team or pierced.has(orb.get_instance_id()):
			continue
		var gap := _segment_distance(orb.position, previous_position, position)
		if gap <= float(orb.radius) + radius:
			# A direct shot also reaches the front of the target sooner.
			# Announce only lateral grazes beyond the unmodified arrow width.
			if plain_radius > 0 and radius > plain_radius:
				var offset := absf(velocity.normalized().cross(orb.position-position))
				if offset > float(orb.radius) + plain_radius:
					arena.resonance.show_gear(arena.arts,"eye","넓은 화살촉으로 가장자리 적중")
			pierced[orb.get_instance_id()] = true
			if target_team == "enemy":
				if arena.arts.projectile_hit(self, orb):
					continue
			else:
				orb.take_weapon_hit(damage, owner_orb if is_instance_valid(owner_orb) else null, velocity.normalized() * knockback, tint, "ordinary" if ordinary else "")
			active = false
			queue_free()
			return
	if not arena.bounds.has_point(position):
		if target_team != "enemy" or not arena.arts.projectile_wall(self):
			queue_free()
			return
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, velocity.angle())
	if kind in ["arrow","feather"]:
		var extra := kind == "feather"
		var height := maxf(27, radius*2.1)
		var length := (81.0 if extra else 62.0) + radius*1.15
		var tail := length * (0.95 + 0.38*wind)
		var hue := Color("#79ffff") if extra else Color("#ffe065")
		draw_texture_rect(Art.sprite("slipstream"),Rect2(radius-length*0.47-tail,-height*0.46,tail,height*0.92),false,hue)
		draw_texture_rect(head,Rect2(radius-length,-height/2,length,height),false)
		return
	if kind == "tip":
		var width := maxf(46,radius*3.25)
		var span := width*2.2
		draw_texture_rect(Art.sprite("tide"),Rect2(radius-span*2.1,-width*0.72,span*1.86,width*1.44),false)
		draw_texture_rect(head,Rect2(radius-span,-width/2,span,width),false)
		return
	if kind in ["seed","petal","bird"]:
		_draw_floral()
		return
	if kind == "wave":
		var span := 104.0 * radius / 17.0
		# Keep the crescent's bright nose at the collision point and
		# its streamers behind the moving projectile on both passes.
		var hue := Color(1.0,0.74,1.0) if bounces else Color.WHITE
		draw_texture_rect(head,Rect2(radius-span,-span*0.375,span,span*0.75),false,hue)
		return
	if kind == "ghost":
		draw_texture_rect(head,Rect2(radius-88,-27.5,88,55),false)
		return
	if kind == "comet" or (kind == "needle" and grown):
		var span := 162 if kind == "comet" else 110
		draw_texture_rect(head,Rect2(radius - span,-span * 0.5,span,span),false)
		return
	var length := (56.0 if head == ARROW else 66.0) if radius <= 10 else 78.0
	var height := length * head.get_height() / head.get_width()
	var tip := radius - length
	draw_texture_rect(Art.WAKE, Rect2(tip - length, -height * 0.45, length * 1.6, height * 0.9), false, Color(tint, 0.82))
	draw_texture_rect(Art.GLOW, Rect2(-height, -height, height * 2, height * 2), false, Color(tint, 0.66))
	draw_texture_rect(head, Rect2(tip, -height * 0.5, length, height), false, tint if head == ARROW or kind == "bank" else Color.WHITE)

func _segment_distance(point: Vector2, start: Vector2, finish: Vector2) -> float:
	var segment := finish - start
	var weight := clampf((point - start).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
	return point.distance_to(start + segment * weight)

func _draw_floral() -> void:
	if kind == "bird":
		# Mirror across the flight axis so the belly stays below the wing.
		var mirror := Vector2(1,-1 if velocity.x < 0 else 1)
		var heading := velocity.angle()
		draw_set_transform(Vector2.ZERO,heading,mirror)
		draw_texture_rect(head,Rect2(radius-96,-28,96,56),false)
		var shoulder := (Vector2(radius-43,4)*mirror).rotated(heading)
		var flap := 0.12 + sin(ttl*29)*0.69
		draw_set_transform(shoulder,heading+mirror.y*flap,mirror)
		draw_texture_rect(Art.sprite("flightwing"),Rect2(-48,-40,52,46),false)
		return
	var petal := kind == "petal"
	var span := 41.0 if petal else radius*3.8
	var height := span * (0.58 if petal else 0.73)
	var hue := Art.GOLD if grown else Color("#ff7398")
	draw_texture_rect(Art.sprite("slipstream"),Rect2(radius-span*1.92,-height/2,span*1.54,height),false,hue)
	if grown:
		var size := span*1.65
		draw_set_transform(Vector2.ZERO,ttl*6)
		draw_texture_rect(Art.sprite("pinflare"),Rect2(-size/2,-size/2,size,size),false)
		draw_set_transform(Vector2.ZERO,velocity.angle())
	draw_texture_rect(head,Rect2(radius-span,-height/2,span,height),false)
