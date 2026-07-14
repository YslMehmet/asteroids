extends Area2D

const SPEED := 620.0
const MAX_DISTANCE := 850.0

# Blue laser bolt, drawn with stacked additive strokes for a glowing core.
const TIP := Vector2(0, -11)
const TAIL := Vector2(0, 7)

var _distance_travelled := 0.0

func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	body_entered.connect(_on_body_entered)

func _draw() -> void:
	# Outer halo -> core; additive blending fuses them into a hot white centre.
	draw_line(TIP, TAIL, Color(0.15, 0.45, 1.0, 0.45), 9.0, true)
	draw_line(TIP, TAIL, Color(0.30, 0.65, 1.0, 0.75), 5.0, true)
	draw_line(TIP, TAIL, Color(0.75, 0.92, 1.0, 1.0), 2.0, true)
	# Bright muzzle glow at the leading tip
	draw_circle(TIP, 4.5, Color(0.4, 0.7, 1.0, 0.5))
	draw_circle(TIP, 2.0, Color(0.9, 0.97, 1.0, 0.9))

func _physics_process(delta: float) -> void:
	var step := Vector2.UP.rotated(rotation) * SPEED * delta
	position += step
	_distance_travelled += step.length()
	if _distance_travelled >= MAX_DISTANCE:
		queue_free()
		return
	_wrap_position()

func _wrap_position() -> void:
	var vp := get_viewport_rect().size
	if position.x < 0.0: position.x += vp.x
	elif position.x > vp.x: position.x -= vp.x
	if position.y < 0.0: position.y += vp.y
	elif position.y > vp.y: position.y -= vp.y

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("destroy"):
		body.destroy()
	queue_free()
