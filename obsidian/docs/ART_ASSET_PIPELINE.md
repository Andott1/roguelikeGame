---
type: art-pipeline
status: material-status-integrated-pass
updated: 2026-08-02
tags:
  - art
  - implementation
  - source-of-truth
---

# Runtime art asset pipeline

## Scope

The current illustrated pass covers all eight playable Weavers, all twelve current routine enemies, all ten Focus devices, all five current specialists, all three final bosses, all three arenas, the shared workshop, a repeatable UI surface, and forty additive effect cells. Characters intentionally use one static cutout per identity. Runtime deformation supplies idle, locomotion, facing, and hit response; dedicated additive art supplies attacks, impacts, auras, materials, ground warnings, player/elite markers, and status feedback. Frame strips remain reserved for materially different cast, death, transformation, or boss states. The Forge retains a distinct procedural symbol vocabulary for Runes because those symbols communicate grammar rather than character identity.

The procedural shape renderer remains a supported fallback. Thin circle/line/cone boundaries remain secondary danger geometry, while raster decals are the primary material, status, ownership, and warning language.

## Production atlases

| Runtime path | Layout | Blend | Content |
|---|---:|---|---|
| `game_assets/sprites/weavers.png` | 4 × 2, 256 px cells | Alpha | Eight Weavers |
| `game_assets/sprites/enemies.png` | 4 × 3, 256 px cells | Alpha | Twelve routine enemies |
| `game_assets/sprites/foci.png` | 5 × 2 | Alpha | Ten Focus devices |
| `game_assets/sprites/specialists-bosses.png` | 4 × 2 | Alpha | Five specialists and three final bosses |
| `game_assets/vfx/effects.png` | 4 × 2, 256 px cells | Additive | Needle, Ember, Frost, Storm, Acid, Brine, Overload, Aether |
| `game_assets/vfx/impacts.png` | 4 × 2 | Additive | Cast, impact, Ward, steam/rime, acid, Force, danger, Masterwork |
| `game_assets/vfx/combat-feedback.png` | 4 × 2 | Additive | Enemy bolt, charge trail, boss slam, boss beam, Focus charge, hit spark, elite aura, boss phase |
| `game_assets/vfx/material-fields.png` | 4 × 2 | Additive | Water, Brine, Acid, neutral liquid sheen, Fire, Ice, Steam/rime, Metal dust |
| `game_assets/vfx/field-status.png` | 4 × 2 | Additive | Player sigil, elite sigil, Wet, Frozen, Acid, hostile hazard, neutral warning, cast target |

## Environment and UI images

| Runtime path | Size | Use |
|---|---:|---|
| `game_assets/environment/crucible-foundry.png` | 1,672 × 941 | Crucible Foundry world plate |
| `game_assets/environment/drowned-archive.png` | 1,672 × 941 | Drowned Archive world plate |
| `game_assets/environment/glass-garden.png` | 1,672 × 941 | Glass Garden world plate |
| `game_assets/ui/workshop-backdrop.png` | 1,672 × 941 | Title, setup, Forge, result, Codex, and settings backdrop |
| `game_assets/ui/iron-texture.png` | 1,254 × 1,254 | Repeatable hammered-iron panel/button surface |

Generated sources are retained under `game_assets/source/`. Files prefixed `v1-painterly-` preserve the superseded detailed first pass. `src/assets.lua` owns loading, atlas maps, independent X/Y scaling, draw helpers, and graceful fallback behavior.

## Runtime deformation model

- Every character cell is normalized to one shared scale and a bottom-center origin.
- `src/assets.lua` accepts independent horizontal scale, vertical scale, and rotation while preserving that foot anchor.
- The player blends between a subtle breathing deformation and a faster movement stride. Horizontal input adds directional lean.
- Routine enemies use a speed-sensitive, per-spawn phase so a horde does not bounce in lockstep.
- Player and routine-enemy cutouts flip around the bottom-center anchor from actual horizontal travel and retain their last horizontal facing while idle or moving vertically.
- Player damage and enemy hit flash add a brief wide/short compression on top of the current motion pose.
- Shadows and thin danger boundaries are still drawn procedurally and are not deformed with the sprite. Player, elite, Wet, Frozen, and Acid identifiers use the field/status atlas.

## Generation method

