class_name PlayerTint
extends Node
## Keeps the listed meshes in the color the player appears to have.
##
## For pickups whose effect depends on that color (color-match, color-clear), so the player can see
## which color is about to be affected. Without a player, such as when the scene is opened on its
## own, the meshes keep the material they were authored with.

@export var meshes: Array[MeshInstance3D] = []


func _ready() -> void:
	var player := Game.player
	if player == null:
		return
	# Looked up by path: the starting belt readies before the player does, so player.skin is not set
	# yet. The signal then delivers the first material.
	var skin: PlayerSkin = player.get_node(^"Skin")
	skin.material_changed.connect(_apply)
	if skin.material:
		_apply(skin.material)


func _apply(material: ShaderMaterial) -> void:
	for mesh in meshes:
		mesh.material_override = material
