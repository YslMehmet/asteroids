# Asteroids

A 2D Asteroids clone built with Godot 4.7 and GDScript.

## Requirements

- [Godot 4.7](https://godotengine.org/) (Forward Plus renderer)

## Running

Open the project in the Godot editor:

```
godot --path asteroids/
```

Or run headless (no window):

```
godot --path asteroids/ --headless
```

The project root for Godot is the `asteroids/` subdirectory — all `res://` paths resolve from there.

## Project Structure

```
asteroids/
  scenes/
    main.tscn          # Root scene; wave spawning and game-state machine
    player.tscn        # CharacterBody2D — ship movement, shooting, screen-wrap
    bullet.tscn        # Area2D — travels forward, auto-despawns on distance/collision
    asteroid.tscn      # RigidBody2D — parameterised by Size enum (LARGE/MEDIUM/SMALL)
    ui/
      hud.tscn         # Score, lives, wave label
      main_menu.tscn
      game_over.tscn
  scripts/
    main.gd
    player.gd
    bullet.gd
    asteroid.gd
    game_state.gd      # Autoload singleton — score, lives, wave, signals
  assets/
    sounds/
    sprites/
```

## License

MIT — see [LICENSE](LICENSE).
