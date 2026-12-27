class_name Player
extends CharacterBody3D
## Locomotion, input and pickup routing.
##
## The player's visual effects, its sounds and its score live in sibling components on child nodes
## -- see trail.gd, puff_emitter.gd, sfx_player.gd and score_keeper.gd.

const JUMP_VELOCITY := 5.5
const SLAM_BOUNCE_MULTIPLIER := 1.5  # applied to JUMP_VELOCITY when a slam destroys an obstacle
const TRACK_POSITIONS := [-2.0, 0.0, 2.0]  # Left, Center, Right tracks along the X-axis
# Downward kick when slamming. Was gravity * 100.0 * delta, which made the slam twice as strong
# at 30fps as at 60; this is that expression's value at 60fps, applied as a one-off impulse.
const SLAM_IMPULSE := 20.0
const MOVE_SPEED := 7.5 # Rate of exponential smoothing between tracks
const DOUBLE_JUMP_DURATION := 5.0
const FLIGHT_DURATION := 10.0
const FLIGHT_HEIGHT := 2.0
const SHIELD_DURATION := 10.0
const TRACK_REACHED := 0.1  # closer than this to the track, the player is no longer changing it

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_slamming: bool = false
var is_levitating: bool = false  # currently hovering; flight.active means the power-up is held
var air_jump_used: bool = false  # reset on landing, so double jump grants one jump per airtime
var current_track = 1  # Start at the center track (0 = left, 1 = center, 2 = right)
var is_paused: bool = false
var _sliding_past: Obstacle  # a strafing obstacle with nowhere to push the player to

@onready var sfx: PlayerSfx = $Sfx
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var mesh: MeshInstance3D = $Tilt/Mesh
@onready var ramp_rider: RampRider = $Tilt
@onready var sensor: ObstacleSensor = $ObstacleSensor
@onready var score: ScoreKeeper = $Score
@onready var puff: PuffEmitter = $PuffParticles
@onready var trail: PlayerTrail = $Trail
@onready var burst: ColorBurst = $ColorBurst
@onready var skin: PlayerSkin = $Skin
@onready var bubble: ShieldBubble = $ShieldBubble

var double_jump: TimedEffect
var flight: TimedEffect
var shield: TimedEffect  # survives one crash while it is active

# Group -> handler for everything the player can pick up. Adding a collectible type means adding
# an entry and a one-line handler rather than another branch in an if/elif chain.
var _pickup_handlers: Dictionary = {}

## The color of obstacles the player can smash. What the player looks like is up to its skin.
var current_color = ""

## How obstacles break. An id from Cosmetics.
var destruction: String = Cosmetics.DEFAULTS[Cosmetics.DESTRUCTION]

## The run's score. Owned by the ScoreKeeper; forwarded because other systems ask the player.
var points: float:
	get: return score.points

signal lose()
signal start_game()
signal pause()
signal unpause()
signal match_color(color_name: String)
signal color_clear(color_name: String)
signal effect_started(effect: TimedEffect)
signal effect_ended(effect: TimedEffect)
signal collision_with_obstacle()
signal slam_ended()
signal points_changed(total: float, modifier: float)
signal color_changed(color_name: String)
signal tint_changed(tint: Color)

func _ready():
	skin.body_material_changed.connect(_on_skin_material_changed)
	skin.tint_changed.connect(_on_skin_tint_changed)
	wear_equipped()
	Profiles.changed.connect(wear_equipped)
	change_color(ColorUtil.random_name())
	Settings.easier_colors_changed.connect(func() -> void: change_color(current_color))
	set_physics_process(false)  # Disable player processing until game starts

	score.changed.connect(points_changed.emit)

	double_jump = TimedEffect.attach(self, "Double Jump")
	flight = TimedEffect.attach(self, "Flight")
	shield = TimedEffect.attach(self, "Shield")
	for effect in [double_jump, flight, shield]:
		effect.activated.connect(effect_started.emit)
		effect.expired.connect(effect_ended.emit)
	flight.expired.connect(_on_flight_expired)
	shield.timeout.connect(bubble.fade_out)

	_pickup_handlers = {
		&"color-change": _pickup_color_change,
		&"color-match": _pickup_color_match,
		&"double-jump": _pickup_double_jump,
		&"color-clear": _pickup_color_clear,
		&"flight": _pickup_flight,
		&"shield": _pickup_shield,
	}

## The UI owns the start button, but the player owns the decision to start moving.
func _on_game_started(_is_restart: bool) -> void:
	set_physics_process(true)
	start_game.emit()

func change_color(target_color: String):
	current_color = target_color
	skin.show_for(current_color)
	color_changed.emit(current_color)

## Shows what the active profile has chosen.
func wear_equipped() -> void:
	for kind: String in Cosmetics.DEFAULTS:
		wear(Profiles.active.equipped(kind))

