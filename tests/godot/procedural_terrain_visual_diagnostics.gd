extends SceneTree
## Exports comparable before/after heightfields and a slope diagnostic for CI review.

const Core = preload("res://addons/procedural_terrain_generator/procedural_terrain_generator_core.gd")
const EXTENSION_PATH := "res://addons/terrain_3d/terrain.gdextension"
const SCENE_PATH := "res://scenes/world/regions/validation_meadow.tscn"
const OUTPUT_DIR := "res://artifacts"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var extension_path := ProjectSettings.globalize_path(EXTENSION_PATH)
	if not ClassDB.class_exists("Terrain3D"):
		var load_status: int = GDExtensionManager.load_extension(extension_path)
		if load_status != 0 and load_status != 2:
			push_error("Could not load Terrain3D for before/after diagnostics.")
			quit(1)
			return

	var scene := ResourceLoader.load(SCENE_PATH) as PackedScene
	if scene == null:
		push_error("Could not load the original validation meadow for diagnostics.")
		quit(1)
		return
	var region_root := scene.instantiate() as Node3D
	root.add_child(region_root)
	current_scene = region_root
	await process_frame

	var terrain := region_root.get_node_or_null("TerrainRoot/Terrain3D")
	if terrain == null:
		push_error("The original validation meadow has no Terrain3D node.")
		quit(1)
		return
	var data: Object = terrain.get("data") as Object
	if data == null or int(data.call("get_region_count")) < 1:
		push_error("The original meadow terrain data could not be loaded.")
		quit(1)
		return

	var before_image: Image = data.call(
		"layered_to_image",
		ClassDB.class_get_integer_constant("Terrain3DRegion", "TYPE_HEIGHT")
	)
	var before_range: Vector2 = data.call("get_height_range")
	var generated: Dictionary = Core.generate(Core.default_settings())
	var after_image: Image = generated["height_map"]
	var metrics: Dictionary = generated["metrics"]
	var shared_low := minf(before_range.x, float(metrics["minimum_m"]))
	var shared_high := maxf(before_range.y, float(metrics["maximum_m"]))

	var absolute_output := ProjectSettings.globalize_path(OUTPUT_DIR)
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(absolute_output)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		push_error("Could not create the diagnostics output directory.")
		quit(1)
		return

	if not _save_height_preview(before_image, OUTPUT_DIR.path_join("validation_meadow_before.png"), shared_low, shared_high):
		quit(1)
		return
	if not _save_height_preview(after_image, OUTPUT_DIR.path_join("validation_meadow_after.png"), shared_low, shared_high):
		quit(1)
		return
	if not _save_slope_preview(generated, OUTPUT_DIR.path_join("validation_meadow_slope.png")):
		quit(1)
		return
	if not _save_landform_preview(generated, OUTPUT_DIR.path_join("validation_meadow_landforms.png")):
		quit(1)
		return

	print(
		"HEIGHTFIELD_DIAGNOSTICS before_relief_m=", absf(before_range.y - before_range.x),
		" after_relief_m=", metrics["total_relief_m"],
		" slope_p95_degrees=", metrics["slope_p95_degrees"],
		" gentle_fraction=", metrics["fraction_slope_at_most_15_degrees"],
		" designed_flat_coverage=", metrics["flat_area_coverage_ratio"],
		" designed_semi_flat_coverage=", metrics["semi_flat_area_coverage_ratio"],
		" designed_combined_coverage=", metrics["designed_flat_semi_coverage_ratio"],
		" largest_flat_component=", metrics["flat_area_largest_component_fraction"],
		" flat_p95_slope_degrees=", metrics["flat_area_p95_slope_degrees"],
		" semi_flat_p95_slope_degrees=", metrics["semi_flat_area_p95_slope_degrees"]
	)
	quit(0)


func _save_height_preview(source: Image, output_path: String, low: float, high: float) -> bool:
	if source == null or source.is_empty():
		push_error("Heightfield diagnostic image is empty.")
		return false
	var output := Image.create_empty(
		source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8
	)
	var denominator := maxf(0.001, high - low)
	for y in range(source.get_height()):
		for x in range(source.get_width()):
			var value := clampf((source.get_pixel(x, y).r - low) / denominator, 0.0, 1.0)
			output.set_pixel(x, y, Color(value, value, value, 1.0))
	var save_error := output.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save heightfield diagnostic: " + output_path)
		return false
	return true


func _save_slope_preview(generated: Dictionary, output_path: String) -> bool:
	var slopes: PackedFloat32Array = generated["slope"]
	var width := int(generated["width"])
	var height := int(generated["height"])
	var output := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	var maximum_radians := deg_to_rad(25.0)
	for index in range(slopes.size()):
		var value := clampf(float(slopes[index]) / maximum_radians, 0.0, 1.0)
		var x := index % width
		var y := int(index / width)
		output.set_pixel(x, y, Color(value, value, value, 1.0))
	var save_error := output.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save slope diagnostic: " + output_path)
		return false
	return true



func _save_landform_preview(generated: Dictionary, output_path: String) -> bool:
	var flat_mask: PackedByteArray = generated["flat_area_mask"]
	var semi_mask: PackedByteArray = generated["semi_flat_area_mask"]
	var width := int(generated["width"])
	var height := int(generated["height"])
	var output := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	for index in range(flat_mask.size()):
		var color := Color(0.12, 0.14, 0.16, 1.0)
		if semi_mask[index] != 0:
			color = Color(0.20, 0.48, 0.88, 1.0)
		if flat_mask[index] != 0:
			color = Color(0.26, 0.72, 0.36, 1.0)
		output.set_pixel(index % width, int(index / width), color)
	var save_error := output.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save landform coverage diagnostic: " + output_path)
		return false
	return true
