# Cinderweave Mockup Prompt Record

Generation mode: **built-in image generation tool**

The three selected outputs are project-bound concept mockups. They establish direction and hierarchy, not final production assets. Exact values in the images are illustrative; the GDD is canonical.

## 1. Mid-run gameplay

Output: `cinderweave-gameplay-midrun.png`

```text
Use case: stylized-concept
Asset type: original game gameplay mockup, 16:9 landscape screenshot
Primary request: A polished mid-run gameplay screenshot for an original top-down alchemical horde roguelite called Cinderweave. Show the player programming six self-casting relic weapons before battle, now seen in action: a small masked alchemist centered in a compact circular ruin, with six distinct floating relics orbiting them and automatically firing different spell patterns into dense monster swarms.
Scene/backdrop: an ancient charcoal-stone crucible arena with broken brass machinery; broad pools and trails of water, lamp oil, frost, glowing conductive dust, and acidic slime visibly occupy the terrain and react where spells hit. A burning oil trail spreads along one side; lightning arcs through a blue water pool; a frozen barrier blocks enemies on another side.
Subject: one clearly readable player silhouette at center; mixed swarms of original ash creatures and brass insects approach from all directions; teal player projectiles and amber elemental reactions; enemy attacks use a restrained red-orange warning language.
Style/medium: high-end 2D game screenshot mockup; chunky painterly pixel art with crisp silhouettes and modern effects; original visual identity; practical production art, not cinematic key art.
Composition/framing: top-down three-quarter view, 16:9; gameplay arena fills most of frame; player remains visible through effects. Minimal HUD: health and ward lower-left, wave 7 of 12 and timer top-center, experience bar along bottom, six small relic status icons lower-right.
Lighting/mood: dark charcoal ground, warm brass highlights, eerie teal alchemy, energetic but readable.
Color palette: charcoal, soot black, aged brass, pale teal, amber, magenta accents; enemy danger cues red-orange.
Materials/textures: wet reflective pools, powdery dust, cracked masonry, molten glass, smoke kept translucent.
Constraints: original game only; no potato character, no gothic vampire imagery, no direct visual copying of any existing game; prioritize hierarchy and combat readability; effects never fully obscure the player; HUD text large and sparse; no logos, no trademarks, no watermark.
Avoid: photorealism, isometric city-builder angle, dense tiny text, excessive bloom, white-out effects, illegible visual clutter.
```

## 2. Inter-wave Forge

Output: `cinderweave-forge-ui.png`

```text
Use case: ui-mockup
Asset type: original PC game spell-crafting and inter-wave forge screen, 16:9 landscape
Primary request: A polished, practical full-screen UI mockup for Cinderweave, an original top-down alchemical horde roguelite. This is the deep build screen between combat waves where the player programs six automatic relic weapons using modular runes.
Scene/backdrop: dim alchemist refuge with charcoal stone and brass apparatus blurred behind an opaque, high-contrast interface.
Subject: center panel shows six clearly separated relic rows. One selected relic displays a visual spell formula left-to-right using large icon tiles connected like a readable circuit: PROJECTILE -> SPLIT -> LIGHTNING -> ON HIT -> FROST BURST. A branching bracket clearly shows the on-hit payload. Each tile has a distinct silhouette and color, not tiny prose. Left panel is a scrollable rune inventory with roughly twelve large draggable icon cards grouped by Form, Element, Logic, and Utility. Right panel is a live test chamber preview with a training dummy, plus large calculated stats for damage, cast rate, mana use, stability, and hazard risk. Bottom strip contains four merchant offers, a reroll button, lock icons, currency count, and a prominent READY button.
Style/medium: shippable PC game UI mockup with subtle painterly pixel-art icons; crisp modern interaction design; original visual identity, not fantasy mobile-game UI and not cinematic concept art.
Composition/framing: strict 16:9 landscape UI; clear three-column hierarchy; large controller-friendly focus states; generous spacing; 1080p readability.
Lighting/mood: workshop warmth with teal alchemical glow; analytical, tactile, inviting experimentation.
Color palette: soot black and charcoal panels, aged brass borders, pale parchment type, teal selected states, amber warnings, magenta logic runes.
Text (verbatim): "THE FORGE", "FOCI", "RUNES", "TEST CHAMBER", "DAMAGE", "CAST RATE", "MANA", "STABILITY", "HAZARD", "REROLL", "READY"
Constraints: render only the listed labels; large readable typography; emphasize icon grammar and visible cause-and-effect; every interactive area must look practical; no logos, no trademarks, no watermark.
Avoid: dense paragraphs, illegible microtext, ornate filigree covering controls, inventory grids with dozens of tiny items, photorealism, direct copying of any existing game interface.
```

