extends CanvasLayer
## Tools for developing the game, switched with the F keys. F1 shows the list.
##
## Loaded by override.cfg, which exported builds don't have, and kept in tools/, which Godot never
## exports. To keep it that way: the game must not mention dev mode, and nothing here may have a
## class_name, because the list of those is exported.
##
## F8, F9 and F10 stop, pause and step a game started from the editor, and macOS uses F11, so those
## F8, F9 and F10

const DevSensor := preload("res://tools/dev_mode/dev_sensor.gd")
const Spawner := preload("res://src/terrain/collectible/collectible.gd")

const TERRAINS := "res://src/terrain/terrains"
const POINTS := 1000
const LOG_LINES := 8
const NOTE_TIME := 2.0
const ENDLESS := 1000000.0  # seconds
## Noclip leaves obstacles this close harmless when it ends, so switching it off isn't a crash.
const SAFE_DISTANCE := 8.0

const KEYS := {
	KEY_F1: "This list",
	KEY_F2: "Speed",
	KEY_F3: "Colors",
	KEY_F4: "Distance to the next stage",
	KEY_F5: "Pickup spawns",
	KEY_MASK_SHIFT | KEY_F5: "One terrain only, by number",
	KEY_F6: "Get %d points" % POINTS,
	KEY_F7: "Destroy all colors",
	KEY_F12: "Noclip and flight",
}

var _on := {}  # keys that are switched on
var _terrain: PackedScene  # the only one on the track, or null for the usual ones
var _spawns: Array[String] = []
var _note := ""
var _panel := PanelContainer.new()
var _label := Label.new()
var _box := LineEdit.new()

func _ready() -> void:
	layer = 100
	process_mode = PROCESS_MODE_ALWAYS
	process_physics_priority = -1  # before the player moves
	_build_panel()
	get_tree().node_added.connect(_on_node_added)

func _build_panel() -> void:
	var font := SystemFont.new()
	font.font_names = ["Menlo", "Consolas", "DejaVu Sans Mono", "monospace"]
	_label.add_theme_font_override("font", font)
	_label.add_theme_font_size_override("font_size", 12)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.55)
	box.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.add_child(_label)
	_panel.hide()
	add_child(_panel)

	_box.placeholder_text = "terrain number, empty for all"
	_box.custom_minimum_size.x = 420
	_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.text_submitted.connect(_pin_terrain)
	_box.hide()
	add_child(_box)

func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if _box.visible and key.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close_box()
		return
	if not KEYS.has(key.keycode):
		return
	get_viewport().set_input_as_handled()
	if key.keycode == KEY_F6:
		_give_points()
		return
	if key.keycode == KEY_F5 and key.shift_pressed:
		_open_box()
		return
	if _on.has(key.keycode):
		_on.erase(key.keycode)
	else:
		_on[key.keycode] = true
	if key.keycode == KEY_F12 and not _on.has(KEY_F12):
		_end_noclip()

func _process(_delta: float) -> void:
	var lines := _lines()
	_panel.visible = not lines.is_empty()
	_label.text = "\n".join(lines)
	_panel.reset_size()

func _lines() -> Array[String]:
	var lines: Array[String] = []
	var player := Game.player
	var terrain := Game.terrain
	if _on.has(KEY_F1):
		for key: Key in KEYS:
			lines.append("%-8s %s%s" % [OS.get_keycode_string(key), KEYS[key], "  [on]" if _on.has(key) else ""])
	if _terrain:
		lines.append("Track    only " + _terrain.resource_path.get_file().get_basename())
	if _on.has(KEY_F5):
		lines.append("Pickup spawns, newest last (> is what spawned)")
		lines.append_array(_spawns)
	if player and terrain:
		if _on.has(KEY_F2):
			lines.append("Speed    %.2f m/s (score %.2f + blocks %.2f)" % [terrain.get_scroll_speed(),
					terrain.terrain_velocity, terrain.terrains_count / 100.0])
		if _on.has(KEY_F3):
			lines.append("Colors   true %s, false %s" % [player.current_color, player.skin.pseudo_color])
		if _on.has(KEY_F4):
			lines.append("Stage    " + _next_stage(terrain))
	for key: Key in [KEY_F7, KEY_F12]:
		if _on.has(key):
			lines.append("%s is on: this run earns no points" % KEYS[key])
	if _note:
		lines.append(_note)
	return lines

## The gate stands at the first block edge past the stage's distance, so where it really is only
## becomes known once it is on the track.
func _next_stage(terrain: TerrainController) -> String:
	if not terrain._stage_gates.is_empty():
		var gate: MeshInstance3D = terrain._stage_gates[0][0]
		return "%d in %.0f m (gate on the track)" % [terrain._stage_gates[0][1], -gate.position.z - gate.mesh.size.y / 2]
	var starts := [terrain.stage_2_distance, terrain.stage_3_distance, terrain.stage_4_distance]
	if terrain.player_stage > starts.size():
		return "%d, the last one" % terrain.player_stage
	return "%d in %.0f m or a little more" % [terrain.player_stage + 1, starts[terrain.player_stage - 1] - terrain.distance]

func _give_points() -> void:
	Profiles.active.points += POINTS
	Profiles.save()
	var note := "%s has %d points" % [Profiles.active.name, Profiles.active.points]
	_show_note(note)

func _show_note(note: String) -> void:
	_note = note
	await get_tree().create_timer(NOTE_TIME).timeout
	if _note == note:
		_note = ""

#region One terrain only

func _open_box() -> void:
	get_tree().paused = true
	_box.text = _terrain.resource_path.get_file().trim_prefix("terrain_").get_basename() if _terrain else ""
	_box.show()
	_box.grab_focus()
	_box.select_all()

