<div align="center">

# I Am Legend - The Game

A survival and tower-defense game about preparing a fortified house by day and defending it from vampire hordes by night.

[![Docs](https://img.shields.io/badge/docs-GitHub%20Pages-blue)](https://gabrielSantosLima.github.io/i-am-legend-game/)
[![Release](https://img.shields.io/github/v/release/gabrielSantosLima/i-am-legend-game?label=release)](https://github.com/gabrielSantosLima/i-am-legend-game/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[English](README.md) | [Português (Brasil)](README.pt-BR.md) | [Español](README.es.md)

</div>

A single-player game built with Godot. Each day is spent exploring, gathering
resources and researching the vampires; each night is spent defending a
fortified house until sunrise. It is aimed at players who enjoy survival and
tower-defense games.

## Status

Playable campaign prototype. The house loop includes fortification tiers, a fuel
generator, stake combat, night waves, research with abilities and two allies.
The world is split into connected regions: the fortified house and its street,
then the market, then the library, then the hill that climbs to the crater where
the story ends. Every region is assembled from objects and the run auto-saves so
it can be continued from the menu.

## Requirements

- Godot 4.7.2 stable, to open and run the project.
- Python 3.10 or newer with `gdtoolkit`, for the checks.
- A modern browser with WebGL 2 for the web build.

## Getting started

```bash
# Open the project in the editor and press F5, or run it directly:
godot --path . --editor
godot --path .
```

The main menu offers **Start** (the tutorial day) and **Lighting Sandbox**
(dynamic light, normal maps and shadows).

## Regions

1. **House and street** - fortify the openings, gather wood, survive the night.
2. **Market** - supplies and fuel.
3. **Library** - the records, opened by the library key research.
4. **The hill** - climb the terraces to the crater where the run ends.

Walk to the right edge of a region and press **E** to travel to the next one.

## Credits

City backdrop: Quantiset (CC0). Font: VT323 (OFL 1.1). Characters and
all other art are original project work.

## Controls

- A / D or left / right arrows: move
- Shift: run
- Space: jump
- E: collect or interact
- F (hold): repair or fortify an opening
- Left click: attack with the stake
- 1 / 2 / 3: Cross / Garlic bomb / Vampiris
- I: inventory
- Esc: pause

## Development

```bash
# Formatting, linting, project import and unit tests:
bash scripts/check.sh

# Web export into dist/:
bash scripts/export_web.sh
```

If `godot` is not on `PATH`, set `GODOT_BIN` to the executable. Make sure the
Python scripts directory that contains `gdformat` and `gdlint` is on `PATH`.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Art style bible](docs/design/STYLE_BIBLE.md)
- [Asset sources](docs/design/ASSET_SOURCES.md)
- [Art pipeline](docs/design/ART_PIPELINE.md)
- [Asset licenses](docs/design/ASSET_LICENSES.md)

## Releasing

Releases are cut through the `Release` GitHub Action; tags are never created by
hand. The version comes from the latest `vX.Y.Z` tag, and the first release is
`v0.1.0`. The web build is attached to the release and published to GitHub Pages.

```bash
gh workflow run release.yml -f bump=minor -f summary="Initial release"
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file
for details.
