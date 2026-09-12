## 2026-09-12 — Native health and armor values

Current health and rechargeable armor/shield values now render as native-resolution white PixelCode text with a one-screen-pixel dark shadow. Each label is centered on its actual filled bar width (including caps), with vertical centering and screen-pixel snapping after integer world scaling and letterbox offsets. Zero remains visible at the minimum-fill center; fractional resource values round up consistently with the existing HUD. Sprite bars remain on the internal canvas.

**74 native cases pass** (14 integrity + 10 historical expedition + 50 foundation). New alignment checks cover 0/1/25/50/99/100 values at 720p, 1080p, 1600 × 900 and 1280 × 1024. Native 50% 720p plus 1% and full 1080p captures were inspected: `smoke-resource-values-half.png`, `smoke-resource-values-one.png`, `smoke-resource-values-full.png` (ignored local outputs). See [[docs/HEALTH_ARMOR_HUD]].

## 2026-09-12 — Pixel health and armor HUD

Integrated the owner-supplied `HealthBar.png`, `ArmorBar.png` and `HealthArmorFrame.png` from `game_assets/sprites/UI/`. Bars use nine source slices (6/1/6 pixels across, three 4px rows). For each positive integer percentage, repeat the middle column that many times between intact caps; 0% draws no fill. Fractional positive percentages round up so a living sliver remains visible. The frame overlays the fills at (16,16) on the internal 640 × 360 canvas, after the camera transform. Health uses frame-local (40,16) through (151,27); armor uses (40,36) through (151,47), inclusive. Armor artwork displays the existing rechargeable Ward/Shield resource, not the separate damage-reduction stat. Other UI remains native-resolution. Tooltips are mapped to the new geometry; old bars remain as missing-asset fallback.

**73 native cases pass** (14 integrity + 10 historical expedition + 49 foundation). Pixel regressions cover 0/1/2/50/99/100%, unchanged source caps, widths, transparency and frame-over-fill layering. Full 720p and 1% 1080p captures were inspected; their HUD pixels were verified as exact 2×/3× blocks. See [[docs/HEALTH_ARMOR_HUD]].

## 2026-09-12 — Apply following camera to Archive and Garden

Corrected the camera scope following owner feedback: Drowned Archive and Glass Garden now follow the player with the same view and sprite sizes as Crucible Foundry. Their original backgrounds remain. Added all-arena camera/clamping/pointer regression coverage and selectable off-center combat smoke fixtures. 72 native cases pass; Archive and Garden captures inspected. Updated the current arena specification, status, matrix and decision records.

## 2026-09-12 — Arena direction and Foundry correction

Recorded the owner's simple Brotato-style arena direction; marked expedition redesign documents as historical experiments and corrected stale proposal, renderer and Forge routing. Restored the original Foundry background while retaining its following camera; matched character/Focus sprite presentation to the other arenas; removed test-layout interior collision, doors, consoles and damage rectangles. Old checkpoints discard retired fixtures. Native regression suite passes 71 named cases. See [[docs/ARENA_SIMPLIFICATION]] and [[docs/TESTING]].

## 2026-09-11 - Clean validation outputs before commit

Removed 48 untracked captures/logs, temporary metadata and one-off PowerShell/JavaScript export tools. Kept runtime assets, tests, source art and canonical evidence. Repaired vault references and added scoped ignore rules. 70 native cases pass after cleanup without producing another retained log.

## 2026-09-11 - Generate and integrate 48px Rune icons

Created 36 individually generated, transparent 48 x 48 pixel Rune icons. Added nearest-filtered native loading with prior-symbol fallback; preserved source masters, exact prompts and export tooling. Contact sheet and native Forge visually inspected; 70 cases pass including full icon coverage/transparency/render validation. [[docs/RUNE_PIXEL_ICONS]].

## 2026-09-11 - Add individual and bulk satchel upgrades

Added Upgrade one / U and Merge all / G with ingredient/result previews and one-step undo. Individual upgrades retain separate copies for different Foci; bulk merging cascades matching pairs to IV and preserves leftovers. Equipped/reserve builds remain untouched. Updated the owner's earlier socket-only rule. 69 native cases pass; native previews inspected. [[docs/SATCHEL_UPGRADES]].

## 2026-09-11 - Add Focus reserves, swaps and sales

Added the Foci management view with six equipped slots, two inactive reserves and build comparison. Purchases use reserves when equipped slots are full. Free swaps preserve builds; selling returns socketed Runes and refunds 50% of the paid price (12 Aether for starter/older Foci). Transactions include undo/redo and checkpoint preservation. Delete/Backspace now removes socketed Runes. 66 native cases pass; 720p/1080p renders inspected. [[docs/FOCUS_STORAGE_AND_SALES]].

## 2026-09-11 - Reduce Forge input travel

Added Enter/A quick equip with retained satchel focus, Space/X manual-placement jump and Home/R3 region switching. Installed Runes now upgrade directly from matching satchel ingredients, recursively combining lower tiers without staging sockets. Inspector previews ingredients and costs; each upgrade is one undo transaction. 62 native cases pass; 720p preview inspected. [[docs/FORGE_QUICK_ACTIONS]].

