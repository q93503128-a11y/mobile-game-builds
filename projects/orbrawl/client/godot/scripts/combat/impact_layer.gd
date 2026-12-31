extends Node2D

const Art := preload("res://scripts/combat/duel_art.gd")
const CUT := preload("res://assets/combat/cut.svg")
const IMPACT := preload("res://assets/combat/impact.svg")
const SPARK := preload("res://assets/combat/spark.svg")
const LIMIT := Art.EDGE / 2
const JOIN_WINDOW := 0.13
const RISE := 48.0
const LABEL_HALF := Vector2(60, 34)
const TRAVEL_SIZE := LABEL_HALF * 2 + Vector2.DOWN * RISE
var font := Art.typeface()
var effects: Array[Dictionary] = []
var active_orbs: Callable
var light := Node2D.new()
var captions := Node2D.new()
const MARKS := {"sword":"cut","bank":"lance","dagger":"seam","seam":"seam","hammer":"crush","spear":"lance",
	"wave":"cut","tip":"lance","ink":"cut","bow":"bolt","staff":"bloom","feather":"bolt","side":"bolt",
	"salvo":"bolt","bolt":"bolt","needle":"bolt","petal":"bloom","shuttle":"lance","parry":"parry"}

func _ready() -> void:
	# The arena adds this layer before the fighters. Keep the ink and light
	# underneath them, with only numbers and captions above the projectiles.
	captions.z_index = 8
	captions.draw.connect(_draw_captions)
	add_child(captions)
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = additive
	light.show_behind_parent = true
	light.draw.connect(_draw_light)
	add_child(light)
	for key in ["cut","seam","crush","parry","lance","bolt","bloom","guard","break","hurt","link","portal","rift_stone","brass_ring","comet","peony","scissors","starfall"]:
		Art.sprite("burst/" + key)

func clear() -> void:
	effects.clear()
	queue_redraw()
	light.queue_redraw()
	captions.queue_redraw()

func flash(key: String, at: Vector2, span: float, angle := 0.0, life := 0.24) -> void:
	if effects.size() >= 56: return
	# Fade only earlier hits in the same place, once at spawn.
	for old in effects:
		if old.has("image") and old.time < 0.15 and at.distance_squared_to(old.at) < 6400:
			old.gain = 0.42
	effects.append({"gain":0.9, "image":Art.sprite("burst/" + key),"at":at,"angle":angle,"size":span,
		"life":life,"time":0.0,"spin":key in ["link","portal","peony","starfall"]})
	light.queue_redraw()

func _draw_light() -> void:
	for fx in effects:
		if not fx.has("image"): continue
		var t: float = fx.time/fx.life
		var side: float = fx.size * (0.58 + 0.55 * ease(t,0.32))
		light.draw_set_transform(fx.at,fx.angle + (t*1.8 if fx.spin else 0.0))
		var opacity: float = (1-t*t)*fx.gain
		light.draw_texture_rect(fx.image,Rect2(-side/2,-side/2,side,side),false,Color(1,1,1,opacity))

# An opaque, moving sprite keeps its own color against additive weapon hits.
func accent(key: String, at: Vector2, span: float, drift := Vector2.ZERO, angle := 0.0, life := 0.30) -> void:
	if effects.size() >= 56: return
	var ink := Art.sprite(key if key in ["wildfire","pinflare"] else "burst/"+key)
	effects.append({"ink": ink, "at": at, "time": 0.0, "life": life,
		"angle": angle, "size": span, "drift": drift, "key": key})
	queue_redraw()

func burst(at: Vector2, tint: Color, power: float, angle := 0.0) -> void:
	if effects.size() >= 52:
		return
	effects.append({"at": at, "time": 0.0, "life": 0.19 + power * 0.055,
		"power": power, "tint": tint, "angle": angle})

func word(label: String, at: Vector2, color := Art.CYAN) -> void:
	_caption(label, at, -1, 0, color, false)

func recover(at: Vector2, amount: int) -> void:
	# Several special hits in one beat share one green readout.
	if amount <= 0: return
	for old in effects:
		if old.get("recovery",false) and old.time < JOIN_WINDOW:
			old.label = "+" + str(int(old.label) + amount)
			old.time = 0.0
			return
	if effects.size() >= 56: return
	word("+%d" % amount,at,Color("#7bffb3"))
	effects.back().recovery = true

