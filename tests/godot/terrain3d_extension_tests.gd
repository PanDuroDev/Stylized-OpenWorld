extends SceneTree
## Confirms that the pinned native Terrain3D extension is loaded by Godot.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for class_name_to_check in [
		"Terrain3D",
		"Terrain3DData",
		"Terrain3DMaterial",
		"Terrain3DAssets",
		"Terrain3DTextureAsset",
		"Terrain3DMeshAsset",
		"Terrain3DInstancer",
	]:
		if not ClassDB.class_exists(class_name_to_check):
			push_error("Terrain3D native class is not registered: " + class_name_to_check)
			quit(1)
			return

	if not ClassDB.can_instantiate("Terrain3D"):
		push_error("Terrain3D is registered but cannot be instantiated.")
		quit(1)
		return

	var terrain: Terrain3D = ClassDB.instantiate("Terrain3D") as Terrain3D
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
	print("PASS: Terrain3D 1.1.0 native GDExtension registered and instantiated.")
	quit(0)
