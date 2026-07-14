extends Area2D
## Floating rocket-ammo crate. Collecting it adds rockets to the player's reserve.
## Spawned around the map by main.gd, more often as the wave count climbs.

const LIFETIME := 12.0        # seconds before an uncollected crate fades out
const BLINK_START := 3.0
const BLINK_INTERVAL := 0.12
const DRIFT_SPEED := 26.0

var _life := LIFETIME
var _drift := Vector2.ZERO
var _blink := BLINK_INTERVAL

func _ready() -> void:
	add_to_group("rocket_pickups")
	var angle := randf() * TAU
	_drift = Vector2(cos(angle), sin(angle)) * DRIFT_SPEED
	body_entered.connect(_on_body_entered)

func _draw() -> void:
	# Amber ammo badge with a small rocket glyph.
	draw_circle(Vector2.ZERO, 17.0, Color(0.6, 0.35, 0.1, 0.35))
	draw_circle(Vector2.ZERO, 12.0, Color(0.95, 0.6, 0.15, 1.0))
	draw_circle(Vector2(-3.0, -3.0), 5.0, Color(1.0, 0.85, 0.5, 0.6))
	# Rocket silhouette.
	var body := PackedVector2Array([
		Vector2(-2.5, 6), Vector2(-2.5, -4), Vector2(0, -9), Vector2(2.5, -4), Vector2(2.5, 6)])
	draw_colored_polygon(body, Color(0.2, 0.12, 0.05))
	draw_line(Vector2(0, 6), Vector2(0, 10), Color(0.2, 0.12, 0.05), 2.0, true)

func _process(delta: float) -> void:
	position += _drift * delta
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
		GameState.add_rockets(GameState.ROCKETS_PER_PICKUP)
		queue_free()
