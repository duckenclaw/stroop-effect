---
id: camera
name: Camera
type: feel
tags: [gdd/feel]
aliases: [Screen shake, Trauma]
category: camera
params:
  menu_position: [-2, 2, -2]
  gameplay_position: [0, 4, 4]
  gameplay_rotation: [-25, 0, 0]
  flight_time: 0.8
  visible_half_width: 3.2
  contact_trauma: 0.45
  slam_trauma: 0.35
  trauma_decay: 1.5
  max_offset: 0.3
  max_rotation: 3
source:
  menu_position: src/controllers/camera_controller.gd#MENU_POSITION
  gameplay_position: src/controllers/camera_controller.gd#GAMEPLAY_POSITION
  gameplay_rotation: src/controllers/camera_controller.gd#GAMEPLAY_ROTATION
  flight_time: src/controllers/camera_controller.gd#TRANSITION_DURATION
  visible_half_width: src/controllers/camera_controller.gd#VISIBLE_HALF_WIDTH
  contact_trauma: 'src/controllers/camera_controller.gd#/_on_collision_shake\(\)[^\n]*\n\s*add_trauma\(([\d.]+)\)/'
  slam_trauma: 'src/controllers/camera_controller.gd#/_on_slam_shake\(\)[^\n]*\n\s*add_trauma\(([\d.]+)\)/'
  trauma_decay: src/controllers/camera_controller.gd#TRAUMA_DECAY
  max_offset: src/controllers/camera_controller.gd#MAX_OFFSET
  max_rotation: src/controllers/camera_controller.gd#MAX_ROTATION
code: [src/controllers/camera_controller.gd]
status: prototype
updated: 2026-12-25
---

# Camera

Behind and above the cube, looking down the track. On launch it sits in front of the cube for the menu, then flies into place.

## Rules
- A restart skips the flight.
- On a tall, narrow screen the view widens until all three lanes fit.
- It never follows the player: lane changes and jumps move the cube, not the view.

## Shake
Hits add *trauma*, which fades. The shake grows with its square, so small hits stay subtle.

| Event | Trauma |
|---|---|
| Any [contact](../mechanics/obstacle-contact.md): take, block or crash | `contact_trauma` |
| [Slam](../mechanics/slam.md) landing | `slam_trauma` |

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `menu_position` | [-2, 2, -2] | Where it sits in the menu (m) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `MENU_POSITION` |
| `gameplay_position` | [0, 4, 4] | Where it sits in a run (m) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `GAMEPLAY_POSITION` |
| `gameplay_rotation` | [-25, 0, 0] | Tilt in a run (degrees) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `GAMEPLAY_ROTATION` |
| `flight_time` | 0.8 | Move from menu to run (s) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `TRANSITION_DURATION` |
| `visible_half_width` | 3.2 | Always keeps this much track in view, each side (m) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `VISIBLE_HALF_WIDTH` |
| `contact_trauma` | 0.45 | Trauma from a contact | [camera_controller.gd](../../../src/controllers/camera_controller.gd) literal in the code |
| `slam_trauma` | 0.35 | Trauma from a slam | [camera_controller.gd](../../../src/controllers/camera_controller.gd) literal in the code |
| `trauma_decay` | 1.5 | Trauma lost per second | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `TRAUMA_DECAY` |
| `max_offset` | 0.3 | Strongest shift (m) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `MAX_OFFSET` |
| `max_rotation` | 3 | Strongest turn (degrees) | [camera_controller.gd](../../../src/controllers/camera_controller.gd) `MAX_ROTATION` |
