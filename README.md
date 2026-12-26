# Mile Zero • West Bengal

A community project bringing recognisable streets, landmarks and local bus services to West Bengal in BeamNG.drive using [EarthNG](https://github.com/Alezx311/earthng).

**v1.3 · Victoria Memorial** — experimental developer build for Windows. This repository contains the mod source and local build tools. It does not include the game, a prebuilt EarthNG archive or map packs.

![Victoria Memorial geometry preview with the garden approach](Victoria13.png)

*Generated model preview. The game supplies the terrain, paths, water and existing buildings.*

## Help build the map

[Read the contribution guide](CONTRIBUTING.md) · [Report a problem or propose a landmark](../../issues/new) · [See the roadmap](ROADMAP.md)

Local knowledge is useful even without a game installation. Submit a place name, map link, viewing direction and the details that make it recognisable. For code changes, fork the repository and open a pull request against main.

## Try the source checks

Run these commands from the repository root with Python 3.11 or newer. The quick checks need no game files.

~~~sh
python -m pip install -r requirements.txt
python smoke.py
~~~

This generates motion11.lua from the source and checks bus door interlocks, boarding, landmark placement and blocked garden sites.

## Build the map locally

Use a separate development checkout on Windows with PowerShell 7, Python, Nirmala UI and Bahnschrift. Run the source checks above first. Use only trusted game and EarthNG inputs. The build runs Lua from your local archive.

1. Obtain [EarthNG](https://github.com/Alezx311/earthng) separately. Copy the **unmodified** supported earthng_planet.zip to the checkout root as original.zip. Keep your backup outside the checkout. Do not use an already patched copy.
2. Check the SHA-256 with PowerShell using `Get-FileHash .\original.zip`. The supported hash is `75b93f136b580e633faa65f74e814cffd376696cbfc3e72b9b4b3cab4a7d2eed`. Other versions need a reviewed patch port.
3. The current bus generator uses the two locally generated Kolkata archives matching `earthng_eastern*3e4c*.zip` and `earthng_eastern*e233*.zip` in `%LOCALAPPDATA%\BeamNG\BeamNG.drive\current\mods`. The identifiers and coordinate frames are specific to the original project region. A different export may need adaptation. Run the following commands from the root.

~~~powershell
python -X utf8 build_mod.py
python -X utf8 test11.py
python -X utf8 test13.py
python -X utf8 preview13.py
~~~

The build writes six ZIPs in dist and leaves your live installation untouched. Open Victoria13.html for the interactive model preview. Use the --refresh flag on build_mod.py after a map data or bus generator change. The full atlas additionally needs the d99b, d2eb, 5857 and f2aa regional archives. Run scan12.py then catalog12.py to generate Landmarks12.html locally.

### Local play and rollback

With BeamNG closed, back up the existing earthng_planet.zip and any matching mz_ archives outside the mods folder. Copy the six ZIPs from dist into the mods folder, replacing the matching files. Keep the original area packs enabled. Load the EarthNG world and visit Victoria Memorial near 22.545° N, 88.343° E. To undo, close the game, remove only the files added by this build and restore the backups.

The v1.3 geometry is an approximation for near tiles. Collision and distant scenery still come from the original map. Bus routes are short generated segments with animated passengers. Coverage and appearance need local checks.

## Credits and usage

[MIT](LICENSE) covers original Mile Zero code. BeamNG.drive and EarthNG belong to their respective creators. Their software, assets and licenses are separate. Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) under ODbL. Respect upstream terms when generating or sharing derived data. Keep builds, extracted game code, map exports and third-party reference photographs out of pull requests.
