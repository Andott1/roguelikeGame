# Pixel UI and reaction-render audit

Implemented 2026-09-10 after the user reported a `printf(nil)` crash and requested an audit of the recent changes followed by a pixel-art UI redesign.

## Crash and audit

The v2 Earth/shatter path in `src/spell_runtime.lua` created a reaction with an ID and position but no `label`. `Combat:recordReaction` copied that missing label into a floater. `drawParticles` then passed nil to LÖVE's `printf`. The prior freeze/shatter test verified damage and state changes without drawing the resulting effect records, so it missed the crash.

Shatter now supplies `SHATTER`. The central reaction-to-floater boundary also derives a readable label from the reaction ID when a producer omits one. This fixes the invalid record at creation rather than silently hiding it in the renderer. Material reaction producers already supply labels. The other direct v2 particle producer, Lightning's line effect, supplies both life and maxLife after the preceding fix.

Reviewed the recent scoped compiler, scheduler, event dispatch, helper/Field limits, editor transactions, source attribution and save separation. Retained their existing regressions. Added a native regression that executes an actual frozen-target Earth hit, checks the resulting text and draws it; a second case updates and renders effects during 12 simulated seconds of casting for each of the eight Weaver starters. These supplement the existing six-Focus budget and once-only reward checks. No claim is made that all possible programs or complete player runs have been exhaustively tested.

## Interface redesign

- Shared panels and buttons use opaque soot-dark surfaces, square two-unit borders, hard offset shadows and restrained teal/brass accents. Painted iron texture no longer competes with text. The old image remains on disk for historical fallback work.
- Menus use a quiet rectilinear grid backdrop. Text remains density-aware and native-resolution; the entire UI is not enlarged from the world canvas.
- Resource bars use square ends and integer fill widths. Combat information remains at the perimeter.
- The Forge satchel now shows ten named Rune cards per page, including rank and symbol. Filtering clamps the current page to the filtered count, preventing an apparently empty inventory.
- Spell slots expose number, class and Rune name. Focus selection and selected Rune accents remain visible. The long grammar header is replaced with a short editor title, with rules retained in the preview/help area.
- Wind, Field, Dangerous, Double Cast, Delay and End Group have explicit procedural symbols. Small icons omit the class badge that previously covered their symbol.
- Buttons center multiline labels using their wrapped height. Narrow filter controls retain enough text width. The Masterwork button has a short label and a tooltip explaining the Seal cost and requirements.

This is an interface pass. It does not claim completion of character, environment or VFX asset conversion. Native text is deliberately retained under [[PIXEL_ART_PRODUCTION_STANDARD]]. Existing mouse and controller callbacks remain in use.

## Verification

**47 named cases passed:** 14 integrity, 10 preserved expedition and 23 foundation, plus the built-in native harness. The third new case draws filtered named Rune inventory cards and checks their count, page bounds and hit-target dimensions. Output: `pixel-ui-tests.txt` (local validation output; removed during cleanup).

Inspected native renders:

- `pixel-ui-forge.png` (local validation output; removed during cleanup): 1280 x 720, named inventory and nested spell editor.
- `pixel-ui-setup-1080.png` (local validation output; removed during cleanup): 1920 x 1080, density-aware text and full roster layout.
- `pixel-ui-combat.png` (local validation output; removed during cleanup): 1280 x 720, square resource bars, Field/helper/Echo effects.

The first Forge capture exposed wrapped ALL/Upgrade labels and class badges covering small symbols; these were corrected before the final capture. Full-run human balance, physical-controller ergonomics and exhaustive arbitrary-window testing remain unrun.
