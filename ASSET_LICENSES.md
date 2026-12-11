# Third-Party Asset and Add-on Licenses

This file records third-party content and tools used by the project.

## Editor Add-ons

### Terrain3D

- **Version:** 1.1.0 stable
- **Source:** https://github.com/TokisanGames/Terrain3D
- **Release:** https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable
- **License:** MIT
- **License text:** https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/LICENSE.txt
- **Installation:** Downloaded locally by `tools/setup_editor_addons.py`.
- **Repository status:** The downloaded add-on folder is ignored by Git because the release contains platform-specific native binaries.

### ProtonScatter

- **Pinned commit:** `7198cc00078ebde61307578137c3f35223c6e438`
- **Source:** https://github.com/HungryProton/scatter
- **Pinned source archive:** https://github.com/HungryProton/scatter/archive/7198cc00078ebde61307578137c3f35223c6e438.zip
- **License:** MIT
- **License file:** https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/LICENSE
- **Installation:** Downloaded locally by `tools/setup_editor_addons.py`.
- **Compatibility note:** The upstream project describes support for Godot 4 but does not publish an explicit Godot 4.8 compatibility matrix. Keep it optional and validate it in the target editor before enabling it.

## Imported Game Assets

No third-party game models, textures, audio, or other art assets have been imported yet.

## Asset Record Template

For each future game asset, record:

- **Name:** Asset or pack name.
- **Creator:** Author or organization.
- **Source:** Direct URL to the asset page.
- **License:** License name and a link to its full text.
- **Attribution:** Required attribution text, or `Not required`.
- **Files:** Files imported into the project.
- **Notes:** Additional restrictions or requirements.

Do not add third-party content until its specific license has been verified.
