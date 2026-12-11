@tool
extends EditorPlugin

const WORLD_SCENE_PATH := "res://scenes/world/world.tscn"
const REGION_TEMPLATE_PATH := "res://scenes/world/regions/region_template.tscn"
const REGION_DIRECTORY := "res://scenes/world/regions"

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
	_region_name_input.max_length = 48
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
	var region_id := _region_name_input.text.strip_edges().to_lower()
	var pattern := RegEx.new()
	pattern.compile("^[a-z][a-z0-9_]{0,47}$")

	if pattern.search(region_id) == null:
		_set_status("Invalid name. Use lowercase letters, numbers, and underscores.")
		return

	var output_path := REGION_DIRECTORY.path_join(region_id + ".tscn")
	if FileAccess.file_exists(output_path):
		_set_status("A scene with this name already exists. Choose another name.")
		return

	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(REGION_DIRECTORY)
	)
	if directory_error != OK:
		_set_status("Could not create the regions directory. Error: %s" % error_string(directory_error))
		return

	var template := load(REGION_TEMPLATE_PATH) as PackedScene
	if template == null:
		_set_status("Could not load the region template: " + REGION_TEMPLATE_PATH)
		return

	var region_root := template.instantiate()
	region_root.name = region_id.to_pascal_case()

	var packed_scene := PackedScene.new()
	var pack_error := packed_scene.pack(region_root)
	region_root.free()

	if pack_error != OK:
		_set_status("Could not pack the new region scene. Error: %s" % error_string(pack_error))
		return

	var save_error := ResourceSaver.save(packed_scene, output_path)
	if save_error != OK:
		_set_status("Could not save the region scene. Error: %s" % error_string(save_error))
		return

	EditorInterface.get_resource_filesystem().scan()
	EditorInterface.open_scene_from_path(output_path)
	_set_status("Created and opened: " + output_path)


func _on_open_world_pressed() -> void:
	EditorInterface.open_scene_from_path(WORLD_SCENE_PATH)
	_set_status("Opened the world scene.")


func _on_open_template_pressed() -> void:
	EditorInterface.open_scene_from_path(REGION_TEMPLATE_PATH)
	_set_status("Opened the region template.")


func _on_validate_scene_pressed() -> void:
	var scene_root := EditorInterface.get_edited_scene_root()
	if scene_root == null:
		_set_status("No scene is currently open.")
		return

	var regions_node := scene_root.get_node_or_null("Regions")
	if regions_node == null:
		_set_status("The current scene has no direct child named Regions.")
		return

	for child in regions_node.get_children():
		if not (child is Node3D):
			_set_status("Invalid region child: %s is not a Node3D." % child.name)
			return

	_set_status(
		"World structure is valid. Region container children: %d."
		% regions_node.get_child_count()
	)


func _set_status(message: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = message
	print("[World Region Builder] ", message)
