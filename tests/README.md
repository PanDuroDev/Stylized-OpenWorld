# Tests

Run the automated checks from the repository root.

## Python add-on setup tests

    python3 -m unittest discover -s tests -p "test_*.py" -v

These tests use only the Python standard library. They exercise:

- SHA-256 verification and rejection of an unexpected Terrain3D archive.
- ZIP path traversal, absolute paths, Windows-style paths, symlink entries, duplicate members, and invalid archives.
- Detection of the exact expected add-on folder and required descriptor files.
- Download failures and cleanup of partial downloads.
- Safe staged replacement, repeat installation, and preservation of the previous add-on when staging fails.
- Terrain3D installation using a locally generated fixture archive; no native add-on binaries are downloaded.

## Godot headless tests

    godot --headless --path . --script res://tests/godot/region_builder_tests.gd

The script uses Godot's built-in SceneTree and assertion helpers. It exercises:

- Valid and invalid lowercase snake_case region names, including empty, malformed, path-manipulating, and overlong values.
- Existing file and directory destination collisions.
- Missing, incomplete, and incorrectly typed region templates.
- A missing active scene, missing or incorrectly typed Regions containers, invalid region children, and valid empty/non-empty containers.

The GitHub Actions workflow runs the Python suite, this Godot harness, the enabled editor-plugin import, and the main-scene startup check using Godot 4.8 RC3.

## Manual Godot 4.8 desktop-editor verification

The headless harness intentionally does not claim to exercise EditorInterface or dock interactions. Verify these behaviors in a Godot 4.8 desktop editor:

1. Confirm the World Region Builder dock appears and its buttons remain usable after closing and reopening the project.
2. Create a region with a valid name such as forest_east; confirm the scene is saved under scenes/world/regions/ and opened in the editor.
3. Try the same name again; confirm the original scene is unchanged and no temporary file remains.
4. Try empty, uppercase, whitespace, punctuation, slash, backslash, and overlong names; confirm each is rejected.
5. Open the world and region-template scenes; confirm failures are reported clearly if either scene is unavailable or unloadable.
6. Validate a scene with no Regions node, a non-Node3D Regions node, an invalid direct child, an empty valid container, and a populated valid container.
7. Confirm the editor filesystem refreshes after successful creation and that no scene is opened after a failed save or finalization.

Save/directory failure paths are reported by the plugin and covered through the explicit cleanup and rollback logic; editor UI fault injection remains a manual verification task.
