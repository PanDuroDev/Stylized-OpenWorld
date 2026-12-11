# Editor Add-ons

## World Region Builder (Project-Built)

- **Version:** 1.0.0.
- **Location:** addons/world_region_builder/.
- **License:** Original project code; no third-party plugin code is copied.
- **Godot compatibility:** Built against Godot 4.8 EditorPlugin APIs.
- **Status:** Enabled by default through project.godot.

This small in-house editor plugin provides a dock for repetitive world-authoring tasks:

- Create a new region scene from scenes/world/regions/region_template.tscn.
- Accept only safe lowercase snake_case names and reject names that can escape the regions directory.
- Preserve existing files and directories; never overwrite an existing destination.
- Save to a temporary scene first, reload it, and rename it into its final location only after a successful save.
- Refresh the editor filesystem and open the new scene only after finalization and reload succeed.
- Open the main world scene or the region template with explicit load-failure status.
- Validate the active scene's Regions container type and each direct region child's type, including empty containers.

The plugin's testable logic lives in addons/world_region_builder/region_builder_core.gd. The Godot headless harness covers naming, collision, template validation, and scene validation. Dock and EditorInterface interactions still require the manual Godot 4.8 desktop-editor checklist in tests/README.md.

It creates scene files only. It does not generate terrain, alter existing scenes, or add gameplay systems.

## Terrain3D

- **Version:** 1.1.0 stable.
- **Source:** https://github.com/TokisanGames/Terrain3D
- **Release:** https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable
- **License:** MIT.
- **License text:** https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/LICENSE.txt
- **Installation:** Downloaded locally by tools/setup_editor_addons.py.
- **Compatibility:** The upstream release notes list Godot 4.5 through 4.8+.

Terrain3D is the primary terrain authoring dependency. It provides editable large-scale terrain, texture layers, LOD, heightmap import, foliage instancing, and an ocean mesh workflow.

Terrain3D is a native GDExtension and its release contains platform-specific binaries. The full release is not stored in this repository. The setup script downloads the official release archive and verifies its pinned SHA-256 digest before extracting the add-on. It validates all archive paths and required descriptor files, stages a complete replacement beside the destination, and swaps it into place only after staging succeeds. A failed verification or staging operation leaves the previous installation untouched.

Install:

    python tools/setup_editor_addons.py --only terrain3d

Then enable Terrain3D in Project > Project Settings > Plugins.

## ProtonScatter (Optional)

- **Pinned commit:** 7198cc00078ebde61307578137c3f35223c6e438.
- **Source:** https://github.com/HungryProton/scatter
- **License:** MIT.
- **Compatibility:** The upstream README describes the add-on as a Godot 4 plugin but does not publish an explicit Godot 4.8 compatibility matrix.

ProtonScatter provides non-destructive procedural placement of packed scenes using shape and modifier rules. It is useful for general props and set dressing. Terrain3D already provides its own foliage instancer, so ProtonScatter should not be used to duplicate basic terrain vegetation work.

Install:

    python tools/setup_editor_addons.py --only proton-scatter

The setup script validates the ZIP archive paths and required plugin descriptor, then stages and swaps the installed folder without deleting a working copy before the replacement is ready. Enable it manually only after checking the editor output and testing it in the target Godot 4.8 build.

## Testing Framework

Run the setup-script tests with:

    python3 -m unittest discover -s tests -p "test_*.py" -v

Run the region-builder tests with:

    godot --headless --path . --script res://tests/godot/region_builder_tests.gd

GitHub Actions runs both suites, the enabled-plugin headless editor import, and main-scene startup. The manual EditorInterface verification checklist is documented in tests/README.md.

## Physics

Godot includes Jolt Physics as a built-in 3D physics engine. The project selects the built-in Jolt engine in project settings; no external Jolt plugin is required.
