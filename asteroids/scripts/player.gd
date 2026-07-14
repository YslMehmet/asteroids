extends CharacterBody2D

signal bullet_fired(bullet: Node2D)

const BULLET_SCENE := preload("res://scenes/bullet.tscn")
const ROCKET_SCENE := preload("res://scenes/rocket.tscn")
const THRUST_POWER := 320.0
const MAX_SPEED := 520.0
const FIRE_COOLDOWN := 1.0 / 6.0
const INVINCIBILITY_TIME := 3.0
const BLINK_INTERVAL := 0.1
# Side barrels of the spread power-up fire this far off the main shot.
const SPREAD_ANGLE := deg_to_rad(15.0)

var _fire_timer := 0.0
var _invincible := false
var _invincible_timer := 0.0
var _blink_timer := 0.0
var _dead := false

@onready var _ship: Node2D = $Ship
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _hit_area: Area2D = $HitArea

var _shield: Line2D

func _ready() -> void:
	add_to_group("player")
	_ship.thrusting = false
	_hit_area.body_entered.connect(_on_hit_area_body_entered)
	_shield = _make_shield()
	add_child(_shield)
	_shield.visible = false

func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	_handle_input(delta)
	_wrap_position()
	_shield.visible = GameState.has_powerup(GameState.PowerUp.INVINCIBLE)
	move_and_slide()

func _tick_timers(delta: float) -> void:
	if _fire_timer > 0.0:
		_fire_timer -= delta
	if _invincible:
		_invincible_timer -= delta
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_timer = BLINK_INTERVAL
			_ship.visible = !_ship.visible
		if _invincible_timer <= 0.0:
			_end_invincibility()

func _handle_input(delta: float) -> void:
	# Ship always aims toward mouse
	var mouse_pos := get_global_mouse_position()
	var to_mouse := mouse_pos - global_position
	if to_mouse.length_squared() > 4.0:
		rotation = atan2(to_mouse.x, -to_mouse.y)

	# Space = thrust
	var thrusting := Input.is_action_pressed("thrust")
	_ship.thrusting = thrusting and _ship.visible
	AudioManager.play_thrust(thrusting)
	if thrusting:
		var dir := Vector2.UP.rotated(rotation)
		velocity += dir * THRUST_POWER * delta
		if velocity.length() > MAX_SPEED:
			velocity = velocity.normalized() * MAX_SPEED

	# LMB = fire
	if Input.is_action_pressed("fire") and _fire_timer <= 0.0:
		_fire()

	# RMB = fire a rocket, if any are in reserve
	if Input.is_action_just_pressed("fire_rocket") and GameState.rockets > 0:
		_fire_rocket()

	# Shift = hyperspace
	if Input.is_action_just_pressed("hyperspace"):
		_hyperspace()

func _fire() -> void:
	_fire_timer = FIRE_COOLDOWN
	if GameState.has_powerup(GameState.PowerUp.SPREAD):
		# Centre shot plus two barrels fanned 15° to either side.
		_spawn_bullet(rotation - SPREAD_ANGLE)
		_spawn_bullet(rotation)
		_spawn_bullet(rotation + SPREAD_ANGLE)
	else:
		_spawn_bullet(rotation)
	AudioManager.play_shoot()

func _spawn_bullet(angle: float) -> void:
	var bullet: Node2D = BULLET_SCENE.instantiate()
	bullet.global_position = global_position + Vector2.UP.rotated(angle) * 24.0
	bullet.rotation = angle
	bullet_fired.emit(bullet)

func _fire_rocket() -> void:
	if not GameState.use_rocket():
		return
	var rocket: Node2D = ROCKET_SCENE.instantiate()
	rocket.global_position = global_position + Vector2.UP.rotated(rotation) * 26.0
	rocket.rotation = rotation
	# Reuse the same channel the main scene listens on to add projectiles.
	bullet_fired.emit(rocket)
	AudioManager.play_shoot()

func _hyperspace() -> void:
	var vp := get_viewport_rect().size
	position = Vector2(randf_range(60.0, vp.x - 60.0), randf_range(60.0, vp.y - 60.0))
	velocity = Vector2.ZERO
	if randf() < 0.1 and not GameState.has_powerup(GameState.PowerUp.INVINCIBLE):
		_die()

func _wrap_position() -> void:
	var vp := get_viewport_rect().size
	if position.x < 0.0:   position.x += vp.x
	elif position.x > vp.x: position.x -= vp.x
	if position.y < 0.0:   position.y += vp.y
	elif position.y > vp.y: position.y -= vp.y

func start_invincibility() -> void:
	_invincible = true
	_invincible_timer = INVINCIBILITY_TIME
	_blink_timer = BLINK_INTERVAL
	_ship.visible = true
	_dead = false
	_collision.set_deferred("disabled", true)

func _end_invincibility() -> void:
	_invincible = false
	_ship.visible = true
	_ship.thrusting = false
	_collision.set_deferred("disabled", false)

func _make_shield() -> Line2D:
	# Cyan bubble that appears while the invincibility power-up is active.
	var line := Line2D.new()
	var pts := PackedVector2Array()
	var seg := 28
	var r := 34.0
	for i in seg + 1:
		var a := TAU * i / seg
		pts.append(Vector2(cos(a), sin(a)) * r)
	line.points = pts
	line.width = 2.5
	line.default_color = Color(0.45, 0.75, 1.0, 0.7)
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.antialiased = true
	return line

func _die() -> void:
	if _dead:
		return
	_dead = true
	_shield.visible = false
	_ship.visible = false
	_ship.thrusting = false
	AudioManager.play_thrust(false)
	set_physics_process(false)
	AudioManager.play_death()
	GameState.kill_player()

func _on_hit_area_body_entered(body: Node2D) -> void:
	if _invincible or _dead:
		return
	# The invincibility power-up shrugs off asteroid impacts entirely.
	if GameState.has_powerup(GameState.PowerUp.INVINCIBLE):
		return
	if body.is_in_group("asteroids"):
		# The crash counts as one shot on the asteroid, then the ship dies.
		if body.has_method("destroy"):
			body.destroy()
		_die()
