extends Node2D
## Run-local charge. Each physical attack has an ordinal shared by its blades
## and projectiles. Extra hits, wall skills and our own bursts never charge it.
const Cast := preload("res://scripts/roster.gd")
const Art := preload("res://scripts/combat/duel_art.gd")
const NORMALS := [Vector2.DOWN,Vector2.LEFT,Vector2.UP,Vector2.RIGHT]
# Measure the outbound leg along the actual trajectory. A glancing approach
# must not make the round trip take twice as long as a square contact.
const REBOUND := 27.0
# The hot part of fuse.png ends at the bright tip (90% across).
const FLAME_WIDTH := 200.0
const FLAME_TAIL := FLAME_WIDTH * 0.9
var membrane_depth := 0.0
signal beat(id: String, step: String, where: Vector2)
var arena: Node2D
var kind := "rowan"
var rank := 0
var index := 0
var tint := Color.WHITE
var knots := 0
var action := 1
var last_hit := 0
var procs := 0
var status := ""
var remaining := 0.0
var origin := Vector2.ZERO
var point := Vector2.ZERO
var heading := Vector2.ZERO
var contact: Node2D
var impacted := {}
var extra := false
var through := false
var softened := false
var counter := -1
var last_chance := -1
var pending: Array[Array] = []
const SPRING_SECONDS := 0.185
var spring := 0.0
var stretch := Vector2.ONE
var launch := 0.0
var normal_speed := 0.0
var wall := -1
var from_wall := Vector2.ZERO
var stream_origin := Vector2.ZERO

func start(id: String, stars: int) -> void:
	kind = id if id in Cast.IDS else "rowan"
	index = Cast.IDS.find(kind)
	tint = Color(Cast.TINT[index])
	rank = clampi(stars,0,5)
	knots = int(rank >= 1)
	procs = 0

func enter(room: int) -> void:
	if rank >= 4 and room in [12,24]: knots = mini(2,knots+1)
	action = 1
	last_hit = 0

func end_room() -> void:
	if not arena.arts.active_room: clear_field()

func clear_field() -> void:
	_detach()
	status = ""
	pending.clear()
	impacted.clear()
	counter = -1
	last_chance = -1
	spring = 0
	stretch = Vector2.ONE
	launch = 0
	wall = -1
	extra = false
	softened = false
	queue_redraw()

func _detach() -> void:
	if status == "slip" and is_instance_valid(contact) and is_instance_valid(arena.player):
		arena.player.remove_collision_exception_with(contact)
	contact = null

func _start(move: String, at: Vector2, duration := 2.0) -> void:
	status = move
	remaining = duration
	knots = 0
	procs += 1
	beat.emit(kind,move,at)
	if kind != "rico":
		arena.audio.play(Cast.EFFECTS[index])
		if move != "ember": arena.fx.accent(Cast.EFFECTS[index],at,129)
		arena.fx.burst(at,tint,0.66)

func _payoff(at: Vector2, pair := "") -> void:
	if pair.is_empty():
		arena.fx.word(Cast.MOVES[index],at,tint)
	else:
		_link(at,pair)
	if kind != "rico": arena.fx.burst(at,tint,0.97)
	beat.emit(kind,"finish",at)

# A completed interaction and its rate-limited banner are distinct events.
func _link(at: Vector2, title: String) -> void:
	beat.emit(kind,"link",at)
	if arena.resonance.pairing(arena,title):
		beat.emit(kind,"pair",at)
	else:
		arena.fx.word(title,at,tint)
	arena.fx.flash("link",at,154 if kind!="rico" else 126,0,0.32)

# Only a bell planted by this launch can ring against that same enemy.
func stone_chime(at: Vector2) -> void:
	_link(at,"산울림")
	arena.fx.flash("brass_ring",at,204,0,0.36)
	arena.audio.play("peal",0.86)

func _splash(at: Vector2, radius: float, scale: float) -> void:
	if kind == "danhong":
		arena.fx.accent("wildfire",at,radius*2.2,Vector2.ZERO,heading.angle(),0.28)
	elif kind != "rico":
		var drift := Vector2.UP*44 if kind=="boreum" else Vector2.ZERO
		arena.fx.accent(Cast.EFFECTS[index],at,radius*2.2,drift,heading.angle() if kind=="areun" else 0.0)
	# Process after direct hits / contact callbacks. Do not recurse through
	# collision monitors, or pass a blast across the door into another room.
	pending.append([at,radius,scale])

func _damage(enemy: Node2D, at: Vector2, factor: float) -> void:
	if enemy.is_active and arena.arts.active_room:
		enemy.take_weapon_hit(arena.arts.power()*factor,arena.player,at.direction_to(enemy.position)*28,tint,kind)

