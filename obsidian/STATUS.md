---
type: project-status
status: gameplay-rebuild-planning
updated: 2026-09-09
engine: Love2D 11.5
tags:
  - status
  - source-of-truth
---

# Project status

## Vault location

The canonical Obsidian vault is `projectroot/obsidian`. Open that directory in Obsidian; the parent project root is reserved for the Love2D runtime and lightweight routing files.

## Priority design rebuild

[[docs/BOUNDED_EXPEDITION_REBUILD|Bounded-expedition gameplay rebuild]] is the highest-priority gameplay document. It records the accepted three-weather-front run spine, untimed shelters, four attack families, four core elements, rank/rarity proposal, landmark options, economy proposal, and deterministic graph → climate → cellular automata → WFC generation pipeline.

No runtime rebuild has started. The executable coverage below describes the legacy prototype and remains useful as implementation evidence, but the old GDD and production milestones are not targets where they conflict with the priority rebuild.

**2026-09-09 run-integrity maintenance:** Death and run rewards are idempotent; triggered kills award once; burn/Acid ticks expire; every earned Insight is queued before a Forge/result transition; wave totals count once; Masterwork bonuses survive recompilation. Version-2 checkpoints distinguish Forge saves from start-of-Surge saves and restore RNG, materials, map interaction state, and the saved build/resources. Forge edits, offers, locks, and transactional undo/redo persist. Test Chamber and automated verification no longer write real run/progression data. This fixes the legacy prototype without starting the expedition rebuild.

## Outcome

Cinderweave now runs as a playable Love2D game under an accepted staged pixel-art production direction. Every final asset family will be converted to pixel art piece by piece using [[docs/PIXEL_ART_PRODUCTION_STANDARD]]. The first converted family is complete: all ten Foci load from one nearest-filtered 64 px base strip and ten named six-frame cast strips. Successful casts play once from frame 1 through 6; Beam holds frame 6 for its full persistent visual. The orbiting sprite and HUD icon share the live frame, while orbital placement and local rotation transform the entire square frame without altering its pixel clusters. Weavers, enemies, bosses, worlds, UI textures, and effects retain the preceding illustrated pass only until their individual conversions pass integration. The full setup, combat, Insight, Forge, economy, field-reaction, boss, result, Codex, settings, and Test Chamber loops remain playable.

## Milestone

**Gameplay rebuild planning** — settle the bounded-expedition prototype contract before replacing runtime systems. Staged pixel-art production is paused until the new gameplay foundation identifies which assets and surfaces remain relevant.

## Verified executable coverage

