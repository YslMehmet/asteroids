extends Node2D

const STAR_COUNT := 180
const W := 1280.0
const H := 720.0

var _pos: PackedVector2Array
var _color: Array = []
var _size: PackedFloat32Array
var _drift: PackedVector2Array
var _twinkle_spd: PackedFloat32Array
var _twinkle_pha: PackedFloat32Array
var _time := 0.0

func _ready() -> void:
	_pos.resize(STAR_COUNT)
	_color.resize(STAR_COUNT)
	_size.resize(STAR_COUNT)
	_drift.resize(STAR_COUNT)
	_twinkle_spd.resize(STAR_COUNT)
	_twinkle_pha.resize(STAR_COUNT)
	for i in STAR_COUNT:
		_pos[i] = Vector2(randf() * W, randf() * H)
		_color[i] = _pick_color()
		var layer := _pick_layer()
		var base_sizes := [randf_range(0.4, 1.1), randf_range(0.9, 2.0), randf_range(1.6, 3.8)]
		_size[i] = base_sizes[layer]
		_twinkle_spd[i] = randf_range(0.3, 2.4)
		_twinkle_pha[i] = randf() * TAU
		var drift_ranges := [randf_range(0.2, 0.8), randf_range(0.6, 2.0), randf_range(1.5, 4.5)]
		var ang := randf() * TAU
		_drift[i] = Vector2(cos(ang), sin(ang)) * drift_ranges[layer]

func _process(delta: float) -> void:
	_time += delta
	for i in STAR_COUNT:
		var p: Vector2 = _pos[i] + _drift[i] * delta
		if p.x < 0.0:   p.x += W
		elif p.x > W:   p.x -= W
		if p.y < 0.0:   p.y += H
		elif p.y > H:   p.y -= H
		_pos[i] = p
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, W, H), Color(0.0, 0.0, 0.04, 1.0))
	for i in STAR_COUNT:
		var t: float = _time * _twinkle_spd[i] + _twinkle_pha[i]
		var brightness: float = 0.5 + 0.5 * sin(t)
		var s: float = _size[i] * (0.87 + 0.13 * sin(t * 1.4))
		var p: Vector2 = _pos[i]
		var c: Color = _color[i]
		# soft outer glow
		draw_circle(p, s * 5.0, Color(c.r, c.g, c.b, 0.035 * brightness))
		# inner glow
		draw_circle(p, s * 2.8, Color(c.r, c.g, c.b, 0.10 * brightness))
		# bright core
		draw_circle(p, s, Color(c.r, c.g, c.b, 0.6 + 0.4 * brightness))
		# diffraction spikes on larger stars
		if s > 1.8:
			var spike := s * 3.8
			var sc := Color(c.r, c.g, c.b, 0.18 * brightness)
			draw_line(p - Vector2(spike, 0.0), p + Vector2(spike, 0.0), sc, 1.0)
			draw_line(p - Vector2(0.0, spike), p + Vector2(0.0, spike), sc, 1.0)

static func _pick_color() -> Color:
	var r := randf()
	if   r < 0.55: return Color(0.94, 0.94, 1.00)   # white-blue
	elif r < 0.75: return Color(1.00, 0.92, 0.32)   # yellow
	elif r < 0.88: return Color(1.00, 0.26, 0.10)   # red
	else:          return Color(0.30, 0.55, 1.00)   # blue

static func _pick_layer() -> int:
	var r := randf()
	if   r < 0.60: return 0   # far  (small, slow)
	elif r < 0.85: return 1   # mid
	else:          return 2   # near (large, faster drift)
