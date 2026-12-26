---
id: input-map
name: Input Map
type: tech
tags: [gdd/tech]
aliases: [Key bindings]
category: input
status: prototype
updated: 2026-12-25
---

# Input Map

The design view of the controls is in the [hub](../../GDD.md#4-controls). This page is the engine view.

| Action | Keys | Touch | Used by |
|---|---|---|---|
| `left` | A, ← | Swipe left | [Lane movement](../mechanics/lane-movement.md) |
| `right` | D, → | Swipe right | [Lane movement](../mechanics/lane-movement.md) |
| `jump` | Space, W, ↑ | Swipe up, tap | [Jump](../mechanics/jump.md), [Flight](../pickups/flight.md) |
| `slam` | S, ↓ | Swipe down | [Slam](../mechanics/slam.md) |
| `ui_cancel` | Esc | Pause button | Pause (Godot built-in) |
| — | Android back | — | One step back; handled in `ui.gd` ([Run flow](../mechanics/run-flow.md#rules)) |
| — | R | Restart button | Restart after a crash; read directly in `ui.gd` |

- Keys are **physical**, so they stay in the same place on any keyboard layout.
- All actions react to the press only.
- [Touch controls](../mechanics/touch-controls.md) press these same actions, so gameplay code has one input path.
- No gamepad yet, and keys can't be changed in the game.
