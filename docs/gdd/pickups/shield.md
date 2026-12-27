---
id: shield
name: Shield
type: pickup
tags: [gdd/pickup]
category: power-up
group: shield
scene: src/terrain/collectible/shield.tscn
stats:
  duration: 10
  loop: 1.6
source:
  duration: src/player/player.gd#SHIELD_DURATION
  loop: src/terrain/collectible/shield.tscn#anim:block
code: [src/player/player.gd, src/player/shield_bubble.gd]
status: prototype
updated: 2026-12-27
---

# Shield

Survive one [crash](../mechanics/obstacle-contact.md).

## Effect
- For `duration` seconds a shield surrounds the player.
- Running head-on into the wrong color breaks the shield instead of ending the run. The obstacle breaks too and scores like any other: one point times the [multiplier](../mechanics/scoring-and-streak.md). Two obstacles hit at the same moment both break.
- Everything else works as usual: the right color is taken, the wrong color from the side sends the player back. Neither uses up the shield.
- When the time is up it fades away.
- Collecting another one restarts the time; shields don't add up. A chip in the [HUD](../feel/hud-and-menus.md) counts down.

## Look
A white shield with a gold rim and star. It turns aside, then pushes forward against a hit, while a glint runs across it. For the shield around the player, see [Shield](../feel/player-effects.md#shield).

The models come from Blender: `shield.glb` with its animation, and `shield_bubble.glb`.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `duration` | 10 | How long it lasts (s) | [player.gd](../../../src/player/player.gd) `SHIELD_DURATION` |
| `loop` | 1.6 | One round of its animation (s) | [shield.tscn](../../../src/terrain/collectible/shield.tscn) `anim:block` |

## Where it appears

<!-- gdd:spawns shield -->

| Block | Spots | Chance per spot | Weight |
|---|---|---|---|
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 1 | 11% | 3 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 10% | 5 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 12% | 1 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 1 | 10% | 3 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 1 | 12% | 1 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 1 | 11% | 5 |
| [terrain_24](../../../src/terrain/terrains/stage1/terrain_24.tscn) | 3 | 67% | 5 |

<!-- /gdd -->

Picking it up scores one point; see [shared rules](README.md#shared-rules).
