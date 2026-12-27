class_name TerrainController
extends Node3D

## Points scored by terrain effects, rather than reaching into the player to add them directly.
signal points_awarded(amount: float)
## Fires as the player crosses a stage-change gate. current_stage flips earlier, when the gate is
## spawned at the far end of the belt, so anything the player should perceive -- the music -- waits
## for this instead.
signal stage_changed(stage: int)

@export var obstacle_materials: Array[ShaderMaterial] = []  # Drag and drop materials here in the editor

## Every terrain that can appear, with its weight.
@export var pool: TerrainPool

var terrain_belt: Array[MeshInstance3D] = []
var terrains_count: int = 0
## Metres of terrain that have scrolled past the player since the run started.
var distance: float = 0.0
var current_stage: int = 1
## The stage of the last gate the player went through. current_stage runs ahead of this.
var player_stage: int = 1
var is_progressing: bool = false
## Mirrored from the player's points_changed signal; only used to ramp speed and difficulty.
var score: float = 0.0
## Stage-change gates still ahead of the player, oldest first, as [block, stage] pairs.
var _stage_gates: Array = []
@export var terrain_velocity: float = 5.5
@export var terrain_velocity_increase: float = 0.0025
@export var num_terrain_blocks: int = 10
@export var deletion_offset: float = 10.0
@export var start_block: PackedScene = preload("res://src/terrain/terrains/special/terrain_free.tscn")
@export var color_change_block: PackedScene = preload("res://src/terrain/terrains/special/terrain_color_change.tscn")
@export var stage_change_block: PackedScene = preload("res://src/terrain/terrains/special/terrain_stage_change.tscn")
@export var color_change_frequency: int = 7
## Metres each stage lasts, from stage 1 on. Every stage past the end of the list is as long as the
## last one, so there is always a next stage.
@export var stage_lengths: Array[float] = [250.0, 250.0, 500.0]
@export_group("Difficulty")
## How much harder the mix of terrains gets over one stage. It rises gradually, not at the gate.
## See TerrainPool for what the number means.
@export var difficulty_per_stage: float = 0.5
@export var difficulty_per_point: float = 0.001
## Keeps a few easy terrains in the mix, however far the run goes.
@export var max_difficulty: float = 3.0
@export_group("Pickups")
## How far ahead the color pickups reach, in metres.
@export var color_match_range: float = 30.0
@export var color_clear_range: float = 60.0

func _ready() -> void:
	if obstacle_materials.is_empty():
		push_warning("No obstacle materials assigned. Obstacles will use their default materials.")
	_init_blocks(num_terrain_blocks)

func _physics_process(delta: float) -> void:
	if is_progressing:
		_progress_terrain(delta)

func _init_blocks(number_of_blocks: int) -> void:
	for block_index in number_of_blocks:
		var block
		if block_index == 0:
			block = start_block.instantiate()
			block.position.z = block.mesh.size.y/2
		elif block_index == 1:
			block = start_block.instantiate()
			_append_to_far_edge(terrain_belt[block_index-1], block)
		else:
			block = pool.pick(difficulty_at(-_far_edge(terrain_belt[block_index-1]))).instantiate()
			_append_to_far_edge(terrain_belt[block_index-1], block)
		add_child(block)
		terrain_belt.append(block)
		terrains_count += 1
		_assign_random_materials(block)  # Assign materials after adding block

func get_scroll_speed() -> float:
	# How fast the world slides past the player, in m/s. Zero while the game is not running so
	# effects that follow the ground (the player's trail, its puffs) freeze with the terrain.
	if not is_progressing:
		return 0.0
	return terrain_velocity + terrains_count/100.0

func _progress_terrain(delta: float) -> void:
	var scroll := get_scroll_speed()
	for block in terrain_belt:
		block.position.z += scroll * delta
	distance += scroll * delta
	_announce_passed_gates()

	if terrain_belt[0].position.z-deletion_offset >= terrain_belt[0].mesh.size.y/2:
		var last_terrain = terrain_belt[-1]
		var first_terrain = terrain_belt.pop_front()
		var block

		# The new block starts at the belt's far edge, so this is the distance the player will have
		# travelled when they reach it. The gate sits on that near edge, so a gate spawned here is
		# crossed at the first block boundary at or past the stage threshold.
		var arrival_distance: float = distance - _far_edge(last_terrain)
		var next_stage = _calculate_stage_from_distance(arrival_distance)

		if next_stage > current_stage:
			block = stage_change_block.instantiate()
			current_stage = next_stage
			_stage_gates.append([block, next_stage])
		elif terrains_count % color_change_frequency == 0:
			block = color_change_block.instantiate()
		else:
			block = pool.pick(difficulty_at(arrival_distance)).instantiate()

		_append_to_far_edge(last_terrain, block)
		add_child(block)
		terrain_belt.append(block)
		terrains_count += 1
		# Speed ramps with the score. Kept here rather than inside _append_to_far_edge, which
		# is a positioning helper and also runs while the starting belt is being built.
		terrain_velocity += score * terrain_velocity_increase
		_assign_random_materials(block)  # Assign materials after adding block
		first_terrain.queue_free()

