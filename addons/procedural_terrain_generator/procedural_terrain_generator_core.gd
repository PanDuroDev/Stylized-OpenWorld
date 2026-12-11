@tool
extends RefCounted
class_name ProceduralTerrainGeneratorCore
## Deterministic low-relief heightfield synthesis. All samples are evaluated in world space.

const BORDER_PADDING := 12
const CALIBRATION_EXTENT := 4096.0
const CALIBRATION_STEP := 64.0


static func default_settings() -> Dictionary:
	return {
		"seed": 20261211,
		"width": 256,
		"height": 256,
		"origin_x": 0.0,
		"origin_z": 0.0,
		"vertex_spacing": 1.0,
		"relief_m": 11.0,
		"feature_scale": 160.0,
		"detail_strength": 0.15,
		"valley_strength": 0.8,
		"erosion_strength": 0.8,
		"valley_width": 42.0,
		"domain_warp_strength": 12.0,
		"edge_fade_m": 12.0,
	}


static func generate(settings: Dictionary) -> Dictionary:
	var width := maxi(8, int(settings.get("width", 256)))
	var height := maxi(8, int(settings.get("height", 256)))
	var spacing := maxf(0.125, float(settings.get("vertex_spacing", 1.0)))
	var origin_x := float(settings.get("origin_x", 0.0))
	var origin_z := float(settings.get("origin_z", 0.0))
	var seed_value := int(settings.get("seed", 20261211))
	var relief_m := clampf(float(settings.get("relief_m", 10.0)), 1.0, 80.0)
	var feature_scale := clampf(float(settings.get("feature_scale", 125.0)), 24.0, 2048.0)
	var detail_strength := clampf(float(settings.get("detail_strength", 0.15)), 0.0, 1.0)
	var valley_strength := clampf(float(settings.get("valley_strength", 0.8)), 0.0, 1.0)
	var erosion_strength := clampf(float(settings.get("erosion_strength", 0.8)), 0.0, 1.0)
	var valley_width := clampf(float(settings.get("valley_width", 42.0)), 8.0, 96.0)
	var warp_strength := clampf(float(settings.get("domain_warp_strength", 12.0)), 0.0, 48.0)
	var edge_fade := clampf(float(settings.get("edge_fade_m", 12.0)), 2.0, 64.0)

	var noises := _create_noises(seed_value, feature_scale)
	var padded_width := width + BORDER_PADDING * 2
	var padded_height := height + BORDER_PADDING * 2
	var padded_count := padded_width * padded_height
	var macro_field := PackedFloat32Array()
	var raw_field := PackedFloat32Array()
	var valley_field := PackedFloat32Array()
	macro_field.resize(padded_count)
	raw_field.resize(padded_count)
	valley_field.resize(padded_count)

	var phase := float(posmod(seed_value, 10007)) * 0.0017
	for z in range(padded_height):
		var world_z := origin_z + float(z - BORDER_PADDING) * spacing
		for x in range(padded_width):
			var world_x := origin_x + float(x - BORDER_PADDING) * spacing
			var warped := _warp_position(Vector2(world_x, world_z), noises, warp_strength)
			var broad := float(noises["broad"].get_noise_2d(warped.x, warped.y))
			var rolling := float(noises["rolling"].get_noise_2d(warped.x, warped.y))
			var ridge_sample := float(noises["ridge"].get_noise_2d(warped.x, warped.y))
			var ridge := (1.0 - absf(ridge_sample)) * 2.0 - 1.0
			var valleys := _valley_mask(
				world_x, world_z, warped, phase, valley_width, noises
			)
			var macro := broad * 0.76 + rolling * 0.14 + ridge * 0.015
			macro -= valleys * 0.045 * valley_strength
			var index := z * padded_width + x
			macro_field[index] = macro
			valley_field[index] = valleys

	# Secondary detail is attenuated on already-steep macro slopes.
	for z in range(1, padded_height - 1):
		for x in range(1, padded_width - 1):
			var index := z * padded_width + x
			var dx := (macro_field[index + 1] - macro_field[index - 1]) / (2.0 * spacing)
			var dz := (
				macro_field[index + padded_width] - macro_field[index - padded_width]
			) / (2.0 * spacing)
			var macro_slope := Vector2(dx, dz).length()
			var detail_mask := 1.0 - clampf(macro_slope / 0.24, 0.0, 1.0) * 0.65
			var world_x := origin_x + float(x - BORDER_PADDING) * spacing
			var world_z := origin_z + float(z - BORDER_PADDING) * spacing
			var warped := _warp_position(Vector2(world_x, world_z), noises, warp_strength)
			var detail := float(noises["detail"].get_noise_2d(warped.x, warped.y))
			raw_field[index] = macro_field[index] + detail * 0.02 * detail_strength * detail_mask

	# A small, stable hillslope-diffusion pass reduces isolated spikes and pits.
	var diffusion := 0.10 + erosion_strength * 0.16
	for _pass in range(10):
		var next_field := raw_field.duplicate()
		for z in range(1, padded_height - 1):
			for x in range(1, padded_width - 1):
				var index := z * padded_width + x
				var average := (
					raw_field[index - 1]
					+ raw_field[index + 1]
					+ raw_field[index - padded_width]
					+ raw_field[index + padded_width]
				) * 0.25
				next_field[index] = lerpf(raw_field[index], average, diffusion)
		raw_field = next_field

	var calibration := _build_global_calibration(noises, seed_value, phase, valley_width,
		valley_strength, warp_strength, detail_strength)
	var global_low := _percentile(calibration, 0.02)
	var global_high := _percentile(calibration, 0.98)
	var global_mid := (global_low + global_high) * 0.5
	var global_scale := relief_m / maxf(0.001, global_high - global_low)

	var local_values: Array[float] = []
	local_values.resize(width * height)
	for z in range(height):
		for x in range(width):
			var padded_index := (z + BORDER_PADDING) * padded_width + x + BORDER_PADDING
			local_values[z * width + x] = raw_field[padded_index]
	local_values.sort()
	var local_low := _percentile(local_values, 0.02)
	var local_high := _percentile(local_values, 0.98)
	var local_mid := (local_low + local_high) * 0.5
	var local_scale := relief_m / maxf(0.001, local_high - local_low)

	var heights := PackedFloat32Array()
	var valleys_out := PackedFloat32Array()
	heights.resize(width * height)
	valleys_out.resize(width * height)
	var height_map := Image.create_empty(width, height, false, Image.FORMAT_RF)

	for z in range(height):
		for x in range(width):
			var output_index := z * width + x
			var padded_index := (z + BORDER_PADDING) * padded_width + x + BORDER_PADDING
			var raw := float(raw_field[padded_index])
			var global_height := (raw - global_mid) * global_scale
			var local_height := (raw - local_mid) * local_scale
			var edge_distance := minf(
				minf(float(x), float(z)),
				minf(float(width - 1 - x), float(height - 1 - z))
			) * spacing
			var blend := smoothstep(0.0, edge_fade, edge_distance)
			var blended_height := lerpf(global_height, local_height, blend)
			var half_relief := relief_m * 0.5
			var final_height := half_relief * tanh(blended_height / half_relief)
			heights[output_index] = final_height
			valleys_out[output_index] = valley_field[padded_index]
			height_map.set_pixel(x, z, Color(final_height, 0.0, 0.0, 1.0))

	var surface := _derive_surface_maps(heights, width, height, spacing)
	var soil_blend := PackedFloat32Array()
	soil_blend.resize(width * height)
	for index in range(width * height):
		var slope_factor := clampf(float(surface["slope"][index]) / 0.38, 0.0, 1.0)
		var convexity := clampf(float(surface["curvature"][index]) / 0.025, 0.0, 1.0)
		var wetness := float(valleys_out[index])
		soil_blend[index] = clampf(
			slope_factor * 0.48 + convexity * 0.22 + (1.0 - wetness) * 0.08,
			0.0,
			0.62
		)

	var metrics := _summarize(heights, surface, width, height, spacing)
	metrics["calibration_p02"] = global_low
	metrics["calibration_p98"] = global_high
	metrics["local_raw_p02"] = local_low
	metrics["local_raw_p98"] = local_high
	return {
		"height_map": height_map,
		"heights": heights,
		"slope": surface["slope"],
		"curvature": surface["curvature"],
		"valley_mask": valleys_out,
		"soil_blend": soil_blend,
		"metrics": metrics,
		"width": width,
		"height": height,
		"origin_x": origin_x,
		"origin_z": origin_z,
		"vertex_spacing": spacing,
	}


