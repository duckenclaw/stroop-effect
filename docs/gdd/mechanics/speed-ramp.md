---
id: speed-ramp
name: Speed Ramp
type: mechanic
tags: [gdd/mechanic]
aliases: [Difficulty, Scroll speed]
category: progression
params:
  terrain_velocity: 5.5
  velocity_increase: 0.002
  block_divisor: 100
  starting_blocks: 10
  starting_speed: 5.6
source:
  terrain_velocity: src/world.tscn#TerrainController:terrain_velocity
  velocity_increase: src/world.tscn#TerrainController:terrain_velocity_increase
  block_divisor: 'src/controllers/terrain_controller.gd#/terrains_count\/([\d.]+)/'
  starting_blocks: src/world.tscn#TerrainController:num_terrain_blocks
  starting_speed: '= terrain_velocity + starting_blocks / block_divisor'
code: [src/controllers/terrain_controller.gd]
status: prototype
updated: 2026-12-25
---

# Speed Ramp

The track never slows down. It speeds up with distance for everyone, and with score for good players.

```
speed = terrain_velocity + blocks_spawned / block_divisor
```

- Each time a new [block](terrain-belt.md) is added, `terrain_velocity` grows by `score × velocity_increase`.
- Because the [multiplier](scoring-and-streak.md) feeds the score, a strong run speeds up faster and faster.
- The second part grows slowly no matter how the player does.
- There is no top speed ([Q3](../decisions.md)).

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `terrain_velocity` | 5.5 | Base speed at the start (m/s) | [world.tscn](../../../src/world.tscn) `TerrainController:terrain_velocity` |
| `velocity_increase` | 0.002 | Speed gained per point of score, at every new block (m/s) | [world.tscn](../../../src/world.tscn) `TerrainController:terrain_velocity_increase` |
| `block_divisor` | 100 | Blocks needed for 1 m/s of extra speed | [terrain_controller.gd](../../../src/controllers/terrain_controller.gd) literal in the code |
| `starting_blocks` | 10 | Blocks already counted when a run starts | [world.tscn](../../../src/world.tscn) `TerrainController:num_terrain_blocks` |
| `starting_speed` | 5.6 | Speed in the first moments (m/s) | worked out: `terrain_velocity + starting_blocks / block_divisor` |

`velocity_increase` is set in `world.tscn` and overrides the default in the script.
