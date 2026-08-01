---
type: test-record
updated: 2026-08-01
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
- The trigger-payload formula parser compiles a representative nested formula.
- The Return vector compiles under its runtime key.
- A Water + Frost material reaction produces freeze evidence.
- A new run survives a two-second runtime update smoke simulation.
- The starter Focus remains valid after combat updates.
- A completed Surge enters the Forge and the Forge advances into the next Surge.

Latest result: **PASS — 2026-08-01**.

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

Both start the actual Love2D renderer, run for approximately three seconds, write a screenshot into the repository, and quit.

Latest results:

- Combat: **PASS — 2026-08-01**, screenshot inspected for player, Focus, arena, material, enemy, pickup, and HUD visibility.
- Forge: **PASS — 2026-08-01**, screenshot inspected for inventory, six Focus rows, formula sockets, test preview, shop, Aether, and Seals.

Evidence:

- ![[docs/verification/runtime-combat.png]]
- ![[docs/verification/runtime-forge.png]]

## Static repository checks

Latest result: **PASS — 2026-08-01**.

- All local Markdown links resolve.
- All 24 Obsidian wikilink references resolve.
- The project root contains no `.obsidian`, `docs`, or `assets` vault directories; all three resolve beneath `obsidian/`.
- Every JSON file in `obsidian/.obsidian` parses successfully.
- No Love2D sprite/image-loading API is used by Lua source.
- No `TODO`, `FIXME`, or `HACK` marker remains in Lua or Markdown.
- Runtime source comprises 13 Lua files and 2,326 lines at this milestone.

## Manual playtest checklist

- [ ] Complete a Standard run without F10.
- [ ] Verify mini-boss at Surge 4, Guardian at Surge 8, final boss at Surge 12.
- [ ] Build an `On Hit` payload using only the Forge UI.
- [ ] Trigger ignition, freeze, conduction, corrosion, steam, and shatter.
- [ ] Resume from a Forge save outside the restricted automation sandbox.
- [ ] Verify every Weaver rule with a targeted run.
- [ ] Complete controller-only setup, combat, Insight, Forge, and result flow.
- [ ] Measure a full run’s duration and late-game readability.
