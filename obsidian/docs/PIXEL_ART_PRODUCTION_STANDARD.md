---
type: art-standard
status: accepted
updated: 2026-08-05
tags:
  - art
  - pixel-art
  - production
  - source-of-truth
---

# Pixel art production standard

## Decision

Pixel art is the required final style for every Cinderweave visual asset family. Conversion proceeds piece by piece so each family can be authored, integrated, and verified without blocking gameplay work. The current mixture of pixel Foci and illustrated characters, worlds, effects, and UI is a temporary migration state, not the final art direction.

The first completed family is the ten Focus bases and their six-frame cast strips. Weavers are the next character family under art development. Later families may be converted in the order that best supports production, but every replacement must meet this standard before the illustrated fallback is retired.

This note defines the destination. [[STATUS]], [[docs/IMPLEMENTATION_MATRIX]], and [[docs/ART_ASSET_PIPELINE]] identify what is actually executable today.

## Visual thesis

**Readable industrial alchemy:** deliberate pixel clusters, soot-dark ground, aged brass machinery, cool teal player identity, warm red-orange enemy danger, and material fields that read as broad tactical shapes.

The intended result is handcrafted pixel art rather than a low-resolution filter over painted art. Detail exists only when it survives at gameplay scale or strengthens identity. Masks, helmets, props, elemental cores, silhouettes, and material boundaries carry more information than surface noise.

## Rendering architecture

### World target

- Render the gameplay world to a fixed **640 × 360** internal canvas.
- Present the world with centered, aspect-preserving integer scaling and nearest-neighbor sampling.
- Continue using floating-point simulation positions; snap final world render positions to whole internal pixels where strict sprite stability is required.
- Preserve a 16:9 gameplay viewport. Non-16:9 and uncommon window sizes use centered letterboxing or pillarboxing rather than exposing extra tactical space.
- Keep the current 1280 × 720 simulation/layout coordinates during the initial renderer migration where practical; mapping them to the world canvas at exactly 0.5 avoids a simultaneous gameplay rebalance.

| Output | World scale | Presented world |
|---:|---:|---:|
| 1280 × 720 | 2× | 1280 × 720 |
| 1920 × 1080 | 3× | 1920 × 1080 |
| 2560 × 1440 | 4× | 2560 × 1440 |
| 3840 × 2160 | 6× | 3840 × 2160 |

The runtime uses a 640 × 360 nearest-filtered world canvas with integer presentation and a separate native-resolution UI. The Foundry retains its following camera and original background under [[ARENA_SIMPLIFICATION]]. Broader device/performance validation remains unrun.

### Interface target

Owner-authorized exception, 2026-09-12: the Health/Armor frame and nine-slice fills render in screen space on the internal 640 × 360 canvas for exact integer scaling. They remain fixed at (16,16) while the world camera moves. Tooltip text and other information UI remain native-resolution. See [[HEALTH_ARMOR_HUD]].

- Render text, tooltips, Forge explanations, menus, settings, and fine resource information separately at native framebuffer resolution.
- Do not enlarge the complete interface from the 640 × 360 world canvas.
- Express the pixel style through bitmap icons, pixel-font or density-aware type choices, physical-pixel-aligned borders, and pixel-art nine-slice surfaces.
- Keep UI text smooth and legible at large window sizes; the earlier full-window pixelation issue must not return.
- World-space HUD elements may use world pixel assets, while information-heavy screen-space panels remain native-resolution.
- Rune grammar symbols may remain procedurally drawn when their job is exact communication rather than subject illustration; their stroke weight, palette, and surrounding surfaces must still align with the pixel UI language.

## Measurement vocabulary

Asset production must distinguish:

1. **Frame or cell size** — the stored PNG dimensions.
2. **Occupied bounds** — the visible non-transparent pixels inside the cell.
3. **World footprint** — the object's intended gameplay size relative to the arena.
4. **Presentation scale** — the integer multiplier from the internal world to the physical display.

A larger cell does not require an object to fill that cell. Transparent padding is intentional for anchors, wide props, cast motion, and deformation. File dimensions must never be used alone to infer gameplay scale.

## Asset scale contract