func _flush() -> void:
	for splash in pending:
		for enemy in arena.get_opponents("player"):
			if enemy.position.distance_to(splash[0]) <= splash[1]+enemy.radius:
				_damage(enemy,splash[0],splash[2])
	pending.clear()

func next_action() -> void:
	action += 1
	if status == "counter" and action > last_chance:
		status = ""
	if status == "echo" and action > last_chance: status = ""

func strike(target: Node2D, push: Vector2, head: bool, sequence: int) -> Vector2:
	if not arena.arts.active_room: return push
	var current := sequence if sequence > 0 else action
	# A second knife can cut during a slip even if the first knife in
	# this rotation already filled the knots. It cannot refill them.
	var slipping := status == "slip" and not through
	if current <= last_hit and not slipping: return push
	last_hit = maxi(last_hit,current)
	var at := target.position
	if not status.is_empty():
		match status:
			"counter":
				if current >= counter:
					_payoff(at,"맞찌르기" if arena.arts.weapon=="spear" else "되치기")
					arena.audio.play("parry",1.18)
					if rank < 3: arena.fx.accent("whip",at,146)
					if rank >= 3:
						_splash(at,72,0.22)
						arena.fx.accent("whip",at,160,Vector2.ZERO,PI)
					status = ""
			"exit":
				status = "repeat"
			"slip","echo","rebound":
				if not through and (status == "rebound" or rank >= 3):
					if status != "rebound" or rank >= 5: _splash(origin,88,0.22)
					if status == "rebound":
						_splash(at,95 if rank >= 3 else 62,0.25)
					_payoff(at,"그림자 가위" if arena.arts.weapon=="dagger" else "")
					var slash := origin.direction_to(at)
					arena.fx.accent("wisp",at,164,slash*64,slash.angle())
					arena.audio.play("wisp",1.25)
					if status == "slip": through = true
					else:
						contact = null
						status = ""
		return push
	if knots < 2:
		knots += 1
		if knots == 2:
			arena.fx.flash("link",arena.player.position,110)
			arena.audio.play("chime",1.22)
		return push
	match kind:
		"mano":
			if arena.arts.weapon == "hammer" and not head: return push
			_start("stone",at,2.47)
			if target.is_boss or target.rush:
				_splash(at,50,0.17)
				status = ""
				_payoff(at)
			else:
				contact = target
				through = false
				return push + push.normalized()*154
		"danhong":
			_start("ember",at,6.0)
			point = at
		"boreum":
			_start("plant",at,6.4 if rank>=2 else 4.0)
			point = at
	return push

func defend(source: Node2D, ordinary: bool) -> float:
	if kind == "rowan" and ordinary and knots == 2:
		_start("counter",arena.player.position,3.0)
		var ranged: bool = arena.arts.weapon in ["staff","bow"]
		counter = action + int(not ranged or arena.player.weapon_rig.shot_count>0)
		last_chance = counter + int(rank>=5)
		return 0.48
	if kind == "areun" and rank>=2 and not softened and is_instance_valid(source) and source==contact and status in ["slip","rebound"]:
		softened = true
		return 0.57
	return 1.0

func hint() -> String:
	if not arena.arts.active_room: return ""
	if status == "ember": return "도화선  ·  다음 벽에서 불씨로"
	if status in ["exit","repeat"]:
		return "한 번 더  ·  다른 벽으로" if status=="repeat" else "직격 후 다른 벽에서 한 번 더!"
	if knots != 2: return ""
	var trigger := ""
	match kind:
		"rowan": trigger = "일반 공격을 받으면 반격"
		"rico": trigger = "외벽에서 두 번 튕기기"
		"mano": trigger = "망치 머리로 밀어내기" if arena.arts.weapon=="hammer" else "다음 직격으로 밀어내기"
		"areun": trigger = "마주친 적을 뚫고 지나가기"
		"danhong": trigger = "다음 타격 지점에 불씨 심기"
		"boreum": trigger = "다음 타격 지점에 갓 펼치기"
	return Cast.MOVES[index]+"  ·  "+trigger

func haste() -> float:
	return 1.56 if status=="counter" and (action < counter or (action==counter and arena.player.weapon_rig.shot_count==0)) else 1.0

