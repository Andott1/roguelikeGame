---
type: test-record
updated: 2026-09-12
tags:
  - testing
  - verification
---

# Testing and verification

## 2026-09-12 — Native health and armor values

Current health and rechargeable armor/shield values now render as native-resolution white PixelCode text with a one-screen-pixel dark shadow. Each label is centered on its actual filled bar width (including caps), with vertical centering and screen-pixel snapping after integer world scaling and letterbox offsets. Zero remains visible at the minimum-fill center; fractional resource values round up consistently with the existing HUD. Sprite bars remain on the internal canvas.

**74 native cases pass** (14 integrity + 10 historical expedition + 50 foundation). New alignment checks cover 0/1/25/50/99/100 values at 720p, 1080p, 1600 × 900 and 1280 × 1024. Native 50% 720p plus 1% and full 1080p captures were inspected: `smoke-resource-values-half.png`, `smoke-resource-values-one.png`, `smoke-resource-values-full.png` (ignored local outputs). See [[docs/HEALTH_ARMOR_HUD]].


## 2026-09-12 — Pixel health and armor HUD

Integrated the owner-supplied `HealthBar.png`, `ArmorBar.png` and `HealthArmorFrame.png` from `game_assets/sprites/UI/`. Bars use nine source slices (6/1/6 pixels across, three 4px rows). For each positive integer percentage, repeat the middle column that many times between intact caps; 0% draws no fill. Fractional positive percentages round up so a living sliver remains visible. The frame overlays the fills at (16,16) on the internal 640 × 360 canvas, after the camera transform. Health uses frame-local (40,16) through (151,27); armor uses (40,36) through (151,47), inclusive. Armor artwork displays the existing rechargeable Ward/Shield resource, not the separate damage-reduction stat. Other UI remains native-resolution. Tooltips are mapped to the new geometry; old bars remain as missing-asset fallback.

**73 native cases pass** (14 integrity + 10 historical expedition + 49 foundation). Pixel regressions cover 0/1/2/50/99/100%, unchanged source caps, widths, transparency and frame-over-fill layering. Full 720p and 1% 1080p captures were inspected; their HUD pixels were verified as exact 2×/3× blocks. See [[docs/HEALTH_ARMOR_HUD]].


## 2026-09-12 — Following camera in all three arenas

**72 named cases pass** (14 integrity + 10 historical expedition + 48 foundation), plus built-in assertions through native LÖVE 11.5. The regression first failed on Archive's old sprite/camera scale. All three arenas now pass center/movement offsets, world-edge clamping, pointer-to-world conversion and equal displayed sprite-size checks. Actual draw-size comparison was updated for the shared camera.

Native smoke captures with the player at x=800 were inspected at 1280 × 720: `smoke-archive-camera.png` and `smoke-garden-camera.png` (ignored local outputs). Each shows its own background through the following camera, with the player centered despite being off the world's center. Reproduce with `CINDERWEAVE_SMOKE=1`, `CINDERWEAVE_SMOKE_ARENA=2` or `3`, `CINDERWEAVE_SMOKE_PLAYER_X=800`, and an output path in `CINDERWEAVE_SMOKE_OUTPUT`. Saves remain isolated in memory. Physical-controller feel and full-run performance are not established by these checks.

## 2026-09-12 — Simple Foundry arena

Native LÖVE 11.5 `CINDERWEAVE_TEST=1`: **71 named cases pass** (14 integrity + 10 historical expedition + 47 foundation), plus built-in assertions. Updated Foundry checks reject retired furnace/side-wall collision and vent metadata. The integrity checkpoint test verifies legacy map fixtures are discarded. The new foundation case checks horizontal traversal across former barriers, no test-vent damage, retained following-camera offsets, the original Foundry background path, and actual Weaver/Focus/enemy draw sizes relative to the other arenas.

Native `CINDERWEAVE_SMOKE=1` completed successfully; `smoke-foundry-corrected.png` is an ignored local capture, visually inspected at 1280 × 720. Original Foundry plate, open center and matched sprite presentation are visible. Camera and movement boundaries have executable checks; physical-controller feel, owner visual acceptance and full-run performance remain unverified. See [[ARENA_SIMPLIFICATION]].

## 2026-09-11 - Cleanup verification

