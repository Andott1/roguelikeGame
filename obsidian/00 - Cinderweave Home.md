---
type: project-home
status: active
engine: Love2D 11.5
updated: 2026-09-10
tags:
  - cinderweave
  - source-of-truth
---

# Cinderweave

> Program the storm. Survive the fallout.

This directory is the dedicated Obsidian source-of-truth vault for the playable Love2D project in its parent directory.

## Current state

Open [[STATUS]] first.

- **Current runtime:** [[docs/ARENA_SPELL_RULES_V2|Arena spell rules v2]]
- **Selected decisions and validation:** [[docs/ARENA_FOUNDATION_IMPLEMENTATION]]
- **Research rationale:** [[docs/FOCUS_RUNE_FOUNDATION_RESEARCH|Focus/Rune foundations, familiar elements and safe basic spells]]
- **Earlier research:** [[docs/WEAVER_RUNE_RESEARCH|Weaver and Rune reference research]]
- **Earlier proposal; foundation review takes priority:** [[docs/ARENA_WEAVER_RUNE_PROPOSAL|Arena roster and deep Rune programming]]
- **Shelved experiment:** [[docs/EXPEDITION_PROTOTYPE_V0_1|Expedition prototype v0.1]]
- [[docs/EXPEDITION_REFERENCE_RESEARCH|Reference research and design rationale]]
- **Shelved direction:** [[docs/BOUNDED_EXPEDITION_REBUILD|Bounded-expedition gameplay rebuild]]
- [[docs/CINDERWEAVE_GAME_DESIGN_SPEC|Arena GDD and historical production targets]]
- [[docs/RESEARCH_SYNTHESIS|Research synthesis]]
- [[docs/IMPLEMENTATION_MATRIX|GDD implementation matrix]]
- [[docs/CODEBASE_MAP|Codebase map]]
- [[docs/FORMULA_LANGUAGE|Historical v1 formula language]]
- [[docs/TESTING|Testing and verification]]
- [[docs/PIXEL_ART_PRODUCTION_STANDARD|Pixel art production standard]]
- [[docs/ART_ASSET_PIPELINE|Runtime art asset pipeline]]
- [[docs/AUDIO_SYSTEM|Runtime audio system]]
- [[open-questions/OPEN_QUESTIONS|Open-question decision workbook]]
- [[docs/DECISION_LOG|Decision log]]
- [[CHANGELOG|Changelog]]

## Run the game

From the project root—the parent of this vault:

```powershell
& 'C:\Program Files\LOVE\love.exe' .
```

The game is playable with keyboard/mouse and supports controller movement and optional aim bias.

## Current milestone

Focus and Rune foundations now precede Weaver selection. Basic spells safe with optional high-risk self-damage is accepted direction, not executable behavior yet. [[docs/FOCUS_RUNE_FOUNDATION_RESEARCH]] replaces the earlier 40-Rune count and Weaver-first sequence with a smaller usefulness test and simpler names.

The **fixed-arena game is the active direction**, with deep Noita-style Rune programming retained. Current research recommends persistent Weaver rules and a shared language with scoped multicasts and nested payloads. The specific roster and parser designs are proposals, not executable features. See [[docs/WEAVER_RUNE_RESEARCH]] and [[docs/ARENA_WEAVER_RUNE_PROPOSAL]].

Expedition Stage A remains playable separately (title P / gamepad Y), but further expedition development is shelved. Existing test evidence remains in [[docs/TESTING]]. Staged pixel-art work and historical 1.0 content quantities remain pending; [[docs/IMPLEMENTATION_MATRIX]] distinguishes current coverage from proposals.
