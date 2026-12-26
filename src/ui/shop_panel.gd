class_name ShopPanel
extends PanelContainer
## Sells skins, shapes, trails and destruction effects for the points of the active profile.
##
## Pointing at an item, or moving to it with the keyboard or a gamepad, tries it on: the real cube
## stands beside the panel with its trail running, and smashes blocks to show a destruction effect.

signal closed

const WORN_COLOR := Color(1.0, 0.88, 0.25)
## The part of the screen the panel takes, on its left side or, held upright, at the bottom.
const WIDE_SHARE := 0.5
const TALL_SHARE := 0.5
## Where the cube goes to stay in view: metres the camera moves away from it.
const WIDE_SHIFT := Vector2(-1.6, 0.0)
const TALL_SHIFT := Vector2(0.05, -1.0)
## The text shrinks until the longest one fits its button in a small window.
const LONGEST_TEXT := "000 short"
const FONT_MAX := 18
const FONT_MIN := 8
const HEADING_FONT_MAX := 16
const TEXT_MARGIN := 12.0

@onready var _points_label: Label = $MarginContainer/Rows/Header/Points
@onready var _lists := {
	Cosmetics.SKIN: $MarginContainer/Rows/Items/Skins as VBoxContainer,
	Cosmetics.SHAPE: $MarginContainer/Rows/Items/Shapes as VBoxContainer,
	Cosmetics.TRAIL: $MarginContainer/Rows/Items/Trails as VBoxContainer,
	Cosmetics.DESTRUCTION: $MarginContainer/Rows/Items/Smashes as VBoxContainer,
}

var _buttons: Dictionary = {}
## The item that was pressed once. Buying takes a second press.
var _asked := ""
var _smash_preview := SmashPreview.new()

func _ready() -> void:
	for id: String in Cosmetics.ITEMS:
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 58)
		button.clip_text = true
		button.pressed.connect(_on_item_pressed.bind(id))
		button.focus_entered.connect(_try_on.bind(id))
		button.mouse_entered.connect(_try_on.bind(id))
		_lists[Cosmetics.ITEMS[id].kind].add_child(button)
		_buttons[id] = button
	add_child(_smash_preview)
	_lists[Cosmetics.SKIN].resized.connect(_fit_text)
	Profiles.changed.connect(_refresh)
	visibility_changed.connect(_on_visibility_changed)
	get_parent_control().resized.connect(_fit)
	set_physics_process(false)

func _on_visibility_changed() -> void:
	var shown := is_visible_in_tree()
	set_physics_process(shown)
	if shown:
		_asked = ""
		_refresh()
		_fit()
	elif Game.player and Game.camera:
		_smash_preview.stop()
		Game.camera.show_menu()
		Game.player.wear_equipped()
		Game.player.trail.clear()

## The run isn't moving yet, so the trail of the cube on show is driven from here.
func _physics_process(delta: float) -> void:
	Game.player.trail.advance(delta, Game.FALLBACK_SCROLL_SPEED)

func _fit() -> void:
	if not is_visible_in_tree():
		return
	var room := get_parent_control().size
	var wide := room.x > room.y
	custom_minimum_size = Vector2(room.x * WIDE_SHARE, 0.0) if wide else Vector2(0.0, room.y * TALL_SHARE)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if wide else Control.SIZE_FILL
	size_flags_vertical = Control.SIZE_FILL if wide else Control.SIZE_SHRINK_END
	Game.camera.show_shop(WIDE_SHIFT if wide else TALL_SHIFT)

## Small windows have no room to spare between the columns.
func set_compact(compact: bool) -> void:
	$MarginContainer/Rows/Items.add_theme_constant_override("separation", 6 if compact else 14)

func _fit_text() -> void:
	var room: float = _lists[Cosmetics.SKIN].size.x - TEXT_MARGIN
	var font := get_theme_default_font()
	var font_size := FONT_MAX
	while font_size > FONT_MIN and font.get_string_size(LONGEST_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
		font_size -= 1
	for button: Button in _buttons.values():
		button.add_theme_font_size_override("font_size", font_size)
	for list: VBoxContainer in _lists.values():
		var heading: Label = list.get_child(0)
		heading.clip_text = true  # or a long heading makes its column wider than the others
		heading.add_theme_font_size_override("font_size", mini(font_size + 2, HEADING_FONT_MAX))

func _refresh() -> void:
	if not is_visible_in_tree():
		return
	var profile := Profiles.active
	_points_label.text = "Points: %d" % profile.points
	for id: String in _buttons:
		var worn := profile.equipped(Cosmetics.ITEMS[id].kind) == id
		_buttons[id].text = "%s\n%s" % [Cosmetics.ITEMS[id].name, _state_of(id, profile, worn)]
		_buttons[id].modulate = WORN_COLOR if worn else Color.WHITE

func first_control() -> Control:
	return _buttons[Profiles.active.equipped(Cosmetics.SKIN)]

func _state_of(id: String, profile: PlayerProfile, worn: bool) -> String:
	var price: int = Cosmetics.ITEMS[id].price
	if worn:
		return "In use" if Cosmetics.ITEMS[id].kind == Cosmetics.DESTRUCTION else "Wearing"
	if profile.owns(id):
		return "Owned"
	if id != _asked:
		return "%d pts" % price
	return "Buy it?" if profile.points >= price else "%d short" % (price - profile.points)

func _try_on(id: String) -> void:
	if _asked and _asked != id:
		_asked = ""
		_refresh()
	Game.player.wear_equipped()
	Game.player.wear(id)
	if Cosmetics.ITEMS[id].kind == Cosmetics.DESTRUCTION:
		_smash_preview.start()
	else:
		_smash_preview.stop()

func _on_item_pressed(id: String) -> void:
	if Profiles.active.owns(id):
		Profiles.wear(id)
	elif _asked == id and Profiles.buy(id):
		Game.player.sfx.play(&"color_change")
	else:
		_asked = id
		_refresh()
		_try_on(id)  # a tap has no hover before it

func _on_back_pressed() -> void:
	closed.emit()
