extends CanvasLayer

@onready var _score_label: Label = $ScoreLabel
@onready var _lives_label: Label = $LivesLabel
@onready var _wave_label: Label = $WaveLabel
@onready var _flash: ColorRect = $FlashOverlay
@onready var _pause_menu: Control = $PauseMenu
@onready var _pause_score: Label = $PauseMenu/Panel/VBox/ScoreLabel

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.score_changed.connect(_on_score_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	GameState.wave_changed.connect(_on_wave_changed)
	GameState.player_died.connect(_on_player_died)
	_refresh_all()
	_flash.visible = false
	_pause_menu.visible = false

func _refresh_all() -> void:
	_score_label.text = "SCORE  %d" % GameState.score
	_lives_label.text = "LIVES  %d" % GameState.lives
	_wave_label.text = "WAVE  %d" % GameState.wave

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_action_pressed("pause") and not event.echo:
		_toggle_pause()

func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	_pause_menu.visible = get_tree().paused
	if _pause_menu.visible:
		_pause_score.text = "SCORE: %d" % GameState.score

func _on_resume_pressed() -> void:
	_toggle_pause()

func _on_quit_to_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _on_score_changed(v: int) -> void:
	_score_label.text = "SCORE  %d" % v

func _on_lives_changed(v: int) -> void:
	_lives_label.text = "LIVES  %d" % v

func _on_wave_changed(v: int) -> void:
	_wave_label.text = "WAVE  %d" % v

func _on_player_died() -> void:
	_flash.color = Color(1.0, 1.0, 1.0, 0.6)
	_flash.visible = true
	var tween := create_tween()
	tween.tween_property(_flash, "color:a", 0.0, 0.45)
	tween.tween_callback(func() -> void: _flash.visible = false)
