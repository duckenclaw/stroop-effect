extends SceneTree
## Plays the game and saves a frame at every moment worth showing, to pick screenshots from.
##
##   HOME=<empty folder> godot --path . --fixed-fps 60 --disable-vsync --script store/tools/capture.gd \
##       -- <output folder> <seed> <start distance> <points> [skin shape trail smash]
##
## A separate HOME keeps the real save files out of it.

const SIZE := Vector2i(1920, 1080)
const FRAMES := 4200
const LANES := [-2.0, 0.0, 2.0]

var _out: String
var _wear: Array
var _args: PackedStringArray
var _frame := 0
var _last_shot := -100
var _shots := 0
var _due: Dictionary = {}  # frame -> name
var _next_move := 0
var _held := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_args = OS.get_cmdline_user_args()
	_out = _args[0]
	seed(int(_args[1]))
	_wear = _args.slice(4)
	root.size = SIZE
	change_scene_to_file("res://src/world.tscn")
	await _frames(20)
	await _begin()
	while _frame < FRAMES:
		await physics_frame
		_frame += 1
		var game := root.get_node("Game")
		if game.ui.is_lost:
			game.ui.restart()
			await _frames(5)
			await _begin()
			continue
		_play(game)
		if _due.has(_frame):
			await _shoot(_due[_frame])
	print("shots: ", _shots)
	quit()

func _begin() -> void:
	var game := root.get_node("Game")
	# The interface as a 1080p desktop screen shows it, whatever screen this runs on.
	root.content_scale_factor = 1.0
	for side in [["left", 60], ["right", 60], ["top", 40], ["bottom", 40]]:
		game.ui._set_margin(side[0], side[1], 0.0)
	for id in _wear:
		game.player.wear(id)
	if not game.ui.is_started:
		game.ui._start(true)
	game.terrain.distance = float(_args[2])
	game.terrain.current_stage = game.terrain._calculate_stage_from_distance(game.terrain.distance)
	game.terrain.player_stage = game.terrain.current_stage
	game.player.score.points = float(_args[3])
	game.player.points_changed.emit(game.player.score.points, game.player.score.modifier)
	root.get_node("Achievements")._news.clear()
	game.ui.achievement_toast.hide()
	game.player.collision_with_obstacle.connect(func() -> void: _plan("smash", 11))
	game.player.color_changed.connect(func(_c: String) -> void: _plan("color", 7))
	game.player.slam_ended.connect(func() -> void: _plan("slam", 11))
	game.player.effect_started.connect(func(e: Object) -> void: _plan("effect", 40))
	game.player.color_clear.connect(func(_c: String) -> void: _plan("clear", 16))
	game.player.match_color.connect(func(_c: String) -> void: _plan("match", 6))
	game.terrain.stage_changed.connect(func(_s: int) -> void: _plan("stage", 60))
	await _frames(2)

func _plan(what: String, delay: int) -> void:
	if _frame - _last_shot > 50 or what in ["clear", "effect", "match"]:
		_last_shot = _frame
		_due[_frame + delay] = what

func _shoot(what: String) -> void:
	await RenderingServer.frame_post_draw
	var game := root.get_node("Game")
	_shots += 1
	root.get_texture().get_image().save_jpg("%s/s%s_%05d_%s_st%d.jpg" % [_out, _args[1], _frame, what, game.terrain.player_stage], 0.95)

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

## Steers toward the right color and pickups, and around everything else.
func _play(game: Node) -> void:
	if _held:
		Input.action_release(_held)
		_held = ""
		return
	if _frame < _next_move:
		return
	var player: Node = game.player
	var speed: float = game.terrain.get_scroll_speed()
	var best := -INF
	var goal: int = player.current_track
	for lane in 3:
		var worth := _worth(game, lane, speed) - absi(lane - player.current_track) * 0.4
		if worth > best:
			best = worth
			goal = lane
	if goal != player.current_track:
		_press("left" if goal < player.current_track else "right", 9)
		return
	var ahead := _first(game, goal, speed * 0.42)
	if ahead and ahead.color_name != player.current_color and ahead.bounds().end.y < 1.4:
		_press("jump", 12)
	elif ahead and ahead.color_name == player.current_color and ahead.bounds().end.y < 1.4 and randf() < 0.03:
		_press("jump", 12)
	elif not player.is_on_floor() and player.velocity.y < 0.0:
		var below := _first(game, goal, speed * 0.12)
		if below and below.color_name == player.current_color:
			_press("slam", 12)

func _press(action: String, pause: int) -> void:
	Input.action_press(action)
	_held = action
	_next_move = _frame + pause

func _worth(game: Node, lane: int, speed: float) -> float:
	var total := 0.0
	var reach := speed * 2.2
	for obstacle in game.terrain._obstacles_ahead(reach):
		var box: AABB = obstacle.bounds()
		if not _in_lane(box, lane):
			continue
		var near := 1.0 - clampf(-box.end.z / reach, 0.0, 1.0)
		if obstacle.color_name == game.player.current_color:
			total += 1.5 * near
		else:
			total -= (2.0 if box.end.y < 1.4 else 6.0) * near
	for block in game.terrain.terrain_belt:
		for area in block.find_children("*", "Area3D", true, false):
			if area.get_parent() is StaticBody3D or area.global_position.z > 0.0 or area.global_position.z < -reach:
				continue
			if absf(area.global_position.x - LANES[lane]) < 0.8:
				total += 2.5 * (1.0 + area.global_position.z / reach)
	return total

func _first(game: Node, lane: int, reach: float) -> Node:
	var found: Node = null
	for obstacle in game.terrain._obstacles_ahead(reach + 3.0):
		var box: AABB = obstacle.bounds()
		if _in_lane(box, lane) and box.end.z > -reach - 0.5 and (found == null or box.end.z > found.bounds().end.z):
			found = obstacle
	return found

func _in_lane(box: AABB, lane: int) -> bool:
	return box.position.x < LANES[lane] + 0.5 and box.end.x > LANES[lane] - 0.5
