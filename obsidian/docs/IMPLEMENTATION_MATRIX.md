---
type: implementation-matrix
updated: 2026-08-01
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
| Pillars and anti-pillars | ✅ | Auto-cast, movement, bounded grid, deterministic parser, no sprites | Enforce through playtests |
| Setting and tone | 🟡 | Names, arena identities, Codex language, color direction | Recovered Memory content |
| Product/session definition | ✅ | PC Love2D, 12 Surges, controller combat | Full handheld UX pass |
| Core loop | ✅ | Setup → Combat → Insight → Forge → Result | Balance cadence |
| Run pacing | ✅ | Canonical durations and ring expansion | Real-player duration study |
| Controls/camera | ✅ | Movement, optional bias, fixed arena framing | Controller-only Forge |
| Player model | ✅ | Vitality, Ward, stats, armor, recovery | Evasion and every soft cap |
| Six-Focus arsenal | ✅ | Independent chassis, mana, strain, targeting | More visible chassis quirks |
| Rune formula grammar | ✅ | Prefix aggregation, trigger payloads, conditions, utilities | Multi-payload graph depth and complete 72-Rune set |
| Mana/Strain/Overload | ✅ | Independent pools, deterministic Overload telegraph/effect | Chassis-specific production VFX |
| Masterworks | 🟡 | Eligibility, Seals, evolution action, Codex | 24 recipes and unique behavior code |
| Field alchemy | ✅ | Active grid and canonical reactions | Active chunk optimization and authored seams |
| Readability contract | ✅ | Color/shape priority, telegraphs, opacity setting | Screenshot classification study |
| Aether and Insights | ✅ | XP + bank, partial conversion, three choices | Banish UI and more choice types |
| Forge economy | ✅ | Four offers, weighting, Blueprint, locks, rerolls, prices | Full pity analytics and salvage action |
| Weavers | ✅ | Eight selectable rule packages | Finish every rule edge case and challenges |
| Arenas | 🟡 | Three visual/material identities and bounds | Full unique events and geometry variants |
| Catalyst Wells | 📋 | Data/UX concept documented | Implement after movement-objective question is discussed |
| Routine enemies | 🟡 | Twelve identities and behaviors | Reach 24 and improve material tactics |
| Specialists/counters | 🟡 | Five adaptive specialists | Reach eight and validate non-immunity rule |
| Elite modifiers | ✅ | Six modifiers represented | Better modifier silhouettes |
| Bosses | 🟡 | Three bosses, phase changes, telegraphed primitives | Full bespoke phase kits and mini-boss variants |
| Enemy director | ✅ | Budgeted density, pools, specialists, spawn fairness basics | Separate projectile/material/readability budgets |
| Build archetypes | ✅ | Formula grammar supports listed damage/control families | Formal archetype test suite |
| Persistent progression | 🟡 | Profile, Ember Thread, Codex, settings | Unlock spending grid and cosmetic records |
| Contracts | 🟡 | Five selectable definitions | Wire completion; expand to 80–100 |
| Temper | ✅ | Six selectable tiers with scaling and economy effect | Implement every tier’s authored rule exactly |
| Standard/Daily/Endless/Custom/Test | 🟡 | All entry points or loops represented | Scoring, full Custom editor, Daily version segmentation |
| Onboarding | 🟡 | Field manual, starter loadouts, in-game grammar | Guided first-launch playable lesson |
| Forge UX | ✅ | Mouse editing, preview, test chamber, undo/redo | Complete controller focus graph |
| Combat HUD | ✅ | Health, Ward, timer, XP, Aether, six Focus states, boss bar | More conditional alerts |
| Accessibility | 🟡 | Effect opacity, speed, shake, UI scale, enemy assists, arming time | Patterns, flash toggles, complete remapping UI |
| Art direction | ✅ | Procedural shapes and canonical palette | Sprites remain explicitly unauthorized |
| Audio direction | 🟡 | Procedural prioritized cues | Layered score and full mix hierarchy |
| Balance framework | 🟡 | Caps, scaling, difficulty, target data in GDD | Automated DPS/archetype runs |
| Content scope | 🟡 | Counts tracked in [[STATUS]] | Expand after system decisions stabilize |
| Technical targets | 🟡 | Fixed update, caps, grid, pooling-friendly tables | Profiler budgets, ECS/pooling, replay streams |
| Save/replay | 🟡 | Profile and Forge run snapshot | Deterministic replay and migrations |
| Production plan | ✅ docs | GDD milestones and acceptance gates | Use this matrix for exits |
| Playtest criteria | 📋 | Criteria documented | Instrument test harness and recruit testers |
| Telemetry/privacy | 📋 | Policy documented | Opt-in UI and anonymous event schema |
| Risks/acceptance | ✅ docs | GDD plus runtime tests | Maintain gates |
| Post-launch co-op/mods | 📋 | Explicitly off 1.0 critical path | Separate prototypes later |
| Open questions | ⏸ | [[docs/OPEN_QUESTIONS]] | User discussion required |

