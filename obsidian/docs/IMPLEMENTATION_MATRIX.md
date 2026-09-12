---
type: implementation-matrix
updated: 2026-09-12
tags:
  - implementation
  - source-of-truth
---

# GDD implementation matrix

## 2026-09-12 — Native health and armor values

Current health and rechargeable armor/shield values now render as native-resolution white PixelCode text with a one-screen-pixel dark shadow. Each label is centered on its actual filled bar width (including caps), with vertical centering and screen-pixel snapping after integer world scaling and letterbox offsets. Zero remains visible at the minimum-fill center; fractional resource values round up consistently with the existing HUD. Sprite bars remain on the internal canvas.

**74 native cases pass** (14 integrity + 10 historical expedition + 50 foundation). New alignment checks cover 0/1/25/50/99/100 values at 720p, 1080p, 1600 × 900 and 1280 × 1024. Native 50% 720p plus 1% and full 1080p captures were inspected: `smoke-resource-values-half.png`, `smoke-resource-values-one.png`, `smoke-resource-values-full.png` (ignored local outputs). See [[docs/HEALTH_ARMOR_HUD]].


## 2026-09-12 — Pixel health and armor HUD

Integrated the owner-supplied `HealthBar.png`, `ArmorBar.png` and `HealthArmorFrame.png` from `game_assets/sprites/UI/`. Bars use nine source slices (6/1/6 pixels across, three 4px rows). For each positive integer percentage, repeat the middle column that many times between intact caps; 0% draws no fill. Fractional positive percentages round up so a living sliver remains visible. The frame overlays the fills at (16,16) on the internal 640 × 360 canvas, after the camera transform. Health uses frame-local (40,16) through (151,27); armor uses (40,36) through (151,47), inclusive. Armor artwork displays the existing rechargeable Ward/Shield resource, not the separate damage-reduction stat. Other UI remains native-resolution. Tooltips are mapped to the new geometry; old bars remain as missing-asset fallback.

**73 native cases pass** (14 integrity + 10 historical expedition + 49 foundation). Pixel regressions cover 0/1/2/50/99/100%, unchanged source caps, widths, transparency and frame-over-fill layering. Full 720p and 1% 1080p captures were inspected; their HUD pixels were verified as exact 2×/3× blocks. See [[docs/HEALTH_ARMOR_HUD]].


## 2026-09-12 — Current arena direction

The owner clarified that the expedition redesign was an idea, not the intended game. Cinderweave currently follows a simple **Brotato-style arena survival and between-wave build loop**, with the implemented simplified Focus/Rune vocabulary. The 36-Rune, seven-Focus, eight-Weaver arena v2 baseline remains current; this clarification does not replace its executable spell rules. Expedition documents and Stage A code are retained only as historical experiments, not a roadmap or a dependency.

All three arenas use their original illustrated backgrounds with the same following 640 × 360 camera over the 1280 × 720 world. The owner clarified that Drowned Archive and Glass Garden must follow like Crucible Foundry. Character and orbiting Focus artwork matches the other arenas' screen size. The test-layout central damage rectangles, doors, consoles and interior collision are removed. Outer arena bounds and the wave loop remain. Old checkpoints cannot restore retired map fixtures. See [[ARENA_SIMPLIFICATION]] for implementation and verification.


**Current verification:** 74 native named cases pass. Foundry, Archive and Garden 720p renders were inspected; see [[docs/TESTING]] and [[docs/ARENA_SIMPLIFICATION]]. All dated entries below preserve earlier checkpoints and do not override the September 12 direction.

## 2026-09-11 - Repository cleanup

Removed 48 untracked validation/tooling outputs; runtime assets and executable tests are preserved. Earlier capture/log labels below record historical verification, not retained files. Native suite rerun after cleanup: **70 cases pass**. New checks should keep concise results in Markdown and use ignored/local output paths.

## 2026-09-11 - Rune pixel icons

[[RUNE_PIXEL_ICONS]] is implemented: 36 transparent 48px PNGs, lazy nearest-filtered loading, Forge/shared card integration and procedural fallback for structural or unavailable icons. **70 cases pass**, including all-Rune dimensions/transparency/render validation. Contact sheet and native 720p Forge inspected; human recognition/visual acceptance pending.

## 2026-09-11 - Satchel upgrades

