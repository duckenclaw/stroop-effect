extends Control

signal resume()
signal restart()
signal menu()

func _on_resume_button_pressed():
	resume.emit()


func _on_restart_button_pressed():
	restart.emit()


func _on_menu_button_pressed() -> void:
	menu.emit()
