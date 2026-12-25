class_name Hud
extends Control
## The in-run heads-up display.
##
## Owns its own labels so callers ask for `set_points(...)` rather than reaching through node
## paths like "RunStatsContainer/ScoreContainer/ValueLabel" from outside the scene.

@onready var _color_container: Control = $ColorContainer
@onready var _color_label: Label = $ColorContainer/Color
@onready var _run_stats: Control = $RunStatsContainer
@onready var _points_label: Label = $RunStatsContainer/ScoreContainer/ValueLabel
@onready var _modifier_label: Label = $RunStatsContainer/ScoreContainer/ModifierLabel
@onready var _distance_label: Label = $RunStatsContainer/DistanceContainer/ValueLabel
@onready var _modifiers_container: VBoxContainer = $ModifiersContainer
## Keyboard players pause with Esc; touch players have no Esc, so they get a button instead.
@onready var pause_button: Button = $PauseButton

signal pause_requested

const NARROW_WIDTH := 800.0
const NARROW_ROW_HEIGHT := 100.0
const MODIFIERS_TOP := 100.0
const SHORT_HEIGHT := 500.0
const SMALL_CHIP_SCALE := 0.75
## Room for a six-digit score with its multiplier, and for what sits beside it.
const STATS_WIDTH := 330.0
const PAUSE_WIDTH := 96.0
const COLOR_HALF_WIDTH := 76.0

func _ready() -> void:
	pause_button.visible = DisplayServer.is_touchscreen_available()
	resized.connect(_fit_width)
	_fit_width()

## Too narrow for one row (a phone held upright): the color word moves below the score, and the
## power-up chips below that. A wide screen has no height to spare, so there the score shrinks instead.
func _fit_width() -> void:
	var narrow := size.x < NARROW_WIDTH and size.y > size.x
	var drop := NARROW_ROW_HEIGHT if narrow else 0.0
	_color_container.position.y = drop
	_modifiers_container.position.y = MODIFIERS_TOP + drop
	# Smaller too, so they stay off the track and the horizon, where new obstacles appear.
	var small := narrow or size.y < SHORT_HEIGHT
	_modifiers_container.pivot_offset = Vector2(_modifiers_container.size.x, 0.0)
	_modifiers_container.scale = Vector2.ONE * (SMALL_CHIP_SCALE if small else 1.0)
	var stats_room := size.x - PAUSE_WIDTH if narrow else size.x / 2.0 - COLOR_HALF_WIDTH
	_run_stats.scale = Vector2.ONE * clampf(stats_room / STATS_WIDTH, 0.5, 1.0)

## Last whole-metre value written, so a per-frame distance update does not rebuild an identical
## string 60 times a second.
var _shown_distance := -1

## What the results panel reads when the run ends.
var points_text: String:
	get: return _points_label.text
var distance_text: String:
	get: return _distance_label.text

func set_points(total: float, modifier: float) -> void:
	_points_label.text = str(int(total))
	_modifier_label.visible = modifier > 1.0
	if _modifier_label.visible:
		_modifier_label.text = str(int(modifier))

func set_distance(metres: float) -> void:
	var whole := int(metres)
	if whole == _shown_distance:
		return
	_shown_distance = whole
	_distance_label.text = str(whole)

func set_color_word(color_name: String) -> void:
	_color_label.text = color_name

func add_modifier_chip(chip: Control) -> void:
	_modifiers_container.add_child(chip)

func _on_pause_button_pressed() -> void:
	pause_requested.emit()
