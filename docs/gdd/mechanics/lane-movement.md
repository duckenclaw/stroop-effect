---
id: lane-movement
name: Lane Movement
type: mechanic
tags: [gdd/mechanic]
aliases: [Lanes, Tracks]
category: movement
params:
  track_positions: [-2, 0, 2]
  move_speed: 7.5
  track_reached: 0.1
source:
  track_positions: src/player/player.gd#TRACK_POSITIONS
  move_speed: src/player/player.gd#MOVE_SPEED
  track_reached: src/player/player.gd#TRACK_REACHED
code: [src/player/player.gd]
status: prototype
updated: 2026-12-25
---

# Lane Movement

The player runs forward on their own and picks one of three lanes. In truth the cube stays in place and [the track moves](terrain-belt.md).

## Rules
- One press moves one lane. Holding the key does nothing.
- The outer lanes are the end: there is no wrapping around.
- The cube slides to the new lane, fast at first and then easing in. It feels the same at any frame rate.
- Lanes can be changed in the air.
- While the cube is further than `track_reached` from its lane it counts as *changing lane*, which makes [contact](obstacle-contact.md) more forgiving.
- An obstacle can push the player back a lane; see [Obstacle contact](obstacle-contact.md).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `track_positions` | [-2, 0, 2] | X of the left, center and right lane (m) | [player.gd](../../../src/player/player.gd) `TRACK_POSITIONS` |
| `move_speed` | 7.5 | How quickly the cube closes in on its lane; higher is snappier | [player.gd](../../../src/player/player.gd) `MOVE_SPEED` |
| `track_reached` | 0.1 | Closer to the lane than this (m), the lane change is over | [player.gd](../../../src/player/player.gd) `TRACK_REACHED` |
