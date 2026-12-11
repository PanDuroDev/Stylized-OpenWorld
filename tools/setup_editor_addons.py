#!/usr/bin/env python3
"""Download pinned editor add-ons into the local Godot project."""

from __future__ import annotations

import argparse
import hashlib
import shutil
import sys
import tempfile
import urllib.error
import urllib.request
import zipfile
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[1]
ADDONS_DIR = PROJECT_ROOT / "addons"

TERRAIN3D_VERSION = "1.1.0-stable"
TERRAIN3D_URL = (
    "https://github.com/TokisanGames/Terrain3D/releases/download/"
    "v1.1.0-stable/Terrain3D_v1.1.0-stable.zip"
)
TERRAIN3D_SHA256 = (
    "51b78bc758f5759cbc8eaaab14e5cf4e8661717e265fdd760f5abf945f15b243"
)

PROTON_SCATTER_COMMIT = "7198cc00078ebde61307578137c3f35223c6e438"
PROTON_SCATTER_URL = (
    "https://codeload.github.com/HungryProton/scatter/zip/"
    + PROTON_SCATTER_COMMIT
)


def download_file(url: str, destination: Path) -> None:
    request = urllib.request.Request(
        url,
        headers={"User-Agent": "StylizedOpenWorld-AddonSetup/1.0"},
    )
    print(f"Downloading: {url}")
    with urllib.request.urlopen(request, timeout=90) as response:
        with destination.open("wb") as output:
            shutil.copyfileobj(response, output)


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_extract(archive_path: Path, destination: Path) -> None:
    destination.mkdir(parents=True, exist_ok=True)
    destination_root = destination.resolve()

    with zipfile.ZipFile(archive_path) as archive:
        for member in archive.infolist():
            target = (destination / member.filename).resolve()
            if target != destination_root and destination_root not in target.parents:
                raise RuntimeError(
                    f"Archive contains an unsafe path: {member.filename}"
                )
            archive.extract(member, destination)


def replace_directory(source: Path, destination: Path) -> None:
    if destination.exists():
        shutil.rmtree(destination)
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copytree(source, destination)


def install_terrain3d(temp_root: Path) -> None:
    archive_path = temp_root / "terrain3d.zip"
    extract_root = temp_root / "terrain3d"

    download_file(TERRAIN3D_URL, archive_path)
    actual_digest = sha256_file(archive_path)
    if actual_digest.lower() != TERRAIN3D_SHA256:
        raise RuntimeError(
            "Terrain3D archive SHA-256 mismatch. The download was not installed."
        )

    safe_extract(archive_path, extract_root)
    descriptors = list(extract_root.rglob("terrain.gdextension"))
    addon_source = next(
        (
            item.parent
            for item in descriptors
            if item.parent.name == "terrain_3d"
            and (item.parent / "plugin.cfg").is_file()
        ),
        None,
    )
    if addon_source is None:
        raise RuntimeError(
            "Could not locate Terrain3D's terrain_3d add-on folder in the archive."
        )

    replace_directory(addon_source, ADDONS_DIR / "terrain_3d")
    print(f"Installed Terrain3D {TERRAIN3D_VERSION}.")


def install_proton_scatter(temp_root: Path) -> None:
    archive_path = temp_root / "proton_scatter.zip"
    extract_root = temp_root / "proton_scatter"

    download_file(PROTON_SCATTER_URL, archive_path)
    safe_extract(archive_path, extract_root)

    plugin_configs = list(extract_root.rglob("plugin.cfg"))
    addon_source = next(
        (
            item.parent
            for item in plugin_configs
            if item.parent.name == "proton_scatter"
        ),
        None,
    )
    if addon_source is None:
        raise RuntimeError(
            "Could not locate ProtonScatter's proton_scatter add-on folder."
        )

    replace_directory(addon_source, ADDONS_DIR / "proton_scatter")
    print(f"Installed ProtonScatter at commit {PROTON_SCATTER_COMMIT}.")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Install the project's pinned Godot editor add-ons."
    )
    parser.add_argument(
        "--only",
        choices=("all", "terrain3d", "proton-scatter"),
        default="all",
        help="Install all add-ons or only one selected add-on.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    try:
        with tempfile.TemporaryDirectory(
            prefix="stylized-open-world-addons-"
        ) as temp_directory:
            temp_root = Path(temp_directory)

            if args.only in ("all", "terrain3d"):
                install_terrain3d(temp_root)

            if args.only in ("all", "proton-scatter"):
                install_proton_scatter(temp_root)

        print()
        print("Add-on installation completed.")
        print("Open the project in Godot and review Project > Project Settings > Plugins.")
        print("Enable Terrain3D. Enable ProtonScatter only after validating it locally.")
        return 0
    except (OSError, RuntimeError, urllib.error.URLError, zipfile.BadZipFile) as error:
        print(f"Add-on installation failed: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