## Shows an item without equipping it, for the shop's preview too.
func wear(id: String) -> void:
	var item: Dictionary = Cosmetics.ITEMS[id]
	match item.kind:
		Cosmetics.SKIN:
			skin.skin_id = id
		Cosmetics.SHAPE:
			mesh.mesh = Cosmetics.shape_mesh(id)
		Cosmetics.TRAIL:
			trail.shape = item.ribbon
		Cosmetics.DESTRUCTION:
			destruction = id

func _on_skin_material_changed(material: ShaderMaterial) -> void:
	mesh.material_override = material

func _on_skin_tint_changed(tint: Color) -> void:
	puff.set_tint(tint)
	trail.set_tint(tint)
	tint_changed.emit(tint)

func _physics_process(delta):
	if is_levitating:
		global_transform.origin.y = _smooth(global_transform.origin.y, FLIGHT_HEIGHT, MOVE_SPEED, delta)
	elif not _is_grounded():
		# Add gravity.
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("slam") and !is_slamming and not _is_grounded():
		is_slamming = true
		is_levitating = false
		velocity.y -= SLAM_IMPULSE
		puff.emit_preset(&"slam_start")

	# Handle jump.
	if _is_grounded():
		air_jump_used = false
		if is_slamming:
			_land_slam()

		# Not while bouncing off a slam: a plain jump would replace the higher bounce.
		if Input.is_action_just_pressed("jump") and velocity.y <= 0.0:
			animation_player.play("jump")
			puff.emit_preset(&"jump")
			sfx.play(&"jump")
			if flight.active:
				is_levitating = true
			else:
				velocity.y = JUMP_VELOCITY
	elif double_jump.active and not air_jump_used and Input.is_action_just_pressed("jump"):
		# One extra jump per airborne stretch, refreshed on landing -- not an unlimited supply
		# for the whole duration, which is what an unconsumed flag gave.
		air_jump_used = true
		animation_player.play("jump")
		puff.emit_preset(&"jump")
		sfx.play(&"jump")
		velocity.y = JUMP_VELOCITY

	# Handle track switching with input.
	if Input.is_action_just_pressed("left") and current_track > 0:
		current_track -= 1
		animation_player.play("left", 0.01)
		puff.emit_preset(&"lane_left")
		sfx.play(&"lane_change")
	elif Input.is_action_just_pressed("right") and current_track < TRACK_POSITIONS.size() - 1:
		current_track += 1
		animation_player.play("right", 0.01)
		puff.emit_preset(&"lane_right")
		sfx.play(&"lane_change")

	# Smoothly move towards the current track, and keep the player centered on the Z axis.
	global_transform.origin.x = _smooth(global_transform.origin.x, TRACK_POSITIONS[current_track], MOVE_SPEED, delta)
	global_transform.origin.z = _smooth(global_transform.origin.z, 0.0, MOVE_SPEED, delta)

	ramp_rider.climb()
	if not _touch_obstacles():
		return
	move_and_slide()
	ramp_rider.tilt(delta)

	trail.advance(delta)

func _is_grounded() -> bool:
	return is_on_floor() or ramp_rider.is_riding

## Direction of the track change in progress, or 0 when on a track.
func _heading() -> int:
	var left: float = TRACK_POSITIONS[current_track] - global_position.x
	return 0 if absf(left) < TRACK_REACHED else int(signf(left))

## Smashes, bounces off or crashes into whatever the player touches. False once the run is over.
func _touch_obstacles() -> bool:
	var heading := _heading()
	var blocking: Obstacle = null
	var fatal: Array[Obstacle] = []
	for obstacle in sensor.nearby():
		if obstacle == _sliding_past:
			continue
		match sensor.contact_with(obstacle, current_color, heading):
			ObstacleSensor.Contact.TAKE:
				_take(obstacle)
			ObstacleSensor.Contact.BLOCK:
				blocking = obstacle
			ObstacleSensor.Contact.CRASH:
				fatal.append(obstacle)
	if fatal and shield.active:
		_break_shield(fatal)
	elif fatal:
		collision_with_obstacle.emit()
		lose.emit()
		set_physics_process(false)
		return false
	if blocking:
		_bounce_off(blocking)
	return true

func _take(obstacle: Obstacle) -> void:
	collision_with_obstacle.emit()
	# Slamming into its side instead of its top still counts as a slam.
	var slammed := is_slamming
	if slammed:
		_end_slam()
	_destroy_obstacle(obstacle, slammed)

## The shield takes the crash, and with it everything the player crashed into at once.
func _break_shield(obstacles: Array[Obstacle]) -> void:
	collision_with_obstacle.emit()
	bubble.shatter(obstacles[0].bounds().get_center().clamp(middle() - Vector3.ONE, middle() + Vector3.ONE))
	shield.cancel()
	sfx.play(&"slam")
	for obstacle in obstacles:
		_destroy_obstacle(obstacle, false)

