---
id: obstacle-contact
name: Obstacle Contact
type: mechanic
tags: [gdd/mechanic]
aliases: [Collision rules, Take, Block, Crash]
category: core
params:
  take_reach_side: 0.3
  take_reach_length: 0.35
  sideways_overlap: 0.5
  graze_overlap: 0.25
  crash_bottom: 0.375
  crash_top: 0.625
  touch: 0.05
source:
  take_reach_side: src/player/obstacle_sensor.gd#TAKE_REACH_SIDE
  take_reach_length: src/player/obstacle_sensor.gd#TAKE_REACH_LENGTH
  sideways_overlap: src/player/obstacle_sensor.gd#SIDEWAYS_OVERLAP
  graze_overlap: src/player/obstacle_sensor.gd#GRAZE_OVERLAP
  crash_bottom: src/player/obstacle_sensor.gd#CRASH_BOTTOM
  crash_top: src/player/obstacle_sensor.gd#CRASH_TOP
  touch: src/player/obstacle_sensor.gd#TOUCH
code: [src/player/obstacle_sensor.gd, src/player/player.gd]
status: prototype
updated: 2026-12-27
---

# Obstacle Contact

What happens when the cube touches an obstacle. The rules lean toward the player: the right color is easy to take, the wrong one kills only head-on.

## Outcomes

| Obstacle | How it is touched | Result |
|---|---|---|
| True color | Any way at all | **Take:** it [breaks](../feel/destruction.md) and [scores](scoring-and-streak.md) |
| Other color | From the side, moving in | **Block:** the player is sent back to the free lane beside it |
| Other color | Clipped while moving out of its way | Ignored |
| Other color | On top | Safe to stand on |
| Other color | Head-on | **Crash:** the run ends, unless a [Shield](../pickups/shield.md) takes it |

There are no lives. One crash [ends the run](run-flow.md). With a [Shield](../pickups/shield.md) the shield and the obstacle break instead, and the obstacle scores.

## Details
- While changing lane the player reaches further for the right color (`take_reach_*`).
- Head-on, only a band in the middle of the cube is fatal, so catching an edge with the bottom of the cube is forgiven.
- A [strafing obstacle](../obstacles/hmoving-obstacle.md) that hits a waiting player from the side pushes them one lane over. With no lane left it slides past.
- Colors are compared by name, never by looks.
- A take, a block and a crash all [shake the camera](../feel/camera.md).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `take_reach_side` | 0.3 | Extra reach sideways for the right color, while changing lane (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `TAKE_REACH_SIDE` |
| `take_reach_length` | 0.35 | The same, ahead and behind (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `TAKE_REACH_LENGTH` |
| `sideways_overlap` | 0.5 | Moving in with less of the cube than this in front of the obstacle is a block, not a crash | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `SIDEWAYS_OVERLAP` |
| `graze_overlap` | 0.25 | Moving out, this much of the cube may still clip it | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `GRAZE_OVERLAP` |
| `crash_bottom` | 0.375 | Bottom of the fatal band, above the feet (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `CRASH_BOTTOM` |
| `crash_top` | 0.625 | Top of the fatal band, above the feet (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `CRASH_TOP` |
| `touch` | 0.05 | Margin for noticing an obstacle that stops the cube (m) | [obstacle_sensor.gd](../../../src/player/obstacle_sensor.gd) `TOUCH` |
