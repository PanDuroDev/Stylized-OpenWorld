# Project Architecture

## Current Scope

The project is intentionally in a pre-player foundation stage. It contains no player character, input-driven controller, game loop, quest system, or combat system.

The current scene is an authoring and rendering baseline rather than a playable game level.

## Scene Structure

### World Root

`scenes/world/world.tscn` is the project entry scene. It owns only world-wide presentation and organization:

- World environment and sky.
- Directional sunlight.
- A static preview camera for inspecting the initial scene.
- A container for world regions.

It must not own player logic or region-specific content.

### World Region Template

`scenes/world/regions/region_template.tscn` provides a predictable hierarchy for future world chunks:

- `TerrainRoot`: terrain nodes and terrain-specific resources.
- `VegetationRoot`: foliage and vegetation placement.
- `StructuresRoot`: modular buildings and large structures.
- `PropsRoot`: smaller environmental objects.
- `EnvironmentEffectsRoot`: local particles, fog, and ambient effects.

The template is organizational only. It does not implement dynamic region streaming.

## Project Directories

- `scenes/`: reusable scenes and world composition.
- `scripts/core/`: future engine-independent project services.
- `resources/`: reusable typed resources and shared configuration.
- `assets/`: imported art, materials, and audio.
- `addons/`: locally installed editor plugins.
- `tools/`: setup, validation, and asset-pipeline utilities.
- `tests/`: future automated project tests.

## Dependency Boundaries

- Terrain3D owns editable terrain authoring and its native terrain rendering/instancing workflow.
- ProtonScatter is an optional tool for procedural placement of general packed scenes.
- Godot's built-in Jolt Physics is the selected 3D physics backend.
- No external runtime framework is introduced until a real requirement justifies it.

Do not add multiple terrain or vegetation plugins that duplicate responsibilities.

## Future Region Streaming

Do not implement a world streamer prematurely. First define region dimensions and content conventions, then profile memory, scene loading time, and frame time with representative content. Add streaming only when measurements show it is needed.

## Contribution Rules

- Keep project text, source comments, and documentation in English.
- Use typed GDScript for new project scripts.
- Keep scene responsibilities narrow and avoid monolithic world scenes.
- Keep third-party dependencies pinned and documented.
- Do not introduce player or gameplay systems before the foundation phase is complete.
