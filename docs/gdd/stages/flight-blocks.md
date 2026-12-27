---
id: flight-blocks
name: Flight Blocks
type: stage
tags: [gdd/stage]
category: flight
stats:
  slab_y: 1.85
  slab_height: 0.2
  brick_top: 1.95
  jump_velocity: 5.5
  gravity: 12
  jump_height: 1.26
  flight_height: 2
  ceiling_y: 2
  camera_height: 4
source:
  slab_y: src/terrain/obstacles/wide_high_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/wide_high_obstacle.tscn#Collider:shape:size:y
  brick_top: '= slab_y + slab_height / 2.0'
  jump_velocity: src/player/player.gd#JUMP_VELOCITY
  gravity: project.godot#physics/3d/default_gravity
  jump_height: '= pow(jump_velocity, 2) / (2.0 * gravity)'
  flight_height: src/player/player.gd#FLIGHT_HEIGHT
  ceiling_y: src/terrain/terrains/stage2/terrain_22.tscn#Ceiling1:position:y
  camera_height: src/controllers/camera_controller.gd#GAMEPLAY_POSITION.y
status: prototype
updated: 2026-12-27
---

# Flight Blocks

Three long blocks, from easy to hard, built around [Flight](../pickups/flight.md). Each starts with a Flight pickup in every lane, so nobody can miss it.

| Block | Folder | Route |
|---|---|---|
| `terrain_21` | `stage1` | Fly over a field of staggered bricks, dodge one obstacle at the end |
| `terrain_22` | `stage2` | Fly over bricks through the one open lane, slam under a ceiling past a pillar, fly again over bricks and dodge one obstacle |
| `terrain_23` | `stage3` | The same with one open lane on the ground too, then fly past a strafing obstacle, then a last gate: stay in the air on the left, or slam and run on the right |

Matching colors can still be smashed on the way.

## Building rules
- **Brick wall:** a [wide high obstacle](../obstacles/wide-high-obstacle.md). The top is above a jump and just under a flier's feet. What stands on it goes at 2 m.
- **Staggered rows:** walls alternate left and right, so the gaps lead nowhere.
- **Ceiling:** an obstacle at flight height. It blocks the air and leaves the ground free.
- **Not too tall:** the camera is at `camera_height`. An obstacle on top of bricks must stay below it, or it hides the track as it passes.

## Heights

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `slab_y` | 1.85 | Middle of the wall's solid top (m) | [wide_high_obstacle.tscn](../../../src/terrain/obstacles/wide_high_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of that top (m) | [wide_high_obstacle.tscn](../../../src/terrain/obstacles/wide_high_obstacle.tscn) `Collider:shape:size:y` |
| `brick_top` | 1.95 | Top of a brick wall (m) | worked out: `slab_y + slab_height / 2.0` |
| `jump_velocity` | 5.5 | Jump speed (m/s) | [player.gd](../../../src/player/player.gd) `JUMP_VELOCITY` |
| `gravity` | 12 | Pull downward (m/s²) | [project.godot](../../../project.godot) `physics/3d/default_gravity` |
| `jump_height` | 1.26 | Highest a jump gets (m) | worked out: `pow(jump_velocity, 2) / (2.0 * gravity)` |
| `flight_height` | 2 | Feet of a flying player (m) | [player.gd](../../../src/player/player.gd) `FLIGHT_HEIGHT` |
| `ceiling_y` | 2 | Bottom of a ceiling (m) | [terrain_22.tscn](../../../src/terrain/terrains/stage2/terrain_22.tscn) `Ceiling1:position:y` |
| `camera_height` | 4 | Height of the camera (m) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `GAMEPLAY_POSITION.y` |
