---
id: color-clear
name: Color Clear
type: pickup
tags: [gdd/pickup]
category: color
group: color-clear
scene: src/terrain/collectible/color_clear.tscn
stats:
  range: 60
  loop: 1.8
source:
  range: src/world.tscn#TerrainController:color_clear_range
  loop: src/terrain/collectible/color_clear.tscn#anim:burst
code: [src/player/player.gd]
status: prototype
updated: 2026-12-25
---

# Color Clear

Wipes the player's color off the track ahead.

## Effect
- Breaks every obstacle of the player's *true* color up to `range` ahead, from the inside out, with the player's [destruction effect](../feel/destruction.md).
- Each one scores a point times the [multiplier](../mechanics/scoring-and-streak.md).
- Obstacles of other colors stay. It gives points, not safety.

It can appear in only one block, so few players will ever see it ([Q2](../decisions.md)).

## Look
A ball in the player's false color inside a white ring. It bursts into droplets, the ring grows, and it forms again.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `range` | 60 | How far ahead it reaches (m) | [world.tscn](../../../src/world.tscn) `TerrainController:color_clear_range` |
| `loop` | 1.8 | One round of its animation (s) | [color_clear.tscn](../../../src/terrain/collectible/color_clear.tscn) `anim:burst` |

## Where it appears

<!-- gdd:spawns color_clear -->

| Block | Spots | Chance per spot | In stage pools |
|---|---|---|---|
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 25% | 1, 2, 3 |

<!-- /gdd -->

Picking it up scores one point; see [shared rules](README.md#shared-rules).
