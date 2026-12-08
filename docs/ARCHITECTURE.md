# Architecture

This document is the single source of truth for how the project is organized.
It describes conventions, not features; gameplay rules arrive per milestone.

## Stack

- Godot 4.7.2 stable, GDScript.
- Renderer: GL Compatibility, chosen for web performance.
- Internal resolution: 640x360, 16:9. Tiles are 32x32 px; actors are about 64 px
  tall. Scaling is integer and textures use nearest filtering.

## Layers

| Layer | Responsibility | May depend on |
| --- | --- | --- |
| Data (`core/data`, `data/`) | Typed `Resource` definitions | nothing |
| Domain (`core/domain`) | Pure rules and calculations | data definitions only |
| Infrastructure (`core/autoload`) | Clock, state, saves, routing, settings, events | domain, data |
| Components (`core/components`) | Reusable node behavior (health, hitbox, ...) | engine only |
| Features (`features/`) | Scenes, actors, UI, world | every lower layer |
| Tests (`tests/`) | Headless rules and smoke tests | domain, data |

Rules never live in scenes. A scene reads rules and renders or forwards input.

## Folder layout

```
core/
  autoload/     Events, Settings, GameState, GameClock, SaveService, Router
  components/   Health, Hurtbox, Hitbox, Interactable, Inventory
  data/         Resource class definitions
  domain/       DayCycle, Fortification, ResearchPlan
  utils/
features/
  boot/         entry scene
  tutorial/     M2 tutorial day: player, HUD, first night
  combat/       stake, damage, status effects
  house/        openings, fortification, generator
  daynight/     clock HUD, lighting controller
  research/     laboratory and library
  allies/       dog and companion AI
  world/        house, market, library, pit, prison
  ui/           main menu, pause, HUD, inventory, letter
  cutscenes/
  sandbox/      technical sandboxes (lighting)
data/           .tres instances: enemies, waves, research, lighting profiles
assets/         sprites, tiles, UI, VFX, fonts, light textures, normal maps
tests/
  unit/         one suite per rules file
tools/          project scripts (input map, placeholder assets)
docs/           architecture, style bible, asset licenses
```

## Autoloads

| Autoload | Contract |
| --- | --- |
| `Events` | Signal hub only. No state, no logic, no scene references. |
| `Settings` | Preferences in `user://settings.json`; emits `settings_changed`. |
| `GameState` | Run data and JSON serialization. Never references scenes. |
| `GameClock` | Real-time tick over `DayCycle`; emits day, night, dawn and minute signals. |
| `SaveService` | Versioned slots in `user://saves`, atomic writes. |
| `Router` | Fade + `change_scene_to_file`; the only place that changes scenes. |

Autoload order matters: `Events`, `Settings`, `GameState`, `GameClock`,
`SaveService`, `Router`.

## Signals

- Signals describe facts in the past tense (`day_started`, `fortification_changed`).
- Typed signals are preferred.
- Cross-feature communication goes through `Events`; direct references are only
  allowed from a parent to its own children.
- Autoloads never reach into the current scene.

## State and saves

- `GameState` holds only what must persist: day, resources, inventory,
  fortifications, research and story flags.
- `SaveService` composes the payload (state + clock), stamps a format version
  and writes to a temporary file before renaming.
- Restores are tolerant: missing keys fall back to defaults; corrupt slots fail
  without crashing.

## Rendering and lighting

- The project uses `CanvasModulate` for ambient darkness, `PointLight2D` for
  local light and `LightOccluder2D` for shadows.
- Normal maps are packed in `CanvasTexture` resources (`normal_texture`).
- `PointLight2D.height` must be greater than zero for normal maps to receive
  light; a flat light (height 0) leaves normal-mapped sprites dark.
- Lighting is presentation only: no gameplay decision depends on light.
- Light counts are budgeted per scene; the web build is the performance target.
- Pixel art stays pixel art: nearest filtering, integer scaling and quantized
  light steps.

## Physics layers

| Bit | Layer | Used by |
| --- | --- | --- |
| 1 | `world` | floors, walls, doors |
| 2 | `player` | player body |
| 3 | `enemy` | enemy bodies |
| 4 | `ally` | dog and companion bodies |
| 5 | `interactable` | interaction areas |
| 6 | `hurtbox` | damage receivers |
| 7 | `hitbox` | damage dealers |

These names are declared in `project.godot`; scripts must use named constants or
`collision_layer` values documented here, never raw magic numbers.

## Input

- Actions live in the Input Map and are written by `tools/configure_input_map.gd`.
- Code reads actions only; raw key checks are not allowed.
- Actions: `move_left`, `move_right`, `run`, `jump`, `interact`, `repair`,
  `attack`, `ability_cross`, `ability_garlic`, `ability_vampiris`, `inventory`,
  `pause`.

## Tests and checks

- `tests/runner` runs every suite in `tests/unit` headless.
- Suites extend `TestCase` and expose `test_*` methods.
- `scripts/check.sh` runs formatting, linting, import and tests.
- `scripts/export_web.sh` produces the deployable web build in `dist/`.
- CI must pass before a release tag exists.

## Conventions

- English only in code, identifiers, comments, docs and UI strings.
- Tabs for indentation, snake_case files, PascalCase classes.
- Prefer explicit types on public functions.
- No global mutable access outside autoloads.
- New data-driven content gets a `Resource` definition and a `.tres` instance.


## Regions

The world is a chain of scenes rather than one long map:

- `features/tutorial/tutorial.tscn` - the house and its street.
- `features/world/explore/market.tscn` - the market.
- `features/world/explore/library.tscn` - the library.
- `features/world/explore/hill.tscn` - the hill and the crater that ends the run.

`feature/world/explore/explore.gd` is data-driven: each scene exports a `kind`
that selects size, objective and exits from a table. Exits are `return_door.gd`
areas; walking to the right edge and pressing E travels forward, the left edge
travels back. `GameState.region_entry` decides whether the player spawns at the
left or right edge of the arrival scene.
