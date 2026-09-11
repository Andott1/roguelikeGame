# Arena foundation implementation contract

Selected 2026-09-10 under the user's instruction to perform the complete recommended work order. This supersedes proposal-only status for the choices below; verification remains separate.

- Seven elements: Fire, Water, Earth, Wind, Ice, Lightning, Acid. Basic hits apply target effects; Field explicitly creates persistent areas. Acid amplifies subsequent damage instead of duplicating Fire's burn.
- Seven standard Foci: Wand, Staff, Bell, Orb, Shield, Totem, Echo. Preserve old IDs/assets, keep six equipment slots. Retire Coil/Maw/Orrery from new loot; optional Dangerous Rune enables self-damaging fields for extra output.
- Safe player effects never damage the player. Enemy and neutral hazards remain dangerous, tracked independently per material/source. Ordinary owned ice does not slow its caster.
- Version 2 programs: prefix modifiers, explicit two-expression Double Cast, two-execution Repeat, one-second Delay, scoped event children and finite Summon programs. End Group is a free editor delimiter. Maximum 3 nested event levels / 64 actions per root; scheduled work also has a global cap. Pay the full bounded tree up front, including unused conditional branches; preview states this policy. No refund operators or Wrap in this version.
- Stable Rune IDs; display names become plain language. Ranks I–IV strengthen numeric damage/support output, never branch count. Costs remain visible and scale conservatively.
- New rules use a separate save namespace. Existing run.lua is retained; no silent conversion of old programs. Profile progression remains shared. Combat continuation uses the existing start-of-wave rollback, with exact paused Forge saves.
- Weaver rules and starting kits are selected after component integration: broad construction, close combat, alternating elements, burning-target damage, summons, shield conversion, paid repeats and freeze/shatter. No mandatory elemental immunity.
- Keep separate earned XP and spendable Aether counters. Guarantee early affordable Attack/Focus access and support upgrades that change working builds.
- Automated comparisons and native render verification are required. Six-person naming/balance study and physical-controller validation cannot be represented by automated simulations; record these separately as unrun.

## Completed work order

The executable contract is now [[ARENA_SPELL_RULES_V2]]. All six implementation steps are complete at prototype scope:

1. Selected seven elemental jobs and separated hits from Field creation. Kept familiar Fire/Water/Earth/Wind plus Ice/Lightning/Acid because each has a distinct job; a symmetrical element chart is not required for completeness.
2. Implemented safe basic spells with independent mixed-source damage attribution. Replaced Orra's immunity requirement with damage against burning targets. Dangerous Field is a deliberate, visible risk choice available to everyone.
3. Implemented the shared 36-Rune vocabulary and seven Focus roles in Test Chamber. Field, Summon, support actions and ordinary attacks have compatible programs; ignored Summon prefixes and incompatible Field modifiers now fail with guidance. The editor shows scopes, whole-tree cost and a cast trace.
4. Implemented scoped AST programs, finite helpers, Delay, paid Echo/Repeat, End Group, three event levels and bounded scheduling. Added separate arena-v2 checkpoints. Fixed free-marker resale, Vey bonus multiplication, Masterwork execution and Lightning arc rendering during verification.
5. Compared every Focus on two suitable programs against the same Focus with its defining feature disabled. All showed a measurable role. Echo repeats a complete program for a visible resource cost; Shield improves restoration; Totem supplies two extra helper casts. Wind helpers can push enemies out of their own range, so more casts do not guarantee more damage.
6. Selected eight persistent Weaver rules and starters, revised names/descriptions, preserved cross-Focus use, set common Rune prices to 12 with 12 starting Aether, guaranteed an early simple Attack and retained early Focus access. Ranks improve damage/support with moderate cost growth; branch counts stay fixed. XP and spendable Aether remain separate counters fed by current pickups.

