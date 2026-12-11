# Project Input Map

The project defines named input actions before implementing the player or any gameplay systems. Future scripts should reference action names instead of hard-coding keyboard or mouse events.

Change bindings at any time through **Project > Project Settings > Input Map**.

## Movement

| Action | Default binding | Intended use |
|---|---|---|
| move_forward | W / Up Arrow | Move forward |
| move_backward | S / Down Arrow | Move backward |
| move_left | A / Left Arrow | Move left |
| move_right | D / Right Arrow | Move right |
| jump | Space | Jump |
| sprint | Left or Right Shift | Sprint modifier |
| crouch | Left or Right Ctrl | Crouch modifier |

## Interaction

| Action | Default binding | Intended use |
|---|---|---|
| interact | E | Interact with a world object |
| primary_action | Left Mouse Button | Primary context action |
| secondary_action | Right Mouse Button | Secondary context action |

## Menus and World Navigation

| Action | Default binding | Intended use |
|---|---|---|
| pause_game | Escape | Open or close the pause menu |
| open_inventory | I | Open the inventory |
| open_world_map | M | Open the world map |

## Camera

| Action | Default binding | Intended use |
|---|---|---|
| camera_zoom_in | Mouse Wheel Up | Zoom in |
| camera_zoom_out | Mouse Wheel Down | Zoom out |
| camera_reset | Home | Reset the camera |

## Conventions

- Use Input.get_vector("move_left", "move_right", "move_forward", "move_backward") for four-direction movement.
- Use Input.is_action_pressed() for continuous modifiers such as sprint and crouch.
- Use Input.is_action_just_pressed() for one-shot actions such as jump, interact, and opening menus.
- Mouse motion for camera look should be handled through input events and mouse-capture state, not represented as a keyboard action.
- These bindings are defaults, not permanent design decisions. A future settings screen may add user rebinding and saved preferences.
- Keep gameplay scripts independent of physical key codes.
