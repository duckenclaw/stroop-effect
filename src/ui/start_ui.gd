extends Control

signal game_start_requested

@onready var tutorial_panel: PanelContainer = $MarginContainer/TutorialPanel
@onready var menu_container: VBoxContainer = $MarginContainer/MenuContainer
@onready var options_panel: PanelContainer = $MarginContainer/OptionsPanel
@onready var profiles_panel: ProfilesPanel = $MarginContainer/ProfilesPanel
@onready var shop_panel: ShopPanel = $MarginContainer/ShopPanel
@onready var achievements_panel: AchievementsPanel = $MarginContainer/AchievementsPanel
@onready var profile_button: Button = $MarginContainer/MenuContainer/MoreButtons/ProfileButton
@onready var achievements_button: Button = $MarginContainer/MenuContainer/AchievementsButton
@onready var logo: TextureRect = $MarginContainer/Logo
@onready var signature_label: Label = $MarginContainer/MenuContainer/SignatureLabel
@onready var tutorial_label: RichTextLabel = $MarginContainer/TutorialPanel/MarginContainer/VBoxContainer/TutorialLabel
@onready var easier_colors_button: Button = $MarginContainer/OptionsPanel/MarginContainer/VBoxContainer/EasierColorsRow/Button
@onready var _panels: Array[PanelContainer] = [tutorial_panel, options_panel, profiles_panel, shop_panel, achievements_panel]
## Panel -> the button that opens it, which is selected again when the panel closes.
@onready var _openers: Dictionary[PanelContainer, Button] = {
	tutorial_panel: $MarginContainer/MenuContainer/Buttons/HowToPlayButton,
	options_panel: $MarginContainer/MenuContainer/Buttons/OptionsButton,
	profiles_panel: profile_button,
	shop_panel: $MarginContainer/MenuContainer/MoreButtons/ShopButton,
	achievements_panel: achievements_button,
}
@onready var _start_button: Button = $MarginContainer/MenuContainer/Buttons/StartButton
@onready var _shared_rules: String = tutorial_label.text

# Rainbow color palette
const RAINBOW_COLORS = [
	Color(1.0, 0.0, 0.0),      # Red
	Color(1.0, 0.5, 0.0),      # Orange
	Color(1.0, 1.0, 0.0),      # Yellow
	Color(0.0, 1.0, 0.0),      # Green
	Color(0.0, 0.5, 1.0),      # Light Blue
	Color(0.0, 0.0, 1.0),      # Blue
	Color(0.5, 0.0, 1.0),      # Purple
]

const BUTTON_SHIFT := 0.08  # Seconds per color shift on the selected button

## The logo is at most this large, and smaller when there is less room above the buttons.
const LOGO_SIZE := Vector2(560, 276)
const LOGO_GAP := 8.0

const TUTORIAL_FONT_MAX := 24
const TUTORIAL_FONT_MIN := 14

## The last rule of How to Play, which easier colors do not have.
const FALSE_COLOR_RULE := "\n5. Only the word counts! The color of the word and of your cube is there to trick you"

## Slider node name -> the audio bus it drives. Used to seed the sliders from the current bus
## volumes; the value_changed connections in start_ui.tscn carry the same index as a bind.
const SLIDER_BUSES := {"MasterSlider": 0, "MusicSlider": 1, "SFXSlider": 2}

var _elapsed := 0.0

func _ready() -> void:
	var sliders := $MarginContainer/OptionsPanel/MarginContainer/VBoxContainer
	for slider_name in SLIDER_BUSES:
		var bus: int = SLIDER_BUSES[slider_name]
		# Convert the bus volume from decibels to the sliders' 0-100 range.
		sliders.get_node(slider_name).set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(bus)) * 100.0)
	tutorial_label.resized.connect(_fit_tutorial_text)
	easier_colors_button.button_pressed = Settings.easier_colors
	easier_colors_button.toggled.connect(func(on: bool) -> void: Settings.easier_colors = on)
	Settings.easier_colors_changed.connect(_show_game_mode)
	_show_game_mode()
	Profiles.changed.connect(_show_profile)
	_show_profile()
	resized.connect(_fit_logo)
	UiFocus.grab.call_deferred(_start_button)

func _show_profile() -> void:
	profile_button.text = Profiles.active.name
	achievements_button.text = "Achievements %d/%d" % [Achievements.count_unlocked(), Achievements.LIST.size()]

func _show_game_mode() -> void:
	easier_colors_button.text = "On" if Settings.easier_colors else "Off"
	tutorial_label.text = _shared_rules + ("" if Settings.easier_colors else FALSE_COLOR_RULE)
	_fit_tutorial_text()

