class_name ThirdPersonCameraRig
extends Node3D
## Independent follow/orbit camera component for a replaceable player scene.

@export var target_path: NodePath = ^".."
@export_range(1.0, 30.0, 0.5) var follow_speed: float = 14.0
@export_range(0.0, 0.02, 0.0005) var mouse_sensitivity: float = 0.003
@export_range(-85.0, -1.0, 1.0) var minimum_pitch_degrees: float = -55.0
@export_range(1.0, 85.0, 1.0) var maximum_pitch_degrees: float = 35.0
@export_range(-45.0, 10.0, 1.0) var default_pitch_degrees: float = -12.0
@export_range(1.5, 10.0, 0.1) var default_distance: float = 4.5
@export_range(1.0, 3.0, 0.1) var minimum_distance: float = 2.0
@export_range(3.0, 12.0, 0.1) var maximum_distance: float = 8.0
@export_range(0.1, 2.0, 0.05) var zoom_step: float = 0.75
@export_range(0.5, 12.0, 0.5) var zoom_speed: float = 7.0
@export_range(0.5, 2.5, 0.05) var target_height: float = 1.4

@onready var _spring_arm: SpringArm3D = $SpringArm3D
@onready var _camera: Camera3D = $SpringArm3D/Camera3D

var _target: Node3D
var _yaw: float = 0.0
var _pitch: float = 0.0
var _target_distance: float = 4.5


static func clamp_pitch_degrees(
	pitch_degrees: float,
	minimum_degrees: float,
	maximum_degrees: float
) -> float:
	return clampf(pitch_degrees, minimum_degrees, maximum_degrees)


func _ready() -> void:
	_target = get_node_or_null(target_path) as Node3D
	if _target == null:
		push_error("CameraRig target could not be found. Check target_path.")
		set_process(false)
		set_process_unhandled_input(false)
		return

	var target_body := _target as CollisionObject3D
	if target_body != null:
		_spring_arm.add_excluded_object(target_body.get_rid())

	_yaw = _target.global_rotation.y
	_pitch = deg_to_rad(
		clamp_pitch_degrees(
			default_pitch_degrees,
			minimum_pitch_degrees,
			maximum_pitch_degrees
		)
	)
	_target_distance = clampf(default_distance, minimum_distance, maximum_distance)
	_spring_arm.spring_length = _target_distance
	global_position = _desired_follow_position()
	_apply_orbit_rotation()
	_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	if _target == null:
		return

	if Input.is_action_just_pressed("camera_zoom_in"):
		_target_distance = maxf(minimum_distance, _target_distance - zoom_step)
	if Input.is_action_just_pressed("camera_zoom_out"):
		_target_distance = minf(maximum_distance, _target_distance + zoom_step)
	if Input.is_action_just_pressed("camera_reset"):
		_yaw = _target.global_rotation.y
		_pitch = deg_to_rad(
			clamp_pitch_degrees(
				default_pitch_degrees,
				minimum_pitch_degrees,
				maximum_pitch_degrees
			)
		)
		_target_distance = clampf(default_distance, minimum_distance, maximum_distance)

	var follow_weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(_desired_follow_position(), follow_weight)
	_spring_arm.spring_length = move_toward(
		_spring_arm.spring_length,
		_target_distance,
		zoom_speed * delta
	)
	_apply_orbit_rotation()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		return

	if (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
		and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouse_motion := event as InputEventMouseMotion
		_yaw -= mouse_motion.relative.x * mouse_sensitivity
		var pitch_degrees := rad_to_deg(_pitch) - mouse_motion.relative.y * rad_to_deg(mouse_sensitivity)
		_pitch = deg_to_rad(
			clamp_pitch_degrees(
				pitch_degrees,
				minimum_pitch_degrees,
				maximum_pitch_degrees
			)
		)
		_apply_orbit_rotation()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func get_movement_basis() -> Basis:
	return Basis(Vector3.UP, _yaw)


func _desired_follow_position() -> Vector3:
	return _target.global_position + Vector3.UP * target_height


func _apply_orbit_rotation() -> void:
	rotation.y = _yaw
	_spring_arm.rotation.x = _pitch
