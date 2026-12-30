extends Node2D
## Owns effects of one run. Only physical primary attacks call direct().
## Pulse, echo, splash and reflected damage never create another primary hit.
const Armory := preload("res://scripts/combat/armory.gd")
const Art := preload("res://scripts/combat/duel_art.gd")
const Paths := preload("res://scripts/combat/field_paths.gd")
var arena: Node2D
var paths := Paths.new()
var gear := []
var cards: Array[String] = []
var weapon := ""
var weapon_item := ""
var room := 0
var hero: Node2D
var shield := 0.0
var reserves := 0.0
var healing_left := 0.0
var repair_left := 0.0
var shell_used := false
var decoy := Vector2.INF
var tempo := 1.0
var sharp := 0.0
var rear_hit := false
var hit_cycle := false
var first_cycle := true
var forge_extra := false
var special_healed := false
var prev_wall := -1
var prev_at := Vector2.INF
var stitch := {}
var stamp_ready := false
var phantom := false
var honey := false
var gild := false
var chain := false
var broken := false
var shard := -1
var crosses := -1
var feather := Vector2.INF
var calyx := Vector2.INF
var seeds := {}
var fissures := {}
var marked := {}
var sprouts := []
var bells := []
var rings := []
var pending := []
var first_hit := true
var first_hurt := true
var special_used := false
var bell_wall := -1
var delivery_wall := -1
var kite := Vector2.INF
var clock := 0.0
var flags := {}
var conditions := {}
var active_room := false

func start(items: Array) -> void:
	gear = items
	for id in gear:
		if Armory.kind(id)=="weapon": weapon_item = id
	weapon = Armory.ITEMS[weapon_item][1]
	cards.clear()
	conditions.clear()
	flags.clear()
	reserves = 0
	shell_used = false
	paths.arts = self

func has(id: String) -> bool:
	return id in gear or id in cards

# Ring and charm slots hold distinct pieces. Scale the effect once per
# copy without running contact, healing or projectile callbacks twice.
func copies(id: String) -> int:
	return mini(gear.count(id),2)

func grant(flag: String, until: int) -> void:
	conditions[flag] = until

func live(flag: String) -> bool:
	return int(conditions.get(flag,0)) >= room and room > 0

func clear_field() -> void:
	active_room = false
	paths.reset()
	for bag in [stitch, seeds, fissures, marked, sprouts, bells, rings, pending]:
		bag.clear()
	queue_redraw()

func enter(index: int) -> void:
	active_room = true
	room = index
	hero = arena.player
	clock = 0
	decoy = Vector2.INF
	prev_wall = -1
	prev_at = Vector2.INF
	honey = true
	chain = false
	gild = false
	stamp_ready = false
	flags.forged = false
	flags.thread_used = false
	flags.wide_bolt = false
	flags.wind_shown = false
	flags.burr_shown = false
	phantom = true
	feather = Vector2.INF
	calyx = Vector2.INF
	shard = -1
	crosses = -1
	first_hit = true
	first_hurt = true
	first_cycle = true
	forge_extra = false
	special_healed = false
	rear_hit = false
	hit_cycle = false
	tempo = 1.0
	sharp = 0
	broken = false
	special_used = false
	bell_wall = -1
	delivery_wall = -1
	shield = 0
	healing_left = hero.max_hp * 0.15
	repair_left = hero.max_hp * 0.20
	if index == 9 and flags.has("pot"):
		grant("cracked" if flags.pot else "moon", 12)
		arena.fx.word("조각달" if flags.pot else "온달",hero.position,Art.GOLD)
	if has("frost") or has("china") or live("cracked") or live("ward"):
		guard(0.075 if live("ward") else 0.045)
	kite = Vector2(-285,-25) if live("kite") else Vector2.INF
	if live("lights"):
		flags.lights = [Vector2(-106,92),Vector2(106,-92)]
	if live("lampsafe"): flags.lights = []

func ending() -> void:
	active_room = false
	# Finish the killing hit before removing its transient effects.
	arena.power.end_room.call_deferred()
	if live("lights"):
		var remaining: int = flags.lights.size()
		if remaining == 0: grant("flare", room + 2)
		elif remaining == 1: grant("strong", room + 1)
		arena.fx.word(["불씨를 옮겼습니다","등불 하나","불씨가 꺼졌습니다"][remaining],Vector2.ZERO,Art.GOLD)
	if live("kite") and not live("tail"):
		grant("safe",room + 1)
	if live("bottle") and room == conditions.bottle: conditions.erase("bottle")