func bump(a: Node2D,b: Node2D) -> void:
	if not arena.arts.active_room: return
	var hero: Node2D = arena.player
	if a == hero or b == hero:
		interrupt(hero)
		var foe := b if a == hero else a
		if kind == "areun" and knots == 2 and (foe.rush or foe.is_boss):
			origin = hero.position.lerp(foe.position,0.5)
			_start("rebound",origin,3.2)
			through = false
			contact = foe
			softened = false
	if status != "stone" or (a != contact and b != contact): return
	var second := b if a == contact else a
	if rank<3 or through or second == hero or second.is_boss or second.rush:
		status = ""
		return
	second.apply_central_impulse(contact.position.direction_to(second.position)*104)
	contact = second
	through = true
	arena.fx.accent("crag",second.position,148)
	arena.audio.play("crag",1.2)
	_payoff(second.position)
	if rank < 5: status = ""

func interrupt(actor: Node2D) -> void:
	if actor == arena.player and kind == "rico":
		if status in ["out","back","exit"]: status = ""
		launch = 0
	if status == "stone" and actor == contact: status = ""

func rail(actor: Node2D, at: Vector2) -> void:
	if not arena.arts.active_room: return
	if actor != arena.player:
		if status == "stone" and actor == contact:
			if rank >= 2: _splash(at,70,0.21)
			var cracked: bool = float(arena.arts.fissures.get(actor.get_instance_id(),0)) > arena.arts.clock
			_payoff(at,"낙석 공명" if cracked else "")
			arena.audio.play("crag",0.84)
			status = ""
		return
	if status == "ember":
		origin = at
		from_wall = at
		heading = origin.direction_to(point)
		remaining = maxf(0.085,origin.distance_to(point)/1040.0)
		status = "burn"
		impacted.clear()
		arena.audio.play("fuse",1.17)
		beat.emit(kind,"burn",at)
	elif kind == "rico":
		_rico(actor,at)

func _punch(step: String, at: Vector2, pitch: float, force: float) -> void:
	spring = SPRING_SECONDS
	arena.audio.play("jelly",pitch)
	arena.fx.burst(at,tint,force,heading.angle())
	arena.recoil = heading*force*(-3.2 if step=="boing" else 3.2)
	beat.emit(kind,step,at)

func _rico(hero: Node2D, at: Vector2) -> void:
	var face: int = arena.arts.nearest_wall(at)
	if status=="back" and wall==face:
		_punch("pop",at,1.40,1.28)
		# Split the splash along the rail, leaving the exit path visible.
		for side in [-1,1]:
			var wake := heading.rotated(side*0.73)
			arena.fx.accent("jelly",at+heading*12,110 if rank>=3 else 78,wake*73,wake.angle()+PI/2,0.28)
		stream_origin = hero.position
		var wave: bool = arena.arts.weapon=="sword" and arena.volley.charge==arena.volley.CHARGES
		_payoff(at,"물결 참격" if wave else "")
		if rank>=2:
			launch = 0.27
			normal_speed = clampf(hero.linear_velocity.length(),hero.base_speed*0.95,hero.base_speed*1.40)
		if rank>=3: _splash(at,93,0.21)
		status = "exit" if rank==5 and not extra else ""
		remaining = 3.25
		return
	if status in ["out","back","exit"]:
		status = ""
		return
	var repeating := status == "repeat"
	if not repeating and knots<2: return
	# A fifth-star follow-up belongs only to the very next wall.
	if repeating:
		status = ""
		if wall == face: return
	var normal: Vector2 = NORMALS[face]
	var v: Vector2 = hero.linear_velocity.normalized()
	var approach := absf(v.dot(normal))
	if approach < 0.55: return
	var slide := v.slide(normal) * REBOUND
	membrane_depth = approach * REBOUND
	var end := hero.position + slide*2
	var outer: Vector2 = arena.bounds.end - end.abs()
	if outer.dot(normal.orthogonal().abs()) < hero.radius + 11: return
	var mid := hero.position + normal*membrane_depth + slide
	for pillar in arena.pillars:
		if pillar.position.distance_to(mid)<hero.radius+32: return
	extra = repeating
	wall = face
	heading = normal
	origin = hero.position
	point = mid + normal*hero.radius
	_start("out",at,0.72)
	if extra:
		beat.emit(kind,"repeat",at)
		arena.fx.accent("jelly",at,134,normal*18,normal.angle()+PI/2,0.20)
	_punch("tap",at,0.88 if extra else 0.72,0.66)

