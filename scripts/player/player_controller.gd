class_name PlayerController
extends CharacterBody3D
## Baseline third-person movement. Input is camera-relative and uses project actions.

@export var movement_config: PlayerMovementConfig
@export var camera_rig_path: NodePath = ^"CameraRig"
@export var terrain_path: NodePath = ^"../../Regions/ValidationMeadow/TerrainRoot/Terrain3D"
@export var spawn_point_path: NodePath = ^"../PlayerSpawnPoint"

@onready var _collision_shape: CollisionShape3D = $CollisionShape3D
@onready var _visual_root: Node3D = $VisualRoot
@onready var _camera_rig: ThirdPersonCameraRig = get_node_or_null(camera_rig_path) as ThirdPersonCameraRig

var _capsule_shape: CapsuleShape3D
var _current_height: float = 1.8
var _is_crouched: bool = false


static func calculate_horizontal_velocity(
	current_velocity: Vector3,
	wish_direction: Vector3,
	target_speed: float,
	acceleration_rate: float,
	deceleration_rate: float,
	delta: float
) -> Vector3:
	var flat_direction := Vector3(wish_direction.x, 0.0, wish_direction.z)
	var input_strength := minf(flat_direction.length(), 1.0)
	var target_velocity := Vector3.ZERO
	if input_strength > 0.0001:
		target_velocity = flat_direction.normalized() * target_speed * input_strength
	var rate := acceleration_rate if input_strength > 0.0001 else deceleration_rate
	var flat_velocity := Vector3(current_velocity.x, 0.0, current_velocity.z)
	return flat_velocity.move_toward(
		target_velocity,
		maxf(rate, 0.0) * maxf(delta, 0.0)
	)


static func calculate_vertical_velocity(
	current_vertical_velocity: float,
	is_grounded: bool,
	is_crouching: bool,
	jump_pressed: bool,
	gravity: float,
	jump_velocity: float,
	delta: float
) -> float:
	if is_grounded:
		if current_vertical_velocity < 0.0:
			current_vertical_velocity = 0.0
		if jump_pressed and not is_crouching:
			return jump_velocity
		return current_vertical_velocity
	return current_vertical_velocity - maxf(gravity, 0.0) * maxf(delta, 0.0)


func _ready() -> void:
	if movement_config == null:
		movement_config = PlayerMovementConfig.new()
	if not movement_config.is_valid():
		push_error("PlayerMovementConfig contains invalid movement or collision values.")
		set_physics_process(false)
		return

	var source_shape := _collision_shape.shape as CapsuleShape3D
	if source_shape == null:
		push_error("Player CollisionShape3D must use a CapsuleShape3D.")
		set_physics_process(false)
		return
	_capsule_shape = source_shape.duplicate() as CapsuleShape3D
	_collision_shape.shape = _capsule_shape

	_current_height = movement_config.standing_height
	_apply_body_height()
	floor_snap_length = movement_config.floor_snap_length
	floor_max_angle = deg_to_rad(movement_config.maximum_slope_degrees)
	floor_constant_speed = true

	call_deferred("_place_at_spawn")


func _physics_process(delta: float) -> void:
	_update_crouch_state()
	_update_capsule_height(delta)

	var move_input := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)
	var movement_basis := (
		_camera_rig.get_movement_basis()
		if _camera_rig != null
		else Basis(Vector3.UP, global_rotation.y)
	)
	var wish_direction := movement_basis * Vector3(move_input.x, 0.0, move_input.y)
	var is_sprinting := Input.is_action_pressed("sprint") and not _is_crouched
	var target_speed := movement_config.speed_for(_is_crouched, is_sprinting)
	var horizontal_velocity := calculate_horizontal_velocity(
		velocity,
		wish_direction,
		target_speed,
		movement_config.acceleration,
		movement_config.deceleration,
		delta
	)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z
	velocity.y = calculate_vertical_velocity(
		velocity.y,
		is_on_floor(),
		_is_crouched,
		Input.is_action_just_pressed("jump"),
		movement_config.gravity,
		movement_config.jump_velocity,
		delta
	)

	if is_on_floor() and velocity.y <= 0.0:
		_try_step_up(horizontal_velocity * delta)
	move_and_slide()

	if wish_direction.length_squared() > 0.001:
		var facing_direction := wish_direction.normalized()
		var target_yaw := atan2(-facing_direction.x, -facing_direction.z)
		_visual_root.rotation.y = lerp_angle(
			_visual_root.rotation.y,
			target_yaw,
			1.0 - exp(-movement_config.rotation_speed * delta)
		)


