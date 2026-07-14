extends Area2D

# A floating pickup that grants a power-up on contact. Its `type` is set by the
# spawner before it enters the tree and decides both its look and what it grants.

const LIFETIME := 10.0        # seconds before an uncollected pickup fades out
const BLINK_START := 3.0      # start warning-blink this long before expiry
const BLINK_INTERVAL := 0.12
const DRIFT_SPEED := 34.0

var type: int = GameState.PowerUp.SPREAD

var _life := LIFETIME
var _drift := Vector2.ZERO
var _blink := BLINK_INTERVAL
var _spin := 0.0

func _ready() -> void:
	add_to_group("powerups")
	var angle := randf() * TAU
	_drift = Vector2(cos(angle), sin(angle)) * DRIFT_SPEED
	body_entered.connect(_on_body_entered)

func _draw() -> void:
	match type:
		GameState.PowerUp.INVINCIBLE: _draw_invincible()
		_: _draw_spread()

func _draw_spread() -> void:
	# Green badge with three diverging strokes echoing the spread pattern.
	draw_circle(Vector2.ZERO, 17.0, Color(0.15, 0.55, 0.25, 0.35))
	draw_circle(Vector2.ZERO, 12.0, Color(0.22, 0.85, 0.4, 1.0))
	draw_circle(Vector2(-3.0, -3.0), 5.0, Color(0.7, 1.0, 0.8, 0.6))
	var col := Color(0.04, 0.2, 0.08, 1.0)
	for a in [-15.0, 0.0, 15.0]:
		var dir := Vector2.UP.rotated(deg_to_rad(a))
		draw_line(dir * 2.5, dir * 10.0, col, 2.5, true)

func _draw_invincible() -> void:
	# Cyan badge with a shield glyph.
	draw_circle(Vector2.ZERO, 17.0, Color(0.2, 0.5, 0.7, 0.35))
	draw_circle(Vector2.ZERO, 12.0, Color(0.3, 0.7, 1.0, 1.0))
	draw_circle(Vector2(-3.0, -3.0), 5.0, Color(0.8, 0.95, 1.0, 0.6))
	# Shield outline: rounded shoulders tapering to a point.
	var shield := PackedVector2Array([
		Vector2(0, -8), Vector2(6, -5), Vector2(6, 2),
		Vector2(0, 8), Vector2(-6, 2), Vector2(-6, -5)])
	var col := Color(0.05, 0.2, 0.35, 1.0)
	draw_polyline(shield + PackedVector2Array([shield[0]]), col, 2.0, true)

func _process(delta: float) -> void:
	position += _drift * delta
	_spin += delta * 1.5
	rotation = sin(_spin) * 0.3
	_wrap_position()
	_life -= delta
	if _life <= BLINK_START:
		_blink -= delta
		if _blink <= 0.0:
			_blink = BLINK_INTERVAL
			visible = not visible
	if _life <= 0.0:
		queue_free()

func _wrap_position() -> void:
	var vp := get_viewport_rect().size
	if position.x < 0.0: position.x += vp.x
	elif position.x > vp.x: position.x -= vp.x
	if position.y < 0.0: position.y += vp.y
	elif position.y > vp.y: position.y -= vp.y

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameState.grant_powerup(type)
		queue_free()
