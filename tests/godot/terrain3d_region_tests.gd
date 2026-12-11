extends SceneTree
## Opens the validation region and verifies saved Terrain3D maps and instancer data.


const EXTENSION_PATH := "res://addons/terrain_3d/terrain.gdextension"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var extension_path := ProjectSettings.globalize_path(EXTENSION_PATH)
	if not GDExtensionManager.is_extension_loaded(extension_path):
		var load_status: int = GDExtensionManager.load_extension(extension_path)
		if load_status != 0 and load_status != 2:
			push_error("Could not load Terrain3D GDExtension. Load status: " + str(load_status))
			quit(1)
			return

	var scene := ResourceLoader.load(
		"res://scenes/world/regions/validation_meadow.tscn"
	) as PackedScene
	if scene == null:
		push_error("The Terrain3D validation region scene is missing or unloadable.")
		quit(1)
		return

	var region_root := scene.instantiate() as Node3D
	if region_root == null:
		push_error("The validation region root is not Node3D.")
		quit(1)
		return

	var preview_camera := Camera3D.new()
	preview_camera.name = "ValidationPreviewCamera"
	preview_camera.position = Vector3(128.0, 150.0, 340.0)
	preview_camera.rotation_degrees = Vector3(-23.0, 0.0, 0.0)
	preview_camera.current = true
	root.add_child(preview_camera)

	root.add_child(region_root)
	current_scene = region_root
	await process_frame

	var terrain: Node = region_root.get_node_or_null("TerrainRoot/Terrain3D")
	if terrain == null or not terrain.is_class("Terrain3D"):
		push_error("The validation region does not contain a real Terrain3D node.")
		quit(1)
		return

	var version := str(terrain.call("get_version"))
	if not version.begins_with("1.1.0"):
		push_error("The region is not using Terrain3D 1.1.0.")
		quit(1)
		return

	var data: Object = terrain.get("data") as Object
	var assets: Object = terrain.get("assets") as Object
	if data == null or assets == null:
		push_error("The Terrain3D node did not load its data and assets resources.")
		quit(1)
		return

	var region_count: int = data.call("get_region_count")
	if region_count < 1:
		push_error("The Terrain3D node did not load any persisted terrain regions.")
		quit(1)
		return

	var height_range: Vector2 = data.call("get_height_range")
	if absf(height_range.y - height_range.x) < 5.0:
		push_error("The persisted height map does not contain useful elevation variation.")
		quit(1)
		return

	var texture_count: int = assets.call("get_texture_count")
	if texture_count < 2:
		push_error("The Terrain3D asset list does not contain two texture layers.")
		quit(1)
		return

	var mesh_count: int = assets.call("get_mesh_count")
	if mesh_count < 1:
		push_error("The Terrain3D asset list is missing its vegetation mesh asset.")
		quit(1)
		return

	var saved_vegetation_instances := _count_saved_instances(data, 0)
	if saved_vegetation_instances < 64:
		push_error(
			"The Terrain3D region did not reload the expected saved foliage transforms. "
			+ "Found: " + str(saved_vegetation_instances)
		)
		quit(1)
		return

	var data_directory := str(terrain.get("data_directory"))
	var absolute_data_path := ProjectSettings.globalize_path(data_directory)
	var data_dir := DirAccess.open(absolute_data_path)
	if data_dir == null:
		push_error("The Terrain3D data directory is missing: " + data_directory)
		quit(1)
		return

	var region_resource_found := false
	for file_name in data_dir.get_files():
		if file_name.ends_with(".res") or file_name.ends_with(".tres"):
			region_resource_found = true
			break
	if not region_resource_found:
		push_error("The Terrain3D data directory contains no persisted region resources.")
		quit(1)
		return

	print(
		"PASS: Terrain3D region loaded. region_count=", region_count,
		" height_span_m=", absf(height_range.y - height_range.x),
		" texture_layers=", texture_count,
		" saved_vegetation_transforms=", saved_vegetation_instances
	)
	quit(0)


func _count_saved_instances(data: Object, mesh_id: int) -> int:
	var active_regions: Array = data.call("get_regions_active")
	var total_instances := 0
	for region_variant in active_regions:
		var terrain_region: Object = region_variant as Object
		if terrain_region == null:
			continue

		var all_instances: Dictionary = terrain_region.get("instances")
		if not all_instances.has(mesh_id):
			continue

		var cells: Dictionary = all_instances[mesh_id]
		for cell_variant in cells.values():
			var cell_data: Array = cell_variant
			if cell_data.size() < 1:
				continue
			var transforms: Array = cell_data[0]
			total_instances += transforms.size()
	return total_instances
