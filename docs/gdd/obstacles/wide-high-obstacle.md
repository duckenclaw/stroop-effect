---
id: wide-high-obstacle
name: Wide High Obstacle
type: obstacle
tags: [gdd/obstacle]
category: static
scene: src/terrain/obstacles/wide_high_obstacle.tscn
stats:
  width: 4
  length: 1
  slab_y: 1.85
  slab_height: 0.2
  top: 1.95
source:
  width: src/terrain/obstacles/wide_high_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/wide_high_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/wide_high_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/wide_high_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
status: prototype
updated: 2026-12-27
---

# Wide High Obstacle

A tall wall across about two lanes.

## Rules
- One free lane is left beside it. Too tall to jump; a flier passes just over it, and can slam onto it.
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 4 | Side to side (m) | [wide_high_obstacle.tscn](../../../src/terrain/obstacles/wide_high_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [wide_high_obstacle.tscn](../../../src/terrain/obstacles/wide_high_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 1.85 | Middle of the solid top (m) | [wide_high_obstacle.tscn](../../../src/terrain/obstacles/wide_high_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [wide_high_obstacle.tscn](../../../src/terrain/obstacles/wide_high_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 1.95 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |

## Level design use
- The brick walls of the [flight blocks](../stages/flight-blocks.md).
- The model is 2 m high. The solid top is a little lower, so a flier does not stand on it and can still slam.

## Model
`wide_high_block.glb` from Blender. Godot saves its mesh as `smooth_wide_high_cube.res` on import, which the scene uses.

## Where it appears

<!-- gdd:uses wide_high_obstacle -->

| Block | Count | Weight |
|---|---|---|
| [terrain_21](../../../src/terrain/terrains/stage1/terrain_21.tscn) | 8 | 5 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 5 | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 4 | 1 |

<!-- /gdd -->