These are delegated implementation choices, not claims that the owner individually selected each number. The research remains available in [[FOCUS_RUNE_FOUNDATION_RESEARCH]] and [[WEAVER_RUNE_RESEARCH]]. No new engine, expedition expansion, refund/Wrap language or final art production was added to this baseline.

## Verification and its limits

Native LÖVE 11.5 harness: **44 named cases passed** (14 integrity, 10 preserved expedition, 20 foundation), plus built-in assertions. Full output: `arena-v2-tests.txt` (local validation output; removed during cleanup). Foundation cases cover owned/hostile overlap, elemental reactions, nested events and once-only rewards, rank semantics, scheduler caps, helpers, all starter programs, Focus comparisons, save isolation, transactional group editing, controller callbacks and lab RNG/progression isolation. Six equipped Foci run for 20 simulated seconds while checking global object/resource bounds. This is a stress fixture, not a hardware performance benchmark or full-run balance test.

Inspected native renders: `arena-v2-forge.png` (local validation output; removed during cleanup), `arena-v2-setup.png` (local validation output; removed during cleanup), `arena-v2-combat.png` (local validation output; removed during cleanup), `arena-v2-fields.png` (local validation output; removed during cleanup). The Field/helper render shows safe Acid and a finite helper alongside an Echo program. The setup displays the actual starter; the Forge shows nested Water/On Hit/Double Cast branches and trace without the earlier inventory/control overlap.

| Focus | Suitable-program measurements: role active / disabled |
|---|---|
| Wand | Fire Bolt 68 / 34 damage; Ice Bolt 64 / 32 over two seconds |
| Staff | Earth Bolt 16 / 0; Lightning Beam 24 / 0 at 530-unit distance |
| Bell | Wind Blast 12 / 0; Ice Blast 13 / 0 at 102-unit distance |
| Orb | Acid Field 176.4 / 88.2; Fire Bomb 98.6 / 63.8 across area targets |
| Shield | Restore Shield 11.2 / 8; Restore Shield + Blast 11.2 / 8 restoration |
| Totem | Summon Bolt 72 / 48; Summon Ice Blast 78 / 52 damage |
| Echo | Fire Bolt 34 / 17; Water Bolt / On Hit Lightning Blast 56 / 28 damage |

These fixtures deliberately expose a device's role; they do not rank all Foci on a common DPS axis. They use stationary high-health enemies and omit ordinary movement pressure. In the common Fire Bolt fixture, Echo doubles both the direct result and cost (18 Mana / 14 Heat versus 9 / 7), demonstrating a paid repeat, not free damage.

## Human playtest worksheet - not yet run

Recruit six testers, ideally three familiar with spell-building games and three new to them. Give each the same seed/setup and counterbalance Focus order. Record the build, seed, device, input method and tester experience with every observation.

1. Before casting, ask each tester to predict Fire Bolt, Water Bolt / On Hit Lightning Blast, Double Cast with different elements, Summon child scope, and Dangerous Acid Field. Record correct predictions and the exact misleading name/description.
2. Ask them to make, move and copy a child group, fix an invalid program, compare the preview with Test Cast, then repeat using a physical controller. Record time, mistaken edits, accidental purchases and need for coaching.
3. Compare two eligible Foci on the same useful program, then let the tester choose a different program. Ask what changed and why they prefer one. Include Echo, Shield and Totem; test both near and distant targets.
4. Play two arena runs with different Weavers. Record damage taken by source, build changes, spell failures, purchases, unused currency, survival wave, and whether the personal rule influenced a decision after replacing the starting Focus.
5. Ask which component felt useless, which combination was surprising, and whether any damage source was unclear. Preserve raw observations before proposing tuning.

Proposed acceptance for the next tuning pass: at least five of six can predict basic safety and Dangerous risk; at least four of six can explain each tested Focus role and assemble a valid two-branch spell without coaching. No reproducible editor/save exploit or silent invalid cast is acceptable. These are local usability targets, not industry-certified standards. Balance changes should follow repeated observations; no final roster, win-rate or controller comfort claim is made from automated tests.
