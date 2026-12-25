class_name RampRider
extends Node3D
## Carries the player up ramps and tilts its cube to match the slope. The cube's mesh is a child of
## this node, so its own animations keep working while it is tilted.
##
## Only the looks tilt: the player's collision box stays upright, resting on its front edge.

const HALF_SIZE := 0.5
## Looks a little ahead of the cube, to clear the edge of an obstacle standing right behind the ramp.
const LEAD := 0.1
## A surface further above the player's feet than this is the side of the ramp, not a slope to climb.
const MAX_STEP := 0.4
## Closer to the slope than this, the cube rests on it.
const CONTACT := 0.15
## How fast the cube matches what it stands on, and how fast it levels out in the air.
const TILT_RATE := 30.0
const LEVEL_RATE := 10.0

## Whether the player stands on a ramp. The slope rises under it, which is_on_floor() can miss.
var is_riding := false

@onready var _player: CharacterBody3D = get_parent()

## Lifts the player onto the slope below it. Runs before anything checks for collisions.
func climb() -> void:
	is_riding = false
	var ramp := _ramp_below()
	if ramp == null:
		return
	var step := _support_height(ramp) - _player.global_position.y
	if step > 0.0 and step < MAX_STEP:
		_player.global_position.y += step
		is_riding = true
	elif is_zero_approx(step) and _player.velocity.y <= 0.0:
		is_riding = true
	if is_riding:
		_player.velocity.y = maxf(_player.velocity.y, 0.0)

## Tilts the cube. Runs after the player has moved.
func tilt(delta: float) -> void:
	var angle := 0.0
	var offset := 0.0
	var rate := TILT_RATE if _player.is_on_floor() else LEVEL_RATE
	var ramp := _ramp_below()
	if ramp and absf(_support_height(ramp) - _player.global_position.y) < CONTACT:
		var z := _player.global_position.z
		var front := ramp.height_at(z - HALF_SIZE)
		var back := ramp.height_at(z + HALF_SIZE)
		angle = atan2(front - back, HALF_SIZE * 2.0)
		# The tilted cube lies lower than the upright box, which rests on its front edge.
		offset = maxf((front + back) / 2.0, ramp.height_at(z)) - _player.global_position.y
		rate = TILT_RATE
	var weight := 1.0 - exp(-rate * delta)
	rotation.x = lerpf(rotation.x, angle, weight)
	position.y = lerpf(position.y, offset, weight)

func _ramp_below() -> Ramp:
	for ramp: Ramp in get_tree().get_nodes_in_group(Ramp.GROUP):
		if ramp.is_under(_player.global_position, HALF_SIZE):
			return ramp
	return null

func _support_height(ramp: Ramp) -> float:
	return ramp.height_at(_player.global_position.z - HALF_SIZE - LEAD)
