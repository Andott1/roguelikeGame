---
type: decision-log
updated: 2026-08-01
tags:
  - decisions
  - source-of-truth
---

# Decision log

## Accepted constraints

### 2026-08-01 — Love2D runtime

- **Decision:** Implement the game in Love2D.
- **Reason:** Explicit user direction.
- **Consequence:** Runtime target is Love2D 11.5; Lua modules and Love callbacks are canonical.

### 2026-08-01 — Shape-only prototype art

- **Decision:** Do not use sprites yet. Use primitive shapes and color combinations.
- **Reason:** Explicit user direction.
- **Consequence:** `src/ui.lua`, `src/combat.lua`, and all current presentation are procedural. Mockup PNGs remain documentation references and are not loaded by the game.

### 2026-08-01 — Obsidian source of truth

- **Decision:** The project documentation is maintained as an Obsidian source of truth.
- **Reason:** Explicit user direction.
- **Consequence:** Status, implementation coverage, open questions, tests, and changes must be updated with code. The original root-vault layout was superseded by the dedicated-vault decision below.

### 2026-08-01 — Dedicated Obsidian vault boundary

- **Decision:** `projectroot/obsidian` is the only Obsidian vault; the project root contains the Love2D runtime and routing files.
- **Reason:** Explicit user direction before further core changes.
- **Consequence:** Canonical notes, verification records, mockup attachments, and `.obsidian` configuration live under `obsidian/`. Root-level documentation links route into that directory.

### 2026-08-01 — Open questions remain unresolved

- **Decision:** Section 43 questions are not answered during initial implementation.
- **Reason:** Explicit user direction.
- **Consequence:** Current values are fixtures. See [[docs/OPEN_QUESTIONS]].

## Pending decisions

All entries in [[docs/OPEN_QUESTIONS]].
