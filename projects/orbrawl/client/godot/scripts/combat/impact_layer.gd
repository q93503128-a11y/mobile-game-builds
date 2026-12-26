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

func _ready() -> void:
	z_index = 8

func clear() -> void:
	effects.clear()
	queue_redraw()

func burst(at: Vector2, tint: Color, power: float, angle := 0.0) -> void:
	if effects.size() >= 52:
		return
	effects.append({"at": at, "time": 0.0, "life": 0.19 + power * 0.055,
		"power": power, "tint": tint, "angle": angle})

func word(label: String, at: Vector2, color := Art.CYAN) -> void:
	_caption(label, at, -1, 0, color, false)

func parry(at: Vector2) -> void:
	burst(at, Art.CYAN, 1.25, -0.67)
	_caption("반격", at, -1, 0, Art.CYAN, false)

func hit(actor: Node2D, dir: Vector2, tint: Color, amount: int, hurt: bool, defeated: bool) -> void:
	var point := actor.position - dir * float(actor.radius) * 0.88
	burst(point, tint, 0.93, dir.angle() - 0.65)
	if defeated:
		burst(actor.position, Art.GOLD, 1.9, dir.angle())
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
	var position_limit := Vector2.ONE * LIMIT - LABEL_HALF - Vector2(7, 0)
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
				var spacing: Vector2 = (candidate - other.at).abs() / TRAVEL_SIZE
				gap = minf(gap, maxf(spacing.x, spacing.y))
		if gap > clearance:
			anchor = candidate
			clearance = gap
		if gap >= 1.0:
			break
	effects.append({"at": anchor, "time": 0.0, "life": 0.58, "tint": tint,
		"label": label, "target": id, "finish": finish})

func _process(delta: float) -> void:
	if effects.is_empty():
		return
	for i in range(effects.size() - 1, -1, -1):
		var fx := effects[i]
		fx.time += delta
		if fx.time >= fx.life:
			effects.remove_at(i)
	queue_redraw()

func _draw() -> void:
	for fx in effects:
		if not fx.has("label"):
			_particles(fx)
	draw_set_transform(Vector2.ZERO)
	for fx in effects:
		if fx.has("label"):
			var t: float = fx.time / fx.life
			var size := 33 if fx.target == 0 else (48 if fx.finish else 41)
			var center: Vector2 = fx.at + Vector2.UP * RISE * ease(t, 0.6)
			draw_set_transform(center, 0.0, Vector2.ONE * (1 + 0.12 * sin(minf(1, t * 3) * PI)))
			var opacity := minf(1, (1 - t) * 4)
			draw_string_outline(font, Vector2(-60, 13), fx.label, HORIZONTAL_ALIGNMENT_CENTER, 120, size, 10, Color(Art.INK, opacity))
			draw_string(font, Vector2(-60, 13), fx.label, HORIZONTAL_ALIGNMENT_CENTER, 120, size, Color(fx.tint, opacity))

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
