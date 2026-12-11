# Tests

Run the automated checks from the repository root.

## Python add-on setup tests

    python3 -m unittest discover -s tests -p "test_*.py" -v

These standard-library tests exercise archive SHA-256 verification, ZIP path safety, add-on folder detection, download failures, safe replacement, and Terrain3D installer behavior without committing downloaded binaries.

## Godot headless tests

Run:

    godot --headless --path . --script res://tests/godot/region_builder_tests.gd
    godot --headless --path . --script res://tests/godot/terrain3d_extension_tests.gd
    godot --headless --path . --script res://tests/godot/terrain3d_region_tests.gd
    godot --headless --path . --script res://tests/godot/procedural_terrain_generator_tests.gd
    godot --headless --path . --script res://tests/godot/procedural_terrain_visual_diagnostics.gd

The suites cover:

- World Region Builder naming, destination collisions, template validity, and Regions-container validation.
- Terrain3D native class registration, instantiation, and reported 1.1.0 version.
- The committed validation region's persisted Terrain3D data, controlled 8–12 m relief, p95/gentle-slope limits, two texture layers, and loaded foliage-instancer records.
- Procedural generator determinism, seed variation, finite samples, controlled relief and slopes, near-flat/semi-flat coverage, largest connected landform components, per-area maximum/p95 slopes, local extrema, adjacent-region border consistency, and before/after heightfield plus slope/landform-map diagnostics.

The procedural visual diagnostics write heightfield-before/after, slope, and top-down landform-classification PNGs to `artifacts/`. Green identifies the near-flat plain, blue the semi-flat areas, and dark pixels the surrounding terrain.

The Terrain3D checks require the locally installed native add-on:

    python tools/setup_editor_addons.py --only terrain3d

To regenerate the validation region intentionally:

    godot --headless --path . --script res://tools/create_first_terrain_region.gd -- --replace-existing

The explicit flag preserves the previous scene and terrain data in timestamped backup paths and restores them if generation fails. See docs/procedural_terrain_generator.md for the new procedural workflow.

## GitHub Actions coverage

The workflow downloads Godot 4.8 stable and the pinned Terrain3D 1.1.0 package, then runs the Python tests, project validator, deterministic region generation (when absent), native-extension test, enabled editor-plugin import, both Godot test harnesses, and main-scene startup.

It also installs the pinned ProtonScatter revision for a separate, non-blocking headless editor-import evaluation. The result is written to the Actions run summary; ProtonScatter remains optional regardless of that result until it has been inspected in the target desktop editor.

## Manual Godot 4.8 desktop-editor verification

Automated headless checks do not replace visual editor verification. On the intended desktop build:

1. Confirm the World Region Builder and Terrain3D docks/tools load without errors.
2. Open scenes/world/world.tscn; verify the validation meadow appears under Regions and is framed by the preview camera.
3. Open validation_meadow.tscn; inspect Terrain3D height variation, material layers, and terrain data in the Terrain3D editor.
4. Inspect the vegetation placeholders, confirm they follow the terrain surface, and verify that the asset appears under the Terrain3D instancer.
5. Inspect the scale marker and the five template roots.
6. Paint and undo a small terrain/material change, then close and reopen the scene to confirm the saved data remains readable.
7. Confirm the Terrain3D GDExtension version is 1.1.0 and no native-library load warnings appear.
8. Evaluate ProtonScatter only as a separate optional step; do not enable it in the shared project configuration unless its editor interactions also work.

## Performance measurement checklist

Record the machine and GPU, OS and driver, Godot version, renderer, viewport resolution, camera position, terrain/vegetation settings, warm-up period, capture duration, frame times, CPU/GPU timings, RAM, and VRAM. Do not treat headless CI as a desktop rendering benchmark.

The current automated checklist does not claim to test EditorInterface dock interactions or GPU performance.
