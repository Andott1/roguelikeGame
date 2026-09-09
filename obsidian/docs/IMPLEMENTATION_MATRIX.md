---
type: implementation-matrix
updated: 2026-09-09
tags:
  - implementation
  - source-of-truth
---

# GDD implementation matrix

> [!IMPORTANT]
> Gameplay rebuild planning is active. This matrix records the legacy executable's verified coverage; it is not the implementation queue where it conflicts with [[docs/BOUNDED_EXPEDITION_REBUILD]]. Add a dedicated rebuild slice only after that document's prototype contract is accepted.

**2026-09-09 maintenance verification:** The LÖVE harness and 14 run-integrity regressions pass. This maintenance changes the legacy runtime only; no rebuild slice is claimed.

Legend:

- ✅ Playable: executable end-to-end behavior exists.
- 🟡 Representative: the system exists with prototype breadth or simplified content.
- 📋 Production target: documented but not production-complete.
- ⏸ Discussion-gated: no final implementation decision until user discussion.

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
| Arenas | 🟡 | Three illustrated runtime plates, exact material-seed recipes, code-driven edge ambience, bounds, and shared boss primitives; Crucible Foundry is selected as the first pixel vertical slice | Replace Foundry with a true top-down modular kit, nested expansion sectors, shattering wall transitions, and floor-only material interaction; retain the painted plate until verified |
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
| Technical targets | 🟡 | Fixed update, explicit 420-enemy/720-player-projectile/150-enemy-projectile caps, distance expiry, clustered pickup rendering, grid, pooling-friendly tables, native framebuffer rendering, an executable expanded Foundry 1280 × 720 world contract, a 640 × 360 nearest-filtered internal world canvas, integer window scaling, and a separate native-resolution UI pass | Replace the composite Foundry backdrop with exact modular tile slicing and collision consumption, implement the true 640 × 360 integer-scaled world with a separate native-resolution UI, then complete profiler budgets, ECS/pooling, and replay streams |
| Save/replay | 🟡 | Version-2 Forge/start-of-Surge checkpoints with RNG/material/map state; Forge edits/offers retained; legacy untagged saves restart the recorded Surge; test saves isolated in memory | Exact-frame replay, crash-safe writes, comprehensive schema migrations |
| Production plan | ✅ docs | GDD milestones and acceptance gates | Use this matrix for exits |
| Playtest criteria | 📋 | Criteria documented | Instrument test harness and recruit testers |
| Telemetry/privacy | 📋 | Policy documented | Opt-in UI and anonymous event schema |
| Risks/acceptance | ✅ docs | GDD plus runtime tests | Maintain gates |
| Post-launch co-op/mods | 📋 | Explicitly off 1.0 critical path | Separate prototypes later |
| Open questions | ⏸ | The canonical workbook contains 35 Answered and 72 Unanswered entries plus a dated readiness audit; no attachments were present at review | Propagate complete answers and delegated project-judgment decisions; keep dependent, deferred, and unanswered entries discussion-gated |
