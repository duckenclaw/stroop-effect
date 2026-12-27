---
id: stage-1
name: Stage 1
type: stage
tags: [gdd/stage]
stage: 1
category: stage
stats:
  length: 250
source:
  length: src/world.tscn#TerrainController:stage_lengths.0
status: prototype
updated: 2026-12-27
---

# Stage 1

Learning the rules: single obstacles, ramps, one kind of moving obstacle.

- Mostly its own blocks. A hard one is rare, but possible from the start.
- Music: `bgm01`.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `length` | 250 | How long the stage lasts (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_lengths.0` |

## Stage 1 blocks

They can appear at any time; the weight decides how often. See [Difficulty](../mechanics/difficulty.md).

<!-- gdd:blocks stage1 -->

| Block | Weight | Length (m) | Obstacles | Pickup spots |
|---|---|---|---|---|
| [terrain_0](../../../src/terrain/terrains/stage1/terrain_0.tscn) | 5 | 15 | 2 × low, 1 × high | 1 × (double_jump 50% / flight 50%) |
| [terrain_1](../../../src/terrain/terrains/stage1/terrain_1.tscn) | 5 | 15 | 1 × high, 1 × low, 1 × long | 1 × (color_change 75% / color_match 8%) |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 5 | 15 | 1 × long_high, 1 × low, 1 × wide | 1 × (flight 33% / double_jump 67%); 1 × (color_change 50%) |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 5 | 15 | 1 × ultrawide, 1 × high, 1 × ramp, 1 × low | 1 × (color_change 75% / color_clear 25%); 1 × (color_change 75% / flight 15% / shield 10%) |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 5 | 15 | 1 × ultrawide | 1 × (color_change 44% / double_jump 22% / flight 22% / shield 11%); 2 × (color_change 50% / double_jump 25% / flight 25%) |
| [terrain_14](../../../src/terrain/terrains/stage1/terrain_14.tscn) | 5 | 15 | 1 × long_high, 1 × ramp | 1 × (color_change 50% / color_match 15%) |
| [terrain_15](../../../src/terrain/terrains/stage1/terrain_15.tscn) | 5 | 15 | 2 × hmoving | — |
| [terrain_18](../../../src/terrain/terrains/stage1/terrain_18.tscn) | 5 | 15 | 2 × wide | — |
| [terrain_19](../../../src/terrain/terrains/stage1/terrain_19.tscn) | 5 | 15 | 1 × long_high, 1 × ramp | 1 × (color_change 67% / flight 33%) |
| [terrain_20](../../../src/terrain/terrains/stage1/terrain_20.tscn) | 5 | 15 | 1 × long_high, 1 × ramp | 1 × (color_change 67% / flight 33%) |
| [terrain_21](../../../src/terrain/terrains/stage1/terrain_21.tscn) | 5 | 30 | 8 × wide_high, 1 × high | 3 × (flight 100%) |
| [terrain_24](../../../src/terrain/terrains/stage1/terrain_24.tscn) | 5 | 15 | 3 × long, 1 × ultrawide | 1 × (double_jump 50% / flight 50%); 3 × (color_change 33% / shield 67%) |
| [terrain_25](../../../src/terrain/terrains/stage1/terrain_25.tscn) | 5 | 15 | 2 × ramp, 2 × long, 1 × long_high, 2 × low | 2 × (color_change 75%); 1 × (color_match 25% / color_clear 75%); 1 × (color_change 100%) |

<!-- /gdd -->