- Built-in image generation—not a local generation CLI—was used for every current source sheet and illustrated plate. The static-cutout prompts specify chunky outlines, flat two-step shading, oversized identity reads, generous padding, and an original occult-industrial language.
- Characters, enemies, Foci, specialists, and bosses were generated on a uniform `#00ff00` background, converted to alpha with `remove_chroma_key.py --auto-key border --soft-matte --transparent-threshold 12 --opaque-threshold 220 --despill`, and checked for transparent corners and plausible coverage.
- Weaver and routine-enemy frames were converted to whole horizontal strips, normalized with the game-studio shared-scale/bottom-center script, repacked into fixed 256 px atlas cells, and stripped of tiny disconnected matte artifacts. The Focus and specialist/boss sheets retain their generated grid proportions and are sliced directly at runtime.
- All five effects sheets use pure black outer regions, bold cartoon geometry, and additive rendering.
- Arena and workshop plates were generated directly as RGB backgrounds with deliberately quiet tactical centers. The UI texture is a seamless-looking RGB surface repeated through Love2D quads.
- Preview sheets were visually inspected at [[assets/asset-previews/weavers-preview.png]], [[assets/asset-previews/enemies-preview.png]], [[assets/asset-previews/foci-preview.png]], [[assets/asset-previews/specialists-bosses-preview.png]], [[assets/asset-previews/combat-feedback-preview.png]], [[assets/asset-previews/material-fields-preview.png]], and [[assets/asset-previews/field-status-preview.png]].

## Prompt records

### Weaver atlas — final v2 prompt spec

Create exactly eight original chunky occult-industrial Weaver cutouts in a strict 4 × 2 atlas, ordered Mara, Ivo, Sen, Orra, Pell, Vey, Kest, Nera. Use the v1 sheet only for identity and order. Preserve each mask, prop, and accent while changing the rendering to simple hand-painted cartoon sprites with thick near-black outlines, flat colors, restrained two-step shading, oversized readable masks, compact round proportions, tiny limbs, and minimal surface detail. All figures share one top-down three-quarter camera, visual mass, generous cell padding, and a bottom-center foot anchor. Use a perfectly uniform `#00ff00` chroma background with no shadows, floor, gradients, text, UI, borders, scenery, extra figures, or cross-cell bleed. The result must remain readable at 48 px and be suitable for code-driven squash and stretch. It must be an original design, not a copy of another game's characters.

### Routine-enemy atlas — final v2 prompt spec

Create exactly twelve original chunky occult-industrial enemy cutouts in a strict 4 × 3 atlas in executable order: Ashling, Brass Mite, Wickrunner, Silt Bearer, Rivet Guard, Bell Husk, Acid Scribe, Rime Crawler, Dust Moth, Steam Wraith, Glass Hound, Ledger Thief. Use the v1 sheet only for tactical identity and order. Render simple cartoon game sprites with thick near-black outlines, flat colors, limited two-step shading, enlarged cores/faces, compact proportions, and minimal surface detail. Default to charcoal bodies and warm orange cores, with restrained brass, cyan, acid, ice, and magenta accents. Preserve strongly different silhouette classes, a shared top-down three-quarter camera, generous padding, and bottom-center anchors. Use a perfectly uniform `#00ff00` chroma background with no shadows, floor, gradients, text, UI, borders, scenery, extra creatures, or cross-cell bleed. The result must read at 40 px and support code-driven deformation.

### Effects atlas — final v2 prompt spec

Create exactly eight original isolated effects in a strict 4 × 2 atlas on perfectly flat pure black: teal Needle, orange Ember ring, pale-blue Frost shatter, electric-blue Storm burst, acid-green splash, cyan Brine splash, magenta-orange Overload ring, and cyan-white Aether crystal in a thin brass ring. Use bold cartoon geometry, large simple shapes, thick luminous cores, two or three flat color bands, restrained glow, and sparse particles. Keep generous cell padding, pure-black outer pixels, and no text, labels, borders, UI, scenery, characters, detailed rune writing, realistic particle filaments, dense sparks, or cross-cell bleed.

### Arena plate prompt set

- **Crucible Foundry:** create a wide 16:9 empty top-down three-quarter soot-black occult-industrial foundry. Keep roughly 75% of the center quiet for combat and concentrate brass machinery, iron furnaces, pressure vents, and ember light around the perimeter. No characters, enemies, pickups, hazards, UI, labels, text, or watermark.
- **Drowned Archive:** create a wide 16:9 empty top-down three-quarter flooded occult archive. Keep the center quiet and readable; place water channels, submerged cabinets, pumps, cyan lamps, and brine-stained stone around the perimeter. No game objects, hazards, UI, labels, text, or watermark.
- **Glass Garden:** create a wide 16:9 empty top-down three-quarter black-stone and brass conservatory. Keep the central combat floor quiet; place crystals, alchemical stills, pipes, acid-green growth, magenta glass, and cyan frost accents around the perimeter. No game objects, hazards, UI, labels, text, or watermark.

