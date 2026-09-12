---
type: decision-log
updated: 2026-09-12
tags:
  - decisions
  - source-of-truth
---

# Decision log

## 2026-09-12 — Current arena direction

The owner clarified that the expedition redesign was an idea, not the intended game. Cinderweave currently follows a simple **Brotato-style arena survival and between-wave build loop**, with the implemented simplified Focus/Rune vocabulary. The 36-Rune, seven-Focus, eight-Weaver arena v2 baseline remains current; this clarification does not replace its executable spell rules. Expedition documents and Stage A code are retained only as historical experiments, not a roadmap or a dependency.

All three arenas use their original illustrated backgrounds with the same following 640 × 360 camera over the 1280 × 720 world. The owner clarified that Drowned Archive and Glass Garden must follow like Crucible Foundry. Character and orbiting Focus artwork matches the other arenas' screen size. The test-layout central damage rectangles, doors, consoles and interior collision are removed. Outer arena bounds and the wave loop remain. Old checkpoints cannot restore retired map fixtures. See [[ARENA_SIMPLIFICATION]] for implementation and verification.


## 2026-09-10 - Socket-only merging and visible payload

User requested that merging happen on an installed socket, that Rune tiers remain visible, and that payload preview return; then authorized the Forge redesign. Remove automatic satchel merging, keep distinct copies until explicit socket merge, retain transactional undo, expose tiers and connected preview cards. [[FORGE_WORKBENCH]] records implemented behavior and validation.


## 2026-09-10 - Delegated arena foundation selections

User authorization: "Proceed and do all of the recommended work order" and continuation after interruption. Implemented the choices in [[ARENA_SPELL_RULES_V2]]. Use familiar names and simple component jobs; keep programming depth in composition. Choose seven elements with separate target effects and explicit Field placement; immunity is no longer required. Keep seven mechanically distinguishable Foci and replace Mirror's narrow discount with a paid Echo. Select eight cross-Focus personal rules after proving components. Whole-tree prepayment and finite limits make nested programs inspectable and bounded; separate checkpoints avoid silently reinterpreting saves. Hold Coil/Maw/Orrery and Every Sixth/Rupture out of new loot. Keep deeper refund/wrap mechanics outside this baseline.

These are selected implementation decisions under delegation, not fabricated user-by-user answers. Automated fixtures prove behavior and boundedness, not enjoyment or commercial balance. Next evidence is the human worksheet in [[ARENA_FOUNDATION_IMPLEMENTATION]].


## Accepted constraints

### 2026-09-10 — Settle Foci and Runes first; basic spells safe

- **User direction:** Pause Weaver selection; overhaul the Focus/Rune vocabulary and usefulness first. Names and individual mechanics should be simple and familiar; combinations retain depth.
- **Explicit hazard answer:** “Basic spells safe; optional high-risk self-damage.” This supersedes percentage-based self-damage as the target for ordinary player spells. Enemy/neutral hazards are not covered by that protection.
- **Evidence:** [[FOCUS_RUNE_FOUNDATION_RESEARCH]] audits Acid/Fire deposits, existing 20%/45% owned-field damage, coarse material ownership and Mirror's Logic-only discount; compares primary reference descriptions and developer accounts.
- **Not selected:** Seven elemental jobs, seven Focus candidates, Field separation details, renames/cuts, Overload roster and migration. These remain discussion proposals.
- **Superseded recommendations:** The prior 40-Rune target and Mara/Sen/Vey-first sequence. Orra's immunity-only advantage must be reconsidered after selecting the foundations.
- **Implementation:** Documentation only; no runtime behavior or prior verification results changed.


### 2026-09-10 — Return priority to arena; preserve deep Rune programming

- **User direction:** The current fixed arena with environmental and boss variation is the preferred first-game scope. Focus on Weavers, Runes/Foci and upgrades instead of continuing the expedition redesign.
- **Explicit complexity answer:** “Deep Noita-style programming and experimentation.” Reduced world scope does not authorize reducing the language to simple attachments.
- **Effect on earlier decisions:** Expedition Stage A and its tests remain preserved; further expedition stages are shelved. Its restricted formula, four-Focus and rank/rarity fixtures are expedition-scoped historical decisions.
- **Research delivered:** [[WEAVER_RUNE_RESEARCH]] and [[ARENA_WEAVER_RUNE_PROPOSAL]] distinguish reference evidence, executable audit and original recommendations.
- **Not decided:** Individual Weaver rules/names/loadouts, 40-Rune candidate pool, exact v2 grammar/cost/capacity rules, launch roster and tuning. No runtime changes or human playtest claims accompany this update.
- **Recommended next experiment:** Scoped parser proof, then Mara/Sen/Vey starter-swap comparisons after selecting the proposed rules.


