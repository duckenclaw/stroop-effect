class_name Destruction
extends Node
## Takes a block's mesh apart with one of the destruction effects in Cosmetics.
##
## An effect is a pair of shaders, one for the block and one for its outline, that turn `progress`
## from 0 to 1 into a picture; see assets/resources/shaders/destruction/. It can add:
## - `debris`: a shader for a cloud of small cubes that fill the block, all in one mesh
## - `halves`: the block is drawn twice, so that the shaders can move two parts of it
##
## Everything that differs between two blocks is a shader parameter of their meshes, so the materials
## are shared and any number of blocks can break at once.

signal finished

const PIXEL_SIZE := 0.27  # the same as in pixels.gdshaderinc
const CULL_MARGIN := 3.0  # parts fly out of the mesh's own box

static var _block_materials: Dictionary[String, ShaderMaterial] = {}
static var _debris_materials: Dictionary[String, ShaderMaterial] = {}
static var _debris_meshes: Dictionary[Vector3, ArrayMesh] = {}

var _meshes: Array[MeshInstance3D] = []
var _duration := 1.0
var _progress := 0.0

## Starts an effect on `mesh`, from `point` in the world. The effect moves along with the block.
static func play(id: String, mesh: MeshInstance3D, color_name: String, point: Vector3) -> Destruction:
	var effect: Dictionary = Cosmetics.ITEMS[id]
	var destruction := Destruction.new()
	# A faster track carries the block past the player sooner, so the effect has to keep up.
	destruction._duration = effect.time * minf(1.0, Game.FALLBACK_SCROLL_SPEED / maxf(Game.scroll_speed(), 0.01))

	mesh.material_override = block_material(id, color_name)
	destruction._meshes.append(mesh)
	if effect.get("halves", false):
		var other := mesh.duplicate() as MeshInstance3D
		mesh.add_sibling(other)
		destruction._meshes.append(other)
	# Rounded, so that blocks of nearly the same size share their cubes.
	var size := (Transform3D(mesh.global_transform.basis) * mesh.get_aabb()).size.snappedf(0.05)
	if effect.has("debris"):
		var debris := MeshInstance3D.new()
		debris.mesh = _debris_mesh(size)
		debris.material_override = debris_material(id, color_name)
		# A cube's face would flash white all at once; this keeps it to a glint.
		debris.set_instance_shader_parameter(&"highlight_roundness", 1.0)
		mesh.add_sibling(debris)
		debris.global_transform = Transform3D(Basis.IDENTITY, mesh.global_position)
		destruction._meshes.append(debris)

	var hit := point - mesh.global_position
	# On the block's surface at most: the player's own position is a little in front of it.
	hit = hit.clamp(-size / 2.0, size / 2.0)
	for i in destruction._meshes.size():
		var part := destruction._meshes[i]
		part.extra_cull_margin = CULL_MARGIN
		part.set_instance_shader_parameter(&"hit_point", hit)
		part.set_instance_shader_parameter(&"half_size", size / 2.0)
		part.set_instance_shader_parameter(&"reach", (hit.abs() + size / 2.0).length())
		part.set_instance_shader_parameter(&"side", 1.0 if i == 0 else -1.0)
		part.set_instance_shader_parameter(&"progress", 0.0)
	mesh.add_sibling(destruction)
	return destruction

func _process(delta: float) -> void:
	_progress = minf(_progress + delta / _duration, 1.0)
	for part in _meshes:
		part.set_instance_shader_parameter(&"progress", _progress)
	if _progress == 1.0:
		set_process(false)
		finished.emit()

## The usual look of a block in one of the game's colors, with the effect's shaders in place of the
## outline and the comic shading.
static func block_material(id: String, color_name: String) -> ShaderMaterial:
	var key := "%s/%s" % [id, color_name]
	if not _block_materials.has(key):
		var outline: ShaderMaterial = ColorUtil.material_for(color_name).duplicate()
		var body: ShaderMaterial = outline.next_pass.duplicate()
		outline.shader = Cosmetics.ITEMS[id].outline
		body.shader = Cosmetics.ITEMS[id].shader
		outline.next_pass = body
		_block_materials[key] = outline
	return _block_materials[key]

static func debris_material(id: String, color_name: String) -> ShaderMaterial:
	var key := "%s/%s" % [id, color_name]
	if not _debris_materials.has(key):
		var material: ShaderMaterial = ColorUtil.material_for(color_name).next_pass.duplicate()
		material.shader = Cosmetics.ITEMS[id].debris
		_debris_materials[key] = material
	return _debris_materials[key]

## One material per shader, for warmup.gd.
static func warmup_materials() -> Array[Material]:
	var materials: Array[Material] = []
	for id in Cosmetics.of_kind(Cosmetics.DESTRUCTION):
		materials.append(block_material(id, ColorUtil.NAMES[0]))
		if Cosmetics.ITEMS[id].has("debris"):
			materials.append(debris_material(id, ColorUtil.NAMES[0]))
	return materials

## Cubes that fill a box, without the ones nobody can see. Each vertex carries the middle of its cube
## in UV and UV2.x, which is how the shader tells the cubes apart.
static func _debris_mesh(size: Vector3) -> ArrayMesh:
	if _debris_meshes.has(size):
		return _debris_meshes[size]
	var counts := Vector3i((size / PIXEL_SIZE).round()).max(Vector3i.ONE)
	var cell := size / Vector3(counts)
	var cube := BoxMesh.new()
	cube.size = cell
	var source := cube.get_mesh_arrays()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var indices := PackedInt32Array()
	for x in counts.x:
		for y in counts.y:
			for z in counts.z:
				var at := Vector3i(x, y, z)
				if at.clamp(Vector3i.ONE, counts - Vector3i.ONE * 2) == at:
					continue
				var middle := (Vector3(at) + Vector3.ONE * 0.5) * cell - size / 2.0
				for index: int in source[Mesh.ARRAY_INDEX]:
					indices.append(vertices.size() + index)
				normals.append_array(source[Mesh.ARRAY_NORMAL])
				var first := vertices.size()
				for vertex: Vector3 in source[Mesh.ARRAY_VERTEX]:
					vertices.append(vertex + middle)
				for _i in vertices.size() - first:
					uvs.append(Vector2(middle.x, middle.y))
					uv2s.append(Vector2(middle.z, 0.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_debris_meshes[size] = mesh
	return mesh
