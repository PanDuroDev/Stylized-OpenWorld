@tool
extends EditorPlugin

const WORLD_SCENE_PATH := "res://scenes/world/world.tscn"
const REGION_TEMPLATE_PATH := "res://scenes/world/regions/region_template.tscn"
const REGION_DIRECTORY := "res://scenes/world/regions"
const RegionBuilderCore = preload("res://addons/world_region_builder/region_builder_core.gd")

var _dock: VBoxContainer
var _region_name_input: LineEdit
var _status_label: Label


func _enter_tree() -> void:
	_build_dock()
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_BL, _dock)


func _exit_tree() -> void:
	if is_instance_valid(_dock):
		remove_control_from_docks(_dock)
		_dock.queue_free()


func _build_dock() -> void:
	_dock = VBoxContainer.new()
	_dock.name = "WorldRegionBuilder"
	_dock.custom_minimum_size = Vector2(240.0, 220.0)

	var heading := Label.new()
	heading.text = "World Region Builder"
	heading.add_theme_font_size_override("font_size", 16)
	_dock.add_child(heading)

	var description := Label.new()
	description.text = "Create and inspect reusable world regions."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dock.add_child(description)

	_dock.add_child(HSeparator.new())

	var name_label := Label.new()
	name_label.text = "New region name"
	_dock.add_child(name_label)

	_region_name_input = LineEdit.new()
	_region_name_input.text = "region_001"
	_region_name_input.placeholder_text = "lowercase_snake_case"
	_region_name_input.max_length = RegionBuilderCore.MAX_REGION_NAME_LENGTH
	_dock.add_child(_region_name_input)

	var create_button := Button.new()
	create_button.text = "Create Region From Template"
	create_button.pressed.connect(_on_create_region_pressed)
	_dock.add_child(create_button)

	var open_world_button := Button.new()
	open_world_button.text = "Open World Scene"
	open_world_button.pressed.connect(_on_open_world_pressed)
	_dock.add_child(open_world_button)

	var open_template_button := Button.new()
	open_template_button.text = "Open Region Template"
	open_template_button.pressed.connect(_on_open_template_pressed)
	_dock.add_child(open_template_button)

	var validate_button := Button.new()
	validate_button.text = "Validate Current Scene"
	validate_button.pressed.connect(_on_validate_scene_pressed)
	_dock.add_child(validate_button)

	_status_label = Label.new()
	_status_label.text = "Ready."
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dock.add_child(_status_label)


func _on_create_region_pressed() -> void:
	var region_id := _region_name_input.text
	var output_path := RegionBuilderCore.region_scene_path(REGION_DIRECTORY, region_id)
	var template := ResourceLoader.load(REGION_TEMPLATE_PATH) as PackedScene
	var request_result: Dictionary = RegionBuilderCore.validate_creation_request(
		region_id,
		output_path,
		template
	)

	if not request_result["ok"]:
		_set_status(request_result["message"])
		return

	var region_directory_absolute := ProjectSettings.globalize_path(REGION_DIRECTORY)
	if not DirAccess.dir_exists_absolute(region_directory_absolute):
		var directory_error := DirAccess.make_dir_recursive_absolute(
			region_directory_absolute
		)
		if directory_error != OK:
			_set_status(
				"Could not create the regions directory. Error: %s"
				% error_string(directory_error)
			)
			return

	var temporary_path := REGION_DIRECTORY.path_join(
		".%s.%s.tmp.tscn" % [region_id, Time.get_ticks_usec()]
	)
	if RegionBuilderCore.path_exists(temporary_path):
		_set_status("A temporary output path already exists. No files were changed.")
		return

	var region_root := template.instantiate() as Node3D
	if region_root == null:
		_set_status("The region template could not be instantiated.")
		return

	region_root.name = region_id.to_pascal_case()
	var packed_scene := PackedScene.new()
	var pack_error := packed_scene.pack(region_root)
	region_root.free()

	if pack_error != OK:
		_set_status(
			"Could not pack the new region scene. Error: %s" % error_string(pack_error)
		)
		return

	var save_error := ResourceSaver.save(packed_scene, temporary_path)
	if save_error != OK:
		_set_status(
			"Could not save the region scene. Error: %s%s"
			% [error_string(save_error), _cleanup_temporary_scene(temporary_path)]
		)
		return

	var saved_scene := ResourceLoader.load(temporary_path) as PackedScene
	if saved_scene == null:
		_set_status(
			"The temporary scene could not be reloaded. The final destination was not changed.%s"
			% _cleanup_temporary_scene(temporary_path)
		)
		return

	if RegionBuilderCore.path_exists(output_path):
		_set_status(
			"The destination appeared before finalization. The existing scene was preserved.%s"
			% _cleanup_temporary_scene(temporary_path)
		)
		return

	var rename_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary_path),
		ProjectSettings.globalize_path(output_path)
	)
	if rename_error != OK:
		_set_status(
			"Could not finalize the region scene. Error: %s%s"
			% [error_string(rename_error), _cleanup_temporary_scene(temporary_path)]
		)
		return

	EditorInterface.get_resource_filesystem().scan()
	var finalized_scene := ResourceLoader.load(output_path) as PackedScene
	if finalized_scene == null:
		_set_status(
			"Region saved at %s, but Godot could not reload it for the editor. The saved file was retained."
			% output_path
		)
		return

	EditorInterface.open_scene_from_path(output_path)
	_set_status("Created and opened: " + output_path)


func _on_open_world_pressed() -> void:
	_open_project_scene(WORLD_SCENE_PATH, "Opened the world scene.")


func _on_open_template_pressed() -> void:
	_open_project_scene(REGION_TEMPLATE_PATH, "Opened the region template.")


func _open_project_scene(scene_path: String, success_message: String) -> void:
	var scene := ResourceLoader.load(scene_path) as PackedScene
	if scene == null:
		_set_status("Could not load the scene: " + scene_path)
		return

	EditorInterface.open_scene_from_path(scene_path)
	_set_status(success_message)


func _on_validate_scene_pressed() -> void:
	var scene_root := EditorInterface.get_edited_scene_root()
	var validation: Dictionary = RegionBuilderCore.validate_scene_root(scene_root)
	_set_status(validation["message"])


func _cleanup_temporary_scene(scene_path: String) -> String:
	var absolute_path := ProjectSettings.globalize_path(scene_path)
	if not FileAccess.file_exists(scene_path):
		return ""

	var cleanup_error := DirAccess.remove_absolute(absolute_path)
	if cleanup_error != OK:
		return " Temporary file cleanup also failed: %s." % error_string(cleanup_error)

	return ""


func _set_status(message: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = message
	print("[World Region Builder] ", message)
