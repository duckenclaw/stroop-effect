---
id: high-obstacle
name: High Obstacle
type: obstacle
tags: [gdd/obstacle]
category: static
scene: src/terrain/obstacles/high_obstacle.tscn
stats:
  width: 1
  length: 1
  slab_y: 1.9
  slab_height: 0.2
  top: 2
source:
  width: src/terrain/obstacles/high_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/high_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/high_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/high_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
status: prototype
updated: 2026-12-25
---

# High Obstacle

One lane, too tall for a jump.

## Rules
- Change lane or have the right color. A [double jump](../pickups/double-jump.md), [slam bounce](../mechanics/slam.md) or [Flight](../pickups/flight.md) gets on top.
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 1 | Side to side (m) | [high_obstacle.tscn](../../../src/terrain/obstacles/high_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [high_obstacle.tscn](../../../src/terrain/obstacles/high_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 1.9 | Middle of the solid top (m) | [high_obstacle.tscn](../../../src/terrain/obstacles/high_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [high_obstacle.tscn](../../../src/terrain/obstacles/high_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 2 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |

## Level design use
- Forces a lane change.
- A pillar under a ceiling.

## Where it appears

<!-- gdd:uses high_obstacle -->

| Block | Count | Weight |
|---|---|---|
| [terrain_0](../../../src/terrain/terrains/stage1/terrain_0.tscn) | 1 | 5 |
| [terrain_1](../../../src/terrain/terrains/stage1/terrain_1.tscn) | 1 | 5 |
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 1 | 3 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 5 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 1 |
| [terrain_21](../../../src/terrain/terrains/stage1/terrain_21.tscn) | 1 | 5 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 1 | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 4 | 1 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 1 | 3 |

<!-- /gdd -->