Owner-requested cleanup removed 48 untracked screenshots/logs, metadata and one-off scripts. Native `CINDERWEAVE_TEST=1` through LÖVE 11.5 still passes **70 named cases** (14 integrity + 10 expedition + 46 foundation), plus built-in assertions. Results were read directly without retaining another raw log. Earlier removed outputs are labelled as historical; test source and retained canonical evidence remain available. Generated captures/logs are ignored by Git.

## 2026-09-11 - Rune pixel icons

**70 named cases pass** (14 integrity + 10 expedition + 46 foundation): `rune-pixel-icons-tests.txt` (local validation output; removed during cleanup). Every gameplay Rune is tested for an existing transparent 48px PNG, nonempty artwork, nearest filtering and both native Rune rendering paths. End Group's fallback is exercised. Full 36-icon contact sheet and `rune-pixel-icons-forge.png` (local validation output; removed during cleanup) visually inspected. [[RUNE_PIXEL_ICONS]] records paths and limits.

## 2026-09-11 - Satchel upgrades

**69 named cases pass** (14 integrity + 10 expedition + 45 foundation), plus built-in assertions: `satchel-upgrades-tests.txt` (local validation output; removed during cleanup). Three new cases verify cascading pairs/leftovers, exact identity, installed/reserve preservation, all-filter scope, individual copy preservation, tier IV cap, donor selection, undo/redo, controller activation, paginated preview and view isolation. Native 720p individual/bulk previews inspected: `satchel-upgrade-one.png` (local validation output; removed during cleanup), `satchel-merge-all.png` (local validation output; removed during cleanup). Rules: [[SATCHEL_UPGRADES]].

## 2026-09-11 - Focus reserves and sales

**66 named cases pass** (14 integrity + 10 expedition + 42 foundation), plus built-in assertions: `forge-storage-tests.txt` (local validation output; removed during cleanup). Four new cases cover capacity refusal without spending, saved reserves/prices, controller swaps with preserved builds, inactive reserve casting, storage/equipping, returned Runes, sale/purchase undo/redo, last-equipped protection and Delete/Backspace view isolation. Management renders inspected at 720p/1080p: `forge-storage.png` (local validation output; removed during cleanup), `forge-storage-1080.png` (local validation output; removed during cleanup). Rules and remaining playtests: [[FOCUS_STORAGE_AND_SALES]].

## 2026-09-11 - Forge quick actions

**62 named cases pass** (14 integrity + 10 expedition + 38 foundation), plus built-in assertions: `forge-quick-actions-tests.txt` (local validation output; removed during cleanup). New cases cover repeated quick equip and focus retention, manual-placement jump, capacity refusal, recursive upgrade ingredients, exact-tier preference, incomplete-recipe refusal, installed-Rune preservation, tier IV and complete undo/redo. Native 720p ingredient/cost preview inspected: `forge-quick-upgrade.png` (local validation output; removed during cleanup). See [[FORGE_QUICK_ACTIONS]]. Physical-controller playtesting remains unrun.

## 2026-09-11 - Prepare the Crucible redesign

**59 cases pass** (14 integrity + 10 expedition + 35 foundation), plus built-in assertions: `setup-composition-tests.txt` (local validation output; removed during cleanup). Four new cases verify dropdown priority over overlapping controls, outside-click consumption, all option hover descriptions and popup/tooltip bounds, full Blueprint paging, keyboard/controller confirmation/cancellation and Temper limits. Setup plus Arena/Blueprint tooltips inspected at 720p/1080p. See [[SETUP_COMPOSITION_IMPLEMENTATION]] for captures and controls. Physical-controller testing remains unrun.

## 2026-09-11 - Native Forge composition

**55 named cases pass** (14 integrity + 10 expedition + 31 foundation), plus built-in assertions. `forge-composition-tests.txt` (local validation output; removed during cleanup). Five new cases cover hidden shop shortcuts and preserved context, paged inventory indices/merge undo, controller selection/removal, twelve-slot/structural/invalid-program access, and Masterwork preview equivalence. Native payload, Shop, merge and long-label capacity captures inspected at 720p/1080p; details and exact evidence in [[FORGE_COMPOSITION_IMPLEMENTATION]]. Physical-controller testing and owner evaluation of the native UI remain unrun.

## 2026-09-10 - Forge composition mockups

