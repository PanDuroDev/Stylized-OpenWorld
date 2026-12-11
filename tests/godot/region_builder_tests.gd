extends SceneTree

const RegionBuilderCore = preload("res://addons/world_region_builder/region_builder_core.gd")

var _assertion_count := 0
var _failure_count := 0


func _initialize() -> void:
	_test_region_name_validation()
	_test_creation_request_and_destination_collision()
	_test_template_validation()
	_test_scene_validation()

	print(
		"World Region Builder tests: %d assertions, %d failures."
		% [_assertion_count, _failure_count]
	)
	quit(0 if _failure_count == 0 else 1)


func _expect(condition: bool, description: String) -> void:
	_assertion_count += 1
	if condition:
		return

	_failure_count += 1
	printerr("FAIL: " + description)


func _test_region_name_validation() -> void:
	for valid_name in ["region_001", "forest2", "a", "north_forest_2"]:
		var result: Dictionary = RegionBuilderCore.validate_region_name(valid_name)
		_expect(result["ok"], "Expected region name to be valid: " + valid_name)

	var too_long := ""
	for index in range(RegionBuilderCore.MAX_REGION_NAME_LENGTH + 1):
		too_long += "a"

	var invalid_names := [
		"",
		"Forest",
		"forest-area",
		"two words",
		"../outside",
		"folder/region",
		"folder\\region",
		"_forest",
		"forest_",
		"two__words",
		" forest",
		"forest ",
		too_long,
	]
	for invalid_name in invalid_names:
		var result: Dictionary = RegionBuilderCore.validate_region_name(invalid_name)
		_expect(not result["ok"], "Expected region name to be rejected: " + invalid_name)


func _test_creation_request_and_destination_collision() -> void:
	var test_directory := "user://region_builder_tests"
	var absolute_directory := ProjectSettings.globalize_path(test_directory)
	DirAccess.make_dir_recursive_absolute(absolute_directory)

	var template := _make_valid_template()
	var output_path := test_directory.path_join("existing_region.tscn")
	var existing_file := FileAccess.open(output_path, FileAccess.WRITE)
	_expect(existing_file != null, "Could not create a destination-collision fixture.")
	if existing_file != null:
		existing_file.store_string("existing content")
		existing_file.close()

	var collision: Dictionary = RegionBuilderCore.validate_creation_request(
		"existing_region",
		output_path,
		template
	)
	_expect(not collision["ok"], "An existing scene destination must be rejected.")
	_expect(
		String(collision["message"]).contains("Nothing was overwritten"),
		"Collision status must confirm that existing content was preserved."
	)

	var directory_path := test_directory.path_join("existing_directory.tscn")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory_path))
	var directory_collision: Dictionary = RegionBuilderCore.validate_creation_request(
		"existing_directory",
		directory_path,
		template
	)
	_expect(
		not directory_collision["ok"],
		"An existing directory at the scene destination must be rejected."
	)

	var valid_request: Dictionary = RegionBuilderCore.validate_creation_request(
		"new_region",
		test_directory.path_join("new_region.tscn"),
		template
	)
	_expect(valid_request["ok"], "A valid region creation request should pass.")

	var invalid_name_request: Dictionary = RegionBuilderCore.validate_creation_request(
		"../outside",
		test_directory.path_join("outside.tscn"),
		template
	)
	_expect(not invalid_name_request["ok"], "Path-manipulating region names must be rejected.")

	var missing_template: Dictionary = RegionBuilderCore.validate_creation_request(
		"no_template",
		test_directory.path_join("no_template.tscn"),
		null
	)
	_expect(not missing_template["ok"], "A missing template must reject region creation.")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(output_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory_path))
	DirAccess.remove_absolute(absolute_directory)