## 2026-09-11 - Redesign Prepare the Crucible and fix dropdown input

Aligned setup portraits, selectors, buttons and local tooltips with the new Forge style. Added exclusive dropdown hit testing so background controls cannot steal option clicks or receive dismissal clicks. All options have hover/focus descriptions; Blueprint paging exposes every Rune, and Mode now has a real dropdown. 59 native cases pass; native 720p/1080p captures inspected. [[docs/SETUP_COMPOSITION_IMPLEMENTATION]].

## 2026-09-11 - Implement approved Forge mockups

Integrated native Build/Shop views with horizontal tiered sockets, compact satchel, contextual Rune/payload inspector, explicit merge comparisons, spatial keyboard/controller navigation and isolated test results. Preserved transactional editing and purchases; gated hidden shop shortcuts and fixed Masterwork preview totals. Added approved filled Rune silhouettes with existing-symbol fallbacks and additional PixelCode sizes. 55 native cases pass; 720p/1080p captures inspected. [[docs/FORGE_COMPOSITION_IMPLEMENTATION]].

## 2026-09-10 - Forge composition mockups

Created four state-switching review fixtures with PixelCode and existing Focus art; exported eight 720p/1080p images. Reworked hierarchy, ordered sockets, nested payload, merge comparison and spacious Shop offers. Corrected observed footer/preview crowding, checked representative long labels and review navigation. Native harness rerun passes 50 cases. [[docs/FORGE_COMPOSITION_MOCKUPS]]. No game source changes; owner visual review pending.

## 2026-09-10 - Forge reference research

Visually compared Noita wand editing, Brotato shopping and Vampire Survivors level-up screens with the current Forge. Documented hierarchy, border-density and sequence-layout problems and proposed composition mockups before another implementation pass. [[docs/FORGE_UI_REFERENCE_RESEARCH]]. Documentation only; no new runtime tests or visual acceptance claim.

## 2026-09-10 — Focus/Rune foundations before Weaver selection

## 2026-09-10 - PixelCode font

Applied the user-requested installed PixelCode font globally, bundling regular/bold files in the project. Adjusted Forge copy for wider monospace text. 50 native tests pass; native Forge renders inspected.

## 2026-09-10 - Generated nine-slice Forge sprites

Created and integrated brass/iron panel, button, recessed socket and teal-selected socket artwork. Nine-slice rendering retains fixed corners while scaling edges and centers. Reduced compact borders to protect payload text; preserved merging, tiers, previews and hit targets. 50 native cases pass, including corner pixel comparison; 720p/1080p renders inspected. [[docs/FORGE_SPRITE_SKIN]].


## 2026-09-10 - Forge workbench and socket merging

Removed automatic satchel fusion; matching copies upgrade installed sockets only. Added tier labels/pips, merge glows/confirmation flash, unapplied before/after previews, connected payload cards with source tiers and costs, branch pagination and visible last-test results. Enlarged the selected Focus display and refined shop layout. 49 native cases pass; installed/merge renders inspected. See [[docs/FORGE_WORKBENCH]].


## 2026-09-10 - Fix Shatter render crash and redesign pixel UI

Shatter now supplies a display label; the central reaction producer derives a label when omitted. Added render regressions instead of relying only on combat-state assertions. Replaced painted UI surfaces with opaque square panels, quieter grid backgrounds, square bars, named/ranked Rune cards, clearer selection and new logic/element symbols. Fixed filtered inventory pagination and multiline button alignment. 47 native cases pass; inspected 720p Forge/combat and 1080p setup. See [[docs/PIXEL_UI_AND_RENDER_AUDIT]].


## 2026-09-10 - Arena foundation v2 implementation

Completed the delegated Focus/Rune-first work order: seven familiar elements, explicit safe Fields and optional Dangerous self-damage, seven useful Foci including paid Echo and finite Summon/Totem, eight revised Weaver rules, scoped parser/scheduler, group editor and Test Cast, affordable shop baseline and ranked upgrades. Preserved old saves in a separate namespace. Fixed free-boundary resale, ignored Summon prefixes, shared-source safety, Vey charge duplication and Lightning render lifetime. Native harness: 44 named cases passed. Four inspected v2 renders. Human naming/controller/balance sessions remain unrun. See [[docs/ARENA_FOUNDATION_IMPLEMENTATION]].


- Added [[docs/FOCUS_RUNE_FOUNDATION_RESEARCH]]: hazard and Mirror audit, primary-source research, seven proposed elemental jobs, seven proposed Focus roles, full current-item triage, plain descriptions, combo examples and validation/migration requirements.
- Recorded the explicit user decision: basic spells safe; optional high-risk self-damage. Runtime remains unchanged and still uses the prior owned-field damage rules.
- Superseded the prior 40-Rune target and Weaver-first sequence; marked earlier proposals accordingly and updated vault routing, authority records and current-priority sections.
- Documentation-only verification: local links, arithmetic and unchanged runtime checked. No new gameplay or human playtest claims; candidate names, cuts and mechanics remain proposals.