func power() -> float:
	return hero.attack_power

func wide() -> bool:
	return (first_cycle and live("first")) or forge_extra

func arrow_speed() -> float:
	return 1.0 + 0.24 * copies("wind")

func next_cycle() -> void:
	arena.power.next_action()
	var missed := not hit_cycle
	first_cycle = false
	forge_extra = false
	special_healed = false
	tempo = 1.0 + 0.3 * copies("crescent") if missed else 1.0
	if missed and live("second") and not flags.get("forged",false):
		tempo = 1.24
		forge_extra = true
		flags.forged = true
	hit_cycle = false
	rear_hit = false

func guard(fraction: float) -> void:
	var target := minf(repair_left, hero.max_hp * fraction * (1.0 + 0.38 * copies("amber")))
	repair_left -= maxf(target - shield,0)
	shield = maxf(shield,target)

func heal(value: float) -> float:
	var paid := minf(healing_left,value)
	healing_left -= paid
	if has("heart"):
		reserves = minf(hero.max_hp * 0.06 * copies("heart"),reserves + maxf(0,hero.hp + paid - hero.max_hp))
	return paid

func defend(amount: float, impulse: Vector2) -> float:
	if first_hurt and (live("safe") or live("lampsafe")):
		amount *= 0.45
	first_hurt = false
	if has("mail"):
		if chain: amount *= 0.52
		chain = not chain
	var direction := -impulse.normalized()
	if honey and has("hive"):
		honey = false
		fan(hero.position,direction,3,0.12)
	if shield <= 0: return amount
	var absorbed := minf(amount,shield)
	shield -= absorbed
	if shield <= 0:
		gild = has("gilt")
		arena.audio.play("guard",1.25)
		arena.fx.flash("guard",hero.position,165)
		if has("glass") or (not broken and (has("frost") or live("cracked"))):
			fan(hero.position,direction,7 if has("glass") else 4,0.18)
		if not has("glass") and (has("china") or has("mend") or has("gather")) and crosses == -1:
			crosses = 0
			shard = nearest_wall(hero.position) if has("china") else -1
		if live("thread") and not flags.thread_used:
			flags.thread_used = true
			fan(hero.position,direction.orthogonal(),3,0.18)
		broken = true
		arena.fx.word("방패 파괴",hero.position,Art.CYAN)
	return amount - absorbed

func revive() -> bool:
	if not has("shell") or shell_used:
		return false
	shell_used = true
	decoy = hero.position
	arena.fx.word("허물",decoy,Art.GOLD)
	return true

func aim_point(target: Node2D) -> Vector2:
	return decoy if decoy.is_finite() else target.position

func use_decoy() -> void:
	decoy = Vector2.INF

func special_width() -> float:
	return 1.48 if not special_used and live("flare") else 1.0

func special() -> void:
	special_used = true
	arena.volley.special()
	if (has("keeper") or has("glaze")) and shield <= 0:
		guard(0.029)

func connected() -> void:
	if not has("silver"): return
	# Match the displayed HP. Full health, overheal and the room cap are
	# distinct from health actually recovered.
	var before := ceili(hero.hp)
	hero.restore_health_fraction(0.012 * copies("silver"))
	var gained := ceili(hero.hp) - before
	if gained > 0:
		arena.fx.recover(hero.position,gained)
		arena.resonance.show_gear(self,"silver","특수 공격으로 체력 회복")

