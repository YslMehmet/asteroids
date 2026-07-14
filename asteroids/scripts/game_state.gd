extends Node

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)
signal wave_changed(new_wave: int)
signal player_died
signal wave_cleared
signal game_over
# Emitted whenever the active power-up set changes or ticks down. `active` is an
# array of { "type": int, "time_left": float, "duration": float }, newest last.
signal powerups_changed(active: Array)
signal rockets_changed(count: int)

# Rockets granted per ammo pickup collected.
const ROCKETS_PER_PICKUP := 2
# Hard cap on how many rockets the player can stockpile.
const MAX_ROCKETS := 5

const EXTRA_LIFE_THRESHOLD := 10000

enum PowerUp { SPREAD, INVINCIBLE }

# How long each power-up lasts once collected.
const DURATIONS := {
	PowerUp.SPREAD: 12.0,
	PowerUp.INVINCIBLE: 8.0,
}

# Human-readable names, shared by the HUD and the developer panel.
const NAMES := {
	PowerUp.SPREAD: "SPREAD SHOT",
	PowerUp.INVINCIBLE: "INVINCIBLE",
}

func powerup_name(type: int) -> String:
	return NAMES.get(type, "POWER-UP")

var score: int = 0
var lives: int = 3
var wave: int = 1
var high_score: int = 0
var rockets: int = 0
var asteroid_density: float = 1.0
var asteroid_speed: float = 1.0

# type(int) -> remaining seconds. Multiple types can be active at once (stacking).
var _powerups: Dictionary = {}

var _next_extra_life: int = EXTRA_LIFE_THRESHOLD

func _ready() -> void:
	_load_high_score()

func _process(delta: float) -> void:
	if _powerups.is_empty():
		return
	var expired: Array = []
	for type in _powerups:
		_powerups[type] -= delta
		if _powerups[type] <= 0.0:
			expired.append(type)
	for type in expired:
		_powerups.erase(type)
	_emit_powerups()

func reset() -> void:
	score = 0
	lives = 3
	wave = 1
	rockets = 0
	_next_extra_life = EXTRA_LIFE_THRESHOLD
	clear_powerups()
	score_changed.emit(score)
	lives_changed.emit(lives)
	wave_changed.emit(wave)
	rockets_changed.emit(rockets)

func has_powerup(type: int) -> bool:
	return _powerups.has(type)

func grant_powerup(type: int) -> void:
	# Re-collecting an active type simply refreshes it to full duration.
	_powerups[type] = float(DURATIONS[type])
	_emit_powerups()

func clear_powerups() -> void:
	_powerups.clear()
	_emit_powerups()

func _emit_powerups() -> void:
	var active: Array = []
	for type in _powerups:
		active.append({
			"type": type,
			"time_left": _powerups[type],
			"duration": float(DURATIONS[type]),
		})
	powerups_changed.emit(active)

func add_rockets(n: int) -> void:
	rockets = mini(rockets + n, MAX_ROCKETS)
	rockets_changed.emit(rockets)

# Restores one life. Used by heart pickups dropped from red asteroids.
func add_life() -> void:
	lives += 1
	lives_changed.emit(lives)

# Consumes one rocket; returns false (and does nothing) if the magazine is empty.
func use_rocket() -> bool:
	if rockets <= 0:
		return false
	rockets -= 1
	rockets_changed.emit(rockets)
	return true

func add_score(points: int) -> void:
	score += points
	if score >= _next_extra_life:
		_next_extra_life += EXTRA_LIFE_THRESHOLD
		lives += 1
		lives_changed.emit(lives)
	score_changed.emit(score)
	if score > high_score:
		high_score = score
		_save_high_score()

func kill_player() -> void:
	lives -= 1
	lives_changed.emit(lives)
	clear_powerups()
	if lives <= 0:
		game_over.emit()
	else:
		player_died.emit()

func advance_wave() -> void:
	wave += 1
	wave_changed.emit(wave)
	wave_cleared.emit()

func _save_high_score() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("scores", "high_score", high_score)
	cfg.save("user://scores.cfg")

func _load_high_score() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://scores.cfg") == OK:
		high_score = cfg.get_value("scores", "high_score", 0)
