---
id: long-high-obstacle
name: Long High Obstacle
type: obstacle
tags: [gdd/obstacle]
category: static
scene: src/terrain/obstacles/long_high_obstacle.tscn
stats:
  width: 1
  length: 3
  slab_y: 1.9
  slab_height: 0.2
  top: 2
source:
  width: src/terrain/obstacles/long_high_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/long_high_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/long_high_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/long_high_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
status: prototype
updated: 2026-12-25
---

# Long High Obstacle

A tall wall along one lane, and the upper road behind a ramp.

## Rules
- Too tall for a jump. Usually reached by a [ramp](ramp.md).
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 1 | Side to side (m) | [long_high_obstacle.tscn](../../../src/terrain/obstacles/long_high_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 3 | Along the track (m) | [long_high_obstacle.tscn](../../../src/terrain/obstacles/long_high_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 1.9 | Middle of the solid top (m) | [long_high_obstacle.tscn](../../../src/terrain/obstacles/long_high_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [long_high_obstacle.tscn](../../../src/terrain/obstacles/long_high_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 2 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |

## Level design use
- A raised path with a pickup on it.
- A long wall that cuts off a lane.

## Where it appears

<!-- gdd:uses long_high_obstacle -->

| Block | Count | Weight |
|---|---|---|
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 1 | 5 |
| [terrain_6](../../../src/terrain/terrains/stage2/terrain_6.tscn) | 2 | 3 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 1 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 2 | 1 |
| [terrain_14](../../../src/terrain/terrains/stage1/terrain_14.tscn) | 1 | 5 |
| [terrain_19](../../../src/terrain/terrains/stage1/terrain_19.tscn) | 1 | 5 |
| [terrain_20](../../../src/terrain/terrains/stage1/terrain_20.tscn) | 1 | 5 |
| [terrain_25](../../../src/terrain/terrains/stage1/terrain_25.tscn) | 1 | 5 |

<!-- /gdd -->
