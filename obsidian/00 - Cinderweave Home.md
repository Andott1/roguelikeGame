---
type: project-home
status: active
engine: Love2D 11.5
updated: 2026-08-01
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
- [[docs/TESTING|Testing and verification]]
- [[docs/OPEN_QUESTIONS|Discussion-gated questions]]
- [[docs/DECISION_LOG|Decision log]]
- [[CHANGELOG|Changelog]]

## Run the game

From the project root—the parent of this vault:

```powershell
& 'C:\Program Files\LOVE\love.exe' .
```

The game is playable with keyboard/mouse and supports controller movement and optional aim bias.

## Current milestone

The executable is a complete end-to-end **systems prototype**: setup, twelve-Surge run, level-ups, Forge, formula editing, field alchemy, enemies, bosses, results, Codex, settings, saves, Daily/Endless/Custom entry points, and Test Chamber are playable using procedural shapes.

The 1.0 content quantities in the GDD remain production targets. See [[docs/IMPLEMENTATION_MATRIX]] for the distinction between executable systems and content-complete targets.