## The normal margins suit a desktop window. On a phone they leave the panels no room for their text.
func set_compact(compact: bool) -> void:
	_set_margins($MarginContainer, [12, 8] if compact else [64, 64])
	_set_margins(tutorial_panel.get_node(^"MarginContainer"), [24, 16] if compact else [50, 50])
	_set_margins(options_panel.get_node(^"MarginContainer"), [24, 6] if compact else [240, 40])
	_set_margins(profiles_panel.get_node(^"MarginContainer"), [24, 16] if compact else [240, 40])
	shop_panel.set_compact(compact)
	_set_margins(shop_panel.get_node(^"MarginContainer"), [12, 12] if compact else [40, 40])
	achievements_panel.set_compact(compact)
	_set_margins(achievements_panel.get_node(^"MarginContainer"), [20, 12] if compact else [80, 40])
	options_panel.get_node(^"MarginContainer/VBoxContainer").add_theme_constant_override("separation", 8 if compact else 20)
	_fit_logo()

func _fit_logo() -> void:
	var margins: MarginContainer = $MarginContainer
	var room := size - Vector2(
		margins.get_theme_constant("margin_left") + margins.get_theme_constant("margin_right"),
		margins.get_theme_constant("margin_top") + margins.get_theme_constant("margin_bottom"))
	room.y -= menu_container.get_combined_minimum_size().y + LOGO_GAP
	var fit := minf(1.0, minf(room.x / LOGO_SIZE.x, room.y / LOGO_SIZE.y))
	logo.custom_minimum_size = LOGO_SIZE * maxf(fit, 0.0)

func _set_margins(container: MarginContainer, amounts: Array) -> void:
	for side in ["left", "right"]:
		container.add_theme_constant_override("margin_" + side, amounts[0])
	for side in ["top", "bottom"]:
		container.add_theme_constant_override("margin_" + side, amounts[1])

## The largest text that fits its panel without scrolling.
func _fit_tutorial_text() -> void:
	for font_size in range(TUTORIAL_FONT_MAX, TUTORIAL_FONT_MIN - 1, -1):
		tutorial_label.add_theme_font_size_override("normal_font_size", font_size)
		if tutorial_label.get_content_height() <= tutorial_label.size.y:
			return

func _process(delta: float) -> void:
	_elapsed += delta
	_update_button_colors()

## Buttons answer is_hovered()/button_pressed themselves, so there is nothing to track between
## frames -- modulate is derived from the button's own state each frame.
func _update_button_colors() -> void:
	var active: Color = RAINBOW_COLORS[int(_elapsed / BUTTON_SHIFT) % RAINBOW_COLORS.size()]
	for button: Button in menu_container.find_children("*", "Button"):
		var lit := button.is_hovered() or button.button_pressed or button.has_focus(true)
		button.modulate = active if lit else Color.WHITE

func _on_start_button_pressed() -> void:
	game_start_requested.emit()

func _on_how_to_play_button_pressed() -> void:
	_show_panel(tutorial_panel)

func _on_close_button_pressed() -> void:
	_show_panel(null)

func _on_options_button_pressed() -> void:
	_show_panel(options_panel)

func _on_profile_button_pressed() -> void:
	_show_panel(profiles_panel)

func _on_shop_button_pressed() -> void:
	_show_panel(shop_panel)

func _on_achievements_button_pressed() -> void:
	_show_panel(achievements_panel)

func _on_options_back_pressed() -> void:
	_show_panel(null)

## Goes back to the menu. False if no panel was open.
func close_panel() -> bool:
	var was_open := _panels.any(func(panel: PanelContainer) -> bool: return panel.visible)
	_show_panel(null)
	return was_open

## Opens one panel over the menu, or goes back to the menu with null.
func _show_panel(panel: PanelContainer) -> void:
	var closed: PanelContainer = null
	for each in _panels:
		if each.visible and each != panel:
			closed = each
		each.visible = each == panel
	for item: Control in [menu_container, logo]:
		item.visible = panel == null
	if panel:
		UiFocus.grab(_first_control(panel))
	elif closed:
		UiFocus.grab(_openers[closed])

## What is selected when a panel opens.
func _first_control(panel: PanelContainer) -> Control:
	match panel:
		tutorial_panel:
			return tutorial_panel.get_node(^"MarginContainer/VBoxContainer/CloseButton")
		options_panel:
			return options_panel.get_node(^"MarginContainer/VBoxContainer/MasterSlider")
		profiles_panel:
			return profiles_panel.first_control()
		achievements_panel:
			return achievements_panel.first_control()
		_:
			return shop_panel.first_control()

func _on_volume_changed(value: float, bus: int) -> void:
	Settings.set_volume(bus, value / 100.0)
