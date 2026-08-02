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
- **Consequence:** The initial milestone used procedural presentation. This constraint was superseded by the visual-asset authorization below; procedural rendering remains the fallback.

### 2026-08-01 — Visual assets authorized

- **Decision:** Add runtime visual assets, prioritizing playable characters and combat effects, and improve missing UI/UX explanations.
- **Reason:** Explicit user direction before further core-system changes.
- **Consequence:** `game_assets/` is now runtime content, `src/assets.lua` loads fixed atlases, and contextual tooltips are part of the interface contract. Shape silhouettes and colors remain accessibility/failure fallbacks.

### 2026-08-01 — Static-sprite deformation art model

- **Decision:** Use original chunky cartoon cutouts built as one static image per routine character, with movement and hit response produced by runtime squash, stretch, bob, and lean.
- **Reason:** Explicit user direction, using Brotato's visible production principle as the reference for animation economy rather than copying its characters or assets.
- **Consequence:** Locomotion strips are not a production requirement. Every routine character atlas keeps a bottom-center anchor; `src/assets.lua` supports independent X/Y scale, and `src/combat.lua` owns deformation timing. Authored frames are reserved for materially different states.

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