static func _create_noises(seed_value: int, feature_scale: float) -> Dictionary:
	return {
		"broad": _make_noise(seed_value, 1.0 / feature_scale, 2, 0.48),
		"rolling": _make_noise(seed_value + 101, 1.0 / (feature_scale * 0.7), 2, 0.42),
		"ridge": _make_noise(seed_value + 211, 1.0 / (feature_scale * 1.1), 1, 0.5),
		"detail": _make_noise(seed_value + 307, 1.0 / (feature_scale * 0.45), 1, 0.45),
		"warp_x": _make_noise(seed_value + 401, 1.0 / 360.0, 2, 0.5),
		"warp_z": _make_noise(seed_value + 503, 1.0 / 360.0, 2, 0.5),
	}


static func _make_noise(seed_value: int, frequency: float, octaves: int, gain: float) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = frequency
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = octaves
	noise.fractal_lacunarity = 2.0
	noise.fractal_gain = gain
	return noise


static func _warp_position(point: Vector2, noises: Dictionary, strength: float) -> Vector2:
	if strength <= 0.0001:
		return point
	var warp_x: FastNoiseLite = noises["warp_x"]
	var warp_z: FastNoiseLite = noises["warp_z"]
	return point + Vector2(
		warp_x.get_noise_2d(point.x, point.y),
		warp_z.get_noise_2d(point.x, point.y)
	) * strength


