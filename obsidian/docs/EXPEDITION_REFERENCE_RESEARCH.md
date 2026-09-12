---
type: design-research
updated: 2026-09-09
status: historical-experiment
tags:
  - research
  - rebuild
---

# Expedition reference research — 2026-09-09

> [!WARNING]
> **Historical idea — not current design authority (owner clarification, 2026-09-12).** The game is pursuing simple Brotato-style arena survival. Expedition phases, weather traversal, shelters and rebuild gates below preserve exploratory history only; do not implement them as the current roadmap. Existing Stage A code/tests remain an experiment. Current authority: [[ARENA_SIMPLIFICATION]] and [[ARENA_SPELL_RULES_V2]].


> [!NOTE]
> Historical research for the expedition, shelved on 2026-09-10. The active arena research is [[WEAVER_RUNE_RESEARCH]], with proposed designs in [[ARENA_WEAVER_RUNE_PROPOSAL]]. The adaptations below remain expedition-scoped.

Scope: first-party descriptions of the three named inspirations, read on 2026-09-09, used to constrain [[EXPEDITION_PROTOTYPE_V0_1]]. This is a focused comparative design review, not a playtest or proof of an industry-wide standard. Store descriptions support stated features, not exact hidden probabilities, balance formulas, or claims of commercial causation. Community reviews and user tags were not used as mechanical authority.

| Reference | Verified observation | Cinderweave adaptation (our inference) | Scope we avoid |
|---|---|---|---|
| Brotato | Blobfish describes default auto-fire with optional manual aim, up to six weapons, runs under 30 minutes, 20–90-second waves, materials/XP, and shopping between waves. [Official Steam description](https://store.steampowered.com/app/1942280/Brotato/) | Preserve movement attention during combat and deliberate purchasing between pressure phases. Guarantee basic stock to test build choices before testing loot scarcity. Four slots and two shelters reduce the first prototype's surface area. | Copying its full content catalog or assuming its exact economy works with only two shops |
| Vampire Survivors | poncle describes minimal-input time survival and builds that grow against large crowds; its starting tips encourage collecting persistent gems/items and concentrating investment in a few offensive weapons. The page also describes gold buying upgrades for subsequent attempts. [Official Steam description](https://store.steampowered.com/app/1794680/Vampire_Survivors/) | Frequent separate XP choices and visible rank growth should make the player feel stronger within a short run. Concentrated investment needs to compete with filling empty slots. | Permanent stat purchases in v0.1, production-scale crowds, or copying hidden evolution rules |
| Noita | Nolla describes crafted spells, procedural environments, permanent death, and simulated materials supporting burning, freezing, melting and evaporation. Its FAQ explicitly describes liquid/gas behavior and simplified chemistry, electricity, and thermodynamics in its custom engine. [Official site and FAQ](https://noitagame.com/) | Retain experimentable material consequences and preparation choices; start with a coarse floor grid and six bounded reactions. Knowledge should help route and combat decisions. | Per-pixel physics, arbitrary excavation, or reproducing a custom engine inside this prototype |

## What these references do and do not establish

The shared useful pattern is limited immediate input supporting substantial run-specific decisions. Their structures differ: discrete wave shopping, sustained horde escalation, and physics-driven exploration are different solutions. Combining all of their production breadth would obscure the question our prototype needs to answer.

Our selected structure is three short field chapters separated by two paused build phases, with materials changing local route value. The 180-second chapter, four slots, prices, recovery limits, XP caps, guaranteed rarity rewards, and authored-map-first sequence are **Cinderweave design judgments**. None is presented as a number prescribed by those studios. Ending pickup availability at chapter evacuation deliberately differs from the Vampire Survivors tip about persistent pickups; a visible warning is therefore required.

## Decisions informed by the comparison

- **Combat/build separation:** use fully paused shelters and automatic attacks, while explicit low-cost choices happen during movement. Validate that two shelters provide enough authorship before lengthening the run.
- **Growth before breadth:** one chassis per family, direct rank investment, and guaranteed minimum stock expose bad balance without random scarcity obscuring the cause.
- **Systemic scope:** use the same small set of reactions in two material palettes. A player deliberately changing a route or fight is stronger evidence than a large reaction catalog.
- **Scarcity with recovery:** offer limited healing against weapon investment; retain consequences between chapters. This is our experiment, not a sourced claim about the reference games' healing rules.
- **Readable failure:** cap propagation and show hazards before they arm. Record death causes and reload invariants; player learning requires trustworthy outcomes.
- **Controlled map first:** establish travel times and opportunity cost in one authored graph. Seed placement before randomizing terrain, so failed pacing has fewer possible causes.

## Evidence limits and follow-up

No reference games were launched for this task; no frame timing, hidden loot odds, or player-study outcomes were measured. First-party descriptions are sufficient to identify the inspirations' broad systems but cannot validate our numerical balance. Local income arithmetic and the six-run human test in [[EXPEDITION_PROTOTYPE_V0_1#Implementation order and acceptance]] are the next evidence steps. Broader historical research remains in [[RESEARCH_SYNTHESIS]]; its legacy recommendations do not override the versioned contract.
