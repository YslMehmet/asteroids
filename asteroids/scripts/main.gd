extends Node2D

const ASTEROID_SCENE := preload("res://scenes/asteroid.tscn")
const PLAYER_SCENE := preload("res://scenes/player.tscn")
const POWERUP_SCENE := preload("res://scenes/powerup.tscn")
const ROCKET_PICKUP_SCENE := preload("res://scenes/rocket_pickup.tscn")
const HEART_PICKUP_SCENE := preload("res://scenes/heart_pickup.tscn")

# Power-ups appear on a timer at a random spot, waiting a randomised gap in this
# range between spawns so they stay a spaced-out treat rather than a constant.
const POWERUP_SPAWN_MIN := 18.0
const POWERUP_SPAWN_MAX := 30.0
# Keep spawns clear of the screen edges so pickups don't appear half off-screen.
const POWERUP_SPAWN_MARGIN := 80.0

# Rocket-ammo crates spawn on their own timer whose gap shrinks each wave, so
# their cadence rises with the game level. Base gap on wave 1, minus a step per
# wave, floored — then jittered ±20%.
const ROCKET_SPAWN_BASE := 30.0
const ROCKET_SPAWN_STEP := 2.5
const ROCKET_SPAWN_MIN := 8.0

# Chance per wave to seed one rare red asteroid — but only while the player is
# below full lives, since the heart it drops would otherwise be wasted.
const RED_ASTEROID_CHANCE := 0.15
# Lives at (or above) which the player is "full" and red asteroids stop dropping.
const FULL_LIVES := 3

const INITIAL_ASTEROIDS := 4
# How far past the screen edge wave asteroids first appear.
const SPAWN_MARGIN := 90.0
# Scatter around the ship's position so a wave doesn't converge on one point.
const AIM_SPREAD := 90.0

var _player: CharacterBody2D = null
var _living_asteroids := 0
var _game_over := false

@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _powerup_timer: Timer = $PowerupTimer
@onready var _rocket_timer: Timer = $RocketTimer

func _ready() -> void:
	GameState.reset()
	GameState.player_died.connect(_on_player_died)
	GameState.game_over.connect(_on_game_over)
	GameState.wave_cleared.connect(_on_wave_cleared)
	_spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	_powerup_timer.timeout.connect(_on_powerup_timer_timeout)
	_rocket_timer.timeout.connect(_on_rocket_timer_timeout)
	_spawn_player()
	_spawn_wave()
	_schedule_powerup()
	_schedule_rocket()

func _spawn_player() -> void:
	if is_instance_valid(_player):
		_player.queue_free()
	_player = PLAYER_SCENE.instantiate()
	_player.position = get_viewport_rect().size / 2.0
	_player.bullet_fired.connect(_on_bullet_fired)
	add_child(_player)

func _spawn_wave() -> void:
	var count := maxi(1, int((INITIAL_ASTEROIDS + (GameState.wave - 1) * 2) * GameState.asteroid_density))
	_living_asteroids = 0
	var vp := get_viewport_rect().size
	# Aim every asteroid at where the ship is right now — its "last known
	# location" at the moment the wave is created.
	var target := _player.position if is_instance_valid(_player) else vp / 2.0
	# Rotate the starting edge each wave so they don't always lead from the top.
	var edge_offset := randi() % 4
	# Occasionally promote one asteroid to the rare red variant when the player
	# could use the heart it drops.
	var red_index := -1
	if GameState.lives < FULL_LIVES and randf() < RED_ASTEROID_CHANCE:
		red_index = randi() % count
	for i in count:
		_spawn_incoming_asteroid((i + edge_offset) % 4, target, vp, i == red_index)
	AudioManager.start_heartbeat(count)

# edge: 0 = top, 1 = right, 2 = bottom, 3 = left.
func _spawn_incoming_asteroid(edge: int, target: Vector2, vp: Vector2, is_red: bool = false) -> void:
	var pos := Vector2.ZERO
	match edge:
		0: pos = Vector2(randf_range(0.0, vp.x), -SPAWN_MARGIN)
		1: pos = Vector2(vp.x + SPAWN_MARGIN, randf_range(0.0, vp.y))
		2: pos = Vector2(randf_range(0.0, vp.x), vp.y + SPAWN_MARGIN)
		3: pos = Vector2(-SPAWN_MARGIN, randf_range(0.0, vp.y))
	var aim := target + Vector2(randf_range(-AIM_SPREAD, AIM_SPREAD), randf_range(-AIM_SPREAD, AIM_SPREAD))
	_spawn_asteroid(pos, 0, (aim - pos).normalized(), true, is_red)

