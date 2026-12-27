---
id: player-effects
name: Player Effects
type: feel
tags: [gdd/feel]
aliases: [Trail, Puffs, Color burst]
category: visual
params:
  trail_points: 28
  trail_width: 0.22
  trail_alpha: 0.45
  puff_lane: 10
  puff_jump: 14
  puff_slam_start: 8
  puff_slam_land: 26
  flash_time: 0.55
  ghost_time: 0.4
  wave_time: 0.8
  edge_time: 0.6
  punch_scale: 1.35
  ghost_scale: 2.4
  shield_appear: 0.45
  shield_shatter: 0.75
  shield_fade: 0.6
  shield_warning: 2
source:
  trail_points: src/player/trail.gd#POINT_COUNT
  trail_width: src/player/trail.gd#WIDTH
  trail_alpha: src/player/trail.gd#ALPHA
  puff_lane: src/player/puff_emitter.gd#PRESETS.lane_left.amount
  puff_jump: src/player/puff_emitter.gd#PRESETS.jump.amount
  puff_slam_start: src/player/puff_emitter.gd#PRESETS.slam_start.amount
  puff_slam_land: src/player/puff_emitter.gd#PRESETS.slam_land.amount
  flash_time: src/player/color_burst.gd#FLASH_TIME
  ghost_time: src/player/color_burst.gd#GHOST_TIME
  wave_time: src/player/color_burst.gd#WAVE_TIME
  edge_time: src/player/color_burst.gd#EDGE_TIME
  punch_scale: src/player/color_burst.gd#PUNCH_SCALE
  ghost_scale: src/player/color_burst.gd#GHOST_SCALE
  shield_appear: src/player/shield_bubble.gd#APPEAR_TIME
  shield_shatter: src/player/shield_bubble.gd#SHATTER_TIME
  shield_fade: src/player/shield_bubble.gd#FADE_TIME
  shield_warning: src/player/shield_bubble.gd#WARNING_TIME
code: [src/player/trail.gd, src/player/puff_emitter.gd, src/player/color_burst.gd, src/player/shield_bubble.gd]
status: prototype
updated: 2026-12-27
---

# Player Effects

All in the player's [false color](../mechanics/true-and-false-color.md), except the shield.

## Trail
A half-transparent ribbon behind the cube that narrows and fades. It moves with the ground, so a cube that stands still still looks fast. Other shapes are in the [shop](cosmetics.md#trails).

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `trail_points` | 28 | Length of the trail, in physics frames | [trail.gd](../../../src/player/trail.gd) `POINT_COUNT` |
| `trail_width` | 0.22 | Half its width at the cube (m) | [trail.gd](../../../src/player/trail.gd) `WIDTH` |
| `trail_alpha` | 0.45 | Opacity | [trail.gd](../../../src/player/trail.gd) `ALPHA` |

## Puffs
Small bursts of wind, always away from the movement: `lane_left`, `lane_right`, `jump`, `slam_start` and `slam_land`. The slam landing is the biggest.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `puff_lane` | 10 | Particles for a lane change | [puff_emitter.gd](../../../src/player/puff_emitter.gd) `PRESETS.lane_left.amount` |
| `puff_jump` | 14 | Particles for a jump | [puff_emitter.gd](../../../src/player/puff_emitter.gd) `PRESETS.jump.amount` |
| `puff_slam_start` | 8 | Particles when a slam starts | [puff_emitter.gd](../../../src/player/puff_emitter.gd) `PRESETS.slam_start.amount` |
| `puff_slam_land` | 26 | Particles when it lands | [puff_emitter.gd](../../../src/player/puff_emitter.gd) `PRESETS.slam_land.amount` |

## Color burst
Marks a [Color Change](../pickups/color-change.md): a flash with rays, a ghost of the cube blowing outward, sparks, a wave of color down the track and a glow at the screen edges. The cube itself gets a quick stretch. Over before the next obstacle arrives.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `flash_time` | 0.55 | Flash, and the cube's stretch (s) | [color_burst.gd](../../../src/player/color_burst.gd) `FLASH_TIME` |
| `ghost_time` | 0.4 | Ghost cube (s) | [color_burst.gd](../../../src/player/color_burst.gd) `GHOST_TIME` |
| `wave_time` | 0.8 | Wave down the track (s) | [color_burst.gd](../../../src/player/color_burst.gd) `WAVE_TIME` |
| `edge_time` | 0.6 | Glow at the screen edges (s) | [color_burst.gd](../../../src/player/color_burst.gd) `EDGE_TIME` |
| `punch_scale` | 1.35 | Size the cube jumps to | [color_burst.gd](../../../src/player/color_burst.gd) `PUNCH_SCALE` |
| `ghost_scale` | 2.4 | Size the ghost grows to | [color_burst.gd](../../../src/player/color_burst.gd) `GHOST_SCALE` |

It uses no lights: a light would make web builds freeze for a moment. See [warm-up](../tech/architecture.md#warm-up).

## Shield
A ball of golden six-sided panels around the player while a [Shield](../pickups/shield.md) lasts. The middle is almost clear, so the false color stays easy to see.

- **Appears:** the panels close from the front to the back.
- **About to run out:** it flickers.
- **Breaks:** the panels burst away from the hit with a flash, while the obstacle plays its [destruction effect](destruction.md).
- **Runs out:** the panels let go one by one, from the top down.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `shield_appear` | 0.45 | Closing (s) | [shield_bubble.gd](../../../src/player/shield_bubble.gd) `APPEAR_TIME` |
| `shield_shatter` | 0.75 | Breaking (s) | [shield_bubble.gd](../../../src/player/shield_bubble.gd) `SHATTER_TIME` |
| `shield_fade` | 0.6 | Fading (s) | [shield_bubble.gd](../../../src/player/shield_bubble.gd) `FADE_TIME` |
| `shield_warning` | 2 | Flickers for this long before it runs out (s) | [shield_bubble.gd](../../../src/player/shield_bubble.gd) `WARNING_TIME` |
