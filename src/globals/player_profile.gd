class_name PlayerProfile
extends RefCounted
## One player's progress: points to spend, best scores, achievements and what they own. Profiles decides which one
## is playing.
##
## Saved to user://profiles/<slot>.cfg. A save goes to a temporary file first and the one before is
## kept as a backup, so a crash halfway can't cost anyone their progress.

const DIR := "user://profiles"
const MAX_NAME := 12

var slot: int
var _file := ConfigFile.new()

var name: String:
	get: return str(_file.get_value("profile", "name", default_name(slot)))
	set(value):
		var trimmed := value.strip_edges().left(MAX_NAME)
		_file.set_value("profile", "name", trimmed if trimmed else default_name(slot))

## Earned in runs, spent in the shop.
var points: int:
	get: return int(_file.get_value("profile", "points", 0))
	set(value): _file.set_value("profile", "points", maxi(value, 0))

static func default_name(in_slot: int) -> String:
	return "Player %d" % in_slot

static func create(in_slot: int) -> PlayerProfile:
	var profile := PlayerProfile.new()
	profile.slot = in_slot
	profile.name = ""
	profile.save()
	return profile

## The profile saved in a slot, or null if there is none.
static func open(in_slot: int) -> PlayerProfile:
	var profile := PlayerProfile.new()
	profile.slot = in_slot
	for path in [profile._path(), profile._path() + ".bak"]:
		if FileAccess.file_exists(path) and profile._file.load(path) == OK and profile._file.has_section_key("profile", "name"):
			return profile
		profile._file.clear()
	return null

## Easier colors have a best score of their own, as the scores don't compare.
func best_score(easier_colors: bool) -> int:
	return int(_file.get_value("scores", _score_key(easier_colors), 0))

## Pays out a run. True if it is a new best score.
func finish_run(score: int, easier_colors: bool) -> bool:
	points += score
	if score <= best_score(easier_colors):
		return false
	_file.set_value("scores", _score_key(easier_colors), score)
	return true

func owns(id: String) -> bool:
	return Cosmetics.ITEMS[id].price == 0 or bool(_file.get_value("owned", id, false))

## True once anything of a kind was paid for. What everybody has doesn't count.
func has_bought(kind: String) -> bool:
	return Cosmetics.of_kind(kind).any(func(id: String) -> bool: return bool(_file.get_value("owned", id, false)))

func has_achievement(id: String) -> bool:
	return bool(_file.get_value("achievements", id, false))

func add_achievement(id: String) -> void:
	_file.set_value("achievements", id, true)

## Pays for an item. False if it is owned already or costs too much.
func buy(id: String) -> bool:
	var price: int = Cosmetics.ITEMS[id].price
	if owns(id) or price > points:
		return false
	points -= price
	_file.set_value("owned", id, true)
	return true

## The id of the skin, shape or trail being worn.
func equipped(kind: String) -> String:
	var id := str(_file.get_value("equipped", kind, Cosmetics.DEFAULTS[kind]))
	# An item from a newer version of the game, or one that was never paid for.
	if not Cosmetics.ITEMS.has(id) or Cosmetics.ITEMS[id].kind != kind or not owns(id):
		return Cosmetics.DEFAULTS[kind]
	return id

func equip(id: String) -> void:
	if owns(id):
		_file.set_value("equipped", Cosmetics.ITEMS[id].kind, id)

func save() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var path := _path()
	var error := _file.save(path + ".tmp")
	if error == OK and FileAccess.file_exists(path):
		error = DirAccess.rename_absolute(path, path + ".bak")
	if error == OK:
		error = DirAccess.rename_absolute(path + ".tmp", path)
	if error != OK:
		push_error("Could not save %s: %s" % [path, error_string(error)])

func delete() -> void:
	for ending in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(_path() + ending):
			DirAccess.remove_absolute(_path() + ending)

func _score_key(easier_colors: bool) -> String:
	return "best_easier" if easier_colors else "best"

func _path() -> String:
	return "%s/%d.cfg" % [DIR, slot]