func direct(target: Node2D, damage: float, impulse: Vector2, side := 0, head := true, back := false, sequence := 0) -> void:
	if not target.is_active or not active_room: return
	var at := target.position
	var id := target.get_instance_id()
	var before_cast: int = arena.power.procs
	impulse = arena.power.strike(target,impulse,head,sequence)
	var angle := impulse.normalized()
	if has("whet") and not hit_cycle and weapon in ["dagger","sword","hammer"]: damage *= 1.0 + 0.28 * copies("whet")
	if not hit_cycle and forge_extra and weapon == "dagger": sharp = 0.95
	hit_cycle = true
	rear_hit = rear_hit or back
	if has("heart") and reserves > 0 and shield <= 0:
		guard(reserves / hero.max_hp)
		reserves = 0
	if has("seal"):
		if marked.has(id):
			damage *= 1.0 + 0.45 * copies("seal")
			marked.erase(id)
			arena.resonance.show_gear(self,"seal","직격으로 먹점 폭발")
		elif stamp_ready:
			marked[id] = true
			stamp_ready = false
	if first_hit and live("strong"): damage *= 1.48
	if first_hit and live("moon"): bell(at,"moon")
	if live("bottle"):
		fan(at,angle,4,0.15)
		conditions.erase("bottle")
	first_hit = false
	phantom = true
	if has("pouch"): target.set_meta("fed",true)
	if gild:
		gild = false
		fan(at,angle,5,0.14 * copies("gilt"))
	if has("shuttle"): paths.launch(at,angle)
	if has("seed") or has("burr") or has("balsam"):
		if seeds.has(id): blossom(target,false)
		else:
			seeds[id] = {"orb":target, "natural":true}
			if has("burr") and not has("balsam") and not has("seed") and not flags.get("burr_shown",false):
				arena.resonance.show_gear(self,"burr","직접 타격으로 씨앗 부착")
				flags.burr_shown = true
	match weapon:
		"hammer":
			if head:
				if has("vesper"):
					var launched: bool = arena.power.procs != before_cast and arena.power.status == "stone"
					bell(at,"vesper",id if launched else 0)
				else: fissures[id] = clock + 2.47 * (1.0 + 0.4 * copies("knot"))
				arena.audio.play("maul")
				arena.fx.flash("rift_stone",at,144,impulse.angle(),0.28)
				arena.fx.burst(at,Art.GOLD,1.41)
			else: arena.audio.play("anvil",1.34)
		"dagger":
			var cutting: bool = not stitch.is_empty() and stitch.side != side and (has("tailor") or id == stitch.id)
			if cutting:
				var start: Vector2 = stitch.at
				if stitch.repeat: arena.resonance.mark(arena,"seam","연속 재단",at,"scissors","surge")
				var resew := has("seam") and not bool(stitch.repeat)
				if clock > stitch.regular_until:
					arena.resonance.show_gear(self,"spool" if has("spool") else "knot","실밥 연장으로 절단 성공")
				elif has("reverb"):
					arena.resonance.show_gear(self,"reverb","단검 절단 범위 확대")
				stitch.clear()
				paths.slash(start,at,copies("reverb"))
				damage *= 1.55
				special()
				connected()
				sharp = 0.29
				if live("thread") and not flags.get("thread_used",false):
					flags.thread_used = true
					fan(at,angle.orthogonal(),3,0.13)
				if resew and active_room and target.is_active:
					sew(side,id,at,true)
			elif not stitch: sew(side,id,at,false)
			arena.audio.play("slice",0.84 if cutting else 1.22)
		"spear":
			if not back and hero.weapon_rig.boost and hero.weapon_rig.reach > 187:
				arena.resonance.mark(arena,"cross","회마 연격",at,"scissors","surge")
			if not back and hero.weapon_rig.reach > 187 and not special_healed and has("heron"):
				special_healed = true
				connected()
	if is_instance_valid(target) and target.is_active:
		target.take_weapon_hit(damage,hero,impulse,hero.weapon_rig.weapon_tint(), weapon if head or weapon != "hammer" else "grip")

func sew(side: int,id: int,at: Vector2,repeat: bool) -> void:
	var laps := 1 + int(has("stitch")) + int(live("repair"))
	var regular := float(laps) * TAU / 8
	var speed: float = hero.weapon_rig.speed_scale
	var span: float = (regular + 0.22 * (copies("spool") + copies("knot"))) / speed
	stitch = {"side":side,"id":id,"at":at,"until":clock+span,"repeat":repeat,
		"regular_until":clock+regular/speed}

func dead(target: Node2D) -> void:
	fissures.erase(target.get_instance_id())
	seeds.erase(target.get_instance_id())
	if target.has_meta("fed"):
		var planted := sprout(target.position)
		if copies("pouch") == 2:
			var offset := Vector2.RIGHT if target.position.x < 0 else Vector2.LEFT
			if sprout(target.position + offset*52): planted = true
		if planted: arena.resonance.show_gear(self,"pouch","쓰러진 자리에 싹 생성")
	if stitch and stitch.id == target.get_instance_id() and not has("tailor"): stitch.clear()

func collide(a: Node2D,b: Node2D) -> void:
	for target in [a,b]:
		var id: int = target.get_instance_id()
		fissures.erase(id)
		var other: Node2D = b if target == a else a
		if other != hero and seeds.has(id) and seeds[id].natural and has("burr_pass") and not seeds.has(other.get_instance_id()):
			seeds[other.get_instance_id()] = {"orb":other,"natural":false}

func nearest_wall(at: Vector2) -> int:
	var gap: Vector2 = arena.bounds.end - at.abs()
	if gap.x <= gap.y: return 1 if at.x > 0 else 3
	return 0 if at.y < 0 else 2

