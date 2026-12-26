extends Node3D
## Draws every effect once while the menu loads, so none of them freezes the game mid-run.
##
## A shader is only built when something first uses it, which takes a web build around a tenth of a
## second on a fast computer and longer on a phone. This node sits in front of the menu camera,
## shrunk far below a pixel, shows each effect for a few frames and removes itself.
##
## Anything with a new shader or particle effect that first appears mid-run belongs in `scenes`.

const FRAMES := 4
const DOT := 0.0005

## Every mesh, particle emitter and shaded screen overlay in these scenes is drawn.
@export var scenes: Array[PackedScene] = []
## For materials that only get assigned from code.
@export var materials: Array[Material] = []

func _ready() -> void:
	scale = Vector3.ONE * DOT
	for scene in scenes:
		# Never added to the tree, so none of its scripts run.
		var instance := scene.instantiate()
		for node in _drawables(instance):
			_show(node)
		instance.free()
	for material in materials + Cosmetics.warmup_materials():
		var sample := MeshInstance3D.new()
		sample.mesh = BoxMesh.new()
		sample.material_override = material
		add_child(sample)
	for _i in FRAMES:
		await get_tree().process_frame
	queue_free()

func _drawables(root: Node) -> Array[Node]:
	var found: Array[Node] = []
	for node in [root] + root.find_children("*", "", true, false):
		if node is MeshInstance3D or node is CPUParticles3D or (node is ColorRect and node.material):
			found.append(node)
	return found

func _show(source: Node) -> void:
	var node := source.duplicate(0)  # without scripts, signals or groups
	for child in node.get_children():
		child.free()
	if node is ColorRect:
		add_child(node)
		# Its anchors have no parent to fill here, and a zero-sized rectangle would not be drawn.
		node.set_anchors_preset(Control.PRESET_TOP_LEFT)
		node.size = Vector2.ONE * 4.0
		return
	node.top_level = false
	node.transform = Transform3D.IDENTITY
	if node is CPUParticles3D:
		node.local_coords = true
		node.one_shot = false
		node.emitting = true
	elif node.mesh == null:
		node.mesh = _ribbon()  # the player's trail builds its mesh from code
	add_child(node)

func _ribbon() -> ImmediateMesh:
	var ribbon := ImmediateMesh.new()
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for point in [Vector3.ZERO, Vector3.RIGHT, Vector3.UP]:
		ribbon.surface_set_color(Color.WHITE)
		ribbon.surface_add_vertex(point)
	ribbon.surface_end()
	return ribbon