- Love2D 11.5 startup and update loop.
- Four top-level run modes exposed: Standard, Daily, Endless, Custom.
- Eight selectable Weavers.
- Three selectable arenas and final boss identities.
- Temper 0–5.
- Twelve-Surge schedule and ring expansion.
- Automatic six-Focus combat with optional aim bias.
- Deterministic left-to-right Rune compilation and execution, including same-hit `Brine > If Wet`, explicit capped Chain steps, independent Mana, Heat, and Overload.
- Forge inventory/socket editing across every acquired Focus, drag/click installation, same-Rune same-rank in-place socket fusion, 50%-base-value Satchel sales, bank-aware undo/redo, shop, locks, rerolls, preview, and Masterwork eligibility.
- Compact Forge visual grammar with A/E/M/T/S Attack/Effect/Modifier/Trigger/Support filters, distinct mechanic symbols, ordered next-socket guidance, Trigger brackets, short formula recipes, plain-language execution summaries, and a pre-commit result preview.
- Coarse material grid with water, oil, brine, acid, resin, metal dust, ice, steam, and fire.
- Canonical freeze, ignition, conduction, corrosion, steam, rime, and shatter behavior.
- Routine enemies, specialist counters, elite modifiers, mini-boss/Guardian/final-boss cadence.
- Aether collection, partial end-Surge conversion, Insight choices, Principles, Seals, and run ledger.
- Profile/run persistence API, Codex, Test Chamber, accessibility settings, separate Master/Music/SFX controls, an arena-aware layered synthesized score, and eighteen prioritized/cooldown-limited procedural cues.
- Runtime asset loader with a 10 × 1 pixel Focus base strip, ten 6 × 1 cast strips, eight Weaver sprites, twelve routine enemies, five specialists, three bosses, three arena plates, a workshop backdrop, UI texture, forty effect cells, and safe painted/procedural fallbacks.
- Every successful Focus cast restarts its six-frame animation. Non-Beam casts return to base after frame 6; Beam holds frame 6 until its 0.44-second persistent visual ends. Orbit and HUD use the same live frame.
- Orbiting Focus sprites render without the superseded dark circular overlay; procedural circles are reserved for missing-asset fallback rendering.
- Arena-specific illustrated world plates with animated edge ambience and overlapping painted material decals for water, oil, brine, acid, resin, metal dust, ice, steam, and fire. Sparse authored hostile/warning marks replace the prior per-cell bracket and polygon indicators.
- Explicit projectile budgets: 760 maximum player travel range, 720 player-projectile cap, 300–460 enemy range, 150 enemy-projectile cap, and launch/falloff easing with curved travel. Aether renders as counted spatial clusters above 40 objects.
- Distinct elemental output: Ember burn, Frost slow/freeze, capped Storm conduction without recursive reapplication, Acid damage-over-time/vulnerability, Brine Wet setup, and Force frozen-target shatter damage.
- Dedicated combat feedback for Focus charging/casting, routine hits, enemy projectiles and windups, elite auras, boss slams/beams/cones, phase transitions, Ward breaks, and player damage.
- Capped world-only camera trauma and brief combat color washes; independent Screen Shake and Combat Flashes controls can disable either without hiding telegraph geometry. Settings and audio are accessible from pause.
- Hammered-iron panels, inset frames, rivets, accent rails, beveled bars, textured buttons, and illustrated Focus identity throughout setup, combat, the Forge, and the Salvage Market.
- Bottom-anchored idle breathing, movement squash/stretch, directional lean, desynchronized enemy steps, and hit compression without locomotion frame strips.
- Player and routine-enemy cutouts flip from actual horizontal travel and retain their last facing while idle or moving vertically.
- Native-resolution, high-DPI-aware window rendering: virtual coordinates preserve the 1280 × 720 layout while text, shapes, lines, and sprites are rasterized directly at the actual framebuffer resolution.
- Mechanically explicit contextual help across setup, combat HUD, Forge, Salvage Market, Codex, settings, title actions, and Insight choices, including exact Focus roles/passives/pairings, formula order, range, costs, resource rates, targeting rules, and purchase outcomes.
- All ten current Focus passives listed by the runtime are wired and described without chassis/compiler terminology. Runtime-facing Weaver and Masterwork copy reports only executable behavior.

## Content counts in executable

| Content | Current | GDD 1.0 target | Status |
|---|---:|---:|---|
| Weavers | 8 | 8 | Complete count |
| Focus chassis | 10 | 10 | Complete count |
| Rune definitions | 33 | 72 | Representative breadth |
| Principles | 6 | 24 | Representative breadth |
| Masterworks | 5 | 24 | Representative breadth |
| Arenas | 3 | 3 | Complete count; procedural variants are basic |
| Routine enemies | 12 | 24 | Representative breadth |
| Specialists | 5 | 8 | Representative breadth |
| Elite modifiers | 6 | 6 | Complete count |
| Final bosses | 3 | 3 | Complete identities and prototype behaviors |
| Contracts | 5 | 80–100 | Data and selection present; progression breadth pending |

## Verification

Latest automated result: **PASS** on 2026-09-09 through LÖVE 11.5, including 14 focused run-integrity regression cases with isolated in-memory saves. Title and normal-Forge rendering checks also passed on 2026-09-09; this is not a new full-run balance or dense-world visual pass.

Latest Focus render smoke test: **PASS** on 2026-08-04 for the combat orbit and HUD. The earlier title, settings, setup, Forge, tooltip, VFX, alternate-world, boss, and native-resolution captures remain valid for their unaffected surfaces.

See [[docs/TESTING]].

## Known limitations

- Mid-combat Continue intentionally restarts the saved Surge from its original checkpoint; it does not resume the exact combat frame or retain rewards earned after that checkpoint. Legacy untagged saves cannot identify whether combat had finished, so they conservatively restart their recorded Surge. Historical duplicated ledger values cannot be reconstructed. Disk-interruption recovery and general save-schema migrations remain future work.

