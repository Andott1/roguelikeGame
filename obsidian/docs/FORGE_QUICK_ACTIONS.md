# Forge quick actions

**Current satchel rules:** [[SATCHEL_UPGRADES]] adds Upgrade one / U and Merge all / G. The owner's new request supersedes installed-target-only merging; the installed upgrade action below remains supported.

**Later 2026-09-11 update:** [[FOCUS_STORAGE_AND_SALES]] adds the Foci management tab, six equipped/two reserve slots, swapping/selling and Delete/Backspace socket removal. The 62-case evidence below describes the earlier quick-action milestone; the current suite passes 66 cases.

Implemented 2026-09-11 in response to owner feedback: clarity is acceptable and icon improvements belong to an art pass, but equipping and tier merging require too much travel. This record supersedes the primary-action controls in [[FORGE_COMPOSITION_IMPLEMENTATION]].

## Current interaction

| Input in Build | Result |
|---|---|
| Enter / controller A on a satchel Rune | Append it to the next open socket and keep focus in the satchel for repeated equipping. A full Focus refuses without replacing anything. |
| Space / controller X on a satchel Rune | Pick it up for manual placement and jump focus directly to the socket region. |
| Enter / controller A on an installed Rune, with nothing held | Upgrade that Rune one tier using available matching satchel ingredients. |
| M on a socket; inspector Upgrade button | The same in-place upgrade. |
| F on a hovered/focused satchel Rune | Quick equip. |
| Home / controller R3 | Jump between satchel and sockets. |
| Controller X on a socket | Remove its Rune, as before. |
| Mouse click/drag | Existing manual placement and direct matching-tier socket merge. |
| Ctrl+Z / Ctrl+Y | Undo / redo the complete transaction. |

## Upgrade recipe

An installed Bolt II can become Bolt III using either one satchel Bolt II or two satchel Bolt I copies in one action. The installed Rune stays in its socket; no temporary socket or intermediate inventory selection is required.

The implementation prefers an exact-tier donor, otherwise recursively pairs lower-tier copies of the same Rune. It never consumes other installed Runes, different Rune IDs or higher-tier copies. It upgrades one tier per action, caps at IV and refuses incomplete recipes without mutation. Satchel copies remain separate until an explicit installed-target upgrade. The inspector shows ingredients, resulting tier and whole-spell Mana/Heat changes before activation. One undo restores the target and all ingredients.

These recipe and shortcut details are implementation choices addressing the owner's feedback, not claims that the owner individually specified each binding. Physical-controller feel and owner evaluation of the revised flow remain pending.

## Evidence

`src/forge_quick_actions.lua` owns recipes and quick actions; `src/forge_composition.lua` integrates input and preview. **62 native named cases pass** (14 integrity, 10 preserved expedition, 38 foundation): `forge-quick-actions-tests.txt` (local validation output; removed during cleanup). Three new cases cover repeated quick equip/focus, manual placement, full capacity, recursive donors, exact-tier preference, incomplete-recipe atomicity, tier caps and transaction undo/redo. Controller behavior is exercised through the native input handlers, not a physical controller.

Native 1280 x 720 upgrade preview visually inspected: `forge-quick-upgrade.png` (local validation output; removed during cleanup). Reproduce with `CINDERWEAVE_SMOKE_FORGE=1`, `CINDERWEAVE_FORGE_UPGRADE=1` and `CINDERWEAVE_SMOKE_OUTPUT` set to a capture path.
