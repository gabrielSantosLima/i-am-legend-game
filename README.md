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

Repository setup only. The harness configuration, release pipeline and agent
skills are in place; game code has not been added yet.

## Requirements

- Godot engine, to open and run the project once it exists.
- A modern browser for the web build.

## Releasing

Releases are cut through the `Release` GitHub Action; tags are never created by
hand. The version comes from the latest `vX.Y.Z` tag, and the first release is
`v0.1.0`.

```bash
gh workflow run release.yml -f bump=minor -f summary="Initial release"
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file
for details.
