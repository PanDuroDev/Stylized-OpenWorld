extends SceneTree
## Deterministically creates the first editable Terrain3D validation region.
## Run after installing Terrain3D 1.1.0:
## godot --headless --path . --script res://tools/create_first_terrain_region.gd

const TEMPLATE_PATH := "res://scenes/world/regions/region_template.tscn"
const REGION_SCENE_PATH := "res://scenes/world/regions/validation_meadow.tscn"
const TERRAIN_RESOURCE_ROOT := "res://resources/terrain/validation_meadow"
const DATA_DIRECTORY := TERRAIN_RESOURCE_ROOT + "/data"
const ASSETS_PATH := TERRAIN_RESOURCE_ROOT + "/assets.tres"
const MATERIAL_PATH := TERRAIN_RESOURCE_ROOT + "/material.tres"
const GRASS_ALBEDO_PATH := TERRAIN_RESOURCE_ROOT + "/grass_albedo.tres"
const GRASS_NORMAL_PATH := TERRAIN_RESOURCE_ROOT + "/grass_normal.tres"
const SOIL_ALBEDO_PATH := TERRAIN_RESOURCE_ROOT + "/soil_albedo.tres"
const SOIL_NORMAL_PATH := TERRAIN_RESOURCE_ROOT + "/soil_normal.tres"

const REGION_SIZE := 256
const TEXTURE_SIZE := 128

var _owns_resource_directory := false
var _owns_scene_file := false


func _initialize() -> void:
	call_deferred("_generate")


func _generate() -> void:
	if not ClassDB.class_exists("Terrain3D") or not ClassDB.can_instantiate("Terrain3D"):
		_fail("Terrain3D is unavailable. Install the pinned Terrain3D 1.1.0 package first.")
		return

	if FileAccess.file_exists(REGION_SCENE_PATH):
		_fail("The validation region already exists. Refusing to overwrite authored content.")
		return

	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(TERRAIN_RESOURCE_ROOT)):
		_fail("The validation terrain resource directory already exists. Refusing to overwrite it.")
		return

	var template := ResourceLoader.load(TEMPLATE_PATH) as PackedScene
	if template == null or not template.can_instantiate():
		_fail("Could not load the shared World Region Builder template.")
		return

	var region_root := template.instantiate() as Node3D
	if region_root == null:
		_fail("The shared region template did not instantiate as Node3D.")
		return

	region_root.name = "ValidationMeadow"

	_owns_resource_directory = true
	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(DATA_DIRECTORY)
	)
	if directory_error != OK:
		region_root.free()
		_fail("Could not create the terrain resource directory: " + error_string(directory_error))
		return

	var terrain := Terrain3D.new()
	terrain.name = "Terrain3D"
	terrain.region_size = REGION_SIZE
	terrain.vertex_spacing = 1.0
	terrain.free_editor_textures = false
	terrain.data_directory = DATA_DIRECTORY
	region_root.get_node("TerrainRoot").add_child(terrain, true)
	terrain.owner = region_root

	root.add_child(region_root)
	current_scene = region_root
	await process_frame

	var grass_asset := _create_texture_asset(
		"Meadow Grass",
		Color(0.27, 0.43, 0.24, 1.0),
		11,
		GRASS_ALBEDO_PATH,
		GRASS_NORMAL_PATH
	)
	if grass_asset == null:
		return

	grass_asset.uv_scale = 0.055
	var soil_asset := _create_texture_asset(
		"Warm Exposed Soil",
		Color(0.47, 0.34, 0.22, 1.0),
		29,
		SOIL_ALBEDO_PATH,
		SOIL_NORMAL_PATH
	)
	if soil_asset == null:
		return

	soil_asset.uv_scale = 0.045
	terrain.assets.set_texture_asset(0, grass_asset)
	terrain.assets.set_texture_asset(1, soil_asset)

	var foliage_asset := Terrain3DMeshAsset.new()
	foliage_asset.name = "Meadow Tuft Placeholder"
	foliage_asset.set_generated_type(Terrain3DMeshAsset.TYPE_TEXTURE_CARD)
	foliage_asset.generated_size = Vector2(1.25, 1.9)
	foliage_asset.height_offset = 0.85
	foliage_asset.lod0_range = 96.0
	foliage_asset.material_override.albedo_color = Color(0.37, 0.57, 0.28, 1.0)
	terrain.assets.set_mesh_asset(0, foliage_asset)

	var assets_error: Error = terrain.assets.save(ASSETS_PATH)
	if assets_error != OK:
		_fail("Could not save Terrain3D assets: " + error_string(assets_error))
		return
	terrain.assets.take_over_path(ASSETS_PATH)

	terrain.material.world_background = Terrain3DMaterial.NONE
	terrain.material.auto_shader_enabled = false
	terrain.material.set_shader_param("blend_sharpness", 0.94)
	var material_error: Error = ResourceSaver.save(terrain.material, MATERIAL_PATH)
	if material_error != OK:
		_fail("Could not save the Terrain3D material: " + error_string(material_error))
		return
	terrain.material.take_over_path(MATERIAL_PATH)

	var height_map := _create_height_map()
	var control_map := Image.create_empty(
		REGION_SIZE,
		REGION_SIZE,
		false,
		Image.FORMAT_RF
	)
	control_map.fill(Color(0.0, 0.0, 0.0, 0.0))

	# One 256 m region aligned to the world-grid origin at (0, 0).
	terrain.data.import_images(
		[height_map, control_map, null],
		Vector3.ZERO,
		0.0,
		24.0
	)
	_paint_two_layer_control_map(terrain)
	terrain.data.calc_height_range(true)

	var foliage_transforms: Array[Transform3D] = []
	for z in range(64, 193, 16):
		for x in range(64, 193, 16):
			var position := Vector3(float(x), 0.0, float(z))
			position.y = terrain.data.get_surface_height(position)
			var variation := float((x * 13 + z * 7) % 31) / 31.0
			var scale := 0.78 + variation * 0.42
			var yaw := deg_to_rad(float((x * 5 + z * 11) % 360))
			var basis := Basis().rotated(Vector3.UP, yaw).scaled(Vector3.ONE * scale)
			foliage_transforms.append(Transform3D(basis, position))

	terrain.instancer.add_transforms(0, foliage_transforms)
	terrain.data.save_directory(DATA_DIRECTORY)

	if not _directory_has_resource(DATA_DIRECTORY):
		_fail("Terrain3D did not write any region data files.")
		return

	_add_scale_marker(region_root, terrain, Vector3(145.0, 0.0, 128.0))

	var packed_scene := PackedScene.new()
	var pack_error: Error = packed_scene.pack(region_root)
	if pack_error != OK:
		_fail("Could not pack the validation region scene: " + error_string(pack_error))
		return

	var scene_error: Error = ResourceSaver.save(packed_scene, REGION_SCENE_PATH)
	if scene_error != OK:
		_fail("Could not save the validation region scene: " + error_string(scene_error))
		return

	print(
		"GENERATED_TERRAIN_REGION name=validation_meadow dimensions=256x256m ",
		"region_count=", terrain.data.get_region_count(),
		"texture_layers=2 vegetation_instances=", foliage_transforms.size(),
		"height_span_m=", absf(terrain.data.get_height_range().y - terrain.data.get_height_range().x)
	)
	print("Generated scene: ", REGION_SCENE_PATH)
	print("Generated data directory: ", DATA_DIRECTORY)
	quit(0)


