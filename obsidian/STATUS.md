---
type: project-status
status: arena-foundation-v2-playable
updated: 2026-09-12
engine: Love2D 11.5
tags:
  - status
  - source-of-truth
---

# Project status

## 2026-09-12 — Native health and armor values

Current health and rechargeable armor/shield values now render as native-resolution white PixelCode text with a one-screen-pixel dark shadow. Each label is centered on its actual filled bar width (including caps), with vertical centering and screen-pixel snapping after integer world scaling and letterbox offsets. Zero remains visible at the minimum-fill center; fractional resource values round up consistently with the existing HUD. Sprite bars remain on the internal canvas.

**74 native cases pass** (14 integrity + 10 historical expedition + 50 foundation). New alignment checks cover 0/1/25/50/99/100 values at 720p, 1080p, 1600 × 900 and 1280 × 1024. Native 50% 720p plus 1% and full 1080p captures were inspected: `smoke-resource-values-half.png`, `smoke-resource-values-one.png`, `smoke-resource-values-full.png` (ignored local outputs). See [[docs/HEALTH_ARMOR_HUD]].


## 2026-09-12 — Pixel health and armor HUD

Integrated the owner-supplied `HealthBar.png`, `ArmorBar.png` and `HealthArmorFrame.png` from `game_assets/sprites/UI/`. Bars use nine source slices (6/1/6 pixels across, three 4px rows). For each positive integer percentage, repeat the middle column that many times between intact caps; 0% draws no fill. Fractional positive percentages round up so a living sliver remains visible. The frame overlays the fills at (16,16) on the internal 640 × 360 canvas, after the camera transform. Health uses frame-local (40,16) through (151,27); armor uses (40,36) through (151,47), inclusive. Armor artwork displays the existing rechargeable Ward/Shield resource, not the separate damage-reduction stat. Other UI remains native-resolution. Tooltips are mapped to the new geometry; old bars remain as missing-asset fallback.

**73 native cases pass** (14 integrity + 10 historical expedition + 49 foundation). Pixel regressions cover 0/1/2/50/99/100%, unchanged source caps, widths, transparency and frame-over-fill layering. Full 720p and 1% 1080p captures were inspected; their HUD pixels were verified as exact 2×/3× blocks. See [[docs/HEALTH_ARMOR_HUD]].


## 2026-09-12 — Current arena direction

The owner clarified that the expedition redesign was an idea, not the intended game. Cinderweave currently follows a simple **Brotato-style arena survival and between-wave build loop**, with the implemented simplified Focus/Rune vocabulary. The 36-Rune, seven-Focus, eight-Weaver arena v2 baseline remains current; this clarification does not replace its executable spell rules. Expedition documents and Stage A code are retained only as historical experiments, not a roadmap or a dependency.

All three arenas use their original illustrated backgrounds with the same following 640 × 360 camera over the 1280 × 720 world. The owner clarified that Drowned Archive and Glass Garden must follow like Crucible Foundry. Character and orbiting Focus artwork matches the other arenas' screen size. The test-layout central damage rectangles, doors, consoles and interior collision are removed. Outer arena bounds and the wave loop remain. Old checkpoints cannot restore retired map fixtures. See [[docs/ARENA_SIMPLIFICATION]] for implementation and verification.


**Current verification:** 74 native named cases pass. Foundry, Archive and Garden 720p renders were inspected; see [[docs/TESTING]] and [[docs/ARENA_SIMPLIFICATION]]. All dated entries below preserve earlier checkpoints and do not override the September 12 direction.

## 2026-09-11 - Validation artifact cleanup

Removed 48 untracked validation screenshots/logs, temporary metadata files and one-off capture/export scripts at the owner's request. Native runtime assets, test code, source art, approved mockups and existing tracked/expedition evidence remain. Added scoped ignore rules and replaced links to removed outputs with historical labels. **70 native cases pass** after cleanup; no new log file retained.

## 2026-09-11 - 48px Rune icon set

All 36 gameplay Runes now have generated transparent 48 x 48 pixel icons, integrated into Forge/shared Rune rendering with existing-symbol fallbacks. Source masters, prompts and contact sheet are preserved. [[docs/RUNE_PIXEL_ICONS]] records production and evidence. **70 native cases pass**; full contact sheet and native Forge render inspected. Owner art acceptance remains pending.

## 2026-09-11 - Individual and bulk satchel upgrades

