extends CharacterBody3D
class_name PlayerController

@export_range(0.1, 20.0, 0.1) var move_speed: float = 5.5
@export_range(1.0, 40.0, 0.5) var acceleration: float = 18.0
@export_range(1.0, 12.0, 0.1) var jump_velocity: float = 5.2
@export_range(1.0, 30.0, 0.5) var turn_speed: float = 12.0

@onready var visuals: Node3D = $Visuals
@onready var camera: Camera3D = $Camera3D

var gravity: float = 9.8


func _ready() -> void:
	gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	camera.look_at(global_position + Vector3(0.0, 0.9, 0.0), Vector3.UP)


func _physics_process(delta: float) -> void:
	var input_vector: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)
	var move_direction := Vector3(input_vector.x, 0.0, input_vector.y)

	if move_direction.length_squared() > 0.001:
		move_direction = move_direction.normalized()
		var target_yaw := atan2(-move_direction.x, -move_direction.z)
		visuals.rotation.y = lerp_angle(
			visuals.rotation.y,
			target_yaw,
			minf(turn_speed * delta, 1.0)
		)

	var target_velocity := move_direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	else:
		velocity.y -= gravity * delta

	move_and_slide()
