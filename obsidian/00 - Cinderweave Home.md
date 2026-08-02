---
type: project-home
status: active
engine: Love2D 11.5
updated: 2026-08-02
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
- [[docs/ART_ASSET_PIPELINE|Runtime art asset pipeline]]
- [[docs/AUDIO_SYSTEM|Runtime audio system]]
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

The executable is a complete end-to-end **bounded-combat and formula-clarity systems prototype**: setup, twelve-Surge run, level-ups, Forge, formula editing, field alchemy, enemies, bosses, results, Codex, settings, saves, Daily/Endless/Custom entry points, and Test Chamber are playable. Original chunky cutouts cover all current actors and Foci; three illustrated arenas, painted material/status decals, textured UI, forty additive effect cells, distinct enemy/boss attacks and auras, capped camera/flash feedback, an arena-aware score, and eighteen sound cues are integrated. Projectiles now have explicit range/cap budgets and eased motion. Code-driven deformation and travel-facing remain the default character-motion model, while thin procedural geometry remains a fallback and secondary danger boundary.

The 1.0 content quantities in the GDD remain production targets. See [[docs/IMPLEMENTATION_MATRIX]] for the distinction between executable systems and content-complete targets.
