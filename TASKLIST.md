# Asteroids – Task List

## v0.1.0 Project Setup
- [x] Configure project settings: window size (1280×720), input actions (thrust, rotate left/right, fire, hyperspace)
- [x] Set up folder structure: `scenes/`, `scripts/`, `assets/sounds/`, `assets/sprites/`
- [x] Create a Main scene as the entry point

## v0.2.0 Player Ship
- [x] Create `Player` scene (CharacterBody2D + CollisionShape2D + Polygon2D)
- [x] Draw ship triangle polygon (classic vector look)
- [x] Implement thrust, rotation, and inertia-based movement in `player.gd`
- [x] Implement screen wrapping (teleport to opposite edge)
- [x] Add invincibility frames + blink effect on respawn

## v0.3.0 Bullets
- [x] Create `Bullet` scene (Area2D + CollisionShape2D + Line2D/Polygon2D)
- [x] Implement forward movement and auto-despawn after max range
- [x] Add fire-rate cooldown on the player

## v0.4.0 Asteroids
- [x] Create `Asteroid` scene supporting 3 sizes (large, medium, small) via a size enum
- [x] Randomize initial velocity, rotation speed, and shape polygon per instance
- [x] Implement screen wrapping
- [x] On hit: large → 2 medium, medium → 2 small, small → destroyed

## v0.5.0 Main Scene & Wave Management
- [x] Spawn a configurable number of large asteroids at wave start (safe zone around player)
- [x] Track active asteroid count; advance wave when all are cleared
- [x] Increase asteroid count each wave

## v0.6.0 Collision & Game Logic
- [x] Bullet hits asteroid → split/destroy asteroid, award points, spawn debris particles
- [x] Asteroid hits player → lose a life, respawn or game over
- [x] Player hits asteroid directly → same as above

## v0.7.0 Score & Lives
- [x] Track score (large=20, medium=50, small=100 pts)
- [x] Track lives (start with 3)
- [x] Award extra life at score threshold (e.g. 10 000)

## v0.8.0 UI
- [x] HUD: score (top-left), lives icons (top-right), current wave (optional)
- [x] Main Menu screen (Play, Quit)
- [x] Game Over screen with final score and Restart button
- [x] Pause menu (ESC)

## v0.9.0 Audio
- [x] Shooting sound
- [x] Asteroid explosion sounds (per size)
- [x] Player death / ship explosion sound
- [x] Thrust loop sound
- [x] Background heartbeat that speeds up as fewer asteroids remain

## v0.10.0 Juice & Polish
- [x] Particle burst on asteroid destruction
- [x] Screen flash on player death
- [x] Hyperspace jump ability (teleport to random position, small chance of death)
- [x] High-score persistence via `FileAccess` / `ConfigFile`

## v0.11.0 Final QA
- [ ] Play-test all waves for difficulty curve
- [ ] Verify screen-wrap edge cases
- [ ] Verify no orphan nodes / memory leaks (use Godot profiler)
- [ ] Export to Windows executable and smoke-test
