---
id: low-obstacle
name: Low Obstacle
type: obstacle
tags: [gdd/obstacle]
category: static
scene: src/terrain/obstacles/low_obstacle.tscn
stats:
  width: 1
  length: 1
  slab_y: 1.1
  slab_height: 0.2
  top: 1.2
source:
  width: src/terrain/obstacles/low_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/low_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/low_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/low_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
status: prototype
updated: 2026-12-25
---

# Low Obstacle

The basic block: one lane, low enough to jump.

## Rules
- A plain [jump](../mechanics/jump.md) clears it, only just.
- Can be landed on.
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 1 | Side to side (m) | [low_obstacle.tscn](../../../src/terrain/obstacles/low_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [low_obstacle.tscn](../../../src/terrain/obstacles/low_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 1.1 | Middle of the solid top (m) | [low_obstacle.tscn](../../../src/terrain/obstacles/low_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [low_obstacle.tscn](../../../src/terrain/obstacles/low_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 1.2 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |

## Level design use
- The first lesson: dodge, jump or smash.
- Placed high up it closes an air lane in the [flight blocks](../stages/flight-blocks.md).

## Where it appears

<!-- gdd:uses low_obstacle -->

| Block | Count | Weight |
|---|---|---|
| [terrain_0](../../../src/terrain/terrains/stage1/terrain_0.tscn) | 2 | 5 |
| [terrain_1](../../../src/terrain/terrains/stage1/terrain_1.tscn) | 1 | 5 |
| [terrain_2](../../../src/terrain/terrains/stage2/terrain_2.tscn) | 4 | 3 |
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 1 | 3 |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 1 | 5 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 5 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 1 | 3 |
| [terrain_10](../../../src/terrain/terrains/stage3/terrain_10.tscn) | 1 | 1 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 3 | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 2 | 1 |
| [terrain_25](../../../src/terrain/terrains/stage1/terrain_25.tscn) | 2 | 5 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 2 | 3 |

<!-- /gdd -->
