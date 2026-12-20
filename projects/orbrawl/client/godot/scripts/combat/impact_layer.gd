extends Node2D

const Art := preload("res://scripts/combat/duel_art.gd")
const STAR := preload("res://assets/combat/impact.svg")
var font := Art.typeface()
var effects: Array[Dictionary] = []

func _ready() -> void:
	z_index = 8

func clear() -> void:
	effects.clear()
	queue_redraw()

func burst(at: Vector2, tint: Color, power: float) -> void:
	effects.append({"at": at, "time": 0.0, "life": 0.22, "power": power, "tint": tint})

func parry(at: Vector2) -> void:
	burst(at, Art.CYAN, 1.4)
	effects.append({"at": at, "time": 0.0, "life": 0.56, "tint": Art.CYAN,
		"label": "반격", "step": -1, "finish": false})

func hit(at: Vector2, dir: Vector2, radius: float, tint: Color, amount: float, hurt: bool, defeated: bool) -> void:
	var point := at - dir * radius * 0.8
	burst(point, tint, 1.05)
	if defeated:
		burst(at, Art.GOLD, 2.25)
	var step := -1 if hurt else 1
	var label := str(ceili(amount))
	var anchor := at + Vector2(58 * step, -radius - 18)
	anchor = anchor.clamp(Vector2(-254, -265), Vector2(254, 277))
	for prior in effects:
		if prior.has("label") and prior.time < 0.4 and prior.at.distance_to(anchor) < 92:
			anchor.x += -104 if anchor.x > 0 else 104
	effects.append({"at": anchor, "time": 0.0, "life": 0.66, "tint": Color("#ff7a75") if hurt else Art.GOLD,
		"label": label, "step": step, "finish": defeated})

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
		var t: float = fx.time / fx.life
		var at: Vector2 = fx.at
		var color: Color = fx.tint
		if fx.has("label"):
			var size := int((50 if fx.finish else 39) * (1.0 + 0.26 * sin(minf(1, t * 3) * PI)))
			var center := at + Vector2(22 * fx.step * t, -69 * ease(t, 0.6))
			center = center.clamp(Vector2(-254, -265), Vector2(254, 277)) + Vector2(-60, 13)
			var opacity := minf(1, (1 - t) * 4)
			draw_string_outline(font, center, fx.label, HORIZONTAL_ALIGNMENT_CENTER, 120, size, 11, Color(Art.INK, opacity))
			draw_string(font, center, fx.label, HORIZONTAL_ALIGNMENT_CENTER, 120, size, Color(color, opacity))
			continue
		var power: float = fx.power
		draw_arc(at, (9 + 44 * sqrt(t)) * power, 0, TAU, 36, Color(color, 1 - t), 5 * (1 - t), true)
		for i in 7:
			var dir := Vector2.from_angle(i * TAU / 7 + 0.35)
			var tip := at + dir * (31 + (42 + (i % 3) * 13) * t) * power
			draw_line(tip, tip - dir * 28 * power * (1 - t), Color(color, 1 - t), 4 * power, true)
		var r := 61 * power * (1 - t)
		draw_texture_rect(STAR, Rect2(at - Vector2.ONE * r, Vector2.ONE * r * 2), false, color)
