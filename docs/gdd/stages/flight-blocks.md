---
id: flight-blocks
name: Flight Blocks
type: stage
tags: [gdd/stage]
category: flight
stats:
  brick_offset: 0.8
  slab_y: 0.9
  slab_height: 0.2
  brick_top: 1.8
  jump_velocity: 5.5
  gravity: 12
  jump_height: 1.26
  flight_height: 2
  ceiling_y: 2
  camera_height: 4
source:
  brick_offset: src/terrain/terrains/stage1/terrain_21.tscn#Brick1Top:position:y
  slab_y: src/terrain/obstacles/wide_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/wide_obstacle.tscn#Collider:shape:size:y
  brick_top: '= brick_offset + slab_y + slab_height / 2.0'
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
- **Brick wall:** two [wide obstacles](../obstacles/wide-obstacle.md) stacked. The top is above a jump and just under a flier's feet. One layer alone could be jumped onto.
- **Staggered rows:** walls alternate left and right, so the gaps lead nowhere.
- **Ceiling:** an obstacle at flight height. It blocks the air and leaves the ground free.
- **Not too tall:** the camera is at `camera_height`. An obstacle on top of bricks must stay below it, or it hides the track as it passes.

## Heights

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `brick_offset` | 0.8 | How far the second layer is raised (m) | [terrain_21.tscn](../../../src/terrain/terrains/stage1/terrain_21.tscn) `Brick1Top:position:y` |
| `slab_y` | 0.9 | Middle of the wide obstacle's solid top (m) | [wide_obstacle.tscn](../../../src/terrain/obstacles/wide_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of that top (m) | [wide_obstacle.tscn](../../../src/terrain/obstacles/wide_obstacle.tscn) `Collider:shape:size:y` |
| `brick_top` | 1.8 | Top of a brick wall (m) | worked out: `brick_offset + slab_y + slab_height / 2.0` |
| `jump_velocity` | 5.5 | Jump speed (m/s) | [player.gd](../../../src/player/player.gd) `JUMP_VELOCITY` |
| `gravity` | 12 | Pull downward (m/s²) | [project.godot](../../../project.godot) `physics/3d/default_gravity` |
| `jump_height` | 1.26 | Highest a jump gets (m) | worked out: `pow(jump_velocity, 2) / (2.0 * gravity)` |
| `flight_height` | 2 | Feet of a flying player (m) | [player.gd](../../../src/player/player.gd) `FLIGHT_HEIGHT` |
| `ceiling_y` | 2 | Bottom of a ceiling (m) | [terrain_22.tscn](../../../src/terrain/terrains/stage2/terrain_22.tscn) `Ceiling1:position:y` |
| `camera_height` | 4 | Height of the camera (m) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `GAMEPLAY_POSITION.y` |
