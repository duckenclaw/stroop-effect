---
id: stage-2
name: Stage 2
type: stage
tags: [gdd/stage]
stage: 2
category: stage
stats:
  starts_at: 250
  ends_at: 500
  pool_size: 16
source:
  starts_at: src/world.tscn#TerrainController:stage_2_distance
  ends_at: src/world.tscn#TerrainController:stage_3_distance
  pool_size: src/world.tscn#TerrainController:stage_2_blocks.size
status: prototype
updated: 2026-12-25
---

# Stage 2

Less room: rows of obstacles, strafing gates, the first pounding obstacles.

- Adds the blocks below to most of stage 1's.
- Music: `bgm02`.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `starts_at` | 250 | Distance where it begins (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_2_distance` |
| `ends_at` | 500 | Distance where stage 3 begins (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_3_distance` |
| `pool_size` | 16 | Blocks in the pool | [world.tscn](../../../src/world.tscn) `TerrainController:stage_2_blocks.size` |

## Blocks introduced here

<!-- gdd:blocks stage2 -->

| Block | Length (m) | Obstacles | Pickup spots | In stage pools |
|---|---|---|---|---|
| [terrain_2](../../../src/terrain/terrains/stage2/terrain_2.tscn) | 15 | 4 × low | 5 × (color_change 25%) | 2, 3 |
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 15 | 3 × wide, 1 × high, 1 × ramp, 1 × low | 1 × (color_change 67% / flight 22% / shield 11%) | 2, 3 |
| [terrain_6](../../../src/terrain/terrains/stage2/terrain_6.tscn) | 15 | 2 × long_high, 1 × ramp, 2 × long | 3 × (color_change 25% / color_match 8%) | 2, 3 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 15 | 1 × long, 1 × low, 2 × wide | 2 × (color_change 75%); 1 × (color_change 13% / double_jump 38% / shield 10%) | 2, 3 |
| [terrain_11](../../../src/terrain/terrains/stage2/terrain_11.tscn) | 15 | 3 × hmoving | 1 × (flight 33%) | 2, 3 |
| [terrain_13](../../../src/terrain/terrains/stage2/terrain_13.tscn) | 15 | 3 × vmoving, 1 × ultrawide | 3 × (color_change 50% / color_match 8%) | 2, 3 |
| [terrain_16](../../../src/terrain/terrains/stage2/terrain_16.tscn) | 15 | 4 × hmoving | 1 × (flight 67%) | 2, 3 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 40 | 10 × wide, 3 × low, 2 × ultrawide, 1 × high | 3 × (flight 100%); 1 × (color_change 50%) | 2, 3 |

<!-- /gdd -->
