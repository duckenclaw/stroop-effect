---
id: stage-3
name: Stage 3
type: stage
tags: [gdd/stage]
stage: 3
category: stage
stats:
  starts_at: 500
  ends_at: 1000
  pool_size: 21
source:
  starts_at: src/world.tscn#TerrainController:stage_3_distance
  ends_at: src/world.tscn#TerrainController:stage_4_distance
  pool_size: src/world.tscn#TerrainController:stage_3_blocks.size
status: prototype
updated: 2026-12-25
---

# Stage 3

Everything at once: strafing and pounding obstacles together, long mixed sequences.

- Adds the blocks below to stage 2's pool.
- Music: `bgm03`.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `starts_at` | 500 | Distance where it begins (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_3_distance` |
| `ends_at` | 1000 | Distance where stage 4 begins (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_4_distance` |
| `pool_size` | 21 | Blocks in the pool | [world.tscn](../../../src/world.tscn) `TerrainController:stage_3_blocks.size` |

## Blocks introduced here

<!-- gdd:blocks stage3 -->

| Block | Length (m) | Obstacles | Pickup spots | In stage pools |
|---|---|---|---|---|
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 15 | 1 × long_high, 3 × wide, 1 × ramp, 1 × high | 1 × (double_jump 29% / shield 12%); 1 × (double_jump 33%); 1 × (color_change 75%); 1 × (color_match 8%) | 3 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 15 | 2 × long_high, 2 × color_change, 1 × ultrawide, 1 × long | 2 × (color_change 67%); 1 × (double_jump 59% / shield 12%) | 3 |
| [terrain_10](../../../src/terrain/terrains/stage3/terrain_10.tscn) | 15 | 1 × low, 1 × long, 4 × vmoving | 2 × (color_change 67%) | 3 |
| [terrain_17](../../../src/terrain/terrains/stage3/terrain_17.tscn) | 15 | 4 × hmoving, 3 × vmoving | 1 × (flight 60% / color_match 6%) | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 50 | 9 × wide, 2 × low, 1 × ultrawide, 4 × high, 1 × hmoving | 3 × (flight 100%); 1 × (color_change 50%) | 3 |

<!-- /gdd -->
