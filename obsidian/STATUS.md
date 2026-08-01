---
type: project-status
status: playable-systems-prototype
updated: 2026-08-01
engine: Love2D 11.5
tags:
  - status
  - source-of-truth
---

# Project status

## Vault location

The canonical Obsidian vault is `projectroot/obsidian`. Open that directory in Obsidian; the parent project root is reserved for the Love2D runtime and lightweight routing files.

## Outcome

Cinderweave now runs as a playable Love2D game using only primitive geometry and color. A player can configure a run, survive escalating Surges, collect dual-purpose Aether, choose Insights, edit formulas in the Forge, buy and lock offers, trigger material reactions, fight bosses, complete or lose a run, inspect the result ledger, use the Codex, adjust assists, and enter the unrestricted Test Chamber.

## Milestone

**Playable systems prototype** — end-to-end and runtime-verified, but not yet content-complete against the GDD’s 1.0 quantity targets.

## Verified executable coverage

- Love2D 11.5 startup and update loop.
- Four top-level run modes exposed: Standard, Daily, Endless, Custom.
- Eight selectable Weavers.
- Three selectable arenas and final boss identities.
- Temper 0–5.
- Twelve-Surge schedule and ring expansion.
- Automatic six-Focus combat with optional aim bias.
- Deterministic Rune compilation, trigger payloads, independent mana, Strain, and Overload.
- Forge inventory/socket editing, shop, locks, rerolls, undo/redo, preview, and Masterwork eligibility.
- Coarse material grid with water, oil, brine, acid, resin, metal dust, ice, steam, and fire.
- Canonical freeze, ignition, conduction, corrosion, steam, rime, and shatter behavior.
- Routine enemies, specialist counters, elite modifiers, mini-boss/Guardian/final-boss cadence.
- Aether collection, partial end-Surge conversion, Insight choices, Principles, Seals, and run ledger.
- Profile/run persistence API, Codex, Test Chamber, accessibility settings, procedural audio cues.
- No sprite assets are loaded or required.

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

Latest automated result: **PASS** on 2026-08-01.

Latest render smoke tests:

- Combat: **PASS**, screenshot visually inspected.
- Forge: **PASS**, screenshot visually inspected.

See [[docs/TESTING]].

## Known limitations

- Content breadth is intentionally below the 1.0 production targets.
- Bosses have distinct arena/material identities and shared prototype attack primitives; full authored phase kits remain production work.
- Contract selection exists, but every contract’s completion/reward path is not yet wired.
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
