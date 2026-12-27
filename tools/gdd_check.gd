extends SceneTree
## GDD drift check: compares every number in docs/gdd/**/*.md with the place in the game it comes
## from, and keeps the generated tables of terrain blocks and pickup odds up to date.
##
## Check:   godot --headless --path . --script tools/gdd_check.gd
## Update:  godot --headless --path . --script tools/gdd_check.gd -- --write
## Exit code 1 if anything differs.
##
## The game has no data resources: its numbers are script constants, exported values set in scenes,
## materials and shader uniforms. So each page lists its numbers under `params:` or `stats:` and says
## under `source:` where each one lives:
##
##   src/player/player.gd#JUMP_VELOCITY              script constant (dots reach into dictionaries)
##   src/world.tscn#TerrainController:deletion_offset    property of a node in a scene
##   src/world.tscn#MusicController:stage_tracks.size    number of items in an array
##   src/.../hmoving_obstacle.tscn#anim:strafe       length of an animation
##   assets/.../blue.tres#shader_parameter/base_color    property of a resource
##   assets/.../track.gdshader#stripe_spacing        default of a shader uniform
##   project.godot#physics/3d/default_gravity        project setting
##   'src/player/player.gd#/score\.add\(([\d.]+)\)/'   first group of a regex, for literals in code
##   '= pow(jump_velocity, 2) / (2 * gravity)'       worked out from other numbers on the page
##
## Table rows that start with a `key` from the page have the value in their second cell; it is checked
## too. Text between <!-- gdd:... --> and <!-- /gdd --> is generated.
##
## Like the game's own scenes, everything is loaded at runtime; nothing is added to the tree, so no
## game code runs.

const DOCS := "res://docs/gdd"
const SECTIONS := ["params", "stats"]
const TERRAINS := "res://src/terrain/terrains"
const TERRAIN_CONTROLLER := "src/world.tscn"

var _write := false
var _checked := 0
var _written := 0
var _problems: PackedStringArray = []
var _scenes: Dictionary = {}
var _blocks: Array[Dictionary] = []


func _initialize() -> void:
	_write = "--write" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	_read_blocks()
	for path in _md_files(DOCS):
		_check_page(path)
	for scene: Node in _scenes.values():
		if scene:
			scene.free()
	for p in _problems:
		printerr("DRIFT: " + p)
	print("gdd_check: %d values compared, %d problems, %d pages written" % [_checked, _problems.size(), _written])
	quit(1 if _problems.size() > 0 else 0)


func _check_page(md_path: String) -> void:
	var text := FileAccess.get_file_as_string(md_path)
	var page := md_path.trim_prefix("res://")
	var fm := _frontmatter(text)
	var sources: Dictionary = fm.get("source", {}) if fm.get("source") is Dictionary else {}
	var updated := text
	var values := {}

	for section in SECTIONS:
		if not (fm.get(section) is Dictionary):
			continue
		var block: Dictionary = fm[section]
		for key: String in block:
			if not sources.has(key):
				_problems.append("%s `%s` has no source" % [page, key])
				continue
			var actual: Variant = _resolve(str(sources[key]), values)
			if actual == null:
				_problems.append("%s `%s`: can't read %s" % [page, key, sources[key]])
				continue
			values[key] = actual
			_checked += 1
			if not _same(block[key], actual):
				if _write:
					updated = _set_frontmatter(updated, key, _format(actual))
				else:
					_problems.append("%s `%s` = %s, but %s is %s" % [page, key, block[key], sources[key], _format(actual)])
	for key: String in sources:
		if not values.has(key) and not _has_value(fm, key):
			_problems.append("%s has a source for `%s` but no value" % [page, key])

	updated = _check_tables(updated, values, page)
	updated = _check_generated(updated, page)
	if updated != text:
		var file := FileAccess.open(md_path, FileAccess.WRITE)
		file.store_string(updated)
		file.close()
		_written += 1


func _has_value(fm: Dictionary, key: String) -> bool:
	for section in SECTIONS:
		if fm.get(section) is Dictionary and fm[section].has(key):
			return true
	return false


# --- where the numbers live ---

