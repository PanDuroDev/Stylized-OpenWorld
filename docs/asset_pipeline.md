# Asset Pipeline

## Art Direction

Build a cohesive stylized 3D world. Prefer asset packs with consistent scale, proportions, material response, palette, and level of detail.

## Candidate Sources

These are discovery sources only. An asset pack is not considered approved or imported until its individual license and technical suitability have been checked.

- [Quaternius](https://quaternius.com/): stylized characters, environments, vegetation, and props.
- [KayKit](https://kaylousberg.com/): stylized environment and character packs.
- [Kenney](https://kenney.nl/assets): props, UI assets, models, and audio.
- [Poly Haven](https://polyhaven.com/): materials, HDRIs, and models for selected realistic details.
- [Sonniss GDC](https://gdc.sonniss.com/): sound effects.
- [Pixabay](https://pixabay.com/): music and sound effects under its content license.

## Supported Asset Formats

- Prefer GLB/glTF for 3D scenes, static models, and rigged characters.
- Use PNG or other lossless formats for hand-painted textures and masks where appropriate.
- Use OGG or WAV for audio, selecting compression and sample rates based on the final use.
- Keep editable source files when redistribution terms permit it.

## Asset Acceptance Requirements

1. Verify the license on the specific asset or pack page.
2. Check whether commercial use, modification, and redistribution are allowed.
3. Record the asset source and license in `ASSET_LICENSES.md`.
4. Check scale, orientation, coordinate conventions, materials, texture sizes, and skeleton compatibility.
5. Test each imported asset in an isolated sample scene before adding it to a world region.
6. Do not commit large raw downloads, generated imports, or duplicate source archives.
7. Do not mix art packs until their visual consistency has been checked in the same lighting setup.

## Folder Organization

- `assets/characters/`
- `assets/environment/vegetation/`
- `assets/environment/architecture/`
- `assets/environment/props/`
- `assets/materials/`
- `assets/animations/`
- `assets/audio/music/`
- `assets/audio/sfx/`

## World-Building Workflow

1. Establish a small terrain test area in Terrain3D.
2. Validate the terrain material, lighting, scale, and import settings.
3. Select a cohesive vegetation set and test its scale and silhouettes.
4. Use Terrain3D foliage instancing for terrain vegetation.
5. Use ProtonScatter only where its general scene-placement workflow provides a clear benefit.
6. Build modular structures and props as separate scenes.
7. Profile density, draw calls, shadow cost, and memory use before expanding the region.

## Performance Guidelines

- Use Terrain3D LOD and region settings deliberately.
- Use MultiMesh-based instancing for repeated vegetation and props.
- Keep texture sizes, material counts, and shadow-casting objects under control.
- Divide the world into independently manageable regions.
- Stream regions only after measuring actual memory and frame-time needs.
- Avoid adding multiple plugins that duplicate the same terrain or foliage responsibilities.
