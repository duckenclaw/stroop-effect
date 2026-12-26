---
id: cosmetics
name: Skins & Trails
type: feel
tags: [gdd/feel]
aliases: [Skins, Cosmetics, Custom trails]
category: visual
params:
  hologram_price: 250
  magma_price: 600
  twin_price: 150
  pixels_price: 400
  scan_lines: 11
  sweep_time: 2.2
  plate_count: 2.6
  crust: 0.5
  pulse_time: 1.6
  twin_gap: 0.32
  twin_width: 0.12
  pixel_size: 0.2
  pixel_spacing: 3
source:
  hologram_price: src/cosmetics/cosmetics.gd#ITEMS.hologram.price
  magma_price: src/cosmetics/cosmetics.gd#ITEMS.magma.price
  twin_price: src/cosmetics/cosmetics.gd#ITEMS.twin.price
  pixels_price: src/cosmetics/cosmetics.gd#ITEMS.pixels.price
  scan_lines: assets/resources/shaders/skin_hologram.gdshader#line_count
  sweep_time: assets/resources/shaders/skin_hologram.gdshader#sweep_time
  plate_count: assets/resources/shaders/skin_magma.gdshader#plate_count
  crust: assets/resources/shaders/skin_magma.gdshader#crust_brightness
  pulse_time: assets/resources/shaders/skin_magma.gdshader#pulse_time
  twin_gap: src/player/trail.gd#TWIN_GAP
  twin_width: src/player/trail.gd#TWIN_WIDTH
  pixel_size: src/player/trail.gd#PIXEL_SIZE
  pixel_spacing: src/player/trail.gd#PIXEL_SPACING
code: [src/cosmetics/cosmetics.gd, src/player/trail.gd, src/player/player_skin.gd]
status: prototype
updated: 2026-12-26
---

# Skins & Trails

Looks for the cube, bought with [points](../mechanics/profiles-and-points.md). They change nothing about how the game plays.

> **The rule:** a cosmetic changes pattern, finish or shape, **never the hue**. The cube and its trail must show the [false color](../mechanics/true-and-false-color.md), or a skin would switch off the Stroop trick.

## Skins

| Skin | Look | Price |
|---|---|---|
| Plain | The comic shading every block has | Free |
| Hologram | Scan lines drifting up, a bright sweep and a glowing edge | 250 |
| Magma | Dark plates with light glowing through moving cracks | 600 |

Every skin keeps the black outline. Pickups that show the player's color stay plain.

## Trails

| Trail | Look | Price |
|---|---|---|
| Streak | One [ribbon](player-effects.md#trail) that narrows and fades | Free |
| Twin | Two thin ribbons, like wheel tracks | 150 |
| Pixels | Scattered squares that shrink in steps | 400 |

All trails are as long and as see-through as each other.

## Shop
Opened from the menu. The panel takes half the screen and the camera flies to the [shop view](camera.md), behind and beside the cube, so its trail is in view too.

- Pointing at an item, or moving to it with the keyboard or a gamepad, tries it on, trail included. Leaving the shop takes off what isn't owned.
- Buying takes two presses: the first asks "Buy it?" or shows how many points are missing. A bought item is put on at once.
- Pressing an owned item puts it on. The worn skin and trail are yellow.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `hologram_price` | 250 | Points | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.hologram.price` |
| `magma_price` | 600 | Points | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.magma.price` |
| `twin_price` | 150 | Points | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.twin.price` |
| `pixels_price` | 400 | Points | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.pixels.price` |
| `scan_lines` | 11 | Hologram: lines per metre | [skin_hologram.gdshader](../../../assets/resources/shaders/skin_hologram.gdshader) `line_count` |
| `sweep_time` | 2.2 | Hologram: time between sweeps (s) | [skin_hologram.gdshader](../../../assets/resources/shaders/skin_hologram.gdshader) `sweep_time` |
| `plate_count` | 2.6 | Magma: plates per metre | [skin_magma.gdshader](../../../assets/resources/shaders/skin_magma.gdshader) `plate_count` |
| `crust` | 0.5 | Magma: brightness of the plates | [skin_magma.gdshader](../../../assets/resources/shaders/skin_magma.gdshader) `crust_brightness` |
| `pulse_time` | 1.6 | Magma: one pulse of the glow (s) | [skin_magma.gdshader](../../../assets/resources/shaders/skin_magma.gdshader) `pulse_time` |
| `twin_gap` | 0.32 | Twin: middle of the cube to each ribbon (m) | [trail.gd](../../../src/player/trail.gd) `TWIN_GAP` |
| `twin_width` | 0.12 | Twin: half a ribbon's width at the cube (m) | [trail.gd](../../../src/player/trail.gd) `TWIN_WIDTH` |
| `pixel_size` | 0.2 | Pixels: half a square's width at the cube (m) | [trail.gd](../../../src/player/trail.gd) `PIXEL_SIZE` |
| `pixel_spacing` | 3 | Pixels: physics frames between squares | [trail.gd](../../../src/player/trail.gd) `PIXEL_SPACING` |

The prices are first guesses ([Q13](../decisions.md)). Adding one: see the [recipe](../tech/architecture.md#recipes).