[[SATCHEL_UPGRADES]] is implemented: individual one-tier upgrades plus explicit bulk pairing to IV across all satchel filters/pages, paginated preview, controller buttons and atomic undo/redo. Equipped and reserve builds remain untouched. **69 cases pass**; native single/bulk renders inspected. This supersedes socket-only merge coverage below.

## 2026-09-11 - Focus storage and sales

[[FOCUS_STORAGE_AND_SALES]] is implemented: six active plus two inactive reserve Foci, complete-build swaps, storage, sales returning Runes, destination-aware purchases, checkpoint preservation and transactional undo/redo. Delete/Backspace removal is integrated. **66 native cases pass**, including reserve inactivity, save restoration, capacity/last-equipped refusal and keyboard/controller handlers. 720p/1080p management renders inspected; human balance/physical-controller testing pending.

## 2026-09-11 - Forge quick actions

[[FORGE_QUICK_ACTIONS]] is implemented: one-action equip with retained satchel focus, direct region jumps and installed-target upgrades with recursive lower-tier satchel donors. Atomic refusal, tier conservation, installed-Rune preservation and one-step undo/redo are covered. **62 native cases pass**; 720p preview inspected. Physical-controller feel remains unverified.

## 2026-09-11 - Native setup composition and dropdowns

[[SETUP_COMPOSITION_IMPLEMENTATION]] is implemented: Forge-aligned setup surfaces, per-option tooltips, dedicated popup hit testing, outside-click consumption, all-Blueprint paging and keyboard/controller selection. **59 native cases pass**; 720p/1080p setup and tooltip captures inspected. Existing gameplay rules unchanged; physical-controller feel not verified.

## 2026-09-11 - Native Forge composition

[[FORGE_COMPOSITION_IMPLEMENTATION]] supersedes the mockup-only and old Forge layout rows: approved composition integrated with real Build/Shop controls, payload paging, tiered socket merges, filtered inventory paging, undo/redo and spatial keyboard/controller navigation. **55 native cases pass**; inspected native 720p/1080p captures. Animated test preview is not implemented; physical-controller and owner validation of the native result remain pending.

## Forge composition review deliverable

Historical deliverable: [[FORGE_COMPOSITION_MOCKUPS]] supplied four browser states and eight exports. The owner subsequently approved them; native integration is recorded above. The 50-case result described that earlier mockup milestone.

## Historical Forge rejection — superseded by approved composition

The owner rejected the current sprite/font composition. [[FORGE_UI_REFERENCE_RESEARCH]] records inspected reference screens and a proposed Build/Shop composition. At that historical checkpoint the mockups and layout were not implemented or accepted; the September 11 entries above record their subsequent approval and implementation. Earlier automated/render checks establish executable coverage, not usability approval.

## 2026-09-10 - PixelCode font

PixelCode typography is integrated across game UI, using regular 12/14 and bold 20/40 sizes with mono hinting and density-aware loading. 50 native cases pass; Forge rendering checked at 720p and 1080p.

## Forge sprite skin

[[FORGE_SPRITE_SKIN]] is implemented with four atlas styles, nearest-filtered nine-slice rendering and procedural fallback. 50 native cases pass, including corner-pixel preservation across widths. Inspected Forge at 720p and 1080p; existing slot/merge controls retain their geometry.


## Forge workbench coverage

[[FORGE_WORKBENCH]] is implemented: no automatic satchel merging; explicit socket merging with transactional preview/undo; tiers in satchel, sockets, shop and payload; connected paginated payload cards; persistent last-test result and trace. **49 native cases pass**, including two new merge/preview cases. Native 720p/1080p captures inspected. Physical-controller and owner evaluation of this new design remain unrun.


## Latest maintenance coverage

[[PIXEL_UI_AND_RENDER_AUDIT]] supersedes the earlier 44-case verification count: **47 named cases pass**. Reaction labels are guaranteed at floater creation; actual Shatter and sustained eight-starter effect drawing are regression-tested. Shared native UI now has flat square panels/bars, named paginated Rune cards and distinct new Rune symbols. Filtered inventory hit targets are tested. Forge/combat 720p and setup 1080p renders are inspected. Human usability remains unrun.


## Arena foundation v2 - current executable baseline