Owner-requested **Upgrade one / U** preserves other copies; **Merge all / G** combines the entire satchel to the maximum possible tiers, capped at IV. Both have previews, controller-accessible buttons and transaction undo. [[docs/SATCHEL_UPGRADES]] supersedes earlier socket-only merging rules. **69 native cases pass**; native single/bulk previews inspected. Physical-controller feel remains pending.

## 2026-09-11 - Focus reserves, swapping and sales

Implemented six equipped plus two reserve Foci, free Forge swaps with complete builds preserved, reserve-aware buying, and Focus sales returning socketed Runes. Initial resale is 50% of purchase price; starters use a fixed base. Delete/Backspace removes socketed Runes. [[docs/FOCUS_STORAGE_AND_SALES]] records current behavior and controls. **66 native cases pass**; 720p/1080p management captures inspected. Physical-controller feel and economy tuning remain owner-playtest work.

## 2026-09-11 - Faster Forge equipping and upgrades

Enter/A equips directly and retains satchel focus; installed Runes upgrade in place using matching satchel copies, including lower-tier pairs. Manual placement jumps to sockets; Home/R3 switches regions. [[docs/FORGE_QUICK_ACTIONS]] records current controls and transaction rules. **62 native cases pass** and the 720p upgrade preview is inspected. Owner feedback accepted clarity while identifying excessive input travel; revised interaction feel still needs owner/physical-controller playtesting.

## 2026-09-11 - Prepare the Crucible aligned with Forge

Native setup now uses quiet portrait cards, PixelCode, aligned selectors and polished local tooltips. Dropdowns have exclusive input priority, per-option hover/focus descriptions and full Blueprint paging. **59 native cases pass**; setup and popup captures inspected at 720p/1080p. [[docs/SETUP_COMPOSITION_IMPLEMENTATION]] records controls and evidence. Physical-controller feel and owner review remain pending.

## 2026-09-11 - Approved Forge composition implemented

Native Build/Shop views, horizontal tiered sockets, compact inventory, Rune/payload inspector, merge comparisons and spatial navigation are integrated. [[docs/FORGE_COMPOSITION_IMPLEMENTATION]] is the current Forge reference. **55 native cases pass**; native 720p/1080p payload, Shop, merge and twelve-slot renders inspected. Owner approved the mockups and implementation; fresh native playtest and physical-controller feel remain unverified. Earlier mockup-only entries below are historical.

## 2026-09-10 - Forge composition mockups ready

[[docs/FORGE_COMPOSITION_MOCKUPS]] contains four review states at 720p/1080p: Build, twelve-slot nested payload, socket merge, and Shop. PixelCode and existing Focus art are reused. Mockup render/navigation checks pass; native harness rerun passes 50 cases. No game source changed. Owner review and runtime integration remain pending; this supersedes the earlier “mockups next” queue below.

## 2026-09-10 - Forge visual research; redesign pending

The owner rejected the Forge's appearance after the sprite/font passes. [[docs/FORGE_UI_REFERENCE_RESEARCH]] compares visually inspected Noita, Brotato and Vampire Survivors screens with the current Forge. Next: composition mockups before further UI implementation. PixelCode, socket-only merging, tiers and payload access remain requirements. Research only; existing runtime and previous test evidence unchanged. Render correctness does not imply visual acceptance.

## 2026-09-10 - PixelCode font

PixelCode regular and bold are now bundled from the installed system fonts and used across the UI. Forge copy was shortened for its monospace metrics. 50 native cases pass; PixelCode Forge captures inspected. See [[docs/ART_ASSET_PIPELINE]].

## Latest - Sprite-based Forge skin

The Forge now uses an actual generated brass/iron nine-slice atlas for panels, buttons, sockets and selected states. Merge and payload interactions are preserved. **50 native cases pass**; 720p/1080p captures inspected. Asset, prompt and renderer details: [[docs/FORGE_SPRITE_SKIN]].


## Latest - Forge workbench redesign

Socket-only merging, visible Tier I-IV labels/pips, merge-target highlights, before/after placement preview and connected payload cards are implemented. The owner reported gameplay playtesting satisfactory; the redesigned Forge needs fresh usability feedback. **49 native cases pass**; 720p installed and 1080p merge renders inspected. Current behavior: [[docs/FORGE_WORKBENCH]]. Earlier 47-case/44-case records below preserve prior milestones.