func _resolve(source: String, values: Dictionary) -> Variant:
	if source.begins_with("="):
		var expression := Expression.new()
		if expression.parse(source.substr(1).strip_edges(), PackedStringArray(values.keys())) != OK:
			return null
		var result: Variant = expression.execute(values.values())
		return null if expression.has_execute_failed() else result
	var hash_at := source.find("#")
	if hash_at < 0:
		return null
	var file := source.substr(0, hash_at)
	var what := source.substr(hash_at + 1)
	if file == "project.godot":
		return ProjectSettings.get_setting(what)
	var path := "res://" + file
	if not FileAccess.file_exists(path):
		return null
	if what.begins_with("/") and what.ends_with("/"):
		var found := RegEx.create_from_string("(?s)" + what.substr(1, what.length() - 2)).search(FileAccess.get_file_as_string(path))
		return found.get_string(1).to_float() if found else null
	match file.get_extension():
		"gd":
			var parts := what.split(".")
			var value: Variant = (load(path) as Script).get_script_constant_map().get(parts[0])
			return _reach(value, parts.slice(1))
		"tscn":
			return _from_scene(file, what)
		"tres":
			return load(path).get(what)
		"gdshader", "gdshaderinc":
			var uniform := RegEx.create_from_string("uniform\\s+\\w+\\s+" + what + "\\b[^=;]*=\\s*([-\\d.]+)")
			var match_ := uniform.search(FileAccess.get_file_as_string(path))
			return match_.get_string(1).to_float() if match_ else null
	return null


func _from_scene(file: String, what: String) -> Variant:
	var root := _scene(file)
	if root == null:
		return null
	if what.begins_with("anim:"):
		for player in root.find_children("*", "AnimationPlayer", true, false):
			if player.has_animation(what.substr(5)):
				return player.get_animation(what.substr(5)).length
		return null
	var colon := what.find(":")
	var node := root.get_node_or_null(what.substr(0, colon))
	if node == null:
		return null
	var parts := what.substr(colon + 1).split(".")
	return _reach(node.get_indexed(parts[0]), parts.slice(1))


func _reach(value: Variant, parts: PackedStringArray) -> Variant:
	for part in parts:
		if part == "size" and value is Array:
			value = value.size()
		elif value is Array and part.is_valid_int():
			value = value[part.to_int()]
		elif value is Dictionary:
			value = value.get(part, value.get(StringName(part)))
		elif value is Vector2 or value is Vector3:
			value = value[part]
		else:
			return null
	return value


func _scene(file: String) -> Node:
	if not _scenes.has(file):
		var packed := load("res://" + file) as PackedScene
		_scenes[file] = packed.instantiate() if packed else null
	return _scenes[file]


# --- comparing and writing ---

func _same(doc_v: Variant, value: Variant) -> bool:
	if doc_v == null:
		return false
	if value is float or value is int:
		return (doc_v is float or doc_v is int) and _format(doc_v) == _format(value)
	if value is bool:
		return doc_v is bool and doc_v == value
	return str(doc_v) == _format(value).trim_prefix("\"").trim_suffix("\"") or _format(doc_v) == _format(value)


func _format(value: Variant) -> String:
	if value is int or value is float:
		var v := float(value)
		if is_equal_approx(v, roundf(v)):
			return str(int(roundf(v)))
		return str(snappedf(v, 0.01 if absf(v) >= 1.0 else 0.0001)) if not _is_short(v) else str(snappedf(v, 0.0001))
	if value is Color:
		return "\"#%s\"" % value.to_html(false).to_upper()
	if value is Vector2:
		return "[%s, %s]" % [_format(value.x), _format(value.y)]
	if value is Vector3:
		return "[%s, %s, %s]" % [_format(value.x), _format(value.y), _format(value.z)]
	if value is Array:
		return "[%s]" % ", ".join(value.map(func(item: Variant) -> String: return _format(item)))
	return str(value)


## Written with at most four decimals in the game, so it is shown in full.
func _is_short(value: float) -> bool:
	return absf(value - snappedf(value, 0.0001)) < 0.000005


func _set_frontmatter(text: String, key: String, value: String) -> String:
	var end := text.find("\n---", 3)
	var line := RegEx.create_from_string("(?m)^(  " + key + ":)[^\\n#]*?( +#.*)?$")
	return line.sub(text.substr(0, end), "$1 " + value + "$2") + text.substr(end)


## Rows like | `jump_velocity` | 5.5 | ... |
func _check_tables(text: String, values: Dictionary, page: String) -> String:
	var row := RegEx.create_from_string("^\\| *`(\\w+)` *\\|([^|]*)\\|")
	var lines := text.split("\n")
	for i in lines.size():
		var found := row.search(lines[i])
		if found == null or not values.has(found.get_string(1)):
			continue
		var wanted := _format(values[found.get_string(1)]).replace("\"", "")
		_checked += 1
		if found.get_string(2).strip_edges() == wanted:
			continue
		if _write:
			lines[i] = "| `%s` | %s |%s" % [found.get_string(1), wanted, lines[i].substr(found.get_end())]
		else:
			_problems.append("%s table `%s` = %s, should be %s" % [page, found.get_string(1), found.get_string(2).strip_edges(), wanted])
	return "\n".join(lines)


