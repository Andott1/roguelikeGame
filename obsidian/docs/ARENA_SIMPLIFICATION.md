# Simple arena direction and shared following camera

## Owner decision — 2026-09-12

The expedition redesign was an idea. The current goal is a simple Brotato-style arena survival loop with between-wave Forge building. Keep the implemented simplified vocabulary and arena v2 mechanics: 36 shared Runes, seven Foci (Wand, Staff, Bell, Orb, Shield, Totem, Echo), eight Weavers, six equipped Foci and two reserves. This is not authorization to add expedition traversal, weather chapters, shelters or rebuild stages. Existing expedition code and evidence remain historical experiments.

## Current arena presentation

- Use `game_assets/environment/crucible-foundry.png`, through the same background rendering path as the other arenas; retain each arena's own visual identity.
- All three arenas use the same following 640 × 360 camera over their existing 1280 × 720 worlds, clamped at world edges. The owner clarified that this applies to Drowned Archive and Glass Garden as well as Foundry.
- Match character and orbiting Focus screen sizes to the other arenas, as explicitly confirmed by the owner. Correct artwork size and anchor offsets without changing the camera, combat stats, hitboxes or attack geometry.
- Remove the Foundry test layout's central damaging rectangles, interior walls, doors and consoles. Retain a visible outer arena boundary and existing wave expansion. Ordinary combat/material hazards remain governed by arena v2.
- Ignore retired map fixtures in older checkpoints so continuing cannot restore hidden walls or vents.

`src/foundry_map.lua` supplies simple open geometry and camera dimensions. `src/combat.lua` uses the shared original-background path and camera-aware sprite sizing. `src/game.lua` discards old map fixtures on continuation. All three arenas share the following camera and camera-aware sprite sizing. Archive and Garden keep their own backgrounds and arena geometry.

## Verification

Native suite: **72 named cases pass** (14 integrity, 10 historical expedition, 48 foundation), plus built-in assertions. Updated checks cover open interior/side crossings, outer bounds, no test-vent damage, stale checkpoint fixture removal, following-camera offsets, world-edge clamping, pointer conversion and sprite scaling across all three arenas. Native visual inspection is recorded in [[TESTING]]. Human playtest acceptance and full performance measurements remain separate.
