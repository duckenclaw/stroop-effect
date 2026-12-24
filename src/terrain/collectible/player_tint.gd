class_name PlayerTint
extends Node
## Keeps the listed meshes in the player's current color.
##
## For pickups whose effect depends on that color (color-match, color-clear), so the player can see
## which color is about to be affected. Without a player, such as when the scene is opened on its
## own, the meshes keep the material they were authored with.

@export var meshes: Array[MeshInstance3D] = []


func _ready() -> void:
	var player := Game.player
	if player == null:
		return
	player.color_changed.connect(_apply)
	# The starting belt readies before the player has picked a color; the signal covers that case.
	if player.current_color != "":
		_apply(player.current_color)


func _apply(color_name: String) -> void:
	for mesh in meshes:
		mesh.material_override = ColorUtil.material_for(color_name)