Selected under the user's complete-work-order delegation. See [[ARENA_SPELL_RULES_V2]] for actual rules and [[ARENA_FOUNDATION_IMPLEMENTATION]] for rationale and evidence.

| Area | Status | Evidence / limits |
|---|---|---|
| Familiar content | Implemented baseline | 36 Runes, seven Foci, eight Weavers; historical IDs/art retained |
| Safe basics and explicit risk | Implemented | Mixed-source fire/acid regressions; Field and Dangerous tests |
| Scoped program compiler/runtime | Implemented | Double Cast, Repeat, Delay, nested events, finite Summon; full-tree costs and bounded scheduling |
| Editor and preview | Implemented | Group copy/move, free End Group, pagination, tree/trace, isolated Test Cast; inspected native Forge render |
| Focus roles | Mechanically verified | Two suitable-program comparisons for each role, with role disabled as control; not win-rate balance |
| Weaver identities | Implemented baseline | All starters compile and work with alternate Focus; targeted personal-rule tests |
| Shop/upgrades | Implemented tuning | Affordable early Bolt, selected shared pool, rank costs, executed Masterwork scaling |
| Saves/integrity | Verified | Separate v2 namespace, old file preservation, start-wave rollback, exact Forge save; 14 integrity tests retained |
| Stress/engine checks | Automated fixture passed | Six active Foci for 20 simulated seconds; global queue/helper/Field/projectile limits, death cleanup |
| Human validation | Unrun | Six-person naming/prediction study, physical-controller editing and multi-run balance |

**2026-09-10 verification:** native harness passes 44 named cases (14 integrity + 10 expedition + 20 foundation) and built-in assertions. Inspected v2 Forge/setup/combat screenshots are in [[TESTING]]. The older production table below is historical breadth; this v2 table controls current spell/content claims. Expedition Stage A remains preserved and shelved.

Legend:

- ✅ Playable: executable end-to-end behavior exists.
- 🟡 Representative: the system exists with prototype breadth or simplified content.
- 📋 Production target: documented but not production-complete.
- ⏸ Discussion-gated: no final implementation decision until user discussion.

## Shelved expedition v0.1 — historical Stage A coverage

| Stage | Status | Deliverable | Exit evidence required |
|---|---|---|---|
| Contract and research | ✅ docs only | Versioned scope; `EXP-01`–`EXP-12`; first-party comparison | Documentation/link consistency checked; no gameplay validation implied |
| A — Run skeleton | ✅ Playable skeleton | `src/expedition.lua`, `src/expedition_map.lua`, `src/expedition_view.lua`, `Data.expedition`; separate entry/save; three clocks, placeholder bosses, shelters/results | 10 native cases pass, including an actual timed full run; six inspected renders. No full-content/human balance claim |
| B — Build and pressure | ⏸ Shelved; not started | Four chassis, ranks/rarities, five roles, XP/Aether, shops/recovery | Budget arithmetic, deterministic transactions, complete controller navigation |
| C — Environment and opportunities | ⏸ Shelved; not started | Two biomes, three weather patterns, six reactions, 3 major/8 minor sites | Reachability in each weather/site state; bounded reactions and once-only rewards |
| D — Prototype validation | ⏸ Shelved; not started | Seed corpus and local human playtests | Seeds 0–99; all weather orders; three testers/two runs each; measured route/build outcomes |
| Later procedural terrain | 📋 Outside v0.1 | Graph → climate → CA → repair → WFC | Revisit only after stage D; retain deterministic fallback and connectivity requirements |

Detailed fixtures and acceptance: [[EXPEDITION_PROTOTYPE_V0_1]]. Research: [[EXPEDITION_REFERENCE_RESEARCH]]. Stage A has dedicated test evidence in [[TESTING]]; legacy integrity tests alone do not prove rebuild coverage. Stage A does not implement the four-family build economy or material weather effects.

## Arena executable coverage and historical production targets

