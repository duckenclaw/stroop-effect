class_name ColorCycle
extends Node
## Runs a mesh through the rainbow, for the pickup whose color is a surprise.

## Seconds for one trip through the colors.
const CYCLE_TIME := 2.0
const COLORS: Array[Color] = [Color.CYAN, Color.GREEN, Color.YELLOW, Color.RED, Color.MAGENTA, Color.BLUE]
## Cel shading washes out at full brightness.
const BRIGHTNESS := 0.85

@export var mesh: MeshInstance3D

var _toon: ShaderMaterial
var _position := randf()

func _ready() -> void:
	# Its own copy: the shipped material is shared with the other pickups.
	var material: ShaderMaterial = mesh.material_override.duplicate()
	_toon = material.next_pass.duplicate()
	material.next_pass = _toon
	mesh.material_override = material
	_process(0.0)

func _process(delta: float) -> void:
	_position = fmod(_position + delta / CYCLE_TIME, 1.0)
	var stop := _position * COLORS.size()
	var from := int(stop)
	var color := COLORS[from].lerp(COLORS[(from + 1) % COLORS.size()], stop - from)
	_toon.set_shader_parameter(&"base_color", Color(color * BRIGHTNESS, 1.0))
