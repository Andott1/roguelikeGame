---
type: codebase-map
updated: 2026-08-01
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
| `main.lua` | Love2D callbacks and error handling |
| `src/game.lua` | State machine, setup, profile, run lifecycle, overlays, menus, Codex, settings, tests |

## Systems

| File | Responsibility |
|---|---|
| `src/combat.lua` | Surge simulation, player movement, director, Foci casting, projectiles, enemies, bosses, Aether, HUD |
| `src/forge.lua` | Inter-wave shop, locks, rerolls, inventory, sockets, formula preview, undo/redo, Masterwork action |
| `src/formula.lua` | Deterministic Rune parser/compiler, calculation, validation, Masterwork eligibility |
| `src/materials.lua` | Coarse material grid, deposits, reactions, ownership, arming, hazard updates, rendering |
| `src/save.lua` | Profile/run serialization through Love2D filesystem |
| `src/audio.lua` | Runtime-generated tone cues; no external audio assets |
| `src/ui.lua` | Primitive panels, buttons, bars, Rune icons, tooltips |
| `src/util.lua` | Math, copying, weighting, geometry, formatting |
| `src/config.lua` | Simulation, presentation, timing, color, and cap constants |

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

## Documentation

The `obsidian/` directory is the dedicated vault and source of truth. [[STATUS]] is the first operational note. [[docs/IMPLEMENTATION_MATRIX]] maps the executable to the GDD. [[docs/OPEN_QUESTIONS]] prevents provisional prototype rules from becoming silent design decisions.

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