## 2026-09-10 — Arena Weaver and Rune research

- Recorded the user's fixed-arena priority and explicit preference for deep Noita-style programming; shelved further expedition work while retaining Stage A and its historical evidence.
- Added [[docs/WEAVER_RUNE_RESEARCH]] with reference comparisons, source limitations and an audit of eight Weavers, ten Foci, 33 Runes and the current one-main/one-payload compiler structure.
- Added [[docs/ARENA_WEAVER_RUNE_PROPOSAL]] with eight candidate identities, a shared Rune library, seven candidate additions, scoped v2 grammar examples, resource/ownership safeguards, migration concerns and playtest criteria.
- Updated vault routing, status, matrix, GDD notices and decision records. Candidate designs remain proposed; existing unanswered owner decisions are preserved.
- Verification: documentation-only change; no runtime code, staged files or prior test results changed by this research task. Document links, candidate counts and authority routing checked; no new native or human playtest claim.

## 2026-09-09 — Implement authored expedition Stage A

- Added a separate Expedition Prototype title entry (P / gamepad Y), seed selection, movement/camera, authored main/branch routes and overview map.
- Added three 180-second field fronts, 15-second evacuation, two-second safe introductions, auto-shot placeholder boss encounters, two frozen shelters, explicit sector departure, death and victory.
- Added independent `expedition.lua` checkpoints, front-start rollback, exact shelter restoration, once-only recovery/terminal handling, version validation, and write-failure retry protection through normal quit. Legacy run/profile progression remains separate.
- Reused the world/native-UI renderer and sprites/tiles. Weather windows and branch markers are placeholders; four-family combat, enemy pressure, economy, material effects and procedural generation remain later work.
- Verification: native harness PASS, 10 expedition cases and 14 legacy integrity cases; automated full run 791.65 simulated seconds; six inspected render captures in [[docs/TESTING]]. No physical-controller/human balance or device performance claim.

## 2026-09-09 — Lock expedition prototype v0.1 design

- Added [[docs/EXPEDITION_PROTOTYPE_V0_1]] under the user's explicit delegation, with fixed content scope, timing, routes, build/rarity rules, economy, recovery, weather, checkpoints, implementation stages, and measurable acceptance gates.
- Resolved the eight original rebuild questions and four dependent scope decisions as `EXP-01`–`EXP-12`, preserving historical owner answers and distinguishing prototype decisions from final 1.0 scope.
- Added [[docs/EXPEDITION_REFERENCE_RESEARCH]] from official Brotato, Vampire Survivors, and Noita descriptions; distinguished sourced observations from Cinderweave-specific tuning choices.
- Selected an authored graph with seeded placements before full CA/WFC terrain generation. Shortened the initial test run to roughly 13–15 active minutes, retaining three fronts, two shelters, and three bosses.
- Updated vault home, status, decision log, matrix, GDD/research routing, and testing documentation. No runtime changes or new runtime validation; rebuild stages and playtests remain pending.

## 2026-09-09 — Legacy run-integrity fixes

### Fixed

- Made death and final rewards terminal and idempotent; stopped same-update pickups and wave completion from overriding results.
- Made nested triggered kills award one drop set and boss Seal; stopped burn/Acid ticks refreshing their own durations.
- Queued every earned Insight, blocked wave exit until choices finish, and corrected cumulative wave/result accounting.
- Reapplied persistent Masterwork bonuses during compilation and rejected repeat awakening.
- Added version-2 Forge/start-of-Surge checkpoints with run resources, RNG, materials, and map interaction state. Mid-combat Continue restarts the saved Surge without retaining later gains. Older untagged saves conservatively restart their recorded Surge.
- Preserved Forge edits and unlocked offers across Continue. Included rerolls, locks, evolution, and RNG in economic undo/redo; prioritized lock-button hit testing and fixed the preview button returning to title.
- Kept Test Chamber activity out of progression and real run saves. Isolated test/smoke persistence in memory, added save-error feedback, and corrected the field manual Return action.

### Verification

- LÖVE 11.5 native harness: `CINDERWEAVE_TEST_PASS`, including `CINDERWEAVE_INTEGRITY_PASS 14 cases`.
- Title and normal-Forge rendering smoke tests passed; both screenshots inspected.
- No expedition rebuild, map-navigation change, formula-language expansion, or new balance target is included.

## 2026-08-17 — Priority bounded-expedition rebuild plan

### Added

- Added `docs/BOUNDED_EXPEDITION_REBUILD.md` as the priority design record for the seeded three-front expedition, untimed shelters, four attack families/elements, weapon rank and rarity model, landmark functions, economy, and hybrid procedural-generation pipeline.

### Changed

- Routed the vault home, project status, decision log, implementation matrix, legacy GDD, and open-question workbook to the new priority design track.
- Marked the current executable and staged art milestones as legacy references until the smaller rebuild prototype contract is accepted.

### Verification

- Documentation-only change; runtime tests were not required.
- Obsidian links and the edited Markdown diff were checked locally.