## Latest maintenance - Shatter crash and pixel UI

Fixed the reported Shatter floating-text crash at its event producer and the central label boundary. Audited recent runtime changes and added actual effect-render regressions for Shatter and all eight starters. Redesigned shared UI surfaces, resource bars and Forge Rune cards for the pixel-art direction. **47 named cases pass**; inspected Forge/combat at 720p and setup at 1080p. Current evidence and limitations: [[docs/PIXEL_UI_AND_RENDER_AUDIT]]. The 44-case record below is the preceding foundation milestone.


## Vault location

The canonical Obsidian vault is `projectroot/obsidian`. Open that directory in Obsidian; the parent project root is reserved for the Love2D runtime and lightweight routing files.

## Current priority - playable arena foundation v2

The user authorized the complete recommended work order. It is implemented: **36 shared Runes, seven Foci, eight revised Weavers**, familiar names, safe basic spells, explicit Field/Dangerous behavior, scoped programs, finite helpers, paid Echo, transactional group editing and updated shop tuning. [[docs/ARENA_FOUNDATION_IMPLEMENTATION]] records selections and outcomes; [[docs/ARENA_SPELL_RULES_V2]] is the current executable language/roster reference.

**Verification:** native harness passes 44 named cases (14 integrity, 10 preserved expedition, 20 foundation), plus built-in assertions. All seven Focus roles have two purpose-built automated comparisons. Forge, setup, combat and Field/helper renders are inspected. Physical-controller testing, the six-person vocabulary study and multi-run balance evaluation remain unrun; this is a playable baseline, not a final balance claim.

New checkpoints use `arena-v2.lua`; historical `run.lua` is preserved without conversion. Profile progression remains shared. Expedition stays shelved. Earlier research and audit quantities below retain historical scope where superseded by v2.

## Shelved expedition experiment

[[docs/EXPEDITION_PROTOTYPE_V0_1|Expedition prototype v0.1]] and [[docs/BOUNDED_EXPEDITION_REBUILD]] are preserved historical plans, not the active queue. Their four-Focus and restricted-formula/rank fixtures do not govern the arena. Stage B–D development is shelved.

**Stage A is now playable alongside the legacy prototype.** Open **Expedition Prototype** from the title (P / gamepad Y). It has three authored sector loops, 180-second field clocks, 15-second evacuation, safe boss introduction, three placeholder wardens, two paused shelters, sector closure, death/results, and a separate versioned checkpoint. The legacy coverage farther below remains useful evidence but does not describe the new expedition's build/content systems.

Stage A uses one automatic placeholder Needle and reused sprites/tiles. Field traversal has no enemy pressure or material hazards yet. Weather is a seeded forecast and timed window only; biome colors and branch markers are visual fixtures. Shops, four-family builds, XP/Aether rewards, landmark effects, and CA/WFC generation are not implemented in the expedition.

**2026-09-09 run-integrity maintenance:** Death and run rewards are idempotent; triggered kills award once; burn/Acid ticks expire; every earned Insight is queued before a Forge/result transition; wave totals count once; Masterwork bonuses survive recompilation. Version-2 checkpoints distinguish Forge saves from start-of-Surge saves and restore RNG, materials, map interaction state, and the saved build/resources. Forge edits, offers, locks, and transactional undo/redo persist. Test Chamber and automated verification no longer write real run/progression data. This fixes the legacy prototype without starting the expedition rebuild.

## Outcome

Cinderweave now runs as a playable Love2D game under an accepted staged pixel-art production direction. Every final asset family will be converted to pixel art piece by piece using [[docs/PIXEL_ART_PRODUCTION_STANDARD]]. The first converted family is complete: all ten Foci load from one nearest-filtered 64 px base strip and ten named six-frame cast strips. Successful casts play once from frame 1 through 6; Beam holds frame 6 for its full persistent visual. The orbiting sprite and HUD icon share the live frame, while orbital placement and local rotation transform the entire square frame without altering its pixel clusters. Weavers, enemies, bosses, worlds, UI textures, and effects retain the preceding illustrated pass only until their individual conversions pass integration. The full setup, combat, Insight, Forge, economy, field-reaction, boss, result, Codex, settings, and Test Chamber loops remain playable.

## Milestone

