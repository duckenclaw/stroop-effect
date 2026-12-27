---
id: double-jump
name: Double Jump
type: pickup
tags: [gdd/pickup]
category: power-up
group: double-jump
scene: src/terrain/collectible/double_jump.tscn
stats:
  duration: 5
  loop: 1.2
source:
  duration: src/player/player.gd#DOUBLE_JUMP_DURATION
  loop: src/terrain/collectible/double_jump.tscn#anim:jump
code: [src/player/player.gd]
status: prototype
updated: 2026-12-25
---

# Double Jump

One more jump in the air, for a short time.

## Effect
- For `duration` seconds the player can [jump](../mechanics/jump.md) once more in the air. Landing gives it back.
- Collecting another one restarts the time; it doesn't add up.
- A chip in the [HUD](../feel/hud-and-menus.md) counts down.

## Look
Two yellow arrowheads, one above the other, that hop in turn.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `duration` | 5 | How long it lasts (s) | [player.gd](../../../src/player/player.gd) `DOUBLE_JUMP_DURATION` |
| `loop` | 1.2 | One round of its animation (s) | [double_jump.tscn](../../../src/terrain/collectible/double_jump.tscn) `anim:jump` |

## Where it appears

<!-- gdd:spawns double_jump -->

| Block | Spots | Chance per spot | Weight |
|---|---|---|---|
| [terrain_0](../../../src/terrain/terrains/stage1/terrain_0.tscn) | 1 | 50% | 5 |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 1 | 67% | 5 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 29% | 1 |
| [terrain_7](../../../src/terrain/terrains/stage3/terrain_7.tscn) | 1 | 33% | 1 |
| [terrain_8](../../../src/terrain/terrains/stage2/terrain_8.tscn) | 1 | 38% | 3 |
| [terrain_9](../../../src/terrain/terrains/stage3/terrain_9.tscn) | 1 | 59% | 1 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 1 | 22% | 5 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 2 | 25% | 5 |
| [terrain_24](../../../src/terrain/terrains/stage1/terrain_24.tscn) | 1 | 50% | 5 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 1 | 29% | 3 |

<!-- /gdd -->

Picking it up scores one point; see [shared rules](README.md#shared-rules).
