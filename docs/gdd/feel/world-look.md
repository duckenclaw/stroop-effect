---
id: world-look
name: World Look
type: feel
tags: [gdd/feel]
aliases: [Background, Sky, World tint]
category: visual
params:
  fog_begin: 45
  fog_end: 130
  fade_time: 1.2
  tint_strength: 0.85
  min_saturation: 0.3
  max_saturation: 0.6
  band_strength: 0.8
  band_drift: 0.05
  stripe_spacing: 2.5
  half_width: 3.5
  scenery_count: 30
  scenery_clearance: 8
source:
  fog_begin: assets/resources/environment.tres#fog_depth_begin
  fog_end: assets/resources/environment.tres#fog_depth_end
  fade_time: src/controllers/world_tint.gd#FADE_TIME
  tint_strength: src/controllers/world_tint.gd#STRENGTH
  min_saturation: src/controllers/world_tint.gd#MIN_SATURATION
  max_saturation: src/controllers/world_tint.gd#MAX_SATURATION
  band_strength: assets/resources/world.gdshader#band_strength
  band_drift: assets/resources/world.gdshader#drift_speed
  stripe_spacing: assets/resources/shaders/track.gdshader#stripe_spacing
  half_width: assets/resources/shaders/track.gdshader#half_width
  scenery_count: src/world.tscn#Scenery:count
  scenery_clearance: src/terrain/scenery/scenery.gd#CLEARANCE
code: [src/controllers/world_tint.gd, src/terrain/scenery/scenery.gd]
status: prototype
updated: 2026-12-25
---

# World Look

A dusky dreamscape that stays darker and duller than anything the player has to react to. Bright blue, green and red belong to gameplay.

| Part | Look |
|---|---|
| **Sky** | Indigo to plum to a dusty-rose horizon, dark teal below, with slow ink-like bands that fade near the horizon |
| **Haze** | Fog in the horizon color hides the far end of the track, where blocks appear |
| **Track** | Dark and matte, with lane lines, glowing edges and cross-stripes that make speed readable |
| **Scenery** | Stacked stones, pebble trails and rings floating beside the track. Large, dull and never close. The further away, the slower they pass. |
| **Light** | A fixed ambient color, so obstacle colors never shift |

## World tint
When the [false color](../mechanics/true-and-false-color.md) changes, the sky, haze, track and scenery fade to its hue. Lightness stays, and the colors stay muted, so obstacles still stand out. The whole world joins in the lie.

With [easier colors](../mechanics/true-and-false-color.md#easier-colors) there is no lie, and the world keeps its dusk colors.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `fog_begin` | 45 | Haze starts (m) | [environment.tres](../../../assets/resources/environment.tres) `fog_depth_begin` |
| `fog_end` | 130 | Haze is complete (m) | [environment.tres](../../../assets/resources/environment.tres) `fog_depth_end` |
| `fade_time` | 1.2 | World tint fade (s) | [world_tint.gd](../../../src/controllers/world_tint.gd) `FADE_TIME` |
| `tint_strength` | 0.85 | How much of the false color is mixed in | [world_tint.gd](../../../src/controllers/world_tint.gd) `STRENGTH` |
| `min_saturation` | 0.3 | Least saturated the world gets | [world_tint.gd](../../../src/controllers/world_tint.gd) `MIN_SATURATION` |
| `max_saturation` | 0.6 | Most saturated the world gets | [world_tint.gd](../../../src/controllers/world_tint.gd) `MAX_SATURATION` |
| `band_strength` | 0.8 | Strength of the sky bands | [world.gdshader](../../../assets/resources/world.gdshader) `band_strength` |
| `band_drift` | 0.05 | Speed of the sky bands | [world.gdshader](../../../assets/resources/world.gdshader) `drift_speed` |
| `stripe_spacing` | 2.5 | Distance between cross-stripes (m) | [track.gdshader](../../../assets/resources/shaders/track.gdshader) `stripe_spacing` |
| `half_width` | 3.5 | Center of the track to its edge (m) | [track.gdshader](../../../assets/resources/shaders/track.gdshader) `half_width` |
| `scenery_count` | 30 | Floating shapes | [world.tscn](../../../src/world.tscn) `Scenery:count` |
| `scenery_clearance` | 8 | Closest a shape comes to the center of the track (m) | [scenery.gd](../../../src/terrain/scenery/scenery.gd) `CLEARANCE` |

A new color in these materials has to be set in the material file and listed in `world_tint.gd`, or it won't be tinted.
