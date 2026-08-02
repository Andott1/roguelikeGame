---
type: runtime-audio
status: layered-synthesis-prototype
updated: 2026-08-02
tags:
  - audio
  - implementation
  - source-of-truth
---

# Runtime audio system

## Current approach

`src/audio.lua` synthesizes the current music and sound effects at runtime, so the repository does not yet ship external audio files. The system is production-shaped—arena identity, state routing, pressure response, boss replacement, cue priorities, cooldowns, and separate mix controls are present—while the sounds themselves remain replaceable prototypes.

## Arena score

Each arena lazily generates an eight-second loop at 11,025 Hz from its own tonal root:

| Arena | Root | Character |
|---|---:|---|
| Crucible Foundry | 55 Hz | Low furnace drone and mechanical pulse |
| Drowned Archive | 49 Hz | Submerged resonance and slow pressure cycle |
| Glass Garden | 58.27 Hz | Brittle glass harmonics and unstable pulse |

Every score has four independently mixed layers:

- **Bed**: persistent arena identity.
- **Pulse**: rhythmic motion that rises during active combat.
- **Pressure**: intensity driven by Surge progress and enemy pressure.
- **Boss**: final-Surge replacement color mixed beneath the fight.

Menu, setup, Codex, settings, Forge, combat, pause/Insight, boss, and result states crossfade toward different layer targets instead of restarting the score.

## Sound-effect bank

The eighteen-cue synthesized bank currently includes select, buy, install, remove, cast, charge, enemy attack, boss slam, hit, reaction, pickup, Ward break, hurt, danger, level-up, Overload, boss arrival, and victory. Charge, enemy-attack, and boss-slam signatures are routed separately from routine hit noise so visible windups and major resolutions have their own timing. High-frequency combat events such as casts, hits, pickups, reactions, and warnings use short cooldowns so dense combat produces a readable aggregate instead of one sound per simulation event.

## Mix controls

Settings expose three independent values:

- **Master** multiplies every source.
- **Music** scales all four score layers.
- **Sound Effects** scales the cue bank.

Changes apply immediately. Shutdown stops all active sources cleanly.

The Settings surface is available from the title and pause menus, so Master, Music, and Sound Effects levels can be changed without ending an active run.

## Production boundary

Final instrumentation, authored recordings, mastering, spatial positioning, accessibility pattern review, and platform loudness validation remain production work. Replacement files should preserve the existing semantic cue names and state/layer routing so gameplay code does not need to change.
