---
id: color-match
name: Color Match
type: pickup
tags: [gdd/pickup]
category: color
group: color-match
scene: src/terrain/collectible/color_match.tscn
stats:
  range: 30
  loop: 2.4
source:
  range: src/world.tscn#TerrainController:color_match_range
  loop: src/terrain/collectible/color_match.tscn#anim:match
code: [src/player/player.gd]
status: prototype
updated: 2026-12-25
---

# Color Match

Paints the way ahead in the player's color.

## Effect
- Every obstacle up to `range` ahead takes the player's true color. All of them can be smashed.
- Obstacles further away keep their color.

Strong, so it is rare.

## Look
Blue, green and red balls in a triangle. One by one they turn into the player's false color.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `range` | 30 | How far ahead it reaches (m) | [world.tscn](../../../src/world.tscn) `TerrainController:color_match_range` |
| `loop` | 2.4 | One round of its animation (s) | [color_match.tscn](../../../src/terrain/collectible/color_match.tscn) `anim:match` |

## Where it appears

<!-- gdd:spawns color_match -->

| Block | Spots | Chance per spot | In stage pools |
|---|---|---|---|
| [terrain_1](../../../src/terrain/terrains/stage1/terrain_1.tscn) | 1 | 8% | 1, 2, 3 |
| [terrain_6](../../../src/terrain/terrains/stage2/terrain_6.tscn) | 3 | 8% | 2, 3 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 8% | 3 |
| [terrain_13](../../../src/terrain/terrains/stage2/terrain_13.tscn) | 3 | 8% | 2, 3 |
| [terrain_14](../../../src/terrain/terrains/stage1/terrain_14.tscn) | 1 | 15% | 1, 2, 3 |
| [terrain_17](../../../src/terrain/terrains/stage3/terrain_17.tscn) | 1 | 6% | 3 |

<!-- /gdd -->

Picking it up scores one point; see [shared rules](README.md#shared-rules).
