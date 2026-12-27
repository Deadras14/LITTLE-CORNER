class_name ThirdPersonCamera
extends Node3D
## Smooth third-person orbit camera with SpringArm3D collision avoidance.
## Supports PC mouse orbit and Android touch-drag orbit.

@export var target_path: NodePath
@export var follow_speed: float = 12.0
@export var sensitivity: float = 0.28
@export var distance: float = 4.5:
	set(value):
		distance = clampf(value, 2.5, 8.0)
		if _spring_arm != null:
			_spring_arm.spring_length = distance
@export var height_offset: float = 1.6
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 30.0

var _target: Node3D
var _yaw: float = 0.0
var _pitch: float = -12.0
var _spring_arm: SpringArm3D
var _camera: Camera3D
var _mouse_orbit_active: bool = false


func _ready() -> void:
	top_level = true
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	elif get_parent() is Node3D:
		_target = get_parent() as Node3D

	_spring_arm = SpringArm3D.new()
	_spring_arm.name = "SpringArm3D"
	var shape := SphereShape3D.new()
	shape.radius = 0.22
	_spring_arm.shape = shape
	_spring_arm.spring_length = distance
	_spring_arm.margin = 0.15
	# Collide with world geometry (layer 1), exclude player (layer 2)
	_spring_arm.collision_mask = 1
	add_child(_spring_arm)

	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.fov = 62.0
	_camera.far = 250.0
	_camera.current = true
	_spring_arm.add_child(_camera)

	if _target != null:
		global_position = _target.global_position + Vector3(0.0, height_offset, 0.0)
	_apply_rotation()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT or mb.button_index == MOUSE_BUTTON_LEFT:
			_mouse_orbit_active = mb.pressed
	elif event is InputEventMouseMotion and _mouse_orbit_active:
		var mm := event as InputEventMouseMotion
		rotate_by_delta(mm.relative)
	elif event.is_action_pressed("camera_reset") and _target != null:
		reset_behind_target()


func _physics_process(delta: float) -> void:
	if _target == null:
		return
	var desired_pos := _target.global_position + Vector3(0.0, height_offset, 0.0)
	global_position = global_position.lerp(desired_pos, clampf(follow_speed * delta, 0.0, 1.0))


func rotate_by_delta(relative: Vector2) -> void:
	_yaw -= relative.x * sensitivity
	_pitch = clampf(_pitch - relative.y * sensitivity, min_pitch_deg, max_pitch_deg)
	_apply_rotation()


func reset_behind_target() -> void:
	if _target == null:
		return
	_yaw = rad_to_deg(_target.rotation.y)
	_pitch = -12.0
	_apply_rotation()


func get_camera() -> Camera3D:
	return _camera


func get_yaw_radians() -> float:
	return deg_to_rad(_yaw)


func _apply_rotation() -> void:
	rotation_degrees = Vector3(_pitch, _yaw, 0.0)