| Family | Production cell | Typical occupied footprint | Notes |
|---|---:|---:|---|
| Weavers | 96 × 96 | 44–56 wide, 52–64 tall | Bottom-center anchor; exceptional hats, shields, or gauntlets may extend farther |
| Focus master/UI | 64 × 64 | Identity-specific | Current bases and six cast frames remain the detailed master presentation |
| Focus combat LOD | 32 × 32 | 18–24 visible | Manually simplified orbit/HUD version; do not rely on automatic reduction alone |
| Routine enemies | 48 × 48 | 20–36 tall | Small swarms may use 14–22; heavy routine enemies may reach 42 |
| Specialists | 64 × 64 | 36–52 tall | Counter identity must read through silhouette and attached machinery |
| Bosses | 128 × 128 | 72–112 tall | Large phases may combine a base sprite with separate authored effects |
| Tiny projectiles/sparks | 8 × 8 | 2–8 | Preserve clear ownership color |
| Standard projectiles/impacts | 16 × 16 or 24 × 24 | Identity-specific | Use different silhouettes, not palette swaps alone |
| Large effects/auras | 32 × 32, 64 × 64, or 128 × 128 | Identity-specific | Must remain subordinate to danger geometry and player readability |
| Environment modules | 16 × 16 detail and 32 × 32 primary modules | N/A | Assemble true top-down worlds larger than the viewport; do not bake the production arena into one pseudo-isometric plate |

The current 64 × 64 Focus artwork is retained. It is a master and large-interface representation; because its artwork nearly fills each cell, the later combat LOD needs a manually cleaned 32 × 32 pass rather than arbitrary runtime downscaling.

## Pixel construction rules

- Use hard square pixels with nearest filtering and no automatic antialiasing.
- Build connected clusters; avoid isolated noise pixels that do not communicate sparks or particulate material.
- Use a shared near-black outline color. A one-pixel source outline is the default; selective two-pixel shadow-side mass is allowed when it improves separation.
- Use approximately 10–16 colors per Weaver and fewer for routine enemies where possible.
- Major materials use restrained three-value ramps. A luminous accent may use a small additional ramp.
- Limit each subject to one dominant material and one primary luminous accent; a secondary accent must remain subordinate.
- Test at actual gameplay scale and at the 3× 1080p presentation scale, not only under editor zoom.
- Opaque character pixels remain opaque. Transparency is reserved for effects, glass treatment that remains readable, and intentionally soft material edges.
- Preserve the canonical accessibility language: cool teal/cyan player identity and red-orange enemy danger.

## Character and object motion

### Strict-grid subjects

Weavers, routine enemies, specialists, and stable environment props should:

- retain floating-point simulation while snapping final draw positions to the world pixel grid;
- flip horizontally from actual travel direction and retain their last facing while idle or moving vertically;
- avoid arbitrary continuous character rotation;
- use whole-pixel bobbing and a small quantized set of squash/stretch poses;
- keep the bottom-center foot anchor stable through idle, movement, and hit response.

The static-sprite production economy remains valid. Routine locomotion does not require a full animation strip when discrete deformation communicates motion clearly. Authored frames remain appropriate for casts, phase changes, transformations, deaths, and other state changes that deformation cannot explain.

### Expressive transformed subjects

Foci, projectiles, auras, and impacts may use continuous whole-sprite rotation, scale, flash, and additive light when motion communicates energy. Transforms apply to the complete current frame as one quad; runtime code never rewrites individual source clusters. Foci retain their orbit around the Weaver and their local axial rotation.

## Environment standard

- Use a true orthographic top-down projection with one consistent square grid. Do not use pseudo-isometric floor diamonds, three-quarter perspective, or perspective-changing wall faces.
- Build production arenas from reusable 32 × 32 floor, wall, trim, threshold, machinery, and transition modules, with 16 × 16 detail submodules where useful.
- The assembled world may be larger than the 640 × 360 viewport while retaining fixed gameplay dimensions and one stable source-pixel density.
- Keep approximately 70–75% of each arena's center dark, quiet, and available for combat readability.
- Concentrate architectural detail, machinery, colored light, and biome identity around the perimeter.
- Use authored modular logic without an obvious repeated tile grid.
- Keep floor texture below actors, projectiles, material deposits, and telegraphs in value contrast.
- Use hard-edged local lighting and restrained bloom. Lighting may enrich pixels but cannot erase cluster boundaries.
- Preserve biome identities:
  - **Crucible Foundry:** soot-black iron, brass pressure machinery, ember furnaces, oil routes, and metal-dust seams.
  - **Drowned Archive:** flooded slate, pumps, drowned storage, water and brine channels, cold cyan lamps, and parchment accents.
  - **Glass Garden:** black stone, brass conservatory machinery, cyan crystal, magenta glass, acid green, amber resin, and pale frost.

