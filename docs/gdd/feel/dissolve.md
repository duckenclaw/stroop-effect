---
id: dissolve
name: Dissolve
type: feel
tags: [gdd/feel]
category: visual
params:
  speed: 6.5
  end_radius: 10
  duration: 1.54
  burn_width: 0.1
  noise_strength: 0.1
  rim_color: "#3380FF"
source:
  speed: src/terrain/obstacles/obstacle.gd#DISSOLVE_SPEED
  end_radius: src/terrain/obstacles/obstacle.gd#BORDER_RADIUS
  duration: '= end_radius / speed'
  burn_width: assets/resources/materials/dissolve_material.tres#shader_parameter/burn_threshold
  noise_strength: assets/resources/materials/dissolve_material.tres#shader_parameter/noise_strength
  rim_color: assets/resources/materials/dissolve_material.tres#shader_parameter/neon_base_color
code: [src/terrain/obstacles/obstacle.gd, assets/resources/dissolve.gdshader]
status: prototype
updated: 2026-12-25
---

# Dissolve

How a smashed obstacle goes: a growing hole burns through it with a neon rim, and the inside glows.

## Rules
- The hole starts where the player hit it. With [Color Clear](../pickups/color-clear.md) it starts in the middle and moves along with the obstacle.
- The obstacle stops being solid the moment it starts.
- Many can dissolve at once, each on its own.
- The rim has the same blue glow whatever color the obstacle was.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `speed` | 6.5 | How fast the hole grows (m/s) | [obstacle.gd](../../../src/terrain/obstacles/obstacle.gd) `DISSOLVE_SPEED` |
| `end_radius` | 10 | Size at which the obstacle is removed (m) | [obstacle.gd](../../../src/terrain/obstacles/obstacle.gd) `BORDER_RADIUS` |
| `duration` | 1.54 | Longest it can last (s) | worked out: `end_radius / speed` |
| `burn_width` | 0.1 | Width of the burning rim | [dissolve_material.tres](../../../assets/resources/materials/dissolve_material.tres) `shader_parameter/burn_threshold` |
| `noise_strength` | 0.1 | How ragged the edge is | [dissolve_material.tres](../../../assets/resources/materials/dissolve_material.tres) `shader_parameter/noise_strength` |
| `rim_color` | #3380FF | Color of the glow | [dissolve_material.tres](../../../assets/resources/materials/dissolve_material.tres) `shader_parameter/neon_base_color` |