func _spawn_asteroid(pos: Vector2, sz: int, direction: Vector2 = Vector2.ZERO, incoming: bool = false, is_red: bool = false) -> void:
	var a: RigidBody2D = ASTEROID_SCENE.instantiate()
	a.size = sz
	a.position = pos
	a.spawn_direction = direction
	a.incoming = incoming
	a.is_red = is_red
	a.destroyed.connect(_on_asteroid_destroyed)
	add_child(a)
	_living_asteroids += 1

func _on_asteroid_destroyed(pos: Vector2, sz: int, split: bool, is_red: bool) -> void:
	_living_asteroids -= 1
	AudioManager.play_explosion(sz)
	_spawn_debris(pos)
	if split and sz < 2:
		# Red asteroids split once into ordinary rocks — the split children are
		# never themselves red.
		for _i in 2:
			var offset := Vector2(randf_range(-22.0, 22.0), randf_range(-22.0, 22.0))
			_spawn_asteroid(pos + offset, sz + 1)
	# A red asteroid vanishing drops a heart, provided the player still needs it.
	if is_red and GameState.lives < FULL_LIVES:
		_spawn_heart(pos)
	AudioManager.update_heartbeat_rate(_living_asteroids)
	_check_wave_clear()

func _spawn_heart(pos: Vector2) -> void:
	var heart: Area2D = HEART_PICKUP_SCENE.instantiate()
	heart.position = pos
	add_child(heart)

func _schedule_powerup() -> void:
	_powerup_timer.start(randf_range(POWERUP_SPAWN_MIN, POWERUP_SPAWN_MAX))

func _on_powerup_timer_timeout() -> void:
	if _game_over:
		return
	_spawn_powerup()
	_schedule_powerup()

func _spawn_powerup() -> void:
	var pu: Area2D = POWERUP_SCENE.instantiate()
	pu.position = _random_spawn_pos()
	# Which power-up drops is completely random.
	var types: Array = GameState.PowerUp.values()
	pu.type = types[randi() % types.size()]
	add_child(pu)

func _schedule_rocket() -> void:
	var gap := maxf(ROCKET_SPAWN_MIN, ROCKET_SPAWN_BASE - (GameState.wave - 1) * ROCKET_SPAWN_STEP)
	_rocket_timer.start(gap * randf_range(0.8, 1.2))

func _on_rocket_timer_timeout() -> void:
	if _game_over:
		return
	_spawn_rocket_pickup()
	_schedule_rocket()

func _spawn_rocket_pickup() -> void:
	var crate: Area2D = ROCKET_PICKUP_SCENE.instantiate()
	crate.position = _random_spawn_pos()
	add_child(crate)

# A random point on screen, kept clear of the edges.
func _random_spawn_pos() -> Vector2:
	var vp := get_viewport_rect().size
	return Vector2(
		randf_range(POWERUP_SPAWN_MARGIN, vp.x - POWERUP_SPAWN_MARGIN),
		randf_range(POWERUP_SPAWN_MARGIN, vp.y - POWERUP_SPAWN_MARGIN))

func _spawn_debris(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.9
	p.direction = Vector2.ZERO
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 220.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 5.0
	p.color = Color(0.9, 0.9, 0.9, 1.0)
	add_child(p)
	p.finished.connect(p.queue_free)

func _check_wave_clear() -> void:
	if _living_asteroids <= 0:
		AudioManager.stop_heartbeat()
		GameState.advance_wave()

func _on_wave_cleared() -> void:
	await get_tree().create_timer(2.0).timeout
	if not _game_over:
		_spawn_wave()

func _on_player_died() -> void:
	if not _game_over:
		_spawn_timer.start(3.0)

func _on_spawn_timer_timeout() -> void:
	if _game_over:
		return
	_spawn_player()
	_player.start_invincibility()

func _on_game_over() -> void:
	_game_over = true
	AudioManager.stop_heartbeat()
	await get_tree().create_timer(2.5).timeout
	get_tree().change_scene_to_file("res://scenes/ui/game_over.tscn")

func _on_bullet_fired(bullet: Node2D) -> void:
	add_child(bullet)
