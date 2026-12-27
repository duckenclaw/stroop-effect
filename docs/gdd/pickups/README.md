---
type: index
tags: [gdd/index]
category: pickups
updated: 2026-12-27
---

# Pickups

| Pickup | Category | Effect |
|---|---|---|
| [Color Change](color-change.md) | Color | New true and false color, multiplier up |
| [Color Match](color-match.md) | Color | Obstacles just ahead take the player's color |
| [Color Clear](color-clear.md) | Color | Breaks the player's color ahead, for points |
| [Double Jump](double-jump.md) | Power-up | One extra jump in the air |
| [Flight](flight.md) | Power-up | Jumping hovers |
| [Shield](shield.md) | Power-up | Survives one crash |

## Shared rules
- **Collecting:** touch it. It scores one point times the [multiplier](../mechanics/scoring-and-streak.md), plays the pickup sound and disappears.
- **Look:** round shapes, so they are never mistaken for [obstacles](../obstacles/README.md), except for Color Change, which echoes the player. Power-ups are yellow or white. Blue, green and red only appear on pickups that act on color. Each animation acts out the effect.
- **Color:** pickups tinted like the player show the *false* color, but act on the true one.

## Spawning
Blocks hold spawn spots. Each spot rolls once when its block is added: every pickup it can hold has a weight, and so does *nothing*. Chances for every spot are on the [stage pages](../stages/README.md). The [color change block](../stages/special-blocks.md) has one Color Change in every lane, always.

Code: [collectible.gd](../../../src/terrain/collectible/collectible.gd).

<!-- Live, sortable view in Obsidian (Bases); GitHub shows the table above. -->
![Pickups (Obsidian Bases)](../_meta/pickups.base)