## 2026-08-14 â€” Simplified Selected Weaver details
### Changed
- Removed the Role label and value from the Selected Weaver panel.
- Moved Starting Build upward so the identity description and build guidance remain inside the card without clipping.## 2026-08-14 Ã¢â‚¬â€ Removed setup Summary panel
### Changed
- Removed the read-only Run Summary panel from Prepare the Crucible to eliminate lower-section crowding.
- Expanded the Selected Weaver details panel and Run Parameters panel across the freed horizontal space.
- Increased selector widths and Temper control spacing so values and helper text have room to read without clipping.## 2026-08-14 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Prepare the Crucible reference UX pass
### Changed
- Reworked setup into a full-width eight-Weaver carousel followed by aligned Selected Weaver, Run Parameters, and Summary panels.
- Added stable portrait-card sizing, stronger selected-card cyan treatment, restrained bronze normal states, and orange Enter Surge emphasis.
- Reorganized Arena and Blueprint on the first selector row, Contract and Temper on the second, and Mode on the third to match the supplied UX brief.## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Weaver card baseline alignment
### Fixed
- Added visible-foot baseline compensation for the transparent padding differences in the eight 96 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 96 Weaver cells.
- Lowered the setup portrait into the identity card and aligned every carousel Weaver to one shared sprite baseline above its name and title.
- Preserved the gameplay `drawWeaver` anchor and scoped the compensated anchor to the setup UI.
### Verification
- Cell bounds measured from `weaverModels-Sheet.png`; visible bottoms range from 89 to 91 pixels within each 96-pixel cell.# Changelog
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Updated Weaver sprite sheet integration
### Changed
- Switched the Weaver atlas from `game_assets/sprites/weavers.png` to `game_assets/sprites/weaverModels-Sheet.png`.
- Configured the new sheet as a 4 by 2 atlas with 96 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 96 cells and nearest-neighbor filtering, matching the agreed pixel-art production contract.
### Verification
- Confirmed the updated sheet is 384 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 192 pixels, yielding eight 96 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 96 Weaver cells.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Prepare the Crucible layout cleanup
### Fixed
- Reordered the left Weaver identity card so the model image appears above the Weaver name and type.
- Changed the carousel layout so the selected Weaver remains in the center slot while adjacent models wrap around it.
- Replaced decorative Unicode arrows, diamonds, dropdown markers, and symbols with ASCII labels such as PREV, NEXT, ARENA, MODE, MINUS, PLUS, BACK, and ENTER SURGE.
### Verification
- Love2D automated runtime harness: PASS.
- Prepare the Crucible setup smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Prepare the Crucible reference layout
### Changed
- Refined the setup screen to match the approved composition with a tall left Weaver identity card, a broad horizontal carousel, and the selected Weaver emphasized at the right side.
- Reorganized run parameters into a single Arena/Contract/Blueprint row plus a Mode/Temper row.
- Added the reference-style bottom action bar with Back, contextual guidance, and Enter Surge.
### Verification
- Love2D automated runtime harness: PASS.
- Prepare the Crucible setup smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Prepare the Crucible UX redesign
### Changed
- Replaced the dense multi-row Weaver card grid with a horizontal Weaver carousel and previous/next controls.
- Added a persistent left-side Weaver details panel showing the selected model, title, description, role, and selection context.
- Replaced stacked Arena, Contract, and Blueprint toggles with compact dropdown selectors; Blueprint dropdowns show a focused window around the current selection.
- Added left/right keyboard navigation for the Weaver carousel and Escape to close an open selector.
### Verification
- Love2D automated runtime harness: PASS.
- Prepare the Crucible setup smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Foundry interactive elements
### Added
- Added two proximity-interactive doors, two powered consoles, and two animated slag-vent hazard strips to the Foundry map metadata.
- Added E and gamepad X interaction dispatch, door collision opening/closing, console state toggles, hazard animation, and cooldown-based player damage.
- Added runtime self-test assertions for interactive metadata, door toggling, open-door walkability, and console power state.
### Verification
- Love2D automated runtime harness: PASS.
- Crucible Foundry smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Native 32ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â32 Foundry tiles
### Changed
- Replaced the previous generated-atlas crop with the project-native `game_assets/tilesets/Tile.png` and `Wall.png` files.
- Rebased the central arena display grid to 30ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â16 native 32ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â32 tiles, covering the 960ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â512 central arena surface within the 1280ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â720 world.
- Kept nearest-neighbor filtering and aligned the same 32ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â32 perimeter grid with player collision checks.
### Verification
- Love2D automated runtime harness: PASS.
- Crucible Foundry smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Manual Crucible Foundry floor-and-wall tiling
### Added
- Added `game_assets/environment/crucible-foundry-tileset.png` from the supplied atlas.
- Added a deterministic 60ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â33 arena grid of 16ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â16 logical tiles at the existing central-arena footprint.
- Selected one floor source rect and one brass-framed wall source rect from the atlas, cached as nearest-filtered quads.
- Connected the tile perimeter to the same movement collision contract so the visible wall border and blocked movement agree.
### Changed
- The Foundry combat world now calls `Map:drawTileset()` instead of drawing the composite blueprint image when the tileset is available. The blueprint remains a fallback only.
### Verification
- Love2D automated runtime harness: PASS.
- Crucible Foundry smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Crucible Foundry collision metadata
### Added
- Metadata-driven solid-tile collision for the Foundry placements, including furnaces, pipes, consoles, and destructible cracked walls.
- Room and portal-based walkable boundaries for the 1280 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 720 world.
- Axis-separated player movement resolution that slides along valid edges and prevents crossing solid placements or leaving the connected room graph.
### Verification
- Foundry center, furnace, pipe, outer-boundary, and clear-movement assertions added to the automated self-test.
- Love2D automated runtime harness: PASS.
- Crucible Foundry combat smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Full-window presentation and display modes
### Changed
- Corrected the fullscreen/windowed presentation so the 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 360 world canvas is centered and enlarged only by integer multiples, with intentional letterboxing when a windowed client area is not an exact multiple.
- Added persistent Windowed, Borderless Fullscreen, and Fullscreen modes with runtime switching from the settings screen.
- Borderless Fullscreen uses the desktop surface without a title bar; Fullscreen uses the displayÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢s exclusive mode; Windowed restores the last windowed dimensions.
### Verification
- Love2D automated runtime harness: PASS.
- 1920 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 1080 high-resolution smoke test: PASS.
- Settings-screen smoke test: PASS.
- `git diff --check`: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Two-pass 640ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â360 world renderer
### Added
- A 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 360 nearest-filtered internal world canvas for the 1280 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 720 Foundry world.
- Integer-centered canvas scaling to the window, with letterboxing where the window is not an exact multiple.
- A separate native-resolution UI pass so HUD values, labels, tooltips, menus, and other text are not rendered through the coarse world canvas.
### Changed
- World camera transforms and mouse aiming now operate through the internal viewport while UI hit-testing remains on the native virtual/UI layout.
### Verification
- Love2D automated runtime harness: PASS.
- Combat smoke test after two-pass rendering: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Larger Crucible Foundry world and viewport camera
### Changed
- Reframed the Foundry map as a 1280 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 720 logical world, twice the 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 360 viewport in both axes, so the player can traverse a larger environment while retaining the existing character sprite scale.
- Added a clamped player-follow camera transform, world-space mouse aiming conversion, and larger-world arena bounds for Foundry combat and enemy spawning.
- Replaced the 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 360 map export with `game_assets/environment/crucible-foundry-large-world-1280x720.json`, including viewport metadata and the expanded 64 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 36 tile grid.
### Verification
- Love2D automated runtime harness: PASS.
- Crucible Foundry combat smoke test: PASS.
## 2026-08-14 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Crucible Foundry expanded-center map slice
### Added
- A deterministic 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 360 logical Crucible Foundry map module with a 32 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 18 grid, room bounds, portals, tile types, tile placements, spawn points, and collision metadata.
- A portable JSON export at `game_assets/environment/crucible-foundry-expanded-640x360.json`.
- An expanded-center Foundry blueprint backdrop with the central combat chamber substantially larger than the surrounding utility rooms.
### Changed
- The runtime loads the expanded Foundry blueprint with nearest-neighbor filtering and uses the expanded center bounds for Foundry movement and enemy spawning while retaining the existing illustrated fallback if the new asset is unavailable.
### Verification
- Love2D automated runtime harness: PASS.
- Foundry combat smoke test: PASS.
- Exported JSON parse and 32 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 18 grid validation: PASS.

