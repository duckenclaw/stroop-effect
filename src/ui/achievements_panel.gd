class_name AchievementsPanel
extends PanelContainer
## Every achievement, with the ones the active profile has in yellow.

signal closed

const UNLOCKED_COLOR := Color(1.0, 0.88, 0.25)
const LOCKED_COLOR := Color(1.0, 1.0, 1.0, 0.5)
const COLUMNS := 3

@onready var _rows: VBoxContainer = $MarginContainer/Rows
@onready var _count_label: Label = $MarginContainer/Rows/Header/Count
@onready var _grid: GridContainer = $MarginContainer/Rows/Grid
@onready var _back_button: Button = $MarginContainer/Rows/BackButton

var _entries: Dictionary[String, Control] = {}

func _ready() -> void:
	for id: String in Achievements.LIST:
		var entry := VBoxContainer.new()
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.add_theme_constant_override("separation", 0)
		entry.add_child(_label(Achievements.LIST[id].name))
		entry.add_child(_label(Achievements.LIST[id].text))
		_grid.add_child(entry)
		_entries[id] = entry
	Profiles.changed.connect(_refresh)
	visibility_changed.connect(_refresh)
	get_parent_control().resized.connect(_fit)

func first_control() -> Control:
	return _back_button

func set_compact(compact: bool) -> void:
	_rows.add_theme_constant_override("separation", 6 if compact else 16)
	_grid.add_theme_constant_override("v_separation", 6 if compact else 16)
	for entry: Control in _entries.values():
		entry.get_child(0).add_theme_font_size_override("font_size", 16 if compact else 20)
		entry.get_child(1).add_theme_font_size_override("font_size", 12 if compact else 14)

func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _fit() -> void:
	var room := get_viewport_rect().size
	_grid.columns = COLUMNS if room.x > room.y else 1

func _refresh() -> void:
	if not is_visible_in_tree():
		return
	_fit()
	_count_label.text = "%d / %d" % [Achievements.count_unlocked(), Achievements.LIST.size()]
	for id in _entries:
		_entries[id].modulate = UNLOCKED_COLOR if Profiles.active.has_achievement(id) else LOCKED_COLOR

func _on_back_pressed() -> void:
	closed.emit()
