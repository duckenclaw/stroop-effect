---
id: stage-2
name: Stage 2
type: stage
tags: [gdd/stage]
stage: 2
category: stage
stats:
  length: 250
source:
  length: src/world.tscn#TerrainController:stage_lengths.1
status: prototype
updated: 2026-12-27
---

# Stage 2

Less room: rows of obstacles, strafing gates, the first pounding obstacles.

- Music: `bgm02`.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `length` | 250 | How long the stage lasts (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_lengths.1` |

## Stage 2 blocks

They can appear at any time; the weight decides how often. See [Difficulty](../mechanics/difficulty.md).

<!-- gdd:blocks stage2 -->

| Block | Weight | Length (m) | Obstacles | Pickup spots |
|---|---|---|---|---|
| [terrain_2](../../../src/terrain/terrains/stage2/terrain_2.tscn) | 3 | 15 | 4 × low | 5 × (color_change 25%) |
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 3 | 15 | 3 × wide, 1 × high, 1 × ramp, 1 × low | 1 × (color_change 67% / flight 22% / shield 11%) |
| [terrain_6](../../../src/terrain/terrains/stage2/terrain_6.tscn) | 3 | 15 | 2 × long_high, 1 × ramp, 2 × long | 3 × (color_change 25% / color_match 8%) |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 3 | 15 | 1 × long, 1 × low, 2 × wide | 2 × (color_change 75%); 1 × (color_change 13% / double_jump 38% / shield 10%) |
| [terrain_11](../../../src/terrain/terrains/stage2/terrain_11.tscn) | 3 | 15 | 3 × hmoving | 1 × (flight 33%) |
| [terrain_13](../../../src/terrain/terrains/stage2/terrain_13.tscn) | 3 | 15 | 3 × vmoving, 1 × ultrawide | 3 × (color_change 50% / color_match 8%) |
| [terrain_16](../../../src/terrain/terrains/stage2/terrain_16.tscn) | 3 | 15 | 4 × hmoving | 1 × (flight 67%) |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 3 | 40 | 5 × wide_high, 3 × low, 2 × ultrawide, 1 × high | 3 × (flight 100%); 1 × (color_change 50%) |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 3 | 15 | 1 × ramp, 1 × long, 1 × high, 2 × low, 1 × ultrawide | 5 × (color_change 100%); 1 × (color_match 33% / color_clear 67%); 1 × (flight 71% / double_jump 29%) |

<!-- /gdd -->
