class_name Hud
extends Control
## The in-run heads-up display.
##
## Owns its own labels so callers ask for `set_points(...)` rather than reaching through node
## paths like "RunStatsContainer/ScoreContainer/ValueLabel" from outside the scene.

@onready var _color_container: Control = $ColorContainer
@onready var _color_label: Label = $ColorContainer/Color
@onready var _run_stats: Control = $RunStatsContainer
@onready var _points_label: Label = $RunStatsContainer/Rows/ScoreRow/ValueLabel
@onready var _modifier_badge: PanelContainer = $RunStatsContainer/Rows/ScoreRow/ModifierBadge
@onready var _modifier_label: Label = $RunStatsContainer/Rows/ScoreRow/ModifierBadge/Label
@onready var _streak_bar: PixelBar = $RunStatsContainer/Rows/StreakBar
@onready var _stage_label: Label = $RunStatsContainer/Rows/DistanceRow/NameLabel
@onready var _distance_label: Label = $RunStatsContainer/Rows/DistanceRow/ValueLabel
@onready var _stage_bar: PixelBar = $RunStatsContainer/Rows/StageBar
@onready var _modifiers_container: VBoxContainer = $ModifiersContainer
## Keyboard players pause with Esc; touch players have no Esc, so they get a button instead.
@onready var pause_button: Button = $PauseButton

signal pause_requested

const NARROW_WIDTH := 800.0
const NARROW_ROW_GAP := 16.0
const MODIFIERS_TOP := 100.0
const SHORT_HEIGHT := 500.0
const SMALL_CHIP_SCALE := 0.75
## What sits beside the score panel.
const PAUSE_WIDTH := 96.0
const COLOR_HALF_WIDTH := 86.0

## One color per multiplier, warmer as it grows. None of them is an obstacle color.
const MODIFIER_COLORS: Array[Color] = [
	Color(0.55, 0.55, 0.6),
	Color(1.0, 0.88, 0.25),
	Color(1.0, 0.62, 0.15),
	Color(1.0, 0.5, 0.75),
	Color(0.85, 0.6, 1.0),
]
## Seconds for the word's trip through the rainbow, with easier colors.
const WORD_CYCLE_TIME := 3.0
const BADGE_POP := 1.5
const BADGE_POP_TIME := 0.25

func _ready() -> void:
	set_process(false)
	pause_button.visible = DisplayServer.is_touchscreen_available()
	resized.connect(_fit_width)
	_run_stats.minimum_size_changed.connect(_fit_width)
	_fit_width()

## Too narrow for one row (a phone held upright): the color word moves below the score, and the
## power-up chips below that. A wide screen has no height to spare, so there the score shrinks instead.
func _fit_width() -> void:
	var narrow := size.x < NARROW_WIDTH and size.y > size.x
	var stats_room := size.x - PAUSE_WIDTH if narrow else size.x / 2.0 - COLOR_HALF_WIDTH
	var stats_size := _run_stats.get_combined_minimum_size()
	_run_stats.scale = Vector2.ONE * clampf(stats_room / stats_size.x, 0.5, 1.0)
	var drop := stats_size.y * _run_stats.scale.y + NARROW_ROW_GAP if narrow else 0.0
	_color_container.position.y = drop
	_modifiers_container.position.y = MODIFIERS_TOP + drop
	# Smaller too, so they stay off the track and the horizon, where new obstacles appear.
	var small := narrow or size.y < SHORT_HEIGHT
	_modifiers_container.pivot_offset = Vector2(_modifiers_container.size.x, 0.0)
	_modifiers_container.scale = Vector2.ONE * (SMALL_CHIP_SCALE if small else 1.0)

## Last whole-metre value written, so a per-frame distance update does not rebuild an identical
## string 60 times a second.
var _shown_distance := -1
var _shown_modifier := 0
var _badge_pop: Tween
var _word_cycle := 0.0

## What the results panel reads when the run ends.
var points_text: String:
	get: return _points_label.text
var distance_text: String:
	get: return _distance_label.text

func set_points(total: float, modifier: float) -> void:
	_points_label.text = str(int(total))
	_set_modifier(int(modifier))

func _set_modifier(modifier: int) -> void:
	if modifier == _shown_modifier:
		return
	var grew := modifier > _shown_modifier and modifier > 1
	_shown_modifier = modifier
	var color := MODIFIER_COLORS[clampi(modifier, 1, MODIFIER_COLORS.size()) - 1]
	_modifier_label.text = "x%d" % modifier
	_modifier_badge.self_modulate = color
	_streak_bar.color = color
	if _badge_pop:
		_badge_pop.kill()
	_modifier_badge.scale = Vector2.ONE
	if grew:
		_modifier_badge.pivot_offset = _modifier_badge.size / 2.0
		_modifier_badge.scale = Vector2.ONE * BADGE_POP
		_badge_pop = create_tween()
		_badge_pop.tween_property(_modifier_badge, "scale", Vector2.ONE, BADGE_POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## How much time is left to keep the multiplier, from 1 to 0.
func set_streak(left: float) -> void:
	_streak_bar.set_ratio(left)

## The current stage and how far through it the player is, from 0 to 1.
func set_stage(stage: int, progress: float) -> void:
	_stage_label.text = "STAGE %d" % stage
	_stage_bar.set_ratio(progress)

func set_distance(metres: float) -> void:
	var whole := int(metres)
	if whole == _shown_distance:
		return
	_shown_distance = whole
	_distance_label.text = "%dm" % whole

func set_color_word(color_name: String) -> void:
	_color_label.text = color_name

## The word shows the player's false color, so what it says and how it looks always disagree.
func set_color_tint(tint: Color) -> void:
	set_process(false)
	_color_label.add_theme_color_override("font_color", tint)

## Lets the word run through the rainbow instead.
func cycle_color_tint() -> void:
	set_process(true)

func _process(delta: float) -> void:
	_word_cycle = fmod(_word_cycle + delta / WORD_CYCLE_TIME, 1.0)
	_color_label.add_theme_color_override("font_color", ColorUtil.rainbow(_word_cycle))

func add_modifier_chip(chip: Control) -> void:
	_modifiers_container.add_child(chip)

func _on_pause_button_pressed() -> void:
	pause_requested.emit()