### Workshop and UI prompt set

- **Workshop backdrop:** create a wide occult-industrial workshop with soot-black walls, brass machinery at the sides, teal lamps, ember furnaces, and a dark empty central 45% reserved for menus. No UI, buttons, text, labels, characters, or watermark.
- **Iron surface:** create a square flat hammered black-iron texture with subtle soot, tool marks, sparse brass flecks, teal patina, and faint alchemical etching. No frame, border, button, text, labels, lighting vignette, or watermark.

### Focus atlas prompt spec

Create exactly ten original chunky occult-industrial Focus devices in a strict 5 × 2 atlas on uniform `#00ff00`, ordered Surveyor Lens, Crucible Coil, Pilgrim Bell, Needle Engine, Mortar Reliquary, Mirror Spindle, Graven Shield, Maw Lantern, Volatile Orrery, Rooted Choir. Give every device a different primary silhouette and mechanism while sharing thick near-black outlines, compact round proportions, flat colors, restrained two-step shading, a top-down three-quarter camera, generous padding, and no shadows, floor, borders, text, UI, extra objects, watermark, or cross-cell bleed.

### Specialist and boss atlas prompt spec

Create exactly eight original chunky occult-industrial cutouts in a strict 4 × 2 atlas on uniform `#00ff00`, ordered Grounded Bailiff, Cinder Leech, Thaw Priest, Null Beetle, Vapor Judge, Kilnheart, Tidemaw, The Glass Choir. The first five are compact counter-specialists; the final three are materially larger final-boss identities. Use strong unique silhouettes, thick near-black outlines, flat colors, limited two-step shading, a shared top-down three-quarter camera, generous padding, bottom-center anchors, and no shadows, floor, borders, text, UI, extra figures, watermark, or cross-cell bleed.

### Impact atlas prompt spec

Create exactly eight original isolated combat effects in a strict 4 × 2 atlas on perfectly flat pure black: teal-gold cast flash, white-orange impact star, cyan Ward shell break, blue-white steam/rime plume, acid-green corrosive pop, pale-gold Force shockwave, red-orange danger impact, and cyan-magenta Masterwork halo. Use bold readable geometry, thick cores, two or three color bands, restrained glow, sparse particles, generous padding, and no text, labels, borders, characters, scenery, watermark, or cross-cell bleed.

### Combat-feedback atlas prompt spec

Create exactly eight original isolated combat effects in a strict 4 × 2 atlas on perfectly flat pure black, ordered red-orange enemy projectile bolt pointing right, red-orange crescent charge trail pointing right, molten red-orange/gold boss slam ring viewed from above, horizontal white-hot orange boss beam with red edges, teal-cyan Focus charging spiral, pale-cyan/warm-gold on-hit spark with chunky fragments, aged-brass/magenta segmented elite aura, and red-orange/gold/magenta boss-phase eruption. Use chunky hand-painted cartoon geometry, thick luminous cores, two or three flat color bands, restrained glow, sparse large particles, equal-cell padding, and no text, labels, borders, characters, scenery, watermark, dense sparks, or cross-cell bleed. Preserve red-orange enemy danger and cool-teal player charge.

### Material-field atlas — exact generation prompt

Built-in image generation was used; no local generation CLI was used. The untouched black-background source is retained at `game_assets/source/material-fields-black.png`, the runtime copy at `game_assets/vfx/material-fields.png`, and the vault preview at `obsidian/assets/asset-previews/material-fields-preview.png`.

