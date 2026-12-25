class_name PlayerSkin
extends Node
## The false color the player appears to have. It is never the true one, except with easier colors,
## where the player shows its true color.
##
## Everything that shows the player's color follows this node: its cube, trail, puffs and burst, the
## color word in the HUD and the pickups tinted like the player. Only the word itself names the true
## color, which is Player.current_color and decides what the player can smash.

signal material_changed(material: ShaderMaterial)
signal tint_changed(tint: Color)

var material: ShaderMaterial
## The false color at full brightness, for effects and text.
var tint := Color.WHITE
var pseudo_color := ""

## Picks the look that goes with a new true color.
func show_for(true_color: String) -> void:
	pseudo_color = true_color if Settings.easier_colors else ColorUtil.random_name_except(true_color)
	material = ColorUtil.material_for(pseudo_color)
	tint = ColorUtil.vivid(pseudo_color)
	material_changed.emit(material)
	tint_changed.emit(tint)
