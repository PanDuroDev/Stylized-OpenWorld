# Contributor and Coding-Agent Instructions

## Language

- Keep all repository files, documentation, comments, commit messages, and pull request text in English.
- Do not add Arabic text to the project.

## Project Stage

- The repository is currently establishing the technical and world-authoring foundation.
- Do not add a player character, player controller, movement input, combat, quests, or other gameplay systems in this stage.
- Do not treat the current world root as a finished level. It is a minimal authoring baseline.

## Engine and Dependencies

- Target Godot 4.8.
- Use GDScript unless a clear project requirement justifies another language.
- Terrain3D 1.1.0 stable is the primary terrain authoring dependency.
- ProtonScatter is optional and pinned by the setup script. Verify it in the target Godot build before enabling or relying on it.
- Use Godot's built-in Jolt Physics. Do not add the legacy external Jolt extension.
- Do not add overlapping terrain, foliage, or scattering plugins without a documented technical reason.

## Asset and License Rules

- Verify the license of each asset or add-on before importing it.
- Record all sources, license names, and attribution requirements in ASSET_LICENSES.md.
- Do not commit downloaded native plugin binaries, generated import caches, or unneeded raw archives.
- Prefer GLB/glTF for imported 3D content.

## Architecture

- Keep world-wide settings in the world root.
- Keep region-specific content inside region scenes.
- Keep reusable resources in resources/.
- Do not implement region streaming until representative content has been profiled.
- Prefer small, typed, single-responsibility scripts.

## Git Workflow

- Never commit directly to main.
- Start from the latest main branch and use a focused feature or chore branch.
- Do not rewrite or force-push another agent's branch.
- Open a draft pull request for review.
- Run the repository validator and Godot headless checks before marking a pull request ready.
