# Editor Add-ons

## Terrain3D

- **Version:** 1.1.0 stable.
- **Source:** https://github.com/TokisanGames/Terrain3D
- **Release:** https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable
- **License:** MIT.
- **Godot compatibility:** The upstream release notes list Godot 4.5 through 4.8+.

Terrain3D is the primary terrain authoring dependency. It provides editable large-scale terrain, texture layers, LOD, heightmap import, foliage instancing, and an ocean mesh workflow.

Terrain3D is a native GDExtension and its release contains platform-specific binaries. For that reason, the full release is not stored in this repository. The setup script downloads the official release archive and verifies its published SHA-256 digest before extracting the add-on.

Install:

```powershell
python tools/setup_editor_addons.py --only terrain3d
```

Then enable Terrain3D in Project > Project Settings > Plugins.

## ProtonScatter (Optional)

- **Pinned commit:** `7198cc00078ebde61307578137c3f35223c6e438`.
- **Source:** https://github.com/HungryProton/scatter
- **License:** MIT.
- **Compatibility:** The upstream README describes the add-on as a Godot 4 plugin but does not publish an explicit Godot 4.8 compatibility matrix.

ProtonScatter provides non-destructive procedural placement of packed scenes using shape and modifier rules. It is useful for general props and set dressing. Terrain3D already provides its own foliage instancer, so ProtonScatter should not be used to duplicate basic terrain vegetation work.

Install:

```powershell
python tools/setup_editor_addons.py --only proton-scatter
```

Enable it manually only after checking the editor output and testing it in the target Godot 4.8 build.

## Physics

Godot includes Jolt Physics as a built-in 3D physics engine. The project selects the built-in Jolt engine in project settings; no external Jolt plugin is required.

## Testing Framework

No third-party testing add-on is bundled at this stage. The project uses a Python structure validator and a Godot headless import/startup check in CI. Add a Godot test framework only after its stable release explicitly supports the selected Godot 4.8 version.
