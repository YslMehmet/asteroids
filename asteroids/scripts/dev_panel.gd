extends CanvasLayer
## Developer testing bar pinned to the top of the game view. Lists every dev
## grant (power-ups, rocket ammo, ...) with a number-key shortcut (1-9, then 0)
## that triggers it instantly. Purely a dev aid — safe to remove the DevPanel
## instance for a release build.

# Key labels in shortcut order; index i maps to _actions[i].
const KEYCAPS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
# Rockets handed out per dev press (a testing batch, not the pickup amount).
const DEV_ROCKETS := 5

@onready var _row: HBoxContainer = $Bar/Row

# Ordered list of { "label": String, "call": Callable }; index = shortcut.
var _actions: Array = []

func _ready() -> void:
	# Stay responsive even while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()

func _build() -> void:
	# Every power-up, then any other grants (rocket ammo, ...).
	for type in GameState.PowerUp.values():
		var t: int = type
		_actions.append({
			"label": GameState.powerup_name(t),
			"call": func() -> void: GameState.grant_powerup(t),
		})
	_actions.append({
		"label": "ROCKETS +%d" % DEV_ROCKETS,
		"call": func() -> void: GameState.add_rockets(DEV_ROCKETS),
	})

	var title := Label.new()
	title.text = "DEV  ·  grant:"
	title.add_theme_color_override("font_color", Color(0.55, 0.6, 0.7))
	title.add_theme_font_size_override("font_size", 14)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_row.add_child(title)

	for i in mini(_actions.size(), KEYCAPS.size()):
		_row.add_child(_make_chip(KEYCAPS[i], _actions[i]["label"]))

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
	if idx < 0 or idx >= _actions.size():
		return
	_actions[idx]["call"].call()
	get_viewport().set_input_as_handled()

# Maps number-row keys to an action index: 1..9 -> 0..8, 0 -> 9.
func _index_for_keycode(keycode: int) -> int:
	if keycode == KEY_0:
		return 9
	if keycode >= KEY_1 and keycode <= KEY_9:
		return keycode - KEY_1
	return -1