[[FORGE_COMPOSITION_MOCKUPS]] records eight 720p/1080p browser renders, visual inspection and scoped layout/navigation checks. PixelCode loaded; sampled text fit, footer separation, payload/control spacing, representative long labels and keyboard focus checks passed. These are static fixtures, not LÖVE editor interaction tests. Native harness rerun passes 50 named cases plus built-in assertions: `native-regression.txt` (local validation output; removed during cleanup). No game source changes. Physical-controller and owner usability evaluation remain pending.

## 2026-09-10 - PixelCode font

PixelCode integration: 50 native cases pass; output `pixelcode-tests.txt` (local validation output; removed during cleanup). Inspected Forge at 720p and 1080p; widened font metrics required shorter merge guidance, two-line shop summaries and a shorter Test Spell label. Captures: `forge-pixelcode.png` (local validation output; removed during cleanup), `forge-pixelcode-1080.png` (local validation output; removed during cleanup).

## Latest - Nine-slice sprite integration

**50 native cases pass** (14 integrity, 10 expedition, 26 foundation). `forge-sprite-skin-tests.txt` (local validation output; removed during cleanup) records the run. New coverage draws all four skin states, small controls and panels, fallback, and compares fixed corner pixels after resizing. Inspected `forge-sprite-skin.png` (local validation output; removed during cleanup) and `forge-sprite-skin-1080.png` (local validation output; removed during cleanup) using the existing Forge and merge smoke flags. See [[FORGE_SPRITE_SKIN]].


## Forge workbench - latest verification

**49 named cases pass** (14 integrity + 10 expedition + 25 foundation). Output: `forge-workbench-tests.txt` (local validation output; removed during cleanup). Added socket-merge copy/preview/undo/cap and payload tier/relationship/cost regressions. Inspected `forge-workbench.png` (local validation output; removed during cleanup) and `forge-merge-preview-1080.png` (local validation output; removed during cleanup). Run `CINDERWEAVE_SMOKE_FORGE=1`; optionally add `CINDERWEAVE_FORGE_MERGE=1` for the 1080p merge fixture. Full controls and limits: [[FORGE_WORKBENCH]].


## Latest - Shatter render regression and pixel UI

Native harness passes **47 named cases** (14 integrity + 10 expedition + 23 foundation), including an actual Shatter draw, 12 simulated seconds of update/effect rendering per Weaver starter and filtered named-card hit targets. Output: `pixel-ui-tests.txt` (local validation output; removed during cleanup). Same `CINDERWEAVE_TEST=1` command as below.

Native smoke flags `CINDERWEAVE_SMOKE_FORGE`, `CINDERWEAVE_SMOKE_HIRES` and `CINDERWEAVE_SMOKE_FOUNDATION` passed in separate shells, with inspected captures at `pixel-ui-forge.png` (local validation output; removed during cleanup), `pixel-ui-setup-1080.png` (local validation output; removed during cleanup) and `pixel-ui-combat.png` (local validation output; removed during cleanup). Detailed cause, scope and limitations: [[PIXEL_UI_AND_RENDER_AUDIT]].


## 2026-09-10 - Arena foundation v2

**PASS:** native LÖVE 11.5 built-in harness plus 44 named cases: 14 integrity, 10 preserved expedition, 20 foundation. Recorded output: `arena-v2-tests.txt` (local validation output; removed during cleanup). See [[ARENA_FOUNDATION_IMPLEMENTATION]] for the Focus comparisons and [[ARENA_SPELL_RULES_V2]] for exact rules.

