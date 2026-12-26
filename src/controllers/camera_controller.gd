class_name CameraController
extends Camera3D

# Menu and gameplay camera positions/rotations
const MENU_POSITION := Vector3(-2.0, 2.0, -2.0)
const MENU_ROTATION := Vector3(-25.0, -135.0, 0.0)  # In degrees
const GAMEPLAY_POSITION := Vector3(0.0, 4.0, 4.0)
const GAMEPLAY_ROTATION := Vector3(-25.0, 0.0, 0.0)  # In degrees
## In the shop, from behind and beside the cube, so that its trail is in view.
const SHOP_POSITION := Vector3(-2.3, 1.7, 3.0)
const SHOP_TARGET := Vector3(0.0, 0.4, 0.9)
const SHOP_DURATION := 0.4
const TRANSITION_DURATION := 0.8  # Smooth transition time in seconds

# Screen shake constants
const TRAUMA_DECAY := 1.5  # Trauma reduction per second
const MAX_OFFSET := 0.3  # Maximum position offset in units
const MAX_ROTATION := 3.0  # Maximum rotation offset in degrees

# Screen shake state
var trauma := 0.0  # Current trauma level (0.0 to 1.0)
var base_position := Vector3.ZERO  # Pose the shake offsets are measured from
var base_rotation := Vector3.ZERO

# While the menu-to-gameplay tween runs it owns position/rotation_degrees outright. Shaking during
# the transition would fight it, and updating base_* up front made any trauma snap the camera
# straight to the gameplay pose.
var _is_transitioning := false
var _menu_flight: Tween

## Half the track plus a margin, and the camera's distance to the player along its view direction.
## On a narrow (portrait) screen the view widens until this much track fits.
const VISIBLE_HALF_WIDTH := 3.2
const PLAYER_DEPTH := 5.1

@onready var _default_fov := fov

signal transition_complete

func _ready():
	# Set camera to menu position at startup
	position = MENU_POSITION
	rotation_degrees = MENU_ROTATION
	base_position = position
	base_rotation = rotation_degrees
	get_viewport().size_changed.connect(_fit_track)
	_fit_track()
	# Nothing to shake yet; add_trauma() turns processing back on when there is.
	set_process(false)

## fov is vertical, so a portrait screen would cut off the outer lanes. Landscape is unaffected.
func _fit_track() -> void:
	var size := get_viewport().get_visible_rect().size
	var needed := rad_to_deg(2.0 * atan(VISIBLE_HALF_WIDTH / PLAYER_DEPTH * size.y / size.x))
	fov = maxf(_default_fov, needed)

## Flies to the shop's view. `shift` moves the picture to keep the cube in view beside the panel.
func show_shop(shift: Vector2) -> void:
	var aim := Basis.looking_at(SHOP_TARGET - SHOP_POSITION).get_rotation_quaternion()
	_fly_in_menu(SHOP_POSITION, aim, shift)

func show_menu() -> void:
	_fly_in_menu(MENU_POSITION, Quaternion.from_euler(MENU_ROTATION * PI / 180.0), Vector2.ZERO)

func _fly_in_menu(to: Vector3, aim: Quaternion, shift: Vector2) -> void:
	if _menu_flight:
		_menu_flight.kill()
	_menu_flight = create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	_menu_flight.tween_property(self, "position", to, SHOP_DURATION)
	_menu_flight.tween_property(self, "quaternion", aim, SHOP_DURATION)
	_menu_flight.tween_property(self, "h_offset", shift.x, SHOP_DURATION)
	_menu_flight.tween_property(self, "v_offset", shift.y, SHOP_DURATION)

func transition_to_gameplay(is_restart: bool) -> void:
	if _menu_flight:
		_menu_flight.kill()
	h_offset = 0.0
	v_offset = 0.0
	if is_restart:
		position = GAMEPLAY_POSITION
		rotation_degrees = GAMEPLAY_ROTATION
		_on_transition_finished()
		return
	_is_transitioning = true
	var tween := create_tween()
	tween.set_parallel(true)  # Animate position and rotation simultaneously
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "position", GAMEPLAY_POSITION, TRANSITION_DURATION)
	tween.tween_property(self, "rotation_degrees", GAMEPLAY_ROTATION, TRANSITION_DURATION)
	tween.finished.connect(_on_transition_finished)

func _on_transition_finished() -> void:
	# Adopt the pose the tween actually landed on, then hand control back to the shake.
	base_position = GAMEPLAY_POSITION
	base_rotation = GAMEPLAY_ROTATION
	_is_transitioning = false
	set_process(trauma > 0.0)
	transition_complete.emit()

func _process(delta: float) -> void:
	if _is_transitioning:
		return

	trauma = maxf(trauma - TRAUMA_DECAY * delta, 0.0)
	if trauma <= 0.0:
		# One last write to settle back onto the base pose, then stop burning a frame callback for
		# the rest of the run.
		position = base_position
		rotation_degrees = base_rotation
		set_process(false)
		return

	# Trauma squared gives a smoother falloff than trauma alone.
	var shake_intensity := trauma * trauma
	position = base_position + _random_offset(MAX_OFFSET * shake_intensity)
	rotation_degrees = base_rotation + _random_offset(MAX_ROTATION * shake_intensity)

func _random_offset(magnitude: float) -> Vector3:
	return Vector3(
		randf_range(-1.0, 1.0) * magnitude,
		randf_range(-1.0, 1.0) * magnitude,
		randf_range(-1.0, 1.0) * magnitude,
	)

## Add trauma to the camera shake system. Amount should be between 0.0 and 1.0.
func add_trauma(amount: float) -> void:
	trauma = minf(trauma + amount, 1.0)
	if not _is_transitioning:
		set_process(true)

## Called when the player collides with a wrong-color obstacle.
func _on_collision_shake() -> void:
	add_trauma(0.45)

## Called when the player's slam ends.
func _on_slam_shake() -> void:
	add_trauma(0.35)