### Crucible Foundry vertical-slice rule

Crucible Foundry is the first modular pixel-arena production slice. Its current illustrated pseudo-isometric plate remains only as a verified fallback. The replacement uses nested top-down tile sectors: a compact starting crucible, a middle foundry sector, and an outer pressure-ring sector. Expansion shatters the current modular wall shell and exposes prebuilt floor sectors through grid-aligned thresholds. Decorative perimeter machinery may animate and react cosmetically, while material simulation remains on floors, channels, vents, and placed machinery.

The generator-facing concept and tileset brief is stored at [[assets/mockups/PROMPTS#4. Crucible Foundry modular top-down pixel concept and tileset]].

## Materials, attacks, and effects

- Material fields use broad irregular regions with animated-looking boundaries, not repeated circles, squares, or generic polygons.
- Fire, Acid, Water, Brine, Ice, Steam, Resin, Oil, and Metal remain distinguishable through both color and edge pattern.
- Reactions originate visibly at material boundaries so their causes can be followed.
- Projectiles use bounded readable silhouettes and retain their ownership color at every scale.
- VFX use two or three luminous color bands, restrained bloom, and sparse large particles.
- The Weaver, hostile telegraphs, and safe ground must remain visible during maximum-density play.
- Procedural line, circle, and cone geometry remains a thin accessibility and collision boundary beneath or around authored pixel decals; it is not the primary visual effect.

## Piece-by-piece conversion workflow

Each asset family is converted independently:

1. Confirm its gameplay identities, order, cell size, occupied bounds, anchor, palette, and required states.
2. Retain the preceding illustrated source and runtime fallback until the pixel replacement passes integration.
3. Author or generate a pixel source using this standard; do not apply a generic pixelation filter to the painted asset.
4. Normalize the atlas without fractional rescaling or cross-cell bleed.
5. Load with nearest filtering and preserve deterministic atlas order.
6. Verify native dimensions, transparency or additive-black edges, anchors, and source-pixel integrity.
7. Run automated Love2D checks and a family-specific render smoke test.
8. Inspect the result at 720p, 1080p, and at least one dense combat state.
9. Update [[STATUS]], [[docs/IMPLEMENTATION_MATRIX]], [[docs/ART_ASSET_PIPELINE]], [[docs/TESTING]], and [[CHANGELOG]] before marking that family converted.

Current migration state:

| Family | State |
|---|---|
| Focus bases and cast strips | Integrated pixel art |
| Weavers | Next conversion family; painted runtime atlas still active |
| Routine enemies | Awaiting conversion |
| Specialists and bosses | Awaiting conversion |
| Arenas and workshop | Crucible Foundry selected as the first true top-down modular vertical slice; painted runtime plates still active as fallbacks |
| Materials and combat VFX | Awaiting conversion |
| UI surfaces and icons | Awaiting conversion; information layer remains native-resolution |

## Quality gates

A family is not complete until:

- atlas counts and ordering match executable data;
- runtime uses nearest filtering for strict pixel assets;
- occupied bounds and anchors remain consistent;
- no unintended antialiasing, chroma fringe, matte pixels, or cross-cell bleed remains;
- silhouettes read without labels at intended gameplay size;
- color-blind readability does not depend on hue alone;
- the player remains readable in a dense combat capture;
- the preceding fallback remains safe until the replacement passes;
- documentation reports the executable state honestly.
- modular arena tiles join without scale drift, projection mismatch, collision ambiguity, or visible cross-tile seams;
- expansion wall states preserve matching intact, breaking, broken, and open-threshold connections.

## Visual references

These images establish composition, density, palette, and environment hierarchy. They are directional references, not runtime-ready tilemaps or exact 640 × 360 production assets.

### Whole-game style reference

![[assets/pixel-style-reference/cinderweave-whole-game-style-reference-v1.png]]

### Crucible Foundry

![[assets/pixel-style-reference/crucible-foundry-reference-v1.png]]

### Drowned Archive

![[assets/pixel-style-reference/drowned-archive-reference-v1.png]]

### Glass Garden

![[assets/pixel-style-reference/glass-garden-reference-v1.png]]
