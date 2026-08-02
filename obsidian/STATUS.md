---
type: project-status
status: combat-feedback-polish-prototype
updated: 2026-08-02
engine: Love2D 11.5
tags:
  - status
  - source-of-truth
---

# Project status

## Vault location

The canonical Obsidian vault is `projectroot/obsidian`. Open that directory in Obsidian; the parent project root is reserved for the Love2D runtime and lightweight routing files.

## Outcome

Cinderweave now runs as a playable illustrated Love2D game. A player can configure a run, survive escalating Surges, collect dual-purpose Aether, choose Insights, edit formulas in the Forge, buy and lock offers, trigger material reactions, fight bosses, complete or lose a run, inspect the result ledger, use the Codex, adjust presentation/audio settings before or during a run, and enter the unrestricted Test Chamber. The runtime art covers all current Weavers, routine enemies, Foci, specialists, bosses, arenas, the workshop backdrop, textured UI surfaces, and twenty-four additive effects. Materials now have type-specific animated surfaces and ownership contours; casts, impacts, enemy windups, projectiles, elite auras, boss attacks, phase changes, Ward breaks, and damage have distinct feedback. Locomotion and hit response still come from code-driven deformation, while arena-specific synthesized music and an eighteen-cue sound bank provide the current audio layer.

## Milestone

**Combat-feedback and readable-spectacle playable systems prototype** — end-to-end and runtime-verified, but not yet content-complete against the GDD’s 1.0 quantity targets.

## Verified executable coverage

- Love2D 11.5 startup and update loop.
- Four top-level run modes exposed: Standard, Daily, Endless, Custom.
- Eight selectable Weavers.
- Three selectable arenas and final boss identities.
- Temper 0–5.
- Twelve-Surge schedule and ring expansion.
- Automatic six-Focus combat with optional aim bias.
- Deterministic Rune compilation, trigger payloads, independent mana, Strain, and Overload.
- Forge inventory/socket editing across every acquired Focus, shop, locks, rerolls, undo/redo, preview, and Masterwork eligibility.
- Compact Forge visual grammar with F/E/V/L/U class filters and badges, distinct mechanic symbols, ordered next-socket guidance, trigger-payload brackets, short formula recipes, and a pre-commit result preview.
- Coarse material grid with water, oil, brine, acid, resin, metal dust, ice, steam, and fire.
- Canonical freeze, ignition, conduction, corrosion, steam, rime, and shatter behavior.
- Routine enemies, specialist counters, elite modifiers, mini-boss/Guardian/final-boss cadence.
- Aether collection, partial end-Surge conversion, Insight choices, Principles, Seals, and run ledger.
- Profile/run persistence API, Codex, Test Chamber, accessibility settings, separate Master/Music/SFX controls, an arena-aware layered synthesized score, and eighteen prioritized/cooldown-limited procedural cues.
- Runtime asset loader with eight Weaver portraits/sprites, twelve routine enemies, ten Focus devices, five specialists, three bosses, three arena plates, a workshop backdrop, a repeatable hammered-iron UI surface, twenty-four effects, independent sprite-axis transforms, and safe procedural fallbacks.
- Arena-specific illustrated world plates with animated edge ambience and overlapping type-specific material rendering for water, oil, brine, acid, resin, metal dust, ice, steam, and fire. Enemy-owned material uses a red-orange outer contour instead of recoloring every cell.
- Dedicated combat feedback for Focus charging/casting, routine hits, enemy projectiles and windups, elite auras, boss slams/beams/cones, phase transitions, Ward breaks, and player damage.
- Capped world-only camera trauma and brief combat color washes; independent Screen Shake and Combat Flashes controls can disable either without hiding telegraph geometry. Settings and audio are accessible from pause.
- Hammered-iron panels, inset frames, rivets, accent rails, beveled bars, textured buttons, and illustrated Focus identity throughout setup, combat, the Forge, and the Salvage Market.
- Bottom-anchored idle breathing, movement squash/stretch, directional lean, desynchronized enemy steps, and hit compression without locomotion frame strips.
- Player and routine-enemy cutouts flip from actual horizontal travel and retain their last facing while idle or moving vertically.
- Native-resolution, high-DPI-aware window rendering: virtual coordinates preserve the 1280 × 720 layout while text, shapes, lines, and sprites are rasterized directly at the actual framebuffer resolution.
- Mechanically explicit contextual help across setup, combat HUD, Forge, Salvage Market, Codex, settings, title actions, and Insight choices, including real costs, resource rates, targeting rules, offer weights, and purchase outcomes.
- Runtime-facing Weaver, arena, Focus, and Masterwork copy explicitly identifies what is executable now and labels unwired authored behavior instead of presenting design targets as active rules.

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

Latest automated result: **PASS** on 2026-08-02.

Latest render smoke tests: **PASS** for title, settings, setup, Forge, tooltip, combat, dedicated combat-feedback coverage, alternate-world, boss, and 1920 × 1080 native-resolution states; all ten screenshots were visually inspected.

See [[docs/TESTING]].

## Known limitations

- Content breadth is intentionally below the 1.0 production targets.
- Bosses have distinct arena/material identities and shared prototype attack primitives; full authored phase kits remain production work.
- Several authored Weaver, Focus-chassis, Principle, and Masterwork identity rules remain unwired; runtime help identifies those gaps and reports the active prototype behavior.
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

No answer has been selected for any question in [[docs/OPEN_QUESTIONS]]. Existing prototype values are provisional test fixtures, not decisions.

## Next implementation milestone

After the open questions are discussed:

1. Record the chosen answers in [[docs/DECISION_LOG]].
2. Update the relevant GDD sections.
3. Convert provisional fixtures into intentional production rules.
4. Expand content toward the 1.0 counts while retaining automated graph and performance tests.