- The executable art is intentionally hybrid during migration: Foci are pixel art, while characters, enemies, environments, effects, and UI still use preceding illustrated assets. Pixel art is now the required destination for every family.
- The executable now renders the 1280 × 720 Foundry world into a 640 × 360 nearest-filtered internal canvas, integer-scales that canvas to the window, and renders the information UI and all text afterward at the native-resolution virtual/UI pass. The Foundry camera follows the player within the larger world. Windowed, Borderless Fullscreen, and Fullscreen display modes are available and persisted. Collision now consumes the Foundry tile placements: solid furnaces, pipes, consoles, and cracked walls block player movement, while room/portal geometry defines the outer walkable boundaries. The central arena test surface now uses the project-native `game_assets/tilesets/Tile.png` and `Wall.png` assets as a manually assembled 32×32 floor-and-wall grid; the previous generated atlas and composite blueprint remain out of the active draw path. The Prepare the Crucible screen now uses a horizontal Weaver carousel with a persistent detail panel and dropdown selectors for Arena, Contract, and Blueprint. Its layout now follows the approved reference composition: a left identity card with image above name and Weaver type, a wide carousel with the selected Weaver centered, one-row Arena/Contract/Blueprint selectors, a Mode/Temper row, and a bottom Back/help/Enter Surge action bar. Setup labels use ASCII alphanumeric text only to avoid missing-glyph rectangles. Doors, consoles, and animated slag-vent hazard strips are now placed as interactive map metadata; E or gamepad X toggles nearby doors and consoles, while active vents damage the player on a short cooldown.
- Content breadth is intentionally below the 1.0 production targets.
- Bosses have distinct arena/material identities and shared prototype attack primitives; full authored phase kits remain production work.
- Several authored Weaver, Principle, and Masterwork identity rules remain simplified; current help reports only active prototype behavior.
- The new elemental and director values passed deterministic checks but still require full-run human balance testing across all six non-neutral Effects.
- Arena backgrounds are static illustrated plates with code-driven ambience and material overlays; fully animated/destructible set dressing remains later production work.
- Bespoke authored frames are not yet present for casts, deaths, transformations, or boss state changes; routine movement intentionally does not require them.
- Camera impulse is intentionally positional and capped; zoom punches, chromatic aberration, post-process distortion, and shader-driven bloom are not implemented.
- The current music and effects are runtime-synthesized placeholders with complete routing and mix controls; final recorded instrumentation, mastering, and spatialized cue polish remain production work.
- Contract selection and run storage exist, but completion is not evaluated and no authored Contract reward is granted yet.
- Daily uses a date seed; score submission and version-segmented leaderboards are not networked.
- Custom exposes global assists; the complete bespoke rule editor is not built.
- Persistence uses Love2D’s save directory and may be unavailable in a restricted execution sandbox, though the API is present.
- Controller combat input is present; complete controller-only Forge navigation still needs a dedicated UX pass.
- Localization, mod schema, telemetry consent UI, and console certification work are not production-complete.
- Local co-op remains post-launch research, as specified.

## Discussion boundary

The first workbook review found 35 entries marked Answered and 72 still Unanswered. Clear answers and explicit `Use project judgment` responses now authorize their documented production work; dependencies and deferrals remain gated. The executable has not yet been changed to match this answer batch, so conflicting prototype values remain fixtures until implemented and verified. See [[open-questions/OPEN_QUESTIONS#Answer audit and implementation readiness — 2026-08-05]]. No supporting attachment files were present at review time.

## Next art milestone
- **2026-08-14 integration note:** The expanded-center Foundry layout now runs through the first executable two-pass world/UI renderer. The generated blueprint remains a transitional composite backdrop; exact modular tile slicing and full room collision consumption remain follow-up work.

Implement the accepted 640 × 360 integer-scaled world boundary without regressing the native-resolution information UI, then convert the eight Weaver identities from `game_assets/sprites/weaverModels-Sheet.png` as one 96 × 96-cell, bottom-center-anchored pixel family. Preserve travel-facing and authored idle, walk, hurt, death, victory, and selection states, and verify setup-card and dense-combat readability before retiring the painted Weaver runtime atlas.

Crucible Foundry is the first arena vertical slice after the character and renderer foundations. Its production target is a true top-down modular tileset with shattering expansion walls and floor-only material interaction. The existing arena references and illustrated plates remain directional references and fallbacks, not production tilemaps.

## Next gameplay milestone

Resolve the open items in [[docs/BOUNDED_EXPEDITION_REBUILD#Open decisions for the next discussion]], then approve a minimal prototype slice. The immediate decisions are elemental affinities across attack families, rarity acquisition and promotion, the first three major landmarks, shelter purchasing power, recovery rules, chapter duration, route locking, and the first two biomes/three weather patterns.

The preceding art and old-GDD implementation milestones are paused, not deleted. Resume or replace them only after the rebuild prototype establishes which runtime and content foundations remain useful.
