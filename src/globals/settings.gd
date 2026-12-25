extends Node
## The player's choices that outlast a run. Saved to disk, in the browser too.

signal easier_colors_changed

const PATH := "user://settings.cfg"

## The first version of the game: the cube shows its true color, color change pickups show the color
## they give, and the word runs through the rainbow. Off, the cube and the word share a false color.
var easier_colors := false:
	set(value):
		if value == easier_colors:
			return
		easier_colors = value
		_save()
		easier_colors_changed.emit()

func _init() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) == OK:
		easier_colors = bool(file.get_value("game", "easier_colors", false))

func _save() -> void:
	var file := ConfigFile.new()
	file.load(PATH)  # keeps anything else stored there
	file.set_value("game", "easier_colors", easier_colors)
	file.save(PATH)
