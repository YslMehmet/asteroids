extends Area2D
## Slow-moving rocket. On contact it kills the whole asteroid outright (no
## splitting into smaller rocks) and is spent. Fired from limited rocket ammo.

const SPEED := 175.0          # much slower than a bullet (620)
const MAX_DISTANCE := 1500.0
const EXHAUST_INTERVAL := 0.05

var _distance_travelled := 0.0
var _exhaust_timer := 0.0
var _flame := 1.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _draw() -> void:
	# Flickering exhaust plume behind the rocket.
	var flame_len := 10.0 * _flame
	draw_line(Vector2(0, 8), Vector2(0, 8 + flame_len), Color(1.0, 0.55, 0.15, 0.5), 6.0, true)
	draw_line(Vector2(0, 8), Vector2(0, 8 + flame_len * 0.6), Color(1.0, 0.9, 0.5, 0.9), 3.0, true)
	# Body: a dark metal capsule.
	var body := PackedVector2Array([
		Vector2(-3, 8), Vector2(-3, -6), Vector2(0, -12), Vector2(3, -6), Vector2(3, 8)])
	draw_colored_polygon(body, Color(0.75, 0.78, 0.82))
	draw_polyline(body + PackedVector2Array([body[0]]), Color(0.3, 0.32, 0.36), 1.5, true)
	# Fins.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-3, 4), Vector2(-7, 9), Vector2(-3, 8)]), Color(0.85, 0.25, 0.2))
	draw_colored_polygon(PackedVector2Array([
		Vector2(3, 4), Vector2(7, 9), Vector2(3, 8)]), Color(0.85, 0.25, 0.2))
	# Warhead tip.
	draw_circle(Vector2(0, -10), 2.2, Color(0.9, 0.35, 0.25))

func _physics_process(delta: float) -> void:
	var step := Vector2.UP.rotated(rotation) * SPEED * delta
	position += step
	_distance_travelled += step.length()
	if _distance_travelled >= MAX_DISTANCE:
		queue_free()
		return
	# Animate the exhaust flicker.
	_exhaust_timer -= delta
	if _exhaust_timer <= 0.0:
		_exhaust_timer = EXHAUST_INTERVAL
		_flame = randf_range(0.6, 1.3)
		queue_redraw()
	_wrap_position()

func _wrap_position() -> void:
	var vp := get_viewport_rect().size
	if position.x < 0.0: position.x += vp.x
	elif position.x > vp.x: position.x -= vp.x
	if position.y < 0.0: position.y += vp.y
	elif position.y > vp.y: position.y -= vp.y

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("destroy"):
		# false = obliterate the asteroid completely rather than splitting it.
		body.destroy(false)
		queue_free()
