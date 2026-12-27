---
id: flight
name: Flight
type: pickup
tags: [gdd/pickup]
category: power-up
group: flight
scene: src/terrain/collectible/flight.tscn
stats:
  duration: 10
  height: 2
  loop: 0.8
source:
  duration: src/player/player.gd#FLIGHT_DURATION
  height: src/player/player.gd#FLIGHT_HEIGHT
  loop: src/terrain/collectible/flight.tscn#anim:flap
code: [src/player/player.gd]
status: prototype
updated: 2026-12-25
---

# Flight

Turns the jump into hovering: a second floor above the track.

## Effect
- For `duration` seconds, jumping from the ground lifts the player to `height`, where they stay.
- Lanes still work. Low walls and brick walls pass underneath.
- [Slam](../mechanics/slam.md) drops back down. Jump again to hover again.
- When the time is up the player falls.
- Collecting another one restarts the time. A chip in the [HUD](../feel/hud-and-menus.md) counts down.

Each stage has a [flight block](../stages/flight-blocks.md) built around it. For how it mixes with Double Jump, see [Q8](../decisions.md).

## Look
A white ball with feathered wings that flap.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `duration` | 10 | How long it lasts (s) | [player.gd](../../../src/player/player.gd) `FLIGHT_DURATION` |
| `height` | 2 | Height of the feet while hovering (m) | [player.gd](../../../src/player/player.gd) `FLIGHT_HEIGHT` |
| `loop` | 0.8 | One round of its animation (s) | [flight.tscn](../../../src/terrain/collectible/flight.tscn) `anim:flap` |

## Where it appears

<!-- gdd:spawns flight -->

| Block | Spots | Chance per spot | Weight |
|---|---|---|---|
| [terrain_0](../../../src/terrain/terrains/stage1/terrain_0.tscn) | 1 | 50% | 5 |
| [terrain_3](../../../src/terrain/terrains/stage2/terrain_3.tscn) | 1 | 22% | 3 |
| [terrain_4](../../../src/terrain/terrains/stage1/terrain_4.tscn) | 1 | 33% | 5 |
| [terrain_5](../../../src/terrain/terrains/stage1/terrain_5.tscn) | 1 | 15% | 5 |
| [terrain_11](../../../src/terrain/terrains/stage2/terrain_11.tscn) | 1 | 33% | 3 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 1 | 22% | 5 |
| [terrain_12](../../../src/terrain/terrains/stage1/terrain_12.tscn) | 2 | 25% | 5 |
| [terrain_16](../../../src/terrain/terrains/stage2/terrain_16.tscn) | 1 | 67% | 3 |
| [terrain_17](../../../src/terrain/terrains/stage3/terrain_17.tscn) | 1 | 60% | 1 |
| [terrain_19](../../../src/terrain/terrains/stage1/terrain_19.tscn) | 1 | 33% | 5 |
| [terrain_20](../../../src/terrain/terrains/stage1/terrain_20.tscn) | 1 | 33% | 5 |
| [terrain_21](../../../src/terrain/terrains/stage1/terrain_21.tscn) | 3 | 100% | 5 |
| [terrain_22](../../../src/terrain/terrains/stage2/terrain_22.tscn) | 3 | 100% | 3 |
| [terrain_23](../../../src/terrain/terrains/stage3/terrain_23.tscn) | 3 | 100% | 1 |
| [terrain_24](../../../src/terrain/terrains/stage1/terrain_24.tscn) | 1 | 50% | 5 |
| [terrain_26](../../../src/terrain/terrains/stage2/terrain_26.tscn) | 1 | 71% | 3 |

<!-- /gdd -->

Picking it up scores one point; see [shared rules](README.md#shared-rules).
