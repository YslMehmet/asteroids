extends CanvasLayer

const _BAR_PAD := 3.0
const _BAR_WIDTH := 300.0
const _BAR_HEIGHT := 24.0

@onready var _score_label: Label = $ScoreLabel
@onready var _lives_display: Control = $LivesDisplay
@onready var _wave_label: Label = $WaveLabel
@onready var _rockets_label: Label = $RocketsLabel
@onready var _flash: ColorRect = $FlashOverlay
@onready var _pause_menu: Control = $PauseMenu
@onready var _pause_score: Label = $PauseMenu/Panel/VBox/ScoreLabel
@onready var _powerup_bars: VBoxContainer = $PowerupBars

# type(int) -> its bar Control, so bars are reused frame-to-frame rather than rebuilt.
var _bars: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.score_changed.connect(_on_score_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	GameState.wave_changed.connect(_on_wave_changed)
	GameState.player_died.connect(_on_player_died)
	GameState.powerups_changed.connect(_on_powerups_changed)
	GameState.rockets_changed.connect(_on_rockets_changed)
	_refresh_all()
	_flash.visible = false
	_pause_menu.visible = false

func _refresh_all() -> void:
	_score_label.text = "SCORE  %d" % GameState.score
	_lives_display.set_count(GameState.lives)
	_wave_label.text = "WAVE  %d" % GameState.wave
	_rockets_label.text = "ROCKETS  %d" % GameState.rockets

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
	_lives_display.set_count(v)

func _on_wave_changed(v: int) -> void:
	_wave_label.text = "WAVE  %d" % v

func _on_rockets_changed(v: int) -> void:
	_rockets_label.text = "ROCKETS  %d" % v

func _on_powerups_changed(active: Array) -> void:
	var seen: Dictionary = {}
	for entry in active:
		var type: int = entry["type"]
		seen[type] = true
		var bar: Control = _bars.get(type)
		if bar == null:
			bar = _make_bar()
			_bars[type] = bar
			_powerup_bars.add_child(bar)
		_update_bar(bar, type, entry["time_left"], entry["duration"])
	# Drop bars for power-ups that expired or were lost this frame.
	for type in _bars.keys():
		if not seen.has(type):
			_bars[type].queue_free()
			_bars.erase(type)

func _make_bar() -> Control:
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(_BAR_WIDTH, _BAR_HEIGHT)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg := ColorRect.new()
	bg.name = "BG"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.08, 0.06, 0.75)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bg)

	var fill := ColorRect.new()
	fill.name = "Fill"
	fill.anchor_top = 0.0
	fill.anchor_bottom = 1.0
	fill.offset_left = _BAR_PAD
	fill.offset_top = _BAR_PAD
	fill.offset_bottom = -_BAR_PAD
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(fill)

	var label := Label.new()
	label.name = "Label"
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 15)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(label)

	return bar

func _update_bar(bar: Control, type: int, time_left: float, duration: float) -> void:
	var fill: ColorRect = bar.get_node("Fill")
	var label: Label = bar.get_node("Label")
	label.text = GameState.powerup_name(type)
	var ratio := clampf(time_left / duration, 0.0, 1.0)
	var full_w := _BAR_WIDTH - _BAR_PAD * 2.0
	fill.offset_left = _BAR_PAD
	fill.offset_right = _BAR_PAD + full_w * ratio
	# Each power-up keeps its own colour, shading to amber as it runs low.
	fill.color = _powerup_color(type).lerp(Color(0.95, 0.6, 0.15, 0.9), 1.0 - ratio)

func _powerup_color(type: int) -> Color:
	match type:
		GameState.PowerUp.SPREAD: return Color(0.25, 0.9, 0.45, 0.9)
		GameState.PowerUp.INVINCIBLE: return Color(0.3, 0.72, 1.0, 0.9)
		_: return Color(0.7, 0.7, 0.7, 0.9)

func _on_player_died() -> void:
	_flash.color = Color(1.0, 1.0, 1.0, 0.6)
	_flash.visible = true
	var tween := create_tween()
	tween.tween_property(_flash, "color:a", 0.0, 0.45)
	tween.tween_callback(func() -> void: _flash.visible = false)
