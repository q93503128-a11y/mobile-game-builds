extends Control

@export var kind: String = "home"
@export var tint: Color = Color("#ffd15f")

const INK := Color("#172642")
const WHITE := Color("#fff5d8")
const GOLD := Color("#ffd45e")
const RED := Color("#f35a5d")
const BLUE := Color("#62c9ee")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var center := size * 0.5
	var r := minf(size.x, size.y) * 0.42
	var line := maxf(1.4, r * 0.105)
	match kind:
		"logo":
			draw_circle(center + Vector2(0, 2), r * 0.92, INK)
			draw_circle(center, r * 0.80, Color("#6849d8"))
			draw_circle(center + Vector2(-r * 0.15, -r * 0.12), r * 0.54, Color("#252b81"))
			draw_circle(center + Vector2(-r * 0.32, -r * 0.30), r * 0.18, Color("#58e8f4"))
			draw_arc(center, r * 1.02, -0.25, 2.6, 32, GOLD, line * 0.68)
			draw_arc(center, r * 1.02, 2.9, 5.78, 32, Color("#ffe9a4"), line * 0.68)
			draw_circle(center + Vector2(r * 0.84, -r * 0.37), line * 1.2, WHITE)
		"avatar":
			draw_circle(center + Vector2(0, 2), r * 1.12, INK)
			draw_circle(center, r, Color("#bed9ff"))
			draw_circle(center + Vector2(-r * 0.14, -r * 0.12), r * 0.72, Color("#f8fbff"))
			draw_circle(center + Vector2(-r * 0.30, -r * 0.36), r * 0.13, WHITE)
			for side in [-1.0, 1.0]:
				draw_circle(center + Vector2(side * r * 0.29, -r * 0.03), r * 0.09, INK)
			draw_arc(center + Vector2(0, r * 0.12), r * 0.22, 0.18, PI - 0.18, 20, INK, line)
			var scarf := PackedVector2Array([center + Vector2(-r * 0.9, r * 0.25), center + Vector2(-r * 0.55, r * 0.46), center + Vector2(0, r * 0.42), center + Vector2(r * 0.74, r * 0.22), center + Vector2(r * 0.44, r * 0.67), center + Vector2(-r * 0.2, r * 0.67), center + Vector2(-r * 0.72, r * 0.58)])
			_outline(scarf, RED, INK, line)
		"gold":
			draw_circle(center + Vector2(0, 2), r * 0.95, INK)
			draw_circle(center, r * 0.88, Color("#e88d22"))
			draw_circle(center, r * 0.72, GOLD)
			draw_arc(center, r * 0.60, 0, TAU, 40, Color("#fff0a7"), line * 0.45)
			draw_circle(center + Vector2(-r * 0.32, -r * 0.34), r * 0.12, WHITE)
			draw_arc(center, r * 0.30, 0.4, 2.7, 18, Color("#f5a52b"), line)
		"gem":
			var p := PackedVector2Array([center + Vector2(0, -r), center + Vector2(r * 0.72, -r * 0.32), center + Vector2(r * 0.62, r * 0.42), center + Vector2(0, r), center + Vector2(-r * 0.62, r * 0.42), center + Vector2(-r * 0.72, -r * 0.32)])
			_outline(p, Color("#a837d7"), INK, line)
			draw_colored_polygon(PackedVector2Array([p[0], p[1], center, p[5]]), Color("#efb7ff"))
			draw_colored_polygon(PackedVector2Array([p[1], p[2], p[3], center]), Color("#8d45e8"))
			draw_colored_polygon(PackedVector2Array([p[3], p[4], p[5], center]), Color("#682cc4"))
			draw_line(p[0], center, WHITE, line * 0.42)
		"parts":
			_draw_medallion(center, r, Color("#6de2a1"), line)
			draw_circle(center, r * 0.22, Color("#1d805b"))
			draw_circle(center + Vector2(-r * 0.28, -r * 0.38), r * 0.10, Color("#d7ffe1"))
		"power":
			_draw_sword(center + Vector2(-r * 0.24, 0), -0.72, r, line)
			_draw_sword(center + Vector2(r * 0.24, 0), PI + 0.72, r, line)
		"shop":
			var awning := PackedVector2Array([center + Vector2(-r, -r * 0.12), center + Vector2(r, -r * 0.12), center + Vector2(r * 0.78, r * 0.25), center + Vector2(-r * 0.78, r * 0.25)])
			_outline(awning, Color("#f8f4ea"), INK, line)
			for i in range(4):
				var x0 := -r + float(i) * r * 0.5
				draw_colored_polygon(PackedVector2Array([center + Vector2(x0, -r * 0.10), center + Vector2(x0 + r * 0.35, -r * 0.10), center + Vector2(x0 + r * 0.27, r * 0.22), center + Vector2(x0 - r * 0.08, r * 0.22)]), RED if i % 2 == 0 else WHITE)
			draw_rect(Rect2(center + Vector2(-r * 0.72, r * 0.23), Vector2(r * 1.44, r * 0.76)), Color("#e9f1f7"), true)
			draw_rect(Rect2(center + Vector2(-r * 0.72, r * 0.23), Vector2(r * 1.44, r * 0.76)), INK, false, line)
			draw_rect(Rect2(center + Vector2(-r * 0.17, r * 0.42), Vector2(r * 0.34, r * 0.57)), Color("#58b8dd"), true)
		"gear":
			var plate := PackedVector2Array([center + Vector2(-r * 0.8, -r * 0.72), center + Vector2(0, -r), center + Vector2(r * 0.8, -r * 0.72), center + Vector2(r * 0.66, r * 0.26), center + Vector2(0, r), center + Vector2(-r * 0.66, r * 0.26)])
			_outline(plate, Color("#bcaeff"), INK, line)
			draw_line(center + Vector2(-r * 0.55, -r * 0.55), center + Vector2(0, r * 0.62), Color("#e5ddff"), line * 0.65)
			draw_line(center + Vector2(r * 0.55, -r * 0.55), center + Vector2(0, r * 0.62), Color("#8975d5"), line * 0.65)
			draw_line(center + Vector2(-r * 0.68, r * 0.12), center + Vector2(r * 0.68, r * 0.12), INK, line * 0.55)
		"home":
			var roof := PackedVector2Array([center + Vector2(-r, -r * 0.06), center, center + Vector2(r, -r * 0.06), center + Vector2(r * 0.76, r * 0.10), center + Vector2(-r * 0.76, r * 0.10)])
			_outline(roof, Color("#ec5149"), INK, line)
			var wall := PackedVector2Array([center + Vector2(-r * 0.64, r * 0.02), center + Vector2(r * 0.64, r * 0.02), center + Vector2(r * 0.64, r * 0.82), center + Vector2(-r * 0.64, r * 0.82)])
			_outline(wall, Color("#fff0d5"), INK, line)
			draw_rect(Rect2(center + Vector2(-r * 0.18, r * 0.38), Vector2(r * 0.36, r * 0.46)), Color("#a96642"), true)
			draw_circle(center + Vector2(0, r * 0.39), r * 0.08, GOLD)
		"adventure":
			draw_circle(center, r * 0.91, INK)
			draw_circle(center, r * 0.78, Color("#55bce6"))
			draw_circle(center, r * 0.62, Color("#d9eff5"))
			draw_arc(center, r * 0.76, 0.25, 3.0, 30, Color("#fff4c9"), line * 0.5)
			var north := PackedVector2Array([center + Vector2(0, -r * 0.62), center + Vector2(r * 0.24, r * 0.1), center, center + Vector2(-r * 0.24, r * 0.1)])
			_outline(north, Color("#f46b53"), INK, line * 0.42)
			var south := PackedVector2Array([center + Vector2(0, r * 0.62), center + Vector2(-r * 0.22, -r * 0.08), center, center + Vector2(r * 0.22, -r * 0.08)])
			_outline(south, Color("#fcfcf4"), INK, line * 0.42)
		"growth":
			draw_line(center + Vector2(-r, r * 0.72), center + Vector2(r, r * 0.72), INK, line * 1.2)
			for i in range(3):
				var bar_h := r * (0.45 + float(i) * 0.24)
				var bx := center.x - r * 0.77 + float(i) * r * 0.58
				draw_rect(Rect2(Vector2(bx, center.y + r * 0.68 - bar_h), Vector2(r * 0.40, bar_h)), [Color("#f3bb43"), Color("#53d27f"), Color("#43c1e6")][i], true)
				draw_rect(Rect2(Vector2(bx, center.y + r * 0.68 - bar_h), Vector2(r * 0.40, bar_h)), INK, false, line * 0.45)
			draw_polyline(PackedVector2Array([center + Vector2(-r * 0.75, -r * 0.15), center + Vector2(-r * 0.10, -r * 0.53), center + Vector2(r * 0.38, -r * 0.26), center + Vector2(r * 0.76, -r * 0.77)]), Color("#92f849"), line * 1.1, true)
		"reward", "offer", "chest":
			_draw_chest(center, r, kind == "offer", line)
		"mail":
			var env := PackedVector2Array([center + Vector2(-r, -r * 0.62), center + Vector2(r, -r * 0.62), center + Vector2(r, r * 0.62), center + Vector2(-r, r * 0.62)])
			_outline(env, Color("#fff0e7"), INK, line)
			draw_polyline(PackedVector2Array([center + Vector2(-r * 0.86, -r * 0.45), center, center + Vector2(r * 0.86, -r * 0.45)]), Color("#b16ad7"), line * 0.72, true)
			draw_line(center + Vector2(-r * 0.90, r * 0.48), center + Vector2(-r * 0.15, -r * 0.07), Color("#dfb9ef"), line * 0.6)
			draw_line(center + Vector2(r * 0.90, r * 0.48), center + Vector2(r * 0.15, -r * 0.07), Color("#dfb9ef"), line * 0.6)
		"trophy":
			draw_rect(Rect2(center + Vector2(-r * 0.16, r * 0.30), Vector2(r * 0.32, r * 0.56)), Color("#d98922"), true)
			var cup := PackedVector2Array([center + Vector2(-r * 0.58, -r * 0.78), center + Vector2(r * 0.58, -r * 0.78), center + Vector2(r * 0.45, r * 0.08), center + Vector2(0, r * 0.42), center + Vector2(-r * 0.45, r * 0.08)])
			_outline(cup, GOLD, INK, line)
			draw_arc(center + Vector2(-r * 0.55, -r * 0.25), r * 0.33, -1.4, 1.35, 20, Color("#fff0a8"), line * 0.65)
			draw_arc(center + Vector2(r * 0.55, -r * 0.25), r * 0.33, 1.8, 4.55, 20, Color("#fff0a8"), line * 0.65)
		"guild":
			var shield := PackedVector2Array([center + Vector2(-r * 0.83, -r * 0.84), center + Vector2(r * 0.83, -r * 0.84), center + Vector2(r * 0.67, r * 0.18), center + Vector2(0, r), center + Vector2(-r * 0.67, r * 0.18)])
			_outline(shield, Color("#2879c4"), INK, line)
			var star := PackedVector2Array()
			for i in range(10):
				var a := -PI * 0.5 + TAU * float(i) / 10.0
				var radius := r * (0.45 if i % 2 == 0 else 0.22)
				star.append(center + Vector2(cos(a), sin(a)) * radius)
			_outline(star, GOLD, Color("#9b5919"), line * 0.45)
		"event":
			draw_line(center + Vector2(-r * 0.60, r * 0.92), center + Vector2(-r * 0.60, -r * 0.94), Color("#805138"), line * 0.8)
			var flag := PackedVector2Array([center + Vector2(-r * 0.48, -r * 0.8), center + Vector2(r * 0.96, -r * 0.60), center + Vector2(r * 0.66, -r * 0.03), center + Vector2(-r * 0.48, -r * 0.22)])
			_outline(flag, Color("#ec5353"), INK, line * 0.7)
			draw_circle(center + Vector2(r * 0.18, -r * 0.42), r * 0.16, GOLD)
		"calendar":
			draw_rect(Rect2(center + Vector2(-r * 0.82, -r * 0.68), Vector2(r * 1.64, r * 1.5)), Color("#f8f3e8"), true)
			draw_rect(Rect2(center + Vector2(-r * 0.82, -r * 0.68), Vector2(r * 1.64, r * 1.5)), INK, false, line)
			draw_rect(Rect2(center + Vector2(-r * 0.82, -r * 0.68), Vector2(r * 1.64, r * 0.4)), Color("#ed5b53"), true)
			for i in range(3):
				draw_circle(center + Vector2(-r * 0.40 + float(i) * r * 0.40, r * 0.04), r * 0.10, Color("#76b8e3"))
			draw_polyline(PackedVector2Array([center + Vector2(-r * 0.35, r * 0.50), center + Vector2(-r * 0.08, r * 0.73), center + Vector2(r * 0.42, r * 0.30)]), Color("#4fb775"), line * 0.95, true)
		"quest":
			var scroll := PackedVector2Array([center + Vector2(-r * 0.62, -r * 0.7), center + Vector2(r * 0.57, -r * 0.62), center + Vector2(r * 0.48, r * 0.58), center + Vector2(-r * 0.55, r * 0.7)])
			_outline(scroll, Color("#f7e6bb"), INK, line)
			for i in range(3):
				draw_line(center + Vector2(-r * 0.28, -r * 0.25 + float(i) * r * 0.29), center + Vector2(r * 0.30, -r * 0.21 + float(i) * r * 0.29), Color("#b37b46"), line * 0.55)
		"laurel":
			_draw_medallion(center, r, Color("#e5ad36"), line)
			draw_circle(center, r * 0.38, Color("#ed9b29"))
			var star2 := PackedVector2Array()
			for j in range(10):
				var ang := -PI * 0.5 + TAU * float(j) / 10.0
				var rad := r * (0.34 if j % 2 == 0 else 0.17)
				star2.append(center + Vector2(cos(ang), sin(ang)) * rad)
			draw_colored_polygon(star2, GOLD)
		"menu":
			draw_circle(center, r, Color("#77c7ec"))
			draw_circle(center, r * 0.84, Color("#273d63"))
			for i in range(3):
				draw_circle(center + Vector2(-r * 0.48, -r * 0.46 + float(i) * r * 0.46), r * 0.13, WHITE)
				draw_line(center + Vector2(-r * 0.12, -r * 0.46 + float(i) * r * 0.46), center + Vector2(r * 0.55, -r * 0.46 + float(i) * r * 0.46), WHITE, line * 0.65)
		_:
			draw_circle(center, r * 0.84, tint)
			draw_circle(center, r * 0.58, WHITE)

