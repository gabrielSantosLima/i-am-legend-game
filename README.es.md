<div align="center">

# I Am Legend - The Game

Un juego de supervivencia y defensa de torres sobre preparar una casa fortificada
durante el día y defenderla de hordas de vampiros durante la noche.

[![Docs](https://img.shields.io/badge/docs-GitHub%20Pages-blue)](https://gabrielSantosLima.github.io/i-am-legend-game/)
[![Release](https://img.shields.io/github/v/release/gabrielSantosLima/i-am-legend-game?label=release)](https://github.com/gabrielSantosLima/i-am-legend-game/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[English](README.md) | [Português (Brasil)](README.pt-BR.md) | [Español](README.es.md)

</div>

Un juego para un jugador hecho con Godot. Cada día se usa para explorar,
recolectar recursos e investigar a los vampiros; cada noche se usa para defender
una casa fortificada hasta el amanecer. Está dirigido a jugadores que disfrutan
de juegos de supervivencia y defensa de torres.

## Status

Solo la configuración del repositorio. La configuración del harness, el pipeline
de release y las habilidades de los agentes están listos; el código del juego aún
no se ha añadido.

## Requisitos

- Motor Godot, para abrir y ejecutar el proyecto cuando exista.
- Un navegador moderno para la versión web.

## Releases

Los releases se hacen mediante la GitHub Action `Release`; las etiquetas nunca se
crean a mano. La versión proviene de la etiqueta `vX.Y.Z` más reciente, y el
primer release es `v0.1.0`.

```bash
gh workflow run release.yml -f bump=minor -f summary="Initial release"
```

## Licencia

Este proyecto está licenciado bajo la licencia MIT. Consulta el archivo
[LICENSE](LICENSE) para más detalles.
