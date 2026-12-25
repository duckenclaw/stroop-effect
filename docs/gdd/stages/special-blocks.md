---
id: special-blocks
name: Special Blocks
type: stage
tags: [gdd/stage]
category: special
stats:
  color_change_frequency: 7
source:
  color_change_frequency: src/world.tscn#TerrainController:color_change_frequency
status: prototype
updated: 2026-12-25
---

# Special Blocks

Three blocks the [belt](../mechanics/terrain-belt.md) places by rule instead of by chance.

| Block | When | What's on it |
|---|---|---|
| **Free** (`terrain_free`) | The first two of a run | Nothing: room to start |
| **Color change** (`terrain_color_change`) | Every `color_change_frequency` blocks | A [Color Change](../pickups/color-change.md) in every lane and nothing else |
| **Stage gate** (`terrain_stage_change`) | When a stage begins | An arch with a crackling electric field. No obstacles; running through it does no harm. |

The gate sits at the near end of its block. The HUD's stage and the [music](../feel/audio.md) change when the player runs through it, not when it appears.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `color_change_frequency` | 7 | Every how many blocks a color change block appears | [world.tscn](../../../src/world.tscn) `TerrainController:color_change_frequency` |

## Contents

<!-- gdd:blocks special -->

| Block | Length (m) | Obstacles | Pickup spots | In stage pools |
|---|---|---|---|---|
| [terrain_color_change](../../../src/terrain/terrains/special/terrain_color_change.tscn) | 15 | 3 × color_change | — | — |
| [terrain_free](../../../src/terrain/terrains/special/terrain_free.tscn) | 20 | — | — | — |
| [terrain_stage_change](../../../src/terrain/terrains/special/terrain_stage_change.tscn) | 20 | — | — | — |

<!-- /gdd -->
