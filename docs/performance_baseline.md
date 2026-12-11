# Performance Baseline

## Current Stage

No production terrain, vegetation, player, or gameplay systems are present yet. Performance decisions must be based on representative test scenes rather than assumptions about a future full world.

## Initial Rules

- Keep the first Terrain3D test region small.
- Verify the selected renderer and graphics driver before tuning quality.
- Test the Terrain3D region count and LOD distances with a small number of materials.
- Add vegetation gradually and measure instance counts, shadow cost, and frame time.
- Use MultiMesh or the Terrain3D foliage instancer for repeated vegetation.
- Avoid high-resolution textures until the full material pipeline has been tested.
- Keep imported source assets separate from optimized runtime assets.

## Profiling Gate Before World Expansion

Before expanding a region, record:

- Average and worst-case frame time.
- GPU and CPU frame time where available.
- System RAM and VRAM usage.
- Number of visible terrain regions.
- Visible foliage and prop instance counts.
- Texture memory and active material count.

Do not implement region streaming or aggressive quality tiers until these measurements demonstrate a need.