### 2026-09-09 — Implement the authored expedition skeleton as Stage A

- **Authority:** User explicitly requested implementation after the v0.1 contract was locked.
- **Decision:** Add a separately selectable expedition with its own state machine, authored corridor graph, fixed-step clock, three placeholder boss gates, paused shelters, results and versioned save namespace. Reuse the current renderer/assets rather than coupling the new run to legacy Surge/Forge transitions.
- **Scope:** Stage A uses one automatic Needle, repeated authored sector topology, visual biome palettes and forecast-only weather. It grants no XP, Aether or account progression. These are explicit skeleton fixtures, not replacements for the four-family and environment contract in Stages B/C.
- **Integrity:** Commit the next front checkpoint before departure; restore exact shelter state or the original front snapshot; terminal records prevent normal Continue after death/victory. A failed save blocks departure/title/normal quit and exposes retry feedback. Crash-safe disk writes remain outside this implementation.
- **Evidence:** Ten expedition regression cases, all fourteen legacy integrity cases and the native harness pass. The route bot completes three real timers and boss fights in 791.65 simulated active seconds. Six render states were inspected. Physical controller, human balance and performance studies remain pending.
- **Next:** Stage B build/economy and enemy pressure, preserving these transition and save invariants. See [[TESTING]] and [[IMPLEMENTATION_MATRIX]].

### 2026-09-09 — Lock expedition prototype v0.1 under delegated authority

- **Authority:** The user explicitly asked Codex to select and document the smallest playable expedition rebuild, including decisions previously left for the owner. Decisions are delegated and scoped to v0.1; they are not claimed as the user's individual personal selections.
- **Decision:** [[EXPEDITION_PROTOTYPE_V0_1]] is the controlling first-playable contract. [[EXPEDITION_REFERENCE_RESEARCH]] records first-party evidence and explicitly distinguishes our chosen numbers from reference-game facts. `EXP-01` through `EXP-12` in [[../open-questions/OPEN_QUESTIONS]] are answered for v0.1, not implemented.
- **Reason:** A testable loop with few independent variables is needed before adding generation complexity or production content. The references inform combat/build rhythm, investment growth, and material experimentation; they do not prescribe a universal economy or run length.

| Decision | Reason / tradeoff | Consequence |
|---|---|---|
| EXP-01: one limited affinity across families | Cross-family synergy without losing dedicated terrain control | Non-Elemental buildup is bounded; no direct field creation |
| EXP-02: found/promotable Common–Epic, ranks 1–5 | Show reward quality and reliable investment with two shops | Guaranteed boss quality; scarce Seals; no Legendary/Mythic or same-rank doubling tree |
| EXP-03: Kiln, Beacon, Sluice | Test build, forecast, and terrain decisions with three reusable sites | 45-second commitments replace the broader 60–120-second major-site proposal |
| EXP-04: 80–100 target income and explicit services | Two worthwhile purchases and a smaller choice; poor runs remain actionable | Arithmetic examples and ledger caps become tuning fixtures |
| EXP-05: persistent health and capped recovery | Keep risk meaningful while avoiding automatic recovery failure | 15% boss heal; optional paid 25% repair; no paused regeneration |
| EXP-06: 180-second fields | Shorten iteration while retaining escalation and weather | About 13–15 active minutes, deterministic evacuation, no boss timer kill |
| EXP-07: local revisits, departure closes old sector | Preserve route agency and stop cross-chapter cleanup/farming | Warn before departure; required route never needs an affinity |
| EXP-08: two palettes, three patterns, six reactions | Establish readable causal interactions with bounded simulation | No per-pixel destruction; accepted non-solid ice retained |
| EXP-09: one Weaver/four slots/four chassis | Reduce roster and UI variables before balancing synergies | Deliberate v0.1 departure from legacy six-Focus breadth |
| EXP-10: split XP/currency; no permanent power | Honor CORE-03 and measure run balance without account strength | Three Insights per front; no XP conversion; result records only |
| EXP-11: isolated front/shelter checkpoints | Carry forward integrity fixes without migrating incompatible runs | Explicit rollback policy and once-only accounting acceptance gates |
| EXP-12: authored graph before full generation | Validate travel and landmarks before topology variation | CA/WFC stays in the future pipeline; v0.1 accepts seeded content sockets |

- **Scope boundary:** This task edits documentation only. [[IMPLEMENTATION_MATRIX]] lists stages A–D as not started. Existing art/audio and legacy systems are reusable evidence, not proof of rebuild coverage. The broader design and unlisted owner questions remain preserved.
- **Next step:** Implement the authored run skeleton when proceeding with runtime work; validate the complete loop before adding the build economy, environment opportunities, and later generation stages. No repeated decision approval is needed for the questions resolved here.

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