## 2026-08-05 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Answer audit and modular Crucible Foundry direction

### Added

- A dated readiness audit for the first 35 answered workbook entries, including no-input work packages, remaining dependencies, UI/UX boundaries, and the recommended piece-by-piece pixel conversion order.
- A production-oriented Crucible Foundry prompt covering a true top-down modular tileset, nested expansion sectors, shattering wall transitions, floor-only material interaction, and required module families.

### Changed

- The workbook now reports a partially answered state and preserves the Foundry follow-ups under `CORE-09`, `ART-01`, `ART-07`, and `ART-08`.
- Pixel production, asset pipeline, status, implementation matrix, and decision log now identify Crucible Foundry as the first modular pixel-environment vertical slice rather than a future replacement plate.
- Status and decision routing now distinguish 35 Answered entries from 72 Unanswered entries and keep deferrals and roster-dependent answers gated.

### Verification

- Documentation links, answer counts, and the modular prompt record were reviewed. No runtime code or asset consumption changed, so the latest executable and render verification results remain unchanged.

## 2026-08-04 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Centralized open-question workbook

### Added

- A dedicated `open-questions/` vault folder with one canonical [[open-questions/OPEN_QUESTIONS]] workbook and an `attachments/` location for user-supplied images, sketches, audio, spreadsheets, and other decision references.
- Answer fields for the original ten gameplay gates plus currently unresolved Weaver identity, naming, pixel production, Formula, balance, arena, progression, UX, accessibility, audio, platform, technical, business, and post-launch choices.
- Explicit answer states and a resolution protocol that separates an accepted answer from completed implementation.

### Changed

