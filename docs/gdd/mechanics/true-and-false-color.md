---
id: true-and-false-color
name: True & False Color
type: mechanic
tags: [gdd/mechanic]
aliases: [Stroop effect, Pseudo color]
category: color
params:
  blue_material: "#2E6BD9"
  green_material: "#40B559"
  red_material: "#E0333B"
  blue_tint: "#2E6BD9"
  green_tint: "#40B559"
  red_tint: "#E0333B"
source:
  blue_material: assets/resources/materials/toon-materials/blue.tres#shader_parameter/base_color
  green_material: assets/resources/materials/toon-materials/green.tres#shader_parameter/base_color
  red_material: assets/resources/materials/toon-materials/red.tres#shader_parameter/base_color
  blue_tint: src/globals/color_util.gd#TINTS.blue
  green_tint: src/globals/color_util.gd#TINTS.green
  red_tint: src/globals/color_util.gd#TINTS.red
code: [src/player/player_skin.gd, src/globals/color_util.gd, src/globals/settings.gd]
status: prototype
updated: 2026-12-25
---

# True & False Color

The Stroop effect itself. The player has two colors at once, and they never agree.

| | True color | False color |
|---|---|---|
| **Decides** | What the player can smash | Nothing |
| **Shown by** | The *word* at the top of the screen, and nothing else | The cube, the ink of the word, trail, puffs, color burst, [Color Match](../pickups/color-match.md), [Color Clear](../pickups/color-clear.md) and [the world](../feel/world-look.md) |
| **In code** | `Player.current_color` | `PlayerSkin.pseudo_color` |

Example: the word says RED in blue ink above a blue cube. Red obstacles are safe. Blue ones kill.

## Rules
- A run starts with a random true color.
- Only [Color Change](../pickups/color-change.md) changes it, always to a different one.
- Every change also picks a new false color at random from the other two, so it is never the true one. It can stay the same as before.
- Obstacles have one honest color: what you see is what they are.

## Colors
Three colors ship. A color's name is the file name of its material.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `blue_material` | #2E6BD9 | Color of blue obstacles and of a blue cube | [blue.tres](../../../assets/resources/materials/toon-materials/blue.tres) `shader_parameter/base_color` |
| `green_material` | #40B559 | Color of green obstacles and of a green cube | [green.tres](../../../assets/resources/materials/toon-materials/green.tres) `shader_parameter/base_color` |
| `red_material` | #E0333B | Color of red obstacles and of a red cube | [red.tres](../../../assets/resources/materials/toon-materials/red.tres) `shader_parameter/base_color` |
| `blue_tint` | #2E6BD9 | Source of the blue trail, puffs and word | [color_util.gd](../../../src/globals/color_util.gd) `TINTS.blue` |
| `green_tint` | #40B559 | Source of the green trail, puffs and word | [color_util.gd](../../../src/globals/color_util.gd) `TINTS.green` |
| `red_tint` | #E0333B | Source of the red trail, puffs and word | [color_util.gd](../../../src/globals/color_util.gd) `TINTS.red` |

`*_tint` is a copy of the material's color used for effects, brightened to full strength. Change both together.

## Easier colors
The first version of the game, switched on in [Options](../feel/hud-and-menus.md#menus). It is off by default. Only the colors differ; everything else is shared.

| | Normal | Easier colors |
|---|---|---|
| **Cube, trail, puffs, burst, Match, Clear** | False color | True color |
| **Ink of the word** | False color | Runs through the rainbow |
| **[Color Change](../pickups/color-change.md)** | Rainbow; gives a surprise | Shows the color it gives, which can be the current one |
| **[The world](../feel/world-look.md)** | Fades to the false color | Stays dusk |

In code it is `Settings.easier_colors`.

## Why it works
Reading a word is automatic, and so is seeing a color. When they disagree the player has to hold one back, while the track [speeds up](speed-ramp.md).
