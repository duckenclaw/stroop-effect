---
id: stage-1
name: Stage 1
type: stage
tags: [gdd/stage]
stage: 1
category: stage
stats:
  ends_at: 250
  pool_size: 11
source:
  ends_at: src/world.tscn#TerrainController:stage_2_distance
  pool_size: src/world.tscn#TerrainController:stage_1_blocks.size
status: prototype
updated: 2026-12-25
---

# Stage 1

Learning the rules: single obstacles, ramps, one kind of moving obstacle.

- The pool has everything below, and nothing else.
- `terrain_18`, `terrain_19` and `terrain_20` only appear here. They leave the pool for good at stage 2.
- Music: `bgm01`.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `ends_at` | 250 | Distance where stage 2 begins (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_2_distance` |
| `pool_size` | 11 | Blocks in the pool | [world.tscn](../../../src/world.tscn) `TerrainController:stage_1_blocks.size` |

## Blocks introduced here

<!-- gdd:blocks stage1 -->

| Block | Length (m) | Obstacles | Pickup spots | In stage pools |
|---|---|---|---|---|
| [terrain_0](../../../src/terrain/terrains/stage1/terrain_0.tscn) | 15 | 2 × low, 1 × high | 1 × (double_jump 50% / flight 50%) | 1, 2, 3 |
| [terrain_1](../../../src/terrain/terrains/stage1/terrain_1.tscn) | 15 | 1 × high, 1 × low, 1 × long | 1 × (color_change 75% / color_match 8%) | 1, 2, 3 |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 15 | 1 × long_high, 1 × low, 1 × wide | 1 × (flight 33% / double_jump 67%); 1 × (color_change 50%) | 1, 2, 3 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 15 | 1 × ultrawide, 1 × high, 1 × ramp, 1 × low | 1 × (color_change 75% / color_clear 25%); 1 × (color_change 75% / flight 15% / shield 10%) | 1, 2, 3 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 15 | 1 × ultrawide | 1 × (color_change 44% / double_jump 22% / flight 22% / shield 11%); 2 × (color_change 50% / double_jump 25% / flight 25%) | 1, 2, 3 |
| [terrain_14](../../../src/terrain/terrains/stage1/terrain_14.tscn) | 15 | 1 × long_high, 1 × ramp | 1 × (color_change 50% / color_match 15%) | 1, 2, 3 |
| [terrain_15](../../../src/terrain/terrains/stage1/terrain_15.tscn) | 15 | 2 × hmoving | — | 1, 2, 3 |
| [terrain_18](../../../src/terrain/terrains/stage1/terrain_18.tscn) | 15 | 2 × wide | — | 1 |
| [terrain_19](../../../src/terrain/terrains/stage1/terrain_19.tscn) | 15 | 1 × long_high, 1 × ramp | 1 × (color_change 67% / flight 33%) | 1 |
| [terrain_20](../../../src/terrain/terrains/stage1/terrain_20.tscn) | 15 | 1 × long_high, 1 × ramp | 1 × (color_change 67% / flight 33%) | 1 |
| [terrain_21](../../../src/terrain/terrains/stage1/terrain_21.tscn) | 30 | 16 × wide, 1 × high | 3 × (flight 100%) | 1, 2, 3 |

<!-- /gdd -->
