# Baseline Player Controller and Camera

## Scene Boundaries

- scenes/player/player.tscn is a replaceable CharacterBody3D scene. Its capsule mesh is a visual placeholder, not a final character asset.
- scripts/player/player_controller.gd owns planar movement, gravity, jumping, sprinting, crouching, floor response, and facing direction.
- scripts/player/third_person_camera_rig.gd owns camera follow/orbit, pitch limits, zoom/reset, mouse capture/release, and camera collision.
- resources/player/default_player_movement.tres stores movement values independently from controller logic.
- scenes/world/world.tscn owns the Actors container and PlayerSpawnPoint. Player actors are not children of region scenes.
- The player reads the spawn surface elevation from the active Terrain3D data resource. The scene does not hard-code a terrain height.

Keep the controller and camera replaceable independently. Do not add combat, health, inventory, quests, NPCs, progression, multiplayer, save/load, or a complex animation framework in this milestone.

## Default Movement Tuning

| Setting | Default |
|---|---:|
| Walk speed | 4.5 m/s |
| Sprint speed | 7.0 m/s |
| Crouch speed | 2.2 m/s |
| Horizontal acceleration | 18 m/s² |
| Horizontal deceleration | 24 m/s² |
| Jump velocity | 5.0 m/s |
| Gravity | 9.8 m/s² |
| Standing capsule height | 1.8 m |
| Crouching capsule height | 1.15 m |
| Maximum walkable slope | 48 degrees |
| Floor snap distance | 0.35 m |

These are initial defaults exposed by a Resource. They are not final balance values. The capsule radius is 0.35 m.

## Controls

| Input | Action |
|---|---|
| W / Up Arrow | Move forward relative to camera yaw |
| S / Down Arrow | Move backward relative to camera yaw |
| A / Left Arrow | Move left relative to camera yaw |
| D / Right Arrow | Move right relative to camera yaw |
| Space | Jump while grounded |
| Left / Right Shift | Sprint |
| Left / Right Ctrl | Crouch |
| Mouse wheel up/down | Zoom in/out |
| Home | Reset camera orbit and zoom |
| Left mouse click | Capture pointer for camera orbit |
| Escape | Release pointer |
| Application focus lost | Release pointer automatically |

Mouse look is active only while the pointer is captured. The camera does not capture the pointer automatically at startup.

## Camera Behavior

The camera rig is a separate top-level Node3D child of the player scene. It follows a point above the player's ground-contact origin using exponential smoothing. Horizontal orbit is independent from the player's visual facing direction. Vertical orbit is clamped to prevent camera flipping.

SpringArm3D uses a sphere cast and collision mask 1 to keep the camera away from nearby terrain and geometry. The player CharacterBody3D RID is explicitly excluded from the spring-arm query. The camera's near-plane/collision behavior should still be inspected around narrow props and steep terrain during desktop testing.

## Automated Checks

Run:

    godot --headless --path . --script res://tests/godot/player_controller_tests.gd

The test checks the movement tuning resource, deterministic horizontal-velocity and pitch-clamp helpers, player scene node types, and world spawn/player composition. GitHub Actions also imports the project and starts the main world scene.

A successful headless scene startup does not prove interactive movement, terrain collision, mouse capture, or camera obstruction behavior.

## Manual Desktop Runtime Checklist

Run the project in the exact Godot 4.8 desktop build used for development and record the full build string and OS/GPU environment. Then verify:

1. The player appears at PlayerSpawnPoint on the Terrain3D surface, not at a guessed hard-coded elevation.
2. Walk in all four directions on flat ground and across representative slopes.
3. Confirm diagonal movement is not faster than straight movement.
4. Jump from flat ground and a slope; confirm the player lands and remains grounded.
5. Sprint, release sprint, crouch, and stand again.
6. Attempt to stand beneath a low obstruction; the capsule must remain crouched until there is clearance.
7. Walk around the scale marker and any nearby geometry; confirm the capsule does not pass through them or jitter continuously.
8. Orbit in both directions and to the pitch limits; confirm there is no camera flipping.
9. Move the camera behind terrain/props and verify SpringArm3D shortens the arm instead of leaving the view inside geometry.
10. Zoom in/out, reset with Home, capture with a left click, release with Escape, and verify focus loss releases the pointer.
11. Repeat at the project viewport (1600 × 900) and a smaller window size.

Record automated and manual results separately. Do not describe headless checks as manual gameplay verification.
