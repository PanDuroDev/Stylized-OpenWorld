@tool
extends VBoxContainer

const Core = preload("res://addons/procedural_terrain_generator/procedural_terrain_generator_core.gd")

var _seed: SpinBox
var _width: SpinBox
var _height: SpinBox
var _spacing: SpinBox
var _valley_width: SpinBox
var _warp: SpinBox
var _relief: SpinBox
var _feature_scale: SpinBox
var _detail: SpinBox
var _valley: SpinBox
var _erosion: SpinBox
var _origin_x: SpinBox
var _origin_z: SpinBox
var _region_id: LineEdit
var _status: Label
var _last_preview: Dictionary = {}
var _preview_settings: Dictionary = {}


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_make_heading("Procedural Terrain Generator"))
	add_child(_make_label(
		"Preview first. Generation writes only to an empty Terrain3D data directory."
	))
	_seed = _add_spin("Seed", 0.0, 2147483647.0, 1.0, 20261211.0)
	_width = _add_spin("Region width (vertices)", 64.0, 2048.0, 64.0, 256.0)
	_height = _add_spin("Region height (vertices)", 64.0, 2048.0, 64.0, 256.0)
	_spacing = _add_spin("Vertex spacing (m)", 0.125, 8.0, 0.125, 1.0)
	_relief = _add_spin("Target relief (m)", 1.0, 80.0, 0.5, 10.0)
	_feature_scale = _add_spin("Broad feature scale (m)", 24.0, 2048.0, 1.0, 125.0)
	_detail = _add_spin("Detail strength", 0.0, 1.0, 0.05, 0.35)
	_valley = _add_spin("Valley strength", 0.0, 1.0, 0.05, 0.8)
	_valley_width = _add_spin("Valley width (m)", 8.0, 96.0, 1.0, 26.0)
	_warp = _add_spin("Domain warp (m)", 0.0, 48.0, 1.0, 12.0)
	_erosion = _add_spin("Slope relaxation", 0.0, 1.0, 0.05, 0.35)
	_origin_x = _add_spin("World origin X (m)", -4096.0, 4096.0, 1.0, 0.0)
	_origin_z = _add_spin("World origin Z (m)", -4096.0, 4096.0, 1.0, 0.0)
	_region_id = LineEdit.new()
	_region_id.placeholder_text = "region_id"
	_region_id.text = "new_meadow"
	add_child(_make_label("Output region ID"))
	add_child(_region_id)
	var preview_button := Button.new()
	preview_button.text = "Preview Numerical Result"
	preview_button.pressed.connect(_preview)
	add_child(preview_button)
	var generate_button := Button.new()
	generate_button.text = "Generate into Empty Terrain3D Data"
	generate_button.pressed.connect(_generate_into_open_region)
	add_child(generate_button)
	_status = _make_label("No preview generated.")
	add_child(_status)


func _make_heading(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 16)
	return label


func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _add_spin(
	label_text: String,
	minimum: float,
	maximum: float,
	step: float,
	default_value: float
) -> SpinBox:
	add_child(_make_label(label_text))
	var spin := SpinBox.new()
	spin.min_value = minimum
	spin.max_value = maximum
	spin.step = step
	spin.value = default_value
	spin.allow_greater = false
	spin.allow_lesser = false
	spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(spin)
	return spin


func _settings() -> Dictionary:
	var settings := Core.default_settings()
	settings["seed"] = int(_seed.value)
	settings["width"] = int(_width.value)
	settings["height"] = int(_height.value)
	settings["vertex_spacing"] = _spacing.value
	settings["relief_m"] = _relief.value
	settings["feature_scale"] = _feature_scale.value
	settings["detail_strength"] = _detail.value
	settings["valley_strength"] = _valley.value
	settings["valley_width"] = _valley_width.value
	settings["domain_warp_strength"] = _warp.value
	settings["erosion_strength"] = _erosion.value
	settings["origin_x"] = _origin_x.value
	settings["origin_z"] = _origin_z.value
	return settings


func _preview() -> void:
	_preview_settings = _settings().duplicate(true)
	_last_preview = Core.generate(_preview_settings)
	var metrics: Dictionary = _last_preview["metrics"]
	_status.text = (
		"Preview: %.2f m relief | p95 slope %.1f° | %.1f%% at <=15° | %d pits / %d peaks"
		% [
			metrics["total_relief_m"],
			metrics["slope_p95_degrees"],
			float(metrics["fraction_slope_at_most_15_degrees"]) * 100.0,
			metrics["isolated_pit_count"],
			metrics["isolated_peak_count"],
		]
	)


