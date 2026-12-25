---
id: wide-obstacle
name: Wide Obstacle
type: obstacle
tags: [gdd/obstacle]
category: static
scene: src/terrain/obstacles/wide_obstacle.tscn
stats:
  width: 4
  length: 1
  slab_y: 0.9
  slab_height: 0.2
  top: 1
source:
  width: src/terrain/obstacles/wide_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/wide_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/wide_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/wide_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
status: prototype
updated: 2026-12-25
---

# Wide Obstacle

A low wall across about two lanes.

## Rules
- One free lane is left beside it, or jump over.
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 4 | Side to side (m) | [wide_obstacle.tscn](../../../src/terrain/obstacles/wide_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [wide_obstacle.tscn](../../../src/terrain/obstacles/wide_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 0.9 | Middle of the solid top (m) | [wide_obstacle.tscn](../../../src/terrain/obstacles/wide_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [wide_obstacle.tscn](../../../src/terrain/obstacles/wide_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 1 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |

## Level design use
- Pushes the player to one side.
- Two stacked make the brick walls of the [flight blocks](../stages/flight-blocks.md).

## Where it appears

<!-- gdd:uses wide_obstacle -->

| Block | Count | In stage pools |
|---|---|---|
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 3 | 2, 3 |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 1 | 1, 2, 3 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 3 | 3 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 2 | 2, 3 |
| [terrain_18](../../../src/terrain/terrains/stage1/terrain_18.tscn) | 2 | 1 |
| [terrain_21](../../../src/terrain/terrains/stage1/terrain_21.tscn) | 16 | 1, 2, 3 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 10 | 2, 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 9 | 3 |

<!-- /gdd -->
