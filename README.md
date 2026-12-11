# Stylized Open World

A stylized 3D open-world project built with Godot 4.8.

## Project Scope

This repository is currently focused on the **technical and world-authoring foundation**. It intentionally does not contain a player character, character controller, gameplay loop, quests, combat, or a completed game world.

## Current Foundation

- Godot 4.8 with named, preconfigured input actions and the built-in Jolt Physics backend.
- A world root with shared sky, sunlight, preview camera, and a region container.
- A reusable World Region Builder template and editor dock.
- Terrain3D 1.1.0 stable as the primary editable terrain and terrain-foliage workflow, supported by an in-house deterministic Procedural Terrain Generator editor add-on with explicit broad plain and semi-flat landform controls.
- One 256 m × 256 m Terrain3D validation meadow with saved height/control data, two procedural texture layers, and a small foliage-instancing sample.
- A documented region naming, coordinate, boundary, and resource-storage convention.
- Optional ProtonScatter setup support; it is not enabled as a project dependency.
- Python behavior tests, Godot headless tests, and GitHub Actions checks for the native terrain extension, region resources, editor-plugin import, and project startup.

Third-party editor add-ons and their platform-specific native binaries are downloaded locally and are intentionally not committed.

## Requirements

- Godot 4.8 stable.
- Python 3.10 or newer.
- Git, when cloning the repository.

## Setup

1. Clone the repository.
2. Install the required native Terrain3D add-on:

       python tools/setup_editor_addons.py --only terrain3d

3. Open the project in Godot 4.8. The World Region Builder and Terrain3D editor plugins are enabled in the project settings.
4. Confirm both plugins load in Project > Project Settings > Plugins and inspect scenes/world/regions/validation_meadow.tscn.

ProtonScatter is optional. Install it separately only for evaluation:

    python tools/setup_editor_addons.py --only proton-scatter

Do not enable ProtonScatter unless its compatibility has been verified in the Godot build you use. Terrain3D already provides the vegetation-instancing workflow used by this region.

The setup script verifies the pinned Terrain3D archive digest, rejects unsafe ZIP entries, checks the expected add-on descriptors, stages replacements before swapping them into the addons directory, and applies a small Godot 4.8 editor-setting path correction required by the pinned Terrain3D 1.1.0 UI. Native binaries, downloaded archives, and local caches remain outside Git.

## World Authoring

Use the **World Region Builder** dock to create scenes from scenes/world/regions/region_template.tscn. The first concrete region is validation_meadow.

Read docs/world_regions.md before adding another region. It defines naming, dimensions, origin, axes, boundaries, storage, and template-root responsibilities. docs/architecture.md documents the wider scene boundaries.

## Regenerating the Validation Region

The standalone **Procedural Terrain Generator** editor dock provides numerical previews and controlled generation for new Terrain3D regions. It requires an open scene with an empty Terrain3D node, two texture layers (grass and soil), and an output region ID.

To regenerate the committed validation meadow after installing Terrain3D:

    godot --headless --path . --script res://tools/create_first_terrain_region.gd -- --replace-existing

The explicit replacement flag moves the existing scene and terrain resources to a timestamped backup before generating. If generation fails, the script removes the incomplete output and restores the backup. Review the generated region and keep its backup until acceptance checks pass.

See docs/procedural_terrain_generator.md for the terrain model, controls, numerical limits, diagnostics, and test commands.

## Validation

Run the repository validator and Python setup tests:

    python tools/validate_project.py
    python3 -m unittest discover -s tests -p "test_*.py" -v

Run the Godot headless suites:

    godot --headless --path . --script res://tests/godot/region_builder_tests.gd
    godot --headless --path . --script res://tests/godot/terrain3d_extension_tests.gd
    godot --headless --path . --script res://tests/godot/terrain3d_region_tests.gd

GitHub Actions also imports both enabled editor plugins, starts the main scene, and evaluates the optional ProtonScatter add-on separately. The desktop-editor checklist remains in tests/README.md.

## Repository Layout

- scenes/world/: world root and region scenes/templates.
- resources/terrain/: region-specific Terrain3D data, materials, and assets.
- assets/: imported game art, models, textures, and audio.
- addons/world_region_builder/: in-house editor tooling.
- addons/: locally installed third-party editor add-ons.
- tools/: setup, generation, and validation utilities.
- tests/: Python and Godot headless tests plus manual verification steps.
- docs/: architecture, region authoring, input, add-on, asset, and roadmap documentation.
- ASSET_LICENSES.md: third-party licenses and original placeholder asset notes.
- AGENTS.md: project rules for contributors and coding agents.

## Development Rules

- Keep repository content, comments, and pull request text in English.
- Do not add a player or gameplay systems during the foundation stage.
- Never commit directly to main; use focused branches and pull requests.
- Verify third-party licenses and engine compatibility before adding dependencies.
- Keep generated import caches and downloaded binary add-ons out of Git.
