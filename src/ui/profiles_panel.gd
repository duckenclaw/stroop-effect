class_name ProfilesPanel
extends PanelContainer
## Picks who is playing, and renames or deletes the active profile.

signal closed

const ACTIVE_COLOR := Color(1.0, 0.88, 0.25)

@onready var _slots: GridContainer = $MarginContainer/Rows/Slots
@onready var _name_edit: LineEdit = $MarginContainer/Rows/Edit/NameEdit
@onready var _delete_button: Button = $MarginContainer/Rows/Edit/DeleteButton

## Deleting takes a second press.
var _is_delete_armed := false

func _ready() -> void:
	_name_edit.max_length = PlayerProfile.MAX_NAME
	for slot in range(1, Profiles.SLOTS + 1):
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 88)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.clip_text = true
		button.pressed.connect(Profiles.play.bind(slot))
		_slots.add_child(button)
	Profiles.changed.connect(_refresh)
	visibility_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	_arm_delete(false)
	if not is_visible_in_tree():
		_save_name()
		return
	for slot in range(1, Profiles.SLOTS + 1):
		var button: Button = _slots.get_child(slot - 1)
		var profile := Profiles.in_slot(slot)
		var is_active := slot == Profiles.active.slot
		button.modulate = ACTIVE_COLOR if is_active else Color.WHITE
		if profile:
			button.text = "%s\nPoints: %d\nBest: %d" % [profile.name, profile.points, profile.best_score(Settings.easier_colors)]
		else:
			button.text = "+ New"
	_name_edit.text = Profiles.active.name

func first_control() -> Control:
	return _slots.get_child(Profiles.active.slot - 1)

func _save_name() -> void:
	var new_name := _name_edit.text.strip_edges()
	if new_name and new_name != Profiles.active.name:
		Profiles.rename(new_name)

func _arm_delete(armed: bool) -> void:
	_is_delete_armed = armed
	_delete_button.text = "Sure?" if armed else "Delete"

func _on_name_submitted(_text: String) -> void:
	_save_name()

func _on_name_edit_focus_exited() -> void:
	_save_name()

func _on_delete_pressed() -> void:
	if _is_delete_armed:
		_name_edit.text = Profiles.active.name  # or an unsaved name would go to the next profile
		Profiles.delete_active()
	else:
		_arm_delete(true)

func _on_back_pressed() -> void:
	closed.emit()