func _close_box() -> void:
	_box.hide()
	get_tree().paused = Game.player != null and Game.player.is_paused

## Starts over, so that the terrain comes right after the empty blocks at the start.
func _pin_terrain(number: String) -> void:
	number = number.strip_edges()
	var path := _find_terrain(TERRAINS, "terrain_%s.tscn" % number) if number else ""
	if number and path.is_empty():
		_show_note("There is no terrain_%s" % number)
		_box.edit()
		return
	_terrain = load(path) if path else null
	_close_box()
	if Game.ui.is_started:
		Game.ui.restart()
	else:
		get_tree().reload_current_scene()

## Looks through the folders, so a terrain works before any stage uses it.
func _find_terrain(folder: String, file: String) -> String:
	if FileAccess.file_exists(folder.path_join(file)):
		return folder.path_join(file)
	for inner in DirAccess.get_directories_at(folder):
		var found := _find_terrain(folder.path_join(inner), file)
		if found:
			return found
	return ""

## Called before the track is built. Stage gates still come when they are due.
func _limit_terrains(terrain: TerrainController) -> void:
	if _terrain == null:
		return
	var only: Array[PackedScene] = [_terrain]
	terrain.stage_1_blocks = only
	terrain.stage_2_blocks = only
	terrain.stage_3_blocks = only
	terrain.color_change_block = _terrain

#endregion

#region Pickup spawns

func _on_node_added(node: Node) -> void:
	if node is TerrainController:
		_limit_terrains(node)
	elif node.get_script() == Spawner:
		node.ready.connect(_log_spawn.bind(node), CONNECT_ONE_SHOT)

## A spawner rolls when it becomes ready, so by now it holds what came out.
func _log_spawn(spawner: Node3D) -> void:
	var spawned := spawner.get_child(0).scene_file_path if spawner.get_child_count() > 0 else ""
	var total := maxf(spawner.nothing_weight, 0.0)
	for weight: float in spawner.spawn_weights:
		total += maxf(weight, 0.0)
	var chances: Array[String] = []
	for i in mini(spawner.collectible_scenes.size(), spawner.spawn_weights.size()):
		var scene: PackedScene = spawner.collectible_scenes[i]
		# A slot left empty in the editor counts as a pickup, but nothing comes out of it.
		var path := scene.resource_path if scene else ""
		chances.append(_chance(path.get_file().get_basename() if scene else "EMPTY SLOT", spawner.spawn_weights[i], total, path == spawned))
	if spawner.nothing_weight > 0.0 or chances.is_empty():
		chances.append(_chance("nothing", spawner.nothing_weight, total, spawned.is_empty()))
	var block := spawner.owner.scene_file_path.get_file().get_basename() if spawner.owner else "?"
	var lane: String = ["left", "middle", "right"][clampi(roundi(spawner.position.x / 2.0) + 1, 0, 2)]
	var line := "%-10s %-6s %s" % [block, lane, "  ".join(chances)]
	_spawns.append(line)
	if _spawns.size() > LOG_LINES:
		_spawns.pop_front()
	if _on.has(KEY_F5):
		print("[spawn] ", line)

func _chance(what: String, weight: float, total: float, chosen: bool) -> String:
	var percent := 100.0 * maxf(weight, 0.0) / total if total > 0.0 else 100.0 * float(chosen)
	return "%s%s %.0f%%" % [">" if chosen else "", what, percent]

#endregion

#region Destroy all and noclip

func _physics_process(_delta: float) -> void:
	var player := Game.player
	if player == null or not player.is_node_ready():
		return
	var cheating := _on.has(KEY_F7) or _on.has(KEY_F12)
	# A restart brings a new player, so this can't be done just once.
	if player.sensor.get_script() != DevSensor:
		if not cheating:
			return
		player.sensor.set_script(DevSensor)
	player.sensor.set("takes_all", _on.has(KEY_F7))
	if not cheating:
		return
	if Game.ui.is_started:
		Game.ui._is_paid_out = true  # the score doesn't reach the profile or its best score
	if _on.has(KEY_F12):
		_keep_noclip(player)

func _keep_noclip(player: Player) -> void:
	if player.flight.time_left < ENDLESS / 2.0:  # just switched on, or a pickup restarted it
		player.flight.start(ENDLESS)
		player.is_levitating = true
		player.is_slamming = false
		player.velocity.y = 0.0  # or the fall it was switched on in would go on
	for obstacle in _obstacles():
		if not player.sensor.ghosts.has(obstacle):
			player.sensor.ghosts[obstacle] = true
			player.add_collision_exception_with(obstacle)
			obstacle.tree_exiting.connect(_make_solid.bind(obstacle), CONNECT_ONE_SHOT)

func _end_noclip() -> void:
	var player := Game.player
	if player == null or player.sensor.get_script() != DevSensor:
		return
	player.flight.cancel()
	for obstacle: Obstacle in player.sensor.ghosts.keys():
		if obstacle.bounds().end.z < -SAFE_DISTANCE:
			obstacle.tree_exiting.disconnect(_make_solid.bind(obstacle))
			_make_solid(obstacle)

func _make_solid(obstacle: Obstacle) -> void:
	var player := Game.player
	if player and player.sensor.get_script() == DevSensor:
		player.sensor.ghosts.erase(obstacle)
		player.remove_collision_exception_with(obstacle)

func _obstacles() -> Array[Obstacle]:
	var found: Array[Obstacle] = []
	for block in Game.terrain.terrain_belt:
		for child in block.get_children():
			if child is Obstacle and not child.is_destroyed:
				found.append(child)
	return found

#endregion
