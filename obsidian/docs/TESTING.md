---
type: test-record
updated: 2026-08-02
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
- All current runtime art groups load with the expected 8 Weaver, 12 routine-enemy, 10 Focus, 5 specialist, 3 boss, 8 core-effect, 8 impact-effect, 8 combat-feedback-effect, 3 arena, 1 workshop, and 1 repeatable UI-surface counts.
- The eighteen-cue procedural SFX bank resolves charge/enemy/boss feedback, and all three arenas can synthesize their four music layers.
- A zero Screen Shake value produces no camera displacement; maximum camera displacement stays within the four-pixel-at-1080p boss cap.
- A zero Combat Flashes value rejects screen-flash requests while preserving attack telegraphs.
- The trigger-payload formula parser compiles a representative nested formula.
- The Return vector compiles under its runtime key.
- A Water + Frost material reaction produces freeze evidence.
- A new run survives a two-second runtime update smoke simulation.
- Player and routine-enemy facing follows left/right travel.
- The starter Focus remains valid after combat updates.
- A completed Surge enters the Forge and the Forge advances into the next Surge.
- The Forge rejects socket gaps and compiles a valid next-socket placement preview.
- An earlier Focus remains independently editable after a newer Focus is acquired.

Latest result: **PASS — 2026-08-02**.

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
- Combat: **PASS — 2026-08-02**, screenshot inspected for the Foundry plate, illustrated Foci, routine charge/projectile feedback, damage edge response, material regions, pickups, stable HUD, and directional cutouts.
- Forge: **PASS — 2026-08-02**, screenshot inspected for textured surfaces, illustrated Focus identities, distinct Rune symbols, class filters, ordered next-socket cue, payload grammar, compact recipes, six Focus rows, shop, and formula stat cards.
- Setup: **PASS — 2026-08-02**, screenshot inspected for all eight replacement Weaver portraits, selected-card breathing pose, textured cards, implemented-rule copy, exact arena-seed summaries, parameter controls, and copy collisions.
- Tooltip: **PASS — 2026-08-02**, screenshot inspected for selected-Rune compatibility, legal socket targeting, live placement result, compact title/body hierarchy, clamping, contrast, and overlay order.
- Alternate world: **PASS — 2026-08-02**, screenshot inspected for the Glass Garden plate, distinct crystal/perimeter identity, readable overlapping material clusters, and preserved tactical center.
- Boss: **PASS — 2026-08-02**, screenshot inspected for the Drowned Archive plate, readable Tidemaw scale, charge trails, enemy bolts, phase aura, striped cone, material ownership edges, boss bar, and HUD clearance.
- Combat feedback: **PASS — 2026-08-02**, staged Foundry screenshot inspected simultaneously for burning tiles, bubbling acid, rippling water/brine, ownership contours, charge windups, enemy bolt, hit spark, elite aura, boss aura, toothed slam, beam edges, and cone stripes.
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
- All 41 Obsidian wikilink references resolve.
- The project root contains no `.obsidian`, `docs`, or `assets` vault directories; all three resolve beneath `obsidian/`.
- Every JSON file in `obsidian/.obsidian` parses successfully.
- Sprite/image loading is centralized in `src/assets.lua`; invalid or missing atlases retain procedural fallbacks.
- Weaver/enemy atlases remain RGBA at 1,024 × 512 and 1,024 × 768. Focus and specialist/boss sheets are RGBA with transparent corners. All three effect sheets are RGB with pure-black outer regions; arena, workshop, and UI surfaces are RGB.
- No unresolved placeholder marker remains in Lua source.
- Runtime source comprises 14 Lua files and 3,929 lines at this milestone.

## Manual playtest checklist

- [ ] Complete a Standard run without F10.
- [ ] Verify mini-boss at Surge 4, Guardian at Surge 8, final boss at Surge 12.
- [ ] Build an `On Hit` payload using only the Forge UI.
- [ ] Trigger ignition, freeze, conduction, corrosion, steam, and shatter.
- [ ] Resume from a Forge save outside the restricted automation sandbox.
- [ ] Verify every Weaver rule with a targeted run.
- [ ] Complete controller-only setup, combat, Insight, Forge, and result flow.
- [ ] Measure a full run’s duration and late-game readability.
- [ ] Listen through every arena’s calm, pressure, and boss layers on speakers and headphones.
- [ ] Validate Master/Music/SFX settings across pause, Forge, results, and a resumed run.
- [ ] Classify enemy circle/line/cone telegraphs after one-second exposure with effects at 20%, 70%, and 100%.
- [ ] Tune shake/flash defaults through a full late-game run on 720p, 1080p, and handheld-size output.
