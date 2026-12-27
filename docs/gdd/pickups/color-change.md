---
id: color-change
name: Color Change
type: pickup
tags: [gdd/pickup]
category: color
group: color-change
scene: src/terrain/collectible/color_change.tscn
stats:
  modifier_step: 1
  loop: 3
  cycle_time: 2
source:
  modifier_step: src/player/player.tscn#Score:modifier_step
  loop: src/terrain/collectible/color_change.tscn#anim:rotate
  cycle_time: src/terrain/collectible/color_change.gd#CYCLE_TIME
code: [src/player/player.gd, src/terrain/collectible/color_change.gd]
status: prototype
updated: 2026-12-25
---

# Color Change

The pickup the whole run turns on. It is the only way to change color and the only way to raise the multiplier.

## Effect
- Gives a new [true color](../mechanics/true-and-false-color.md), never the current one, and a new false color.
- Raises the [multiplier](../mechanics/scoring-and-streak.md) by one step, before its own point is counted.
- Sets off the [color burst](../feel/player-effects.md#color-burst), and [the world](../feel/world-look.md) fades to the new false color.
- With [easier colors](../mechanics/true-and-false-color.md#easier-colors) it gives the color it shows, so the player can choose.

## The choice
It makes the obstacles ahead safe or deadly at random. Skipping it lets the multiplier run out.

## Look
A small tumbling cube, like the player, that runs through the rainbow because the new color is a surprise. A white ring wobbles around it. With easier colors it has the color of an obstacle instead.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `modifier_step` | 1 | Added to the multiplier | [player.tscn](../../../src/player/player.tscn) `Score:modifier_step` |
| `loop` | 3 | One round of its animation (s) | [color_change.tscn](../../../src/terrain/collectible/color_change.tscn) `anim:rotate` |
| `cycle_time` | 2 | One trip through the rainbow (s) | [color_change.gd](../../../src/terrain/collectible/color_change.gd) `CYCLE_TIME` |

## Where it appears

<!-- gdd:spawns color_change -->

| Block | Spots | Chance per spot | Weight |
|---|---|---|---|
| [terrain_1](../../../src/terrain/terrains/stage1/terrain_1.tscn) | 1 | 75% | 5 |
| [terrain_2](../../../src/terrain/terrains/stage2/terrain_2.tscn) | 5 | 25% | 3 |
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 1 | 67% | 3 |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 1 | 50% | 5 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 2 | 75% | 5 |
| [terrain_6](../../../src/terrain/terrains/stage2/terrain_6.tscn) | 3 | 25% | 3 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 75% | 1 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 2 | 75% | 3 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 1 | 13% | 3 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 2 | 67% | 1 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 2 | 100% | 1 |
| [terrain_10](../../../src/terrain/terrains/stage3/terrain_10.tscn) | 2 | 67% | 1 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 1 | 44% | 5 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 2 | 50% | 5 |
| [terrain_13](../../../src/terrain/terrains/stage2/terrain_13.tscn) | 3 | 50% | 3 |
| [terrain_14](../../../src/terrain/terrains/stage1/terrain_14.tscn) | 1 | 50% | 5 |
| [terrain_19](../../../src/terrain/terrains/stage1/terrain_19.tscn) | 1 | 67% | 5 |
| [terrain_20](../../../src/terrain/terrains/stage1/terrain_20.tscn) | 1 | 67% | 5 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 1 | 50% | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 1 | 50% | 1 |
| [terrain_24](../../../src/terrain/terrains/stage1/terrain_24.tscn) | 3 | 33% | 5 |
| [terrain_25](../../../src/terrain/terrains/stage1/terrain_25.tscn) | 2 | 75% | 5 |
| [terrain_25](../../../src/terrain/terrains/stage1/terrain_25.tscn) | 1 | 100% | 5 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 5 | 100% | 3 |
| [terrain_color_change](../../../src/terrain/terrains/special/terrain_color_change.tscn) | 3 | 100% | — |

<!-- /gdd -->

Picking it up scores one point; see [shared rules](README.md#shared-rules).
