# Roadmap

## Phase 0: Project and Tooling Foundation

- [x] Initialize the Godot 4.8 project.
- [x] Remove prototype player and gameplay code from the foundation scope.
- [x] Create a minimal world root with sky, lighting, and a preview camera.
- [x] Add a reusable world-region scene hierarchy.
- [x] Add a reproducible Terrain3D 1.1.0 setup script.
- [x] Add optional, commit-pinned ProtonScatter setup support.
- [x] Document add-on installation, asset intake, and licenses.
- [x] Add project structure validation and headless CI checks.

## Phase 1: World-Authoring Foundation

- [ ] Install and validate Terrain3D in the target Godot 4.8 build.
- [ ] Create a small terrain test region with height, slope, and material layers.
- [ ] Establish reusable terrain material and asset-dock resources.
- [ ] Validate foliage instancing with a small, consistent vegetation set.
- [ ] Establish world-region naming, dimensions, and origin conventions.
- [ ] Evaluate region streaming requirements using measured memory and performance.
- [ ] Test the optional ProtonScatter workflow before enabling it for production use.

## Phase 2: Art and Environment Library

- [ ] Approve a consistent stylized vegetation collection.
- [ ] Approve modular architecture and environment props.
- [ ] Establish material and texture budgets.
- [ ] Import and document the first production-ready asset packs.
- [ ] Create reusable biome and environment profiles.
- [ ] Establish environment audio categories and source records.

## Phase 3: Player and Core Gameplay

- [ ] Define the player requirements and movement reference.
- [ ] Select and rig the player character.
- [ ] Implement movement, camera, animation, and interaction systems.
- [ ] Add save data and basic gameplay state.
- [ ] Test the player against the established terrain and region setup.

## Phase 4: Open-World Systems

- [ ] Design the exploration loop and points of interest.
- [ ] Add quests and progression.
- [ ] Add NPCs and world interactions.
- [ ] Implement region streaming if profiling shows it is needed.
- [ ] Add final audio, optimization, and platform testing.

> Do not start Phase 3 until the terrain and world-authoring foundation is stable.
