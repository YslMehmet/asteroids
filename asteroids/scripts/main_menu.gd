extends Control

@onready var _high_score_label: Label = $VBox/HighScoreLabel
@onready var _density_slider: HSlider = $VBox/SliderGrid/DensitySlider
@onready var _density_value: Label = $VBox/SliderGrid/DensityValue
@onready var _speed_slider: HSlider = $VBox/SliderGrid/SpeedSlider
@onready var _speed_value: Label = $VBox/SliderGrid/SpeedValue

func _ready() -> void:
	_high_score_label.text = "HIGH SCORE  %d" % GameState.high_score
	_density_slider.value = GameState.asteroid_density
	_speed_slider.value = GameState.asteroid_speed
	_update_density_label(GameState.asteroid_density)
	_update_speed_label(GameState.asteroid_speed)

func _on_play_pressed() -> void:
	GameState.asteroid_density = _density_slider.value
	GameState.asteroid_speed = _speed_slider.value
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_density_slider_value_changed(value: float) -> void:
	_update_density_label(value)

func _on_speed_slider_value_changed(value: float) -> void:
	_update_speed_label(value)

func _update_density_label(v: float) -> void:
	_density_value.text = "%.2fx" % v

func _update_speed_label(v: float) -> void:
	_speed_value.text = "%.2fx" % v
