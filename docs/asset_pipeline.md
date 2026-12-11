# Asset Pipeline

## Art Direction

Maintain a cohesive stylized 3D world. Prefer high-quality free assets with clear, compatible licenses.

## Candidate Sources

These are candidate sources for asset discovery. Listing a source does not mean that any of its asset packs have been downloaded or imported.

- [Quaternius](https://quaternius.com/): Stylized characters, environments, vegetation, and props.
- [KayKit](https://kaylousberg.com/): Environment, character, and low-poly asset packs.
- [Kenney](https://kenney.nl/assets): Props, UI assets, models, and audio.
- [Poly Haven](https://polyhaven.com/): Materials, HDRIs, and models when more realistic elements are needed.
- [Crateyard](https://crateyard.com/animations): Humanoid animations.
- [Sonniss GDC](https://gdc.sonniss.com/): Sound effects.
- [Pixabay](https://pixabay.com/): Music and sound effects, subject to the applicable content license.

## Asset Acceptance Requirements

1. Verify the license on the specific asset or pack page. Do not rely only on a site's general license statement.
2. Record the asset name, source URL, license, and any required attribution in `ASSET_LICENSES.md`.
3. Prefer GLB/glTF for models, characters, and animations.
4. Check scale, orientation, axis conventions, materials, and skeleton compatibility before integrating an asset.
5. Test each asset in a small isolated scene before adding it to the main world.
6. Do not redistribute raw asset files beyond the permissions granted by their licenses.

## Folder Organization

- `assets/characters/`
- `assets/environment/vegetation/`
- `assets/environment/architecture/`
- `assets/environment/props/`
- `assets/materials/`
- `assets/animations/`
- `assets/audio/music/`
- `assets/audio/sfx/`

## Performance Guidelines

- Use LOD for distant meshes where appropriate.
- Use MultiMesh for dense repetition of vegetation and other repeated objects.
- Keep texture sizes and material counts under control.
- Divide the world into loadable regions instead of placing the entire world in one scene.
- Do not add Terrain3D or another external plugin until its compatibility with the selected Godot version has been verified.
