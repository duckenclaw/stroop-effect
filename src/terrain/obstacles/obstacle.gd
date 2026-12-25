class_name Obstacle
extends StaticBody3D

const DISSOLVE_MATERIAL: ShaderMaterial = preload("res://assets/resources/materials/dissolve_material.tres")
const DISSOLVE_SPEED := 6.5
const START_RADIUS := 0.001
const BORDER_RADIUS := 10.0

@onready var mesh: MeshInstance3D = $Mesh
@onready var top_collider: CollisionShape3D = $Collider
@onready var hitbox_collider: CollisionShape3D = $Hitbox/Collider

## Which color this obstacle currently is. Assigned by TerrainController at spawn and whenever
## a color-match effect repaints it; the player compares against this rather than re-deriving
## the name from the material's resource path on every collision.
var color_name := ""

## Set once it starts dissolving; from then on nothing can touch it.
var is_destroyed: bool:
	get: return _dissolve_material != null

# Own copy of the dissolve material, created on demand. The preloaded resource is shared by every
# obstacle, so writing sphere_radius/sphere_position straight to it would make simultaneous
# dissolves (which color-clear triggers by design) fight over one set of parameters.
var _dissolve_material: ShaderMaterial
var _radius := START_RADIUS
var _dissolve_center := Vector3.ZERO  # relative to the obstacle, only used by dissolve_from_center()
var _dissolve_follows := false

func _ready() -> void:
	# Nothing to advance until start_dissolve() is called, and there are dozens of live obstacles.
	set_process(false)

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

func start_dissolve(collision_point: Vector3) -> void:
	if _dissolve_material:
		return  # already dissolving
	hitbox_collider.queue_free()
	top_collider.queue_free()
	_dissolve_material = DISSOLVE_MATERIAL.duplicate()
	_radius = START_RADIUS
	_dissolve_material.set("shader_parameter/sphere_radius", _radius)
	_dissolve_material.set("shader_parameter/sphere_position", collision_point)
	mesh.material_override = _dissolve_material
	set_process(true)

## Dissolves from the inside out, wherever the obstacle is. The hole moves along with it: one that
## stays put is left behind as the obstacle scrolls on, and nothing seems to happen.
func dissolve_from_center() -> void:
	if _dissolve_material:
		return
	var center := bounds().get_center()
	_dissolve_center = center - global_position
	_dissolve_follows = true
	start_dissolve(center)

func _process(delta: float) -> void:
	_radius += DISSOLVE_SPEED * delta
	if _dissolve_follows:
		_dissolve_material.set("shader_parameter/sphere_position", global_position + _dissolve_center)
	_dissolve_material.set("shader_parameter/sphere_radius", _radius)
	if _radius > BORDER_RADIUS:
		queue_free()
