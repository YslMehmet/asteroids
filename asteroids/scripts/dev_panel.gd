extends CanvasLayer
## Developer testing bar pinned to the top of the game view. Lists every
## power-up with a number-key shortcut (1-9, then 0) that grants it instantly.
## Purely a dev aid — safe to remove the DevPanel instance for a release build.

# Key labels in shortcut order; index i maps to PowerUp.values()[i].
const KEYCAPS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]

@onready var _row: HBoxContainer = $Bar/Row

func _ready() -> void:
	# Stay responsive even while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()

func _build() -> void:
	var title := Label.new()
	title.text = "DEV  ·  grant power-up:"
	title.add_theme_color_override("font_color", Color(0.55, 0.6, 0.7))
	title.add_theme_font_size_override("font_size", 14)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_row.add_child(title)

	var types: Array = GameState.PowerUp.values()
	for i in mini(types.size(), KEYCAPS.size()):
		_row.add_child(_make_chip(KEYCAPS[i], GameState.powerup_name(types[i])))

func _make_chip(keycap: String, label_text: String) -> Control:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)

	var key := Label.new()
	key.text = "[%s]" % keycap
	key.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	key.add_theme_font_size_override("font_size", 16)
	key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(key)

	var nm := Label.new()
	nm.text = label_text
	nm.add_theme_color_override("font_color", Color(0.9, 0.92, 0.96))
	nm.add_theme_font_size_override("font_size", 16)
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(nm)

	return box

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or event.echo or not event.pressed:
		return
	var idx := _index_for_keycode(event.keycode)
	if idx < 0:
		return
	var types: Array = GameState.PowerUp.values()
	if idx < types.size():
		GameState.grant_powerup(types[idx])
		get_viewport().set_input_as_handled()

# Maps number-row keys to a power-up index: 1..9 -> 0..8, 0 -> 9.
func _index_for_keycode(keycode: int) -> int:
	if keycode == KEY_0:
		return 9
	if keycode >= KEY_1 and keycode <= KEY_9:
		return keycode - KEY_1
	return -1
