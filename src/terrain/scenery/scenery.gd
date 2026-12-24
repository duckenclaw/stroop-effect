class_name Scenery
extends Node3D
## Shapes floating beside the track, for depth and a sense of speed.
##
## A fixed pool, built once: each shape slides past with the terrain and wraps to the far end, so
## nothing is created or freed during a run. Scroll speed is zero whenever the terrain is stopped,
## so losing freezes the scenery without any wiring.
##
## Pickups are round too. Scenery stays apart from them by being large, dull and well off the track.

const NEAR_Z := 30.0    # behind the camera; the menu camera looks back this way
const FAR_Z := -130.0   # where the haze is complete
const GROW_DISTANCE := 25.0  # shapes grow in over this stretch instead of popping up
const CLEARANCE := 8.0  # nothing comes closer to the center of the track than this

@export var count: int = 30
@export var layout_seed: int = 11
@export var materials: Array[ShaderMaterial] = []
@export var bob_height: float = 0.35
@export var bob_speed: float = 0.5

var _shapes: Array[Node3D] = []
var _depths: PackedFloat32Array = []
var _heights: PackedFloat32Array = []
var _time := 0.0
# Its own generator, so the layout never disturbs the global one that gameplay draws from.
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = layout_seed
	for i in count:
		_add_shape(i)
	_place(0.0)


func _process(delta: float) -> void:
	_time += delta
	_place(Game.scroll_speed() * delta)


func _place(scrolled: float) -> void:
	for i in _shapes.size():
		var shape := _shapes[i]
		shape.position.z += scrolled * _depths[i]
		if shape.position.z > NEAR_Z:
			shape.position.z -= NEAR_Z - FAR_Z
		shape.position.y = _heights[i] + sin(_time * bob_speed + i * 1.7) * bob_height
		var grown := smoothstep(FAR_Z, FAR_Z + GROW_DISTANCE, shape.position.z)
		shape.scale = Vector3.ONE * maxf(grown, 0.01)


func _add_shape(index: int) -> void:
	var shape := Node3D.new()
	var material: ShaderMaterial = materials[_rng.randi() % materials.size()] if materials else null
	var radius: float
	match index % 3:
		0: radius = _build_stack(shape, material)
		1: radius = _build_pebbles(shape, material)
		_: radius = _build_arch(shape, material)
	add_child(shape)

	# Alternate sides and spread evenly along z, so the pool never bunches up.
	var side := -1.0 if index % 2 == 0 else 1.0
	var away := _rng.randf()
	shape.position.x = side * (CLEARANCE + radius + away * away * 30.0)
	shape.position.z = lerpf(FAR_Z, NEAR_Z, (index + _rng.randf()) / count)
	_shapes.append(shape)
	_heights.append(_rng.randf_range(-9.0, -1.0) - away * 6.0)
	_depths.append(lerpf(1.0, 0.45, away))  # further away, slower


## Rounded slabs piled up like balanced stones, each smaller than the one below. Returns the radius.
func _build_stack(shape: Node3D, material: Material) -> float:
	var radius := _rng.randf_range(1.8, 3.6)
	var slab := radius
	var y := 0.0
	for i in 3:
		var height := slab * _rng.randf_range(0.6, 0.8)
		var lean := Vector3(_rng.randf_range(-0.2, 0.2), 0.0, _rng.randf_range(-0.2, 0.2)) * slab
		_add_ball(shape, material, lean + Vector3.UP * y, slab, height)
		y += height * 0.75
		slab *= _rng.randf_range(0.55, 0.75)
	return radius


## A trail of pebbles, shrinking as it drifts upward to one side. Returns the reach to that side.
func _build_pebbles(shape: Node3D, material: Material) -> float:
	var size := _rng.randf_range(0.8, 1.5)
	var side := -1.0 if _rng.randf() < 0.5 else 1.0
	_add_ball(shape, material, Vector3.ZERO, size, size * 1.3)
	_add_ball(shape, material, Vector3(side * 1.6, 0.35, -0.5) * size, size * 0.5, size * 0.75)
	_add_ball(shape, material, Vector3(side * 2.4, 0.9, 0.3) * size, size * 0.28, size * 0.45)
	return size * 2.7


func _build_arch(shape: Node3D, material: Material) -> float:
	var radius := _rng.randf_range(2.2, 4.0)
	var ring := TorusMesh.new()
	ring.inner_radius = radius * 0.62
	ring.outer_radius = radius
	ring.rings = 32
	ring.ring_segments = 14
	var mesh := _add_mesh(shape, ring, material, Vector3.ZERO)
	mesh.rotation_degrees = Vector3(90.0, _rng.randf_range(-40.0, 40.0), 0.0)
	return radius


func _add_ball(shape: Node3D, material: Material, at: Vector3, radius: float, height: float) -> void:
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = height
	ball.radial_segments = 28
	ball.rings = 14
	_add_mesh(shape, ball, material, at)


func _add_mesh(shape: Node3D, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	shape.add_child(instance)
	return instance
