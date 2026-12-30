extends Node2D

var orb: Node2D
var arena: Node2D
var weapon_id: String = "sword"
const SPIN := {"hammer":2.55,"sword":4.6,"dagger":8.0}
var elapsed: float = 0.0
var since_hammer := 0.0
var recovery := 0.0
var angle: float = 0.0
const Art := preload("res://scripts/combat/duel_art.gd")
const SWING := preload("res://assets/combat/swing.svg")
var texture: Texture2D
var reach := 0.0
var cycle := 0.0
var back := false
var loaded := false
var boost := false
var shot_count := 0
var tip_in_flight := false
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
	if hero:
		key = arena.arts.Armory.weapon_art(arena.arts.weapon_item)
	elif weapon == "sword":
		key = "fang"
	texture = Art.sprite(key)
	dual = weapon == "dagger"

func begin_room() -> void:
	hit_cooldowns.clear()
	since_hammer = 0.0
	recovery = 0.0
	shot_cooldown = 0.35
	cycle = 0
	shot_count = 0
	tip_in_flight = false
	back = false
	boost = false
	loaded = false
	angle = -3.78 + randf_range(-0.18, 0.18)

func face_crossing(offset: Vector2, closing: Vector2) -> void:
	if not SPIN.has(weapon_id): return
	var distance := 105.0 if weapon_id=="dagger" else 137.0
	var time := (offset.length()-distance)/closing.length()
	angle = (offset+closing*time).angle()-time*float(SPIN[weapon_id])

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
	var rate: float = arena.power.haste() if orb.team=="player" else 1.0
	shot_cooldown -= delta*rate
	for id in hit_cooldowns.keys():
		hit_cooldowns[id] = maxf(float(hit_cooldowns[id]) - delta, 0.0)
		if float(hit_cooldowns[id]) <= 0.0:
			hit_cooldowns.erase(id)
	var hero: bool = orb.team == "player"
	var previous := angle
	var arts = arena.arts
	var speed := speed_scale * (rate if weapon_id not in ["bow","staff"] else 1.0) * (float(arts.tempo) if hero else 1.0)
	var dir := -1 if orb.reverse else 1
	match weapon_id:
		"sword","dagger","hammer":
			var dagger := weapon_id == "dagger"
			var hammer := weapon_id == "hammer"
			var step := float(SPIN[weapon_id]) * speed * delta
			if hero and hammer:
				since_hammer += delta
				recovery = maxf(0.0,recovery - delta)
				step *= hammer_tempo()
			if orb.is_boss and orb.hp < orb.max_hp * 0.5:
				step *= 0.82
			angle += step * dir
			cycle += step
			if cycle >= TAU:
				cycle -= TAU
				if hero: arts.next_cycle()
			reach = (159.0 if hammer else (108.0 if dagger else (147.0 if hero else 127.0))) * reach_scale
			if hero and dagger and arts.sharp > 0: reach += 22.0
			# Extend the actual swing after a dry spell. The sprite and sweep
			# share the same reach, including the hammer head.
			if hero and (dagger or hammer):
				reach += smoothstep(1.5,3.1,arena.last_contact) * (60 if dagger else 38)
			if hero and arts.wide(): reach += 17.0
			if hammer:
				_swing(previous, 0.68 if hero else 0.78, 175, 1.62)
			elif dagger:
				_swing(previous, 0.20, 42, 0.74)
			else:
				_swing(previous, 0.48, 78, 1)
		"spear":
			var target := _nearest_opponent()
			if target:
				if cycle <= 0.14:
					angle = (target.position - orb.position).angle() if hero else orb.position.direction_to(arts.aim_point(target)).angle()
				var old := cycle
				cycle += delta * speed * (1.21 if hero else 0.95)
				thrust = maxf(sin((cycle - 0.11) * TAU), 0)
				var long_hit := shot_count % 2 == 1 or boost
				reach = 82 + thrust * ((182 if long_hit else 93) + (42 if loaded and long_hit else 0) if hero else 83)
				if hero and arts.wide(): reach += 18
				if hero and long_hit and not arts.special_used: reach += (arts.special_width()-1)*thrust*68
				tip_in_flight = hero and long_hit and arts.has("marlin") and cycle >= 0.33
				if hero and long_hit and old < 0.33 and cycle >= 0.33:
					if arts.has("marlin"):
						var dart: Node2D = arts.fire(orb.position + Vector2.from_angle(angle) * 83, Vector2.from_angle(angle), "tip", 0.51 * damage_scale, 655, 14 * arts.special_width())
						if dart: dart.volley_id = arena.power.action
					arts.special()
				if hero and long_hit and arts.has("marlin"):
					reach = 92 if tip_in_flight else minf(reach,123)
				elif thrust > 0.62:
					_swing(angle, 0.52, 94.0, 1.12)
				back = hero and long_hit and arts.has("rear") and cycle > 0.48 and cycle < 0.68
				if back:
					var old_angle := angle
					angle += PI
					reach = 145
					_swing(angle, 0.52, 82.0, 0.87)
					angle = old_angle
				if cycle >= 1.0:
					cycle -= 1.0
					if hero:
						loaded = arts.has("heron") and arts.hit_cycle and not long_hit
						boost = arts.has("cross") and arts.rear_hit and not boost
						arts.next_cycle()
					shot_count += 1
		"bow","staff":
			var target := _nearest_opponent()
			if target:
				var projectile_speed: float = 535 * arts.arrow_speed() if hero and weapon_id == "bow" else 488.0
				# Once the bowstring flashes, the shot direction is committed.
				# A deflection in the last few frames can cost the archer a hit.
				if not hero:
					angle = orb.position.direction_to(arts.aim_point(target)).angle()
				elif weapon_id != "bow" or shot_cooldown > 0.095:
					angle = arena.volley.intercept(orb.position, projectile_speed).angle()
				reach = 97.0
				if shot_cooldown <= 0.0:
					if hero:
						if shot_count > 0: arts.next_cycle()
						shot_count += 1
						arts.shoot(Vector2.from_angle(angle), projectile_speed, shot_count)
					else:
						arena.spawn_projectile(orb, Vector2.from_angle(angle), projectile_speed, float(orb.attack_power) * 0.16, weapon_tint(), 48.0)
						arts.use_decoy()
					shot_cooldown = (1.29 if hero else 1.32) / speed
	rotation = angle
	queue_redraw()

