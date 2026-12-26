extends Control
## Screen switching and run state. Everything it displays is owned by a child scene -- see hud.gd,
## lose_ui.gd and modifier_status.gd -- so this file routes rather than formats.

const MODIFIER_STATUS_SCENE := preload("res://src/ui/modifier_status.tscn")

## The screen the interface is designed for. Held upright, its sides swap.
const DESIGN_SIZE := Vector2(1600, 900)
## Phones shrink that design until its buttons are too small to tap, so touchscreens enlarge it.
const TOUCH_UI_SCALE := 1.6
## Never smaller than this per point of screen, so 16 px text stays readable in a small window and
## 64 px buttons stay big enough for a finger.
const MIN_UI_SCALE := 0.7
## Never so large that less than this fits on the screen; every layout needs that much room.
const MIN_LAYOUT_SIZE := 440.0
## Below this much room on the shorter side, margins shrink to leave it to the content.
const COMPACT_SIZE := 890.0
## Kept between the interface and a notch, rounded corner or system bar.
const SAFE_AREA_GAP := 8.0
## Turning a phone upside down moves the notch without changing the window's size, so look again.
const SAFE_AREA_CHECK_TIME := 0.5

@onready var margins: MarginContainer = $MarginContainer
@onready var hud: Hud = $MarginContainer/HUD
@onready var lose_ui: LoseUI = $MarginContainer/LoseUI
@onready var start_ui: Control = $MarginContainer/StartUI
@onready var pause_ui: Control = $MarginContainer/PauseUI
@onready var achievement_toast: AchievementToast = $MarginContainer/AchievementToast
@onready var touch_controls: TouchControls = $TouchControls
@onready var player: Player = Game.player
@onready var terrain_controller: TerrainController = Game.terrain

## Raised when a run begins. world.tscn routes it to the player, the camera and the music. A restart
## skips the menu, so there is nothing to fade or fly over from.
signal game_started(is_restart: bool)

## Survives the scene reload a restart does, so the menu only shows when the game is launched.
static var _is_restarting := false

var is_lost := false
var is_started := false
var _is_paid_out := false
var _safe_area := Rect2i()
var _is_compact := false

## TimedEffect -> its on-screen chip, so re-activating a running effect does not stack a second
## one. The chips free themselves when their effect expires.
var _chips: Dictionary = {}

func _ready():
	hud.set_points(0.0, 1.0)
	hud.visible = false
	hud.visibility_changed.connect(_place_toast)
	start_ui.visible = true
	touch_controls.exclusion_zones.append(hud.pause_button)
	get_window().size_changed.connect(_fit_to_screen)
	_fit_to_screen()
	if OS.has_feature("mobile"):
		_watch_safe_area()
	Input.joy_connection_changed.connect(_on_gamepad_changed)
	if _is_restarting:
		_is_restarting = false
		_start.call_deferred(true)  # once the rest of the scene is ready

## Sizes the interface for the window, whatever its resolution, shape and pixel density.
func _fit_to_screen() -> void:
	var window := get_window()
	var screen := Vector2(window.size)
	var design := DESIGN_SIZE if screen.x >= screen.y else Vector2(DESIGN_SIZE.y, DESIGN_SIZE.x)
	var fit := minf(screen.x / design.x, screen.y / design.y)
	var ui_scale := _ui_scale(screen, fit)
	# Setting either one can raise size_changed again, so only write real changes. The engine applies
	# `fit` by itself, and the factor comes on top.
	if window.content_scale_size != Vector2i(design):
		window.content_scale_size = Vector2i(design)
	if not is_equal_approx(window.content_scale_factor, ui_scale / fit):
		window.content_scale_factor = ui_scale / fit

	var compact := minf(screen.x, screen.y) / ui_scale < COMPACT_SIZE
	var across := 32.0 if compact else 60.0
	var along := 16.0 if compact else 40.0
	var insets := Vector4.ZERO
	if OS.has_feature("mobile"):
		_safe_area = DisplayServer.get_display_safe_area()
		insets = safe_insets(screen, _safe_area) / ui_scale
	_set_margin("left", across, insets.x)
	_set_margin("top", along, insets.y)
	_set_margin("right", across, insets.z)
	_set_margin("bottom", along, insets.w)
	start_ui.set_compact(compact)
	_is_compact = compact
	_place_toast()

func _place_toast() -> void:
	achievement_toast.place(hud.visible, _is_compact)

func _set_margin(side: String, margin: float, inset: float) -> void:
	var needed := inset + SAFE_AREA_GAP if inset > 0.0 else 0.0
	margins.add_theme_constant_override("margin_" + side, ceili(maxf(margin, needed)))

## What a notch or system bar covers on the left, top, right and bottom, in window pixels.
static func safe_insets(screen: Vector2, safe: Rect2i) -> Vector4:
	if not safe.has_area():
		return Vector4.ZERO
	var right := screen.x - safe.end.x
	var bottom := screen.y - safe.end.y
	return Vector4(safe.position.x, safe.position.y, right, bottom).max(Vector4.ZERO)

