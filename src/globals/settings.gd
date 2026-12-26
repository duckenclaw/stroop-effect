extends Node
## Choices shared by every profile. Saved to disk, in the browser too. What a player earns is in
## their profile; see profiles.gd.

signal easier_colors_changed

const PATH := "user://settings.cfg"
## Dragging a slider changes the volume many times a second; it is written once it rests this long.
const VOLUME_SAVE_DELAY := 0.3

var _file := ConfigFile.new()
var _volume_timer := Timer.new()

## The first version of the game: the cube shows its true color, color change pickups show the color
## they give, and the word runs through the rainbow. Off, the cube and the word share a false color.
var easier_colors := false:
	set(value):
		if value == easier_colors:
			return
		easier_colors = value
		_file.set_value("game", "easier_colors", value)
		_save()
		easier_colors_changed.emit()

## The profile that was played last.
var profile_slot: int:
	get: return int(_file.get_value("game", "profile", 1))
	set(value):
		if value != profile_slot:
			_file.set_value("game", "profile", value)
			_save()

func _init() -> void:
	if _file.load(PATH) == OK:
		easier_colors = bool(_file.get_value("game", "easier_colors", false))

func _ready() -> void:
	_volume_timer.one_shot = true
	_volume_timer.wait_time = VOLUME_SAVE_DELAY
	_volume_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_volume_timer.timeout.connect(_save)
	add_child(_volume_timer)
	for bus in AudioServer.bus_count:
		var bus_name := AudioServer.get_bus_name(bus)
		if _file.has_section_key("volume", bus_name):
			AudioServer.set_bus_volume_db(bus, linear_to_db(float(_file.get_value("volume", bus_name))))

## `volume` goes from 0 to 1.
func set_volume(bus: int, volume: float) -> void:
	AudioServer.set_bus_volume_db(bus, linear_to_db(volume))
	_file.set_value("volume", AudioServer.get_bus_name(bus), volume)
	_volume_timer.start()

func _save() -> void:
	_file.save(PATH)
