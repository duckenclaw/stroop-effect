class_name Cosmetics
## Everything a player can wear: skins and shapes for the cube, and trails behind it.
##
## The one rule: a cosmetic changes pattern, finish or shape, never the hue. The cube and its trail
## have to show the false color, or the Stroop trick stops working. So every skin shader builds its
## look out of `base_color`, and every trail is drawn in the tint it is given.
##
## A shape only looks different. Every one fills the same box, so what the player touches never changes.

const SKIN := "skin"
const SHAPE := "shape"
const TRAIL := "trail"

## The meshes for the shapes, exported from Blender. Loaded when needed: a preload would break this
## script in a fresh copy of the project, where the model isn't imported yet.
const SHAPE_MODELS := "res://assets/models/player_shapes.glb"

## A skin without a shader is the plain toon look. A price of 0 means everybody has it.
## A shape without a mesh uses the model with its id in SHAPE_MODELS.
const ITEMS := {
	"plain": {"kind": SKIN, "name": "Plain", "price": 0},
	"hologram": {"kind": SKIN, "name": "Hologram", "price": 250, "shader": preload("res://assets/resources/shaders/skin_hologram.gdshader")},
	"magma": {"kind": SKIN, "name": "Magma", "price": 600, "shader": preload("res://assets/resources/shaders/skin_magma.gdshader")},
	"cube": {"kind": SHAPE, "name": "Cube", "price": 0, "mesh": preload("res://assets/models/smooth_cube.res")},
	"rounded": {"kind": SHAPE, "name": "Rounded", "price": 200},
	"barrel": {"kind": SHAPE, "name": "Barrel", "price": 350},
	"ball": {"kind": SHAPE, "name": "Ball", "price": 500},
	"streak": {"kind": TRAIL, "name": "Streak", "price": 0, "ribbon": PlayerTrail.Shape.STREAK},
	"twin": {"kind": TRAIL, "name": "Twin", "price": 150, "ribbon": PlayerTrail.Shape.TWIN},
	"pixels": {"kind": TRAIL, "name": "Pixels", "price": 400, "ribbon": PlayerTrail.Shape.PIXELS},
}
const DEFAULTS := {SKIN: "plain", SHAPE: "cube", TRAIL: "streak"}

static var _skin_cache: Dictionary = {}
static var _shape_cache: Dictionary[String, Mesh] = {}

static func of_kind(kind: String) -> Array[String]:
	var ids: Array[String] = []
	for id: String in ITEMS:
		if ITEMS[id].kind == kind:
			ids.append(id)
	return ids

## The cube's material for a skin in one of the game's colors: the usual ink outline, with the
## skin's shader inside it.
static func skin_material(id: String, color_name: String) -> ShaderMaterial:
	var plain := ColorUtil.material_for(color_name)
	if not ITEMS[id].has("shader"):
		return plain
	var key := "%s/%s" % [id, color_name]
	if not _skin_cache.has(key):
		var body := ShaderMaterial.new()
		body.shader = ITEMS[id].shader
		body.set_shader_parameter(&"base_color", ColorUtil.TINTS[color_name])
		var outlined: ShaderMaterial = plain.duplicate()
		outlined.next_pass = body
		_skin_cache[key] = outlined
	return _skin_cache[key]

static func shape_mesh(id: String) -> Mesh:
	if ITEMS[id].has("mesh"):
		return ITEMS[id].mesh
	if not _shape_cache.has(id):
		var models := (load(SHAPE_MODELS) as PackedScene).instantiate()
		_shape_cache[id] = (models.get_node(id) as MeshInstance3D).mesh
		models.free()
	return _shape_cache[id]

## One material per skin, for warmup.gd.
static func warmup_materials() -> Array[Material]:
	var materials: Array[Material] = []
	for id in of_kind(SKIN):
		materials.append(skin_material(id, ColorUtil.NAMES[0]))
	return materials
