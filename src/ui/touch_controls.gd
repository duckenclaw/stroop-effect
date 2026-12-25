class_name TouchControls
extends Node
## Turns swipes and taps into the same input actions the keyboard drives.
##
## The player polls Input.is_action_just_pressed(), so rather than teaching it a second input
## path this presses the action for a couple of physics frames and lets the keyboard code handle
## it. Swipe left/right changes lane, up jumps, down slams, and a plain tap also jumps.

## Minimum travel, as a fraction of the screen's shorter side, for a touch to count as a swipe.
const SWIPE_THRESHOLD := 0.06
## A touch held longer than this without travelling far enough is ignored rather than read as a tap.
const TAP_MAX_TIME := 0.3
## A tap may wobble this much. Anything between a tap and a swipe is ignored, so a lane change that
## was too short does not turn into a jump.
const TAP_MAX_TRAVEL := 0.035
## Physics frames an injected action stays down. The press has to survive the physics_frame
## signal, which fires before _physics_process in the same step, so one frame is not enough.
const HOLD_FRAMES := 2

## Touches that start on these are left to the control, so tapping pause does not also jump.
var exclusion_zones: Array[Control] = []

## Gestures in progress, by touch index. Each finger makes one gesture of its own, so the next swipe
## can start before the last finger has lifted.
##
## The index only identifies a finger: never compare it with 0. On the web it is the browser's touch
## identifier, which iOS Safari does not count up from zero.
var _gestures: Dictionary = {}

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)

func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if _gameplay_active() and not _in_exclusion_zone(event.position):
			_gestures[event.index] = {"position": event.position, "time": _now(), "fired": false}
		return
	var gesture: Dictionary = _gestures.get(event.index, {})
	_gestures.erase(event.index)
	if gesture.is_empty() or event.canceled or not _gameplay_active():
		return
	# A fast flick can end before the browser has reported any movement.
	_try_swipe(gesture, event.position)
	if gesture.fired:
		return
	if _travel(gesture, event.position).length() <= TAP_MAX_TRAVEL and _now() - gesture.time <= TAP_MAX_TIME:
		_trigger(&"jump")

## Swipes fire as soon as they pass the threshold rather than on release, which matters in a
## runner -- waiting for the finger to lift adds a noticeable delay to every lane change.
func _on_drag(event: InputEventScreenDrag) -> void:
	if _gestures.has(event.index) and _gameplay_active():
		_try_swipe(_gestures[event.index], event.position)

func _try_swipe(gesture: Dictionary, point: Vector2) -> void:
	var travel := _travel(gesture, point)
	if gesture.fired or travel.length() < SWIPE_THRESHOLD:
		return
	gesture.fired = true
	if absf(travel.x) > absf(travel.y):
		_trigger(&"right" if travel.x > 0.0 else &"left")
	else:
		_trigger(&"slam" if travel.y > 0.0 else &"jump")

## How far a gesture has moved, as a fraction of the screen's shorter side.
func _travel(gesture: Dictionary, point: Vector2) -> Vector2:
	var size := get_viewport().get_visible_rect().size
	return (point - gesture.position) / minf(size.x, size.y)

func _trigger(action: StringName) -> void:
	Input.action_press(action)
	for i in HOLD_FRAMES:
		await get_tree().physics_frame
	Input.action_release(action)

## Menus are driven by tapping their buttons, so gestures only mean anything during a run.
func _gameplay_active() -> bool:
	var player := Game.player
	return player != null and player.is_physics_processing() and not get_tree().paused

func _in_exclusion_zone(point: Vector2) -> bool:
	for zone in exclusion_zones:
		if zone.is_visible_in_tree() and zone.get_global_rect().has_point(point):
			return true
	return false

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
