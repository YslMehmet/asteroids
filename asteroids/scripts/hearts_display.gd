extends Control
## Draws the player's remaining lives as a right-aligned row of heart icons.

const HEART_COLOR := Color(0.95, 0.25, 0.30)
const HEART_OUTLINE := Color(1.0, 0.6, 0.65)
const HEART_RADIUS := 11.0    # half-extent of a heart, in px
const SPACING := 28.0         # distance between heart centres

var _count := -1
# Unit heart polygon (centred on origin, fits within [-1, 1]), built once.
var _shape := PackedVector2Array()

func _ready() -> void:
	_build_heart()

func set_count(n: int) -> void:
	n = maxi(n, 0)
	if n == _count:
		return
	_count = n
	queue_redraw()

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
	# Pin the row to the right edge, laying hearts out leftward.
	var cy := size.y * 0.5
	for i in _count:
		var c := Vector2(size.x - HEART_RADIUS - i * SPACING, cy)
		var pts := PackedVector2Array()
		for p in _shape:
			pts.append(c + p * HEART_RADIUS)
		draw_colored_polygon(pts, HEART_COLOR)
		draw_polyline(pts, HEART_OUTLINE, 1.5, true)
