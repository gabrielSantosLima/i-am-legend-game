# Art Style Bible

Status: **approved** (M1). Every asset in the game follows this document.

## 1. Pillars

1. **Dread through space, not gore.** Empty streets, dark corners and sparse
   warm light create tension. Blood and violence stay restrained.
2. **Readability first.** A player must identify the character, the threat and
   the exit at 1x, in the dark, in under a second.
3. **Warmth is scarce.** Fire, the generator and interior lamps are the only
   warm light. Everything outside them is cold, damp and blue.
4. **Handcrafted consistency.** No mixed resolutions, perspectives, outline
   styles or color ramps. When a sourced asset cannot be normalized, it is
   edited or regenerated.

## 2. Canvas, scale and camera

| Item | Value |
| --- | --- |
| Internal resolution | 640x360 |
| Tile size | 32x32 px |
| Movement grid | 16 px |
| Standing character | 64 px tall, canvas up to 64x64 |
| Small enemy | 48 px tall |
| Dog | 32 px tall |
| Camera | 1x, no rotation, no zoom outside scripted moments |
| Screen layout | 16:9, integer scaling, letterboxed when needed |

No asset may use a different pixel density. Scaling an existing sprite up or
down is forbidden; redraw or reject.

## 3. Palette

The master palette is **32 colors**. It is the only source of color.

| Group | Hex | Role |
| --- | --- | --- |
| Neutral | `#07080c` | Void, night, deepest silhouette |
| Neutral | `#0e1118` | Deep shadow |
| Neutral | `#151a24` | Shadow |
| Neutral | `#242c3a` | Dark base |
| Cool | `#2b3a52` | Night sky, distant walls |
| Cool | `#3a506b` | Moonlit stone |
| Cool | `#4c6a86` | Cool mid-tone |
| Cool | `#93b4c4` | Moon highlight |
| Cool | `#c6dbe3` | Cold specular |
| Warm | `#2a1c14` | Dark wood |
| Warm | `#3d2a1c` | Wood shadow |
| Warm | `#5a3d26` | Wood base |
| Warm | `#7a5533` | Wood light |
| Warm | `#8a5a4a` | Brick, cloth |
| Warm | `#9c7145` | Leather, skin shadow |
| Warm | `#c49a63` | Skin, wood highlight |
| Fire | `#d96b2b` | Fire core |
| Fire | `#f09a3e` | Fire light |
| Fire | `#ffc46b` | Fire highlight, lamp glow |
| Blood | `#5a1f24` | Dried blood |
| Blood | `#8a2b2f` | Blood shadow |
| Blood | `#c0433f` | Fresh blood, danger |
| Blood | `#e06a5a` | Blood highlight, warning |
| Green | `#55613a` | Olive vegetation |
| Green | `#3c5b3a` | Foliage |
| Green | `#6f8a55` | Foliage light, garlic |
| Metal | `#4a4f5c` | Iron shadow |
| Metal | `#6d7480` | Iron |
| Metal | `#9aa1ad` | Steel |
| Metal | `#c9ced6` | Steel highlight |
| Skin | `#b07a5c` | Skin base |
| Skin | `#efc9a3` | Skin light |

Files: `assets/palette/legend-32.gpl` and `assets/palette/legend-32.png`.

### Color ratio

- 55% neutrals and cool tones.
- 30% warm browns and metals.
- 10% fire and blood accents.
- 5% highlights.

### Rules

- No pure black (`#000000`) or pure white (`#ffffff`).
- Ramps of two or three steps, never smooth gradients. Dithering is allowed
  only for environmental texture and light shafts.
- Red is reserved for blood, wounds and urgent UI. Do not use it decoratively.
- Fire is the only saturated orange in the world; UI accents reuse it sparingly.

## 4. Form and outlines

- Chunky, readable silhouettes. Every character pose must be identifiable as a
  solid black shape.
- Selective 1 px outline in the darkest local tone. Never outline every edge.
- Two or three value steps per material. No pillow shading.
- Ambient light comes from the top-left. Local light sources may override it.
- Faces are minimal: 1-2 px eyes, no detailed mouths at this scale.
- Hands and weapons may bend anatomy for readability.

## 5. Lighting language

- Ambient follows the clock: cold blue at night, desaturated gray-blue at day,
  warm at dusk.