- Vault home, contributor routing, project status, GDD Section 43, implementation matrix, codebase map, decision log, root README, and repository routing now point to the canonical workbook.
- `docs/OPEN_QUESTIONS.md` is now a compatibility redirect and contains no duplicate decisions.

### Verification

- Canonical question and attachment paths were checked, old active links were removed, and the unchanged executable state was preserved.
- No question was answered and no prototype fixture was promoted to a decision.

## 2026-08-04 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Pixel-art production standard

### Added

- Canonical [[docs/PIXEL_ART_PRODUCTION_STANDARD]] covering the 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 360 integer-scaled world target, native-resolution information UI, asset-family cells and occupied bounds, palette/cluster rules, motion policy, environment hierarchy, conversion workflow, and quality gates.
- A whole-game style reference and separate Crucible Foundry, Drowned Archive, and Glass Garden pixel-art references under `assets/pixel-style-reference/`.

### Changed

- Pixel art is now the required final direction for every asset family; the current illustrated runtime families are explicitly transitional fallbacks during piece-by-piece conversion.
- Weavers are identified as the next conversion family under a 96 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 96 cell and bottom-center-anchor contract.
- The vault home, contributor rules, GDD, pipeline, implementation matrix, status, codebase map, and decision log now distinguish the accepted production destination from the currently executable hybrid renderer and assets.

### Verification

- Documentation and the four reference-image paths were checked. No runtime code or current asset consumption changed, so automated and render-smoke results remain unchanged.
- Open gameplay questions remain unresolved.

## 2026-08-04 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Pixel Focus bases and cast animation

### Added

- A nearest-filtered 10 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 1 pixel Focus base strip with ten 64 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 64 runtime cells.
- Ten named six-frame cast strips, each using six 64 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 64 cells in left-to-right playback order.
- A shared Focus animation state that drives both the orbiting device and its HUD icon on every successful cast.

### Changed

- Focus drawing now transforms the complete active frame as one square quad, preserving the existing player orbit and local axial rotation without synthesizing rotated pixel frames.
- Ordinary casts play frames 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ6 once and return to base; Beam holds frame 6 until its persistent 0.44-second visual ends.
- The prior painted Focus atlas remains a safe base fallback, while missing cast strips fall back to the corresponding pixel base cell.
- Removed the legacy dark orbit ring that was drawn over each Focus sprite; the procedural shape remains only as a missing-asset fallback.

### Verified

- All eleven supplied sheets passed their fixed-size contracts: one 640 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 64 base strip and ten 384 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 64 cast strips.
- Automated Love2D checks passed base/cast atlas counts, ordinary one-shot playback, Beam final-frame holding, and all prior gameplay coverage.
- The combat render smoke passed and was visually inspected for pixel Focus orbit/HUD rendering and preserved whole-quad rotation.
- The post-removal combat capture was inspected to confirm that orbiting Focus artwork is no longer crossed by a dark circular overlay.
- Open design questions remain unchanged.

## 2026-08-02 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Installed Rune fusion and Satchel sales

### Added

- Drag-and-drop Rune placement in the Forge, including an explicit green rank-up target when the Satchel Rune and installed Rune have the same identity and rank.
- A selected-Rune Sell action that returns 50% of the Rune's current base value, scaled by rank; installed Runes must be removed to the Satchel before sale.
- Market guidance that identifies an installed matching socket after purchase instead of implying that equipped Runes auto-fuse.

### Changed

- Click-to-place remains available alongside dragging, and both input paths share the same install, swap, merge, preview, tooltip, and Formula recompilation rules.
- Forge undo/redo snapshots now include the Aether bank, offers, Principles, and Seals so economy edits restore coherently.

### Verified

- Automated Love2D checks passed drag-to-merge, exact sale credit, sale undo, and all prior gameplay coverage.
- The updated Forge capture was regenerated and visually inspected at 1280 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 720.
- Open design questions remain unchanged.

## 2026-08-02 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Bounded projectiles, elemental parity, and Formula clarity

### Added

- Explicit distance budgets and eased launch/cruise/falloff motion for player and enemy projectiles, small curved trajectories, Mortar visual arcs, a 720 player-projectile cap, and a 150 enemy-projectile cap.
- Painted material-field and field/status atlases covering nine ground materials through eight cells, player/elite sigils, Wet/Frozen/Acid marks, hostile hazards, neutral warnings, and cast targets.
- Ember burn, Acid damage-over-time, Brine same-hit Wet setup, Force frozen-target bonus, and capped non-recursive Storm conduction.
- Counted spatial Aether rendering above 40 pickups and a lower ordinary active-enemy pressure curve.
- [[docs/FORMULA_LANGUAGE|Formula language and combat identities]] as the canonical runtime-rule note.

### Changed

- Formula compilation separates the main cast from triggered damage and executes Attack, Effect, condition, Trigger, Chain, and post-Chain Effect in visible left-to-right order.
- `If Wet` after an Attack is an implicit `On Hit` Trigger, so `Pulse > Brine > If Wet: Storm > Chain` works as written.
- The Forge now uses Attack/Effect/Modifier/Trigger/Support (`A/E/M/T/S`) terms, exact execution sentences, maximum range, concrete Market copy, and short Focus roles/passives/pairings.
- All ten listed Focus passives are data-driven and active, including Graven Shield Ward +40% and Pilgrim Bell area/push +25%.
- Repeated material circles, per-cell hostile brackets, polygon hazard diamonds, the player ring, and generic elite/status rings are replaced by authored raster-first effects with thin danger boundaries retained as a secondary accessibility cue.

