# Editor Add-ons

Third-party editor add-ons are installed locally and are excluded from Git because Terrain3D includes platform-specific native binaries.

From the project root, run:

```powershell
python tools/setup_editor_addons.py
```

The default command installs:

- Terrain3D 1.1.0 stable.
- ProtonScatter at the commit pinned in the setup script.

Install only Terrain3D:

```powershell
python tools/setup_editor_addons.py --only terrain3d
```

Install only ProtonScatter:

```powershell
python tools/setup_editor_addons.py --only proton-scatter
```

After installation, open Project > Project Settings > Plugins. Enable Terrain3D. ProtonScatter is optional and should remain disabled until it has been tested in the target editor build.

Do not commit downloaded add-on folders. The setup script is the reproducible source for these local dependencies.