func rail(actor: Node2D,at: Vector2) -> void:
	if not active_room: return
	var wall := nearest_wall(at)
	if actor != hero:
		var id := actor.get_instance_id()
		if delivery_wall == wall and not flags.pot:
			flags.pot = true
			arena.fx.word("금이 갔다",at,Art.GOLD)
			arena.audio.play("chime",0.66)
		if float(fissures.get(id,0)) > clock: bell(at,"hammer")
		fissures.erase(id)
		if seeds.has(id): blossom(actor,true)
		if bell_wall == wall and live("early"): ring_event()
		return
	if live("pot") and delivery_wall < 0 and not flags.pot: delivery_wall = wall
	if live("early") or live("late"):
		if bell_wall < 0:
			bell(at,"tower")
			bell_wall = wall
		elif wall != bell_wall and live("late"): ring_event()
	if crosses >= 0:
		crosses += 1
		if (wall == shard and (has("china") or crosses > 1)) or (has("mend") and crosses >= 2) or live("repair"):
			if has("china") or has("mend"): guard(0.03)
			if has("gather"): hero.restore_health_fraction(0.025)
			if has("kiln"): fan(hero.position,at.direction_to(hero.position),6,0.24)
			shard = -1
			crosses = -1
		elif shard == -1: shard = wall
	paths.rail(at,wall)
	if has("lantern") and phantom and prev_wall >= 0 and prev_wall != wall:
		var ghost := fire(prev_at,prev_at.direction_to(Vector2.ZERO),"ghost",0.26 * copies("lantern"))
		if ghost:
			arena.resonance.show_gear(self,"lantern","이전 벽에서 잔상 발사")
			arena.fx.accent("wisp",prev_at,110,ghost.velocity.normalized()*24,ghost.velocity.angle(),0.22)
		phantom = false
	stamp_ready = true
	honey = true
	prev_wall = wall
	prev_at = at

func fire(at: Vector2, dir: Vector2, kind: String, factor: float, speed := 510.0, radius := 8.0) -> Node2D:
	if dir.is_zero_approx() or not active_room: return null
	var tint := Art.CYAN
	if kind in ["petal","bird","seed"]: tint = Color("#ff97a5")
	elif kind in ["needle","side","feather","arrow"]: tint = Art.GOLD
	return arena.spawn_projectile(hero,dir,speed,power()*factor,tint,39,at.clamp(arena.bounds.position+Vector2.ONE*3,arena.bounds.end-Vector2.ONE*3),radius,kind)

func fan(at: Vector2, dir: Vector2, count: int, factor: float, except_id := 0, share_hits := false) -> void:
	# A wall burst can catch many fighters, but never hits one fighter five
	# times just because they happen to overlap its origin.
	var volley_hits := {}
	for i in count:
		var petal := fire(at,dir.rotated((i - (count-1)*0.5)*0.32),"petal",factor,445,8)
		if petal and share_hits: petal.pierced = volley_hits
		if petal and except_id:
			petal.pierced[except_id] = true

func shoot(dir: Vector2,speed: float, sequence: int) -> void:
	var at: Vector2 = hero.position + dir * 45
	var base := 13.0 if weapon == "staff" else 8.0
	var radius := base if weapon == "staff" else base + 5.0 * copies("eye")
	if wide() or (live("tail") and room>int(conditions.get("kite",0)) and first_cycle):
		radius *= 1.52
		base *= 1.52
	var arrow := fire(at,dir,"arrow" if weapon == "bow" else "seed",0.195 * hero.weapon_rig.damage_scale,speed,radius)
	if not arrow: return
	arrow.volley_id = sequence
	if weapon != "bow": return
	arrow.plain_radius = base
	var second: Node2D
	if feather.is_finite():
		# A wall feather has a different launch point and flight time. Predict
		# from that point, once. The arrow stays ballistic after launch.
		var feather_speed := speed * (1.19 if has("hall") else 1.0)
		var bearing: Vector2 = arena.volley.intercept(feather,feather_speed)
		second = fire(feather,bearing,"feather",0.145,feather_speed,10.0*special_width())
		if second:
			arena.fx.accent("pinflare",feather,116,bearing*28,bearing.angle(),0.22)
			if has("wind") and not flags.wind_shown:
				arena.resonance.show_gear(self,"wind","기본 화살과 깃화살 가속")
				flags.wind_shown = true
		feather = Vector2.INF
		special()
	elif has("branch"):
		second = fire(at,dir.rotated(0.27),"side",0.115,speed)
		if second: second.ttl = 0.64
	if second: second.volley_id = sequence

