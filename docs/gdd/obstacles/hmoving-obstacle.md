---
id: hmoving-obstacle
name: Strafing Obstacle
type: obstacle
tags: [gdd/obstacle]
category: moving
scene: src/terrain/obstacles/hmoving_obstacle.tscn
stats:
  width: 1
  length: 1
  slab_y: 1.1
  slab_height: 0.2
  top: 1.2
  cycle: 5
  travel: 4
source:
  width: src/terrain/obstacles/hmoving_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/hmoving_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/hmoving_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/hmoving_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
  cycle: src/terrain/obstacles/hmoving_obstacle.tscn#anim:strafe
  travel: 'src/terrain/obstacles/hmoving_obstacle.tscn#/tracks\/0\/path = NodePath\("Mesh:position"\)[^&]*?"times": PackedFloat32Array\(0, 2, 2\.5.*?Vector3\((4)/'
status: prototype
updated: 2026-12-25
---

# Strafing Obstacle

A prism that darts across the track and back.

## Rules
- Waits, darts `travel` meters sideways in half a second, waits, darts back. One round takes `cycle` seconds.
- Hitting a waiting player from the side pushes them a lane over instead of killing them.
- It starts moving when its block is added, far ahead, so where it is on arrival depends on [speed](../mechanics/speed-ramp.md).
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 1 | Side to side (m) | [hmoving_obstacle.tscn](../../../src/terrain/obstacles/hmoving_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [hmoving_obstacle.tscn](../../../src/terrain/obstacles/hmoving_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 1.1 | Middle of the solid top (m) | [hmoving_obstacle.tscn](../../../src/terrain/obstacles/hmoving_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [hmoving_obstacle.tscn](../../../src/terrain/obstacles/hmoving_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 1.2 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |
| `cycle` | 5 | One full round (s) | [hmoving_obstacle.tscn](../../../src/terrain/obstacles/hmoving_obstacle.tscn) `anim:strafe` |
| `travel` | 4 | How far it moves sideways (m) | [hmoving_obstacle.tscn](../../../src/terrain/obstacles/hmoving_obstacle.tscn) keyframe in the animation |

## Level design use
- Timing instead of reading.
- Several in a row make a moving gate.

## Where it appears

<!-- gdd:uses hmoving_obstacle -->

| Block | Count | In stage pools |
|---|---|---|
| [terrain_11](../../../src/terrain/terrains/stage2/terrain_11.tscn) | 3 | 2, 3 |
| [terrain_15](../../../src/terrain/terrains/stage1/terrain_15.tscn) | 2 | 1, 2, 3 |
| [terrain_16](../../../src/terrain/terrains/stage2/terrain_16.tscn) | 4 | 2, 3 |
| [terrain_17](../../../src/terrain/terrains/stage3/terrain_17.tscn) | 4 | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 1 | 3 |

<!-- /gdd -->
