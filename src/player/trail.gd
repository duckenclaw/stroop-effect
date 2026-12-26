class_name PlayerTrail
extends MeshInstance3D
## The speed streak that follows the player.
##
## Rebuilt from scratch every physics frame, facing the camera, along a short history of
## world-space points. The node is top_level (set in player.tscn) so it does not inherit the
## player's transform -- the points it draws are already in world space.

const ALPHA := 0.45  # a plain half-transparent streak, not additive
const POINT_COUNT := 28  # ~0.45s of history at 60Hz physics
const WIDTH := 0.22  # half-width at the head; tapers to 0 at the tail
const HEIGHT := 0.5  # anchored at the player mesh's centre, not its feet
const TWIN_GAP := 0.32  # from the middle of the cube to each of the two ribbons
const TWIN_WIDTH := 0.12
const PIXEL_SPACING := 3  # points from one square to the next
const PIXEL_SIZE := 0.2  # half the width of a square at the cube
const PIXEL_STEPS := 4.0  # sizes a square goes through on its way to the tail
const PIXEL_SCATTER := 0.22  # how far squares stray from the middle

enum Shape { STREAK, TWIN, PIXELS }

## Set by whatever the player wears; see cosmetics.gd.
var shape := Shape.STREAK

## The node the streak trails behind -- the player, whose transform this node deliberately ignores.
@onready var _target: Node3D = get_parent()

var _material: StandardMaterial3D
var _mesh: ImmediateMesh
var _points: Array[Vector3] = []
var _camera: Camera3D
## Points recorded so far. Gives every point a number that stays with it, so squares keep their place
## on the ground while the history moves on.
var _recorded := 0

func _ready() -> void:
	# Own the material so set_color() tints this trail rather than the shared sub-resource baked
	# into player.tscn.
	_material = material_override.duplicate()
	material_override = _material
	_mesh = ImmediateMesh.new()
	mesh = _mesh
	global_transform = Transform3D.IDENTITY

func set_tint(vivid: Color) -> void:
	_material.albedo_color = Color(vivid.r, vivid.g, vivid.b, ALPHA)

## Records one frame of history and redraws. Pumped by the player rather than run from this node's
## own _physics_process, so the trail stays frozen until the player's physics is enabled.
## `speed` is how fast the ground slides past, in m/s.
func advance(delta: float, speed := Game.scroll_speed()) -> void:
	# The player barely translates in world space -- the terrain scrolls past it instead. So
	# recorded points are pushed backwards at the scroll speed, which is what turns the history
	# into a streak trailing the player rather than a dot sitting under it.
	var drift := speed * delta
	for i in _points.size():
		var point := _points[i]
		point.z += drift
		_points[i] = point
	_recorded += 1
	_points.push_front(_target.global_position + Vector3(0, HEIGHT, 0))
	if _points.size() > POINT_COUNT:
		_points.resize(POINT_COUNT)
	_rebuild()

func clear() -> void:
	_points.clear()
	_mesh.clear_surfaces()

func _rebuild() -> void:
	_mesh.clear_surfaces()
	if _points.size() < 2:
		return
	match shape:
		Shape.STREAK:
			_add_ribbon(0.0, WIDTH)
		Shape.TWIN:
			_add_ribbon(-TWIN_GAP, TWIN_WIDTH)
			_add_ribbon(TWIN_GAP, TWIN_WIDTH)
		Shape.PIXELS:
			_add_pixels()

## `offset` moves the ribbon sideways on the track.
func _add_ribbon(offset: float, width: float) -> void:
	# Face the ribbon at the camera so it stays visible however the path curves.
	var camera_position := _camera_position()
	var last := _points.size() - 1

	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _points.size():
		var head_to_tail := float(i) / float(last)  # 0 at the player, 1 at the tail
		var point := _points[i] + Vector3(offset, 0, 0)
		var tangent := _points[maxi(i - 1, 0)] - _points[mini(i + 1, last)]
		if tangent.length_squared() < 0.000001:
			tangent = Vector3.FORWARD
		var to_camera := camera_position - point
		var side := tangent.normalized().cross(to_camera.normalized())
		if side.length_squared() < 0.000001:
			side = Vector3.RIGHT
		# Narrow to a point and fade out toward the tail.
		side = side.normalized() * width * (1.0 - head_to_tail)
		var fade := Color(1, 1, 1, 1.0 - head_to_tail)
		_mesh.surface_set_color(fade)
		_mesh.surface_add_vertex(point + side)
		_mesh.surface_set_color(fade)
		_mesh.surface_add_vertex(point - side)
	_mesh.surface_end()

## Squares facing the camera that shrink in steps, like the pixels of the interface.
func _add_pixels() -> void:
	_camera_position()  # finds the camera
	var facing := _camera.global_basis if _camera else Basis.IDENTITY
	var is_open := false
	for i in _points.size():
		var number := _recorded - i
		if number % PIXEL_SPACING != 0:
			continue
		var left := 1.0 - float(i) / float(POINT_COUNT)
		var stepped := ceilf(left * PIXEL_STEPS) / PIXEL_STEPS
		var scatter := Vector3(_random(number), _random(number + 7919), 0.0) * PIXEL_SCATTER
		var center := _points[i] + scatter
		var right := facing.x * PIXEL_SIZE * stepped
		var up := facing.y * PIXEL_SIZE * stepped
		if not is_open:
			is_open = true
			_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for corner: Vector3 in [-right - up, right - up, right + up, -right - up, right + up, -right + up]:
			_mesh.surface_set_color(Color(1, 1, 1, stepped))
			_mesh.surface_add_vertex(center + corner)
	if is_open:
		_mesh.surface_end()

## From -1 to 1, always the same for the same number.
static func _random(number: int) -> float:
	return fposmod(sin(number * 12.9898) * 43758.5453, 1.0) * 2.0 - 1.0

## Cached rather than looked up per frame; re-resolved if the camera is ever replaced.
func _camera_position() -> Vector3:
	if not is_instance_valid(_camera):
		_camera = get_viewport().get_camera_3d()
	if _camera:
		return _camera.global_position
	return _target.global_position + Vector3(0, 4, 4)
