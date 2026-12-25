---
id: touch-controls
name: Touch Controls
type: mechanic
tags: [gdd/mechanic]
aliases: [Mobile controls, Swipes]
category: input
params:
  swipe_threshold: 0.06
  tap_max_travel: 0.035
  tap_max_time: 0.3
  hold_frames: 2
source:
  swipe_threshold: src/ui/touch_controls.gd#SWIPE_THRESHOLD
  tap_max_travel: src/ui/touch_controls.gd#TAP_MAX_TRAVEL
  tap_max_time: src/ui/touch_controls.gd#TAP_MAX_TIME
  hold_frames: src/ui/touch_controls.gd#HOLD_FRAMES
code: [src/ui/touch_controls.gd]
status: prototype
updated: 2026-12-25
---

# Touch Controls

Swipes and taps that press the same actions as the keyboard.

| Gesture | Action |
|---|---|
| Swipe left / right | Change lane |
| Swipe up, or tap | [Jump](jump.md) |
| Swipe down | [Slam](slam.md) |

## Rules
- A swipe counts as soon as it is long enough, not when the finger lifts.
- Each finger makes its own gesture, so fast swipes can overlap.
- Anything between a tap and a swipe is ignored, so a short swipe never turns into a jump.
- Touches on the pause button don't count as jumps. Gestures only work during a run.

## Tuning
Distances are parts of the screen's shorter side.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `swipe_threshold` | 0.06 | Shortest swipe | [touch_controls.gd](../../../src/ui/touch_controls.gd) `SWIPE_THRESHOLD` |
| `tap_max_travel` | 0.035 | How far a tap may wobble | [touch_controls.gd](../../../src/ui/touch_controls.gd) `TAP_MAX_TRAVEL` |
| `tap_max_time` | 0.3 | Longest tap (s) | [touch_controls.gd](../../../src/ui/touch_controls.gd) `TAP_MAX_TIME` |
| `hold_frames` | 2 | Physics frames the action stays pressed | [touch_controls.gd](../../../src/ui/touch_controls.gd) `HOLD_FRAMES` |