func projectile_hit(shot: Node2D,target: Node2D) -> bool:
	var impulse: Vector2 = shot.velocity.normalized() * shot.knockback
	var at: Vector2 = shot.position
	var id := target.get_instance_id()
	var through := false
	match shot.kind:
		"arrow","seed","feather","side":
			if has("eyelet") and shot.volley_id != 0:
				through = target.get_meta("volley",0) == shot.volley_id
				target.set_meta("volley",shot.volley_id)
				if through: arena.resonance.mark(arena,"eyelet","꿰뚫기",at,"starfall","surge")
			if shot.kind == "arrow" and has("hall"): feather = at
			if shot.kind == "seed" and has("magpie") and shot.pierced.size()==1:
				if has("calyx") and not shot.grown: calyx = at
				fire(at,shot.velocity,"bird",0.0,530,12)
			if shot.kind in ["seed","arrow"]:
				direct(target,shot.damage,impulse,0,true,false,shot.volley_id)
				if shot.grown and has("bloom"):
					arena.resonance.mark(arena,"bloom","겹꽃",at,"peony","shower")
					explode(at,112,0.22)
					explode(at,60,0.15)
				return through
			if shot.kind == "feather": connected()
		"salvo":
			if not shot.salvo_group.is_empty():
				shot.salvo_group.count += 1
				if shot.salvo_group.count == 3:
					var bolt := fire(shot.origin,shot.velocity,"comet",0.48,820,16)
					if bolt:
						arena.resonance.mark(arena,"salvo","유성시",at,"starfall","surge","turret",true)
		"comet":
			through = true
			arena.fx.flash("comet",at - shot.velocity.normalized()*56,199,shot.velocity.angle())
		"needle":
			if shot.grown:
				through = true
				arena.resonance.mark(arena,"drum","천둥비",at,"starfall","peal","hoop",true)
		"bolt":
			if has("latch"): fan(at,impulse.normalized(),3,0.12,id)
		"parry":
			if has("dawn"): arena.charge_blade()
		"wave","tip":
			if shot.kind == "tip":
				impulse = arena.power.strike(target,impulse,true,shot.volley_id)
				arena.fx.accent("pinflare",at,125,shot.velocity.normalized()*34,shot.velocity.angle(),0.21)
			if shot.kind == "wave" and has("echo"):
				arena.resonance.mark(arena,"echo","쌍월참",at,"scissors","surge")
			elif shot.kind == "tip" and has("cross") and hero.weapon_rig.boost:
				arena.resonance.mark(arena,"cross","회마 연격",at,"scissors","surge")
			connected()
		"ink":
			if marked.erase(id):
				shot.damage *= 1.0 + 0.5 * copies("seal")
				arena.resonance.show_gear(self,"seal","먹칼날로 먹점 폭발")
			if seeds.has(id) and has("inkflower"):
				arena.resonance.mark(arena,"inkflower","먹꽃",at,"peony","shower","print",true)
				blossom(target,false)
	if target.is_active: target.take_weapon_hit(shot.damage,hero,impulse,shot.tint,shot.kind)
	return through

func projectile_wall(shot: Node2D) -> bool:
	var at: Vector2 = shot.position.clamp(arena.bounds.position,arena.bounds.end)
	match shot.kind:
		"wave":
			if has("mirror") and shot.bounces == 0:
				shot.velocity = at.direction_to(shot.origin) * shot.velocity.length()
				arena.resonance.show_gear(self,"mirror","검기가 출발점으로 돌아옵니다")
				arena.fx.accent("wisp",at,130,shot.velocity.normalized()*32,shot.velocity.angle(),0.21)
			else: return false
		"arrow":
			if has("goose") and shot.pierced.is_empty(): feather = at
			return false
		"seed","bird":
			if has("balsam"): sprout(at)
			else:
				if has("calyx"): calyx = at
				arena.fx.accent("pinflare",at,116,at.direction_to(Vector2.ZERO)*34,shot.velocity.angle(),0.23)
				fan(at,at.direction_to(Vector2.ZERO),5,0.17 * special_width(),0,true)
				special()
			return false
		"ink":
			if shot.bounces > 0 or not has("fold"): return false
			shot.velocity = shot.velocity.bounce(Vector2.RIGHT if nearest_wall(at)%2 else Vector2.UP)
		_: return false
	shot.position = at + shot.velocity.normalized() * 2
	shot.bounces += 1
	arena.fx.burst(at,Art.CYAN,0.75)
	return true

