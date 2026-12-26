# Contributing to Mile Zero

Start with an issue describing the location or behaviour you want to change. Search existing issues first. For a place report, include coordinates, approach direction, a reference link and what looks wrong. Upload only images you have permission to share. Crop out personal details and avoid raw session logs.

## Submit a patch

1. Fork this project and clone your fork. Create a branch such as feat/maidan-railings.
2. Make one focused change. Keep existing road and pedestrian clearance, avoid duplicate objects on tile boundaries and preserve the other regions.
3. Run python smoke.py from the repository root. For map changes, rebuild and run the relevant local tests in the README if the supported inputs are available.
4. Open a pull request with the location, changes, screenshots or geometry preview where helpful, and the checks you actually ran. Identify anything that still needs in-game testing.

## Source guide

| Area | Start here |
| --- | --- |
| Victoria Memorial and garden | victoria13.lua, garden13.lua, patch13.py |
| Other landmark geometry | icons12.lua, patch12.py |
| Atlas and review priorities | scan12.py, catalog12.py, priority12.py, atlas12.template |
| Bus and pedestrian coverage | extract11.py, buildcity11.py, dispatcher11.lua |
| AI and boarding | motion10.lua, compose11.py, interlocks11.py |
| Jadavpur terminal | jadavpur06.lua, forecourt07.lua, actors08.lua |
| Streets and architecture | streets04.lua, architecture05.lua |
| Build order | build_mod.py, wb.py, patch02.py through patch13.py |

The numbered patches run in order. Edit source files, not generated Lua, extracted files under inspect or the dist archives. For new source types, update the ignore rules deliberately. Keep secrets, local account paths, third-party assets and raw map packs out of Git. Submit original code under the project MIT license.
