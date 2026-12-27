---
id: terrain-belt
name: Terrain Belt
type: mechanic
tags: [gdd/mechanic]
aliases: [Track, Blocks]
category: world
params:
  blocks_on_belt: 10
  deletion_offset: 10
  color_change_frequency: 7
source:
  blocks_on_belt: src/world.tscn#TerrainController:num_terrain_blocks
  deletion_offset: src/world.tscn#TerrainController:deletion_offset
  color_change_frequency: src/world.tscn#TerrainController:color_change_frequency
code: [src/controllers/terrain_controller.gd]
status: prototype
updated: 2026-12-27
---

# Terrain Belt

The endless track: a belt of blocks that slides toward the player, who stays at z = 0.

## Rules
- The belt always holds `blocks_on_belt` blocks. Once a block is `deletion_offset` behind the player it is removed and a new one is added at the far end.
- A run starts with one empty block ahead of the player, then random ones.
- Every obstacle gets a random color when its block is added.

## Choosing the next block
First match wins:

1. **[Stage gate](../stages/special-blocks.md)**, if the player will have reached the next stage by the time they get there.
2. **[Color change block](../stages/special-blocks.md)**, every `color_change_frequency` blocks.
3. **A random block** from the pool. Its weight and the [difficulty](difficulty.md) decide how likely each one is.

A gate can take the place of a color change block; that one is then skipped. Blocks can repeat, and nothing checks that a random mix of colors is fair ([Q6](../decisions.md)).

## Distance
Real meters of track that have passed the player. Stages and the HUD use the same number.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `blocks_on_belt` | 10 | Blocks alive at once | [world.tscn](../../../src/world.tscn) `TerrainController:num_terrain_blocks` |
| `deletion_offset` | 10 | How far behind the player a block is removed (m) | [world.tscn](../../../src/world.tscn) `TerrainController:deletion_offset` |
| `color_change_frequency` | 7 | Every how many blocks a color change block appears | [world.tscn](../../../src/world.tscn) `TerrainController:color_change_frequency` |
