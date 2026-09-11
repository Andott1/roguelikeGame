# Forge workbench

Implemented 2026-09-10 under the user's request to redesign the Forge. The user reported that their gameplay playtest was satisfactory and identified Forge usability, Rune tiers, socket merging and missing payload previews as the remaining problems. This report is owner feedback, not a substitute for the previously proposed formal usability study.

## Selected interaction rules

**Merge in the socket.** New Rune purchases and rewards add separate satchel copies. Automatic satchel merging is removed. Drop, or select and click, an identical Rune of the same tier onto an installed Rune to advance it one tier. One satchel copy is consumed; the installed Rune remains in its socket. Tier IV is the cap and rejects an identical Tier-IV copy without consuming it. A different Rune or tier performs a replacement, returning the installed item to the satchel; the hover banner explicitly distinguishes replacement from merging.

Compatible merge sockets glow teal while a satchel Rune is selected or dragged. The hover banner shows the tier transition and before/after total Mana and Heat. The payload panel compiles the prospective program without applying it and shows its updated damage and child branches. Release or click applies the change; the socket flashes briefly and retains existing install/merge audio. Ctrl+Z/Y restores/reapplies both the tier and consumed inventory copy. Generic slot tooltips are suppressed during placement so they cannot cover the assembly.

**Tiers stay visible.** Satchel and socket cards show Roman tier labels and four pips. Shop cards have a separate tier label and icon pips, so a long name cannot hide the tier. Category colors describe Rune jobs, while gold labels/pips describe tier. Payload card labels preserve the actual tiers of their Attack, Effect, Support, Logic and event entries. End Group remains a free structural marker with no tier.

**The payload is inspectable.** The right panel presents connected, indented cards for root casts, events, helper programs and branches. Each card shows its event/role, Rune names and tiers, total cost including children, and base hit damage where applicable. Whole-spell cost is shown above; card totals overlap because parents include children and must not be added together. Four cards are visible per page, with explicit branch pagination. Long names retain their full text in tooltips. Invalid programs show compiler errors.

Placement previews are marked **NOT APPLIED**. **Test Installed / T** executes the currently installed program in the isolated four-target lab, not the hovered candidate. Last-test damage stays visible and the Cast Trace control exposes the last bounded execution trace on hover. The displayed hit value is the compiled base leaf damage; personal conditional bonuses, enemy defenses, Masterwork scaling and repeated Field ticks affect actual test results. This is a program/impact preview, not a new animated combat viewport.

## Visual layout

The satchel, selected Focus workbench and spell/payload panel retain separate columns, with the shop below. The selected Focus now has a large sprite and identity summary. Inset tier-marked sockets connect through brass traces; stepped square fittings frame the workbench and payload surfaces. Shop title width and description height are bounded to protect lock controls and prices. Native-resolution text and existing pixel Focus assets are retained.

Mouse, drag/drop, keyboard and existing controller activation routes use the same registered targets. Payload pagination also enters the controller's enabled-control navigation. Six equipped Focus slots, socket capacities, spell costs and save version remain unchanged. `src/forge_workbench.lua` adds presentation and preview behavior; `src/spell_program.lua` retains source entries/tiers in preview metadata without changing execution arithmetic.

## Verification

**49 native cases passed:** 14 integrity, 10 preserved expedition, 25 foundation, plus built-in assertions. `forge-workbench-tests.txt` (local validation output; removed during cleanup) contains the full output. New regressions verify separate satchel copies, non-mutating merge preview, applied damage matching preview, one-copy consumption, undo/redo, Tier-IV rejection, and payload tier/event/depth/cost metadata. Existing drag-to-socket and save tests remain passing.

Inspected captures: `forge-workbench.png` (local validation output; removed during cleanup) at 1280 x 720 and `forge-merge-preview-1080.png` (local validation output; removed during cleanup) at 1920 x 1080. The latter shows an unapplied Tier-II Bolt merge into Tier III, with updated root hit damage and unchanged child branches. Run the standard Forge smoke flag; add `CINDERWEAVE_FORGE_MERGE=1` to select the 1080p merge fixture. These modes use in-memory saves.

This supersedes automatic-satchel-fusion descriptions in earlier documentation. Player testing of the redesigned Forge and physical-controller ergonomics is still required; earlier gameplay approval did not evaluate this new interface.
