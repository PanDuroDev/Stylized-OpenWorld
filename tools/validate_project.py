#!/usr/bin/env python3
"""Validate the pre-player Godot project foundation."""

from __future__ import annotations

import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PROJECT_FILE = ROOT / "project.godot"
EXPECTED_MAIN_SCENE = "res://scenes/world/world.tscn"
FORBIDDEN_PLAYER_FILES = (
    ROOT / "scenes/player/player.tscn",
    ROOT / "scripts/player/player_controller.gd",
)


def fail(message: str) -> int:
    print(f"ERROR: {message}", file=sys.stderr)
    return 1


def main() -> int:
    if not PROJECT_FILE.is_file():
        return fail("project.godot is missing.")

    project_text = PROJECT_FILE.read_text(encoding="utf-8")

    if 'config/features=PackedStringArray("4.8")' not in project_text:
        return fail("The project is not configured for Godot 4.8.")

    main_scene_match = re.search(
        r'^run/main_scene="([^"]+)"$',
        project_text,
        flags=re.MULTILINE,
    )
    if main_scene_match is None:
        return fail("The main scene is not configured.")

    main_scene = main_scene_match.group(1)
    if main_scene != EXPECTED_MAIN_SCENE:
        return fail(f"Unexpected main scene: {main_scene}")

    main_scene_path = ROOT / main_scene.removeprefix("res://")
    if not main_scene_path.is_file():
        return fail(f"Main scene does not exist: {main_scene}")

    if '3d/physics_engine="Jolt Physics"' not in project_text:
        return fail("The built-in Jolt Physics backend is not selected.")

    for forbidden_path in FORBIDDEN_PLAYER_FILES:
        if forbidden_path.exists():
            return fail(
                f"Player/gameplay content is outside the foundation scope: "
                f"{forbidden_path.relative_to(ROOT)}"
            )

    for obsolete_action in ("move_forward", "move_back", "move_left", "move_right", "jump"):
        if re.search(
            rf'^\s*{re.escape(obsolete_action)}=',
            project_text,
            flags=re.MULTILINE,
        ):
            return fail(f"Player input action should not exist yet: {obsolete_action}")

    required_paths = (
        ROOT / "scenes/world/regions/region_template.tscn",
        ROOT / "docs/architecture.md",
        ROOT / "docs/addons.md",
        ROOT / "tools/setup_editor_addons.py",
        ROOT / "tools/validate_project.py",
        ROOT / "AGENTS.md",
        ROOT / "ASSET_LICENSES.md",
    )
    for path in required_paths:
        if not path.is_file():
            return fail(f"Required foundation file is missing: {path.relative_to(ROOT)}")

    scene_files = list((ROOT / "scenes").rglob("*.tscn"))
    for scene_file in scene_files:
        scene_text = scene_file.read_text(encoding="utf-8")
        for resource_path in re.findall(r'path="res://([^"]+)"', scene_text):
            referenced_path = ROOT / resource_path
            if not referenced_path.exists():
                return fail(
                    f"Missing scene resource {resource_path} referenced by "
                    f"{scene_file.relative_to(ROOT)}"
                )

    print("Project structure validation passed.")
    print(f"Main scene: {main_scene}")
    print(f"Scenes checked: {len(scene_files)}")
    print("No player or gameplay code is present in the foundation.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
