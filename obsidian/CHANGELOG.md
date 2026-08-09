# Changelog

## 2026-08-05 — Answer audit and modular Crucible Foundry direction

### Added

- A dated readiness audit for the first 35 answered workbook entries, including no-input work packages, remaining dependencies, UI/UX boundaries, and the recommended piece-by-piece pixel conversion order.
- A production-oriented Crucible Foundry prompt covering a true top-down modular tileset, nested expansion sectors, shattering wall transitions, floor-only material interaction, and required module families.

### Changed

- The workbook now reports a partially answered state and preserves the Foundry follow-ups under `CORE-09`, `ART-01`, `ART-07`, and `ART-08`.
- Pixel production, asset pipeline, status, implementation matrix, and decision log now identify Crucible Foundry as the first modular pixel-environment vertical slice rather than a future replacement plate.
- Status and decision routing now distinguish 35 Answered entries from 72 Unanswered entries and keep deferrals and roster-dependent answers gated.

### Verification

- Documentation links, answer counts, and the modular prompt record were reviewed. No runtime code or asset consumption changed, so the latest executable and render verification results remain unchanged.

## 2026-08-04 — Centralized open-question workbook

### Added

- A dedicated `open-questions/` vault folder with one canonical [[open-questions/OPEN_QUESTIONS]] workbook and an `attachments/` location for user-supplied images, sketches, audio, spreadsheets, and other decision references.
- Answer fields for the original ten gameplay gates plus currently unresolved Weaver identity, naming, pixel production, Formula, balance, arena, progression, UX, accessibility, audio, platform, technical, business, and post-launch choices.
- Explicit answer states and a resolution protocol that separates an accepted answer from completed implementation.

### Changed

- Vault home, contributor routing, project status, GDD Section 43, implementation matrix, codebase map, decision log, root README, and repository routing now point to the canonical workbook.
- `docs/OPEN_QUESTIONS.md` is now a compatibility redirect and contains no duplicate decisions.

### Verification

- Canonical question and attachment paths were checked, old active links were removed, and the unchanged executable state was preserved.
- No question was answered and no prototype fixture was promoted to a decision.

## 2026-08-04 — Pixel-art production standard

### Added

- Canonical [[docs/PIXEL_ART_PRODUCTION_STANDARD]] covering the 640 × 360 integer-scaled world target, native-resolution information UI, asset-family cells and occupied bounds, palette/cluster rules, motion policy, environment hierarchy, conversion workflow, and quality gates.
- A whole-game style reference and separate Crucible Foundry, Drowned Archive, and Glass Garden pixel-art references under `assets/pixel-style-reference/`.

### Changed

- Pixel art is now the required final direction for every asset family; the current illustrated runtime families are explicitly transitional fallbacks during piece-by-piece conversion.
- Weavers are identified as the next conversion family under a 96 × 96 cell and bottom-center-anchor contract.
- The vault home, contributor rules, GDD, pipeline, implementation matrix, status, codebase map, and decision log now distinguish the accepted production destination from the currently executable hybrid renderer and assets.

### Verification

- Documentation and the four reference-image paths were checked. No runtime code or current asset consumption changed, so automated and render-smoke results remain unchanged.
- Open gameplay questions remain unresolved.

## 2026-08-04 — Pixel Focus bases and cast animation

### Added

- A nearest-filtered 10 × 1 pixel Focus base strip with ten 64 × 64 runtime cells.
- Ten named six-frame cast strips, each using six 64 × 64 cells in left-to-right playback order.
- A shared Focus animation state that drives both the orbiting device and its HUD icon on every successful cast.

### Changed

- Focus drawing now transforms the complete active frame as one square quad, preserving the existing player orbit and local axial rotation without synthesizing rotated pixel frames.
- Ordinary casts play frames 1–6 once and return to base; Beam holds frame 6 until its persistent 0.44-second visual ends.
- The prior painted Focus atlas remains a safe base fallback, while missing cast strips fall back to the corresponding pixel base cell.
- Removed the legacy dark orbit ring that was drawn over each Focus sprite; the procedural shape remains only as a missing-asset fallback.

### Verified

- All eleven supplied sheets passed their fixed-size contracts: one 640 × 64 base strip and ten 384 × 64 cast strips.
- Automated Love2D checks passed base/cast atlas counts, ordinary one-shot playback, Beam final-frame holding, and all prior gameplay coverage.
- The combat render smoke passed and was visually inspected for pixel Focus orbit/HUD rendering and preserved whole-quad rotation.
- The post-removal combat capture was inspected to confirm that orbiting Focus artwork is no longer crossed by a dark circular overlay.
- Open design questions remain unchanged.

## 2026-08-02 — Installed Rune fusion and Satchel sales

### Added

- Drag-and-drop Rune placement in the Forge, including an explicit green rank-up target when the Satchel Rune and installed Rune have the same identity and rank.
- A selected-Rune Sell action that returns 50% of the Rune's current base value, scaled by rank; installed Runes must be removed to the Satchel before sale.
- Market guidance that identifies an installed matching socket after purchase instead of implying that equipped Runes auto-fuse.

