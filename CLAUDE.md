# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Running the Project

The Godot project root is `asteroids/` (contains `project.godot`). All `res://` paths resolve from there.

Run from the editor, or via CLI if `godot` is on PATH:
```
godot --path asteroids/          # open editor
godot --path asteroids/ --headless   # headless (no window, useful for CI)
```

There is no separate build step — Godot compiles GDScript at runtime.

## Project Configuration

- **Engine:** Godot 4.7, Forward Plus renderer, D3D12 on Windows
- **Stretch mode:** `canvas_items / expand` — UI and game world scale together; design at 1280×720
- **Physics:** Jolt Physics (3D engine; 2D physics uses Godot's built-in Box2D-based engine)

## Planned Architecture

This is a 2D Asteroids clone. The intended scene/script layout:

```
asteroids/
  scenes/
    main.tscn          # root scene; owns wave spawning and game-state machine
    player.tscn        # CharacterBody2D — ship movement, shooting, screen-wrap
    bullet.tscn        # Area2D — travels forward, auto-despawns on distance/collision
    asteroid.tscn      # RigidBody2D — parameterised by Size enum (LARGE/MEDIUM/SMALL)
    ui/
      hud.tscn         # score, lives, wave label
      main_menu.tscn
      game_over.tscn
  scripts/
    main.gd
    player.gd
    bullet.gd
    asteroid.gd
    game_state.gd      # autoload — score, lives, wave, signals
  assets/
    sounds/
    sprites/
```

**Autoload:** `game_state.gd` is registered as the `GameState` singleton. All scenes read/write score, lives, and wave through it and listen to its signals (`player_died`, `wave_cleared`, `score_changed`).

**Screen wrapping** is implemented the same way for Player, Bullet, and Asteroid: when the node exits one viewport edge it is teleported to the opposite edge. A shared helper method or mixin pattern keeps this DRY.

**Asteroid splitting:** the `Asteroid` node emits a `split` signal carrying its world position and size on death. `main.gd` handles spawning the two child asteroids so asteroid nodes never spawn their own children.

**Wave progression:** `main.gd` tracks living asteroid count via a group (`"asteroids"`). When the group empties it increments the wave counter in `GameState` and spawns the next wave with `initial_count + wave * 2` large asteroids, keeping a safe-zone radius around the player.