- Practical lights: lamps, fireplace, generator, candles, moon through windows.
- Light is quantized to two or three bands to protect the pixel look.
- Every lit sprite ships with a normal map generated from its diffuse.
- Characters keep a subtle rim light even in darkness; never let them disappear.
- `PointLight2D.height` must be positive wherever normal maps are used.
- Shadows are soft but short; the world is lit by nearby sources, not a sun disk.
- Light must never fully hide an interactable. If it does, add an emissive detail.

## 6. Animation

| Action | Frames | FPS | Notes |
| --- | --- | --- | --- |
| Idle | 4 | 8 | 1 px vertical bob |
| Walk | 8 | 10 | Contact, down, pass, up |
| Run | 8 | 12 | Forward lean, longer stride |
| Jump / fall | 2 / 2 | 12 | Separate poses |
| Interact | 4 | 10 | Reach and return |
| Repair | 6 | 10 | Hammer or board motion |
| Attack | 6 | 14 | Wind-up, hit, recovery; 1 px smear |
| Hurt | 2 | 12 | No gore beyond a flash |
| Death | 6 | 8 | Collapse, not dismemberment |
| Burn (vampire) | 6 | 10 | Ash dissolve at sunrise |

- Animations loop seamlessly; the first and last frames must connect.
- Sub-pixel movement is forbidden; move in whole pixels.
- Reuse and recolor before creating a new animation.

## 7. Environment

- Three depth layers: background parallax, gameplay plane, foreground silhouette.
- Backgrounds are darker and lower contrast; foregrounds are near-black.
- Tiles use a 1 px darker seam and baked grime to avoid repetition.
- Interiors use warm pools around lamps; corridors fade to `#151a24`.
- Exteriors use cold moonlight and dead foliage; the sky is a dithered gradient.
- Props sit on the 16 px grid and share one light direction.

## 8. UI

- One pixel font for body, HUD and titles: **VT323** (SIL OFL 1.1). It is
  monospaced, terminal-like and legible at 16 px.
- Text sizes: 8 px small, 16 px body, 24 px titles. No anti-aliased text.
- Panels use a 1 px border, a dark fill and a 1 px inner highlight.
- Icons: 16x16 (resources), 24x24 (abilities), 32x32 (inventory).
- Buttons have normal, hover and pressed states.
- The clock and resource counters always stay readable over any background.
- Prompts use key caps that match the actual binding.

## 9. VFX

- Sprite particles are 4-32 px, palette-limited.
- Additive blending is allowed for fire, embers, light shafts and the Vampiris
  burst. Smoke and dust use alpha.
- Screen effects: vignette, grain, subtle damage flash. All respect the
  reduced-flashing setting.
- Blood decals are permanent until the scene reloads; droplets are short.
- Effects never obscure the interaction prompt or the player silhouette.

## 10. File conventions

- Lowercase snake_case: `chr_player_walk_00.png`, `tile_house_floor_01.png`,
  `ui_icon_cross.png`, `fx_ember_00.png`.
- Normal maps: `<name>_n.png`.
- Sprite sheets: `<name>_sheet.png`.
- Working files (Aseprite, PicMe projects) are kept outside the repository so the
  committed library stays limited to shipped PNGs.
- One folder per category: `assets/characters`, `assets/environment`, `assets/ui`,
  `assets/fx`, `assets/lighting`, `assets/fonts`, `assets/palette`.

## 11. Import settings

- PNG with alpha, lossless, no mipmaps.
- Filter: nearest. Repeat: disabled unless the texture is a tile.
- Normal maps: `compress/normal_map=1`, same size as the diffuse.
- Do not pre-multiply alpha.
- Keep source size exactly at the intended pixel size; never upscale on import.

## 12. Review checklist

Every asset must pass all of these before it is registered:

- [ ] Uses only master palette colors.
- [ ] Reads at 1x against `#151a24`.
- [ ] Silhouette is clear and distinct from other characters.
- [ ] Outline and light direction match the bible.
- [ ] Animation loops or ends cleanly.
- [ ] Normal map exists for lit sprites.
- [ ] Tiles connect without seams or visible repetition.
- [ ] License allows commercial use and is recorded.
- [ ] File name and folder follow the convention.
- [ ] Reviewed by a subagent against this checklist.
