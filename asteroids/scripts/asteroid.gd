extends RigidBody2D

signal destroyed(pos: Vector2, size: int, split: bool, red: bool)

enum Size { LARGE = 0, MEDIUM = 1, SMALL = 2 }

const SPEEDS: Array = [65.0, 110.0, 165.0]
const RADII: Array = [52.0, 28.0, 15.0]
const POINTS: Array = [20, 50, 100]
const VERT_COUNTS: Array = [12, 10, 8]

# A red asteroid is a rare, tough variant: it soaks up this many splitting hits
# before it finally breaks apart, and drops a heart when it does.
const RED_HITS := 3

var size: int = Size.LARGE
# When true this is a red asteroid (see RED_HITS). Set before add_child.
var is_red: bool = false
var _hits_left: int = RED_HITS
# If non-zero, the asteroid launches along this direction instead of a random
# one (used for wave asteroids flying in toward the ship). Set before add_child.
var spawn_direction: Vector2 = Vector2.ZERO
# True for asteroids spawned off-screen: screen-wrap is suppressed until the
# asteroid has fully entered the play area, so it isn't teleported straight back.
var incoming: bool = false

func _ready() -> void:
	add_to_group("asteroids")
	# Mass scales with area so collisions transfer momentum believably
	# (a large asteroid barely deflects off a small one).
	mass = pow(RADII[size], 2.0) * 0.001
	call_deferred("_build_shape")
	var speed: float = SPEEDS[size] * randf_range(0.75, 1.4) * GameState.asteroid_speed
	var dir := spawn_direction
	if dir == Vector2.ZERO:
		var angle := randf() * TAU
		dir = Vector2(cos(angle), sin(angle))
	linear_velocity = dir.normalized() * speed
	angular_velocity = randf_range(-1.8, 1.8)

func _build_shape() -> void:
	var radius: float = RADII[size]
	var count: int = VERT_COUNTS[size]
	var verts := PackedVector2Array()
	for i in count:
		var a := (TAU / count) * i + randf_range(-0.25, 0.25)
		var r := radius * randf_range(0.7, 1.3)
		verts.append(Vector2(cos(a), sin(a)) * r)

	# Rocky base with a bit of per-asteroid tint variation. Red asteroids get a
	# molten, unmistakably dangerous palette.
	var tint := randf_range(-0.05, 0.05)
	var base := Color(0.62 + tint, 0.18 + tint, 0.16 + tint) if is_red \
			else Color(0.44 + tint, 0.42 + tint, 0.40 + tint)
	var poly := Polygon2D.new()
	poly.polygon = verts
	poly.color = base
	add_child(poly)

	# Lit side: a smaller, brighter polygon offset toward the light (upper-left).
	var lit := PackedVector2Array()
	var light_dir := Vector2(-0.35, -0.35)
	for v in verts:
		lit.append(v * 0.72 + light_dir * radius * 0.28)
	var lit_poly := Polygon2D.new()
	lit_poly.polygon = lit
	lit_poly.color = base.lightened(0.22)
	add_child(lit_poly)

	# Craters.
	var crater_count: int = 2 + int(size == Size.LARGE)
	for _i in crater_count:
		var cr := randf_range(radius * 0.12, radius * 0.24)
		var cd := randf_range(0.0, radius * 0.55)
		var ca := randf() * TAU
		var center := Vector2(cos(ca), sin(ca)) * cd
		add_child(_make_circle(center, cr, base.darkened(0.28)))
		add_child(_make_circle(center + Vector2(cr * 0.2, cr * 0.2), cr * 0.6, base.darkened(0.12)))

	# Outline for silhouette definition.
	var outline := Line2D.new()
	outline.points = verts + PackedVector2Array([verts[0]])
	outline.width = 2.0
	outline.default_color = base.lightened(0.35)
	outline.joint_mode = Line2D.LINE_JOINT_ROUND
	outline.antialiased = true
	add_child(outline)

	var circle := CircleShape2D.new()
	circle.radius = radius * 0.82
	var col := CollisionShape2D.new()
	col.shape = circle
	add_child(col)

func _make_circle(center: Vector2, radius: float, color: Color) -> Polygon2D:
	var pts := PackedVector2Array()
	var seg := 12
	for i in seg:
		var a := (TAU / seg) * i
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = color
	return p

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var vp := get_viewport_rect().size
	var r: float = RADII[size]
	var t := state.transform
	# An incoming asteroid starts off-screen; don't wrap it until it has fully
	# entered the play area, otherwise it would teleport straight back out.
	if incoming:
		if t.origin.x >= r and t.origin.x <= vp.x - r \
				and t.origin.y >= r and t.origin.y <= vp.y - r:
			incoming = false
		return
	if t.origin.x < -r: t.origin.x += vp.x + r * 2.0
	elif t.origin.x > vp.x + r: t.origin.x -= vp.x + r * 2.0
	if t.origin.y < -r: t.origin.y += vp.y + r * 2.0
	elif t.origin.y > vp.y + r: t.origin.y -= vp.y + r * 2.0
	state.transform = t

# split: whether this death spawns child asteroids. Rockets pass false to kill
# the whole rock outright; bullets and crashes use the default splitting death.
func destroy(split: bool = true) -> void:
	# A red asteroid shrugs off ordinary (splitting) hits until it has taken
	# RED_HITS of them. A rocket (split = false) still obliterates it outright.
	if is_red and split and _hits_left > 1:
		_hits_left -= 1
		_flash_hit()
		AudioManager.play_explosion(size)
		return
	GameState.add_score(POINTS[size] * (RED_HITS if is_red else 1))
	destroyed.emit(global_position, size, split, is_red)
	queue_free()

# Brief bright pulse across every visual so a survived hit reads clearly.
func _flash_hit() -> void:
	for c in get_children():
		if c is CanvasItem:
			c.modulate = Color(1.9, 1.5, 1.5)
			var tw := create_tween()
			tw.tween_property(c, "modulate", Color.WHITE, 0.25)
