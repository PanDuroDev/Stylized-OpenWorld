extends RefCounted

const MAX_REGION_NAME_LENGTH := 48
const REQUIRED_TEMPLATE_CHILDREN := [
	"TerrainRoot",
	"VegetationRoot",
	"StructuresRoot",
	"PropsRoot",
	"EnvironmentEffectsRoot",
]


static func _result(is_valid: bool, message: String, extra: Dictionary = {}) -> Dictionary:
	var result := {
		"ok": is_valid,
		"message": message,
	}
	result.merge(extra, true)
	return result


static func validate_region_name(region_name: String) -> Dictionary:
	if region_name.is_empty():
		return _result(false, "Region name cannot be empty.")

	if region_name.length() > MAX_REGION_NAME_LENGTH:
		return _result(
			false,
			"Region name must be %d characters or fewer." % MAX_REGION_NAME_LENGTH
		)

	if region_name != region_name.strip_edges():
		return _result(false, "Region name cannot contain leading or trailing whitespace.")

	var pattern := RegEx.new()
	var compile_error := pattern.compile("^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$")
	if compile_error != OK:
		return _result(false, "The region-name validator could not be initialized.")

	if pattern.search(region_name) == null:
		return _result(
			false,
			"Use lowercase snake_case with letters, numbers, and single underscores."
		)

	return _result(true, "Region name is valid.")


static func region_scene_path(region_directory: String, region_name: String) -> String:
	return region_directory.path_join(region_name + ".tscn")


static func path_exists(path: String) -> bool:
	return FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(
		ProjectSettings.globalize_path(path)
	)


static func validate_template(template: PackedScene) -> Dictionary:
	if template == null:
		return _result(false, "The region template could not be loaded.")

	if not template.can_instantiate():
		return _result(false, "The region template cannot be instantiated.")

	var template_root := template.instantiate()
	if template_root == null:
		return _result(false, "The region template could not be instantiated.")

	if not template_root is Node3D:
		template_root.free()
		return _result(false, "The region template root must be a Node3D.")

	for child_name in REQUIRED_TEMPLATE_CHILDREN:
		var template_child := template_root.get_node_or_null(NodePath(child_name))
		if template_child == null:
			template_root.free()
			return _result(
				false,
				"The region template is missing its %s child." % child_name
			)

		if not template_child is Node3D:
			template_root.free()
			return _result(
				false,
				"The region template child %s must be a Node3D." % child_name
			)

	template_root.free()
	return _result(true, "The region template is valid.")


static func validate_creation_request(
	region_name: String,
	output_path: String,
	template: PackedScene
) -> Dictionary:
	var name_result := validate_region_name(region_name)
	if not name_result["ok"]:
		return name_result

	if path_exists(output_path):
		return _result(
			false,
			"A scene or directory already exists at %s. Nothing was overwritten." % output_path
		)

	var template_result := validate_template(template)
	if not template_result["ok"]:
		return template_result

	return _result(true, "The region can be created safely.")


static func validate_scene_root(scene_root: Node) -> Dictionary:
	if scene_root == null:
		return _result(false, "No scene is currently open.")

	var regions_node := scene_root.get_node_or_null("Regions")
	if regions_node == null:
		return _result(false, "The current scene has no direct child named Regions.")

	if not regions_node is Node3D:
		return _result(false, "The Regions container must be a Node3D.")

	for child in regions_node.get_children():
		if not child is Node3D:
			return _result(
				false,
				"Invalid region child: %s must be a Node3D." % child.name
			)

	var region_count := regions_node.get_child_count()
	return _result(
		true,
		"World structure is valid. Region container children: %d." % region_count,
		{"region_count": region_count}
	)