func _test_template_validation() -> void:
	var valid_template := _make_valid_template()
	var valid_result: Dictionary = RegionBuilderCore.validate_template(valid_template)
	_expect(valid_result["ok"], "The shared region template should pass validation.")

	var invalid_root := Node2D.new()
	var invalid_root_scene := PackedScene.new()
	var invalid_root_pack_error := invalid_root_scene.pack(invalid_root)
	invalid_root.free()
	_expect(invalid_root_pack_error == OK, "Could not create invalid-root template fixture.")
	var invalid_root_result: Dictionary = RegionBuilderCore.validate_template(
		invalid_root_scene
	)
	_expect(not invalid_root_result["ok"], "A non-Node3D template root must be rejected.")

	var incomplete_root := Node3D.new()
	incomplete_root.name = "IncompleteTemplate"
	var only_terrain := Node3D.new()
	only_terrain.name = "TerrainRoot"
	incomplete_root.add_child(only_terrain)
	only_terrain.owner = incomplete_root
	var incomplete_scene := PackedScene.new()
	var incomplete_pack_error := incomplete_scene.pack(incomplete_root)
	incomplete_root.free()
	_expect(incomplete_pack_error == OK, "Could not create incomplete template fixture.")
	var incomplete_result: Dictionary = RegionBuilderCore.validate_template(
		incomplete_scene
	)
	_expect(not incomplete_result["ok"], "A template missing required roots must be rejected.")

	var invalid_child_root := Node3D.new()
	invalid_child_root.name = "InvalidChildTemplate"
	for child_name in RegionBuilderCore.REQUIRED_TEMPLATE_CHILDREN:
		var child: Node
		if child_name == "PropsRoot":
			child = Node2D.new()
		else:
			child = Node3D.new()
		child.name = child_name
		invalid_child_root.add_child(child)
		child.owner = invalid_child_root

	var invalid_child_scene := PackedScene.new()
	var invalid_child_pack_error := invalid_child_scene.pack(invalid_child_root)
	invalid_child_root.free()
	_expect(invalid_child_pack_error == OK, "Could not create invalid-child template fixture.")
	var invalid_child_result: Dictionary = RegionBuilderCore.validate_template(
		invalid_child_scene
	)
	_expect(
		not invalid_child_result["ok"],
		"A template child with the wrong node type must be rejected."
	)

	var missing_template_result: Dictionary = RegionBuilderCore.validate_template(null)
	_expect(not missing_template_result["ok"], "A null template must be rejected.")


func _test_scene_validation() -> void:
	var no_scene_result: Dictionary = RegionBuilderCore.validate_scene_root(null)
	_expect(not no_scene_result["ok"], "No open scene must be reported as invalid.")

	var missing_regions_root := Node3D.new()
	var missing_regions_result: Dictionary = RegionBuilderCore.validate_scene_root(
		missing_regions_root
	)
	_expect(not missing_regions_result["ok"], "A missing Regions container must fail.")
	missing_regions_root.free()

	var wrong_container_root := Node3D.new()
	var wrong_container := Node2D.new()
	wrong_container.name = "Regions"
	wrong_container_root.add_child(wrong_container)
	var wrong_container_result: Dictionary = RegionBuilderCore.validate_scene_root(
		wrong_container_root
	)
	_expect(not wrong_container_result["ok"], "A non-Node3D Regions container must fail.")
	wrong_container_root.free()

	var empty_world := Node3D.new()
	var empty_regions := Node3D.new()
	empty_regions.name = "Regions"
	empty_world.add_child(empty_regions)
	var empty_result: Dictionary = RegionBuilderCore.validate_scene_root(empty_world)
	_expect(empty_result["ok"], "A valid empty Regions container should pass.")
	_expect(empty_result["region_count"] == 0, "An empty container should report zero regions.")
	empty_world.free()

	var populated_world := Node3D.new()
	var populated_regions := Node3D.new()
	populated_regions.name = "Regions"
	populated_world.add_child(populated_regions)
	for region_index in range(2):
		var region := Node3D.new()
		region.name = "Region%d" % region_index
		populated_regions.add_child(region)
	var populated_result: Dictionary = RegionBuilderCore.validate_scene_root(
		populated_world
	)
	_expect(populated_result["ok"], "A valid non-empty Regions container should pass.")
	_expect(
		populated_result["region_count"] == 2,
		"A populated container should report its direct region count."
	)
	populated_world.free()

	var invalid_child_world := Node3D.new()
	var invalid_child_regions := Node3D.new()
	invalid_child_regions.name = "Regions"
	invalid_child_world.add_child(invalid_child_regions)
	invalid_child_regions.add_child(Node2D.new())
	var invalid_child_result: Dictionary = RegionBuilderCore.validate_scene_root(
		invalid_child_world
	)
	_expect(
		not invalid_child_result["ok"],
		"A region child that is not Node3D must be rejected."
	)
	invalid_child_world.free()


func _make_valid_template() -> PackedScene:
	var root := Node3D.new()
	root.name = "WorldRegionTemplate"
	for child_name in RegionBuilderCore.REQUIRED_TEMPLATE_CHILDREN:
		var child := Node3D.new()
		child.name = child_name
		root.add_child(child)
		child.owner = root

	var scene := PackedScene.new()
	var pack_error := scene.pack(root)
	root.free()
	_expect(pack_error == OK, "Could not create valid region template fixture.")
	return scene
