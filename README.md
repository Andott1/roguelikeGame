# Cinderweave — Playable Love2D Project and Obsidian Vault

This repository contains the playable Love2D implementation of **Cinderweave**. Ten pixel-art Foci now use 64 px base sprites and six-frame cast strips, while the current Weavers, enemies, specialists, bosses, environments, and effects retain the preceding illustrated pass during the staged pixel-art conversion. Bounded eased projectiles, attack/impact/aura effects, capped camera feedback, textured UI, layered synthesized music, and procedural fallbacks complete the current presentation. The dedicated Obsidian source-of-truth vault is stored in [`obsidian/`](<obsidian/00 - Cinderweave Home.md>).

Current direction: simple Brotato-style arena survival with between-wave Forge building and the implemented simplified Focus/Rune names. The expedition redesign is historical exploration, not the roadmap. See [current arena direction](obsidian/docs/ARENA_SIMPLIFICATION.md).

## Play

Love2D 11.5 is required. From this directory:

```powershell
& 'C:\Program Files\LOVE\love.exe' .
```

Controls:

- WASD or left stick: move.
- Mouse or right stick: optional targeting bias.
- Tab: Focus detail.
- F1: field manual.
- Escape: pause.
- Forge: click a Rune then a socket; right-click removes; `1–4` buys; `R` rerolls; Space readies.
- Hover important cards, resources, formula values, and HUD elements for contextual explanations.

Open the `obsidian` directory—not the project root—as an Obsidian vault and begin with [STATUS.md](obsidian/STATUS.md).

## Start here

- [Vault home](<obsidian/00 - Cinderweave Home.md>)
- [Full game design specification](obsidian/docs/CINDERWEAVE_GAME_DESIGN_SPEC.md)
- [Research synthesis and source notes](obsidian/docs/RESEARCH_SYNTHESIS.md)
- [Implementation matrix](obsidian/docs/IMPLEMENTATION_MATRIX.md)
- [Codebase map](obsidian/docs/CODEBASE_MAP.md)
- [Current Rune spell rules](obsidian/docs/ARENA_SPELL_RULES_V2.md)
- [Testing and verification](obsidian/docs/TESTING.md)
- [Runtime art asset pipeline](obsidian/docs/ART_ASSET_PIPELINE.md)
- [Runtime audio system](obsidian/docs/AUDIO_SYSTEM.md)
- [Open-question decision workbook](obsidian/open-questions/OPEN_QUESTIONS.md)
- [Mockup prompt record](obsidian/assets/mockups/PROMPTS.md)

## Visual mockups

![Mid-run gameplay](obsidian/assets/mockups/cinderweave-gameplay-midrun.png)

![Inter-wave Forge](obsidian/assets/mockups/cinderweave-forge-ui.png)

![Final boss gameplay](obsidian/assets/mockups/cinderweave-final-boss.png)

## Project status

- Document version: 1.0 concept GDD
- Research snapshot: 2026-08-01
- Runtime milestone: bounded-combat and formula-clarity playable systems prototype
- Intended use: gameplay iteration, design validation, production planning, and content expansion
- Canonical source: the status and design documents inside `obsidian/`; mockup values and labels are illustrative