func _create_height_map() -> Image:
	var image := Image.create_empty(
		REGION_SIZE,
		REGION_SIZE,
		false,
		Image.FORMAT_RF
	)
	var broad_noise := FastNoiseLite.new()
	broad_noise.seed = 20261211
	broad_noise.frequency = 0.017
	broad_noise.fractal_octaves = 4
	broad_noise.fractal_gain = 0.48

	var ridge_noise := FastNoiseLite.new()
	ridge_noise.seed = 20261212
	ridge_noise.frequency = 0.038
	ridge_noise.fractal_octaves = 3
	ridge_noise.fractal_gain = 0.52

	for z in range(REGION_SIZE):
		for x in range(REGION_SIZE):
			var broad := broad_noise.get_noise_2d(float(x), float(z))
			var ridge := 1.0 - absf(ridge_noise.get_noise_2d(float(x), float(z)))
			var height_value := broad * 0.72 + (ridge - 0.5) * 0.28
			image.set_pixel(x, z, Color(height_value, 0.0, 0.0, 1.0))
	return image


func _paint_two_layer_control_map(terrain: Terrain3D) -> void:
	var edge_noise := FastNoiseLite.new()
	edge_noise.seed = 20261213
	edge_noise.frequency = 0.045

	for z in range(REGION_SIZE):
		for x in range(REGION_SIZE):
			var position := Vector3(float(x), 0.0, float(z))
			var distance := Vector2(float(x) - 128.0, float(z) - 128.0).length()
			var edge_variation := edge_noise.get_noise_2d(float(x), float(z)) * 0.08
			var soil_blend := clampf((distance - 68.0) / 42.0 + edge_variation, 0.0, 1.0)
			terrain.data.set_control_base_id(position, 0)
			terrain.data.set_control_overlay_id(position, 1)
			terrain.data.set_control_blend(position, soil_blend)
			terrain.data.set_control_auto(position, false)

	terrain.data.update_maps(Terrain3DRegion.TYPE_CONTROL, true, false)


