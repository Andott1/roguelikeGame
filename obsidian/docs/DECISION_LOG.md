---
type: decision-log
updated: 2026-08-17
tags:
  - decisions
  - source-of-truth
---

# Decision log

## Accepted constraints

### 2026-08-17 — Bounded-expedition rebuild becomes the priority design track

- **Decision:** Rebuild the gameplay foundation around one deterministic bounded expedition divided into three weather fronts. Fronts 1 and 2 end with minibosses and fully untimed safe build shelters; front 3 ends with the final boss. The four attack families are Projectile, sweeping Melee, Elemental, and Engineering. The initial elements are Kinetic, Heat, Cold, and Electric; the existing initial environment/weather direction and five enemy behavior roles remain accepted.
- **Reason:** The previous design became too broad and incoherent. The new direction starts with a smaller roguelike loop and makes procedural environment interaction the central differentiator.
- **Consequence:** [[docs/BOUNDED_EXPEDITION_REBUILD]] is the priority planning authority. The current runtime, old GDD, content quantities, and staged art milestone are legacy references where they conflict with it. Rank/rarity values, landmark selection, economy values, exact timing, and prototype biome/weather content remain provisional or open; no runtime rebuild begins until a prototype contract is accepted.

### 2026-08-17 — Procedural generation uses a deterministic multi-stage hybrid

- **Decision:** Generate macro routes and required regions first, assign climate/biome fields second, use cellular automata inside validated region masks for organic terrain, and use Wave Function Collapse only for constrained local tiling, transitions, and landmark dressing. Finish with deterministic validation and repair. Derive independent RNG streams for layout, climate, terrain, decoration, landmarks, weather, encounters, loot, and cosmetics.
- **Reason:** Cellular automata is effective for organic local terrain and WFC for local adjacency, but neither guarantees a coherent expedition-scale route, boss cadence, or landmark structure on its own.
- **Consequence:** A seed must reproduce the same playable map and schedule. Critical paths, shelters, boss arenas, route alternatives, and safe spawn space are pinned before local decoration. WFC uses bounded retries and deterministic fallbacks rather than owning macro topology.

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

### 2026-08-04 — Pixel art is the final asset direction

- **Decision:** Convert every final visual asset family to deliberate pixel art piece by piece. Use a fixed 640 × 360 integer-scaled gameplay world, keep information-heavy UI at native framebuffer resolution, and follow the family scale, occupied-bounds, palette, anchor, motion, environment, and quality contracts in [[docs/PIXEL_ART_PRODUCTION_STANDARD]].
- **Reason:** Explicit user direction after reviewing the Focus conversion, reference-game lessons, resolution options, sprite scale relationships, and generated whole-game/arena references.
- **Consequence:** The current illustrated Weavers, enemies, specialists, bosses, arenas, effects, workshop, and UI surfaces are transitional fallbacks rather than final art. The ten 64 × 64 Focus bases and cast strips remain detailed masters; a separate 32 × 32 combat LOD is planned. Weavers are the next conversion family and use 96 × 96 production cells. Static-sprite deformation remains, but strict-grid subjects target whole-pixel placement and quantized poses. No gameplay question in [[open-questions/OPEN_QUESTIONS]] is resolved by this art decision.

### 2026-08-05 — First open-question answer batch triaged

- **Decision:** Preserve 35 marked answers across `CORE-*`, `CHAR-*`, and `ART-*` and classify them by implementation readiness. Explicit `Use project judgment` answers authorize project-selected production values; answers that defer work or depend on an unfinished roster remain gated.
- **Reason:** User requested that the answer audit, implementation suggestions, dependencies, and pixel/UI priorities become part of the canonical workbook.
- **Consequence:** Renderer separation, native-resolution UI, nine-slice infrastructure, Weaver animation plumbing, art-production rules, selected gameplay clarity changes, and the one-arena vertical slice can proceed without another broad approval. The runtime is not reported as matching these decisions until each affected change is implemented and verified. See [[open-questions/OPEN_QUESTIONS#Answer audit and implementation readiness — 2026-08-05]].

### 2026-08-05 — Crucible Foundry becomes a modular top-down vertical slice

- **Decision:** Replace the target Foundry presentation from a pseudo-isometric single-image plate to a true orthographic top-down modular tileset. Use Crucible Foundry as the temporary single playable arena and first pixel-environment vertical slice.
- **Reason:** A single perspective plate conflicts with staged arena expansion and reusable production. Modular sectors allow wall shattering to reveal additional arena space without changing projection or pixel density.
- **Consequence:** Use 32 × 32 primary and optional 16 × 16 detail modules for floors, walls, thresholds, machinery, and expansion transitions. The assembled arena is larger than the 640 × 360 viewport. Perimeter response may be animated and cosmetic, while gameplay material simulation remains floor-bound. Retain the painted runtime plate until the modular replacement passes verification.

### 2026-08-01 — Obsidian source of truth

- **Decision:** The project documentation is maintained as an Obsidian source of truth.
- **Reason:** Explicit user direction.
- **Consequence:** Status, implementation coverage, open questions, tests, and changes must be updated with code. The original root-vault layout was superseded by the dedicated-vault decision below.

### 2026-08-01 — Dedicated Obsidian vault boundary

- **Decision:** `projectroot/obsidian` is the only Obsidian vault; the project root contains the Love2D runtime and routing files.
- **Reason:** Explicit user direction before further core changes.
- **Consequence:** Canonical notes, verification records, mockup attachments, and `.obsidian` configuration live under `obsidian/`. Root-level documentation links route into that directory.

### 2026-08-04 — Centralized answerable question workbook

- **Decision:** Maintain every unresolved clarification in `open-questions/OPEN_QUESTIONS.md` and accept supporting user references under `open-questions/attachments/`.
- **Reason:** Explicit user direction to answer decisions directly in one dedicated Markdown file and attach images or other reference files beside it.
- **Consequence:** The workbook consolidates the original Section 43 gameplay gates with unresolved art, character, naming, Formula, balance, world, progression, UX, audio, platform, and release choices. `docs/OPEN_QUESTIONS.md` is only a compatibility redirect. Contributors must check the workbook before affected implementation, preserve user answers and attachments, and propagate accepted answers through this decision log, the GDD, implementation, and verification records.

### 2026-08-01 — Open questions remain unresolved

- **Decision:** Section 43 questions are not answered during initial implementation.
- **Reason:** Explicit user direction.
- **Consequence:** Current values are fixtures. See [[open-questions/OPEN_QUESTIONS]].

## Pending decisions

All Unanswered, Deferred, dependency-blocked, or incompletely specified entries in [[open-questions/OPEN_QUESTIONS]]. Answered and delegated entries remain pending implementation until executable behavior and verification agree.
