extends Control

@export var kind: String = "home"
@export var tint: Color = Color("#9fe8d3")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var c := get_size() * 0.5
	var s := minf(get_size().x, get_size().y) * 0.36
	var w := maxf(2.0, s * 0.12)
	match kind:
		"shop":
			draw_line(c + Vector2(-s * 0.48, -s * 0.10), c + Vector2(-s * 0.32, s * 0.48), tint, w)
			draw_line(c + Vector2(-s * 0.32, s * 0.48), c + Vector2(s * 0.34, s * 0.48), tint, w)
			draw_line(c + Vector2(s * 0.34, s * 0.48), c + Vector2(s * 0.48, -s * 0.10), tint, w)
			draw_line(c + Vector2(-s * 0.48, -s * 0.10), c + Vector2(s * 0.48, -s * 0.10), tint, w)
			draw_arc(c + Vector2(-s * 0.18, -s * 0.20), s * 0.20, PI, TAU, 18, tint, w)
			draw_circle(c + Vector2(-s * 0.22, s * 0.70), w * 0.65, tint)
			draw_circle(c + Vector2(s * 0.24, s * 0.70), w * 0.65, tint)
		"gear":
			var pts := PackedVector2Array([c + Vector2(0, -s * 0.56), c + Vector2(s * 0.48, -s * 0.31), c + Vector2(s * 0.40, s * 0.23), c + Vector2(0, s * 0.58), c + Vector2(-s * 0.40, s * 0.23), c + Vector2(-s * 0.48, -s * 0.31)])
			draw_polyline(pts, tint, w, true)
			draw_line(c + Vector2(-s * 0.24, 0), c + Vector2(0, s * 0.22), tint, w)
			draw_line(c + Vector2(0, s * 0.22), c + Vector2(s * 0.27, -s * 0.18), tint, w)
		"home":
			var pts := PackedVector2Array([c + Vector2(-s * 0.58, -s * 0.02), c, c + Vector2(s * 0.58, -s * 0.02), c + Vector2(s * 0.47, -s * 0.02), c + Vector2(s * 0.47, s * 0.52), c + Vector2(-s * 0.47, s * 0.52), c + Vector2(-s * 0.47, -s * 0.02)])
			draw_polyline(pts, tint, w, true)
			draw_rect(Rect2(c + Vector2(-s * 0.13, s * 0.18), Vector2(s * 0.26, s * 0.34)), tint, false, w)
		"adventure":
			draw_line(c + Vector2(-s * 0.5, -s * 0.42), c + Vector2(-s * 0.06, -s * 0.56), tint, w)
			draw_line(c + Vector2(-s * 0.06, -s * 0.56), c + Vector2(s * 0.16, -s * 0.36), tint, w)
			draw_line(c + Vector2(s * 0.16, -s * 0.36), c + Vector2(s * 0.5, -s * 0.5), tint, w)
			draw_line(c + Vector2(-s * 0.5, -s * 0.42), c + Vector2(-s * 0.5, s * 0.46), tint, w)
			draw_line(c + Vector2(s * 0.5, -s * 0.5), c + Vector2(s * 0.5, s * 0.37), tint, w)
			draw_line(c + Vector2(-s * 0.5, s * 0.46), c + Vector2(-s * 0.06, s * 0.28), tint, w)
			draw_line(c + Vector2(-s * 0.06, s * 0.28), c + Vector2(s * 0.16, s * 0.48), tint, w)
			draw_circle(c + Vector2(0.22 * s, 0.02 * s), w * 1.3, tint)
		"growth":
			draw_line(c + Vector2(-s * 0.48, s * 0.52), c + Vector2(s * 0.50, s * 0.52), tint, w)
			draw_line(c + Vector2(-s * 0.48, s * 0.52), c + Vector2(-s * 0.48, -s * 0.42), tint, w)
			draw_rect(Rect2(c + Vector2(-s * 0.30, s * 0.12), Vector2(s * 0.16, s * 0.40)), tint, true)
			draw_rect(Rect2(c + Vector2(-s * 0.04, -s * 0.10), Vector2(s * 0.16, s * 0.62)), tint, true)
			draw_rect(Rect2(c + Vector2(s * 0.22, -s * 0.38), Vector2(s * 0.16, s * 0.90)), tint, true)
		"reward":
			draw_rect(Rect2(c + Vector2(-s * 0.42, -s * 0.02), Vector2(s * 0.84, s * 0.56)), tint, false, w)
			draw_rect(Rect2(c + Vector2(-s * 0.48, -s * 0.20), Vector2(s * 0.96, s * 0.20)), tint, false, w)
			draw_line(c, c + Vector2(0, s * 0.54), tint, w)
			draw_arc(c + Vector2(-s * 0.12, -s * 0.30), s * 0.18, PI, TAU, 18, tint, w)
			draw_arc(c + Vector2(s * 0.12, -s * 0.30), s * 0.18, PI, TAU, 18, tint, w)
		"offer":
			draw_rounded_rect(Rect2(c + Vector2(-s * 0.45, -s * 0.28), Vector2(s * 0.90, s * 0.64)), Color(tint, 0.17), w, tint)
			draw_line(c + Vector2(-s * 0.25, -s * 0.28), c + Vector2(-s * 0.25, -s * 0.45), tint, w)
			draw_line(c + Vector2(s * 0.25, -s * 0.28), c + Vector2(s * 0.25, -s * 0.45), tint, w)
			draw_line(c + Vector2(-s * 0.25, -s * 0.45), c + Vector2(s * 0.25, -s * 0.45), tint, w)
		_:
			draw_circle(c, s * 0.48, tint)

func draw_rounded_rect(rect: Rect2, fill: Color, width: float, border: Color) -> void:
	draw_rect(rect, fill, true)
	draw_rect(rect, border, false, width)
