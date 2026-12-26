class_name UiFocus
## Gives every screen a selected button, so menus work with a gamepad or the keyboard alone.
##
## The selection is only drawn for players who use it: with a mouse or a finger it stays hidden
## until the first key or gamepad press.

const STICK_MOVED := 0.5

static var _uses_pointer := Input.get_connected_joypads().is_empty()

## Fed with every input event by ui.gd.
static func watch(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		_uses_pointer = true
	elif event is InputEventKey or event is InputEventJoypadButton:
		_uses_pointer = false
	elif event is InputEventJoypadMotion and absf(event.axis_value) > STICK_MOVED:
		_uses_pointer = false

static func grab(control: Control) -> void:
	control.grab_focus(_uses_pointer)
