extends Control

var elapsed: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	var size := get_size()
	var center := Vector2(size.x * 0.5, size.y * 0.635 + sin(elapsed * 1.7) * 4.0)
	var orb_radius := minf(size.x * 0.142, 68.0)
	var platform_width := minf(size.x * 0.70, 370.0)
	var platform := Vector2(center.x, center.y + orb_radius * 0.83)
	for i in range(6, 0, -1):
		var radius := orb_radius * (1.75 + float(i) * 0.22)
		var alpha := 0.012 + float(6 - i) * 0.006
		draw_circle(center, radius, Color(0.24, 0.91, 0.76, alpha))
	for i in range(4):
		var orbit := orb_radius * (1.74 + float(i) * 0.28)
		var start := 0.18 + float(i) * 0.17
		draw_arc(center, orbit, start, PI * 0.94 + start, 72, Color(0.47, 0.91, 0.80, 0.13 - float(i) * 0.018), 1.3)
	_draw_oval(platform + Vector2(0, 26), Vector2(platform_width * 0.54, 22), Color(0.01, 0.06, 0.11, 0.56))
	_draw_oval(platform + Vector2(0, 9), Vector2(platform_width * 0.52, 17), Color("#092c4b"))
	_draw_oval(platform, Vector2(platform_width * 0.50, 13), Color("#296b77"))
	draw_arc(platform, platform_width * 0.49, PI, TAU, 84, Color("#d4b874"), 2.4)
	draw_arc(platform, platform_width * 0.44, PI, TAU, 84, Color("#70e2c0"), 4.0)
	draw_arc(platform + Vector2(0, 2), platform_width * 0.37, 0.08, PI - 0.08, 64, Color(0.54, 0.82, 0.91, 0.86), 2.0)
	_draw_oval(platform + Vector2(0, -4), Vector2(platform_width * 0.34, 5), Color(0.76, 1.0, 0.87, 0.45))
	for i in range(8):
		var angle := TAU * float(i) / 8.0 + elapsed * 0.025
		var point := platform + Vector2(cos(angle) * platform_width * 0.44, sin(angle) * 9.0)
		_draw_diamond(point, 3.2 if i % 2 == 0 else 2.2, Color("#f4d184"))
	for i in range(22):
		var angle := TAU * float(i) / 22.0 + elapsed * 0.10
		var orbit := orb_radius * (2.20 + float(i % 3) * 0.15)
		var dot := center + Vector2(cos(angle), sin(angle) * 0.70) * orbit
		var dot_alpha := 0.11 + 0.23 * (0.5 + 0.5 * sin(elapsed * 1.7 + float(i)))
		draw_circle(dot, 1.2 + float(i % 3) * 0.35, Color(0.72, 1.0, 0.87, dot_alpha))
	draw_circle(center + Vector2(0, 8), orb_radius + 8, Color(0.08, 0.36, 0.38, 0.36))
	draw_circle(center, orb_radius + 5, Color("#f1d18b"))
	draw_circle(center, orb_radius + 2, Color("#a2f2d4"))
	for i in range(10, 0, -1):
		var fraction := float(i) / 10.0
		var layer_color := Color("#43b98e").lerp(Color("#76e0b1"), 1.0 - fraction)
		draw_circle(center + Vector2(-orb_radius * 0.10, orb_radius * 0.05), orb_radius * fraction, layer_color)
	draw_arc(center, orb_radius * 0.86, 3.24, 5.98, 50, Color(0.10, 0.47, 0.43, 0.78), 2.0)
	draw_arc(center + Vector2(-orb_radius * 0.17, -orb_radius * 0.19), orb_radius * 0.60, 3.55, 5.50, 40, Color(0.92, 1.0, 0.83, 0.22), 1.6)
	draw_circle(center + Vector2(-orb_radius * 0.37, -orb_radius * 0.45), orb_radius * 0.13, Color(1.0, 1.0, 0.87, 0.86))
	draw_circle(center + Vector2(-orb_radius * 0.13, -orb_radius * 0.52), orb_radius * 0.045, Color(1.0, 1.0, 0.94, 0.58))
	var eye_y := center.y - orb_radius * 0.055
	for side in [-1.0, 1.0]:
		var eye := Vector2(center.x + side * orb_radius * 0.27, eye_y)
		draw_circle(eye, orb_radius * 0.073, Color("#17385a"))
		draw_circle(eye + Vector2(-1.0, -1.0), orb_radius * 0.024, Color(1.0, 1.0, 1.0, 0.85))
	draw_arc(center + Vector2(0, orb_radius * 0.15), orb_radius * 0.19, 0.18, PI - 0.18, 24, Color("#1b4962"), 2.0)
	_draw_diamond(center + Vector2(0, -orb_radius * 0.70), orb_radius * 0.10, Color("#f6d187"))
	var sword_base := center + Vector2(orb_radius * 0.84, orb_radius * 0.13)
	var sword_tip := sword_base + Vector2(orb_radius * 1.03, -orb_radius * 0.38)
	var sword_dir := (sword_tip - sword_base).normalized()
	var sword_side := sword_dir.orthogonal()
	var blade := PackedVector2Array([
		sword_base + sword_side * 7.0,
		sword_base + sword_dir * 13.0 + sword_side * 5.0,
		sword_tip - sword_dir * 9.0 + sword_side * 2.5,
		sword_tip,
		sword_tip - sword_dir * 9.0 - sword_side * 2.5,
		sword_base + sword_dir * 13.0 - sword_side * 5.0,
		sword_base - sword_side * 7.0
	])
	draw_colored_polygon(blade, Color(0.01, 0.06, 0.13, 0.52))
	draw_colored_polygon(PackedVector2Array([blade[0], blade[1], blade[2], blade[3], blade[6]]), Color("#edf9e9"))
	draw_line(sword_base + sword_dir * 13.0, sword_tip - sword_dir * 11.0, Color("#8cdbd2"), 1.6)
	draw_line(sword_base + sword_side * 12.0, sword_base - sword_side * 12.0, Color("#d9b468"), 5.0)
	draw_line(sword_base - sword_dir * 2.0, sword_base + sword_dir * 13.0, Color("#70503d"), 5.5)
	draw_circle(sword_tip, 3.2, Color("#fff2c0"))

func _draw_oval(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(64):
		var angle := TAU * float(i) / 64.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _draw_diamond(center: Vector2, radius: float, tint: Color) -> void:
	var points := PackedVector2Array([
		center + Vector2(0, -radius), center + Vector2(radius * 0.7, 0),
		center + Vector2(0, radius), center + Vector2(-radius * 0.7, 0)
	])
	draw_colored_polygon(points, tint)
