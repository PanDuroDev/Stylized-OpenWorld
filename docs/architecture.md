# Project Architecture

## Current Scope

The project is in a pre-player foundation stage. It contains no player character, controller, gameplay loop, quest system, or combat system. The current world is an authoring and rendering baseline, not a finished playable level.

The first representative region is scenes/world/regions/validation_meadow.tscn. It is a 256 m × 256 m Terrain3D validation scene, not a production biome or completed open world.

## Scene Structure

### World Root

scenes/world/world.tscn is the project entry scene. It owns only world-wide presentation and organization:

- Shared sky and ambient environment.
- Directional sunlight.
- Static preview camera framing the initial validation region.
- The Regions container and instances of authored region scenes.

It does not own regional terrain data, props, vegetation, or gameplay logic.

### World Region Template

scenes/world/regions/region_template.tscn provides a predictable hierarchy:

- TerrainRoot: Terrain3D nodes and terrain-specific resources.
- VegetationRoot: vegetation scenes/nodes that are not managed by Terrain3D's instancer.
- StructuresRoot: buildings and larger structures.
- PropsRoot: local props and scale references.
- EnvironmentEffectsRoot: local effects, particles, and decals.

The in-house World Region Builder creates scenes from this template and validates the basic Regions container structure. It does not generate terrain or alter the main world automatically.

### First Validation Region

validation_meadow is the initial Terrain3D authoring proof:

- A real Terrain3D 1.1.0 node under TerrainRoot.
- A 256 × 256 vertex terrain region at 1 m vertex spacing, aligned to the project grid origin.
- Generated height data with hills and slopes.
- Two manually controlled texture layers using original procedural placeholder textures.
- A modest Terrain3D instancer test using generated mesh-card vegetation placeholders.
- One simple scale marker under PropsRoot.

Terrain map data, the asset list, the material, and source textures are stored under resources/terrain/validation_meadow/; see world_regions.md for the full authoring convention.

## Input Map

Named input actions are defined in project.godot before gameplay scripts exist. See input_map.md. Future systems should depend on action names, not physical keys.

## Project Directories

- scenes/: reusable scenes and world composition.
- resources/: reusable and region-specific resources.
- assets/: imported art, models, textures, and audio.
- addons/world_region_builder/: project-built editor tooling.
- addons/: locally installed third-party editor plugins.
- tools/: setup, region generation, validation, and asset-pipeline utilities.
- tests/: automated project tests and manual editor checks.
- docs/: architecture, authoring, dependency, and production guidance.

## Dependency Boundaries

- World Region Builder owns region-scene creation from the shared template and basic structural validation.
- Terrain3D owns editable terrain, terrain material layers, terrain data storage, and terrain foliage instancing.
- ProtonScatter is optional for general packed-scene placement. It must not duplicate Terrain3D's foliage workflow without a demonstrated need.
- Godot's built-in Jolt Physics is the selected 3D physics backend.
- No external runtime framework is introduced until a real requirement justifies it.

## Future Region Alignment and Streaming

Use the grid and origin rules in world_regions.md. Future 256 m regions should align to integer multiples of the same grid and vertex spacing. Do not implement streaming, world partitioning, cross-region blending, or automatic edge stitching in this milestone.

Profile multiple representative regions first. Add streaming only when memory, scene-load time, and frame-time measurements show it is needed.

## Contribution Rules

- Keep project text, source comments, and PR text in English.
- Use typed GDScript for new project scripts.
- Keep scene responsibilities narrow and avoid monolithic world scenes.
- Keep third-party dependencies pinned and documented.
- Do not introduce player or gameplay systems before the foundation phase is complete.
