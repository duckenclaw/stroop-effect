class_name ObstacleSensor
extends Area3D
## Decides what touching an obstacle means: taken, blocked from the side, or a fatal collision.
##
## An obstacle's solid top is as wide as its hitbox, so a cube sliding in from the side is stopped at
## its edge before their hitboxes ever overlap. The area only finds what is nearby; the decision
## compares the two boxes, which also tells a side touch from an onward one.

enum Contact {
	NONE,
	TAKE,  ## The right color: smash it.
	BLOCK,  ## The wrong color, touched from the side: back to the free track.
	CRASH,  ## The wrong color, head-on.
}

## The cube, relative to the player's feet. It reaches ahead of itself so that a hit registers before
## the obstacle's solid top starts pushing the cube back.
const BODY := AABB(Vector3(-0.5, 0.1, -0.725), Vector3(1.0, 0.8, 1.25))
## Head-on, only this height is fatal, so clipping an edge with the bottom of the cube is forgiven.
const CRASH_BOTTOM := 0.375
const CRASH_TOP := 0.625
## While changing track, the right color is taken from this far away: sideways, then ahead and behind.
const TAKE_REACH_SIDE := 0.3
const TAKE_REACH_LENGTH := 0.35
## Just enough to notice an obstacle that stops the cube without overlapping it.
const TOUCH := 0.05
## Moving in with less than this much of the cube in front of the obstacle still counts as sideways.
const SIDEWAYS_OVERLAP := 0.5
## Moving out of an obstacle's way, this much of the cube may still clip it.
const GRAZE_OVERLAP := 0.25
## A slam hits anything under the cube, or this close to it.
const SLAM_REACH := 0.2
const SLAM_HEIGHT := 0.35

## Obstacles close enough to matter.
func nearby() -> Array[Obstacle]:
	var found: Array[Obstacle] = []
	for area in get_overlapping_areas():
		var obstacle := area.get_parent() as Obstacle
		if obstacle and not obstacle.is_destroyed:
			found.append(obstacle)
	return found

## `heading` is the direction of the current track change: -1 left, 1 right, 0 when on a track.
func contact_with(obstacle: Obstacle, player_color: String, heading: int) -> Contact:
	var target := obstacle.bounds()
	var body := _placed(BODY)
	if obstacle.color_name == player_color:
		if heading != 0:
			body = _widened(body, TAKE_REACH_SIDE, TAKE_REACH_LENGTH)
		return Contact.TAKE if body.intersects(target) else Contact.NONE

	var touch := _widened(body, TOUCH, 0.0).intersection(target)
	if not touch.has_volume():
		return Contact.NONE
	var overlap := touch.size.x - TOUCH
	var toward := int(signf(target.get_center().x - global_position.x))
	if heading != 0 and heading != toward:
		# On the way out. The obstacle can still catch most of the cube, but not a corner of it.
		if overlap < GRAZE_OVERLAP:
			return Contact.NONE
	elif overlap < (SIDEWAYS_OVERLAP if heading != 0 else touch.size.z):
		return Contact.BLOCK

	var feet := global_position.y
	var fatal := feet + CRASH_BOTTOM < target.end.y and feet + CRASH_TOP > target.position.y
	return Contact.CRASH if fatal and overlap > 0.0 else Contact.NONE

## Everything the bottom of the cube lands on.
func under_feet() -> Array[Obstacle]:
	var feet := _widened(_placed(BODY), SLAM_REACH, SLAM_REACH)
	return nearby().filter(func(obstacle: Obstacle) -> bool:
		var target := obstacle.bounds()
		var over: bool = feet.position.x < target.end.x and feet.end.x > target.position.x \
				and feet.position.z < target.end.z and feet.end.z > target.position.z
		return over and absf(target.end.y - global_position.y) < SLAM_HEIGHT)

func _placed(box: AABB) -> AABB:
	return AABB(box.position + global_position, box.size)

func _widened(box: AABB, side: float, length: float) -> AABB:
	return AABB(box.position - Vector3(side, 0.0, length), box.size + Vector3(side, 0.0, length) * 2.0)