## Sends the player back to the track beside an obstacle of the wrong color. With no track to go to,
## when a strafing obstacle reaches the edge of the road, it just slides past.
func _bounce_off(obstacle: Obstacle) -> void:
	var side := signf(global_position.x - obstacle.bounds().get_center().x)
	var free_track := -1
	for track in TRACK_POSITIONS.size():
		var gap: float = (TRACK_POSITIONS[track] - global_position.x) * side
		if gap < TRACK_REACHED:
			continue  # under the obstacle, or behind it
		if free_track == -1 or gap < (TRACK_POSITIONS[free_track] - global_position.x) * side:
			free_track = track
	if free_track == -1:
		_sliding_past = obstacle
		add_collision_exception_with(obstacle)
		obstacle.tree_exiting.connect(remove_collision_exception_with.bind(obstacle))
		return
	current_track = free_track
	collision_with_obstacle.emit()
	animation_player.play("right" if side > 0.0 else "left", 0.01)
	puff.emit_preset(&"lane_right" if side > 0.0 else &"lane_left")
	sfx.play(&"lane_change")

func _land_slam() -> void:
	_end_slam()
	var landed_on := sensor.under_feet()
	var matching := landed_on.filter(func(obstacle: Obstacle) -> bool:
		return obstacle.color_name == current_color)
	for obstacle: Obstacle in matching:
		_destroy_obstacle(obstacle, true)
	if matching.is_empty() and not landed_on.is_empty():
		animation_player.play("jump", 0.1)

func _end_slam() -> void:
	animation_player.play("slam")
	puff.emit_preset(&"slam_land")
	sfx.play(&"slam")
	is_slamming = false
	slam_ended.emit()

## Frame-rate independent exponential smoothing. Plain lerp(a, b, rate * delta) converges faster
## the higher the frame rate, so lane changes felt different at 30fps and 144fps.
static func _smooth(from: float, to: float, rate: float, delta: float) -> float:
	return lerp(from, to, 1.0 - exp(-rate * delta))

## Pausing the whole tree freezes physics, the breaking obstacles and the camera shake together,
## which toggling only this node's physics never did. The UI drives it, because a paused player
## stops receiving input and so could not unpause itself.
func set_paused(value: bool) -> void:
	if is_paused == value:
		return
	is_paused = value
	get_tree().paused = value
	if value:
		pause.emit()
	else:
		unpause.emit()

func _on_hitbox_area_entered(area):
	for group in _pickup_handlers:
		if area.is_in_group(group):
			_collect(area, _pickup_handlers[group])
			return

## The middle of the cube. The player's own position is at its feet.
func middle() -> Vector3:
	return global_position + Vector3(0.0, 0.5, 0.0)

## Shared by running into an obstacle and slamming onto it.
func _destroy_obstacle(obstacle: Obstacle, bounce: bool) -> void:
	obstacle.destroy(destruction, middle())
	if bounce:
		velocity.y = JUMP_VELOCITY * SLAM_BOUNCE_MULTIPLIER
		sfx.play(&"slam_jump")  # only the slam path bounces
	# Scored first so the streak the SFX pitches itself to already counts this one.
	score.add(1.0)
	sfx.play_rising(&"score", _streak_step())

## Every collectible sounds the same, scores the same and frees itself; only the effect differs.
func _collect(area: Area3D, effect: Callable) -> void:
	# color-change boosts the multiplier, so the pickup runs before the score that reflects it.
	effect.call(area)
	score.add(1.0)
	sfx.play_rising(&"color_change", _streak_step())
	area.queue_free()

## The rising pitch is the reward for a boosted streak; at a 1x modifier every score sounds alike.
func _streak_step() -> int:
	return score.streak if score.modifier > 1.0 else 0

func _pickup_color_change(area: Area3D) -> void:
	if Settings.easier_colors:
		change_color((area as ColorChange).color_name)
	else:
		# Always a new color, or collecting one could change nothing.
		change_color(ColorUtil.random_name_except(current_color))
	burst.play(skin.tint, mesh)
	score.boost()

func _pickup_color_match(_area: Area3D) -> void:
	match_color.emit(current_color)

func _pickup_color_clear(_area: Area3D) -> void:
	color_clear.emit(current_color)

func _pickup_double_jump(_area: Area3D) -> void:
	double_jump.activate(DOUBLE_JUMP_DURATION)

func _pickup_flight(_area: Area3D) -> void:
	flight.activate(FLIGHT_DURATION)

func _pickup_shield(_area: Area3D) -> void:
	shield.activate(SHIELD_DURATION)
	bubble.raise(shield)

## Terrain effects such as color-clear score through the player so the streak multiplier applies.
func add_points(amount: float) -> void:
	score.add(amount)

func _on_animation_player_animation_finished(anim_name):
	match anim_name:
		"slam":
			is_slamming = false
			animation_player.play("idle", 0.5)
		_:
			animation_player.play("idle", 0.5)

func _on_flight_expired(_effect: TimedEffect) -> void:
	is_levitating = false
