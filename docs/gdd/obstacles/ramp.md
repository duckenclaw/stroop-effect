---
id: ramp
name: Ramp
type: obstacle
tags: [gdd/obstacle]
category: ramp
scene: src/terrain/obstacles/ramp.tscn
stats:
  width: 1
  length: 3
  top: 2
  max_step: 0.4
  lead: 0.1
  tilt_rate: 30
  level_rate: 10
source:
  width: src/terrain/obstacles/ramp.gd#WIDTH
  length: src/terrain/obstacles/ramp.gd#LENGTH
  top: src/terrain/obstacles/ramp.gd#HEIGHT
  max_step: src/player/ramp_rider.gd#MAX_STEP
  lead: src/player/ramp_rider.gd#LEAD
  tilt_rate: src/player/ramp_rider.gd#TILT_RATE
  level_rate: src/player/ramp_rider.gd#LEVEL_RATE
code: [src/terrain/obstacles/ramp.gd, src/player/ramp_rider.gd]
status: prototype
updated: 2026-12-25
---

# Ramp

A slope up to the height of a tall obstacle. The only friendly thing on the track.

## Rules
- Has no color. It can't be smashed, never kills and gives no points.
- The player rides up it by just running. It counts as ground, so jumping works.
- The cube tilts with the slope and levels out afterwards. Only its looks tilt.
- The ride follows the slope exactly at any speed.
- A ramp's side works like a wall.

## Size and tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `width` | 1 | Side to side (m) | [ramp.gd](../../../src/terrain/obstacles/ramp.gd) `WIDTH` |
| `length` | 3 | Along the track (m) | [ramp.gd](../../../src/terrain/obstacles/ramp.gd) `LENGTH` |
| `top` | 2 | Height at the end (m) | [ramp.gd](../../../src/terrain/obstacles/ramp.gd) `HEIGHT` |
| `max_step` | 0.4 | A surface further above the feet than this is a wall, not a slope (m) | [ramp_rider.gd](../../../src/player/ramp_rider.gd) `MAX_STEP` |
| `lead` | 0.1 | Looks this far ahead of the cube (m) | [ramp_rider.gd](../../../src/player/ramp_rider.gd) `LEAD` |
| `tilt_rate` | 30 | How fast the cube tilts to match the slope | [ramp_rider.gd](../../../src/player/ramp_rider.gd) `TILT_RATE` |
| `level_rate` | 10 | How fast it levels out in the air | [ramp_rider.gd](../../../src/player/ramp_rider.gd) `LEVEL_RATE` |

## Level design use
- Way up onto a [long high obstacle](long-high-obstacle.md), often with a pickup on top.
- A launch point: a jump from the top reaches much higher.

## Where it appears

<!-- gdd:uses ramp -->

| Block | Count | Weight |
|---|---|---|
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 1 | 3 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 5 |
| [terrain_6](../../../src/terrain/terrains/stage2/terrain_6.tscn) | 1 | 3 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 1 |
| [terrain_14](../../../src/terrain/terrains/stage1/terrain_14.tscn) | 1 | 5 |
| [terrain_19](../../../src/terrain/terrains/stage1/terrain_19.tscn) | 1 | 5 |
| [terrain_20](../../../src/terrain/terrains/stage1/terrain_20.tscn) | 1 | 5 |
| [terrain_25](../../../src/terrain/terrains/stage1/terrain_25.tscn) | 2 | 5 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 1 | 3 |

<!-- /gdd -->