# Only the player integrates this one-way plane. Godot handles both visits
# to the real static wall, with the normal wall effects and the same guard.
func integrate(state: PhysicsDirectBodyState2D, cap: float) -> void:
	if spring > 0:
		var t := 1.0 - spring/SPRING_SECONDS
		var amount := 0.37*cos(t*TAU*1.15)*pow(1.0-t,1.5)
		stretch = Vector2.ONE + (Vector2.ONE-heading.abs()*2)*amount
	else:
		stretch = Vector2.ONE
	if status == "out":
		var v := state.linear_velocity
		var distance := (state.transform.origin-origin).dot(heading)
		if distance >= membrane_depth and v.dot(heading)>0:
			# A weapon may have knocked us sideways. Do not hit an invisible
			# extension beyond the drawn membrane.
			if absf((state.transform.origin-point).cross(heading))>53:
				status = ""
				return
			state.linear_velocity = v.bounce(heading)
			status = "back"
			_punch("boing",point,1.04,1.05)
			arena.fx.accent("jelly",point,152,heading*15,heading.angle()-PI/2,0.17)
	if launch>0:
		state.linear_velocity = state.linear_velocity.normalized()*cap
		launch -= state.step
		if launch<=0: state.linear_velocity = state.linear_velocity.normalized()*normal_speed

func _phase(hero: Node2D) -> void:
	if status == "slip":
		if not is_instance_valid(contact) or not contact.is_active or hero.position.distance_to(contact.position)>hero.radius+contact.radius+14:
			_detach()
			status = "echo" if rank==5 and not through else ""
			last_chance = action + 1
			remaining = 1.4
			arena.fx.accent("wisp",hero.position,146,heading*29,heading.angle())
		return
	if knots<2: return
	for foe in arena.enemies:
		if foe.is_boss or foe.rush or not foe.is_active: continue
		var offset: Vector2 = foe.position-hero.position
		var r: float = foe.radius+hero.radius
		var v: Vector2 = hero.linear_velocity-foe.linear_velocity
		if offset.length()>r+12 or v.length()<132 or offset.dot(v)<=0: continue
		if absf(offset.cross(v.normalized()))>r-4: continue
		var exit: Vector2 = hero.position + hero.linear_velocity * (offset.dot(v.normalized())+r)/v.length()
		if not arena.bounds.grow(-hero.radius).has_point(exit): continue
		var blocked := false
		for item in arena.pillars + arena.enemies:
			if item==foe: continue
			if Geometry2D.get_closest_point_to_segment(item.position,hero.position,exit).distance_to(item.position)<hero.radius+30:
				blocked = true
		if blocked: continue
		contact = foe
		hero.add_collision_exception_with(foe)
		origin = hero.position
		heading = hero.linear_velocity.normalized()
		through = false
		softened = false
		_start("slip",origin,1.45)
		return

func _tail_lit() -> bool:
	return rank == 5 and impacted.size() == 1

func _burn(delta: float) -> void:
	var tip := origin.move_toward(point,1040*delta)
	# Only an actual first pierce lights the visible tail. Sweep its previous
	# position through this tick, never the full path or a predicted target.
	var lit := _tail_lit()
	var tail := origin.move_toward(from_wall,FLAME_TAIL) if lit else origin
	for foe in arena.get_opponents("player"):
		if impacted.has(foe.get_instance_id()): continue
		var start := tail if lit and impacted.size()==1 else origin
		var nearest := Geometry2D.get_closest_point_to_segment(foe.position,start,tip)
		if foe.position.distance_to(nearest) <= foe.radius+12:
			impacted[foe.get_instance_id()] = true
			if impacted.size()==1:
				_payoff(nearest,"불길 꿰기" if arena.arts.weapon=="bow" else "")
				arena.fx.accent("fuse",nearest,180,heading*68,heading.angle(),0.26)
				arena.audio.play("fuse",1.4)
			if rank==5 and impacted.size()==2:
				_splash(from_wall,96,0.24)
				# The extra blast is back at the rail, not on the second foe.
				beat.emit(kind,"backfire",from_wall)
				arena.fx.burst(from_wall,tint,1.3,heading.angle())
				for arc in [-0.52,0.52]:
					var jet := heading.rotated(arc)
					arena.fx.accent("fuse",from_wall,156,jet*86,jet.angle(),0.28)
				arena.audio.play("burst",0.88)
			_damage(foe,nearest,0.42)
	origin = tip
	if origin == point:
		status = ""
		if rank>=3 and not impacted.is_empty(): _splash(point,108,0.31)
		elif rank>=2: _splash(point,44,0.16)

func _moon() -> void:
	var first: Node2D
	var nearest := INF
	for actor in arena.get_active_orbs():
		var dist: float = actor.position.distance_to(point)-actor.radius
		if dist <= 16 and dist < nearest:
			nearest = dist
			first = actor
	if not first: status = "open"
	elif status == "open":
		var guard: bool = first == arena.player and arena.arts.shield <= 0 and arena.arts.repair_left>0
		if guard: arena.arts.guard(0.05)
		if not guard or rank>=3: _splash(point,96,0.19 if guard else 0.39)
		_payoff(point,"달빛 개화" if arena.arts.weapon=="staff" else "")
		if guard and rank<3: arena.fx.accent("mooncap",point,120,Vector2.UP*53)
		arena.audio.play("mooncap",1.26)
		status = ""