func _watch_safe_area() -> void:
	var timer := Timer.new()
	timer.wait_time = SAFE_AREA_CHECK_TIME
	timer.autostart = true
	timer.timeout.connect(func() -> void:
		if DisplayServer.get_display_safe_area() != _safe_area:
			_fit_to_screen())
	add_child(timer)

## Window pixels per interface pixel.
func _ui_scale(screen: Vector2, fit: float) -> float:
	var wanted := fit * (TOUCH_UI_SCALE if DisplayServer.is_touchscreen_available() else 1.0)
	# A phone packs two or three pixels into each point.
	var readable := MIN_UI_SCALE * DisplayServer.screen_get_scale(get_window().current_screen)
	var largest := minf(screen.x, screen.y) / MIN_LAYOUT_SIZE
	return minf(maxf(wanted, readable), largest)

func _process(_delta):
	# This node runs with process_mode = ALWAYS so its buttons stay clickable while the tree is
	# paused, which means the pause check has to be explicit here.
	if is_started and not is_lost and not get_tree().paused:
		hud.set_distance(terrain_controller.distance)
		hud.set_stage(terrain_controller.player_stage, terrain_controller.stage_progress())
		hud.set_streak(player.score.streak_left())

func _input(event: InputEvent) -> void:
	UiFocus.watch(event)

func _unhandled_input(event):
	# Handle restart key when game is lost. Physical keycode so it stays on the same physical key
	# regardless of layout.
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_R and is_lost:
		restart()
		return
	# Pause lives here rather than on the player: pausing the tree stops the player from
	# receiving input, so it could never unpause itself.
	if event.is_action_pressed("pause") and is_started and not is_lost:
		player.set_paused(not player.is_paused)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		if player.is_paused:
			player.set_paused(false)
		elif not is_started:
			start_ui.close_panel()
		get_viewport().set_input_as_handled()

## An empty battery shouldn't cost a run.
func _on_gamepad_changed(_device: int, connected: bool) -> void:
	if not connected and is_started and not is_lost:
		player.set_paused(true)

func _notification(what: int) -> void:
	match what:
		# A call, another app or another window. The player resumes when ready.
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if is_started and not is_lost:
				player.set_paused(true)
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_go_back()
		NOTIFICATION_WM_CLOSE_REQUEST:
			_pay_out()

## Android's back button or gesture: one step back from wherever the player is.
func _go_back() -> void:
	if is_lost:
		go_to_menu()
	elif is_started:
		player.set_paused(not player.is_paused)
	elif not start_ui.close_panel():
		get_tree().quit()

func restart():
	_is_restarting = true
	_leave_run()

func go_to_menu() -> void:
	_leave_run()

func _leave_run() -> void:
	_pay_out()
	get_tree().paused = false
	get_tree().reload_current_scene()

## Adds the run's score to the profile, once, also when the run is given up. True for a new best.
func _pay_out() -> bool:
	if not is_started or _is_paid_out:
		return false
	_is_paid_out = true
	return Profiles.finish_run(int(player.points))

func _on_start_ui_game_start_requested():
	_start(false)

func _start(is_restart: bool) -> void:
	is_started = true
	start_ui.visible = false
	hud.visible = true
	# world.tscn routes this to the player (which enables its own physics and announces
	# start_game) and to the camera's transition. Terrain begins as the camera moves.
	game_started.emit(is_restart)

func _on_restart_requested():
	restart()

func _on_hud_pause_requested():
	player.set_paused(true)

func _on_pause_ui_resume():
	player.set_paused(false)

func _on_player_points_changed(total: float, modifier: float):
	hud.set_points(total, modifier)
	Achievements.report_score(int(total))

## The gate into a stage is the end of the one before.
func _on_stage_changed(stage: int) -> void:
	Achievements.report_stage_end(stage - 1)

func _on_player_color_changed(color_name: String):
	hud.set_color_word(color_name)

func _on_player_tint_changed(tint: Color):
	if Settings.easier_colors:
		hud.cycle_color_tint()
	else:
		hud.set_color_tint(tint)

func _on_player_lose():
	is_lost = true
	hud.visible = false
	var is_new_best := _pay_out()
	lose_ui.show_results(hud.points_text, hud.distance_text, is_new_best)

func _on_player_pause():
	hud.visible = false
	pause_ui.visible = true

func _on_player_unpause():
	pause_ui.visible = false
	hud.visible = true

func _on_player_effect_started(effect: TimedEffect):
	if _chips.has(effect):
		return  # re-activating just extends the timer the existing chip already reads
	var chip: ModifierStatus = MODIFIER_STATUS_SCENE.instantiate()
	hud.add_modifier_chip(chip)
	chip.bind(effect)
	_chips[effect] = chip

func _on_player_effect_ended(effect: TimedEffect):
	_chips.erase(effect)  # the chip removes itself; this just frees the slot for a re-activation