func interact(shot: Node2D) -> bool:
	if shot.kind == "bird": return false
	if shot.kind == "seed" and calyx.distance_to(shot.position) < 49:
		arena.fx.accent("pinflare",calyx,113,shot.velocity.normalized()*26,shot.velocity.angle(),0.23)
		calyx = Vector2.INF
		shot.radius *= 1.58
		shot.grown = true
	if shot.kind in ["bolt","feather"]: paths.contact(shot.position)
	objective(shot.position,shot.radius+12)
	var beater: bool = shot.kind == "needle" and has("drum") and not shot.grown
	if shot.kind == "bolt" or beater:
		for mark in bells:
			if can_ring(mark) and mark.due > clock and shot.position.distance_to(mark.at) < 27:
				mark.due = clock
				if not beater: return true
				_charge_needle(shot)
				return false
		if beater:
			for ring in rings:
				if ring.get("resonant",false) and absf(shot.position.distance_to(ring.at) - _ring_radius(ring)) <= 18:
					_charge_needle(shot)
					break
	return false

func _charge_needle(shot: Node2D) -> void:
	shot.grown = true
	shot.radius = 15.0
	shot.energize()
	shot.damage *= 2.1
	shot.tint = Art.GOLD
	arena.fx.flash("brass_ring",shot.position,89,0,0.22)

func sprout(at: Vector2) -> bool:
	for point: Vector2 in sprouts:
		if point.distance_to(at) < 35: return false
	if sprouts.size() >= 5: sprouts.pop_front()
	sprouts.append(at)
	return true

func blossom(target: Node2D, wall: bool) -> void:
	var old: Dictionary = seeds.get(target.get_instance_id(),{})
	if old.is_empty(): return
	seeds.erase(target.get_instance_id())
	var at := target.position
	if has("calyx"): calyx = at
	if wall and has("pod"): sprout(at)
	var wide_bloom := 1.0
	if has("balsam") and old.natural:
		wide_bloom = special_width()
		special()
		connected()
	if has("garden") and old.natural:
		if seeds or sprouts:
			arena.resonance.mark(arena,"garden","만개",at,"peony","shower","seed",true)
		for value in seeds.values(): pending.append(value.orb.position)
		pending.append_array(sprouts)
		sprouts.clear()
		seeds.clear()
	if copies("burr") == 2: arena.resonance.show_gear(self,"burr","씨앗 폭발 피해 2배")
	explode(at,96 * wide_bloom,0.195 * maxi(1,copies("burr")))
	fan(at,at.direction_to(Vector2.ZERO),3,0.11,target.get_instance_id())

func bell(at: Vector2,kind: String, launched_id := 0) -> void:
	if bells.size() >= 6: return
	# A wall strike has already paid its travel time. The planted bell keeps
	# a beat of anticipation. Hostile and event timers are independent.
	var wait: float = {"hammer":0.15,"vesper":0.36,"tower":90.0}.get(kind,0.64)
	if kind == "hammer": arena.fx.flash("rift_stone",at,178,0.7,0.32)
	bells.append({"at":at,"kind":kind,"due":clock + wait,"launched":launched_id})

func enemy_bell(at: Vector2) -> void:
	bell(at,"danger")

func can_ring(entry: Dictionary) -> bool:
	return entry.kind not in ["danger","tower"] or (entry.kind=="tower" and live("early"))

func bell_target() -> Vector2:
	for key in ["hammer","vesper","moon","tower"]:
		for entry in bells:
			if entry.kind == key and can_ring(entry): return entry.at
	return Vector2.INF

func ring_event() -> void:
	for entry in bells:
		if entry.kind == "tower": entry.due = clock

func explode(at: Vector2, radius: float, factor: float, kind := "", launched_id := 0) -> void:
	var hits := []
	var danger := kind == "danger"
	var tint := Color("#ff4755") if danger else (Art.GOLD if not kind.is_empty() else Color("#ff99cb"))
	if kind.is_empty():
		arena.audio.play("bloom")
		arena.fx.flash("bloom",at,radius*1.72)
	elif not danger:
		arena.fx.flash("crush",at,radius*1.55)
	var wave := {"at":at,"radius":radius,"color":tint,"age":0.0,"resonant":kind in ["hammer","vesper"]}
	if weapon == "staff" and kind.is_empty(): wave.flower = true
	if wave.resonant and has("reverb"):
		wave.echoes = copies("reverb")
		arena.resonance.show_gear(self,"reverb","파동 범위 확대")
	rings.append(wave)
	for actor: Node2D in arena.get_opponents("enemy" if danger else "player"):
		if actor.position.distance_to(at) <= radius + actor.radius and actor.is_active:
			hits.append(actor.get_instance_id())
			if kind=="vesper" and actor.get_instance_id()==launched_id:
				arena.power.stone_chime(actor.position)
			actor.take_weapon_hit(power()*factor if not danger else 12.0,hero,at.direction_to(actor.position)*50,tint,"seed_burst" if kind.is_empty() else "bell")
	if kind in ["hammer","vesper"]:
		special()
		if hits: connected()
		if has("wedge"):
			wave.edge = hits
			if has("double"): wave.returning = []
	if kind in ["hammer","vesper","moon","tower"]:
		arena.audio.play("chime")
		if has("brass") and prev_at.is_finite(): explode(prev_at,104,0.22 * copies("brass"))