func _draw_sword(center: Vector2, angle: float, radius: float, line: float) -> void:
	var dir := Vector2.RIGHT.rotated(angle)
	var side := dir.orthogonal()
	var base := center - dir * radius * 0.68
	var tip := center + dir * radius * 0.74
	var blade := PackedVector2Array([base + side * radius * 0.12, tip - dir * radius * 0.18 + side * radius * 0.07, tip, tip - dir * radius * 0.18 - side * radius * 0.07, base - side * radius * 0.12])
	_outline(blade, Color("#eaf6ff"), INK, line * 0.68)
	draw_line(base + dir * radius * 0.10, tip - dir * radius * 0.22, Color("#9ec5da"), line * 0.38)
	draw_line(base + side * radius * 0.27, base - side * radius * 0.27, GOLD, line)
	draw_line(base - dir * radius * 0.34, base + dir * radius * 0.08, Color("#795136"), line * 0.86)

func _draw_medallion(center: Vector2, radius: float, fill: Color, line: float) -> void:
	draw_arc(center, radius * 0.82, 0.2, 2.85, 20, Color("#a27429"), line * 0.8)
	draw_arc(center, radius * 0.82, 3.45, 6.1, 20, Color("#a27429"), line * 0.8)
	for side in [-1.0, 1.0]:
		for i in range(4):
			var leaf := center + Vector2(side * radius * (0.48 + float(i) * 0.12), radius * (0.36 - float(i) * 0.20))
			draw_circle(leaf, radius * 0.12, fill.lerp(WHITE, 0.2))
	draw_circle(center, radius * 0.62, fill)
	draw_circle(center, radius * 0.48, Color("#fff1a1"))

