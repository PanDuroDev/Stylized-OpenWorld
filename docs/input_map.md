# Project Input Map

The project defines named input actions before implementing gameplay systems. Runtime scripts reference action names rather than hard-coding keyboard or mouse events.

Change keyboard bindings at any time through **Project > Project Settings > Input Map**.

## Movement

| Action | Default binding | Intended use |
|---|---|---|
| move_forward | W / Up Arrow | Move forward relative to the camera orbit |
| move_backward | S / Down Arrow | Move backward relative to the camera orbit |
| move_left | A / Left Arrow | Move left relative to the camera orbit |
| move_right | D / Right Arrow | Move right relative to the camera orbit |
| jump | Space | Jump while grounded |
| sprint | Left or Right Shift | Sprint modifier |
| crouch | Left or Right Ctrl | Crouch modifier |

## Interaction

| Action | Default binding | Intended use |
|---|---|---|
| interact | E | Reserved for a future world interaction |
| primary_action | Left Mouse Button | Reserved for a future primary context action |
| secondary_action | Right Mouse Button | Reserved for a future secondary context action |

## Menus and World Navigation

| Action | Default binding | Intended use |
|---|---|---|
| pause_game | Escape | Release the captured mouse; a pause menu is not part of this milestone |
| open_inventory | I | Reserved for a future inventory |
| open_world_map | M | Reserved for a future world map |

## Camera

| Action | Default binding | Intended use |
|---|---|---|
| camera_zoom_in | Mouse Wheel Up | Decrease camera distance |
| camera_zoom_out | Mouse Wheel Down | Increase camera distance |
| camera_reset | Home | Reset orbit, pitch, and zoom |

## Mouse Capture

- The runtime starts with the pointer visible.
- A left click in the game viewport captures the pointer for camera orbit.
- Escape releases the pointer.
- Losing application focus also releases the pointer.
- Mouse motion affects the camera only while captured.

## Conventions

- Use Input.get_vector("move_left", "move_right", "move_forward", "move_backward") for four-direction movement.
- Use Input.is_action_pressed() for continuous modifiers such as sprint and crouch.
- Use Input.is_action_just_pressed() for one-shot actions such as jump and camera zoom/reset.
- Mouse motion for camera look is handled through input events and mouse-capture state, not represented as a keyboard action.
- These bindings are defaults, not permanent design decisions. A future settings screen may add user rebinding and saved preferences.
- Keep gameplay scripts independent of physical key codes.
