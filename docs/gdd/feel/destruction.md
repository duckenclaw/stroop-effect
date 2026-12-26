---
id: destruction
name: Destruction Effects
type: feel
tags: [gdd/feel]
aliases: [Dissolve, Smash effects]
category: visual
params:
  burn_time: 0.5
  pixels_time: 0.7
  slice_time: 0.65
  pixels_price: 300
  slice_price: 500
  ember_width: 0.1
  char_width: 0.3
  raggedness: 0.12
  cube_size: 0.27
  blast: 1.9
  gap: 1
  tip: 0.55
source:
  burn_time: src/cosmetics/cosmetics.gd#ITEMS.burn.time
  pixels_time: src/cosmetics/cosmetics.gd#ITEMS.pixel_burst.time
  slice_time: src/cosmetics/cosmetics.gd#ITEMS.slice.time
  pixels_price: src/cosmetics/cosmetics.gd#ITEMS.pixel_burst.price
  slice_price: src/cosmetics/cosmetics.gd#ITEMS.slice.price
  ember_width: assets/resources/shaders/destruction/burn.gdshaderinc#ember_width
  char_width: assets/resources/shaders/destruction/burn.gdshaderinc#char_width
  raggedness: assets/resources/shaders/destruction/burn.gdshaderinc#raggedness
  cube_size: src/cosmetics/destruction.gd#PIXEL_SIZE
  blast: assets/resources/shaders/destruction/pixels_debris.gdshader#blast
  gap: assets/resources/shaders/destruction/slice.gdshaderinc#gap
  tip: assets/resources/shaders/destruction/slice.gdshaderinc#tip
code: [src/cosmetics/destruction.gd, src/cosmetics/smash_preview.gd, src/terrain/obstacles/obstacle.gd]
status: prototype
updated: 2026-12-26
---

# Destruction Effects

How a smashed obstacle goes. The player chooses one in the [shop](cosmetics.md#shop), where the column is called Smash.

| Effect | Look | Price |
|---|---|---|
| Burn | A ragged hole eats through the block, black and glowing blue at the edge | Free |
| Pixels | The block comes apart into tumbling cubes | 300 |
| Slice | One slanted cut; the halves tip apart and shrink away | 500 |

## Rules
- It starts where the middle of the cube hit the block, and moves along with the block. With [Color Clear](../pickups/color-clear.md) it starts in the middle of each one.
- A block keeps its color and outline until the effect reaches that part. It has already shown its color, so nothing is given away.
- Every block takes the same time, whatever its size. When the [track speeds up](../mechanics/speed-ramp.md), the effect gets quicker with it.
- **The player must never disappear behind a block that is breaking.** The part in front of the cube goes first.
- The obstacle stops being solid, and stops moving about, the moment it starts.
- Many can break at once, each on its own.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `burn_time` | 0.5 | Burn: how long it takes at the starting speed (s) | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.burn.time` |
| `pixels_time` | 0.7 | Pixels: the same (s) | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.pixel_burst.time` |
| `slice_time` | 0.65 | Slice: the same (s) | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.slice.time` |
| `pixels_price` | 300 | Points | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.pixel_burst.price` |
| `slice_price` | 500 | Points | [cosmetics.gd](../../../src/cosmetics/cosmetics.gd) `ITEMS.slice.price` |
| `ember_width` | 0.1 | Burn: width of the glowing rim (m) | [burn.gdshaderinc](../../../assets/resources/shaders/destruction/burn.gdshaderinc) `ember_width` |
| `char_width` | 0.3 | Burn: how far ahead of the rim the block turns black (m) | [burn.gdshaderinc](../../../assets/resources/shaders/destruction/burn.gdshaderinc) `char_width` |
| `raggedness` | 0.12 | Burn: how uneven the edge is (m) | [burn.gdshaderinc](../../../assets/resources/shaders/destruction/burn.gdshaderinc) `raggedness` |
| `cube_size` | 0.27 | Pixels: about the size of a cube (m) | [destruction.gd](../../../src/cosmetics/destruction.gd) `PIXEL_SIZE` |
| `blast` | 1.9 | Pixels: how far cubes fly (m) | [pixels_debris.gdshader](../../../assets/resources/shaders/destruction/pixels_debris.gdshader) `blast` |
| `gap` | 1 | Slice: how far each half moves (m) | [slice.gdshaderinc](../../../assets/resources/shaders/destruction/slice.gdshaderinc) `gap` |
| `tip` | 0.55 | Slice: how far each half turns (radians) | [slice.gdshaderinc](../../../assets/resources/shaders/destruction/slice.gdshaderinc) `tip` |

The prices are first guesses ([Q13](../decisions.md)). Adding one: see the [recipe](../tech/architecture.md#recipes).