# Only the hammer changes angular speed. The first crossing, incoming
# direction and rigid body velocity are independent of this recovery curve.
func hammer_tempo() -> float:
	var pickup := 0.19 * smoothstep(0.64,1.08,since_hammer)
	pickup += 0.56 * smoothstep(1.22,2.48,since_hammer)
	return 1.0 + pickup - 0.62 * smoothstep(0.0,0.09,recovery)

func _swing(previous: float, cooldown: float, force: float, strength: float) -> void:
	var samples := clampi(ceili(absf(angle - previous) / 0.07), 1, 16)
	for target: Node2D in _opponents():
		if not target.is_active or hit_cooldowns.has(target.get_instance_id()):
			continue
		var point := orb.to_local(target.global_position)
		for i in range(samples + 1):
			var heading := lerpf(previous, angle, float(i) / samples)
			var front := _touches(point, heading, target.radius)
			if front or (dual and _touches(point, heading + PI, target.radius)):
				hit_cooldowns[target.get_instance_id()] = cooldown
				var damage := float(orb.attack_power) * (0.35 if orb == arena.player else 0.275) * damage_scale * strength
				if orb == arena.player:
					var head := weapon_id != "hammer" or _hammer_head(point.rotated(-heading),target.radius)
					if weapon_id == "spear" and arena.arts.has("eye") and not _touches(point,heading,target.radius,false):
						arena.resonance.show_gear(arena.arts,"eye","넓어진 창날로 가장자리 적중")
					if weapon_id == "hammer":
						since_hammer = 0.0
						recovery = 0.10 if head else 0.035
					arena.arts.direct(target, damage, point.normalized() * force, 0 if front else 1, head, back)
				else:
					if orb.heavy:
						arena.arts.enemy_bell(target.position)
					target.take_weapon_hit(damage, orb, point.normalized() * force, weapon_tint(), "" if orb.is_boss or orb.rush else "ordinary")
				if echo:
					arena.charge_blade()
				break

func _grip() -> float:
	return float(orb.radius) * 0.68

func _hammer_head(local: Vector2, radius: float) -> bool:
	var length := reach - _grip()
	var head := Rect2(_grip() + length * 0.6, -length * 0.24, length * 0.34, length * 0.48)
	return local.distance_to(local.clamp(head.position,head.end)) <= radius

func _touches(point: Vector2, heading: float, radius: float, include_eye := true) -> bool:
	# Same local space as the sprite. The hammer head is much wider than its shaft.
	var p := point.rotated(-heading)
	var grip := _grip()
	var width := 6.0 if weapon_id == "spear" else (5.0 if weapon_id == "hammer" else 9.0)
	if orb == arena.player and arena.arts.wide(): width += 4
	if include_eye and orb == arena.player and weapon_id == "spear" and arena.arts.has("eye"):
		width += 4 * arena.arts.copies("eye")
	if weapon_id == "hammer" and _hammer_head(p,radius):
		return true
	var nearest := Vector2(clampf(p.x, grip, reach - width), 0)
	return p.distance_to(nearest) <= radius + width