func _physics_process(delta: float) -> void:
	if not arena.visible or not arena.arts.active_room or arena.transitioning: return
	if not is_instance_valid(arena.player) or not arena.player.is_active: return
	spring = maxf(spring-delta,0)
	remaining -= delta
	if kind == "areun": _phase(arena.player)
	match status:
		"stone":
			if not is_instance_valid(contact) or not contact.is_active: status = ""
		"burn": _burn(delta)
		"plant","open": _moon()
	if remaining<=0 and status not in ["","ember","burn"]:
		if rank==5 and status in ["plant","open"]: _splash(point,62,0.19)
		if status in ["slip","rebound"]: _detach()
		status = ""
	_flush()
	queue_redraw()

func _stamp(key: String, at: Vector2, size: float, angle := 0.0, alpha := 1.0) -> void:
	draw_set_transform(at,angle)
	draw_texture_rect(Art.sprite("burst/"+key),Rect2(-size/2,-size/2,size,size),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

# The mark is a stationary destination. Only the travelling flame can pierce.
func _draw_fuse() -> void:
	var waiting := status == "ember"
	var size := 78.0 + 5.0*sin(remaining*10) if waiting else 60.0
	draw_texture_rect(Art.sprite("kindle"),Rect2(point-Vector2.ONE*size/2,Vector2.ONE*size),false)
	if waiting: return
	var length := minf(origin.distance_to(from_wall),270.0)
	if length < 1.0: return
	draw_set_transform(origin,heading.angle())
	draw_texture_rect(Art.WAKE,Rect2(-length,-24,length,48),false,Color("#ff7324aa"))
	# Reveal the head first, clipping the tail at the wall. The bright tip
	# of fuse.png lies at 90% of its width.
	var flame := Art.sprite("burst/fuse")
	var tail := minf(length,FLAME_TAIL)
	if _tail_lit():
		draw_texture_rect(Art.GLOW,Rect2(-tail,-40,tail,80),false,Color("#ff8d24ac"))
		draw_texture_rect(Art.WAKE,Rect2(-tail,-22,tail,44),false,Color("#ffdf76"))
	var width := tail + (FLAME_WIDTH - FLAME_TAIL)
	var scale_px := flame.get_width()/FLAME_WIDTH
	var source := Rect2((FLAME_TAIL-tail)*scale_px,0,width*scale_px,flame.get_height())
	draw_texture_rect_region(flame,Rect2(-tail,-120,width,240),source)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if not arena.arts.active_room: return
	# Short wakes follow the real displacement, never a predicted target.
	if launch>0:
		var p: Vector2 = arena.player.position
		var trail := p-stream_origin
		if trail.length()>5:
			draw_set_transform(stream_origin,trail.angle())
			var length := trail.length()+25
			draw_texture_rect(Art.WAKE,Rect2(-22,-30,length,60),false,Color(tint,launch*2.7))
			draw_set_transform(Vector2.ZERO)
			if extra:
				# Two curls follow the actual exit from the second rebound.
				var normal := trail.normalized().orthogonal()
				for side in [-1,1]:
					var edge: Vector2 = stream_origin.lerp(p,0.45) + normal*side*26
					_stamp("jelly",edge,64,trail.angle()+side*PI/2,launch*2.9)
	match status:
		"out":
			var distance: float = (arena.player.position-origin).dot(heading)
			var tension := clampf(distance/membrane_depth,0.0,1.0)
			_stamp("jelly",point,114+34*tension,heading.angle()-PI/2)
			if extra:
				_stamp("jelly",point+heading*18,80+34*tension,heading.angle()-PI/2,0.76)
		"slip","echo":
			_stamp("wisp",origin,134,heading.angle(),0.72)
			if status=="slip":
				draw_set_transform(origin,0)
				draw_texture_rect(Art.sprite("cast/areun"),Rect2(-37,-37,74,74),false,Color(1,1,1,0.42))
				draw_set_transform(Vector2.ZERO)
		"stone":
			if is_instance_valid(contact): _stamp("crag",contact.position,128,remaining,0.64)
		"plant","open": _stamp("mooncap",point,(104 if status=="open" else 67)+6*sin(remaining*8))
		"ember","burn": _draw_fuse()
