---
id: ultrawide-obstacle
name: Ultrawide Obstacle
type: obstacle
tags: [gdd/obstacle]
category: static
scene: src/terrain/obstacles/ultrawide_obstacle.tscn
stats:
  width: 7
  length: 1
  slab_y: 0.9
  slab_height: 0.2
  top: 1
source:
  width: src/terrain/obstacles/ultrawide_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/ultrawide_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/ultrawide_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/ultrawide_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
status: prototype
updated: 2026-12-25
---

# Ultrawide Obstacle

A low wall across the whole track.

## Rules
- There is no way around: jump it or smash it.
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 7 | Side to side (m) | [ultrawide_obstacle.tscn](../../../src/terrain/obstacles/ultrawide_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [ultrawide_obstacle.tscn](../../../src/terrain/obstacles/ultrawide_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 0.9 | Middle of the solid top (m) | [ultrawide_obstacle.tscn](../../../src/terrain/obstacles/ultrawide_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [ultrawide_obstacle.tscn](../../../src/terrain/obstacles/ultrawide_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 1 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |

## Level design use
- A jump check.
- Placed high up it is a ceiling that forces fliers down.

## Where it appears

<!-- gdd:uses ultrawide_obstacle -->

| Block | Count | Weight |
|---|---|---|
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 5 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 1 | 1 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 1 | 5 |
| [terrain_13](../../../src/terrain/terrains/stage2/terrain_13.tscn) | 1 | 3 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 2 | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 1 | 1 |
| [terrain_24](../../../src/terrain/terrains/stage1/terrain_24.tscn) | 1 | 5 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 1 | 3 |

<!-- /gdd -->