static func _valley_mask(
	world_x: float,
	world_z: float,
	warped: Vector2,
	phase: float,
	width: float,
	noises: Dictionary
) -> float:
	var channel_a := (
		world_x * 0.22
		+ sin(world_x * 0.012 + phase) * 22.0
		+ float(noises["warp_z"].get_noise_2d(warped.x, warped.y)) * 9.0
	)
	var channel_b := (
		world_z * -0.18
		+ sin(world_z * 0.009 + phase * 1.7) * 25.0
		+ float(noises["warp_x"].get_noise_2d(warped.x, warped.y)) * 8.0
	)
	var distance_a := absf(world_z - channel_a)
	var distance_b := absf(world_x - channel_b)
	var mask_a := exp(-pow(distance_a / width, 2.0))
	var mask_b := exp(-pow(distance_b / (width * 0.82), 2.0)) * 0.68
	return maxf(mask_a, mask_b)


static func _build_global_calibration(
	noises: Dictionary,
	_seed_value: int,
	phase: float,
	valley_width: float,
	valley_strength: float,
	warp_strength: float,
	detail_strength: float
) -> Array[float]:
	var samples: Array[float] = []
	var sample_count := int(CALIBRATION_EXTENT / CALIBRATION_STEP) * 2 + 1
	for z in range(sample_count):
		var world_z := -CALIBRATION_EXTENT + float(z) * CALIBRATION_STEP
		for x in range(sample_count):
			var world_x := -CALIBRATION_EXTENT + float(x) * CALIBRATION_STEP
			var point := Vector2(world_x, world_z)
			var warped := _warp_position(point, noises, warp_strength)
			var broad := float(noises["broad"].get_noise_2d(warped.x, warped.y))
			var rolling := float(noises["rolling"].get_noise_2d(warped.x, warped.y))
			var ridge_sample := float(noises["ridge"].get_noise_2d(warped.x, warped.y))
			var ridge := (1.0 - absf(ridge_sample)) * 2.0 - 1.0
			var valleys := _valley_mask(
				world_x, world_z, warped, phase, valley_width, noises
			)
			var detail := float(noises["detail"].get_noise_2d(warped.x, warped.y))
			var raw := broad * 0.76 + rolling * 0.14 + ridge * 0.015
			raw -= valleys * 0.045 * valley_strength
			raw += detail * 0.02 * detail_strength * 0.8
			samples.append(raw)
	samples.sort()
	return samples


