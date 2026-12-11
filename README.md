# Stylized Open World

A stylized 3D open-world project built with Godot 4.8.

## Project Scope

This repository is currently focused on the **technical and world-authoring foundation**.

It intentionally does not contain a player character, character controller, gameplay loop, quests, combat, or a completed game world. Those systems will be developed after the terrain, environment, asset, and project foundations are stable.

## Current Foundation

- A Godot 4.8 project with named, preconfigured input actions.
- A lightweight world root with baseline sky, lighting, and an editor preview camera.
- A reusable world-region scene hierarchy.
- An in-house **World Region Builder** dock for creating region scenes from the project template and validating world-scene structure.
- Terrain3D 1.1.0 setup support for editable terrain, foliage instancing, and its ocean workflow.
- Optional ProtonScatter setup support for procedural placement of general scene assets.
- Godot's built-in Jolt Physics backend.
- A documented asset and third-party license workflow.
- Python behavior tests and a Godot headless test harness for foundation tooling.
- GitHub Actions checks for repository validation, add-on setup behavior, editor-plugin import, region-builder logic, and main-scene startup.

Third-party editor add-ons are downloaded locally by the setup script and are intentionally not committed as large binary dependencies.

## Requirements

- Godot 4.8.
- Python 3.10 or newer for add-on setup, tests, and project validation.
- Git, when cloning the repository.

## Setup

1. Clone the repository.
2. Open a terminal in the repository root.
3. Run:

       python tools/setup_editor_addons.py

4. Open the project in Godot.
5. Confirm that **World Region Builder** is enabled in Project > Project Settings > Plugins.
6. Enable Terrain3D in the same Plugins page. Enable ProtonScatter only when you need its generic scene-placement workflow and have verified it in your installed Godot 4.8 build.

To install only Terrain3D:

    python tools/setup_editor_addons.py --only terrain3d

To install only ProtonScatter:

    python tools/setup_editor_addons.py --only proton-scatter

The installer verifies the pinned Terrain3D digest, rejects unsafe ZIP entries, checks the expected add-on folder, and stages replacements before swapping them into the addons directory. Native add-on binaries and downloaded archives remain local and are not committed.

## Input Actions

Named defaults are configured in Project Settings > Input Map. See docs/input_map.md for the action names and keyboard/mouse bindings. Gameplay scripts should use these action names instead of hard-coded keys.

## World Authoring

Use the **World Region Builder** dock to create a region scene from the shared template, open the world or template scene, and validate a scene's Regions container. See docs/architecture.md for scene boundaries and tests/README.md for automated and manual verification.

## Validation

Run the repository validator:

    python tools/validate_project.py

Run the Python behavior tests:

    python3 -m unittest discover -s tests -p "test_*.py" -v

Run the Godot headless tests:

    godot --headless --path . --script res://tests/godot/region_builder_tests.gd

GitHub Actions also performs an enabled-editor-plugin import and main-scene startup check using Godot 4.8 RC3.

## Repository Layout

- scenes/world/: world root and region templates.
- assets/: imported art, models, textures, and audio.
- resources/: reusable game and environment resources.
- addons/world_region_builder/: the project's in-house editor plugin and testable core logic.
- addons/: locally installed third-party editor add-ons.
- tools/: setup and validation utilities.
- tests/: Python and Godot headless tests plus the manual editor checklist.
- docs/: architecture, input, add-on, asset, and roadmap documentation.
- ASSET_LICENSES.md: third-party asset and add-on license records.
- AGENTS.md: project rules for contributors and coding agents.

## Development Rules

- Keep all repository content, code comments, documentation, and pull request text in English.
- Do not add a player or gameplay systems during the foundation stage.
- Do not commit directly to main; use focused branches and pull requests.
- Verify third-party licenses and engine compatibility before adding dependencies.
- Keep generated imports, local caches, and downloaded binary add-ons out of Git.