func _ring_radius(wave: Dictionary) -> float:
	if wave.has("returning") and wave.age > 0.30:
		return wave.radius * clampf((0.58-wave.age)/0.28,0.0,1.0)
	return wave.radius * minf(1,wave.age*6)

func _advance_ring(wave: Dictionary, delta: float) -> void:
	var before := _ring_radius(wave)
	wave.age += delta
	if not wave.has("edge"):
		if wave.age > 0.35: rings.erase(wave)
		return
	var returning: bool = wave.has("returning") and wave.age > 0.30
	var after := _ring_radius(wave)
	var seen: Array = wave.returning if returning else wave.edge
	for enemy: Node2D in arena.get_opponents("player"):
		var id := enemy.get_instance_id()
		if id in seen: continue
		var distance := enemy.position.distance_to(wave.at)
		# Sweep the visible rim. Each leg may touch an enemy once. Standing
		# outside the contracting wave is a miss, even after a direct hit.
		if distance > maxf(before,after) + enemy.radius or distance < minf(before,after) - enemy.radius: continue
		seen.append(id)
		if returning:
			arena.resonance.mark(arena,"double","겹울림",enemy.position,"brass_ring","peal")
		enemy.take_weapon_hit(power()*(0.26 if returning else 0.32),hero,Vector2.ZERO,Art.GOLD,"return" if returning else "edge")
	if wave.age >= 0.58: rings.erase(wave)

func objective(at: Vector2, radius: float) -> void:
	if kite.is_finite() and kite.distance_to(at) < radius + 19:
		kite = Vector2.INF
		grant("tail",room + 2)
		arena.fx.word("연꼬리",at,Art.GOLD)
	if live("lights"):
		for point: Vector2 in flags.lights.duplicate():
			if point.distance_to(at) < radius + 19:
				flags.lights.erase(point)
				arena.fx.burst(point,Art.GOLD,1.28)

func _physics_process(delta: float) -> void:
	if not active_room or arena.transitioning: return
	clock += delta
	sharp = maxf(0,sharp-delta)
	if stitch and clock > stitch.until: stitch.clear()
	paths.tick(delta)
	if kite.is_finite():
		kite.x += 204 * delta
		if kite.x > 285: kite = Vector2.INF
		elif hero.weapon_rig.touches(kite,23): objective(kite,25)
	if live("lights"):
		for pt: Vector2 in flags.lights.duplicate():
			if hero.weapon_rig.touches(pt,24): objective(pt,22)
	for i in range(sprouts.size()-1,-1,-1):
		for target: Node2D in arena.enemies:
			var at: Vector2 = sprouts[i]
			if target.position.distance_to(at) < 30 + target.radius:
				sprouts.remove_at(i)
				explode(at,94,0.25)
				break
	# Engine frames include card picks and pauses. Keep the five-tick
	# cadence relative to this room's active simulation time.
	if pending and roundi(clock*Engine.physics_ticks_per_second)%5 == 0:
		explode(pending.pop_front(),114,0.22)
	for entry in bells.duplicate():
		if entry.due <= clock:
			bells.erase(entry)
			var radius := 130.0 if entry.kind == "hammer" else (150.0 if live("late") and entry.kind == "tower" else 99.0)
			if entry.kind in ["hammer","vesper"]: radius *= special_width() * (1.0 + 0.26 * copies("reverb"))
			explode(entry.at,radius,0.51 if entry.kind in ["hammer","vesper"] else 0.24,entry.kind,entry.launched)
	for wave in rings.duplicate():
		_advance_ring(wave,delta)
	queue_redraw()

