---
id: stage-3
name: Stage 3
type: stage
tags: [gdd/stage]
stage: 3
category: stage
stats:
  length: 500
source:
  length: src/world.tscn#TerrainController:stage_lengths.2
status: prototype
updated: 2026-12-27
---

# Stage 3

Everything at once: strafing and pounding obstacles together, long mixed sequences.

- Every later stage is as long as this one.
- Music: `bgm03`, which stays for all later stages.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `length` | 500 | How long the stage lasts (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_lengths.2` |

## Stage 3 blocks

They can appear at any time; the weight decides how often. See [Difficulty](../mechanics/difficulty.md).

<!-- gdd:blocks stage3 -->

| Block | Weight | Length (m) | Obstacles | Pickup spots |
|---|---|---|---|---|
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 15 | 1 × long_high, 3 × wide, 1 × ramp, 1 × high | 1 × (double_jump 29% / shield 12%); 1 × (double_jump 33%); 1 × (color_change 75%); 1 × (color_match 8%) |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 1 | 15 | 2 × long_high, 2 × color_change, 1 × ultrawide, 1 × long | 2 × (color_change 67%); 1 × (double_jump 59% / shield 12%) |
| [terrain_10](../../../src/terrain/terrains/stage3/terrain_10.tscn) | 1 | 15 | 1 × low, 1 × long, 4 × vmoving | 2 × (color_change 67%) |
| [terrain_17](../../../src/terrain/terrains/stage3/terrain_17.tscn) | 1 | 15 | 4 × hmoving, 3 × vmoving | 1 × (flight 60% / color_match 6%) |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 1 | 50 | 4 × wide_high, 2 × low, 1 × ultrawide, 4 × high, 1 × hmoving, 1 × wide | 3 × (flight 100%); 1 × (color_change 50%) |

<!-- /gdd -->
