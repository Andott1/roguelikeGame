# Changelog

## 2026-08-01 — Dedicated Obsidian vault

- Moved the canonical `docs/`, mockup attachments, verification captures, status, decision log, and Obsidian configuration under `projectroot/obsidian`.
- Kept Love2D runtime files at the project root.
- Added a root contributor-routing file and updated all project/vault links.
- Preserved every unresolved Section 43 question without changing its fixture or status.

## 2026-08-01 — Playable Love2D systems prototype

### Added

- Love2D 11.5 project configuration and callback entry point.
- Complete title, setup, combat, Insight, Forge, pause, result, Codex, settings, help, and Test Chamber flows.
- Shape-only rendering and canonical color language.
- Eight Weavers, ten Focus chassis, 33 Runes, Principles, Masterworks, three arenas, routine enemies, specialists, elites, bosses, and Contracts.
- Deterministic formula compiler with triggers, payloads, mana, Strain, and Overload.
- Coarse field-alchemy grid and canonical reactions.
- Twelve-Surge director, Aether economy, Forge shop, locks, rerolls, formula editing, preview, undo/redo, and saves.
- Daily, Endless, Custom, and Standard mode entry points.
- Runtime-generated audio cues.
- Automated runtime tests and combat/Forge rendering smoke modes.
- Obsidian vault configuration, status, codebase map, implementation matrix, decision log, testing record, and discussion-gated open questions.

### Constraints retained

- No sprites are loaded.
- GDD Section 43 questions remain unanswered.
- Local co-op and mod support remain outside the 1.0 critical path.

### Fixed during final verification

- Returning projectiles now use the compiled `return` vector and visibly reverse toward the Weaver.
- Divided elites split at half health while preserving their remaining health budget.
- Boss overtime now advances by simulation time rather than an assumed frame rate.
- The Forge Rune-inventory instruction no longer collides with the market border.