### Verified

- Automated Love2D suite passed exact compile and runtime execution checks for both playtest Formula examples, non-Storm damage floors, launch acceleration, range expiry, projectile caps, and bounded Storm conduction.
- Combat, Forge, Graven Shield tooltip, and staged VFX captures were regenerated and visually inspected.
- Built-in image generation supplied both new atlases; exact prompts and source/runtime/preview paths are recorded in [[docs/ART_ASSET_PIPELINE]].
- Open design questions remain unchanged.

## 2026-08-02 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Combat feedback, material effects, and camera polish

### Added

- Eight-effect combat-feedback atlas for enemy bolts, rush trails, boss slams, boss beams, Focus charge, hit sparks, elite auras, and boss-phase eruptions.
- Animated type-specific fire, acid, water, brine, ice, steam, oil, resin, and metal surface details with enemy-ownership region contours and armed-hazard countdowns.
- Visible charge states for rush and ranged-acid enemies, segmented elite auras, persistent boss-phase aura, and separate boss attack-resolution effects.
- Capped world-only camera trauma plus brief cast, hit, Ward, damage, boss-attack, and phase-transition color feedback.
- Screen Shake and Combat Flashes controls, with Settings & Audio available from the pause menu.
- Charge, enemy-attack, and boss-slam cues, bringing the procedural bank to eighteen semantic effects.

### Changed

- Enemy circles, lines, and cones now use toothed, edged, filled, and striped geometry instead of a single generic outline.
- Enemy projectiles use illustrated red-orange bolts with travel trails; Focus devices expose a cool charge halo immediately before and after casting.
- The HUD remains stationary while the illustrated world, materials, enemies, and telegraphs receive camera impulse.
- Profile loading now merges stored settings into current defaults so new presentation controls appear safely on older profiles.

### Verified

- Automated Love2D runtime suite passed, including combat-feedback atlas/audio checks and zero/capped shake/flash assertions.
- Settings, ordinary combat, final-boss combat, and dedicated staged-VFX captures passed and were visually inspected.
- Open design questions remain unchanged.

## 2026-08-02 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Illustrated world, textured UI, and layered audio

### Added

- Three illustrated arena plates, an occult-industrial workshop backdrop, and a repeatable hammered-iron UI texture.
- Illustrated atlases for all ten Focus chassis, five specialists, and three final bosses.
- An eight-effect impact atlas for cast, hit, Ward, reaction, hazard, and Masterwork feedback, bringing the runtime total to sixteen additive effects.
- Arena-aware synthesized music with bed, pulse, pressure, and boss layers, plus expanded cast, combat, economy, danger, progression, and result cues.
- Separate Master, Music, and Sound Effects controls in the redesigned settings surface.

### Changed

- Combat now composes illustrated world plates, low-opacity arena ambience, animated overlapping material regions, tactical overlays, character cutouts, and additive impacts.
- Title, setup, settings, Forge, results, Codex, and combat HUD surfaces now use textured panels, inset frames, rivets, accent rails, and beveled controls.
- Focus art now appears in the Forge, Salvage Market, combat orbit, and HUD; specialists and bosses use travel-facing illustrated cutouts.
- Audio routing now crossfades by menu, Forge, combat pressure, boss, pause/Insight, and result state.

### Verified

- Automated Love2D runtime suite passed.
- Title, settings, setup, Forge, tooltip, combat, Glass Garden world, Drowned Archive boss, and 1920 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 1080 captures passed and were visually inspected.
- Built-in image generation supplied the new source plates and atlases; chroma-key character sheets were converted with the documented helper and retained for provenance.

## 2026-08-02 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Forge visual grammar and directional facing

### Added

- Distinct procedural symbols for every current Rune mechanic, with class-colored frames, F/E/V/L/U badges, and visible rank pips.
- Forge class filters, legal-next-socket highlighting, trigger-payload brackets, compact formula recipes, and a live result preview before placement.
- Compact DMG, CAST, MANA, and HEAT cards for both installed and previewed formulas.
- Automated coverage for travel-direction facing, gap rejection, and valid socket-placement compilation.

### Changed

- Forge and Salvage Market help now favors short effect, fit, cost, and outcome lines over generalized prose.
- Player and routine-enemy cutouts now flip from actual horizontal travel and keep their last facing while idle or moving vertically.
- Rune shop offers now use the same visual vocabulary as the Rune satchel.

### Fixed

- Prevented installing into a later socket before prior sockets, which could create a non-iterable gap in the formula table.
- Scoped socket controls by Focus row so acquiring a newer Focus no longer blocks editing an earlier Focus.
- Replaced unsupported arrow glyphs in runtime copy with the supported `>` formula separator.

### Verified