> Use case: stylized-concept
> Asset type: additive top-down material-decal atlas for a Love2D arena roguelike
> Primary request: Create exactly eight original isolated ground material effects in a strict 4 columns by 2 rows atlas, in this exact order. Top row: (1) broad deep-blue water puddle with two chunky pale ripple crests, (2) turbulent teal brine puddle with salt flecks and directional waves, (3) bubbling acid-green corrosion pool with pitted bright edges, (4) neutral pale-bronze glossy liquid sheen usable over dark oil or magenta resin. Bottom row: (5) compact orange burning-ground patch with several readable flame tongues and embers, (6) pale-blue fractured ice patch with large crystal plates, (7) translucent-looking pale steam/rime cloud made of broad soft puffs, (8) aged-brass metallic dust and filings patch with a few bright sparks.
> Scene/backdrop: perfectly flat pure #000000 black across the entire sheet.
> Style/medium: original chunky hand-painted cartoon game effects, thick readable shapes, restrained two-step shading, broad irregular organic edges, consistent occult-industrial alchemy art direction.
> Composition/framing: top-down ground decals; each centered in an equal cell with generous padding; irregular silhouettes must not resemble circles, squares, diamonds, or UI icons; no grid lines; no cross-cell bleed.
> Constraints: readable between 28 and 90 pixels; pure-black outer pixels for additive blending; each material must remain distinct without relying on labels.
> Avoid: text, letters, numbers, borders, characters, scenery, UI, watermark, perfect geometric rings, tile grids, dense particles, realistic rendering.

### Field/status atlas — exact generation prompt

Built-in image generation was used; no local generation CLI was used. The untouched black-background source is retained at `game_assets/source/field-status-black.png`, the runtime copy at `game_assets/vfx/field-status.png`, and the vault preview at `obsidian/assets/asset-previews/field-status-preview.png`.

> Use case: stylized-concept
> Asset type: additive top-down field-and-status effect atlas for a Love2D arena roguelike
> Primary request: Create exactly eight original isolated gameplay effects in a strict 4 columns by 2 rows atlas, in this exact order. Top row: (1) teal player ground sigil made from a broken alchemy weave and small gear teeth, open and asymmetrical rather than circular, (2) aged-brass elite enemy ground sigil made from segmented machinery, rivets, and short radiant slashes, (3) wet status mark made from two chunky cyan droplets and a curling splash, (4) frozen status mark made from a pale-blue fractured crystal crown and frost cracks. Bottom row: (5) acid status mark made from bright green corrosion bubbles and pitted splashes, (6) hostile red-orange ground hazard made from irregular scorch teeth, embers, and inward-facing warning strokes, (7) neutral gold pressure warning made from broken industrial hatch marks and small steam vents, (8) cyan-and-magenta cast target mark made from offset alchemy strokes, sparks, and an asymmetrical central glint.
> Scene/backdrop: perfectly flat pure #000000 black across the entire sheet.
> Style/medium: original chunky hand-painted cartoon game effects, thick readable shapes, restrained two-step shading, broad irregular silhouettes, consistent occult-industrial alchemy art direction.
> Composition/framing: top-down effects; each centered in an equal cell with generous padding; strict 4-by-2 layout; no grid lines; no cross-cell bleed; icons must read between 20 and 80 pixels.
> Constraints: pure-black outer pixels for additive blending; every effect must have a clearly different silhouette and color language; player and elite ground sigils may imply radial energy but must remain visibly broken and irregular.
> Avoid: text, letters, numbers, borders, characters, scenery, UI panels, watermark, perfect circles, perfect polygons, square tiles, dense particle clouds, realistic rendering.

## Quality gates

- [x] Correct subject counts and atlas order.
- [x] Shared character scale and bottom-center anchor.
- [x] Transparent character/enemy corners.
- [x] No visible chroma fringe at game scale.
- [x] Effects remain isolated under additive blending.
- [x] In-engine combat, setup, Forge, and tooltip captures inspected.
- [x] Shape fallbacks remain executable.
- [x] Static-sprite movement and hit deformation integrated around the shared anchor.
- [x] Player and routine-enemy cutouts flip with actual horizontal travel.
- [x] All ten Focus identities render in the Forge, market, combat orbit, and HUD.
- [x] All five current specialists and three final bosses render as illustrated cutouts.
- [x] Three arena plates preserve a quiet tactical center under materials, hazards, enemies, and telegraphs.
- [x] Workshop and repeatable UI textures retain text contrast at native and 1920 × 1080 output.
- [x] Impact effects remain subordinate to danger geometry and boss telegraphs.
- [x] Dedicated attack art is paired with striped/toothed geometry so color is not the only signal.
- [x] Enemy charge, projectile, boss slam/beam, hit, elite aura, and boss-phase cells remain isolated under additive blending.
- [x] Painted material, player, elite, Wet, Frozen, Acid, hostile, warning, and cast-target cells replace repeated generic circles/brackets as the primary visual language.
- [ ] Authored cast/death/transformation frames where playtests show deformation is insufficient.
- [ ] Animated or destructible arena set dressing.
- [ ] Authored boss phase-state frames and arena-specific cast/death variants.
