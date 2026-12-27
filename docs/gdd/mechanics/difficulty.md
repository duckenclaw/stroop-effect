---
id: difficulty
name: Difficulty
type: mechanic
tags: [gdd/mechanic]
aliases: [Terrain weights, Block weights]
category: progression
params:
  per_stage: 0.5
  per_point: 0.001
  max_difficulty: 3
source:
  per_stage: src/world.tscn#TerrainController:difficulty_per_stage
  per_point: src/world.tscn#TerrainController:difficulty_per_point
  max_difficulty: src/world.tscn#TerrainController:max_difficulty
code: [src/terrain/terrain_pool.gd, src/controllers/terrain_controller.gd]
status: prototype
updated: 2026-12-27
---

# Difficulty

Decides which [blocks](terrain-belt.md) come up. Easy ones are common at first and hard ones take over, without an end to the [stages](../stages/README.md).

## Weights
Each block has a weight in `src/terrain/terrain_pool.tres`: 5 for stage 1 blocks, 3 for stage 2, 1 for stage 3. The higher, the easier and the more common at the start. Each block can have its own.

```
difficulty = stages passed × per_stage + score × per_point, up to max_difficulty
chance     = weight ^ (1 - difficulty), compared with all other blocks
```

| Difficulty | What happens |
|---|---|
| 0 | The weights count as they are: weight 5 comes up five times as often as weight 1 |
| 1 | All blocks are equally likely |
| 2 | Turned around: weight 1 comes up five times as often as weight 5 |

- "Stages passed" includes the part of the current stage, so the mix changes bit by bit and not at the gate.
- It looks at where the block will stand, not at where the player is.
- With `per_point` at 0 only the distance counts.

## The mix by stage
How many of the random blocks have each weight when a stage begins, for a player with no points. After the last row it stays the same.

<!-- gdd:mix pool -->

| Stage | Starts at (m) | Difficulty | Weight 5 | Weight 3 | Weight 1 |
|---|---|---|---|---|---|
| 1 | 0 | 0 | 65% | 29% | 6% |
| 2 | 250 | 0.5 | 57% | 32% | 12% |
| 3 | 500 | 1 | 46% | 33% | 21% |
| 4 | 1000 | 1.5 | 34% | 32% | 34% |
| 5 | 1500 | 2 | 22% | 27% | 51% |
| 6 | 2000 | 2.5 | 13% | 20% | 66% |
| 7 | 2500 | 3 | 7% | 14% | 79% |

<!-- /gdd -->

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `per_stage` | 0.5 | Difficulty gained over one stage | [world.tscn](../../../src/world.tscn) `TerrainController:difficulty_per_stage` |
| `per_point` | 0.001 | Difficulty gained per point of score | [world.tscn](../../../src/world.tscn) `TerrainController:difficulty_per_point` |
| `max_difficulty` | 3 | Where it stops, so easy blocks never disappear | [world.tscn](../../../src/world.tscn) `TerrainController:max_difficulty` |
