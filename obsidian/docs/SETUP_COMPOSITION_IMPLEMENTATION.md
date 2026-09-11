---
type: implementation-record
status: implemented
updated: 2026-09-11
---

# Prepare the Crucible redesign

The owner requested visual consistency with the native Forge and reported missing dropdown item tooltips and clicks intercepted by background buttons. `src/setup_screen.lua` now owns the native setup presentation and input. It is installed on Game after its existing method definitions.

## Visual result

Eight Weaver portraits remain visible in one row, using quiet surfaces, teal selection, thin brass separators and the bundled PixelCode typography. Selected Weaver identity and starting spell sit below the roster; Arena, Blueprint, Contract, Mode and Temper have aligned controls alongside them. Hover and keyboard/controller focus have visible outlines and contextual descriptions. Existing character/Focus art is reused; no gameplay balance or starting-kit changes are included.

Setup tooltips use the same restrained surface treatment. Open-list tooltips appear beside the popup, not over its option rows, and stay inside the 1280×720 layout bounds. Shared tooltips on unrelated screens retain their existing renderer.

## Dropdown correctness

Previously, options and underlying buttons were both stored in an unordered button table. The generic mouse loop could process an underlying button first; some list geometry also extended beyond the drawn panel. Setup now uses a dedicated popup target list and checks it before any background action. The open popup consumes all pointer/confirmation input. An outside click dismisses it without triggering the button underneath; choosing an option clears stale targets. Background hover feedback is suppressed while the menu is open.

Arena, Contract, Blueprint and Mode all expose descriptions for each hovered or keyboard-focused option. Blueprint has six items per page, with all 36 current Runes accessible; it no longer exposes only a window around the selected item. Selection changes only on confirmation. The description clarifies that a Blueprint weights shop offers rather than adding a starting Rune. Mode descriptions reflect current executable behavior, including Custom using the standard run rules.

## Controls

| Input | Behavior |
|---|---|
| Click a selector | Open its dropdown |
| Click an option | Apply only that option and close |
| Click outside / Escape / controller B | Close open dropdown without applying or activating a background control |
| Dropdown Up/Down or wheel | Move highlighted option; follow it across pages |
| Dropdown Left/Right, Page Up/Down | Move through pages |
| Dropdown Home/End | Reach first/last option |
| Enter/Space or controller A | Confirm highlighted option; when closed, activate focused control |
| Tab / Shift+Tab; Up/Down | Move focus among setup controls when the menu is closed |
| Left/Right when closed | Change Weaver |
| Temper minus/plus | Adjust 0–5; buttons disable at their limits |
| Enter surge 1 | Explicitly begin the configured run |

## Verification

**59 native named cases pass:** 14 integrity + 10 preserved expedition + 35 foundation cases, plus built-in assertions. `setup-composition-tests.txt` (local validation output; removed during cleanup). Four added cases cover overlapping background hit targets and outside-click dismissal, every option's description and popup/tooltip bounds, the full Blueprint list through paging/keyboard confirmation, and controller preview/cancellation/Temper limits. The earlier Forge regressions remain passing.

Inspected native captures:

- `setup-composition.png` (local validation output; removed during cleanup) — closed screen at 720p.
- `setup-composition-1080.png` (local validation output; removed during cleanup) — closed screen at 1080p.
- `setup-arena-tooltip.png` (local validation output; removed during cleanup) — Arena popup and adjacent description at 720p.
- `setup-blueprint-1080.png` (local validation output; removed during cleanup) — paged Blueprint popup and description at 1080p.

Use `CINDERWEAVE_SMOKE_SETUP=1`, optionally `CINDERWEAVE_SETUP_WIDTH=1920` and `CINDERWEAVE_SETUP_MENU=arena|contract|blueprint|mode`, with `CINDERWEAVE_SMOKE_OUTPUT` for isolated render captures. Physical-controller feel and fresh owner evaluation remain unverified; automated controller event tests are not a hardware playtest.
