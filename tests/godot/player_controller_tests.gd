extends SceneTree
## Headless checks for tuning, pure movement math, scene boundaries, and world integration.

const PlayerController = preload("res://scripts/player/player_controller.gd")
const CameraRig = preload("res://scripts/player/third_person_camera_rig.gd")
const MOVEMENT_CONFIG_PATH := "res://resources/player/default_player_movement.tres"
const PLAYER_SCENE_PATH := "res://scenes/player/player.tscn"
const WORLD_SCENE_PATH := "res://scenes/world/world.tscn"
const TERRAIN_EXTENSION_PATH := "res://addons/terrain_3d/terrain.gdextension"

var _assertion_count: int = 0
var _failure_count: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_movement_configuration()
	_test_horizontal_velocity_math()
	_test_camera_pitch_clamp()
	_test_player_scene_contract()
	await _test_world_composition_and_runtime_movement()

	print(
		"Player controller tests: %d assertions, %d failures."
		% [_assertion_count, _failure_count]
	)
	quit(0 if _failure_count == 0 else 1)


func _expect(condition: bool, description: String) -> void:
	_assertion_count += 1
	if condition:
		return
	_failure_count += 1
	printerr("FAIL: " + description)


func _test_movement_configuration() -> void:
	var config := ResourceLoader.load(MOVEMENT_CONFIG_PATH) as PlayerMovementConfig
	_expect(config != null, "The default movement tuning resource must load.")
	if config == null:
		return

	_expect(config.is_valid(), "Default movement tuning values must be valid.")
	_expect(is_equal_approx(config.speed_for(false, false), 4.5), "Walking speed must use the configured value.")
	_expect(is_equal_approx(config.speed_for(false, true), 7.0), "Sprinting speed must use the configured value.")
	_expect(is_equal_approx(config.speed_for(true, true), 2.2), "Crouching must take priority over sprinting.")
	_expect(config.crouching_height < config.standing_height, "Crouch height must be lower than standing height.")


func _test_horizontal_velocity_math() -> void:
	var accelerated := PlayerController.calculate_horizontal_velocity(
		Vector3.ZERO,
		Vector3(0.0, 0.0, -1.0),
		5.0,
		10.0,
		20.0,
		0.1
	)
	_expect(is_equal_approx(accelerated.z, -1.0), "Horizontal acceleration must approach the target deterministically.")

	var diagonal := PlayerController.calculate_horizontal_velocity(
		Vector3.ZERO,
		Vector3(1.0, 0.0, -1.0).normalized(),
		5.0,
		10.0,
		20.0,
		1.0
	)
	_expect(diagonal.length() <= 5.001, "Diagonal input must not exceed the configured maximum speed.")

	var decelerated := PlayerController.calculate_horizontal_velocity(
		Vector3(0.0, 0.0, -2.0),
		Vector3.ZERO,
		5.0,
		10.0,
		20.0,
		0.1
	)
	_expect(decelerated.is_zero_approx(), "No-input movement must decelerate to rest.")


func _test_camera_pitch_clamp() -> void:
	_expect(
		is_equal_approx(CameraRig.clamp_pitch_degrees(-90.0, -55.0, 35.0), -55.0),
		"Camera pitch must clamp at its lower limit."
	)
	_expect(
		is_equal_approx(CameraRig.clamp_pitch_degrees(90.0, -55.0, 35.0), 35.0),
		"Camera pitch must clamp at its upper limit."
	)
	_expect(
		is_equal_approx(CameraRig.clamp_pitch_degrees(10.0, -55.0, 35.0), 10.0),
		"Camera pitch inside the limits must remain unchanged."
	)


func _test_player_scene_contract() -> void:
	var player_scene := ResourceLoader.load(PLAYER_SCENE_PATH) as PackedScene
	_expect(player_scene != null, "The player scene must load as a PackedScene.")
	if player_scene == null:
		return

	var player := player_scene.instantiate() as CharacterBody3D
	_expect(player != null, "The player scene root must be CharacterBody3D.")
	if player == null:
		return

	var collision := player.get_node_or_null("CollisionShape3D") as CollisionShape3D
	_expect(collision != null, "The player scene must provide a collision shape.")
	if collision != null:
		_expect(collision.shape is CapsuleShape3D, "The player collider must be a capsule.")

	_expect(player.get_node_or_null("VisualRoot/PlaceholderBody") is MeshInstance3D, "A replaceable visual placeholder must exist.")
	_expect(player.get_node_or_null("CameraRig/SpringArm3D") is SpringArm3D, "The follow camera must use a separate SpringArm3D rig.")
	_expect(player.get_node_or_null("CameraRig/SpringArm3D/Camera3D") is Camera3D, "The camera must be a direct child of SpringArm3D.")
	player.free()