```powershell
$env:CINDERWEAVE_TEST='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Run each rendering command in a fresh shell, without CINDERWEAVE_TEST set. Change the suffix/output for SETUP, plain CINDERWEAVE_SMOKE (combat), or FOUNDATION (Field/helper/Echo fixture):

```powershell
$env:CINDERWEAVE_SMOKE_FORGE='1'
$env:CINDERWEAVE_SMOKE_OUTPUT=(Join-Path (Get-Location) 'obsidian/docs/verification/arena-v2-forge.png')
& 'C:\Program Files\LOVE\lovec.exe' .
```

All four native captures passed and were visually inspected: `arena-v2-forge.png` (local validation output; removed during cleanup), `arena-v2-setup.png` (local validation output; removed during cleanup), `arena-v2-combat.png` (local validation output; removed during cleanup), `arena-v2-fields.png` (local validation output; removed during cleanup). The combat pass caught a missing Lightning particle lifetime; fixed before the successful capture. Test/recognized smoke modes use in-memory saves. No profile or live checkpoint writes are needed for these fixtures.

Foundation regressions cover safe player effects mixed with hostile sources, all seven target elements, explicit Field/Dangerous, Water/Lightning and freeze/shatter, modifier scope/ranks, nested event once-only behavior, End Group sibling events, paid delayed work and pause/exit cleanup, finite helpers and Totem/Pell, parser/action limits, all Weaver starter swaps, actual Masterwork scaling, v2 save preservation/rollback, atomic group copy and free-marker resale protection, shop/lab/RNG/controller callbacks, two role comparisons per Focus, six-Focus global budgets, expiry versus collision, rejected unsupported scopes and personal-rule damage/charge behavior.

The stress fixture runs 20 simulated seconds with six equipped Foci and checks caps every step; it is not a frame-time benchmark. Test Cast uses four stationary high-health targets for six seconds, not a complete arena run. Automated role comparisons deliberately position targets to expose range/area/cadence benefits. They do not establish equal win rates or enjoyment. Human prediction/naming, physical-controller and multi-run balance sessions remain unrun; worksheet in [[ARENA_FOUNDATION_IMPLEMENTATION]].


## Expedition Stage A — native verification PASS, 2026-09-09

The normal `CINDERWEAVE_TEST=1` harness now runs `tests/expedition.lua` in addition to the legacy tests. Latest output: `CINDERWEAVE_EXPEDITION_PASS 10 cases`, `CINDERWEAVE_INTEGRITY_PASS 14 cases`, and `CINDERWEAVE_TEST_PASS`, exit 0 through LÖVE 11.5.

The expedition cases cover:

- Full three-front completion through actual 180-second clocks, evacuation/introduction, auto-shot boss kills, two shelters and victory. A deterministic route bot completed in **791.65 simulated active seconds**; no F10/skip or direct boss kill was used in this case. This is not a human pacing study.
- Direct and both optional routes walked with collision in all three sectors; wall tunneling blocked; prior-sector coordinates inaccessible after departure.
- Death precedence at evacuation and simultaneous incoming/lethal outgoing damage; repeated results and boss clears cannot grant recovery twice.
- Complete pause/shelter clock and recovery freeze; health/Ward carry forward.
- Serialized front rollback, shelter restoration, forecast RNG/state preservation and isolation from legacy profile/run data.
- Failed writes retain setup/shelter/result state, prevent departure and normal quit, and allow retry. General disk-interruption recovery is not tested or promised.
- Malformed/incompatible checkpoints rejected; seeds 0–99 reproduce forecasts despite unrelated global RNG draws and cover all six orders.
- Controller menu callbacks, departure confirmation, stale-click rejection, seed digit editing, fixed-step grouping and evacuation cleanup.

Rendering smoke scenes use isolated memory saves. Title, setup, field, boss, shelter and result captures passed and were visually inspected. The boss entry was adjusted so the target is visible at arrival; its minimap is replaced with a compact arena hint to keep the boss visible. These scenes set up representative states; the result screenshot's displayed time is a render fixture, not the measured full-run test time.

[[verification/expedition-stage-a-title.png|Title entry]] · [[verification/expedition-stage-a-setup.png|Setup]] · [[verification/expedition-stage-a-field.png|Traversal]] · [[verification/expedition-stage-a-boss.png|Boss]] · [[verification/expedition-stage-a-shelter.png|Shelter]] · [[verification/expedition-stage-a-result.png|Result]]

To reproduce a scene from the project root:

```powershell
$env:CINDERWEAVE_SMOKE_EXPEDITION='1'
$env:CINDERWEAVE_EXPEDITION_SCENE='boss' # setup, field, boss, shelter, result
$env:CINDERWEAVE_SMOKE_OUTPUT=(Join-Path (Get-Location) 'obsidian/docs/verification/expedition-stage-a-boss.png')
& 'C:\Program Files\LOVE\lovec.exe' .
```

Do not combine test/smoke environment switches. A physical controller playthrough, six human runs, device performance measurements, Stage B economy/XP/rarity checks, Stage C reactions/Sluice-state validation, and procedural generation/replay remain **NOT RUN / not implemented**. Stage A's fixed geometry and forecast corpus do not prove those later gates.

## Historical expedition design-lock verification

Earlier on 2026-09-09 the design was locked in [[EXPEDITION_PROTOTYPE_V0_1]]. No runtime files changed in that earlier documentation task. The subsequent Stage A implementation and tests are recorded above.

Full acceptance is defined in [[EXPEDITION_PROTOTYPE_V0_1#Implementation order and acceptance]]. All gates were unrun at design lock; Stage A coverage is now listed above, with the later content and human gates still pending.

Documentation checks: verify local links, current decision routing, resolved-versus-deferred status, income/purchase arithmetic, and that runtime/staging state is untouched. These checks validate documentation consistency only. Record actual frame time, player income, route choices, and completion time during implementation instead of reporting target values as measurements.

**2026-09-09 documentation verification: PASS.** File targets and heading links resolve across all 13 changed/new vault documents (fenced examples excluded); `git diff --check` found no whitespace errors. Purchase examples total 80, 100, and 40 Aether; the stated timing fixtures total 12.85–14.35 active minutes at the boss-duration targets, supporting the rounded 13–15-minute goal. Git status confirms documentation-only edits; nothing was staged or committed. These are static checks, not gameplay results.

## Automated runtime checks

Run from the repository root:

```powershell
$env:CINDERWEAVE_TEST='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Expected output:

