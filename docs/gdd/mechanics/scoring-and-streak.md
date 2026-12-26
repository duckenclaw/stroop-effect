---
id: scoring-and-streak
name: Scoring & Streak
type: mechanic
tags: [gdd/mechanic]
aliases: [Multiplier, Streak, Score]
category: progression
params:
  streak_decay: 3.5
  max_modifier: 5
  modifier_step: 1
  smash_points: 1
  pickup_points: 1
  clear_points: 1
source:
  streak_decay: src/player/score_keeper.gd#STREAK_DECAY
  max_modifier: src/player/score_keeper.gd#MAX_MODIFIER
  modifier_step: src/player/player.tscn#Score:modifier_step
  smash_points: 'src/player/player.gd#/func _destroy_obstacle.*?score\.add\(([\d.]+)\)/'
  pickup_points: 'src/player/player.gd#/func _collect.*?score\.add\(([\d.]+)\)/'
  clear_points: 'src/controllers/terrain_controller.gd#/points_awarded\.emit\(([\d.]+)\)/'
code: [src/player/score_keeper.gd]
status: prototype
updated: 2026-12-26
---

# Scoring & Streak

Everything worth doing gives one point, times a multiplier that runs out if the player stops scoring.

```
score += 1 × multiplier
```

## What scores

| Event | Base points |
|---|---|
| Smashing an obstacle, by running or [slamming](slam.md) | 1 |
| Each obstacle dissolved by [Color Clear](../pickups/color-clear.md) | 1 |
| Collecting any [pickup](../pickups/README.md) | 1 |

Distance is shown but gives no points. Dodging gives nothing.

Points also stay with the player after the run, to spend. See [Profiles & points](profiles-and-points.md).

## Multiplier
- Starts at ×1. Each [Color Change](../pickups/color-change.md) adds `modifier_step`, up to `max_modifier`.
- The pickup that raises it is already scored at the new value.
- Every score restarts the `streak_decay` timer. When it runs out the multiplier drops straight back to ×1.
- The [HUD](../feel/hud-and-menus.md) shows it as a badge with a draining bar.
- Above ×1, each score [sounds higher](../feel/audio.md) than the last.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `streak_decay` | 3.5 | Time without scoring before the multiplier is lost (s) | [score_keeper.gd](../../../src/player/score_keeper.gd) `STREAK_DECAY` |
| `max_modifier` | 5 | Highest multiplier | [score_keeper.gd](../../../src/player/score_keeper.gd) `MAX_MODIFIER` |
| `modifier_step` | 1 | Added by each Color Change | [player.tscn](../../../src/player/player.tscn) `Score:modifier_step` |
| `smash_points` | 1 | Base points for a smash | [player.gd](../../../src/player/player.gd) literal in the code |
| `pickup_points` | 1 | Base points for a pickup | [player.gd](../../../src/player/player.gd) literal in the code |
| `clear_points` | 1 | Base points per obstacle cleared | [terrain_controller.gd](../../../src/controllers/terrain_controller.gd) literal in the code |

## The catch
Score also drives [speed](speed-ramp.md). Playing well makes the game harder.
