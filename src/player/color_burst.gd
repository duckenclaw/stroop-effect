class_name ColorBurst
extends Node3D
## The glow explosion that accents a color change: a flash with rays, a ghost of the player's shape
## blowing outwards, sparks, a wave of the new color down the track and a glow at the screen edges.
##
## Everything is hidden while idle, so it costs nothing between pickups. It avoids lights on purpose:
## a light would make every nearby material build another shader mid-run, which freezes web builds.
## See warmup.gd, which prepares the shaders used here.

const FLASH_TIME := 0.55
const GHOST_TIME := 0.4
const WAVE_TIME := 0.8
const EDGE_TIME := 0.6
const GHOST_SCALE := 2.4
const GHOST_ALPHA := 0.7
const EDGE_STRENGTH := 0.55
const PUNCH_SCALE := 1.35
const WAVE_HEIGHT := 0.04  # just above the ground, whatever height the player is at

@onready var _flash: MeshInstance3D = $Flash
@onready var _ghost: MeshInstance3D = $Ghost
@onready var _wave: MeshInstance3D = $Wave
@onready var _sparks: CPUParticles3D = $Sparks
@onready var _edges: ColorRect = $Screen/Edges

@onready var _flash_material: ShaderMaterial = _flash.material_override
@onready var _ghost_material: StandardMaterial3D = _ghost.material_override
@onready var _wave_material: ShaderMaterial = _wave.material_override
@onready var _edge_material: ShaderMaterial = _edges.material

var _tween: Tween
var _wave_origin := Vector2.ZERO

func _ready() -> void:
	_set_shown(false)
	set_process(false)

## `body` is the player's mesh, which gets a short scale punch.
func play(vivid: Color, body: MeshInstance3D) -> void:
	if _tween:
		_tween.kill()
	for material: ShaderMaterial in [_flash_material, _wave_material, _edge_material]:
		material.set_shader_parameter(&"tint", vivid)
	_ghost_material.albedo_color = Color(vivid, GHOST_ALPHA)
	_sparks.color = vivid.lerp(Color.WHITE, 0.25)

	_wave_origin = Vector2(global_position.x, global_position.z)
	_wave.global_position = Vector3(0.0, WAVE_HEIGHT, _wave.global_position.z)
	_ghost.mesh = body.mesh
	_ghost.scale = Vector3.ONE
	body.scale = Vector3.ONE * PUNCH_SCALE
	_set_shown(true)
	set_process(true)
	_sparks.restart()

	_tween = create_tween().set_parallel()
	_tween.tween_method(_set_progress.bind(_flash_material), 0.0, 1.0, FLASH_TIME)
	_tween.tween_method(_set_progress.bind(_wave_material), 0.0, 1.0, WAVE_TIME)
	_tween.tween_method(_set_edge_strength, EDGE_STRENGTH, 0.0, EDGE_TIME)
	_tween.tween_property(_ghost, "scale", Vector3.ONE * GHOST_SCALE, GHOST_TIME) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_ghost_material, "albedo_color:a", 0.0, GHOST_TIME)
	_tween.tween_property(body, "scale", Vector3.ONE, FLASH_TIME) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tween.chain().tween_callback(_finish)

## The wave belongs to the ground, so its center scrolls away with it.
func _process(delta: float) -> void:
	_wave_origin.y += Game.scroll_speed() * delta
	_wave_material.set_shader_parameter(&"origin", _wave_origin)

func _finish() -> void:
	_set_shown(false)
	set_process(false)

func _set_shown(value: bool) -> void:
	for item in [_flash, _ghost, _wave, _edges]:
		item.visible = value

func _set_progress(value: float, material: ShaderMaterial) -> void:
	material.set_shader_parameter(&"progress", value)

func _set_edge_strength(value: float) -> void:
	_edge_material.set_shader_parameter(&"strength", value)
