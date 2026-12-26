class_name Obstacle
extends StaticBody3D

@onready var mesh: MeshInstance3D = $Mesh
@onready var top_collider: CollisionShape3D = $Collider
@onready var hitbox_collider: CollisionShape3D = $Hitbox/Collider

## Which color this obstacle currently is. Assigned by TerrainController at spawn and whenever
## a color-match effect repaints it; the player compares against this rather than re-deriving
## the name from the material's resource path on every collision.
var color_name := ""

## Set once it starts breaking; from then on nothing can touch it.
var is_destroyed := false

## Callers must have added this obstacle to the tree first, so @onready mesh is resolved.
func set_color(new_color: String) -> void:
	color_name = new_color
	mesh.material_override = ColorUtil.material_for(new_color)

## The box the player can touch: the hitbox, plus the solid top the player stands on. Only the top's
## height counts, because it also sticks out a little in front and behind.
func bounds() -> AABB:
	var box := _box(hitbox_collider)
	var top := _box(top_collider)
	var center := box.get_center()
	return box.expand(Vector3(center.x, top.end.y, center.z)).expand(Vector3(center.x, top.position.y, center.z))

func _box(collider: CollisionShape3D) -> AABB:
	var size: Vector3 = collider.shape.size
	return collider.global_transform * AABB(-size / 2.0, size)

## Breaks the obstacle with one of the destruction effects in Cosmetics, starting at `point` in the
## world. Nothing can touch it from then on, and it frees itself when the effect is over.
func destroy(effect: String, point: Vector3) -> void:
	if is_destroyed:
		return
	is_destroyed = true
	hitbox_collider.queue_free()
	top_collider.queue_free()
	var animation := get_node_or_null(^"AnimationPlayer") as AnimationPlayer
	if animation:
		animation.pause()  # an obstacle that is falling apart no longer wanders around
	Destruction.play(effect, mesh, color_name, point).finished.connect(queue_free)
