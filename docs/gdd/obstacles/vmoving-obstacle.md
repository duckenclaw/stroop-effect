---
id: vmoving-obstacle
name: Pounding Obstacle
type: obstacle
tags: [gdd/obstacle]
category: moving
scene: src/terrain/obstacles/vmoving_obstacle.tscn
stats:
  width: 1
  length: 1
  slab_y: 1.1
  slab_height: 0.2
  top: 1.2
  cycle: 3
  mesh_low: 0.6
  mesh_high: 3.6
  rise: 3
source:
  width: src/terrain/obstacles/vmoving_obstacle.tscn#Hitbox/Collider:shape:size:x
  length: src/terrain/obstacles/vmoving_obstacle.tscn#Hitbox/Collider:shape:size:z
  slab_y: src/terrain/obstacles/vmoving_obstacle.tscn#Collider:position:y
  slab_height: src/terrain/obstacles/vmoving_obstacle.tscn#Collider:shape:size:y
  top: '= slab_y + slab_height / 2.0'
  cycle: src/terrain/obstacles/vmoving_obstacle.tscn#anim:obstacle_slam
  mesh_low: 'src/terrain/obstacles/vmoving_obstacle.tscn#/"times": PackedFloat32Array\(0, 2\.5, 2\.75, 3\).*?"values": \[Vector3\([^,]+, ([\d.]+)/'
  mesh_high: 'src/terrain/obstacles/vmoving_obstacle.tscn#/"times": PackedFloat32Array\(0, 2\.5, 2\.75, 3\).*?"values": \[Vector3\([^)]*\), Vector3\([^,]+, ([\d.]+)/'
  rise: '= mesh_high - mesh_low'
status: prototype
updated: 2026-12-25
---

# Pounding Obstacle

A prism that rises slowly and slams down.

## Rules
- Climbs `rise` meters over 2.5 s, then drops in a quarter of a second. One round takes `cycle` seconds.
- While it is high up the player can run underneath.
- Size below is for its lowest position. At the top, the solid slab sits lower than the shape you see ([Q7](../decisions.md)).
- Color, contact and scoring: see [shared rules](README.md#shared-rules).

## Size

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 1 | Side to side (m) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) `Hitbox/Collider:shape:size:x` |
| `length` | 1 | Along the track (m) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) `Hitbox/Collider:shape:size:z` |
| `slab_y` | 1.1 | Middle of the solid top (m) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) `Collider:position:y` |
| `slab_height` | 0.2 | Thickness of the solid top (m) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) `Collider:shape:size:y` |
| `top` | 1.2 | Height the player stands at (m) | worked out: `slab_y + slab_height / 2.0` |
| `cycle` | 3 | One full round (s) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) `anim:obstacle_slam` |
| `mesh_low` | 0.6 | Middle of the shape at its lowest (m) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) keyframe in the animation |
| `mesh_high` | 3.6 | Middle of the shape at its highest (m) | [vmoving_obstacle.tscn](../../../src/terrain/obstacles/vmoving_obstacle.tscn) keyframe in the animation |
| `rise` | 3 | How far it climbs (m) | worked out: `mesh_high - mesh_low` |

## Level design use
- A gate that opens and closes.
- Pairs with strafing obstacles in stage 3.

## Where it appears

<!-- gdd:uses vmoving_obstacle -->

| Block | Count | In stage pools |
|---|---|---|
| [terrain_10](../../../src/terrain/terrains/stage3/terrain_10.tscn) | 4 | 3 |
| [terrain_13](../../../src/terrain/terrains/stage2/terrain_13.tscn) | 3 | 2, 3 |
| [terrain_17](../../../src/terrain/terrains/stage3/terrain_17.tscn) | 3 | 3 |

<!-- /gdd -->
