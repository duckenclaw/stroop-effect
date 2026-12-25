---
type: index
tags: [gdd/index]
category: stages
updated: 2026-12-25
---

# Stages

A run passes through four stages. Each new one widens the pool of [blocks](../mechanics/terrain-belt.md) and changes the music. The player runs through a gate to get there.

| Stage | Adds |
|---|---|
| [Stage 1](stage-1.md) | The basics |
| [Stage 2](stage-2.md) | Tighter rows, strafing gates |
| [Stage 3](stage-3.md) | Mixed moving obstacles |
| [Stage 4](stage-4.md) | Nothing new yet, no end |

Also: [Special blocks](special-blocks.md) (start, color change, gate) and [Flight blocks](flight-blocks.md).

## Shared rules
- Distances are set in `world.tscn`, which overrides the defaults in the script.
- A gate stands at the first block border at or after the stage's distance.
- Pools grow: later stages keep most of the earlier blocks.
- A block is 7 m wide with three lanes. The standard length is 15 m.

## Add a block
1. Copy a block in `src/terrain/terrains/stageN/` and place obstacles from `src/terrain/obstacles/`.
2. For pickups, add `collectible.tscn` and set its scenes, weights and `nothing_weight`.
3. Add it to the stage pools in `terrain_controller.tscn`.
4. Refresh the tables: `tools/gdd_check.gd -- --write` (see [Working on this GDD](../_meta/README.md)).

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Stages (Obsidian Bases)](../_meta/stages.base)
