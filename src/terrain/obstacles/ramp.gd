class_name Ramp
extends StaticBody3D
## A slope up to the height of a tall obstacle. It knows its surface, so the player can follow it
## exactly: at high speed the physics engine alone lets the cube sink into the slope.

const GROUP := &"ramp"
const WIDTH := 1.0
const LENGTH := 3.0
const HEIGHT := 2.0

func _ready() -> void:
	add_to_group(GROUP)

## Whether a box around `center` is above or inside the ramp, seen from above.
func is_under(center: Vector3, half_size: float) -> bool:
	return absf(center.x - global_position.x) < WIDTH / 2.0 + half_size \
			and absf(center.z - global_position.z) < LENGTH / 2.0 + half_size

## Height of the surface at `z`. Level with the ground before the ramp, and with its top after it.
func height_at(z: float) -> float:
	var climbed := clampf((global_position.z + LENGTH / 2.0 - z) / LENGTH, 0.0, 1.0)
	return global_position.y + climbed * HEIGHT