func _create_texture_asset(
	asset_name: String,
	base_color: Color,
	seed_value: int,
	albedo_path: String,
	normal_path: String
) -> Terrain3DTextureAsset:
	var albedo_noise := FastNoiseLite.new()
	albedo_noise.seed = seed_value
	albedo_noise.frequency = 0.075

	var albedo_image := Image.create_empty(
		TEXTURE_SIZE,
		TEXTURE_SIZE,
		false,
		Image.FORMAT_RGBA8
	)
	var normal_image := Image.create_empty(
		TEXTURE_SIZE,
		TEXTURE_SIZE,
		false,
		Image.FORMAT_RGBA8
	)

	for y in range(TEXTURE_SIZE):
		for x in range(TEXTURE_SIZE):
			var variation := albedo_noise.get_noise_2d(float(x), float(y)) * 0.055
			var albedo := Color(
				clampf(base_color.r + variation, 0.0, 1.0),
				clampf(base_color.g + variation, 0.0, 1.0),
				clampf(base_color.b + variation, 0.0, 1.0),
				clampf(0.52 + variation, 0.0, 1.0)
			)
			albedo_image.set_pixel(x, y, albedo)

			var nx := 0.5 + albedo_noise.get_noise_2d(float(x) + 17.0, float(y)) * 0.025
			var ny := 0.5 + albedo_noise.get_noise_2d(float(x), float(y) + 31.0) * 0.025
			normal_image.set_pixel(x, y, Color(nx, ny, 1.0, 0.84))

	albedo_image.generate_mipmaps()
	normal_image.generate_mipmaps()
	var albedo_texture := _save_image_texture(albedo_image, albedo_path)
	var normal_texture := _save_image_texture(normal_image, normal_path)
	if albedo_texture == null or normal_texture == null:
		return null

	var asset := Terrain3DTextureAsset.new()
	asset.name = asset_name
	asset.albedo_texture = albedo_texture
	asset.normal_texture = normal_texture
	asset.roughness = 0.88
	return asset


func _save_image_texture(image: Image, path: String) -> Texture2D:
	var texture := ImageTexture.create_from_image(image)
	var save_error: Error = ResourceSaver.save(texture, path)
	if save_error != OK:
		_fail("Could not save generated texture %s: %s" % [path, error_string(save_error)])
		return null

	var saved_texture := ResourceLoader.load(path) as Texture2D
	if saved_texture == null:
		_fail("Could not reload generated texture: " + path)
		return null
	return saved_texture


func _add_scale_marker(region_root: Node3D, terrain: Terrain3D, position: Vector3) -> void:
	var marker := MeshInstance3D.new()
	marker.name = "ScaleMarker"
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.65
	marker_mesh.height = 1.3
	marker.mesh = marker_mesh

	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(0.39, 0.37, 0.32, 1.0)
	marker_material.roughness = 0.92
	marker.material_override = marker_material

	position.y = terrain.data.get_surface_height(position) + 0.65
	marker.position = position
	region_root.get_node("PropsRoot").add_child(marker)
	marker.owner = region_root


func _directory_has_resource(path: String) -> bool:
	var directory := DirAccess.open(path)
	if directory == null:
		return false
	for file_name in directory.get_files():
		if file_name.ends_with(".res") or file_name.ends_with(".tres"):
			return true
	return false


func _remove_generated_directory(path: String) -> void:
	var absolute_path := ProjectSettings.globalize_path(path)
	if not DirAccess.dir_exists_absolute(absolute_path):
		return
	var directory := DirAccess.open(path)
	if directory != null:
		directory.list_dir_begin()
		var entry := directory.get_next()
		while not entry.is_empty():
			var child_path := path.path_join(entry)
			if directory.current_is_dir():
				_remove_generated_directory(child_path)
			else:
				DirAccess.remove_absolute(ProjectSettings.globalize_path(child_path))
			entry = directory.get_next()
		directory.list_dir_end()
	DirAccess.remove_absolute(absolute_path)


func _fail(message: String) -> void:
	push_error(message)
	if _owns_scene_file and FileAccess.file_exists(REGION_SCENE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(REGION_SCENE_PATH))
	if _owns_resource_directory:
		_remove_generated_directory(TERRAIN_RESOURCE_ROOT)
	quit(1)
