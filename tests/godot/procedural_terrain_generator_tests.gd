extends SceneTree

const Core = preload("res://addons/procedural_terrain_generator/procedural_terrain_generator_core.gd")

var _assertions := 0
var _failures := 0


func _initialize() -> void:
	_test_determinism_and_seed_variation()
	_test_numeric_health_and_relief()
	_test_slope_distribution_and_local_extrema()
	_test_flat_and_semi_flat_composition()
	_test_world_space_border_continuity()
	print(
		"Procedural Terrain Generator tests: %d assertions, %d failures."
		% [_assertions, _failures]
	)
	quit(0 if _failures == 0 else 1)


func _expect(condition: bool, description: String) -> void:
	_assertions += 1
	if condition:
		return
	_failures += 1
	printerr("FAIL: " + description)


func _test_determinism_and_seed_variation() -> void:
	var settings := Core.default_settings()
	var first: Dictionary = Core.generate(settings)
	var second: Dictionary = Core.generate(settings)
	var first_heights: PackedFloat32Array = first["heights"]
	var second_heights: PackedFloat32Array = second["heights"]
	var identical := first_heights.size() == second_heights.size()
	for index in [0, 4096, 16384, 32768, 49152, 65535]:
		identical = identical and is_equal_approx(first_heights[index], second_heights[index])
	_expect(identical, "Identical seed/settings must reproduce identical samples.")

	var changed_settings := settings.duplicate()
	changed_settings["seed"] = int(settings["seed"]) + 1
	var changed: Dictionary = Core.generate(changed_settings)
	var changed_heights: PackedFloat32Array = changed["heights"]
	var different := false
	for index in [0, 4096, 16384, 32768, 49152, 65535]:
		if not is_equal_approx(first_heights[index], changed_heights[index]):
			different = true
			break
	_expect(different, "A different seed must produce different height samples.")


func _test_numeric_health_and_relief() -> void:
	var result: Dictionary = Core.generate(Core.default_settings())
	var heights: PackedFloat32Array = result["heights"]
	var finite := true
	for sample in heights:
		if is_nan(sample) or is_inf(sample):
			finite = false
			break
	_expect(finite, "All generated height samples must be finite.")

	var metrics: Dictionary = result["metrics"]
	var relief := float(metrics["total_relief_m"])
	_expect(relief >= 8.0 and relief <= 12.0,
		"Default meadow relief must remain between 8 m and 12 m. Got %.3f m." % relief)
	_expect(float(metrics["p95_m"]) > float(metrics["p05_m"]),
		"Elevation percentiles must report a non-flat distribution.")
	_expect(float(metrics["calibration_p98"]) > float(metrics["calibration_p02"]),
		"Global world-space calibration must have a valid range.")


func _test_slope_distribution_and_local_extrema() -> void:
	var result: Dictionary = Core.generate(Core.default_settings())
	var metrics: Dictionary = result["metrics"]
	_expect(float(metrics["slope_p95_degrees"]) <= 12.0,
		"Meadow p95 slope should be <=12 degrees. Got %.2f." % float(metrics["slope_p95_degrees"]))
	_expect(float(metrics["fraction_slope_at_most_15_degrees"]) >= 0.90,
		"At least 90 percent of the meadow should be <=15 degrees.")
	_expect(int(metrics["isolated_pit_count"]) <= 2,
		"Unintended isolated pits should be rare. Found %d." % int(metrics["isolated_pit_count"]))
	_expect(int(metrics["isolated_peak_count"]) <= 2,
		"Unintended isolated peaks should be rare. Found %d." % int(metrics["isolated_peak_count"]))
	_expect(float(metrics["max_neighbor_delta_m"]) <= 1.25,
		"Neighboring samples should not form abrupt height jumps.")


func _test_flat_and_semi_flat_composition() -> void:
	var result: Dictionary = Core.generate(Core.default_settings())
	var metrics: Dictionary = result["metrics"]
	var flat_coverage := float(metrics["flat_area_coverage_ratio"])
	var semi_coverage := float(metrics["semi_flat_area_coverage_ratio"])
	var combined_coverage := float(metrics["designed_flat_semi_coverage_ratio"])
	_expect(flat_coverage >= 0.20 and flat_coverage <= 0.30,
		"One broad connected near-flat plain should cover 20-30 percent. Got %.1f%%." % (flat_coverage * 100.0))
	_expect(semi_coverage >= 0.08 and semi_coverage <= 0.18,
		"Additional semi-flat areas should cover at least 8 percent. Got %.1f%%." % (semi_coverage * 100.0))
	_expect(combined_coverage >= 0.30 and combined_coverage <= 0.45,
		"Designed flat and semi-flat areas should cover 30-45 percent. Got %.1f%%." % (combined_coverage * 100.0))
	_expect(float(metrics["flat_area_largest_component_fraction"]) >= 0.20,
		"The main near-flat plain must be one connected component of at least 20 percent of the region.")
	_expect(float(metrics["semi_flat_area_largest_component_fraction"]) >= 0.04,
		"At least one semi-flat area must remain a spacious connected component.")
	_expect(float(metrics["flat_area_max_slope_degrees"]) <= 2.0,
		"The designated near-flat plain must remain within its 2-degree slope tolerance.")
	_expect(float(metrics["semi_flat_area_p95_slope_degrees"]) >= 2.0
		and float(metrics["semi_flat_area_p95_slope_degrees"]) <= 5.0,
		"The designated semi-flat areas must remain within the 2-5 degree target range.")
	_expect(float(metrics["semi_flat_area_max_slope_degrees"]) <= 5.0,
		"The maximum slope inside designated semi-flat cores must not exceed 5 degrees.")
	_expect(int(metrics["flat_area_component_count"]) >= 1,
		"The near-flat area component detector must report the main plain.")
	_expect(int(metrics["semi_flat_area_component_count"]) >= 1,
		"The semi-flat area component detector must report its open areas.")


func _test_world_space_border_continuity() -> void:
	var base_settings := Core.default_settings()
	var left: Dictionary = Core.generate(base_settings)
	var overlapping_settings := base_settings.duplicate()
	overlapping_settings["origin_x"] = 255.0
	var overlapping: Dictionary = Core.generate(overlapping_settings)
	var left_heights: PackedFloat32Array = left["heights"]
	var overlapping_heights: PackedFloat32Array = overlapping["heights"]
	var continuous := true
	for z in range(0, 256, 7):
		var left_edge := left_heights[z * 256 + 255]
		var same_world_sample := overlapping_heights[z * 256]
		if not is_equal_approx(left_edge, same_world_sample):
			continuous = false
			break
	_expect(continuous,
		"The same global coordinate must yield the same border sample in adjacent region builds.")