### Changed

- Click-to-place remains available alongside dragging, and both input paths share the same install, swap, merge, preview, tooltip, and Formula recompilation rules.
- Forge undo/redo snapshots now include the Aether bank, offers, Principles, and Seals so economy edits restore coherently.

### Verified

- Automated Love2D checks passed drag-to-merge, exact sale credit, sale undo, and all prior gameplay coverage.
- The updated Forge capture was regenerated and visually inspected at 1280 × 720.
- Open design questions remain unchanged.

## 2026-08-02 — Bounded projectiles, elemental parity, and Formula clarity

### Added

- Explicit distance budgets and eased launch/cruise/falloff motion for player and enemy projectiles, small curved trajectories, Mortar visual arcs, a 720 player-projectile cap, and a 150 enemy-projectile cap.
- Painted material-field and field/status atlases covering nine ground materials through eight cells, player/elite sigils, Wet/Frozen/Acid marks, hostile hazards, neutral warnings, and cast targets.
- Ember burn, Acid damage-over-time, Brine same-hit Wet setup, Force frozen-target bonus, and capped non-recursive Storm conduction.
- Counted spatial Aether rendering above 40 pickups and a lower ordinary active-enemy pressure curve.
- [[docs/FORMULA_LANGUAGE|Formula language and combat identities]] as the canonical runtime-rule note.

### Changed

- Formula compilation separates the main cast from triggered damage and executes Attack, Effect, condition, Trigger, Chain, and post-Chain Effect in visible left-to-right order.
- `If Wet` after an Attack is an implicit `On Hit` Trigger, so `Pulse > Brine > If Wet: Storm > Chain` works as written.
- The Forge now uses Attack/Effect/Modifier/Trigger/Support (`A/E/M/T/S`) terms, exact execution sentences, maximum range, concrete Market copy, and short Focus roles/passives/pairings.
- All ten listed Focus passives are data-driven and active, including Graven Shield Ward +40% and Pilgrim Bell area/push +25%.
- Repeated material circles, per-cell hostile brackets, polygon hazard diamonds, the player ring, and generic elite/status rings are replaced by authored raster-first effects with thin danger boundaries retained as a secondary accessibility cue.

### Verified

- Automated Love2D suite passed exact compile and runtime execution checks for both playtest Formula examples, non-Storm damage floors, launch acceleration, range expiry, projectile caps, and bounded Storm conduction.
- Combat, Forge, Graven Shield tooltip, and staged VFX captures were regenerated and visually inspected.
- Built-in image generation supplied both new atlases; exact prompts and source/runtime/preview paths are recorded in [[docs/ART_ASSET_PIPELINE]].
- Open design questions remain unchanged.

## 2026-08-02 — Combat feedback, material effects, and camera polish

### Added

- Eight-effect combat-feedback atlas for enemy bolts, rush trails, boss slams, boss beams, Focus charge, hit sparks, elite auras, and boss-phase eruptions.
- Animated type-specific fire, acid, water, brine, ice, steam, oil, resin, and metal surface details with enemy-ownership region contours and armed-hazard countdowns.
- Visible charge states for rush and ranged-acid enemies, segmented elite auras, persistent boss-phase aura, and separate boss attack-resolution effects.
- Capped world-only camera trauma plus brief cast, hit, Ward, damage, boss-attack, and phase-transition color feedback.
- Screen Shake and Combat Flashes controls, with Settings & Audio available from the pause menu.
- Charge, enemy-attack, and boss-slam cues, bringing the procedural bank to eighteen semantic effects.

### Changed

- Enemy circles, lines, and cones now use toothed, edged, filled, and striped geometry instead of a single generic outline.
- Enemy projectiles use illustrated red-orange bolts with travel trails; Focus devices expose a cool charge halo immediately before and after casting.
- The HUD remains stationary while the illustrated world, materials, enemies, and telegraphs receive camera impulse.
- Profile loading now merges stored settings into current defaults so new presentation controls appear safely on older profiles.

### Verified

- Automated Love2D runtime suite passed, including combat-feedback atlas/audio checks and zero/capped shake/flash assertions.
- Settings, ordinary combat, final-boss combat, and dedicated staged-VFX captures passed and were visually inspected.
- Open design questions remain unchanged.

## 2026-08-02 — Illustrated world, textured UI, and layered audio

### Added

- Three illustrated arena plates, an occult-industrial workshop backdrop, and a repeatable hammered-iron UI texture.
- Illustrated atlases for all ten Focus chassis, five specialists, and three final bosses.
- An eight-effect impact atlas for cast, hit, Ward, reaction, hazard, and Masterwork feedback, bringing the runtime total to sixteen additive effects.
- Arena-aware synthesized music with bed, pulse, pressure, and boss layers, plus expanded cast, combat, economy, danger, progression, and result cues.
- Separate Master, Music, and Sound Effects controls in the redesigned settings surface.

### Changed