func _check_generated(text: String, page: String) -> String:
	var marker := RegEx.create_from_string("(?s)<!-- gdd:(\\w+) (\\S+) -->\\n(.*?)<!-- /gdd -->")
	for found in marker.search_all(text):
		var wanted := _generate(found.get_string(1), found.get_string(2))
		_checked += 1
		if found.get_string(3) == wanted:
			continue
		if _write:
			text = text.replace(found.get_string(), "<!-- gdd:%s %s -->\n%s<!-- /gdd -->" % [found.get_string(1), found.get_string(2), wanted])
		else:
			_problems.append("%s: the generated table `%s %s` is out of date" % [page, found.get_string(1), found.get_string(2)])
	return text


# --- terrain blocks ---

## Reads what every block holds, straight from its scene.
func _read_blocks() -> void:
	var controller := _scene(TERRAIN_CONTROLLER).get_node("TerrainController")
	for folder in DirAccess.get_directories_at(TERRAINS):
		for file in DirAccess.get_files_at(TERRAINS.path_join(folder)):
			if not file.ends_with(".tscn"):
				continue
			var path := TERRAINS.path_join(folder).path_join(file)
			var root := _scene(path.trim_prefix("res://"))
			var block := {
				"name": file.get_basename(), "folder": folder, "path": path.trim_prefix("res://"),
				"length": root.mesh.size.y, "objects": {}, "spots": [], "weight": "—",
			}
			for child in root.get_children():
				if "collectible_scenes" in child:
					block.spots.append(_odds(child))
				elif child.scene_file_path != "":
					var object := child.scene_file_path.get_file().get_basename()
					block.objects[object] = block.objects.get(object, 0) + 1
			for scene: PackedScene in controller.pool.terrains:
				if scene and scene.resource_path == path:
					block.weight = _format(controller.pool.terrains[scene])
			_blocks.append(block)
	_blocks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.name.naturalnocasecmp_to(b.name) < 0)


## Pickup -> chance at one spawner.
func _odds(spawner: Node) -> Dictionary:
	var total: float = maxf(spawner.nothing_weight, 0.0)
	for weight in spawner.spawn_weights:
		total += maxf(weight, 0.0)
	var odds := {}
	for i in spawner.collectible_scenes.size():
		if spawner.collectible_scenes[i] == null:
			continue  # an empty slot spawns nothing
		var pickup: String = spawner.collectible_scenes[i].resource_path.get_file().get_basename()
		odds[pickup] = odds.get(pickup, 0.0) + (maxf(spawner.spawn_weights[i], 0.0) / total if total > 0.0 else 0.0)
	return odds


func _generate(kind: String, what: String) -> String:
	var out := ""
	match kind:
		"blocks":  # every block in a folder
			out = "| Block | Weight | Length (m) | Obstacles | Pickup spots |\n|---|---|---|---|---|\n"
			for block in _blocks:
				if block.folder == what:
					out += "| %s | %s | %s | %s | %s |\n" % [_link(block), block.weight, _format(block.length), _objects(block), _spots(block)]
		"spawns":  # everywhere a pickup can appear
			out = "| Block | Spots | Chance per spot | Weight |\n|---|---|---|---|\n"
			for block in _blocks:
				var chances: Dictionary = {}
				for spot: Dictionary in block.spots:
					if spot.has(what):
						var chance := _percent(spot[what])
						chances[chance] = chances.get(chance, 0) + 1
				if block.objects.has(what):
					chances["100%"] = chances.get("100%", 0) + block.objects[what]
				for chance: String in chances:
					out += "| %s | %d | %s | %s |\n" % [_link(block), chances[chance], chance, block.weight]
		"uses":  # every block an obstacle stands in
			out = "| Block | Count | Weight |\n|---|---|---|\n"
			for block in _blocks:
				if block.objects.has(what):
					out += "| %s | %d | %s |\n" % [_link(block), block.objects[what], block.weight]
		"mix":  # how likely each weight is at the start of a stage, up to the hardest one
			out = _mix()
	# Blank lines around it, or Obsidian may read the closing comment as a table row.
	return "\n" + out + "\n"


