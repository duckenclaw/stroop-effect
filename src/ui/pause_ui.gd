extends Control

signal resume()
signal restart()
signal menu()

@onready var _resume_button: Button = $Buttons/ResumeButton

func _ready() -> void:
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			UiFocus.grab(_resume_button))

func _on_resume_button_pressed():
	resume.emit()


func _on_restart_button_pressed():
	restart.emit()


func _on_menu_button_pressed() -> void:
	menu.emit()
