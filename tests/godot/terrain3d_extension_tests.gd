extends SceneTree
## Explicitly loads and verifies the pinned native Terrain3D GDExtension.
## This avoids relying on editor-import cache state in a headless --script run.

const EXTENSION_PATH := "res://addons/terrain_3d/terrain.gdextension"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var absolute_extension_path := ProjectSettings.globalize_path(EXTENSION_PATH)
	if not GDExtensionManager.is_extension_loaded(absolute_extension_path):
		var load_status: int = GDExtensionManager.load_extension(absolute_extension_path)
		if load_status != 0 and load_status != 2:
			push_error("Could not load Terrain3D GDExtension. Load status: " + str(load_status))
			quit(1)
			return

	for class_name_to_check in [
		"Terrain3D",
		"Terrain3DData",
		"Terrain3DMaterial",
		"Terrain3DAssets",
		"Terrain3DTextureAsset",
		"Terrain3DMeshAsset",
		"Terrain3DInstancer",
		"Terrain3DRegion",
	]:
		if not ClassDB.class_exists(class_name_to_check):
			push_error("Terrain3D native class is not registered: " + class_name_to_check)
			quit(1)
			return

	if not ClassDB.can_instantiate("Terrain3D"):
		push_error("Terrain3D is registered but cannot be instantiated.")
		quit(1)
		return

	var terrain: Object = ClassDB.instantiate("Terrain3D")
	if terrain == null:
		push_error("Terrain3D native extension failed to instantiate its main class.")
		quit(1)
		return

	var version := str(terrain.call("get_version"))
	if not version.begins_with("1.1.0"):
		push_error("Unexpected Terrain3D version. Expected 1.1.0, received: " + version)
		terrain.free()
		quit(1)
		return

	terrain.free()
	print("PASS: Terrain3D 1.1.0 native GDExtension loaded, registered, and instantiated.")
	quit(0)