## 3. Final boss gameplay

Output: `cinderweave-final-boss.png`

```text
Use case: stylized-concept
Asset type: original late-run boss gameplay mockup, 16:9 landscape screenshot
Primary request: A polished final-wave gameplay screenshot for Cinderweave, an original top-down alchemical horde roguelite, showing the payoff of a powerful but dangerous spell build. The masked alchemist and six orbiting relics confront a huge original boss called the Kilnheart, a broken brass furnace-beast emerging from the upper edge of a compact circular arena. Hundreds of smaller ash creatures form readable lanes rather than a uniform carpet.
Scene/backdrop: the same ancient charcoal-stone crucible arena, now partially transformed by the fight. Water channels cut across burning oil, steam clouds rise where they meet, lightning chains through wet enemy groups, acid has eaten temporary shortcuts in destructible walls, and a broad crescent of ice redirects the horde.
Subject: centered player silhouette remains unmistakable; six relics fire complementary automatic patterns: teal seeking bolts, an amber rotating blade ring, magenta trigger glyphs, frost bursts, and chain lightning. The boss has a large clear silhouette and three telegraphed attacks using red-orange ground shapes. Include pockets of safe dark ground around the player.
Style/medium: high-end 2D game screenshot mockup; chunky painterly pixel art with crisp silhouettes, modern restrained particles, practical production art; same original visual identity as a charcoal, brass, teal and amber alchemical game.
Composition/framing: top-down three-quarter 16:9; boss dominates upper third, player near center-lower third; environment reactions form readable directional shapes. Minimal HUD: "FINAL SURGE" and timer top-center, boss health bar below, player health and ward lower-left, experience/level bottom, six relic icons lower-right.
Lighting/mood: climactic, dangerous, earned power fantasy; readable chaos rather than visual noise.
Color palette: charcoal ground and aged brass; player-safe effects teal, pale blue, amber, magenta; enemy danger only red-orange.
Text (verbatim): "FINAL SURGE", "KILNHEART"
Constraints: original game only; no potato character, no gothic vampire imagery, no visual copying of existing games; clearly separate enemy projectiles, player effects, pickups, and environmental hazards by color and shape; never obscure the player; no logos, no trademarks, no watermark.
Avoid: screen-filling white bloom, indistinguishable particle soup, tiny unreadable HUD copy, photorealism, isometric strategy-game view, excessive gore.
```

## 4. Crucible Foundry modular top-down pixel concept and tileset

Status: **production-direction prompt; generated output must still be manually cleaned and normalized before runtime use**