```text
CINDERWEAVE_TEST_PASS
```

The current harness verifies:

- All documented prototype content counts and ordered registries resolve.
- All current runtime art groups load with the expected 8 Weaver, 12 routine-enemy, 10 pixel Focus base, 10 × 6 Focus cast-frame, 5 specialist, 3 boss, 8 core-effect, 8 impact-effect, 8 combat-feedback-effect, 8 material-decal, 8 field/status-effect, 3 arena, 1 workshop, and 1 repeatable UI-surface counts.
- The Focus base atlas enforces ten 64 × 64 cells; every named cast strip enforces six 64 × 64 cells.
- Ordinary Focus casts advance through frames 1–6 once and return to base. Beam reaches frame 6, holds it for the persistent beam visual, and only then returns to base.
- The eighteen-cue procedural SFX bank resolves charge/enemy/boss feedback, and all three arenas can synthesize their four music layers.
- A zero Screen Shake value produces no camera displacement; maximum camera displacement stays within the four-pixel-at-1080p boss cap.
- A zero Combat Flashes value rejects screen-flash requests while preserving attack telegraphs.
- Both playtest formulas compile in displayed order: `Pulse > On Hit: Storm > Chain > Storm` and `Pulse > Brine > If target is Wet: Storm > Chain`.
- Runtime execution confirms Brine applies Wet before the condition check, the triggered Storm damages the original target, and explicit Chain damages exactly three new targets.
- Formula summaries mirror socket order and each non-Storm Effect plus a Rank-I Needle meets the 15-damage baseline.
- Player projectiles receive explicit range budgets, accelerate after launch, and expire after maximum travel; enemy projectiles remain within 460 range and the 150-projectile cap.
- Implicit Storm conduction cannot recursively amplify beyond its two-target cap.
- Incompatible `Pulse > Split` and main-cast `Pulse > Chain` formulas are rejected, while `Orbit > Needle` remains valid and executable.
- The Return vector compiles under its runtime key.
- A Water + Frost material reaction produces freeze evidence.
- A new run survives a two-second runtime update smoke simulation.
- Player and routine-enemy facing follows left/right travel.
- The starter Focus remains valid after combat updates.
- A completed Surge enters the Forge and the Forge advances into the next Surge.
- The Forge rejects socket gaps and compiles a valid next-socket placement preview.
- An earlier Focus remains independently editable after a newer Focus is acquired.
- Buying a copy that matches an installed Rune sends it to the Satchel without changing the installed rank, preserving the player's manual merge choice.
- Dragging a same-Rune, same-rank Satchel copy onto an installed socket upgrades that socket in place and consumes the dragged copy.
- Selling a Satchel Rune credits its exact displayed 50%-base-value return, and Forge undo restores both the Rune and the prior bank.

Latest result: **PASS — 2026-09-09**, LÖVE 11.5 (`lovec.exe`), process exit code 0.

### Run integrity — 2026-09-09

The normal `CINDERWEAVE_TEST=1` harness now also runs `tests/run_integrity.lua`. Verification starts with an empty in-memory save store before loading a profile; profile/run writes and run deletion remain in that store through shutdown. All existing smoke modes also use isolated saves. No real profile or run checkpoint was changed by this verification.

