class_name PlayerController
extends CharacterBody3D
## Third-person CharacterBody3D controller supporting PC (WASD) and Mobile (VirtualJoystick).

signal interacted_with(interactable: InteractableComponent)

@export var walk_speed: float = 3.4
@export var run_speed: float = 6.0
@export var acceleration: float = 14.0
@export var deceleration: float = 16.0
@export var rotation_speed: float = 11.0
@export var jump_velocity: float = 5.4
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@onready var visual: CharacterVisual = $CharacterVisual
@onready var camera_rig: ThirdPersonCamera = $ThirdPersonCamera
@onready var interaction_detector: InteractionDetector = $InteractionDetector

var virtual_move_input: Vector2 = Vector2.ZERO
var virtual_sprint_active: bool = false
var movement_locked: bool = false

var _gravity: float = 9.8
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = true
var _interact_lock_timer: float = 0.0


func _ready() -> void:
	# Put player on collision layer 2 so SpringArm3D (mask 1) never collides with player
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.25
	floor_max_angle = deg_to_rad(46.0)
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))


func _unhandled_input(event: InputEvent) -> void:
	if movement_locked:
		return
	if event.is_action_pressed("jump"):
		request_jump()
	elif event.is_action_pressed("interact"):
		request_interact()


func _physics_process(delta: float) -> void:
	if _interact_lock_timer > 0.0:
		_interact_lock_timer -= delta

	var on_floor := is_on_floor()
	if on_floor:
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	# Gravity
	if not on_floor:
		velocity.y -= _gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	# Jump execution
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not movement_locked:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0

	# Combine PC keyboard & mobile virtual joystick
	var input_vec := _get_combined_move_input()
	var is_sprinting := Input.is_action_pressed("sprint") or virtual_sprint_active
	var target_speed := run_speed if is_sprinting else walk_speed

	var move_dir := _camera_relative_direction(input_vec)
	if move_dir.length_squared() > 0.001:
		var desired_vel := move_dir * target_speed
		velocity.x = move_toward(velocity.x, desired_vel.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, desired_vel.z, acceleration * delta)

		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(rotation_speed * delta, 0.0, 1.0))
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)

	move_and_slide()

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if visual != null and _interact_lock_timer <= 0.0:
		visual.update_locomotion(horiz_speed, is_sprinting, is_on_floor(), velocity.y)

	_was_on_floor = is_on_floor()


func request_jump() -> void:
	_jump_buffer_timer = jump_buffer_time


func request_interact() -> void:
	if movement_locked or interaction_detector == null:
		return
	var target := interaction_detector.trigger_interact(self)
	if target != null:
		if visual != null:
			visual.play_interact()
			_interact_lock_timer = 0.45
		interacted_with.emit(target)


func apply_profile(profile: PlayerProfileData) -> void:
	if profile == null:
		return
	if visual != null:
		visual.apply_profile(profile)
	if camera_rig != null:
		camera_rig.sensitivity = profile.camera_sensitivity
		camera_rig.distance = profile.camera_distance
		camera_rig.height_offset = profile.camera_height


func _get_combined_move_input() -> Vector2:
	if movement_locked:
		return Vector2.ZERO
	var kb := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if virtual_move_input.length_squared() > kb.length_squared():
		return virtual_move_input.limit_length(1.0)
	return kb.limit_length(1.0)


func _camera_relative_direction(input_vec: Vector2) -> Vector3:
	if input_vec.length_squared() < 0.001:
		return Vector3.ZERO
	var yaw := camera_rig.get_yaw_radians() if camera_rig != null else rotation.y
	var basis := Basis(Vector3.UP, yaw)
	var forward := -basis.z
	var right := basis.x
	var dir := (right * input_vec.x) + (forward * -input_vec.y)
	dir.y = 0.0
	return dir.normalized()
