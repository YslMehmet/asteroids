extends Area2D
## Floating heart dropped by a destroyed red asteroid. Collecting it restores one
## life. It only ever appears while the player is below full lives, so grabbing
## it always matters. Drifts, then blinks out if left uncollected.

const LIFETIME := 14.0        # seconds before an uncollected heart fades out
const BLINK_START := 3.0
const BLINK_INTERVAL := 0.12
const DRIFT_SPEED := 22.0
const RADIUS := 16.0
const HEART_COLOR := Color(0.95, 0.25, 0.30)
const HEART_OUTLINE := Color(1.0, 0.6, 0.65)
const GLOW_COLOR := Color(0.95, 0.25, 0.30, 0.28)

var _life := LIFETIME
var _drift := Vector2.ZERO
var _blink := BLINK_INTERVAL
# Unit heart polygon (centred on origin, fits within [-1, 1]), built once.
var _shape := PackedVector2Array()

func _ready() -> void:
	add_to_group("heart_pickups")
	_build_heart()
	var angle := randf() * TAU
	_drift = Vector2(cos(angle), sin(angle)) * DRIFT_SPEED
	body_entered.connect(_on_body_entered)

func _build_heart() -> void:
	var raw := PackedVector2Array()
	var seg := 28
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for i in seg + 1:
		var t := TAU * i / seg
		# Classic heart curve; y is negated to flip math-space into screen-space.
		var x := 16.0 * pow(sin(t), 3.0)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		var p := Vector2(x, -y)
		raw.append(p)
		lo = lo.min(p)
		hi = hi.max(p)
	var mid := (lo + hi) * 0.5
	var extent: float = maxf(hi.x - mid.x, hi.y - mid.y)
	for p in raw:
		_shape.append((p - mid) / extent)

func _draw() -> void:
	var glow := PackedVector2Array()
	var pts := PackedVector2Array()
	for p in _shape:
		glow.append(p * RADIUS * 1.35)
		pts.append(p * RADIUS)
	draw_colored_polygon(glow, GLOW_COLOR)
	draw_colored_polygon(pts, HEART_COLOR)
	draw_polyline(pts, HEART_OUTLINE, 1.5, true)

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
		GameState.add_life()
		queue_free()
