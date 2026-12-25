class_name WorldTint
extends Node
## Fades the sky, haze, track and scenery into the player's false color.
##
## Only the hue changes: every color keeps its own lightness, so the world stays dark and dull behind
## the obstacles. A little of the dusk palette stays too, or everything would be a single color.

const FADE_TIME := 1.2
const STRENGTH := 0.85
## Obstacles own the vivid colors. This keeps the world well below them.
const MAX_SATURATION := 0.6
const MIN_SATURATION := 0.3

const SKY_COLORS: Array[StringName] = [
	&"zenith_color", &"upper_color", &"horizon_color", &"lower_color", &"abyss_color", &"band_light", &"band_dark",
]
const TRACK_COLORS: Array[StringName] = [&"base_color", &"stripe_color", &"lane_color", &"edge_color", &"sheen_color"]
const TOON_COLORS: Array[StringName] = [&"base_color"]
## The haze is the color of the horizon, so the track fades into the sky.
const HAZE_COLOR := &"horizon_color"

@export var environment: Environment
@export var track: ShaderMaterial
@export var scenery: Array[ShaderMaterial] = []

## Untinted colors by material. Kept across restarts, because the materials are shared resources that
## still wear the last run's tint after a scene reload.
static var _palette: Dictionary = {}

var _tint := Color.TRANSPARENT
var _fade: Tween

func _ready() -> void:
	_remember(environment.sky.sky_material, SKY_COLORS)
	_remember(track, TRACK_COLORS)
	for material in scenery:
		_remember(material.next_pass, TOON_COLORS)

func _remember(material: ShaderMaterial, names: Array[StringName]) -> void:
	if _palette.has(material):
		return
	var colors := {}
	for color_name in names:
		# Set in the material files: shader defaults read back as null here.
		colors[color_name] = material.get_shader_parameter(color_name)
	_palette[material] = colors

func _on_player_tint_changed(tint: Color) -> void:
	if _fade:
		_fade.kill()
	if _tint == Color.TRANSPARENT:
		_apply(tint)  # a run starts in its color
		return
	_fade = create_tween()
	_fade.tween_method(_apply, _tint, tint, FADE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _apply(tint: Color) -> void:
	_tint = tint
	for material: ShaderMaterial in _palette:
		var colors: Dictionary = _palette[material]
		for color_name: StringName in colors:
			var color := _tinted(colors[color_name], tint)
			material.set_shader_parameter(color_name, color)
			if color_name == HAZE_COLOR:
				environment.fog_light_color = color

func _tinted(color: Color, tint: Color) -> Color:
	var saturation := clampf(color.ok_hsl_s, MIN_SATURATION, MAX_SATURATION)
	return color.lerp(Color.from_ok_hsl(tint.ok_hsl_h, saturation, color.ok_hsl_l), STRENGTH)
