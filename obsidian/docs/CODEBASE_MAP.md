---
type: codebase-map
updated: 2026-08-04
tags:
  - architecture
  - source-of-truth
---

# Codebase map

Runtime paths below are relative to the project root. This document lives in the dedicated `obsidian/` vault one level beneath that root.

## Runtime entry

| File | Responsibility |
|---|---|
| `conf.lua` | Love2D identity, window, and module configuration |
| `main.lua` | Love2D callbacks, smooth presentation defaults, and error handling |
| `src/game.lua` | State machine, native-resolution virtual-layout transform, density-aware fonts, setup, profile, run lifecycle, overlays, menus, Codex, settings, and tests |
| `src/assets.lua` | Runtime atlas/background/UI-texture loading, fixed cell maps, nearest-filtered pixel Focus base/cast strips, whole-quad transforms, character deformation, effect drawing, and procedural/painted fallbacks |

## Systems

| File | Responsibility |
|---|---|
| `src/combat.lua` | Surge simulation, player movement/travel-facing, director, six-frame Focus cast state, Beam final-frame hold, distance-bounded/eased projectiles, ordered Trigger execution, elemental statuses, bosses, telegraphs, camera feedback, and fixed HUD |
| `src/forge.lua` | Inter-wave shop, locks, rerolls, A/E/M/T/S inventory, ordered sockets, plain-language placement/execution preview, Focus role help, undo/redo, and Masterwork action |
| `src/formula.lua` | Deterministic left-to-right Rune parser/compiler, main/triggered damage separation, same-hit conditions, Chain effect assignment, range calculation, explanation generation, validation, and Masterwork eligibility |
| `src/materials.lua` | Coarse material grid, deposits, reactions, ownership, arming, hazard updates, painted type-specific decals, and sparse hostile/warning marks |
| `src/save.lua` | Profile/run serialization through Love2D filesystem |
| `src/audio.lua` | Arena-aware runtime-synthesized bed/pulse/pressure/boss music, state crossfades, prioritized cues, cooldown aggregation, and mix controls; no external audio files |
| `src/ui.lua` | Textured panels/buttons/bars, repeatable skin quads, class-coded distinct Rune symbols, hover detection, and clamped top-layer tooltips |
| `src/util.lua` | Math, copying, weighting, geometry, formatting |
| `src/config.lua` | Simulation, presentation, timing, color, and cap constants |

## Runtime art

`game_assets/` is repository runtime content, not part of the Obsidian vault:

- `sprites/weavers.png`: eight normalized static painted playable-character cutouts; retained until the 96 × 96 pixel family passes integration.
- `sprites/enemies.png`: twelve normalized static painted routine-enemy cutouts; retained until their 48 × 48 pixel replacements pass integration.
- `sprites/focus/FocusBase_Sheet.png`: ten 64 px pixel-art Focus base cells in runtime order.
- `sprites/focus/FocusBaseCast_*.png`: ten named six-frame, 64 px Focus cast strips.
- `sprites/foci.png`: superseded painted Focus atlas retained as a loader fallback.
- `sprites/specialists-bosses.png`: five specialist and three final-boss cutouts.
- `vfx/effects.png`: eight simplified black-background additive effects.
- `vfx/impacts.png`: eight additive cast, impact, reaction, danger, and Masterwork effects.
- `vfx/combat-feedback.png`: eight additive enemy attack, Focus charge, hit, elite aura, and boss feedback effects.
- `vfx/material-fields.png`: eight additive Water, Brine, Acid, liquid-sheen, Fire, Ice, Steam, and Metal ground decals.
- `vfx/field-status.png`: eight additive player, elite, Wet, Frozen, Acid, hostile-hazard, neutral-warning, and cast-target effects.
- `environment/`: Crucible Foundry, Drowned Archive, and Glass Garden arena plates.
- `ui/`: workshop backdrop and repeatable hammered-iron surface.
- `source/`: current generated atlases plus versioned superseded painterly sources for provenance.

See [[docs/PIXEL_ART_PRODUCTION_STANDARD]], [[docs/ART_ASSET_PIPELINE]], and [[docs/FORMULA_LANGUAGE]].

See [[docs/AUDIO_SYSTEM]] for music and cue routing.

## Content

`src/data.lua` is the executable content registry for:

- Runes and Rune order.
- Focus chassis.
- Weavers.
- Principles and Masterworks.
- Arenas.
- Routine enemies and specialists.
- Boss identities.
- Contracts.

Content additions should normally require data changes plus reusable behavior verbs, not one-off code branches.

## Rendering path

Gameplay and UI continue to use the canonical 1280 × 720 coordinate space for deterministic layout and pointer mapping. `src/game.lua` applies a centered aspect-preserving transform and draws that content directly into the actual window framebuffer. It does not draw a low-resolution final canvas and enlarge it. High-DPI window mode remains enabled, and fonts are rebuilt when the combined layout/system-DPI density tier changes so glyph rasterization tracks the physical output.

The accepted production destination is a separate 640 × 360 integer-scaled world canvas plus a native-resolution information-UI layer. That target is documented in [[docs/PIXEL_ART_PRODUCTION_STANDARD]] but is not executable yet. Until its renderer, input mapping, supported resolutions, and dense-combat captures pass verification, this section's native-framebuffer path remains authoritative for the running build.

## Documentation

The `obsidian/` directory is the dedicated vault and source of truth. [[STATUS]] is the first operational note. [[docs/IMPLEMENTATION_MATRIX]] maps the executable to the GDD. [[open-questions/OPEN_QUESTIONS]] is the single answerable decision workbook and prevents provisional prototype rules from becoming silent decisions; supporting references live in `open-questions/attachments/`.

## State flow

```mermaid
flowchart LR
    Title --> Setup
    Setup --> Combat
    Combat --> LevelUp
    LevelUp --> Combat
    Combat --> Forge
    Forge --> Combat
    Combat --> Result
    Result --> Title
    Title --> TestChamber
    Title --> Codex
    Title --> Settings
```