func parry(at: Vector2) -> void:
	flash("parry",at,183)
	_caption("반격", at, -1, 0, Art.CYAN, false)

func hit(actor: Node2D, dir: Vector2, tint: Color, amount: int, hurt: bool, defeated: bool, origin := "") -> void:
	var point := actor.position - dir * float(actor.radius) * 0.88
	var key: String = "hurt" if hurt else MARKS.get(origin,"")
	if key != "" and amount > 0:
		var along := key in ["bolt","lance"]
		var scale_px := 112 if key in ["bolt","hurt","bloom"] else 169
		var pivot := point - dir * scale_px * 0.22 if along else point
		flash(key,pivot,scale_px,dir.angle() if along or key in ["seam","cut"] else 0.0,0.19)
	else:
		burst(point,tint,0.74,dir.angle()-0.65)
	if defeated:
		flash("break",actor.position + Vector2.UP * 22,208,0,0.35)
		burst(actor.position, Art.GOLD, 1.54, dir.angle())
	if amount < 1:
		return
	var id := actor.get_instance_id()
	# Share a single short-lived readout for a blade and the arrow deflected
	# by that blade. Combat still applies both contacts independently.
	for old in effects:
		if old.get("target", 0) == id and old.time < JOIN_WINDOW:
			old.label = str(int(old.label) + amount)
			old.finish = defeated
			old.time = 0.0
			return
	_caption(str(amount), actor.position, -1 if hurt else 1, id, Color("#ff8075") if hurt else Art.GOLD, defeated)

func _caption(label: String, at: Vector2, side: int, id: int, tint: Color, finish: bool) -> void:
	# Ability names are wider than the old 120 px number plate. Reserve the
	# entire glyph run and the scale overshoot, including its rising path.
	var width := maxf(120,ceilf(font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,33).x)+4) if id==0 else 120.0
	var margin := (width-120)*0.56
	var position_limit := Vector2.ONE * LIMIT - LABEL_HALF - Vector2(7+margin, 0)
	var anchor := Vector2.ZERO
	# Reserve the entire upward movement, including at a corner.
	var lo := -position_limit + Vector2.DOWN * RISE
	var clearance := -1.0
	var fighters: Array = active_orbs.call() if active_orbs.is_valid() else []
	for offset in [Vector2(76, -78), Vector2(-76, -78), Vector2(0, -132),
			Vector2(104, -134), Vector2(-104, -134), Vector2(77, 115), Vector2(-77, 115),
			Vector2(0, 152), Vector2(151, -49), Vector2(-151, -49), Vector2(157, 132), Vector2(-157, 132),
			Vector2(196, -75), Vector2(-196, -75), Vector2(206, 127), Vector2(-206, 127),
			Vector2(43, -205), Vector2(-43, -205), Vector2(43, 216), Vector2(-43, 216)]:
		var candidate := (at + Vector2(offset.x * side, offset.y)).clamp(lo, position_limit)
		var gap := candidate.distance_to(at) / 80.0
		# Steer clear of the faces at contact and as the label rises.
		for fighter: RigidBody2D in fighters:
			var from: Vector2 = fighter.position - candidate
			var to := from + fighter.linear_velocity * 0.29 + Vector2.DOWN * 30
			var nearest := Geometry2D.get_closest_point_to_segment(Vector2.ZERO, from, to)
			gap = minf(gap, nearest.length() / (float(fighter.radius) + 54))
		for other in effects:
			if other.has("label"):
				var space := TRAVEL_SIZE + Vector2(margin + (float(other.width)-120)*0.56,0)
				var spacing: Vector2 = (candidate - other.at).abs() / space
				gap = minf(gap, maxf(spacing.x, spacing.y))
		if gap > clearance:
			anchor = candidate
			clearance = gap
		if gap >= 1.0:
			break
	effects.append({"at": anchor, "time": 0.0, "life": 0.58, "tint": tint,
		"width": width, "label": label, "target": id, "finish": finish})