**Arena foundation v2 implemented and verified at prototype scope.** See the current reference above. Expedition Stage A retains its prior skeleton evidence. Art production and human balance validation remain separate work.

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
- All seven current Focus roles listed by the runtime are wired and described without chassis/compiler terminology. Runtime-facing Weaver and Masterwork copy reports only executable behavior.

## Content counts in executable

| Content | Current | GDD 1.0 target | Status |
|---|---:|---:|---|
| Weavers | 8 | 8 | Complete count |
| Active Foci | 7 | 10 historical | Selected v2 lineup; three historical entries held |
| Active Runes | 36 | 72 historical | Selected v2 pool plus free End Group marker |
| Principles | 6 | 24 | Representative breadth |
| Masterworks | 5 | 24 | Representative breadth |
| Arenas | 3 | 3 | Complete count; procedural variants are basic |
| Routine enemies | 12 | 24 | Representative breadth |
| Specialists | 5 | 8 | Representative breadth |
| Elite modifiers | 6 | 6 | Complete count |
| Final bosses | 3 | 3 | Complete identities and prototype behaviors |
| Contracts | 5 | 80–100 | Data and selection present; progression breadth pending |

## Verification

**Stage A PASS — 2026-09-09:** 10 native expedition regression cases plus all 14 legacy run-integrity cases pass. A deterministic movement bot completes the actual three-front timers and auto-shot boss fights in 791.65 simulated active seconds (about 13.2 minutes). Six rendering captures were inspected: title, expedition setup, traversal, boss, shelter, and result. Controller menu callbacks are tested; a physical controller playthrough and human balance/performance studies remain unrun. See [[docs/TESTING]].

Latest automated result: **PASS** on 2026-09-09 through LÖVE 11.5, including 14 focused run-integrity regression cases with isolated in-memory saves. Title and normal-Forge rendering checks also passed on 2026-09-09; this is not a new full-run balance or dense-world visual pass.

Latest Focus render smoke test: **PASS** on 2026-08-04 for the combat orbit and HUD. The earlier title, settings, setup, Forge, tooltip, VFX, alternate-world, boss, and native-resolution captures remain valid for their unaffected surfaces.

See [[docs/TESTING]].

## Known limitations

- Expedition Continue rolls back to the front-start snapshot or restores the shelter. `expedition.lua` is separate from legacy `run.lua`; terminal results write a non-resumable record. Failed writes block departure/title/normal application quit and expose retry feedback. Abrupt process termination or disk interruption is not crash-safe recovery. Skeleton format has its own version; incompatible saves are rejected instead of migrated.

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

The expedition subset is now answered under delegated authority: `EXP-01`–`EXP-12` in [[open-questions/OPEN_QUESTIONS]]. The historical audit below does not reopen those v0.1 decisions; unrelated production questions retain their existing status.

The first workbook review found 35 entries marked Answered and 72 still Unanswered. Clear answers and explicit `Use project judgment` responses now authorize their documented production work; dependencies and deferrals remain gated. The executable has not yet been changed to match this answer batch, so conflicting prototype values remain fixtures until implemented and verified. See [[open-questions/OPEN_QUESTIONS#Answer audit and implementation readiness — 2026-08-05]]. No supporting attachment files were present at review time.

## Next art milestone
- **2026-08-14 integration note:** The expanded-center Foundry layout now runs through the first executable two-pass world/UI renderer. The generated blueprint remains a transitional composite backdrop; exact modular tile slicing and full room collision consumption remain follow-up work.

Implement the accepted 640 × 360 integer-scaled world boundary without regressing the native-resolution information UI, then convert the eight Weaver identities from `game_assets/sprites/weaverModels-Sheet.png` as one 96 × 96-cell, bottom-center-anchored pixel family. Preserve travel-facing and authored idle, walk, hurt, death, victory, and selection states, and verify setup-card and dense-combat readability before retiring the painted Weaver runtime atlas.

Crucible Foundry is the first arena vertical slice after the character and renderer foundations. Its production target is a true top-down modular tileset with shattering expansion walls and floor-only material interaction. The existing arena references and illustrated plates remain directional references and fallbacks, not production tilemaps.

## Next gameplay milestone

Run the human prediction, Focus preference and balance sessions in [[docs/ARENA_FOUNDATION_IMPLEMENTATION]]. Tune the implemented baseline using measured outcomes. Do not resume the expedition redesign by default. Preserve v2 save isolation and run-integrity tests.
