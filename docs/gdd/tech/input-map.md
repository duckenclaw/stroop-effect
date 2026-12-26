---
id: input-map
name: Input Map
type: tech
tags: [gdd/tech]
aliases: [Key bindings]
category: input
status: prototype
updated: 2026-12-26
---

# Input Map

The design view of the controls is in the [hub](../../GDD.md#4-controls). This page is the engine view.

| Action | Keys | Gamepad | Touch | Used by |
|---|---|---|---|---|
| `left` | A, ← | D-pad, left stick | Swipe left | [Lane movement](../mechanics/lane-movement.md) |
| `right` | D, → | D-pad, left stick | Swipe right | [Lane movement](../mechanics/lane-movement.md) |
| `jump` | Space, W, ↑ | A, D-pad up | Swipe up, tap | [Jump](../mechanics/jump.md), [Flight](../pickups/flight.md) |
| `slam` | S, ↓ | X, D-pad down, stick down | Swipe down | [Slam](../mechanics/slam.md) |
| `pause` | Esc | Start | Pause button | Pause and resume |
| `ui_accept` | Enter, Space | A | Tap | The selected button |
| `ui_cancel` | Esc | B | — | Closes a panel, resumes a paused run |
| — | Android back | — | — | One step back; handled in `ui.gd` ([Run flow](../mechanics/run-flow.md#rules)) |
| — | R | — | Restart button | Restart after a crash; read directly in `ui.gd` |

Button names are those of an Xbox pad; the same places work on others.

- Keys are **physical**, so they stay in the same place on any keyboard layout.
- All actions react to the press only.
- [Touch controls](../mechanics/touch-controls.md) press these same actions, so gameplay code has one input path.
- Pushing the stick up doesn't jump, so a sloppy lane change can't.
- B does nothing during a run: it would be too easy to pause by accident.
- Every screen starts with a button selected (`UiFocus`). The frame around it only shows for players who use keys or a gamepad.
- Unplugging a gamepad pauses the run.
- Keys and buttons can't be changed in the game. Typing a name needs a keyboard, so profiles come with a name.
