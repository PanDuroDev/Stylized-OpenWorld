# Stylized Open World

A stylized 3D open-world project built with Godot 4.8.

## Project Scope

This repository is currently focused on the **technical and world-authoring foundation**.

It intentionally does not contain a player character, character controller, gameplay loop, quests, combat, or a completed game world. Those systems will be planned only after the terrain, environment, asset, and project foundations are stable.

## Current Foundation

- A clean Godot 4.8 project configuration.
- A lightweight world root with baseline sky, lighting, and an editor preview camera.
- A reusable world-region scene hierarchy.
- Terrain3D 1.1.0 setup support for editable terrain, foliage instancing, and its ocean workflow.
- Optional ProtonScatter setup support for procedural placement of general scene assets.
- A documented asset and third-party license workflow.
- A headless Godot import and startup check in GitHub Actions.
- A small project validator that checks the repository structure and scene references.

Third-party editor add-ons are downloaded locally by the setup script and are intentionally not committed as large binary dependencies.

## Requirements

- Godot 4.8.
- Python 3.9 or newer for the add-on setup and project validation scripts.
- Git, when cloning the repository.

## Setup

1. Clone the repository.
2. Open a terminal in the repository root.
3. Run:

   ```powershell
   python tools/setup_editor_addons.py
   ```

4. Open the project in Godot.
5. Open Project > Project Settings > Plugins.
6. Enable Terrain3D. Enable ProtonScatter only when you need its generic scene-placement workflow and have verified it in your installed Godot 4.8 build.

To install only Terrain3D:

```powershell
python tools/setup_editor_addons.py --only terrain3d
```

To install only ProtonScatter:

```powershell
python tools/setup_editor_addons.py --only proton-scatter
```

## Validation

Run the repository checks:

```powershell
python tools/validate_project.py
```

GitHub Actions also downloads the current Godot 4.8 release candidate and performs a headless editor import and project startup check. The engine download is updated to the stable 4.8 release once it is published.

## Repository Layout

- `scenes/world/`: world root and world-region templates.
- `assets/`: imported art, models, textures, and audio.
- `resources/`: reusable game and environment resources.
- `addons/`: locally installed editor add-ons.
- `tools/`: setup and validation utilities.
- `docs/`: architecture, add-on, asset, and roadmap documentation.
- `ASSET_LICENSES.md`: third-party asset and add-on license records.
- `AGENTS.md`: project rules for contributors and coding agents.

## Development Rules

- Keep all repository content, code comments, documentation, and pull request text in English.
- Do not add a player or gameplay systems during the foundation stage.
- Do not commit directly to `main`; use focused branches and pull requests.
- Verify third-party licenses and engine compatibility before adding dependencies.
- Keep generated imports, local caches, and downloaded binary add-ons out of Git.