- Combat now composes illustrated world plates, low-opacity arena ambience, animated overlapping material regions, tactical overlays, character cutouts, and additive impacts.
- Title, setup, settings, Forge, results, Codex, and combat HUD surfaces now use textured panels, inset frames, rivets, accent rails, and beveled controls.
- Focus art now appears in the Forge, Salvage Market, combat orbit, and HUD; specialists and bosses use travel-facing illustrated cutouts.
- Audio routing now crossfades by menu, Forge, combat pressure, boss, pause/Insight, and result state.

### Verified

- Automated Love2D runtime suite passed.
- Title, settings, setup, Forge, tooltip, combat, Glass Garden world, Drowned Archive boss, and 1920 × 1080 captures passed and were visually inspected.
- Built-in image generation supplied the new source plates and atlases; chroma-key character sheets were converted with the documented helper and retained for provenance.

## 2026-08-02 — Forge visual grammar and directional facing

### Added

- Distinct procedural symbols for every current Rune mechanic, with class-colored frames, F/E/V/L/U badges, and visible rank pips.
- Forge class filters, legal-next-socket highlighting, trigger-payload brackets, compact formula recipes, and a live result preview before placement.
- Compact DMG, CAST, MANA, and HEAT cards for both installed and previewed formulas.
- Automated coverage for travel-direction facing, gap rejection, and valid socket-placement compilation.

### Changed

- Forge and Salvage Market help now favors short effect, fit, cost, and outcome lines over generalized prose.
- Player and routine-enemy cutouts now flip from actual horizontal travel and keep their last facing while idle or moving vertically.
- Rune shop offers now use the same visual vocabulary as the Rune satchel.

### Fixed

- Prevented installing into a later socket before prior sockets, which could create a non-iterable gap in the formula table.
- Scoped socket controls by Focus row so acquiring a newer Focus no longer blocks editing an earlier Focus.
- Replaced unsupported arrow glyphs in runtime copy with the supported `>` formula separator.

### Verified

- Automated Love2D runtime suite passed.
- Combat, Forge, and selected-Rune placement-preview captures passed and were visually inspected.

## 2026-08-01 — Native-resolution and contextual UI pass

### Fixed

- Removed final-frame nearest-neighbor upscaling of the fixed 1280 × 720 canvas, which pixelated the complete UI in larger windows.
- Corrected misleading Vitality help that referred to unimplemented evasion and stated the Armor/Ward damage order incorrectly.
- Corrected Forge lock help to match its current-visit lifetime and Test Chamber cadence displays to include reset, repeat, Haste, and Stability modifiers.

### Changed

- Rendering now draws virtual-layout content directly to a high-DPI-aware native framebuffer with smooth lines, linear image filtering, and glyph density derived from both layout and system DPI scale.
- Salvage Market cards expose Rune cast costs, Focus capacities, and Principle purpose before hover.
- Market hover help now states exact draw-weight factors, rarity, price, lock/reroll behavior, purchase destination, socket fit, and post-purchase Aether.
- Setup, Insight, combat HUD, Focus, Rune, Codex, and settings help now describes implemented numerical behavior instead of relying on general labels.
- Weaver cards, arena selectors, Focus chassis help, and known Masterwork records now distinguish current executable behavior from authored target rules that remain unwired.
- Contract help now states that selection is stored but completion/reward evaluation is not implemented, and boss HUD help reports the shared prototype kit instead of authored boss flavor as if it were executable.
- Removed nonfunctional screen-shake and UI-scale rows from the visible Settings menu.

### Verified

- Automated Love2D runtime suite passed.
- Combat, Forge, setup, Rune-tooltip, and 1920 × 1080 rendering captures passed and were visually inspected.

## 2026-08-01 — Static-sprite deformation art pass

### Added

- Original chunky cartoon replacement atlases for all eight Weavers and twelve routine enemies.
- Simplified eight-effect atlas with bold geometric reads at game scale.
- Bottom-anchored idle breathing, movement squash/stretch, directional lean, desynchronized enemy steps, and hit compression.
- Versioned copies of the superseded painterly sources and runtime atlases under `game_assets/source/`.

### Changed

- Runtime sprites now use independent X/Y scaling around their bottom-center anchor.
- Art direction now treats one static cutout plus code deformation as the default locomotion model.
- Combat, setup, Forge, and tooltip verification captures were regenerated and inspected.

## 2026-08-01 — Initial illustrated asset and tooltip pass

### Added

- Eight normalized playable-Weaver sprites and twelve normalized routine-enemy sprites.
- Eight-effect additive atlas covering Needle, Ember, Frost, Storm, Acid, Brine, Overload, and Aether.
- Safe atlas loader with fixed data maps and procedural shape fallbacks.
- Resolution-aware tooltip queue with clamped, layered presentation.
- Contextual explanations across setup, title actions, combat resources, Focus states, Forge formulas/economy, Codex entries, settings, and Insights.
- Setup and tooltip rendering smoke modes plus inspected art preview sheets.

### Changed

- Weaver selection cards now use illustrated portraits and a compact information hierarchy.
- Routine enemies, the player, projectiles, pickups, impact bursts, Overload, and Forge preview now use runtime art.
- Mouse hover coordinates now respect virtual-canvas scaling.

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
