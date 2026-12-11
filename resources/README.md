# Shared Resources

Use this directory for reusable Godot resources rather than duplicating configuration across scenes.

Planned resource categories:

- `biomes/`: biome definitions and shared environment profiles.
- `terrain/`: Terrain3D material and asset-dock resources.
- `materials/`: reusable stylized materials.
- `world/`: region metadata and environment settings.

Prefer typed custom Resource scripts when a resource needs a stable schema. Keep scene-specific values inside the scene unless they are genuinely shared.