Expected additional output:

```text
CINDERWEAVE_INTEGRITY_PASS 14 cases
CINDERWEAVE_TEST_PASS
```

Verified regression cases:

- Death takes precedence over same-update pickups and wave completion; repeated endRun does not issue another reward.
- Nested triggered kills award one kill/drop set and one boss Seal.
- Ember and Acid DoT expire without refreshing themselves; an external hit can reapply the status.
- Multiple pickups and large XP awards preserve every earned Insight, including at a Surge boundary.
- Wave and final-result totals count each kill/damage contribution once.
- Saving during combat restarts the same Surge and rolls back post-checkpoint gains, damage, materials, and door changes; RNG and Ward restore without rerolls or free recovery.
- Forge purchases, sales, locked and unlocked offers, and RNG survive serialization and Continue.
- Legacy untagged saves restart their recorded Surge; a failed save keeps the player paused with an error.
- Masterworks survive refresh, Continue, and the next Surge, and cannot consume a second Seal through repeated evolution.
- Reroll undo/redo includes bank, reroll count, offers, and RNG; undoing a preceding sale does not leak reroll charges.
- The normal Forge preview button toggles the preview; nested lock controls do not purchase their containing cards.
- Test Chamber usage and evolution leave real progression and the existing checkpoint unchanged.

Persistence tests exercise the actual Lua serializer/loader through in-memory bytes. They do not simulate a process crash, disk corruption, or an interrupted filesystem write. Full-run balance remains a manual check.

Rendering checks: **PASS — 2026-09-09**, title and normal Forge screenshots generated through `lovec.exe` and inspected. `CONTINUE CHECKPOINT` fits its button; the normal Forge retains the `TEST: ON` control, shop locks, and Ready action. Screenshots are available in this task's output folder as `integrity-title.png` and `integrity-forge.png`; existing vault evidence images were preserved.

For a normal Forge smoke fixture use `CINDERWEAVE_SMOKE_INTEGRITY=1`. Optional `CINDERWEAVE_SMOKE_OUTPUT` sets an absolute PNG output path so a verification run need not replace existing screenshots.

## Rendering smoke checks

Combat:

```powershell
$env:CINDERWEAVE_SMOKE='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Forge:

```powershell
$env:CINDERWEAVE_SMOKE_FORGE='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Setup and tooltip coverage:

```powershell
$env:CINDERWEAVE_SMOKE_SETUP='1'
& 'C:\Program Files\LOVE\lovec.exe' .

$env:CINDERWEAVE_SMOKE_TOOLTIP='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Native-resolution 1920 × 1080 coverage:

```powershell
$env:CINDERWEAVE_SMOKE_HIRES='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Title, settings, alternate-world, and boss coverage:

