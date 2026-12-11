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
- A headless Godot import and startup check in GitHub Actions.
- A project validator for structure, scene references, input actions, and foundation scope.

Third-party editor add-ons are downloaded locally by the setup script and are intentionally not committed as large binary dependencies.

## Requirements

- Godot 4.8.
- Python 3.9 or newer for add-on setup and project validation.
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

## Input Actions

Named defaults are configured in Project Settings > Input Map. See docs/input_map.md for the action names and keyboard/mouse bindings. Gameplay scripts should use these action names instead of hard-coded keys.

## World Authoring

Use the **World Region Builder** dock to create a region scene from the shared template, open the world or template scene, and validate a scene's Regions container. See docs/architecture.md for scene boundaries.

## Validation

Run the repository checks:

    python tools/validate_project.py

GitHub Actions performs a headless import and project startup check using Godot 4.8.

## Repository Layout

- scenes/world/: world root and region templates.
- assets/: imported art, models, textures, and audio.
- resources/: reusable game and environment resources.
- addons/world_region_builder/: the project's in-house editor plugin.
- addons/: locally installed third-party editor add-ons.
- tools/: setup and validation utilities.
- docs/: architecture, input, add-on, asset, and roadmap documentation.
- ASSET_LICENSES.md: third-party asset and add-on license records.
- AGENTS.md: project rules for contributors and coding agents.

## Development Rules

- Keep all repository content, code comments, documentation, and pull request text in English.
- Do not add a player or gameplay systems during the foundation stage.
- Do not commit directly to main; use focused branches and pull requests.
- Verify third-party licenses and engine compatibility before adding dependencies.
- Keep generated imports, local caches, and downloaded binary add-ons out of Git.