func _generate_into_open_region() -> void:
	if _last_preview.is_empty():
		_status.text = "Run a numerical preview before generating."
		return
	if _settings() != _preview_settings:
		_status.text = "Settings changed after preview. Run the preview again before generating."
		return
	if not _valid_region_id(_region_id.text):
		_status.text = "Region ID must use lowercase snake_case."
		return
	var scene_root := EditorInterface.get_edited_scene_root()
	if scene_root == null:
		_status.text = "Open a region scene containing a Terrain3D node first."
		return
	var terrain := scene_root.find_child("Terrain3D", true, false)
	if terrain == null or not terrain.is_class("Terrain3D"):
		_status.text = "The edited scene does not contain a Terrain3D node."
		return

	var width := int(_preview_settings["width"])
	var height := int(_preview_settings["height"])
	var spacing := float(_preview_settings["vertex_spacing"])
	if width != height:
		_status.text = "Terrain3D regions must be square. Set equal width and height."
		return
	if not [64, 128, 256, 512, 1024, 2048].has(width):
		_status.text = "Terrain3D region size must be 64, 128, 256, 512, 1024, or 2048."
		return

	var origin_x := float(_preview_settings["origin_x"])
	var origin_z := float(_preview_settings["origin_z"])
	var region_extent := float(width) * spacing
	var origin_aligned := (
		is_equal_approx(origin_x, roundf(origin_x / region_extent) * region_extent)
		and is_equal_approx(origin_z, roundf(origin_z / region_extent) * region_extent)
	)
	if not origin_aligned:
		_status.text = "World origin must align to the Terrain3D region grid."
		return

	var data: Object = terrain.get("data") as Object
	if data == null or int(data.call("get_region_count")) > 0:
		_status.text = "Refusing to replace loaded terrain data. Use a new empty region."
		return
	var assets: Object = terrain.get("assets") as Object
	if assets == null or int(assets.call("get_texture_count")) < 2:
		_status.text = "The Terrain3D scene needs grass and soil texture assets at IDs 0 and 1."
		return

	var output_directory := "res://resources/terrain/%s/data" % _region_id.text
	var absolute_directory := ProjectSettings.globalize_path(output_directory)
	if DirAccess.dir_exists_absolute(absolute_directory):
		var existing := DirAccess.open(output_directory)
		if existing == null or not existing.get_files().is_empty() or not existing.get_directories().is_empty():
			_status.text = "Output directory already contains data. Nothing was changed."
			return
	else:
		var directory_error: Error = DirAccess.make_dir_recursive_absolute(absolute_directory)
		if directory_error != OK:
			_status.text = "Could not create the output directory: " + error_string(directory_error)
			return

	var maps: Dictionary = _last_preview
	var origin := Vector3(origin_x, 0.0, origin_z)
	terrain.set("region_size", width)
	terrain.set("vertex_spacing", spacing)
	terrain.set("data_directory", output_directory)
	data.call(
		"import_images",
		[maps["height_map"], null, null],
		origin,
		0.0,
		1.0
	)
	var soil: PackedFloat32Array = maps["soil_blend"]
	for z in range(height):
		for x in range(width):
			var position := Vector3(
				origin.x + float(x) * spacing,
				0.0,
				origin.z + float(z) * spacing
			)
			data.call("set_control_base_id", position, 0)
			data.call("set_control_overlay_id", position, 1)
			data.call("set_control_blend", position, soil[z * width + x])
			data.call("set_control_auto", position, false)
	data.call(
		"update_maps",
		ClassDB.class_get_integer_constant("Terrain3DRegion", "TYPE_CONTROL"),
		true,
		false
	)
	data.call("calc_height_range", true)
	data.call("save_directory", output_directory)

	var saved_directory := DirAccess.open(output_directory)
	if saved_directory == null or saved_directory.get_files().is_empty():
		_status.text = "Terrain3D did not persist region resources. Check the editor output."
		return
	_status.text = "Generated %dx%d at %.3f m spacing. Save the edited region scene to persist its resource path." % [
		width, height, spacing
	]


func _valid_region_id(value: String) -> bool:
	var expression := RegEx.new()
	expression.compile("^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$")
	return expression.search(value) != null
