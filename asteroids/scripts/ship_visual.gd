extends Node2D
## Procedurally drawn Millennium-Falcon-style freighter, top-down, forward = -Y.
## No textures: everything is drawn with primitives so it scales crisply.

# Metallic hull palette
const HULL_BASE := Color(0.62, 0.64, 0.68)
const HULL_LIGHT := Color(0.80, 0.82, 0.86)
const HULL_DARK := Color(0.34, 0.36, 0.40)
const PANEL_LINE := Color(0.24, 0.25, 0.28)
const COCKPIT := Color(0.45, 0.72, 0.95)
const COCKPIT_HI := Color(0.85, 0.95, 1.0)
const DISH := Color(0.50, 0.53, 0.58)
const GLOW := Color(0.45, 0.75, 1.0)

const R := 20.0                 # saucer radius
const CENTER := Vector2(0, 3)   # disc sits slightly back so the fork leads

var thrusting := false:
	set(value):
		if value == thrusting:
			return
		thrusting = value
		queue_redraw()

func _draw() -> void:
	_draw_engine_glow()
	_draw_mandibles()
	_draw_hull()
	_draw_details()
	_draw_cockpit()

func _draw_engine_glow() -> void:
	# Rear thruster band; always faintly lit, flares when accelerating.
	var base_y := CENTER.y + R - 2.0
	var intensity := 1.0 if thrusting else 0.35
	for i in 4:
		var t := float(i) / 4.0
		var w := lerpf(15.0, 4.0, t)
		var h := lerpf(5.0, 14.0, t) * (1.0 + (0.6 if thrusting else 0.0))
		var a := lerpf(0.10, 0.55, t) * intensity
		_draw_ellipse(Vector2(0, base_y + h * 0.35), w, h, Color(GLOW.r, GLOW.g, GLOW.b, a))
	# Bright engine slit
	draw_line(Vector2(-13, base_y), Vector2(13, base_y),
		Color(0.7, 0.9, 1.0, 0.35 + 0.5 * intensity), 3.0, true)

func _draw_mandibles() -> void:
	# Two forward docking prongs with a central notch — the Falcon's "jaw".
	var left := PackedVector2Array([
		Vector2(-13, -12), Vector2(-3, -13), Vector2(-4, -31), Vector2(-14, -27)])
	var right := PackedVector2Array([
		Vector2(3, -13), Vector2(13, -12), Vector2(14, -27), Vector2(4, -31)])
	draw_colored_polygon(left, HULL_LIGHT)
	draw_colored_polygon(right, HULL_LIGHT)
	# Prong tips (mandible caps)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-14, -27), Vector2(-4, -31), Vector2(-6, -35), Vector2(-14, -32)]), HULL_DARK)
	draw_colored_polygon(PackedVector2Array([
		Vector2(4, -31), Vector2(14, -27), Vector2(14, -32), Vector2(6, -35)]), HULL_DARK)
	# Panel seams down the prongs
	draw_line(Vector2(-9, -14), Vector2(-9, -29), PANEL_LINE, 1.0, true)
	draw_line(Vector2(9, -14), Vector2(9, -29), PANEL_LINE, 1.0, true)

func _draw_hull() -> void:
	# Main saucer with a soft top-left highlight for volume.
	draw_circle(CENTER, R, HULL_BASE)
	draw_circle(CENTER + Vector2(-5, -5), R - 5.0, HULL_LIGHT.lerp(HULL_BASE, 0.4))
	# Rim
	draw_arc(CENTER, R, 0.0, TAU, 48, HULL_DARK, 2.0, true)

func _draw_details() -> void:
	# Concentric hull rings
	draw_arc(CENTER, R - 4.0, 0.0, TAU, 40, PANEL_LINE, 1.0, true)
	draw_arc(CENTER, R * 0.55, 0.0, TAU, 32, PANEL_LINE, 1.0, true)
	# Radial panel seams
	for i in 8:
		var ang := (TAU / 8.0) * i + 0.2
		var a := CENTER + Vector2(cos(ang), sin(ang)) * (R * 0.55)
		var b := CENTER + Vector2(cos(ang), sin(ang)) * (R - 4.0)
		draw_line(a, b, PANEL_LINE, 1.0, true)
	# Central sensor dish (the round dish is offset, like the real Falcon)
	var dish_c := CENTER + Vector2(-6, -1)
	draw_circle(dish_c, 5.0, DISH)
	draw_circle(dish_c, 5.0 * 0.5, HULL_DARK)
	draw_line(dish_c, dish_c + Vector2(0, -6), HULL_LIGHT, 1.0, true)

func _draw_cockpit() -> void:
	# Cockpit pod juts off the front-right on a short neck.
	var neck_a := CENTER + Vector2(11, -6)
	var pod := Vector2(17, -11)
	draw_line(neck_a, pod, HULL_LIGHT, 6.0, true)
	draw_circle(pod, 5.0, HULL_DARK)
	draw_circle(pod, 3.6, COCKPIT)
	draw_circle(pod + Vector2(-1, -1), 1.4, COCKPIT_HI)

func _draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var seg := 20
	for i in seg:
		var a := (TAU / seg) * i
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)
