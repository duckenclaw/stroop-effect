---
id: materials-and-shaders
name: Materials & Shaders
type: tech
tags: [gdd/tech]
aliases: [Shaders, Color convention]
category: rendering
params:
  outline_blue: 0.05
  outline_green: 0.05
  outline_red: 0.03
  shadow_threshold: 0.15
  halftone_dot: 7
  highlight_strength: 0.35
  rim_strength: 0.25
source:
  outline_blue: assets/resources/materials/outline-materials/blue.tres#shader_parameter/outline_thickness
  outline_green: assets/resources/materials/outline-materials/green.tres#shader_parameter/outline_thickness
  outline_red: assets/resources/materials/outline-materials/red.tres#shader_parameter/outline_thickness
  shadow_threshold: assets/resources/shaders/toon_cel.gdshaderinc#shadow_threshold
  halftone_dot: assets/resources/shaders/toon_cel.gdshaderinc#halftone_dot_size
  highlight_strength: assets/resources/shaders/toon_cel.gdshaderinc#highlight_strength
  rim_strength: assets/resources/shaders/toon_cel.gdshaderinc#rim_strength
code: [src/globals/color_util.gd]
status: prototype
updated: 2026-12-27
---

# Materials & Shaders

## Color names
A color *is* the file name of its outline material: `blue.tres` is "blue". `ColorUtil` is the only place that turns names into materials. Obstacles remember their name, so nothing has to read it back from a material.

## Two passes
Every colored object is drawn twice: a black shell for the outline (`outline-materials/`), then comic shading in its color (`toon-materials/`, set as the next pass).

## Shaders

| Shader | Used for |
|---|---|
| `outline` | Black outline |
| `toon_cel` | Hard light bands, halftone dots, stepped highlight, rim |
| `logo` | The [menu logo](../feel/hud-and-menus.md#logo), from a texture with distances to the letters |
| `skin_hologram`, `skin_magma` | [Skins](../feel/cosmetics.md); they replace `toon_cel` inside the outline |
| `destruction/` | [Destruction effects](../feel/destruction.md); a pair for each, in place of `outline` and `toon_cel`. What differs between two blocks is set on their meshes, so the materials are shared |
| `shield_pickup` | The [Shield](../pickups/shield.md) pickup: `toon_cel` with a glint |
| `shield_bubble` | The [shield around the player](../feel/player-effects.md#shield). Moves each panel of the model by itself, from its middle stored in the UVs |
| `world` | Sky |
| `track` | Ground |
| `electric_field` | Stage gate |
| `color_burst`, `color_wave`, `edge_glow` | [Color burst](../feel/player-effects.md#color-burst) |

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `outline_blue` | 0.05 | Outline of blue objects (m) | [blue.tres](../../../assets/resources/materials/outline-materials/blue.tres) `shader_parameter/outline_thickness` |
| `outline_green` | 0.05 | Outline of green objects (m) | [green.tres](../../../assets/resources/materials/outline-materials/green.tres) `shader_parameter/outline_thickness` |
| `outline_red` | 0.03 | Outline of red objects (m) | [red.tres](../../../assets/resources/materials/outline-materials/red.tres) `shader_parameter/outline_thickness` |
| `shadow_threshold` | 0.15 | Where shadow starts | [toon_cel.gdshaderinc](../../../assets/resources/shaders/toon_cel.gdshaderinc) `shadow_threshold` |
| `halftone_dot` | 7 | Size of a halftone dot (pixels) | [toon_cel.gdshaderinc](../../../assets/resources/shaders/toon_cel.gdshaderinc) `halftone_dot_size` |
| `highlight_strength` | 0.35 | Brightness of the highlight | [toon_cel.gdshaderinc](../../../assets/resources/shaders/toon_cel.gdshaderinc) `highlight_strength` |
| `rim_strength` | 0.25 | Brightness of the rim | [toon_cel.gdshaderinc](../../../assets/resources/shaders/toon_cel.gdshaderinc) `rim_strength` |

The red outline is thinner than the other two ([Q9](../decisions.md)).

## Not used by the game
`obstacle-materials/`, the loose `orange`, `purple` and `yellow` materials, `player_material.tres`, `orb.ptex` and `star.ptex` seem to be leftovers: no script or scene in the game points to them. `purple` is still named in the import settings of `gate.glb`, which is unused too. See the [cleanup task](../../tasks/clean-up-unused-assets.md).
