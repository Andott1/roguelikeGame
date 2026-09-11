# Satchel Rune upgrades

Implemented 2026-09-11 following owner feedback. The owner explicitly requested both bulk merging and individual satchel upgrades to preserve multiple same-tier copies for different Foci. This supersedes the earlier socket-only restriction in [[FORGE_WORKBENCH]], [[FORGE_COMPOSITION_IMPLEMENTATION]] and [[FORGE_QUICK_ACTIONS]]. Purchases still add individual copies; merging is explicit.

## Two separate actions

| Action | Behavior |
|---|---|
| Upgrade one / U | Upgrade the highlighted or selected satchel Rune by exactly one tier. Prefer one exact-tier matching donor; combine lower-tier donors only if needed. Preserve all other copies. |
| Merge all / G | Merge matching pairs across the entire satchel, including hidden filters/pages, repeatedly up to Tier IV. No equipped or reserve Rune is consumed. |

Examples:

- Four Bolt I copies, **Merge all**: one Bolt III.
- Bolt II, Bolt I, Bolt I, Bolt II, **Upgrade one** on a Bolt I: three separate Bolt II copies.
- Eight Bolt I copies, **Merge all**: one Bolt IV.
- Ten Bolt I copies, **Merge all**: one Bolt IV and one Bolt II.

Different Rune IDs never combine. Tier IV copies remain separate; no Tier V or splitting higher tiers. Individual upgrades cannot consume their own target as a donor and refuse incomplete recipes without changing anything. Bulk merging preserves unpaired leftovers and excludes free structural entries.

Both actions are available in Build through mouse buttons or controller navigation and A. The satchel header exposes both; the Rune inspector also exposes Upgrade one and its ingredient preview. Merge all hover/focus shows a paginated before/after preview, explicitly covering the entire satchel. After the merge it shows the last result. Hovering another satchel Rune returns to its details.

Each action is one undo/redo transaction and checkpoints the inventory through the existing Forge save path. Selection/drag indices are cleared or remapped after consumption, and inventory paging follows the remaining target. Installed spell editing, quick equip, direct installed upgrades and Focus reserves remain available.

## Verification

**69 native named cases pass** (14 integrity + 10 preserved expedition + 45 foundation): `satchel-upgrades-tests.txt` (local validation output; removed during cleanup). Three new cases cover recursive bulk results, leftovers, Rune identity, equipped/reserve preservation, all-filter scope, no-op refusal, undo/redo, individual copy preservation, donor selection, tier caps, controller activation, preview pagination and Build-only shortcuts.

Native 720p renders inspected: `satchel-upgrade-one.png` (local validation output; removed during cleanup), `satchel-merge-all.png` (local validation output; removed during cleanup). Reproduce with `CINDERWEAVE_SMOKE_FORGE=1` and `CINDERWEAVE_SATCHEL_MERGE=single` or `1`, plus `CINDERWEAVE_SMOKE_OUTPUT`.

Human controller feel remains unverified. Bulk merging reduces the number of independently usable copies by design; use Upgrade one when keeping parallel builds.