## Emits stage_changed for every gate that has reached the player at z = 0. The gate model sits on
## the block's near edge, so that edge is what gets compared.
func _announce_passed_gates() -> void:
	while not _stage_gates.is_empty():
		var gate: MeshInstance3D = _stage_gates[0][0]
		if is_instance_valid(gate) and gate.position.z + gate.mesh.size.y/2 < 0.0:
			return  # still ahead; later gates are further ahead still
		var stage: int = _stage_gates.pop_front()[1]
		player_stage = stage
		stage_changed.emit(stage)

## z of the block's edge furthest from the player.
func _far_edge(block: MeshInstance3D) -> float:
	return block.position.z - block.mesh.size.y/2

func _append_to_far_edge(target_block: MeshInstance3D, appending_block: MeshInstance3D) -> void:
	appending_block.position.z = _far_edge(target_block) - appending_block.mesh.size.y/2

# Randomly assign colors to each obstacle within the block
func _assign_random_materials(block: Node) -> void:
	if obstacle_materials.is_empty():
		return
	for child in block.get_children():
		if child is Obstacle:
			child.set_color(random_color_name())

## Picks from the editor-configured material list so the palette stays controllable per project.
func random_color_name() -> String:
	if obstacle_materials.is_empty():
		return ColorUtil.random_name()
	return ColorUtil.name_of(obstacle_materials.pick_random())

func _on_player_lose():
	# Zeroing terrain_velocity alone left get_scroll_speed() returning terrains_count/100, so the
	# world kept sliding after death.
	_set_progressing(false)

func _on_game_started() -> void:
	_set_progressing(true)

func _on_player_pause() -> void:
	_set_progressing(false)

func _on_player_unpause() -> void:
	_set_progressing(true)

func _on_player_points_changed(total: float, _modifier: float) -> void:
	score = total

func _set_progressing(value: bool) -> void:
	is_progressing = value

## How hard the terrain that starts at `dist` should be. Rises with the distance and with the score.
func difficulty_at(dist: float) -> float:
	var stage := _calculate_stage_from_distance(dist)
	var stages_done := stage - 1 + inverse_lerp(stage_start(stage), stage_start(stage + 1), dist)
	return clampf(stages_done * difficulty_per_stage + score * difficulty_per_point, 0.0, max_difficulty)

func _calculate_stage_from_distance(dist: float) -> int:
	var stage := 1
	while dist >= stage_start(stage + 1):
		stage += 1
	return stage

## Distance at which a stage begins.
func stage_start(stage: int) -> float:
	var start := 0.0
	for i in stage - 1:
		start += maxf(stage_lengths[mini(i, stage_lengths.size() - 1)], 1.0)
	return start

## How far through its stage the player is, from 0 to 1.
func stage_progress() -> float:
	return clampf(inverse_lerp(stage_start(player_stage), stage_start(player_stage + 1), distance), 0.0, 1.0)

## Paints the obstacles just ahead in the player's color.
func _on_match_color(color_name: String):
	for obstacle in _obstacles_ahead(color_match_range):
		obstacle.set_color(color_name)

## Breaks the obstacles ahead that have the player's color, scoring each.
func _on_color_clear(color_name: String):
	for obstacle in _obstacles_ahead(color_clear_range):
		if obstacle.color_name == color_name:
			obstacle.destroy(Game.player.destruction, obstacle.bounds().get_center())
			points_awarded.emit(1.0)

## Obstacles up to `reach` metres in front of the player, who is always at z = 0. Measured from the
## player rather than in whole blocks, so the rest of the current block counts too.
func _obstacles_ahead(reach: float) -> Array[Obstacle]:
	var obstacles: Array[Obstacle] = []
	for block in terrain_belt:
		for child in block.get_children():
			if child is Obstacle and not child.is_destroyed \
					and child.global_position.z < 0.0 and child.global_position.z > -reach:
				obstacles.append(child)
	return obstacles