func _test_world_composition_and_runtime_movement() -> void:
	var extension_path := ProjectSettings.globalize_path(TERRAIN_EXTENSION_PATH)
	if not ClassDB.class_exists("Terrain3D"):
		var load_status: int = GDExtensionManager.load_extension(extension_path)
		_expect(
			load_status == 0 or load_status == 2,
			"Terrain3D native extension must load before world integration tests."
		)
		if load_status != 0 and load_status != 2:
			return

	var world_scene := ResourceLoader.load(WORLD_SCENE_PATH) as PackedScene
	_expect(world_scene != null, "The composed main world must load.")
	if world_scene == null:
		return

	var world := world_scene.instantiate() as Node3D
	_expect(world != null, "The main world root must be Node3D.")
	if world == null:
		return

	root.add_child(world)
	await process_frame
	await physics_frame

	var spawn_point := world.get_node_or_null("Actors/PlayerSpawnPoint") as Marker3D
	var player := world.get_node_or_null("Actors/Player") as CharacterBody3D
	var terrain := world.get_node_or_null("Regions/ValidationMeadow/TerrainRoot/Terrain3D")
	_expect(spawn_point != null, "World composition must include a deliberate PlayerSpawnPoint.")
	_expect(player != null, "World composition must instance the player under Actors.")
	_expect(terrain != null, "The player must be composed with the Terrain3D validation region.")
	if spawn_point == null or player == null or terrain == null:
		world.queue_free()
		await process_frame
		return

	var terrain_data: Object = terrain.get("data") as Object
	_expect(terrain_data != null, "The Terrain3D data resource must be available at runtime.")
	if terrain_data == null:
		world.queue_free()
		await process_frame
		return

	var expected_height: float = terrain_data.call("get_height", spawn_point.global_position)
	_expect(is_finite(expected_height), "The selected spawn marker must lie inside the saved terrain data.")
	_expect(
		absf(player.global_position.y - (expected_height + 0.08)) < 0.1,
		"Player spawn elevation must be derived from Terrain3D height data."
	)

	for frame_index in range(12):
		await physics_frame
	print("PLAYER_STATE after_spawn position=", player.global_position, " grounded=", player.is_on_floor(), " velocity=", player.velocity)
	var start_position := player.global_position
	Input.action_press("move_forward")
	for frame_index in range(30):
		await physics_frame
	Input.action_release("move_forward")
	_expect(
		player.global_position.z < start_position.z - 0.2,
		"Camera-relative forward input must move the player through the physics runtime."
	)

	Input.action_press("crouch")
	for frame_index in range(15):
		await physics_frame
	Input.action_release("crouch")
	var player_collision := player.get_node("CollisionShape3D") as CollisionShape3D
	var crouched_shape := player_collision.shape as CapsuleShape3D
	_expect(
		crouched_shape.height < 1.8,
		"Crouch input must reduce the physical capsule height."
	)
	for frame_index in range(30):
		await physics_frame
	_expect(
		crouched_shape.height > 1.75,
		"The player must return to standing height when clearance is available."
	)

	var grounded_frames := 0
	while not player.is_on_floor() and grounded_frames < 120:
		await physics_frame
		grounded_frames += 1
	print("PLAYER_STATE before_jump position=", player.global_position, " grounded=", player.is_on_floor(), " velocity=", player.velocity, " waited_frames=", grounded_frames)
	_expect(player.is_on_floor(), "The player must settle on the validation terrain before jump testing.")
	if player.is_on_floor():
		Input.action_press("jump")
		await physics_frame
		var jump_velocity := player.velocity.y
		Input.action_release("jump")
		_expect(jump_velocity > 0.0, "Jump input while grounded must apply upward velocity.")
	else:
		Input.action_release("jump")

	Input.action_release("move_forward")
	Input.action_release("move_backward")
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("sprint")
	Input.action_release("crouch")
	Input.action_release("jump")
	world.queue_free()
	await process_frame
