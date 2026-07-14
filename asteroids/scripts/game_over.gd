extends Control

@onready var _score_label: Label = $VBox/ScoreLabel
@onready var _high_score_label: Label = $VBox/HighScoreLabel

func _ready() -> void:
	_score_label.text = "SCORE  %d" % GameState.score
	_high_score_label.text = "HIGH SCORE  %d" % GameState.high_score

func _on_restart_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