```text
Use case: pixel-art environment concept and modular tileset design for an original Love2D game
Project: Cinderweave
Arena: Crucible Foundry

Create a production-oriented concept sheet for the Crucible Foundry, a modular expanding arena for a top-down pixel-art alchemical horde roguelite. This must establish how the arena looks when assembled and how its reusable tiles connect. The existing pseudo-isometric single-image arena is obsolete; do not imitate its projection or composition.

CAMERA AND PIXEL STANDARD
- Use a true orthographic top-down camera: the camera looks straight down at the floor at 90 degrees.
- Keep every floor edge, wall segment, doorway, machine footprint, and expansion seam aligned to one consistent square grid.
- No isometric diamonds, diagonal isometric grid, three-quarter camera, perspective convergence, horizon, cinematic angle, or visible side-wall facades.
- Use deliberate handcrafted pixel clusters, hard square pixels, nearest-neighbor presentation, no antialiasing, no painterly downsampling, and no fake pixelation filter.
- Design for a 640 × 360 internal gameplay viewport, but make the assembled arena visibly larger than one viewport.
- Use 32 × 32 primary environment modules with optional 16 × 16 detail submodules. Never change pixel density between pieces.

VISUAL IDENTITY
- Original occult-industrial foundry built from soot-black iron, dark charcoal refractory stone, aged brass pressure fittings, dim cyan alchemical lamps, ember-orange furnace cores, and sparse pale steel highlights.
- Lean toward systemic environmental readability and material interaction rather than ornate decoration.
- Use a restrained shared palette, near-black one-pixel outlines, selective two-pixel shadow-side mass, compact three-value material ramps, and small luminous accent ramps.
- Keep floor values dark and quiet so characters, projectiles, pickups, telegraphs, Water, Brine, Oil, Fire, Metal Dust, and Steam remain readable above it.
- Preserve approximately 70–75% quiet traversable floor. Concentrate machinery, pipes, furnaces, vents, pistons, rails, and colored light near walls and sector boundaries.

MODULAR EXPANSION DESIGN
- Show three nested gameplay stages made from the same kit: a compact starting crucible, a middle foundry sector, and a larger outer pressure-ring sector.
- The player begins inside the smallest enclosed sector. At expansion events, the current wall shell fractures and collapses, revealing already-built modular floor sectors and grid-aligned connecting thresholds outside it.
- Expansion must look mechanically believable: broken wall caps, cracked threshold tiles, retracting brass braces, shattered refractory blocks, released steam, and small debris expose the next sector without changing camera, tile scale, or projection.
- Newly revealed sectors must connect cleanly to the existing floor and provide multiple broad movement loops rather than narrow maze corridors.
- Walls are structural boundaries and visual set dressing. Gameplay material reactions occur on floor tiles, floor channels, vents, and placed machinery—not on vertical wall surfaces.

CONCEPT-SHEET DELIVERABLES
1. One large assembled top-down arena preview showing the starting core and the outlines of two unlockable outer sectors.
2. A small three-step expansion diagram: CLOSED, WALL BREAK, EXPANDED. Use visual separation only; avoid written labels if the generator cannot render exact text.
3. A clean modular kit arranged separately from the arena preview, including:
   - 6–10 quiet floor variations;
   - floor edge and transition tiles;
   - straight walls, end caps, inner corners, outer corners, T-junctions, and cross-junctions;
   - closed gate, open threshold, cracked threshold, and broken-wall transitions;
   - intact, damaged, and shattered versions of the expansion wall;
   - oil gutter, Water/Brine channel, Metal Dust seam, drain, pressure vent, floor grate, and hazard socket tiles;
   - modular furnaces, boilers, piston banks, pipe clusters, brass tanks, winches, and cyan alchemical lamps in compact footprints;
   - sparse cosmetic debris and scorch decals that do not hide the navigation grid.
4. Demonstrate seamless joins and consistent edge rules. Each module must look reusable in different layouts rather than painted for one exact screenshot.

COMPOSITION AND READABILITY
- Keep the central combat spaces broad, dark, and visually calm.
- Use perimeter machinery and expansion thresholds to create orientation landmarks at north, east, south, and west without filling the floor with noise.
- Make walkable floor, solid walls, breakable expansion walls, open thresholds, decorative machinery, and material channels distinguishable by silhouette and value before color.
- Reserve red-orange for hostile danger and active heat. Reserve teal/cyan for player-readable alchemy and neutral machinery guidance. Do not prepaint enemy telegraphs or active combat hazards into the base tiles.
- Lighting may use restrained hard-edged pixel glow, but it must not blur pixel clusters or brighten the quiet combat floor excessively.

OUTPUT
- Produce an original high-resolution concept sheet that preserves exact source pixels when enlarged.
- No UI, HUD, characters, enemies, pickups, damage numbers, logos, text blocks, watermark, or mock game screenshot frame.
- This is environment-production guidance, not a finished single background plate. Favor clear modular construction over cinematic beauty.

AVOID
Pseudo-isometric view, top-down three-quarter view, diamond tiles, perspective walls, visible wall fronts, one monolithic rectangular background, radial decorative mandalas, ornate filigree across the walkable floor, noisy repeated tile patterns, realistic rendering, painterly brushwork, smooth gradients, blurry bloom, fractional pixel scaling, mismatched tile sizes, narrow maze corridors, baked-in material reactions, and direct visual copying of any existing game.
```