func _mix() -> String:
	var controller := _scene(TERRAIN_CONTROLLER).get_node("TerrainController")
	var weights: Array = []
	for weight: float in controller.pool.terrains.values():
		if weight > 0.0 and not weight in weights:
			weights.append(weight)
	weights.sort()
	weights.reverse()
	var out := "| Stage | Starts at (m) | Difficulty |"
	for weight: float in weights:
		out += " Weight %s |" % _format(weight)
	out += "\n|---|---|---|" + "---|".repeat(weights.size()) + "\n"
	for stage in range(1, 100):
		var start: float = controller.stage_start(stage)
		var difficulty: float = controller.difficulty_at(start)
		var chances: Dictionary = controller.pool.chances(difficulty)
		out += "| %d | %s | %s |" % [stage, _format(start), _format(difficulty)]
		for weight: float in weights:
			var share := 0.0
			for scene: PackedScene in chances:
				if controller.pool.terrains[scene] == weight:
					share += chances[scene]
			out += " %s |" % _percent(share)
		out += "\n"
		if difficulty >= controller.max_difficulty:
			break
	return out


func _objects(block: Dictionary) -> String:
	var parts: PackedStringArray = []
	for object: String in block.objects:
		if object != "terrain_colliders":
			parts.append("%d × %s" % [block.objects[object], object.trim_suffix("_obstacle")])
	return _or_dash(", ".join(parts))


func _spots(block: Dictionary) -> String:
	var counts := {}
	for spot: Dictionary in block.spots:
		var parts: PackedStringArray = []
		for pickup: String in spot:
			parts.append("%s %s" % [pickup, _percent(spot[pickup])])
		var line := " / ".join(parts)
		counts[line] = counts.get(line, 0) + 1
	var out: PackedStringArray = []
	for line: String in counts:
		out.append("%d × (%s)" % [counts[line], line])
	return _or_dash("; ".join(out))


func _link(block: Dictionary) -> String:
	return "[%s](../../../%s)" % [block.name, block.path]


func _percent(value: float) -> String:
	return "%d%%" % roundi(value * 100.0)


func _or_dash(text: String) -> String:
	return text if text != "" else "—"


# --- tiny YAML-subset reader: maps (indent-nested), scalars, [a, b] lists ---

func _frontmatter(text: String) -> Dictionary:
	if not text.begins_with("---"):
		return {}
	var end := text.find("\n---", 3)
	if end < 0:
		return {}
	var root := {}
	var stack: Array = [[-1, root]]  # [indent, dict]
	for raw in text.substr(4, end - 4).split("\n"):
		var line := _strip_comment(raw)
		if line.strip_edges() == "" or line.strip_edges().begins_with("- "):
			continue
		var indent := line.length() - line.lstrip(" ").length()
		var colon := line.find(":")
		if colon < 0:
			continue
		var key := line.substr(0, colon).strip_edges()
		var rest := line.substr(colon + 1).strip_edges()
		while stack.size() > 1 and indent <= stack[-1][0]:
			stack.pop_back()
		var parent: Dictionary = stack[-1][1]
		if rest == "":
			var child := {}
			parent[key] = child
			stack.append([indent, child])
		else:
			parent[key] = _scalar(rest)
	return root


func _strip_comment(line: String) -> String:
	var quote := ""
	for i in line.length():
		var c := line[i]
		if quote != "":
			if c == quote:
				quote = ""
		elif c == "\"" or c == "'":
			quote = c
		elif c == "#" and (i == 0 or line[i - 1] == " "):
			return line.substr(0, i).rstrip(" ")
	return line


func _scalar(s: String) -> Variant:
	if s.begins_with("[") and s.ends_with("]"):
		var out: Array = []
		for part in s.substr(1, s.length() - 2).split(",", false):
			out.append(_scalar(part.strip_edges()))
		return out
	for quote in ["\"", "'"]:
		if s.length() >= 2 and s.begins_with(quote) and s.ends_with(quote):
			return s.substr(1, s.length() - 2)
	match s:
		"true": return true
		"false": return false
		"null", "~": return null
	if s.is_valid_int():
		return s.to_int()
	if s.is_valid_float():
		return s.to_float()
	return s


func _md_files(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var da := DirAccess.open(dir)
	if da == null:
		return out
	for f in da.get_files():
		if f.ends_with(".md"):
			out.append(dir.path_join(f))
	for d in da.get_directories():
		if not d.begins_with("_"):
			out.append_array(_md_files(dir.path_join(d)))
	return out