func _draw_chest(center: Vector2, radius: float, rare: bool, line: float) -> void:
	var body := Rect2(center + Vector2(-radius * 0.78, -radius * 0.08), Vector2(radius * 1.56, radius * 0.91))
	var lid := PackedVector2Array([center + Vector2(-radius * 0.84, -radius * 0.12), center + Vector2(-radius * 0.67, -radius * 0.63), center + Vector2(radius * 0.67, -radius * 0.63), center + Vector2(radius * 0.84, -radius * 0.12)])
	var wood := Color("#bd6a25") if rare else Color("#d99132")
	_outline(lid, Color("#ffcb57"), INK, line * 0.8)
	draw_rect(body, wood, true)
	draw_rect(body, INK, false, line * 0.8)
	draw_rect(Rect2(body.position + Vector2(0, body.size.y * 0.44), Vector2(body.size.x, body.size.y * 0.16)), Color("#f7c852"), true)
	draw_rect(Rect2(center + Vector2(-radius * 0.13, -radius * 0.12), Vector2(radius * 0.26, radius * 0.52)), Color("#ffe083"), true)
	draw_rect(Rect2(center + Vector2(-radius * 0.15, radius * 0.06), Vector2(radius * 0.30, radius * 0.31)), Color("#efad34"), true)
	draw_circle(center + Vector2(0, radius * 0.23), radius * 0.13, Color("#fff1ba"))
	draw_circle(center + Vector2(0, radius * 0.23), radius * 0.065, Color("#bc6922"))
	draw_line(center + Vector2(-radius * 0.52, -radius * 0.48), center + Vector2(radius * 0.42, -radius * 0.48), WHITE, line * 0.35)

func _outline(points: PackedVector2Array, fill: Color, border: Color, width: float) -> void:
	draw_colored_polygon(points, fill)
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, border, width, true)