func _try_step_up(horizontal_motion: Vector3) -> bool:
	if movement_config.step_height <= 0.0 or horizontal_motion.length_squared() < 0.000001:
		return false

	var obstacle_collision := KinematicCollision3D.new()
	if not test_move(global_transform, horizontal_motion, obstacle_collision):
		return false

	# The capsule's rounded lower edge can contact the vertical face above floor level.
	var impact_height := obstacle_collision.get_position().y - global_position.y
	if impact_height <= 0.08 or impact_height > movement_config.step_height + safe_margin:
		return false

	var upward_motion := Vector3.UP * movement_config.step_height
	if test_move(global_transform, upward_motion):
		return false

	# Probe far enough beyond the face to confirm that a real landing surface exists.
	# The actual CharacterBody3D movement still uses this frame's unmodified velocity.
	var probe_distance := maxf(
		horizontal_motion.length(),
		movement_config.step_height + safe_margin * 2.0
	)
	var horizontal_probe := horizontal_motion.normalized() * probe_distance
	var raised_transform := global_transform.translated(upward_motion)
	if test_move(raised_transform, horizontal_probe):
		return false

	var landing_collision := KinematicCollision3D.new()
	var downward_motion := Vector3.DOWN * (
		movement_config.step_height + floor_snap_length + safe_margin * 2.0
	)
	var landing_transform := raised_transform.translated(horizontal_probe)
	if not test_move(landing_transform, downward_motion, landing_collision):
		return false
	if landing_collision.get_normal().dot(Vector3.UP) < cos(floor_max_angle):
		return false

	var rise_height := landing_collision.get_position().y - global_position.y
	if rise_height <= 0.05 or rise_height > movement_config.step_height + safe_margin:
		return false

	global_position.y += rise_height
	return true


func _update_crouch_state() -> void:
	if Input.is_action_pressed("crouch"):
		_is_crouched = true
	elif _is_crouched and _can_stand_up():
		_is_crouched = false


func _update_capsule_height(delta: float) -> void:
	var target_height := (
		movement_config.crouching_height
		if _is_crouched
		else movement_config.standing_height
	)
	_current_height = move_toward(
		_current_height,
		target_height,
		movement_config.crouch_transition_speed * delta
	)
	_apply_body_height()


func _apply_body_height() -> void:
	if _capsule_shape == null:
		return
	_capsule_shape.height = _current_height
	_collision_shape.position.y = _current_height * 0.5
	_visual_root.scale.y = _current_height / movement_config.standing_height


func _can_stand_up() -> bool:
	if get_world_3d() == null or _capsule_shape == null:
		return true

	var standing_shape := CapsuleShape3D.new()
	standing_shape.radius = _capsule_shape.radius
	standing_shape.height = movement_config.standing_height

	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = standing_shape
	query.transform = global_transform * Transform3D(
		Basis.IDENTITY,
		Vector3.UP * (movement_config.standing_height * 0.5 + movement_config.stand_clearance)
	)
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _place_at_spawn() -> void:
	var spawn_point := get_node_or_null(spawn_point_path) as Marker3D
	var terrain := get_node_or_null(terrain_path)
	if spawn_point == null:
		push_error("PlayerSpawnPoint could not be found. Check spawn_point_path.")
		return
	if terrain == null:
		push_error("Terrain3D could not be found. Check terrain_path.")
		return

	var terrain_data: Object = terrain.get("data") as Object
	if terrain_data == null:
		push_error("Terrain3D data is not ready; player spawn placement was skipped.")
		return

	var spawn_position := spawn_point.global_position
	var surface_height: float = terrain_data.call("get_surface_height", spawn_position)
	if not is_finite(surface_height):
		push_error("PlayerSpawnPoint is outside valid Terrain3D height data.")
		return

	global_position = Vector3(
		spawn_position.x,
		surface_height + movement_config.spawn_clearance,
		spawn_position.z
	)
	velocity = Vector3.ZERO
