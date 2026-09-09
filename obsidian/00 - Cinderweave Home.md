---
type: project-home
status: active
engine: Love2D 11.5
updated: 2026-08-17
tags:
  - cinderweave
  - source-of-truth
---

# Cinderweave

> Program the storm. Survive the fallout.

This directory is the dedicated Obsidian source-of-truth vault for the playable Love2D project in its parent directory.

## Current state

Open [[STATUS]] first.

- **Priority redesign:** [[docs/BOUNDED_EXPEDITION_REBUILD|Bounded-expedition gameplay rebuild]]
- [[docs/CINDERWEAVE_GAME_DESIGN_SPEC|Legacy game design specification]]
- [[docs/RESEARCH_SYNTHESIS|Research synthesis]]
- [[docs/IMPLEMENTATION_MATRIX|GDD implementation matrix]]
- [[docs/CODEBASE_MAP|Codebase map]]
- [[docs/FORMULA_LANGUAGE|Formula language and combat identities]]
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

The project is now in **gameplay rebuild planning**. [[docs/BOUNDED_EXPEDITION_REBUILD]] is the priority design track. The current executable remains a complete legacy systems prototype and evidence source; it is not the target design where it conflicts with the rebuild document. No runtime replacement is authorized until the smaller rebuild prototype contract is accepted.

The staged pixel-art work and existing 1.0 content quantities are paused as legacy production targets while the new gameplay foundation is resolved. See [[docs/IMPLEMENTATION_MATRIX]] for current executable coverage and the rebuild boundary.
