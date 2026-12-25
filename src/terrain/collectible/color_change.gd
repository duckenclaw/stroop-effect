class_name ColorChange
extends Area3D
## The pickup that changes the player's color. It runs through the rainbow, because the new color is a
## surprise; with easier colors it shows the color it gives.

## Seconds for one trip through the colors.
const CYCLE_TIME := 2.0
## Cel shading washes out at full brightness.
const BRIGHTNESS := 0.85

## What it gives with easier colors.
var color_name := ColorUtil.random_name()

@onready var _mesh: MeshInstance3D = $Mesh

var _cycle_material: ShaderMaterial
var _position := randf()

func _ready() -> void:
	# Its own copy: the shipped material is shared with the other pickups.
	_cycle_material = _mesh.material_override.duplicate()
	_cycle_material.next_pass = _cycle_material.next_pass.duplicate()
	Settings.easier_colors_changed.connect(_update_look)
	_update_look()

func _update_look() -> void:
	set_process(not Settings.easier_colors)
	_mesh.material_override = ColorUtil.material_for(color_name) if Settings.easier_colors else _cycle_material
	_process(0.0)

func _process(delta: float) -> void:
	_position = fmod(_position + delta / CYCLE_TIME, 1.0)
	_cycle_material.next_pass.set_shader_parameter(&"base_color", Color(ColorUtil.rainbow(_position) * BRIGHTNESS, 1.0))
