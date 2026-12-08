<div align="center">

# I Am Legend - The Game

Um jogo de sobrevivência e defesa de torres sobre preparar uma casa fortificada
durante o dia e defendê-la de hordas de vampiros durante a noite.

[![Docs](https://img.shields.io/badge/docs-GitHub%20Pages-blue)](https://gabrielSantosLima.github.io/i-am-legend-game/)
[![Release](https://img.shields.io/github/v/release/gabrielSantosLima/i-am-legend-game?label=release)](https://github.com/gabrielSantosLima/i-am-legend-game/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[English](README.md) | [Português (Brasil)](README.pt-BR.md) | [Español](README.es.md)

</div>

Um jogo para um jogador feito com Godot. Cada dia é usado para explorar, coletar
recursos e pesquisar os vampiros; cada noite é usada para defender uma casa
fortificada até o amanhecer. É voltado para jogadores que gostam de jogos de
sobrevivência e defesa de torres.

## Status

Apenas a configuração do repositório. A configuração do harness, o pipeline de
release e as habilidades dos agentes estão prontos; o código do jogo ainda não
foi adicionado.

## Requisitos

- Motor Godot, para abrir e executar o projeto quando ele existir.
- Um navegador moderno para a versão web.

## Releases

Os releases são feitos pela GitHub Action `Release`; as tags nunca são criadas
manualmente. A versão vem da tag `vX.Y.Z` mais recente, e o primeiro release é
`v0.1.0`.

```bash
gh workflow run release.yml -f bump=minor -f summary="Initial release"
```

## Licença

Este projeto está licenciado sob a licença MIT. Consulte o arquivo
[LICENSE](LICENSE) para mais detalhes.
