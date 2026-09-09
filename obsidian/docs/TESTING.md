---
type: test-record
updated: 2026-09-09
tags:
  - testing
  - verification
---

# Testing and verification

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
