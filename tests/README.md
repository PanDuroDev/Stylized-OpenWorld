# Tests

The foundation currently uses:

- `tools/validate_project.py` for repository and scene-reference checks.
- Godot's headless editor import to validate project and resource loading.
- A headless main-scene startup check in GitHub Actions.

No third-party test framework is pinned yet because its stable compatibility with the selected Godot 4.8 build must be verified first.

Future tests should cover world-region resources, terrain setup, asset manifests, and any runtime systems added after the foundation stage.
