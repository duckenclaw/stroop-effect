---
id: physics
name: Physics
type: tech
tags: [gdd/tech]
aliases: [Collision layers]
category: physics
params:
  gravity: 12
  sensor_size: [2.5, 3, 4]
  pickup_hitbox: [1, 0.25, 1.25]
source:
  gravity: project.godot#physics/3d/default_gravity
  sensor_size: src/player/player.tscn#ObstacleSensor/Collider:shape:size
  pickup_hitbox: src/player/player.tscn#Hitbox/Collider:shape:size
status: prototype
updated: 2026-12-25
---

# Physics

Everything is on Godot's default layer 1 with mask 1. No layers are named: what an object *is* comes from its class or group.

## Who detects what

| Node | Kind | Job |
|---|---|---|
| `Player/Collider` | Body | Stands on ground, ramps and obstacle tops |
| `Player/Hitbox` | Area | Collects pickups |
| `Player/ObstacleSensor` | Area | Finds obstacles nearby. The [contact rules](../mechanics/obstacle-contact.md) then compare exact boxes. |
| Obstacle `Collider` | Body | Solid slab on top |
| Obstacle `Hitbox` | Area | Body of the obstacle |
| Pickup | Area | Marked by its group |
| `TerrainColliders` | Body | Floor and side walls. One set stays under the player; the special blocks carry their own as well. |

## Why boxes and not collisions
The solid top is as wide as the hitbox, so a cube coming from the side is stopped before the hitboxes overlap. Comparing boxes every physics frame also tells a side touch from a head-on one.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `gravity` | 12 | Pull downward (m/s²) | [project.godot](../../../project.godot) `physics/3d/default_gravity` |
| `sensor_size` | [2.5, 3, 4] | Area searched for obstacles (m) | [player.tscn](../../../src/player/player.tscn) `ObstacleSensor/Collider:shape:size` |
| `pickup_hitbox` | [1, 0.25, 1.25] | Area that collects pickups (m) | [player.tscn](../../../src/player/player.tscn) `Hitbox/Collider:shape:size` |
