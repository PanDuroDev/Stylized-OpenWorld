# Asset Directory

This directory holds imported game art and audio. The directory is organized by asset purpose:

- `characters/`
- `environment/vegetation/`
- `environment/architecture/`
- `environment/props/`
- `materials/`
- `animations/`
- `audio/music/`
- `audio/sfx/`

Keep original downloads and editable source files separate from optimized in-project exports when licensing permits it.

Before importing an asset:

1. Verify its specific license and attribution requirements.
2. Check that it matches the project's stylized art direction.
3. Check scale, orientation, material setup, texture sizes, and polygon density.
4. Record the source in the root `ASSET_LICENSES.md` file.
5. Test it in an isolated scene before adding it to a world region.

Do not commit generated Godot import caches or duplicate archive downloads.
