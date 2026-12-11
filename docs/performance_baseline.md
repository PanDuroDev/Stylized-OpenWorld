# Performance Baseline

## Validation Setup

The first representative terrain sample is intentionally small and is a content/technology validation target, not a performance target for the finished open world.

| Item | Recorded setup |
|---|---|
| Engine | Godot 4.8 stable |
| Terrain extension | Terrain3D 1.1.0 stable |
| Renderer setting | Forward+ (forward_plus) |
| Project viewport | 1600 × 900 |
| Terrain footprint | 256 m × 256 m |
| Terrain region size | 256 vertices |
| Vertex spacing | 1 m |
| Terrain texture layers | 2 procedural placeholder layers |
| Vegetation test | 1 generated mesh-card asset; 81 intended transforms |
| Structure/prop test | 1 simple scale marker |
| Terrain storage | One region data directory under resources/terrain/validation_meadow/data/ |

The generator prints the actual loaded region count, height range, and created transform count. The headless region test independently checks persisted region data, elevation variation, two texture assets, and the loaded instancer count. Use the CI log as the recorded source for those values rather than copying estimates into this document.

## Player Prototype

The player uses a single CharacterBody3D and one SpringArm3D camera rig. The placeholder capsule, camera collision shape, and current movement configuration are intentionally small. This milestone adds no production character assets, animation system, or additional runtime framework.

The baseline movement values are stored in resources/player/default_player_movement.tres and documented in player_controller.md. These values are initial tuning defaults, not measured performance or final gameplay balance.

## Measurements Not Yet Available

The automated validation uses a headless Linux CI runner. It validates loading, resource integrity, scene startup, and deterministic controller logic; it does **not** provide representative desktop GPU profiling or replace manual interactive gameplay verification.

The following are intentionally unreported until measured in the Godot desktop editor on the target machine:

- Average/worst-case frame time and FPS.
- CPU and GPU frame time.
- System RAM and VRAM use.
- GPU model, driver, and actual rendering resolution during visual inspection.
- Terrain rendering/collision cost and vegetation shadow cost under a moving camera.
- Interactive movement feel, jump clearance, crouch clearance, and camera collision in the desktop runtime.

Do not infer these values from headless CI or invent benchmark numbers. Record the machine, driver, renderer, viewport, camera position, warm-up period, capture duration, and profiler source when these measurements are collected.

## Profiling Gate Before World Expansion

Before increasing the region size or adding production vegetation, record:

- Average and worst-case frame time, plus CPU/GPU timing where available.
- System RAM and VRAM usage.
- Number of visible terrain regions.
- Visible foliage and prop instance counts.
- Texture memory, active material count, and shadow settings.
- Import time and scene load time.

Do not implement region streaming, world partitioning, or aggressive quality tiers until representative multi-region measurements demonstrate a need.
