extends SceneTree
## Opens the committed validation region and checks its actual Terrain3D data.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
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

	var vegetation_asset: Object = assets.call("get_mesh_asset", 0) as Object
	if vegetation_asset == null or int(vegetation_asset.call("get_instance_count")) < 64:
		push_error("The Terrain3D vegetation instancer did not load the expected instances.")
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
		" vegetation_instances=", vegetation_asset.call("get_instance_count")
	)
	quit(0)
