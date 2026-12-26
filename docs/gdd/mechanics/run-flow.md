---
id: run-flow
name: Run Flow
type: mechanic
tags: [gdd/mechanic]
aliases: [Game states, Restart, Pause]
category: core
params:
  focus_delay: 0.4
  camera_flight: 0.8
source:
  focus_delay: src/ui/lose_ui.gd#FOCUS_DELAY
  camera_flight: src/controllers/camera_controller.gd#TRANSITION_DURATION
code: [src/ui/ui.gd, src/ui/lose_ui.gd]
status: prototype
updated: 2026-12-26
---

# Run Flow

Everything happens in one scene, `src/world.tscn`. There are no loading screens.

```mermaid
stateDiagram-v2
  [*] --> Menu: launch
  Menu --> Running: Start (camera flies in)
  Running --> Paused: Esc / Start / pause button
  Paused --> Running: Resume
  Running --> Results: crash
  Results --> Running: Restart (no menu, no camera flight)
  Paused --> Running: Restart
  Paused --> Menu: Menu
  Results --> Menu: Menu
```

| State | What happens |
|---|---|
| **Menu** | Idle cube, intro music, Start / How to play / Options / Shop / Profiles. Shown on launch, and through the Menu button. |
| **Running** | The player can move, the track scrolls, the stage 1 track fades in |
| **Paused** | Everything freezes together, including power-up timers and breaking blocks |
| **Results** | Track stops, music cuts to a scratch, score, best score, distance and points to spend are shown |

## Rules
- Restart works with the button, `R`, or `Enter` / `Space`, or A on a gamepad. The button takes keyboard focus after `focus_delay`, so a jump pressed at the moment of a crash doesn't restart by accident.
- The game pauses by itself when a call, another app or another window takes over, or a gamepad is unplugged. It never resumes by itself.
- Android's back button goes one step back: closes an open panel, pauses or resumes a run, leaves the results for the menu, and quits from the menu.
- Leaving a run early still pays its points. See [Profiles & points](profiles-and-points.md), also for what is saved.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `focus_delay` | 0.4 | Wait before Enter/Space can restart (s) | [lose_ui.gd](../../../src/ui/lose_ui.gd) `FOCUS_DELAY` |
| `camera_flight` | 0.8 | Camera move from menu to run (s) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `TRANSITION_DURATION` |
