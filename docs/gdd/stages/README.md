---
type: index
tags: [gdd/index]
category: stages
updated: 2026-12-27
---

# Stages

A run passes through stage after stage, without a last one. The player runs through a gate to get to the next. All stages share one pool of [blocks](../mechanics/terrain-belt.md); the further the run, the more hard ones appear. See [Difficulty](../mechanics/difficulty.md).

| Stage | Its blocks |
|---|---|
| [Stage 1](stage-1.md) | The basics |
| [Stage 2](stage-2.md) | Tighter rows, strafing gates |
| [Stage 3](stage-3.md) | Mixed moving obstacles |
| 4 and on | None of their own: a harder mix of the same blocks |

Also: [Special blocks](special-blocks.md) (start, color change, gate) and [Flight blocks](flight-blocks.md).

## Shared rules
- `stage_lengths` on `TerrainController` lists how long each stage is. Stages past the end of the list are as long as the last one.
- A gate stands at the first block border at or after the stage's start.
- The folders `stage1` to `stage3` only sort the blocks from easy to hard. What counts in a run is the weight.
- A block is 7 m wide with three lanes. The standard length is 15 m.

## Add a block
1. Copy a block in `src/terrain/terrains/stageN/` and place obstacles from `src/terrain/obstacles/`.
2. For pickups, add `collectible.tscn` and set its scenes, weights and `nothing_weight`.
3. Add it to `src/terrain/terrain_pool.tres` with a weight: 5 for an easy block, 3 for a medium one, 1 for a hard one, or anything between. 0 keeps it out of runs.
4. Refresh the tables: `tools/gdd_check.gd -- --write` (see [Working on this GDD](../_meta/README.md)).

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Stages (Obsidian Bases)](../_meta/stages.base)