static func _derive_surface_maps(
	heights: PackedFloat32Array,
	width: int,
	height: int,
	spacing: float
) -> Dictionary:
	var slopes := PackedFloat32Array()
	var curvatures := PackedFloat32Array()
	slopes.resize(width * height)
	curvatures.resize(width * height)
	for z in range(height):
		for x in range(width):
			var index := z * width + x
			var left := heights[z * width + maxi(0, x - 1)]
			var right := heights[z * width + mini(width - 1, x + 1)]
			var up := heights[maxi(0, z - 1) * width + x]
			var down := heights[mini(height - 1, z + 1) * width + x]
			var dx := (right - left) / (2.0 * spacing)
			var dz := (down - up) / (2.0 * spacing)
			slopes[index] = atan(Vector2(dx, dz).length())
			var center := heights[index]
			var laplacian := (left + right + up + down - 4.0 * center) / (spacing * spacing)
			curvatures[index] = laplacian
	return {"slope": slopes, "curvature": curvatures}


static func _summarize(
	heights: PackedFloat32Array,
	surface: Dictionary,
	width: int,
	height: int,
	spacing: float
) -> Dictionary:
	var values: Array[float] = []
	var slopes: Array[float] = []
	var minimum := INF
	var maximum := -INF
	var pit_count := 0
	var peak_count := 0
	var max_neighbor_delta := 0.0
	for z in range(height):
		for x in range(width):
			var index := z * width + x
			var value := float(heights[index])
			values.append(value)
			minimum = minf(minimum, value)
			maximum = maxf(maximum, value)
			if x > 0:
				max_neighbor_delta = maxf(max_neighbor_delta, absf(value - heights[index - 1]))
			if z > 0:
				max_neighbor_delta = maxf(max_neighbor_delta, absf(value - heights[index - width]))
			if x > 0 and z > 0 and x < width - 1 and z < height - 1:
				slopes.append(rad_to_deg(float(surface["slope"][index])))
				var lower_than_all := true
				var higher_than_all := true
				for offset_z in range(-1, 2):
					for offset_x in range(-1, 2):
						if offset_x == 0 and offset_z == 0:
							continue
						var neighbor := heights[(z + offset_z) * width + x + offset_x]
						if value >= neighbor - 0.65:
							lower_than_all = false
						if value <= neighbor + 0.65:
							higher_than_all = false
				if lower_than_all:
					pit_count += 1
				if higher_than_all:
					peak_count += 1
	values.sort()
	slopes.sort()
	var gentle_count := 0
	for slope in slopes:
		if slope <= 15.0:
			gentle_count += 1
	var sample_count := maxi(1, slopes.size())
	return {
		"minimum_m": minimum,
		"maximum_m": maximum,
		"total_relief_m": maximum - minimum,
		"p02_m": _percentile(values, 0.02),
		"p05_m": _percentile(values, 0.05),
		"p50_m": _percentile(values, 0.50),
		"p95_m": _percentile(values, 0.95),
		"p98_m": _percentile(values, 0.98),
		"slope_p50_degrees": _percentile(slopes, 0.50),
		"slope_p95_degrees": _percentile(slopes, 0.95),
		"fraction_slope_at_most_15_degrees": float(gentle_count) / float(sample_count),
		"isolated_pit_count": pit_count,
		"isolated_peak_count": peak_count,
		"max_neighbor_delta_m": max_neighbor_delta,
		"sample_count": width * height,
		"spacing_m": spacing,
	}


static func _percentile(sorted_values: Array[float], quantile: float) -> float:
	if sorted_values.is_empty():
		return 0.0
	var index := clampi(
		int(round(float(sorted_values.size() - 1) * clampf(quantile, 0.0, 1.0))),
		0,
		sorted_values.size() - 1
	)
	return sorted_values[index]
