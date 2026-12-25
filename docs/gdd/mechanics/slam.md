---
id: slam
name: Slam
type: mechanic
tags: [gdd/mechanic]
aliases: [Slam bounce]
category: movement
params:
  slam_impulse: 20
  jump_velocity: 5.5
  bounce_multiplier: 1.5
  gravity: 12
  bounce_velocity: 8.25
  bounce_height: 2.84
  slam_reach: 0.2
  slam_height: 0.35
source:
  slam_impulse: src/player/player.gd#SLAM_IMPULSE
  jump_velocity: src/player/player.gd#JUMP_VELOCITY
  bounce_multiplier: src/player/player.gd#SLAM_BOUNCE_MULTIPLIER
  gravity: project.godot#physics/3d/default_gravity
  bounce_velocity: '= jump_velocity * bounce_multiplier'
  bounce_height: '= pow(bounce_velocity, 2) / (2.0 * gravity)'
  slam_reach: src/player/obstacle_sensor.gd#SLAM_REACH
  slam_height: src/player/obstacle_sensor.gd#SLAM_HEIGHT
code: [src/player/player.gd, src/player/obstacle_sensor.gd]
status: prototype
updated: 2026-12-25
---

# Slam

A dive to the ground. Landing on the right color smashes it and throws the player up, higher than any jump.

## Rules
- Only in the air, once per airtime.
- Ends hovering from [Flight](../pickups/flight.md). The power-up keeps running, so the next jump hovers again.
- On landing, everything under the cube and up to `slam_reach` around it is hit.

| Landing on | Result |
|---|---|
| Player's true color | Smashed, scores, **bounces the player up** |
| Another color | Nothing breaks and nobody dies; the cube does a small hop animation |
| Ground | Just lands |

- Slamming into the *side* of a matching obstacle also counts, and bounces.
- Several matching obstacles under the cube are all smashed.
- Every slam landing [shakes the camera](../feel/camera.md).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `slam_impulse` | 20 | Downward kick when pressed (m/s) | [player.gd](../../../src/player/player.gd) `SLAM_IMPULSE` |
| `jump_velocity` | 5.5 | Base of the bounce (m/s) | [player.gd](../../../src/player/player.gd) `JUMP_VELOCITY` |
| `bounce_multiplier` | 1.5 | Bounce compared with a jump | [player.gd](../../../src/player/player.gd) `SLAM_BOUNCE_MULTIPLIER` |
| `gravity` | 12 | Pull downward (m/s²) | [project.godot](../../../project.godot) `physics/3d/default_gravity` |
| `bounce_velocity` | 8.25 | Upward speed of the bounce (m/s) | worked out: `jump_velocity * bounce_multiplier` |
| `bounce_height` | 2.84 | How high the bounce goes above the takeoff point (m) | worked out: `pow(bounce_velocity, 2) / (2.0 * gravity)` |
| `slam_reach` | 0.2 | Extra reach around the cube on landing (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `SLAM_REACH` |
| `slam_height` | 0.35 | An obstacle top this close to the feet counts as landed on (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `SLAM_HEIGHT` |
