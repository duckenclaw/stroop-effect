class_name LoseUI
extends Control

signal restart()
signal menu()

const FOCUS_DELAY := 0.4

@onready var _points_label: Label = $ResultsContainer/ScoreContainer/Number
@onready var _best_name: Label = $ResultsContainer/BestContainer/Best
@onready var _best_label: Label = $ResultsContainer/BestContainer/Number
@onready var _balance_label: Label = $ResultsContainer/BalanceContainer/Number
@onready var _restart_button: Button = $Buttons/RestartButton
@onready var _distance_label: Label = $ResultsContainer/DistanceContainer/Number

## Fills in the results and reveals the panel. Called once when the run stops, rather than writing
## these labels every frame while they are hidden.
func show_results(points: String, distance: String, is_new_best: bool) -> void:
	_points_label.text = points
	_distance_label.text = distance
	_best_name.text = "New best! " if is_new_best else "Best: "
	_best_label.text = str(Profiles.active.best_score(Settings.easier_colors))
	_balance_label.text = str(Profiles.active.points)
	visible = true
	# Enter, Space or the gamepad restarts too, but not a jump pressed just as the run ended.
	await get_tree().create_timer(FOCUS_DELAY).timeout
	UiFocus.grab(_restart_button)

func _on_restart_button_pressed():
	restart.emit()

func _on_menu_button_pressed() -> void:
	menu.emit()
