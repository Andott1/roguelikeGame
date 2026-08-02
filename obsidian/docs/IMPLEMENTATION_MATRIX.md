---
type: implementation-matrix
updated: 2026-08-02
tags:
  - implementation
  - source-of-truth
---

# GDD implementation matrix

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
| Core loop | ✅ | Setup → Combat → Insight → Forge → Result | Balance cadence |
| Run pacing | ✅ | Canonical durations and ring expansion | Real-player duration study |
| Controls/camera | ✅ | Movement, optional bias, fixed arena framing, travel-driven sprite facing, and capped world-only camera impulse with a 0–100% control | Controller-only Forge |
| Player model | ✅ | Vitality, Ward, stats, armor, recovery | Evasion and every soft cap |
| Six-Focus arsenal | ✅ | Independent chassis, illustrated Focus devices, mana, strain, targeting, exact runtime-rule help with unwired authored quirks identified | Implement the remaining authored chassis quirks |
| Rune formula grammar | ✅ | Prefix aggregation, trigger payloads, conditions, utilities, class-coded symbols, ordered socket cue, payload bracket, quick recipes, and pre-commit placement compilation | Multi-payload graph depth and complete 72-Rune set |
| Mana/Strain/Overload | ✅ | Independent pools, deterministic Overload telegraph/effect | Chassis-specific production VFX |
| Masterworks | 🟡 | Eligibility, Seals, prototype damage/Strain evolution action, Codex with current-versus-authored behavior labels | Persistent unique behavior code and 24 recipes |
| Field alchemy | ✅ | Active grid, canonical reactions, animated fire/acid/water/brine/ice/steam reads, armed-hazard countdown, and enemy-ownership boundary contour | Active chunk optimization and authored seams |
| Readability contract | ✅ | Native-resolution output, illustrated subjects/worlds, textured UI, persistent color/shape priority, striped/toothed telegraphs, fixed HUD, independently reducible player effects/shake/flashes, and fallbacks | Screenshot classification study |
| Aether and Insights | ✅ | XP + bank, partial conversion, three choices with exact current-to-new outcomes | Banish UI and more choice types |
| Forge economy | ✅ | Four offers, exact visible Rune/Focus costs, inspectable weighting, Blueprint, current-visit locks, rerolls, prices, purchase destinations, and post-purchase bank values | Full pity analytics and salvage action |
| Weavers | ✅ | Eight selectable starters; setup cards state each currently executable modifier and identify unwired identity rules | Finish every authored rule edge case and challenges |
| Arenas | 🟡 | Three illustrated world plates, exact material-seed recipes, code-driven edge ambience, bounds, and shared boss primitives | Full unique events, animated set dressing, and geometry variants |
| Catalyst Wells | 📋 | Data/UX concept documented | Implement after movement-objective question is discussed |
| Routine enemies | 🟡 | Twelve identities and behaviors; chargers and ranged acid attackers expose visible/audio windups and distinct attack art | Reach 24 and improve material tactics |
| Specialists/counters | 🟡 | Five adaptive specialists with distinct illustrated silhouettes and segmented elite/specialist aura language | Reach eight and validate non-immunity rule |
| Elite modifiers | ✅ | Six modifiers represented | Better modifier silhouettes |
| Bosses | 🟡 | Three illustrated bosses, phase-change eruption, persistent phase aura, distinct slam/beam/charge art, toothed/striped telegraphs, capped camera impulse, and boss music layer | Full bespoke phase kits, state frames, and mini-boss variants |
| Enemy director | ✅ | Budgeted density, pools, specialists, spawn fairness basics | Separate projectile/material/readability budgets |
| Build archetypes | ✅ | Formula grammar supports listed damage/control families | Formal archetype test suite |
| Persistent progression | 🟡 | Profile, Ember Thread, Codex, settings | Unlock spending grid and cosmetic records |
| Contracts | 🟡 | Five selectable definitions | Wire completion; expand to 80–100 |
| Temper | ✅ | Six selectable tiers with scaling and economy effect | Implement every tier’s authored rule exactly |
| Standard/Daily/Endless/Custom/Test | 🟡 | All entry points or loops represented | Scoring, full Custom editor, Daily version segmentation |
| Onboarding | 🟡 | Field manual, starter loadouts, in-game grammar, and in-Forge quick/trigger formula recipes | Guided first-launch playable lesson |
| Forge UX | ✅ | Textured panels/buttons, illustrated Focus identities, compact class filters, distinct Rune icon vocabulary, row-scoped socket editing for every acquired Focus, legal-next-socket highlighting, compatibility/result preview, payload brackets, stat cards, mouse editing, test chamber, undo/redo, and short offer-outcome help | Complete controller focus graph and controller-triggered help |
| Combat HUD | ✅ | Textured Vitality/Ward, timer, XP, Aether, six illustrated Focus states, boss bar, fixed screen-space presentation under camera impulse, and exact resource explanations | More conditional alerts |
| Accessibility | 🟡 | Player-effect opacity, 0–100% screen shake and combat flashes, simulation speed, enemy assists, reaction arming time, separate Master/Music/SFX controls, mid-run settings access, and native-resolution rendering | Material-pattern toggle, outline controls, complete remapping UI |
| Art direction | 🟡 | Original chunky static cutouts for all current actors/Foci; three arena plates, workshop/UI textures, twenty-four additive effects; animated material surfaces, auras, windups, hits, boss attacks, deformation, and travel-facing; procedural fallbacks | Add authored state-change frames only where deformation is insufficient; animate/destruct world set dressing |
| Audio direction | 🟡 | Arena-aware four-layer synthesized score, state/boss mixing, separate mix controls, and eighteen prioritized/cooldown-limited cues including charge, enemy attack, and boss slam | Replace synthesis with mastered production recordings and spatial cues |
| Balance framework | 🟡 | Caps, scaling, difficulty, target data in GDD | Automated DPS/archetype runs |
| Content scope | 🟡 | Counts tracked in [[STATUS]] | Expand after system decisions stabilize |
| Technical targets | 🟡 | Fixed update, caps, grid, pooling-friendly tables, virtual-coordinate layout rendered directly at native framebuffer resolution | Profiler budgets, ECS/pooling, replay streams |
| Save/replay | 🟡 | Profile and Forge run snapshot | Deterministic replay and migrations |
| Production plan | ✅ docs | GDD milestones and acceptance gates | Use this matrix for exits |
| Playtest criteria | 📋 | Criteria documented | Instrument test harness and recruit testers |
| Telemetry/privacy | 📋 | Policy documented | Opt-in UI and anonymous event schema |
| Risks/acceptance | ✅ docs | GDD plus runtime tests | Maintain gates |
| Post-launch co-op/mods | 📋 | Explicitly off 1.0 critical path | Separate prototypes later |
| Open questions | ⏸ | [[docs/OPEN_QUESTIONS]] | User discussion required |
