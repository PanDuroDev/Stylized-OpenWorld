#!/usr/bin/env python3
"""Validate the procedural-terrain add-on and its repository integration."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = (
    "addons/procedural_terrain_generator/plugin.cfg",
    "addons/procedural_terrain_generator/plugin.gd",
    "addons/procedural_terrain_generator/procedural_terrain_dock.gd",
    "addons/procedural_terrain_generator/procedural_terrain_generator_core.gd",
    "tests/godot/procedural_terrain_generator_tests.gd",
    "tests/godot/procedural_terrain_visual_diagnostics.gd",
    "docs/procedural_terrain_generator.md",
    "tools/create_first_terrain_region.gd",
    "scenes/world/regions/validation_meadow.tscn",
)
ARABIC = re.compile(r"[\u0600-\u06FF]")


def fail(message: str) -> int:
    print(f"ERROR: {message}", file=sys.stderr)
    return 1


def main() -> int:
    missing = [path for path in REQUIRED if not (ROOT / path).is_file()]
    if missing:
        return fail("Missing procedural-terrain files: " + ", ".join(missing))

    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    plugin_path = "res://addons/procedural_terrain_generator/plugin.cfg"
    enabled = re.search(r'^enabled=PackedStringArray\((.*?)\)$', project, re.MULTILINE)
    if enabled is None or plugin_path not in enabled.group(1):
        return fail("The Procedural Terrain Generator plugin is not enabled.")

    config = (ROOT / "addons/procedural_terrain_generator/plugin.cfg").read_text(
        encoding="utf-8"
    )
    if 'name="Procedural Terrain Generator"' not in config:
        return fail("The editor add-on descriptor is invalid.")

    generator = (ROOT / "tools/create_first_terrain_region.gd").read_text(
        encoding="utf-8"
    )
    if (
        "procedural_terrain_generator_core.gd" not in generator
        or "TerrainGeneratorCore.generate(settings)" not in generator
    ):
        return fail("The validation-region script does not use the shared generator core.")
    if "--replace-existing" not in generator:
        return fail("The validation-region script lacks explicit safe-replacement handling.")

    scene = (ROOT / "scenes/world/regions/validation_meadow.tscn").read_text(
        encoding="utf-8"
    )
    if 'data_directory = "res://resources/terrain/validation_meadow/data"' not in scene:
        return fail("The validation meadow does not use its expected Terrain3D resource layout.")

    for path in ROOT.rglob("*"):
        if not path.is_file() or path.suffix.lower() not in {".gd", ".md", ".cfg", ".py", ".godot"}:
            continue
        if ".git" in path.parts or ".godot" in path.parts:
            continue
        try:
            content = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if ARABIC.search(content):
            return fail(f"Arabic text found in project file: {path.relative_to(ROOT)}")

    print("Procedural Terrain Generator integration validation passed.")
    print("Editor add-on, generator core, test harness, documentation, and plugin enablement are present.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
