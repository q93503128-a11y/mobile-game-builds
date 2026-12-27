extends RefCounted
## Secondary attacks keep their own finite histories, reset at each door.
var arts: Node2D
var stamps := {}
var recent := []
var rails := []
var scratched := {}
var wheel := Vector2.INF
var bird := Vector2.INF
var flight := Vector2.ZERO
var history := []
var grazed := {}
var bounced := false
var saves := 0
var flight_left := 0.0
var streaks := []
var spokes := []
var spoke_delay := 0.0

func reset() -> void:
	for list in [stamps,recent,rails,scratched,history,grazed,streaks,spokes]:
		list.clear()
	bird = Vector2.INF
	wheel = Vector2.INF
	spoke_delay = 0
	saves = 0

func rail(at: Vector2,wall: int) -> void:
	if arts.has("print"):
		var d: Vector2 = arts.hero.linear_velocity.normalized()
		var normal := Vector2.UP.rotated(wall*PI/2)
		if d.dot(normal)>0: d = d.bounce(normal)
		stamps[wall] = [at,d]
		if wall != arts.prev_wall:
			if stamps.size()==4 and arts.has("four"):
				arts.arena.resonance.mark(arts.arena,"four","사방인",at,"scissors","surge","print",true)
				for mark in stamps.values(): arts.fire(mark[0],mark[1],"ink",0.39,585,16)
				stamps.clear()
				recent.clear()
			else:
				for key in recent:
					var mark: Array = stamps[key]
					arts.fire(mark[0],mark[1],"ink",0.26,562,12)
				recent.erase(wall)
				recent.append(wall)
				if recent.size() > (2 if arts.has("plate") else 1): recent.pop_front()
		elif not recent.has(wall): recent.append(wall)
	if arts.has("hoop") and not wheel.is_finite():
		var ext: Vector2 = arts.arena.bounds.end - Vector2.ONE * 22
		wheel = at.clamp(-ext,ext)
		for i in 4:
			rails.append(Vector2([1,1,-1,-1][(wall+i)%4],[-1,1,1,-1][(wall+i)%4])*ext)
		rails.append(wheel)
		scratched.clear()

func needle(at: Vector2) -> void:
	var d := at.direction_to(Vector2.ZERO)
	if arts.has("drum"):
		var bell: Vector2 = arts.bell_target()
		if bell.is_finite() and bell.distance_to(at) > 1:
			arts.fire(at,at.direction_to(bell),"needle",0.11 if arts.has("split") else 0.16)
			if arts.has("split"): arts.fire(at,d.rotated(0.23),"needle",0.11)
			return
	if arts.has("split"):
		for side in [-0.23,0.23]: arts.fire(at,d.rotated(side),"needle",0.11)
	else:
		arts.fire(at,d,"needle",0.16)

func slash(start: Vector2,end: Vector2,broad: bool) -> void:
	var at := (start+end)*0.5
	var wide := 66.0 if broad else 39.0
	streaks.append([start,end,0.20])
	for orb: Node2D in arts.arena.get_opponents("player"):
		var near := Geometry2D.get_closest_point_to_segment(orb.position,start,end)
		if orb.position.distance_to(near) < orb.radius+wide:
			orb.take_weapon_hit(arts.power()*0.16,arts.hero,at.direction_to(orb.position)*26,Color("#8bfff6"),"seam")

func launch(at: Vector2, dir: Vector2) -> void:
	if bird.is_finite(): return
	history.clear()
	grazed.clear()
	saves = 0
	_fly(at,dir)

func _fly(at: Vector2,dir: Vector2) -> void:
	bird = at
	flight = dir * 465
	history.append(at)
	bounced = false
	flight_left = 2.2 + (0.50 if arts.has("silk") or arts.has("spool") else 0.0)

func contact(at: Vector2) -> void:
	if arts.has("meet") and bird.distance_to(at)<31 and bounced and saves<2:
		arts.arena.resonance.mark(arts.arena,"meet","마중",bird,"starfall","shower","shuttle")
		_return()

func _return() -> void:
	if not bounced or saves >= 2: return
	saves += 1
	arts.arena.audio.play("parry",1.0+saves*0.12)
	arts.arena.fx.word("두 번 차기" if saves == 2 else "받아차기",bird)
	if arts.has("kick"):
		for target: Node2D in arts.arena.get_opponents("player"):
			if grazed.has(target.get_instance_id()):
				arts.fire(target.position+Vector2.UP*74,Vector2.DOWN,"kick",0.29)
	grazed.clear()
	_fly(bird,arts.arena.volley.intercept(bird,465))

func tick(delta: float) -> void:
	for edge in streaks.duplicate():
		edge[2] -= delta
		if edge[2]<=0: streaks.erase(edge)
	spoke_delay -= delta
	if spokes and spoke_delay <= 0:
		needle(spokes.pop_front())
		spoke_delay = 0.09
	if rails:
		wheel = wheel.move_toward(rails.front(),delta*601)
		if arts.has("teeth"):
			for orb: Node2D in arts.arena.get_opponents("player"):
				if wheel.distance_to(orb.position)<orb.radius+32 and not scratched.has(orb.get_instance_id()):
					scratched[orb.get_instance_id()] = true
					orb.take_weapon_hit(arts.power()*0.25,arts.hero,Vector2.ZERO,Color.GOLD,"wheel")
		if wheel == rails.front():
			rails.pop_front()
			if rails: needle(wheel)
			else: wheel = Vector2.INF
			if not rails and arts.has("spokes"):
				var ext: Vector2 = arts.arena.bounds.end - Vector2.ONE * 22
				for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2.ONE,Vector2(-1,1)]: spokes.append(ext*corner)
	if not bird.is_finite(): return
	bird += flight*delta
	flight_left -= delta
	var bounds: Rect2 = arts.arena.bounds
	if flight_left <= 0 or not bounds.has_point(bird):
		if bounced or flight_left<=0:
			if saves == 2 and arts.has("festival"):
				arts.arena.resonance.mark(arts.arena,"festival","백중놀이",history[2],"scissors","surge","shuttle",true)
				for i in 3: slash(history[i],history[i+1] if i<2 else bird,true)
			bird = Vector2.INF
			return
		bounced = true
		flight = flight.bounce(Vector2.UP if arts.nearest_wall(bird)%2==0 else Vector2.RIGHT)
		bird = bird.clamp(bounds.position,bounds.end)
	if arts.hero.weapon_rig.touches(bird,22): _return()
	for orb: Node2D in arts.arena.get_opponents("player"):
		if not grazed.has(orb.get_instance_id()) and bird.distance_to(orb.position)<orb.radius+(32 if arts.has("silk") else 19):
			grazed[orb.get_instance_id()] = true
			orb.take_weapon_hit(arts.power()*0.20,arts.hero,flight.normalized()*18,Color.AQUAMARINE,"shuttle")

func render() -> void:
	for mark in stamps.values(): arts.paint("ink",mark[0]*0.91,44,Color.WHITE,mark[1].angle())
	if wheel.is_finite(): arts.paint("hoop",wheel,59,Color.WHITE,arts.clock*9)
	if bird.is_finite(): arts.paint("shuttle",bird,57,Color.WHITE,flight.angle()-1.57)
	for edge in streaks:
		var v: Vector2 = edge[1]-edge[0]
		var length := v.length()+75
		arts.draw_set_transform((edge[0]+edge[1])/2,v.angle())
		arts.draw_texture_rect(arts.Art.sprite("cut"),Rect2(-length/2,-32,length,64),false,Color(0.4,1,1,edge[2]*5))
		arts.draw_set_transform(Vector2.ZERO)
