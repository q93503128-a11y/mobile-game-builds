extends Control

var seed: int = 17

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var size := get_size()
	var top := Color("#1b5270")
	var bottom := Color("#081a31")
	var bands := 56
	for i in range(bands):
		var y0 := size.y * float(i) / bands
		var y1 := size.y * float(i + 1) / bands + 1.0
		var mix := float(i) / maxf(float(bands - 1), 1.0)
		draw_rect(Rect2(0, y0, size.x, y1 - y0), top.lerp(bottom, mix), true)
	var halo := Vector2(size.x * 0.5, size.y * 0.39)
	for i in range(12, 0, -1):
		var radius := size.x * (0.075 + float(i) * 0.046)
		draw_circle(halo, radius, Color(0.40, 0.81, 0.77, 0.006 + float(12 - i) * 0.0015))
	for i in range(22):
		var angle := -PI * 0.92 + PI * 0.84 * float(i) / 21.0
		var ray := Vector2.RIGHT.rotated(angle)
		var side := ray.rotated(0.028)
		var points := PackedVector2Array([halo + ray * size.x * 0.12, halo + ray * size.x * 0.82, halo + side * size.x * 0.82])
		draw_colored_polygon(points, Color(0.70, 0.92, 0.83, 0.014))
	_draw_hills(size)
	_draw_ruined_arch(size)
	for i in range(20):
		var x := size.x * (0.055 + float((i * 37) % 89) / 100.0)
		var y := size.y * (0.045 + float((i * 53) % 82) / 100.0)
		var radius := 0.8 + float(i % 4) * 0.42
		var tint := Color(0.79, 0.94, 0.88, 0.14 + float(i % 3) * 0.035)
		draw_circle(Vector2(x, y), radius, tint)
		if i % 5 == 0:
			draw_line(Vector2(x - 4, y), Vector2(x + 4, y), Color(tint, 0.26), 1.0)
			draw_line(Vector2(x, y - 4), Vector2(x, y + 4), Color(tint, 0.26), 1.0)
	draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), Color(0.90, 0.73, 0.43, 0.42), 1.0)

func _draw_hills(size: Vector2) -> void:
	var far := PackedVector2Array([
		Vector2(0, size.y * 0.69), Vector2(size.x * 0.12, size.y * 0.64),
		Vector2(size.x * 0.23, size.y * 0.70), Vector2(size.x * 0.38, size.y * 0.61),
		Vector2(size.x * 0.55, size.y * 0.68), Vector2(size.x * 0.73, size.y * 0.59),
		Vector2(size.x * 0.87, size.y * 0.67), Vector2(size.x, size.y * 0.62),
		Vector2(size.x, size.y), Vector2(0, size.y)
	])
	draw_colored_polygon(far, Color(0.035, 0.15, 0.22, 0.28))
	var near := PackedVector2Array([
		Vector2(0, size.y * 0.81), Vector2(size.x * 0.17, size.y * 0.75),
		Vector2(size.x * 0.31, size.y * 0.81), Vector2(size.x * 0.49, size.y * 0.73),
		Vector2(size.x * 0.66, size.y * 0.80), Vector2(size.x * 0.83, size.y * 0.72),
		Vector2(size.x, size.y * 0.79), Vector2(size.x, size.y), Vector2(0, size.y)
	])
	draw_colored_polygon(near, Color(0.025, 0.10, 0.17, 0.48))

func _draw_ruined_arch(size: Vector2) -> void:
	var center_x := size.x * 0.5
	var base := size.y * 0.78
	var outer_rx := size.x * 0.34
	var outer_ry := size.y * 0.25
	var inner_rx := outer_rx * 0.78
	var inner_ry := outer_ry * 0.84
	var outer := _arch_points(center_x, base, outer_rx, outer_ry)
	draw_colored_polygon(outer, Color(0.035, 0.18, 0.24, 0.28))
	var inner := _arch_points(center_x, base, inner_rx, inner_ry)
	draw_colored_polygon(inner, Color(0.055, 0.20, 0.27, 0.32))
	draw_polyline(outer, Color(0.68, 0.82, 0.70, 0.16), 2.0, true)
	for side in [-1.0, 1.0]:
		var x: float = center_x + float(side) * outer_rx * 0.88
		for row in range(4):
			var y := size.y * (0.61 + float(row) * 0.038)
			var inset := 2.0 if row % 2 == 0 else 0.0
			draw_line(Vector2(x + float(side) * inset, y), Vector2(x + float(side) * inset, y + size.y * 0.024), Color(0.82, 0.75, 0.54, 0.17), 1.2)

func _arch_points(center_x: float, base: float, radius_x: float, radius_y: float) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2(center_x - radius_x, base)])
	for i in range(25):
		var angle := PI + PI * float(i) / 24.0
		points.append(Vector2(center_x + cos(angle) * radius_x, base + sin(angle) * radius_y))
	points.append(Vector2(center_x + radius_x, base))
	return points