| GDD area | Status | Executable evidence | Next work |
|---|---|---|---|
| High concept and player promise | ✅ | Six self-casting Foci, Forge, field reactions, run ledger | Tune authorship metrics |
| Pillars and anti-pillars | ✅ | Auto-cast, movement, bounded grid, deterministic parser, art-independent simulation | Enforce through playtests |
| Setting and tone | 🟡 | Illustrated occult-industrial workshop and three arena plates, arena-specific color/material identities, Codex language | Recovered Memory content and animated set dressing |
| Product/session definition | ✅ | PC Love2D, 12 Surges, controller combat | Full handheld UX pass |
| Core loop | ✅ | Setup → Combat → queued Insights → Forge → Result; terminal death/reward guards and once-only wave accounting | Balance cadence; full-run testing |
| Run pacing | ✅ | Canonical durations and ring expansion | Real-player duration study |
| Controls/camera | ✅ | Movement, optional bias, fixed arena framing, travel-driven sprite facing, and capped world-only camera impulse with a 0–100% control | Controller-only Forge |
| Player model | ✅ | Vitality, Ward, stats, armor, recovery | Evasion and every soft cap |
| Six-Focus arsenal | ✅ | Independent illustrated Foci, Mana, Heat, targeting, ten wired Focus passives, plain role/passive/pairing help | Full-run identity and cadence tuning |
| Rune formula grammar | ✅ | Left-to-right Attack/Effect/Modifier/Trigger/Support language, same-hit conditions, ordered triggered effects, explicit capped Chain targets, execution summaries, socket cue/bracket, and pre-commit compilation | Multiple independent Trigger branches and complete 72-Rune set |
| Mana/Heat/Overload | ✅ | Independent pools, exact cost/limit/cooling help, deterministic Overload warning/effect | Focus-specific production VFX |
| Masterworks | 🟡 | Eligibility and Seal spending; prototype damage/Strain modifiers survive recompilation, checkpoints, and wave changes; repeated evolution is rejected | Authored unique behavior code and legacy 24-recipe breadth |
| Field alchemy | ✅ | Active grid, canonical reactions, painted irregular material decals, authored hostile/warning marks, and armed-hazard timing | Active chunk optimization and authored seams |
| Readability contract | ✅ | Current native-resolution output, illustrated subjects/worlds, painted player/elite/status/hazard markers, fixed HUD, independently reducible player effects/shake/flashes, thin secondary telegraph boundaries, and fallbacks | Preserve these guarantees while migrating the world to the accepted 640 × 360 integer-scaled target |
| Aether and Insights | ✅ | XP + bank, partial conversion, one queued choice per earned level; all pending Insights resolve before wave exit | Banish UI and more choice types |
| Forge economy | ✅ | Four offers, exact visible Rune/Focus costs, inspectable weighting, Blueprint, current-visit locks, rerolls, prices, purchase destinations, installed-match directions, 50%-base-value Satchel sales, and bank-aware undo/redo | Full pity analytics and shop-offer salvage action |
| Weavers | ✅ | Eight selectable starters; setup cards state each currently executable modifier and identify unwired identity rules | Finish every authored rule edge case and challenges |
| Arenas | 🟡 | Three illustrated runtime plates, exact material-seed recipes, code-driven edge ambience, bounds, and shared boss primitives; Crucible Foundry is selected as the first pixel vertical slice | Keep the restored original Foundry plate and open interior; modular sectors, wall transitions and added test machinery are outside the current simplicity scope |
| Catalyst Wells | 📋 | Data/UX concept documented | Implement after movement-objective question is discussed |
| Routine enemies | 🟡 | Twelve painted identities and behaviors; chargers and ranged acid attackers expose visible/audio windups and distinct attack art | Convert the current twelve to 48 × 48 pixel cells after the Weaver family, then reach 24 and improve material tactics |
| Specialists/counters | 🟡 | Five adaptive specialists with distinct illustrated silhouettes and segmented elite/specialist aura language | Reach eight and validate non-immunity rule |
| Elite modifiers | ✅ | Six modifiers represented | Better modifier silhouettes |
| Bosses | 🟡 | Three illustrated bosses, phase-change eruption, persistent phase aura, distinct slam/beam/charge art, toothed/striped telegraphs, capped camera impulse, and boss music layer | Convert bosses to the 128 × 128 pixel contract and add full bespoke phase kits, state frames, and mini-boss variants |
| Enemy director | ✅ | Budgeted density, pools, specialists, spawn fairness basics, lower active-pressure curve, and 150 enemy-projectile cap | Full-run pressure and spawn-rate tuning |
| Build archetypes | ✅ | Ember burn, Frost control, capped Storm conduction, Acid damage-over-time, Brine setup, Force shatter, and deterministic Formula examples | Automated full-wave DPS/archetype runs |
| Persistent progression | 🟡 | Profile, Ember Thread, Codex, settings | Unlock spending grid and cosmetic records |
| Contracts | 🟡 | Five selectable definitions | Wire completion; expand to 80–100 |
| Temper | ✅ | Six selectable tiers with scaling and economy effect | Implement every tier’s authored rule exactly |
| Standard/Daily/Endless/Custom/Test | 🟡 | All entry points or loops represented | Scoring, full Custom editor, Daily version segmentation |
| Onboarding | 🟡 | Field manual, starter loadouts, in-game grammar, and in-Forge quick/trigger formula recipes | Guided first-launch playable lesson |
| Forge UX | ✅ | Textured panels/buttons, illustrated Focus identities, A/E/M/T/S filters, distinct Rune icons, drag/click installation, in-place same-rank socket merging, legal-socket highlighting, exact left-to-right result preview, Trigger brackets, plain Focus help, stat cards, Test Chamber, undo/redo, and concrete Market outcomes | Complete controller focus graph and controller-triggered help |
| Combat HUD | ✅ | Textured Vitality/Ward, timer, XP, Aether, six pixel Focus states sharing live cast frames with the orbit, boss bar, fixed screen-space presentation, and exact resource explanations | More conditional alerts |
| Accessibility | 🟡 | Player-effect opacity, 0–100% screen shake and combat flashes, simulation speed, enemy assists, reaction arming time, separate Master/Music/SFX controls, mid-run settings access, and native-resolution rendering | Material-pattern toggle, outline controls, complete remapping UI |
| Art direction | 🟡 | Pixel art is the accepted final direction under [[docs/PIXEL_ART_PRODUCTION_STANDARD]]; ten nearest-filtered 64 px Focus bases plus ten six-frame cast strips are integrated; all other runtime families remain transitional illustrated assets with fallbacks | Convert Weavers next, then replace remaining families piece by piece; add the 32 × 32 Focus combat LOD and verify each family before retiring its fallback |
| Audio direction | 🟡 | Arena-aware four-layer synthesized score, state/boss mixing, separate mix controls, and eighteen prioritized/cooldown-limited cues including charge, enemy attack, and boss slam | Replace synthesis with mastered production recordings and spatial cues |
| Balance framework | 🟡 | Explicit projectile ranges/caps, reduced active-enemy curve, non-Storm damage floors, capped conduction, status damage, difficulty settings | Automated full-wave DPS/archetype runs and human midgame comparisons |
| Content scope | 🟡 | Counts tracked in [[STATUS]] | Expand after system decisions stabilize |
| Technical targets | 🟡 | Variable-step arena update (fixed-step expedition experiment), explicit 420-enemy/720-player-projectile/150-enemy-projectile caps, distance expiry, clustered pickup rendering, grid, pooling-friendly tables, native framebuffer rendering, an executable expanded Foundry 1280 × 720 world contract, a 640 × 360 nearest-filtered internal world canvas, integer window scaling, and a separate native-resolution UI pass | Keep the simple illustrated arena and existing following camera; measure profiler budgets before considering further architecture changes |
| Save/replay | 🟡 | Version-2 Forge/start-of-Surge checkpoints with RNG/material/map state; Forge edits/offers retained; legacy untagged saves restart the recorded Surge; test saves isolated in memory | Exact-frame replay, crash-safe writes, comprehensive schema migrations |
| Production plan | ✅ docs | GDD milestones and acceptance gates | Use this matrix for exits |
| Playtest criteria | 📋 | Criteria documented | Instrument test harness and recruit testers |
| Telemetry/privacy | 📋 | Policy documented | Opt-in UI and anonymous event schema |
| Risks/acceptance | ✅ docs | GDD plus runtime tests | Maintain gates |
| Post-launch co-op/mods | 📋 | Explicitly off 1.0 critical path | Separate prototypes later |
| Open questions | ⏸ Legacy production scope | Historical August audit recorded 35 Answered and 72 Unanswered; EXP-01–EXP-12 now resolve the v0.1 subset under delegated authority | Use the prototype contract for that slice; preserve unrelated dependent/deferred questions |