```powershell
$env:CINDERWEAVE_SMOKE_TITLE='1'
& 'C:\Program Files\LOVE\lovec.exe' .

$env:CINDERWEAVE_SMOKE_UI='1'
& 'C:\Program Files\LOVE\lovec.exe' .

$env:CINDERWEAVE_SMOKE_WORLD='1'
& 'C:\Program Files\LOVE\lovec.exe' .

$env:CINDERWEAVE_SMOKE_BOSS='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

Dedicated material, aura, attack, and impact coverage:

```powershell
$env:CINDERWEAVE_SMOKE_VFX='1'
& 'C:\Program Files\LOVE\lovec.exe' .
```

All ten start the actual Love2D renderer, run for approximately three seconds, write a screenshot into the repository, and quit.

Latest results:

- Title: **PASS — 2026-08-02**, screenshot inspected for the illustrated workshop backdrop, title hierarchy, textured primary actions, contrast, and unobstructed central composition.
- Settings: **PASS — 2026-08-02**, screenshot inspected for the two-panel hierarchy, short labels, value legibility, Screen Shake/Combat Flashes, and distinct Master/Music/SFX controls.
- Combat: **PASS — 2026-08-04**, regenerated screenshot inspected for nearest-filtered pixel Focus art in the player orbit and HUD, preserved whole-quad rotation, removal of the legacy dark sprite overlay, stable playfield layering, and unchanged combat readability.
- Forge: **PASS — 2026-08-02**, regenerated screenshot inspected for textured surfaces, illustrated Focus identities, A/E/M/T/S filters, ordered next-socket cue, plain formula sentence with exact range, compact recipes, six Focus rows, concrete Market cards, and formula stat cards.
- Setup: **PASS — 2026-08-02**, screenshot inspected for all eight replacement Weaver portraits, selected-card breathing pose, textured cards, implemented-rule copy, exact arena-seed summaries, parameter controls, and copy collisions.
- Tooltip: **PASS — 2026-08-02**, regenerated Graven Shield screenshot inspected for role, exact Ward passive, best pairings, self targeting, current cast result, range, cadence, socket count, Max Mana/Heat, Overload effect, clamping, and contrast.
- Alternate world: **PASS — 2026-08-02**, screenshot inspected for the Glass Garden plate, distinct crystal/perimeter identity, readable overlapping material clusters, and preserved tactical center.
- Boss: **PASS — 2026-08-02**, screenshot inspected for the Drowned Archive plate, readable Tidemaw scale, charge trails, enemy bolts, phase aura, striped cone, material ownership edges, boss bar, and HUD clearance.
- Combat feedback: **PASS — 2026-08-02**, regenerated staged Foundry screenshot inspected for painted burning/acid/water/brine fields, authored hostile warnings, player/elite sigils, charge windups, enemy bolt, hit spark, boss aura, raster-first slam/beam/cone warnings, and thin secondary danger boundaries.
- Native 1920 × 1080: **PASS — 2026-08-02**, screenshot inspected at original resolution for smooth glyph contours, textured frames, portrait filtering, preserved aspect ratio, and the absence of enlarged 1280 × 720 final-frame pixels. High-DPI window mode is enabled and font density incorporates the runtime DPI factor.

Evidence:

- ![[docs/verification/runtime-combat.png]]
- ![[docs/verification/runtime-forge.png]]
- ![[docs/verification/runtime-setup.png]]
- ![[docs/verification/runtime-tooltip.png]]
- ![[docs/verification/runtime-hires.png]]
- ![[docs/verification/runtime-title.png]]
- ![[docs/verification/runtime-ui.png]]
- ![[docs/verification/runtime-world.png]]
- ![[docs/verification/runtime-boss.png]]
- ![[docs/verification/runtime-vfx.png]]

## Static repository checks

Latest result: **PASS — 2026-08-02**.

- All local Markdown links resolve.
- All 48 Obsidian wikilink references resolve.
- The project root contains no `.obsidian`, `docs`, or `assets` vault directories; all three resolve beneath `obsidian/`.
- Every JSON file in `obsidian/.obsidian` parses successfully.
- Sprite/image loading is centralized in `src/assets.lua`; invalid or missing atlases retain procedural fallbacks.
- Weaver/enemy atlases remain RGBA at 1,024 × 512 and 1,024 × 768. The pixel Focus base is RGBA at 640 × 64, and all ten cast strips are RGBA at 384 × 64. The legacy Focus and specialist/boss sheets retain transparent corners. All five effect sheets are RGB with pure-black outer regions; arena, workshop, and UI surfaces are RGB.
- No unresolved placeholder marker remains in Lua source.
- Runtime source comprises 14 Lua files and 3,874 lines at this milestone.

## Manual playtest checklist

- [ ] Complete a Standard run without F10.
- [ ] Verify mini-boss at Surge 4, Guardian at Surge 8, final boss at Surge 12.
- [ ] Build both documented Trigger examples using only the Forge UI and confirm their visible execution order.
- [ ] Trigger ignition, freeze, conduction, corrosion, steam, and shatter.
- [ ] Resume from a Forge save outside the restricted automation sandbox.
- [ ] Verify every Weaver rule with a targeted run.
- [ ] Complete controller-only setup, combat, Insight, Forge, and result flow.
- [ ] Compare Ember, Frost, Storm, Acid, Brine, and Force builds through Surges 6, 9, and 12 without F10.
- [ ] Measure a full run’s duration, projectile counts, active-enemy pressure, and late-game readability.
- [ ] Listen through every arena’s calm, pressure, and boss layers on speakers and headphones.
- [ ] Validate Master/Music/SFX settings across pause, Forge, results, and a resumed run.
- [ ] Classify enemy circle/line/cone telegraphs after one-second exposure with effects at 20%, 70%, and 100%.
- [ ] Tune shake/flash defaults through a full late-game run on 720p, 1080p, and handheld-size output.
