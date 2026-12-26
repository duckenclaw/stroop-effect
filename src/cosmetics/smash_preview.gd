class_name SmashPreview
extends Node3D
## Sends blocks at the cube on show in the shop, so it can smash them with the effect being tried.

const BLOCK := preload("res://src/terrain/obstacles/low_obstacle.tscn")
const START := -4.5  # how far ahead of the cube a block appears
const CONTACT := -1.1  # where the cube touches it
const PAUSE := 0.5  # between two blocks

var _block: Obstacle
var _wait := 0.0

func _ready() -> void:
	set_physics_process(false)

func start() -> void:
	stop()
	set_physics_process(true)

func stop() -> void:
	set_physics_process(false)
	_wait = 0.0
	if is_instance_valid(_block):
		_block.queue_free()
	_block = null

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_block):
		_wait -= delta
		if _wait <= 0.0:
			_send()
		return
	_block.position.z += Game.FALLBACK_SCROLL_SPEED * delta
	if _block.position.z >= CONTACT and not _block.is_destroyed:
		_block.destroy(Game.player.destruction, Game.player.middle())
		_wait = PAUSE

## The block has the color the cube seems to have: with no color word around, the true one would
## look like a mistake.
func _send() -> void:
	_block = BLOCK.instantiate()
	add_child(_block)
	_block.global_position = Game.player.global_position + Vector3(0.0, 0.0, START)
	_block.set_color(Game.player.skin.pseudo_color)
