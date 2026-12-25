---
id: stage-4
name: Stage 4
type: stage
tags: [gdd/stage]
stage: 4
category: stage
stats:
  starts_at: 1000
source:
  starts_at: src/world.tscn#TerrainController:stage_4_distance
status: prototype
updated: 2026-12-25
---

# Stage 4

The endless end. It has a gate and a number in the HUD, but no content of its own yet ([Q1](../decisions.md)).

- Uses [stage 3's](stage-3.md) blocks and music.
- No more gates after this one. The stage bar in the HUD stays full.
- Only the [speed](../mechanics/speed-ramp.md) keeps growing.

## Numbers

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `starts_at` | 1000 | Distance where it begins (m) | [world.tscn](../../../src/world.tscn) `TerrainController:stage_4_distance` |