func touches(at: Vector2, size: float) -> bool:
	var p := at - orb.position
	return reach > 0 and (_touches(p, angle, size) or (dual and _touches(p, angle + PI, size)))

func can_parry(at: Vector2, arrow_radius: float) -> bool:
	if not arena.arts.has("dawn") or orb.freeze or not orb.is_active:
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
		return {"staff":Color("#ff85af"),"hammer":Art.GOLD,"dagger":Color("#9bffcb"),"bow":Color("#ccff88"),"spear":Color("#c4b3ff")}.get(weapon_id, Art.CYAN)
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
	if weapon_id == "spear" and orb == arena.player:
		_draw_lance(start,length)
		return
	var height := length * texture.get_height() / texture.get_width()
	var staff: bool = orb == arena.player and weapon_id == "staff"
	if orb == arena.player and weapon_id in ["sword","dagger"]: height *= 1.19
	if staff: height *= 1.63
	var box := Rect2(start, -height * 0.5, length, height)
	var tint := weapon_tint()
	var rotating := weapon_id == "sword" or weapon_id == "hammer" or weapon_id == "dagger"
	for side in (2 if dual else 1):
		draw_set_transform(Vector2.ZERO, PI * side, Vector2(1,-1 if orb.reverse else 1))
		if rotating:
			# Draw a curved brush mark ending at the blade tip. Brightness
			# reflects the real number of wall charges, never extra reach.
			var power := 0.0
			if orb.team == "player":
				power = float(arena.volley.charge) / arena.volley.CHARGES
				if weapon_id == "hammer":
					power = minf(1.0,smoothstep(1.0,2.5,since_hammer) + recovery * 10.0)
			var extent := reach * 1.19
			var sweep := Rect2(0, -extent, extent, extent)
			draw_texture_rect(SWING, sweep, false, Color(tint, 0.56 + 0.43 * power))
			var halo := 20.0 + power * 28
			draw_texture_rect(Art.GLOW, Rect2(reach - halo - 7, -halo, halo * 2, halo * 2), false, Color(tint, 0.54 + power * 0.5))
		elif weapon_id == "spear" and thrust > 0.3:
			draw_texture_rect(Art.WAKE, Rect2(start, -24, length, 48), false, Color(tint, thrust * 0.75))
		elif weapon_id in ["bow","staff"] and shot_cooldown < 0.32:
			var windup := 1.0 - shot_cooldown / 0.32
			draw_texture_rect(Art.WAKE, Rect2(reach + 130, 13, -162, -26), false, Color(tint, windup * 0.75))
			draw_texture_rect(Art.GLOW, Rect2(reach - 36, -36, 72, 72), false, Color(tint, windup))
		if staff:
			# Show the flower or the perched bird even at phone size.
			# Shorten the handle in texture space so the muzzle stays fixed.
			var size := texture.get_size()
			draw_texture_rect_region(texture,box,Rect2(size.x*0.29,0,size.x*0.71,size.y))
		else:
			draw_texture_rect(texture, box, false)
		if echo:
			draw_texture_rect(Art.GLOW, Rect2(reach - 46, -18, 36, 36), false, Color("#ffffc7cc"))

# Rear uses the return stroke's reach. A detached point cannot also be
# present on the front of the shaft while the counterstrike is live.
func _draw_lance(start: float, length: float) -> void:
	var sea: bool = arena.arts.has("marlin")
	var charged := loaded or boost
	var width: float = 1.0 + 0.16 * arena.arts.copies("eye")
	var span := 92.0 - start if tip_in_flight else length
	var blade := Art.sprite("shaft") if tip_in_flight else texture
	var height := span * blade.get_height() / blade.get_width()
	if not tip_in_flight:
		height = clampf(height,32,65) * width
		var flare := thrust * (1.0 if charged else 0.67)
		if flare > 0.05:
			var wing := (62 + 78*flare) * width
			draw_texture_rect(Art.sprite("tide" if sea else "plumage"),Rect2(start-14,-wing/2,length+14,wing),false,Color(Color.WHITE,flare))
	var grip_crop := 0.0 if tip_in_flight else 0.25 * (1.0-smoothstep(65,142,span))
	var size := blade.get_size()
	var region := Rect2(size.x*grip_crop,0,size.x*(1.0-grip_crop),size.y)
	draw_texture_rect_region(blade,Rect2(start,-height/2,span,height),region)
	if charged and not tip_in_flight:
		var light := 46 + 58*thrust
		draw_texture_rect(Art.sprite("pinflare"),Rect2(reach-10-light/2,-light/2,light,light),false)
	if back:
		draw_set_transform(Vector2.ZERO,PI)
		var fan := (35 + 24*sin(PI*(cycle-0.48)/0.2))*width
		draw_texture_rect(Art.sprite("retort"),Rect2(start,-fan/2,length,fan),false)