- Automated Love2D runtime suite passed.
- Combat, Forge, and selected-Rune placement-preview captures passed and were visually inspected.

## 2026-08-01 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Native-resolution and contextual UI pass

### Fixed

- Removed final-frame nearest-neighbor upscaling of the fixed 1280 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 720 canvas, which pixelated the complete UI in larger windows.
- Corrected misleading Vitality help that referred to unimplemented evasion and stated the Armor/Ward damage order incorrectly.
- Corrected Forge lock help to match its current-visit lifetime and Test Chamber cadence displays to include reset, repeat, Haste, and Stability modifiers.

### Changed

- Rendering now draws virtual-layout content directly to a high-DPI-aware native framebuffer with smooth lines, linear image filtering, and glyph density derived from both layout and system DPI scale.
- Salvage Market cards expose Rune cast costs, Focus capacities, and Principle purpose before hover.
- Market hover help now states exact draw-weight factors, rarity, price, lock/reroll behavior, purchase destination, socket fit, and post-purchase Aether.
- Setup, Insight, combat HUD, Focus, Rune, Codex, and settings help now describes implemented numerical behavior instead of relying on general labels.
- Weaver cards, arena selectors, Focus chassis help, and known Masterwork records now distinguish current executable behavior from authored target rules that remain unwired.
- Contract help now states that selection is stored but completion/reward evaluation is not implemented, and boss HUD help reports the shared prototype kit instead of authored boss flavor as if it were executable.
- Removed nonfunctional screen-shake and UI-scale rows from the visible Settings menu.

### Verified

- Automated Love2D runtime suite passed.
- Combat, Forge, setup, Rune-tooltip, and 1920 ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â 1080 rendering captures passed and were visually inspected.

## 2026-08-01 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Static-sprite deformation art pass

### Added

- Original chunky cartoon replacement atlases for all eight Weavers and twelve routine enemies.
- Simplified eight-effect atlas with bold geometric reads at game scale.
- Bottom-anchored idle breathing, movement squash/stretch, directional lean, desynchronized enemy steps, and hit compression.
- Versioned copies of the superseded painterly sources and runtime atlases under `game_assets/source/`.

### Changed

- Runtime sprites now use independent X/Y scaling around their bottom-center anchor.
- Art direction now treats one static cutout plus code deformation as the default locomotion model.
- Combat, setup, Forge, and tooltip verification captures were regenerated and inspected.

## 2026-08-01 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Initial illustrated asset and tooltip pass

### Added

- Eight normalized playable-Weaver sprites and twelve normalized routine-enemy sprites.
- Eight-effect additive atlas covering Needle, Ember, Frost, Storm, Acid, Brine, Overload, and Aether.
- Safe atlas loader with fixed data maps and procedural shape fallbacks.
- Resolution-aware tooltip queue with clamped, layered presentation.
- Contextual explanations across setup, title actions, combat resources, Focus states, Forge formulas/economy, Codex entries, settings, and Insights.
- Setup and tooltip rendering smoke modes plus inspected art preview sheets.

### Changed

- Weaver selection cards now use illustrated portraits and a compact information hierarchy.
- Routine enemies, the player, projectiles, pickups, impact bursts, Overload, and Forge preview now use runtime art.
- Mouse hover coordinates now respect virtual-canvas scaling.

## 2026-08-01 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Dedicated Obsidian vault

- Moved the canonical `docs/`, mockup attachments, verification captures, status, decision log, and Obsidian configuration under `projectroot/obsidian`.
- Kept Love2D runtime files at the project root.
- Added a root contributor-routing file and updated all project/vault links.
- Preserved every unresolved Section 43 question without changing its fixture or status.

## 2026-08-01 ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Playable Love2D systems prototype

### Added

- Love2D 11.5 project configuration and callback entry point.
- Complete title, setup, combat, Insight, Forge, pause, result, Codex, settings, help, and Test Chamber flows.
- Shape-only rendering and canonical color language.
- Eight Weavers, ten Focus chassis, 33 Runes, Principles, Masterworks, three arenas, routine enemies, specialists, elites, bosses, and Contracts.
- Deterministic formula compiler with triggers, payloads, mana, Strain, and Overload.
- Coarse field-alchemy grid and canonical reactions.
- Twelve-Surge director, Aether economy, Forge shop, locks, rerolls, formula editing, preview, undo/redo, and saves.
- Daily, Endless, Custom, and Standard mode entry points.
- Runtime-generated audio cues.
- Automated runtime tests and combat/Forge rendering smoke modes.
- Obsidian vault configuration, status, codebase map, implementation matrix, decision log, testing record, and discussion-gated open questions.

### Constraints retained

- No sprites are loaded.
- GDD Section 43 questions remain unanswered.
- Local co-op and mod support remain outside the 1.0 critical path.

### Fixed during final verification

- Returning projectiles now use the compiled `return` vector and visibly reverse toward the Weaver.
- Divided elites split at half health while preserving their remaining health budget.
- Boss overtime now advances by simulation time rather than an assumed frame rate.
- The Forge Rune-inventory instruction no longer collides with the market border.