func paint(icon: String, at: Vector2, span: float, color := Color.WHITE, angle := 0.0) -> void:
	draw_set_transform(at,angle)
	draw_texture_rect(Art.sprite(icon), Rect2(-Vector2.ONE*span/2,Vector2.ONE*span),false,color)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if not active_room: return
	paths.render()
	if shield > 0: paint("wave",hero.position,hero.radius*2.75,Art.CYAN)
	if decoy.is_finite(): paint("knight",decoy,66,Color(0.6,0.8,1,0.57))
	if kite.is_finite(): paint("events/kite",kite,65)
	if live("lights"):
		for at in flags.lights: paint("events/lights",at,63)
	if calyx.is_finite(): paint("calyx",calyx,98,Color.WHITE,clock*0.9)
	if shard >= 0: paint("moon",Vector2.UP.rotated(shard*PI/2)*(arena.bounds.end-Vector2.ONE*23),46)
	if delivery_wall >= 0 and not flags.pot:
		paint("events/pot",Vector2.UP.rotated(delivery_wall*PI/2)*(arena.bounds.end-Vector2.ONE*26),57)
	for actor: Node2D in arena.enemies:
		var id := actor.get_instance_id()
		if float(fissures.get(id,0)) > clock:
			paint("gear/fault",(actor.position+Vector2.UP*(actor.radius+13)).clamp(arena.bounds.position+Vector2.ONE*21,arena.bounds.end-Vector2.ONE*21),41)
		if seeds.has(id):
			var bud: Vector2 = actor.position + Vector2.UP*(actor.radius+12)
			if bud.y < arena.bounds.position.y+21: bud.y = actor.position.y+actor.radius+12
			paint("bud",bud,46)
		if marked.has(id): paint("ink",actor.position+Vector2.RIGHT*actor.radius,34)
	for at: Vector2 in sprouts:
		# Inset the art at a rail without moving the trigger.
		paint("sprig",at.clamp(arena.bounds.position+Vector2.ONE*19,arena.bounds.end-Vector2.ONE*19),57)
	for entry in bells:
		var tint := Color("#ff677a") if entry.kind == "danger" else Art.GOLD
		paint("wave",entry.at,80+sin(clock*16)*16,tint)
		if entry.kind != "hammer": paint("bell",entry.at,60,tint)
	for wave in rings:
		var r := _ring_radius(wave)
		var fade := clampf(1.2-wave.age*2,0,1)
		if wave.has("flower"):
			var turn: float = wave.age * (-1.8 if wave.radius < 80 else 1.8)
			paint("rosette",wave.at,r*2,Color(1,1,1,1.0-smoothstep(0.16,0.35,wave.age)),turn)
			continue
		if not wave.has("echoes"):
			paint("wave",wave.at,r*2,Color(wave.color,fade))
			continue
		# The bright crest follows the exact combat radius on both legs.
		# The counter-rotating second overtone is cosmetic, never another hit.
		var returning: bool = wave.has("returning") and wave.age > 0.30
		var spin: float = 1.35 * (0.6-wave.age if returning else wave.age)
		var opacity := clampf((0.58-wave.age)*5,0,1) if returning else fade
		paint("chorus",wave.at,r*2.10,Color(1,1,1,opacity),spin)
		if wave.echoes == 2:
			paint("overtone",wave.at,r*1.83,Color(1,1,1,opacity),-spin)

func hint() -> String:
	if live("pot"): return "9번 방부터 파편 보호막을 얻습니다" if flags.pot else "적이 항아리 벽에 닿으면 금이 갑니다"
	if live("moon"): return "온달  ·  첫 타격 자리에 종이 남습니다"
	if live("cracked"): return "조각달  ·  첫 보호막이 깨지면 파편이 튑니다"
	if active_room and live("lights"): return "꺼져 가는 등불  ·  %d / 2" % (2-flags.lights.size())
	if live("tail"): return "연꼬리  ·  첫 탄이 커집니다"
	if live("kite"): return "꼬리 끊긴 연  ·  연에 닿으면 다음 두 방에 첫 탄이 커집니다"
	if live("early") or live("late"): return "바람 종루  ·  첫 벽에 종을 겁니다"
	if flags.has("report") and room == 22: return "도깨비 팽이  ·  " + str(flags.report)
	if has("four"): return "사방인  ·  네 벽의 도장 %d / 4" % paths.stamps.size()
	if forge_extra: return "두 번째 수  ·  다음 공격이 넓어집니다"
	if arena.bank_primed(): return "다음 벽에서 무기의 잔상이 날아갑니다"
	if has("shuttle"): return "제기  ·  돌아오는 제기를 날로 다시 칩니다"
	return Armory.ITEMS[weapon_item][3]
