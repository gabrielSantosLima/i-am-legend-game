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

Protótipo jogável de campanha. O loop da casa inclui fortificação em níveis,
gerador com combustível, combate com estaca, ondas noturnas, pesquisa com
habilidades e dois aliados. O mundo é dividido em regiões conectadas: a casa
fortificada e sua rua, depois o mercado, depois a biblioteca e por fim o monte
que sobe até a cratera onde a história termina. Cada região é montada com
objetos e a run salva automaticamente para continuar pelo menu.

## Requisitos

- Godot 4.7.2 stable, para abrir e executar o projeto.
- Python 3.10 ou mais recente com `gdtoolkit`, para os checks.
- Um navegador moderno com WebGL 2 para a versão web.

## Primeiros passos

```bash
# Abra o projeto no editor e pressione F5, ou execute diretamente:
godot --path . --editor
godot --path .
```

O menu principal oferece **Start** (o dia tutorial) e **Lighting Sandbox**
(luz dinâmica, normal maps e sombras).

## Regiões

1. **Casa e rua** - fortifique as aberturas, colete madeira e sobreviva à noite.
2. **Mercado** - suprimentos e combustível.
3. **Biblioteca** - os registros, abertos pela pesquisa da chave.
4. **O monte** - suba os terraços até a cratera onde a run termina.

Vá até a borda direita de uma região e aperte **E** para seguir para a próxima.

## Créditos

Fundo da cidade: Quantiset (CC0). Fonte: VT323 (OFL 1.1). Personagens e o
restante da arte são trabalho original do projeto.

## Controles

- A / D ou setas esquerda / direita: mover
- Shift: correr
- Espaço: pular
- E: coletar ou interagir
- F (segurar): consertar ou fortificar uma abertura
- Clique esquerdo: atacar com a estaca
- 1 / 2 / 3: Cruz / Bomba de alho / Vampiris
- I: inventário
- Esc: pausar

## Desenvolvimento

```bash
# Formatação, lint, importação do projeto e testes de unidade:
bash scripts/check.sh

# Exportação web para dist/:
bash scripts/export_web.sh
```

Se `godot` não estiver no `PATH`, defina `GODOT_BIN` com o caminho do executável.
Garanta que o diretório de scripts do Python com `gdformat` e `gdlint` esteja no
`PATH`.

## Documentação

- [Arquitetura](docs/ARCHITECTURE.md)
- [Style bible de arte](docs/design/STYLE_BIBLE.md)
- [Fontes de assets](docs/design/ASSET_SOURCES.md)
- [Pipeline de arte](docs/design/ART_PIPELINE.md)
- [Licenças de assets](docs/design/ASSET_LICENSES.md)

## Releases

Os releases são feitos pela GitHub Action `Release`; as tags nunca são criadas
manualmente. A versão vem da tag `vX.Y.Z` mais recente, e o primeiro release é
`v0.1.0`. O build web é anexado ao release e publicado no GitHub Pages.

```bash
gh workflow run release.yml -f bump=minor -f summary="Initial release"
```

## Licença

Este projeto está licenciado sob a licença MIT. Consulte o arquivo
[LICENSE](LICENSE) para mais detalhes.
