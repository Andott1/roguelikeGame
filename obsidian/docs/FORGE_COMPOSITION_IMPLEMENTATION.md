---
type: implementation-record
status: implemented
updated: 2026-09-11
---

# Forge composition implementation

**Current merge rules:** [[SATCHEL_UPGRADES]] adds explicit individual and bulk satchel merging. This supersedes the socket-only language below; existing direct socket upgrades are preserved. Current verification is 69 cases.

The owner accepted [[FORGE_COMPOSITION_MOCKUPS]] and explicitly authorized implementation. The approved composition is now native LÖVE UI. This record supersedes the earlier mockup-only and sprite-skin descriptions for the Forge. It does not imply owner acceptance of the finished native interaction or physical-controller testing.

## Implemented

- Separate Build and Shop views. Switching keeps the selected Focus, installed program and satchel selection, cancels a drag, and discards stale hit targets. Hidden shop shortcuts do not buy or reroll while editing.
- Compact Focus rail; larger selected Focus and PixelCode heading; horizontal numbered sockets with visible I–IV tier numerals. Up to twelve positions fit on one page. Free End Group markers remain visible; programs with structural entries can continue across pages up to the existing 48-entry bound.
- Selected group bracket, move/copy/End Group/remove actions, transactional undo and redo. The bracket follows compiler group boundaries rather than guessing scope from visual adjacency.
- Satchel shows 24 individual copies per page with named category filters. Filtering retains original inventory indices; paging clamps after removals. Copies remain separate, preserving the existing inventory and socket-only merge contract.
- Inspector follows mouse hover, controller focus or selection. Rune details and paginated payload/trace views share the right column. Long payload titles continue across pages instead of being truncated. Invalid spell errors remain readable through the same paging path.
- Placement preview shows Mana, Heat and first-hit changes. Matching installed copies show the tier transition and consumed copy; click/drop directly on the socket or use the inspector's apply button. Tier IV refuses consumption. Masterwork bonuses now apply to preview totals as they do after installation.
- Actual isolated test casting remains available with the last result and paginated execution trace. Results are identified by Focus/program signature so edits do not present an old result as current. This is a numeric test and trace, not an animated arena preview.
- Shop has four tall offers, full current descriptions, price buttons and separate locks. It supports Runes, Foci and Principles; purchases, costs, limits, replacement offers, checkpoint writes and undo use the existing methods. A compact current build links back to editing.
- Forge-only quiet surfaces replace repeated ornate cell frames. Twenty silhouettes from the approved inline-vector mockup are represented as filled 32px row runs in `src/forge_glyphs.lua`; the other Rune symbols retain their unframed procedural fallback. Shared nine-slice styling remains available outside this composition. PixelCode regular/bold remains bundled, with 28px Forge headings and 10px labels for narrow twelve-slot cells.

## Controls

[[FOCUS_STORAGE_AND_SALES]] adds a third Foci management view. Tab now cycles Build, Shop and Foci. Delete/Backspace removes the focused/selected socket in Build; controller X remains removal. See that record for reserve swaps, sales and current 66-case evidence.

**2026-09-11 interaction update:** [[FORGE_QUICK_ACTIONS]] supersedes primary activation below: Enter/A quick-equips satchel Runes or upgrades installed Runes with nothing held; Space/X selects a satchel Rune for manual placement and jumps to sockets. Home/R3 jumps between regions. The original 55-case evidence below describes the composition milestone; the current suite passes 62 cases.

| Input | Behavior |
|---|---|
| Build / Shop buttons, Tab | Switch view |
| Q / E; controller shoulders | Select Focus |
| Mouse click / drag Rune | Select, install, replace or merge at an installed target |
| Right-click socket; Remove button | Return installed Rune to satchel; remove structural boundary |
| Arrow keys / controller D-pad | Navigate visible enabled controls spatially |
| Enter / Space / controller A | Activate focused control; no unconditional next-wave shortcut |
| Controller X on socket | Remove that socket's Rune |
| Escape / controller B | Cancel Rune selection; B otherwise returns to Build; Escape exits standalone lab when nothing is selected |
| T / controller Y | Test current installed spell |
| Ctrl+Z / Ctrl+Y; Undo / Redo | Restore transactional editing/economy state |
| Shop only: 1–4 / R / L | Buy / reroll / lock hovered or focused offer |
| Begin surge / Leave lab | Explicit footer action; controller can focus it |

Moving the mouse returns hover behavior after controller navigation. Test Chamber retains Change type for cycling all seven Focus types. Masterwork remains available when its existing requirements are satisfied.

## Code and verification

`src/forge_composition.lua` owns the active presentation/navigation and is installed after the existing editor extensions. It reuses their mutation methods. `src/ui.lua` exposes an unframed glyph renderer; `src/game.lua` loads the additional density-aware PixelCode sizes and render fixtures. `src/forge.lua` includes the module and aligns Masterwork placement preview with applied totals.

**55 native named cases pass:** 14 integrity, 10 preserved expedition and 31 foundation cases, plus built-in assertions. `forge-composition-tests.txt` (local validation output; removed during cleanup). New regressions cover view/shortcut isolation, inventory page identity and transactional merge, controller selection/removal, twelve-slot/structural paging and invalid payloads, and Masterwork preview equivalence. Existing save, reward, spell, tier-cap and render regressions remain passing.

Native screenshots inspected:

- `forge-composition-payload.png` (local validation output; removed during cleanup) — nested payload at 720p.
- `forge-composition-payload-1080.png` (local validation output; removed during cleanup) — nested payload at 1080p.
- `forge-composition-merge-1080.png` (local validation output; removed during cleanup) — Tier II → III socket merge with real costs.
- `forge-composition-shop.png` (local validation output; removed during cleanup) and `forge-composition-shop-1080.png` (local validation output; removed during cleanup) — real shop offers.
- `forge-composition-capacity.png` (local validation output; removed during cleanup) — twelve occupied slots with long Restore Shield IV labels at 720p.

Render fixtures use `CINDERWEAVE_SMOKE_FORGE=1`, optional `CINDERWEAVE_FORGE_VIEW=shop`, `CINDERWEAVE_FORGE_INSPECTOR=details`, `CINDERWEAVE_FORGE_WIDTH=1920`, `CINDERWEAVE_FORGE_MERGE=1`, or `CINDERWEAVE_FORGE_STRESS=1`. They run in the existing isolated Test Chamber and write captures through `CINDERWEAVE_SMOKE_OUTPUT`.

Physical-controller feel and a fresh owner playtest remain unverified. The mockup approval established visual direction, not a measured usability result. The older browser mockups remain reference artifacts and are not the live game UI.
