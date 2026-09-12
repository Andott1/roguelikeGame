---
type: codebase-map
updated: 2026-09-12
tags:
  - architecture
  - source-of-truth
---

# Codebase map

## 2026-09-12 — Pixel health and armor HUD

Integrated the owner-supplied `HealthBar.png`, `ArmorBar.png` and `HealthArmorFrame.png` from `game_assets/sprites/UI/`. Bars use nine source slices (6/1/6 pixels across, three 4px rows). For each positive integer percentage, repeat the middle column that many times between intact caps; 0% draws no fill. Fractional positive percentages round up so a living sliver remains visible. The frame overlays the fills at (16,16) on the internal 640 × 360 canvas, after the camera transform. Health uses frame-local (40,16) through (151,27); armor uses (40,36) through (151,47), inclusive. Armor artwork displays the existing rechargeable Ward/Shield resource, not the separate damage-reduction stat. Other UI remains native-resolution. Tooltips are mapped to the new geometry; old bars remain as missing-asset fallback.

**73 native cases pass** (14 integrity + 10 historical expedition + 49 foundation). Pixel regressions cover 0/1/2/50/99/100%, unchanged source caps, widths, transparency and frame-over-fill layering. Full 720p and 1% 1080p captures were inspected; their HUD pixels were verified as exact 2×/3× blocks. See [[docs/HEALTH_ARMOR_HUD]].


## Current arena correction — 2026-09-12

[[ARENA_SIMPLIFICATION]] governs the simple arena direction. `src/foundry_map.lua` now contains only open-world geometry and the existing camera dimensions; former room walls, doors, consoles and damage rectangles are retired. Combat draws each original arena plate with the shared arena renderer; all three arenas use the following camera and matching character/Focus art size. Each combat owns its map state; checkpoint loading discards retired fixtures. Expedition modules below are historical experimental code, not the game's development roadmap.


## UI nine-slice renderer

`src/ui_nine_slice.lua` loads the four-region sprite atlas and emits nine cached quads per state. `src/ui.lua` loads it and provides a shared draw entry point with procedural fallback. `src/forge_workbench.lua` uses inset sprite surfaces for Focus/payload wells. Assets and provenance: [[FORGE_SPRITE_SKIN]].


## Forge workbench

`src/forge_workbench.lua` extends Forge after `src/spell_editor.lua` with the Focus assembly, merge highlights, payload cards and shop copy. `src/forge.lua` owns separate-copy acquisition and transactional socket merging. `src/spell_program.lua` retains source tiers for payload display. See [[FORGE_WORKBENCH]].


## Reaction render and pixel UI maintenance

`Combat:recordReaction` guarantees a display label before creating floating text. `src/ui.lua` owns the square flat surface/button/bar system and new Rune symbols. `Forge:drawRuneInventory` owns named ten-card pages and filtered-page bounds; `src/spell_editor.lua` adds numbered/classified slots. Render and pagination regressions live in `tests/foundation.lua`. Evidence: [[PIXEL_UI_AND_RENDER_AUDIT]].


## Arena v2 additions (2026-09-10)

- `src/foundation_data.lua`: data-driven arena names, shared pools, Focus roles and Weaver starters; applied by `src/data.lua`.
- `src/spell_program.lua`: scoped AST parser, validation, whole-tree costs, groups and bounded action counts; exposed by `Formula.compileProgram`.
- `src/spell_runtime.lua`: Combat extension for the paid program scheduler, finite helpers/Fields, target elements, safe ownership and personal rules.
- `src/spell_editor.lua`: Forge extension for group editing, tree/trace, isolated Test Cast and controller callbacks.
- `tests/foundation.lua`: 20 foundation cases, role comparisons and global-budget fixture.
- `src/materials.lua`: independently decaying source attribution for overlapping fire/acid.
- `src/save.lua`: `arena-v2.lua` separated from historical `run.lua`; profile and expedition remain separate concerns.

These modules extend the existing engine rather than introducing another game loop. [[ARENA_SPELL_RULES_V2]] is runtime authority; older module descriptions below retain historical context.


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
| `src/expedition.lua` | Independent Stage A fixed-step state machine, seeded forecast, placeholder boss combat, paused menus, sector departure, terminal guards and checkpoint policy |
| `src/expedition_map.lua` | Authored sector collision, movement substeps, spatial offsets and camera bounds; fixtures are in `Data.expedition` |
| `src/expedition_view.lua` | Expedition world drawing through the existing canvas, native-resolution HUD, route overview and keyboard/controller-focused menus |
| `src/forge.lua` | Inter-wave shop, locks, rerolls, A/E/M/T/S inventory, ordered sockets, plain-language placement/execution preview, Focus role help, undo/redo, and Masterwork action |
| `src/formula.lua` | Deterministic left-to-right Rune parser/compiler, main/triggered damage separation, same-hit conditions, Chain effect assignment, range calculation, explanation generation, validation, and Masterwork eligibility |
| `src/materials.lua` | Coarse material grid, deposits, reactions, ownership, arming, hazard updates, painted type-specific decals, and sparse hostile/warning marks |
| `src/save.lua` | Profile, legacy `run.lua`, and separate `expedition.lua` serialization; session-local memory backend for verification |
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
- Expedition Stage A timings, player/placeholder-boss fixtures, sector names/offsets, authored corridor rectangles and branch markers.

Content additions should normally require data changes plus reusable behavior verbs, not one-off code branches.

## Rendering path

`src/game.lua` renders gameplay through the existing 640 × 360 nearest-filtered world canvas and integer-scales it into the window. Legacy combat supplies its own world transform; expedition drawing uses pixel-world coordinates and a clamped player-follow camera. Expedition fixtures are larger than the viewport and use spatially separated sectors. Assets are reused; no new atlas is required.

Information UI remains a separate native-resolution pass using the 1280 × 720 virtual layout and pointer mapping. Fonts track layout/system DPI. The expedition uses this same boundary; its rendered title/setup/field/boss/shelter/result states are recorded in [[TESTING]]. Broader dense-combat and device performance validation remain future work.

## Expedition state and verification

Title → Expedition setup → Field → Evacuation → Safe introduction → Boss → Shelter (fronts 1/2) or Result (front 3). Shelter departure commits the next front checkpoint before closing the prior sector. Death goes to Result before outgoing kills or transitions. Pause stays inside the expedition state and stops its accumulator. Stage A deliberately does not call the legacy Forge or Surge lifecycle.

`tests/expedition.lua` runs from the native harness: full timed route-bot completion, collision, terminal precedence, pause/recovery, serialization/isolation, failed saves, invalid saves, seed corpus, controller callbacks and fixed-step checks. It uses memory-backed serialization; screenshots are separate render fixtures. Legacy `tests/run_integrity.lua` continues to run unchanged.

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
