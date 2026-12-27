extends SceneTree
## Stages the key art with the game's own models and renders it for every store image, without the logo.
##
##   HOME=<empty folder> godot --path . --script store/tools/key_art.gd -- <output folder>
##
## The cube has just turned red in a world that is still blue, as in the game when it picks up a new color.

## name -> [size, camera position, what it looks at, field of view]
const VIEWS := {
	"header": [Vector2i(920, 430), Vector3(-1.5, 0.75, 3.5), Vector3(-1.45, 1.35, -3.0), 50.0],
	"small": [Vector2i(462, 174), Vector3(-1.5, 0.75, 3.5), Vector3(-1.45, 1.35, -3.0), 50.0],
	"main": [Vector2i(1232, 706), Vector3(-1.3, 0.6, 3.5), Vector3(-1.35, 1.9, -3.0), 60.0],
	"vertical": [Vector2i(748, 896), Vector3(-0.9, 0.6, 3.7), Vector3(0.75, 2.5, -3.0), 66.0],
	"library_capsule": [Vector2i(600, 900), Vector3(-0.9, 0.6, 3.7), Vector3(0.8, 2.5, -3.0), 72.0],
	"itch_cover": [Vector2i(630, 500), Vector3(-0.9, 0.6, 3.7), Vector3(0.25, 3.1, -3.0), 62.0],
	"library_hero": [Vector2i(3840, 1240), Vector3(-1.5, 0.75, 4.2), Vector3(-0.6, 1.25, -3.0), 46.0],
}
## Quiet, because the store page's text goes on top.
const BACKGROUND_SIZE := Vector2i(1438, 810)

## obstacle, position, color
const BLOCKS := [
	["low_obstacle", Vector3(-2.1, 0.0, -2.6), "green"],
	["high_obstacle", Vector3(2.1, 0.0, -2.4), "blue"],
	["high_obstacle", Vector3(-0.1, 0.0, -5.4), "green"],
	["high_obstacle", Vector3(-2.1, 0.0, -7.5), "red"],
	["low_obstacle", Vector3(2.1, 0.0, -7.0), "green"],
	["high_obstacle", Vector3(0.0, 0.0, -10.5), "blue"],
	["high_obstacle", Vector3(2.1, 0.0, -12.0), "red"],
	["high_obstacle", Vector3(-2.1, 0.0, -13.0), "blue"],
	["wide_obstacle", Vector3(1.0, 0.0, -17.0), "green"],
	["high_obstacle", Vector3(-2.1, 0.0, -20.0), "green"],
	["ultrawide_obstacle", Vector3(0.0, 0.0, -25.0), "red"],
]
const BURST_MOMENT := 0.13  # seconds into the burst

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	change_scene_to_file("res://src/world.tscn")
	await create_timer(0.6).timeout
	var game := root.get_node("Game")
	var player: Node3D = game.player
	game.ui.get_parent().visible = false
	for block in game.terrain.terrain_belt:
		for child in block.get_children():
			if child is StaticBody3D or child is Node3D and child.scene_file_path.contains("collectible"):
				child.queue_free()
	_paint(player, "blue")
	await create_timer(1.5).timeout  # the world fades into the color
	player.visible = false
	await _render(out, "page_background", BACKGROUND_SIZE, Vector3(0.0, 4.0, 4.0), Vector3(0.0, 2.6, -8.0), 60.0)
	player.visible = true

	for block in BLOCKS:
		_place(block)
	player.position = Vector3(0.15, 0.95, 0.3)
	player.get_node("Tilt").rotation_degrees = Vector3(-16, 24, 10)
	player.tint_changed.disconnect(current_scene.get_node("WorldTint")._on_player_tint_changed)
	_paint(player, "red")
	player.burst.play(player.skin.tint, player.mesh)
	player.burst._ghost.hide()  # a still picture only shows it as a box around the cube
	await create_timer(BURST_MOMENT).timeout
	Engine.time_scale = 0.0
	paused = true

	for view_name: String in VIEWS:
		var view: Array = VIEWS[view_name]
		await _render(out, view_name, view[0], view[1], view[2], view[3])
	print("CHECK ok key art")
	quit()

func _render(out: String, view_name: String, size: Vector2i, from: Vector3, to: Vector3, fov: float) -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	viewport.world_3d = root.world_3d
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera := Camera3D.new()
	camera.fov = fov
	camera.far = 150.0
	camera.environment = root.get_node("Game").camera.environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(from, to)
	camera.make_current()
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png("%s/%s.png" % [out, view_name])
	viewport.queue_free()

func _paint(player: Node3D, color: String) -> void:
	var colors: Script = load("res://src/globals/color_util.gd")
	player.skin.pseudo_color = color
	player.skin.material = colors.material_for(color)
	player.skin.tint = colors.vivid(color)
	player.skin.body_material_changed.emit(player.skin.material)
	player.skin.tint_changed.emit(player.skin.tint)

func _place(block: Array) -> void:
	var obstacle: Node3D = load("res://src/terrain/obstacles/%s.tscn" % block[0]).instantiate()
	current_scene.add_child(obstacle)
	obstacle.position = block[1]
	obstacle.set_color(block[2])
