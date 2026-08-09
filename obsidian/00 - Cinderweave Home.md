---
type: project-home
status: active
engine: Love2D 11.5
updated: 2026-08-04
tags:
  - cinderweave
  - source-of-truth
---

# Cinderweave

> Program the storm. Survive the fallout.

This directory is the dedicated Obsidian source-of-truth vault for the playable Love2D project in its parent directory.

## Current state

Open [[STATUS]] first.

- [[docs/CINDERWEAVE_GAME_DESIGN_SPEC|Canonical game design specification]]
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

The executable is a complete end-to-end systems prototype under a **staged pixel-art production** milestone: setup, twelve-Surge run, level-ups, Forge, formula editing, field alchemy, enemies, bosses, results, Codex, settings, saves, Daily/Endless/Custom entry points, and Test Chamber are playable. Ten 64 px Focus bases and their six-frame cast strips are the first integrated pixel family. All other illustrated runtime families remain temporary fallbacks while they are converted piece by piece under [[docs/PIXEL_ART_PRODUCTION_STANDARD]], beginning with the Weavers. Code-driven deformation and travel-facing remain the default routine-character motion model, while thin procedural geometry remains a fallback and secondary danger boundary. The accepted 640 × 360 integer-scaled world/native-resolution UI architecture is a production target and is not yet the running renderer.

The 1.0 content quantities in the GDD remain production targets. See [[docs/IMPLEMENTATION_MATRIX]] for the distinction between executable systems and content-complete targets.
