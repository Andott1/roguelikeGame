# Focus storage, swapping and sales

Implemented 2026-09-11 after the owner authorized six equipped Foci, two reserves, Forge-only swapping and selling, and keyboard socket removal. This updates [[FORGE_COMPOSITION_IMPLEMENTATION]] and [[FORGE_QUICK_ACTIONS]].

## Rules

- At most six equipped Foci and two reserve Foci. Only `run.foci` participates in combat; `run.reserveFoci` is inactive storage.
- Purchases fill equipped slots first, then reserves. Shop labels show the destination. When both are full, purchase refuses without spending currency or changing the offer; sell a Focus first.
- Swapping is free in the Forge. Select a reserve, inspect the comparison, then activate an equipped Focus to exchange their complete builds. Selecting the next empty equipped slot equips the reserve without an exchange.
- An equipped Focus can move into an empty reserve slot. Its Runes and Masterwork remain attached. At least one Focus must stay equipped.
- Selling either an equipped or reserve Focus returns all real socketed Runes to the satchel. Free structural End Group markers are discarded. The sale button displays the value and number of returned Runes before activation.
- Initial tuning: resale is floor(50% of the price actually paid). Starter/older Foci without a recorded purchase price use a fixed 24-Aether basis, yielding 12 Aether. Rune tiers and Masterwork do not inflate the Focus sale value. This percentage is an implementation tuning choice, not a balance result.
- Buying, selling, storing and swapping each use the existing one-step transaction undo/redo. Undo restores reserves, equipped Foci, Rune inventory, currency, offers and RNG state. History lasts for the current Forge visit and is not persisted across closing the game.
- Checkpoints copy the complete run, including reserves and purchase prices. Older checkpoints initialize missing reserves as empty on Forge entry. No change to the six-caster combat limit or the shelved expedition mode.

## Controls

| Input | Action |
|---|---|
| Foci tab / Tab | Open management; Tab cycles Build, Shop, Foci. |
| Mouse / arrows / D-pad, Enter / A | Select reserve, then select equipped target to swap. |
| Escape / B in Foci | Cancel selection and pending swap. |
| Sell / Move to reserves / Edit this Focus | Contextual actions on the selected card. |
| Delete / Backspace in Build | Remove the focused socket Rune, or selected socket when none is focused. Return it to the satchel and retain the socket focus. |
| Controller X on a socket | Existing remove action. |
| Ctrl+Z / Ctrl+Y, Undo / Redo | Undo / redo the transaction. |

Build editing shortcuts do not operate in the Foci management view. Sales and swaps require visible management controls; nothing adds combat swapping.

## Implementation and verification

`src/forge_storage.lua` implements storage transactions, comparisons and the management view. `src/forge.lua` integrates reserve-aware purchasing, offer generation, snapshots and restoration. `src/config.lua` owns limits and resale tuning. `src/forge_composition.lua` adds the Foci tab, purchase destination and removal hint.

**66 native named cases pass**: 14 integrity, 10 preserved expedition, 42 foundation. `forge-storage-tests.txt` (local validation output; removed during cleanup). Four new cases exercise full-reserve purchase refusal, saved-run restore with prices, controller swap, inactive reserve casting, empty-slot equip/store, sale ingredient preservation, last-equipped protection, sale/purchase undo/redo and keyboard removal/view isolation.

Native management renders inspected at 720p and 1080p: `forge-storage.png` (local validation output; removed during cleanup), `forge-storage-1080.png` (local validation output; removed during cleanup). Smoke fixture: `CINDERWEAVE_SMOKE_FORGE=1`, `CINDERWEAVE_FORGE_VIEW=foci`, optional `CINDERWEAVE_FORGE_WIDTH=1920`, output path via `CINDERWEAVE_SMOKE_OUTPUT`.

Physical-controller feel, reserve hoarding behavior and resale balance still require owner playtesting.
