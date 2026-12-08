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

Fundación del proyecto. El proyecto Godot, la arquitectura, el reloj día/noche,
el menú principal, la pausa, el sandbox de iluminación, los checks y el build web
están listos; el gameplay aún no se ha implementado.

## Requisitos

- Godot 4.7.2 stable, para abrir y ejecutar el proyecto.
- Python 3.10 o superior con `gdtoolkit`, para los checks.
- Un navegador moderno con WebGL 2 para la versión web.

## Primeros pasos

```bash
# Abre el proyecto en el editor y pulsa F5, o ejecútalo directamente:
godot --path . --editor
godot --path .
```

El menú principal ofrece **Start** (gameplay provisional) y **Lighting Sandbox**
(luz dinámica, normal maps y sombras).

## Desarrollo

```bash
# Formato, lint, importación del proyecto y pruebas unitarias:
bash scripts/check.sh

# Exportación web a dist/:
bash scripts/export_web.sh
```

Si `godot` no está en el `PATH`, define `GODOT_BIN` con la ruta del ejecutable.
Asegúrate de que el directorio de scripts de Python con `gdformat` y `gdlint`
esté en el `PATH`.

## Documentación

- [Arquitectura](docs/ARCHITECTURE.md)
- [Guía de estilo de arte](docs/design/STYLE_BIBLE.md)
- [Fuentes de assets](docs/design/ASSET_SOURCES.md)
- [Pipeline de arte](docs/design/ART_PIPELINE.md)
- [Licencias de assets](docs/design/ASSET_LICENSES.md)

## Releases

Los releases se hacen mediante la GitHub Action `Release`; las etiquetas nunca se
crean a mano. La versión proviene de la etiqueta `vX.Y.Z` más reciente, y el
primer release es `v0.1.0`. El build web se adjunta al release y se publica en
GitHub Pages.

```bash
gh workflow run release.yml -f bump=minor -f summary="Initial release"
```

## Licencia

Este proyecto está licenciado bajo la licencia MIT. Consulta el archivo
[LICENSE](LICENSE) para más detalles.
