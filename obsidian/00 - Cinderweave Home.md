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

The current game is a simple Brotato-style arena survival loop: fight waves, improve the build in Forge, and return to the arena. The expedition redesign was an exploratory idea and is not the roadmap.

Arena v2 is implemented: **36 Runes, seven Foci, eight Weavers**, familiar display names, safe basics and explicit Dangerous Fields. Read [[docs/ARENA_SPELL_RULES_V2]], [[docs/FOCUS_STORAGE_AND_SALES]] and [[docs/SATCHEL_UPGRADES]] for current mechanics.

[[docs/ARENA_SIMPLIFICATION]] records the first-arena correction: original Foundry background, retained following camera, matched sprite sizes and open interior. [[STATUS]] and [[docs/IMPLEMENTATION_MATRIX]] distinguish verified behavior from unfinished production targets. Expedition Stage A remains only as a historical executable experiment.
