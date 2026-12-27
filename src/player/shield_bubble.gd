class_name ShieldBubble
extends Node3D
## The shield seen around the player: closes, flickers when it is about to run out, and either
## shatters on an obstacle or fades away.
##
## Only looks. Whether the player is protected is up to Player.shield.

const APPEAR_TIME := 0.45
const SHATTER_TIME := 0.75
const FADE_TIME := 0.6
const WARNING_TIME := 2.0  # flickers for this long before it runs out

@onready var _panels: MeshInstance3D = $Model/Bubble
@onready var _flash: MeshInstance3D = $Flash
@onready var _material: ShaderMaterial = _panels.material_override
@onready var _flash_material: ShaderMaterial = _flash.material_override

var _effect: TimedEffect
var _tween: Tween

func _ready() -> void:
	hide()
	set_process(false)

## Closes around the player and stays until shatter() or fade_out().
func raise(effect: TimedEffect) -> void:
	_effect = effect
	_restart()
	_flash.hide()
	set_process(true)
	_animate(_material, &"appear", APPEAR_TIME)

## Bursts from `point` in the world.
func shatter(point: Vector3) -> void:
	_restart()
	var direction := point - global_position
	_material.set_shader_parameter(&"hit", direction.normalized() if direction else Vector3.FORWARD)
	_material.set_shader_parameter(&"appear", 1.0)
	_flash.show()
	_animate(_material, &"shatter", SHATTER_TIME)
	_animate(_flash_material, &"progress", SHATTER_TIME)
	_tween.chain().tween_callback(hide)

func fade_out() -> void:
	_restart()
	_material.set_shader_parameter(&"appear", 1.0)
	_flash.hide()
	_animate(_material, &"fade", FADE_TIME)
	_tween.chain().tween_callback(hide)

func _process(_delta: float) -> void:
	var warning := clampf(1.0 - _effect.time_left / WARNING_TIME, 0.0, 1.0)
	_material.set_shader_parameter(&"warning", minf(warning * 4.0, 1.0))

func _restart() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	set_process(false)
	for amount: StringName in [&"appear", &"shatter", &"fade", &"warning"]:
		_material.set_shader_parameter(amount, 0.0)
	show()

func _animate(material: ShaderMaterial, amount: StringName, time: float) -> void:
	_tween.tween_method(func(value: float) -> void: material.set_shader_parameter(amount, value), 0.0, 1.0, time)