func _process(delta: float) -> void:
	if effects.is_empty():
		return
	for i in range(effects.size() - 1, -1, -1):
		var fx := effects[i]
		fx.time += delta
		if fx.time >= fx.life:
			effects.remove_at(i)
	queue_redraw()
	light.queue_redraw()
	captions.queue_redraw()

func _draw() -> void:
	for fx in effects:
		if fx.has("power"):
			_particles(fx)
		elif fx.has("ink"):
			_accent(fx)
	draw_set_transform(Vector2.ZERO)

func _accent(fx: Dictionary) -> void:
	var t: float = fx.time/fx.life
	var travel := 1.0 - (1.0-t)*(1.0-t)
	var size := Vector2.ONE * float(fx.size) * (0.64 + travel*0.58)
	var angle: float = fx.angle
	match fx.key:
		"jelly":
			size *= Vector2(1.0 + 0.32*travel, 1.0 - 0.64*travel)
		"crag":
			size *= 1.0 + 0.18*sin(t*PI)
		"whip":
			angle += travel*1.65 - 0.8
		"wildfire","pinflare":
			angle += travel * 0.95
		"wisp","fuse":
			size.y *= 1.0 - travel*0.53
		"mooncap":
			size.y *= 0.86 + 0.28*sin(t*PI)
	draw_set_transform(fx.at + fx.drift*travel,angle)
	draw_texture_rect(fx.ink,Rect2(-size*0.5,size),false,Color(1,1,1,1-t*t))

func _draw_captions() -> void:
	for fx in effects:
		if fx.has("label"):
			var t: float = fx.time / fx.life
			var size := 33 if fx.target == 0 else (48 if fx.finish else 41)
			var center: Vector2 = fx.at + Vector2.UP * RISE * ease(t, 0.6)
			captions.draw_set_transform(center, 0.0, Vector2.ONE * (1 + 0.12 * sin(minf(1, t * 3) * PI)))
			var opacity := minf(1, (1 - t) * 4)
			var left := Vector2(-float(fx.width)*0.5,13)
			if fx.get("recovery",false):
				captions.draw_texture_rect(Art.sprite("gear/silver"), Rect2(-59,-20,38,38), false, Color(1,1,1,opacity))
				left.x += 18
			captions.draw_string_outline(font, left, fx.label, HORIZONTAL_ALIGNMENT_CENTER, fx.width, size, 10, Color(Art.INK, opacity))
			captions.draw_string(font, left, fx.label, HORIZONTAL_ALIGNMENT_CENTER, fx.width, size, Color(fx.tint, opacity))

func _particles(fx: Dictionary) -> void:
	var t: float = fx.time / fx.life
	var power: float = fx.power
	var color: Color = fx.tint
	var angle: float = fx.angle
	draw_set_transform(fx.at, angle)
	if power >= 0.85:
		var cut := (68 + 88 * sqrt(t)) * power
		draw_texture_rect(CUT, Rect2(-cut * 0.55, -cut * 0.30, cut, cut * 0.60), false, Color(color.lerp(Color.WHITE, 0.36), pow(1 - t, 2)))
	var r := 65 * power * (1 - t)
	draw_texture_rect(Art.GLOW, Rect2(-r, -r, 2 * r, 2 * r), false, Color(color, 0.83))
	if power > 1.5:
		var radius := 28 + 126 * ease(t, 0.46)
		draw_set_transform(fx.at, angle + t * 0.6)
		draw_texture_rect(Art.SHATTER, Rect2(-radius, -radius, radius * 2, radius * 2), false, Color(color, 1.0 - t))
	if t < 0.36:
		var h := 36 * power * (1.0 - t / 0.36)
		draw_texture_rect(IMPACT, Rect2(-r, -h, r * 2, 2 * h), false, color.lerp(Color.WHITE, 0.76))
	for i in (10 if power > 1.5 else 5):
		draw_set_transform(fx.at, angle + 2.4 * i)
		var d := (14 + sqrt(t) * (56 + i % 3 * 14)) * power
		var w := power * (1 - t) * (34 + 9 * (i % 2))
		draw_texture_rect(SPARK, Rect2(d - w, -w * 0.14, w, w * 0.28), false, color)
