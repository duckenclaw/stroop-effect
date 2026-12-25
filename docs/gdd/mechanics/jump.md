---
id: jump
name: Jump
type: mechanic
tags: [gdd/mechanic]
category: movement
params:
  jump_velocity: 5.5
  gravity: 12
  jump_height: 1.26
  air_time: 0.9167
source:
  jump_velocity: src/player/player.gd#JUMP_VELOCITY
  gravity: project.godot#physics/3d/default_gravity
  jump_height: '= pow(jump_velocity, 2) / (2.0 * gravity)'
  air_time: '= 2.0 * jump_velocity / gravity'
code: [src/player/player.gd]
status: prototype
updated: 2026-12-25
---

# Jump

A short hop over low obstacles, or up onto wide ones.

## Rules
- Only from the ground or a [ramp](../obstacles/ramp.md), unless [Double Jump](../pickups/double-jump.md) is active.
- Height is fixed; holding the key makes no difference.
- With [Flight](../pickups/flight.md) active, jumping hovers instead.
- Right after a [slam](slam.md) bounce a jump is ignored, so it can't replace the higher bounce.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `jump_velocity` | 5.5 | Upward speed at takeoff (m/s) | [player.gd](../../../src/player/player.gd) `JUMP_VELOCITY` |
| `gravity` | 12 | Pull downward (m/s²) | [project.godot](../../../project.godot) `physics/3d/default_gravity` |
| `jump_height` | 1.26 | How high the feet get (m) | worked out: `pow(jump_velocity, 2) / (2.0 * gravity)` |
| `air_time` | 0.9167 | Time in the air on flat ground (s) | worked out: `2.0 * jump_velocity / gravity` |

A plain jump just clears a [low obstacle](../obstacles/low-obstacle.md) but not a [high one](../obstacles/high-obstacle.md). Gravity is higher than Earth's, for a snappier arc.
