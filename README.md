# Stylized Open World

A 3D open-world game with a **stylized** visual direction, built with Godot 4.8 and GDScript.

## Current Status

This repository contains the project's initial technical foundation:

- A Godot project that can be opened in the editor.
- A starter world scene with lighting, sky, and ground.
- A prototype player character with movement and jumping.
- Temporary procedural trees for testing environment layout.
- Asset licensing records and an asset integration plan.

The current geometry is temporary graybox content, not final production art.

## Running the Project

1. Install Godot 4.8.
2. Open the project using `project.godot`.
3. Run the project with `F5`, or run the current scene with `F6`.

### Controls

| Key | Action |
|---|---|
| W / A / S / D | Move |
| Space | Jump |

## Project Structure

- `scenes/`: World, character, and environment scenes.
- `scripts/`: Gameplay logic written in GDScript.
- `assets/`: Art and audio assets to be added.
- `docs/`: Design notes and asset pipeline documentation.
- `ASSET_LICENSES.md`: Asset sources and license records.

## Development Principles

- Prefer high-quality free assets with verified licenses.
- Prefer GLB/glTF for 3D models, characters, and animations.
- Maintain a consistent art direction instead of mixing incompatible asset packs.
- Build the environment as expandable, testable regions.
- Use LOD and MultiMesh where appropriate to maintain performance.
- Work through branches and pull requests; do not commit directly to `main`.

See the [asset pipeline](docs/asset_pipeline.md) and [roadmap](docs/roadmap.md).
