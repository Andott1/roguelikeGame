---
type: ui-design-review
status: approved-and-implemented
updated: 2026-09-10
---

# Forge composition mockups

> The owner approved these mockups and authorized implementation. [[FORGE_COMPOSITION_IMPLEMENTATION]] records the native result and 2026-09-11 verification. The proposal and original review boundary below are retained as historical context.

Follow-up deliverable to [[FORGE_UI_REFERENCE_RESEARCH]]. The owner authorized creation of the next deliverable. These are review artifacts, not an integrated Forge redesign or owner-approved final art.

## Review set

Open `obsidian/assets/mockups/forge-v2/index.html` in a browser. Four review buttons switch fixtures; Build and Shop navigation also works. Other displayed controls illustrate proposed placement only. No purchases, merges, test casts, filtering or saving occur in this artifact.

| State | 720p | 1080p | Review purpose |
|---|---|---|---|
| Build / Rune details | [[../assets/mockups/forge-v2/build-720.png]] | [[../assets/mockups/forge-v2/build-1080.png]] | Staff, Fire Bolt, selected Rune, compact inventory |
| Nested spell / Payload | [[../assets/mockups/forge-v2/nested-720.png]] | [[../assets/mockups/forge-v2/nested-1080.png]] | Orb with all twelve socket positions visible; On Hit → Double Cast → two branches |
| Socket merge | [[../assets/mockups/forge-v2/merge-720.png]] | [[../assets/mockups/forge-v2/merge-1080.png]] | Matching inventory copy, highlighted installed target, tier and cost comparison |
| Shop | [[../assets/mockups/forge-v2/shop-720.png]] | [[../assets/mockups/forge-v2/shop-1080.png]] | Full offer descriptions, aligned prices, compact current build, clear return to editing |

![[../assets/mockups/forge-v2/nested-720.png]]

![[../assets/mockups/forge-v2/shop-720.png]]

## Composition decisions proposed for review

- 1280×720 reference frame: 144 px loadout rail, 740 px work area, 300 px inspector, 24 px gutters/margins. Shop reallocates the main area to four tall offers.
- A horizontal spell sequence, numbered positions and a scope bracket replace the repeated multi-row socket cards. The nested fixture tests twelve visible positions. Deeper scopes and free End Group markers still need a dedicated interaction design before runtime implementation.
- PixelCode regular/bold and existing Focus sprite art are reused directly from the repository. Rune silhouettes are original inline SVG layout placeholders on a 32-unit grid, not newly approved production sprites. They simplify identity for this composition review; final icon consistency and integer pixel scaling remain asset work.
- Quiet recessed cells, thin brass edges only on major surfaces, teal selection, and consistent corner tier numerals. Duplicate counts stay separate from tiers. The merge comparison explicitly shows I → II and the consumed inventory copy.
- Details and spell preview share an inspector. The nested fixture explains the actual sequence in plain language and retains a textual payload tree, upfront costs and a visible Test Spell control. An animated test area is not implemented or implied by these images.
- Real Rune descriptions are taken from `src/data.lua` plus the arena overlay in `src/foundation_data.lua`. Example unmodified costs/damage follow the v2 formulas: Fire I + Bolt I = 9 Mana, 7 Heat, 17 base hit damage; upgrading Bolt to II = 9.5 Mana, 7.4 Heat, 20 base hit damage. Nested Water/Bolt/On Hit/Double Cast/Wind/Blast/Fire/Field = 39 Mana and 28 Heat. Shop currency, offers and counts are illustrative fixtures, not a loaded save.

## Checks performed

Eight browser captures rendered at 1280×720 and 1920×1080. All four 720p states plus nested/shop 1080p images were visually inspected after spacing corrections. Initial inventory/footer and payload/test-control crowding was corrected before the final exports.

The one-off Playwright capture script was removed during cleanup; the approved HTML mockup remains available. `render-checks.json` (local validation output; removed during cleanup) records font availability, sampled text bounds, inventory/footer and preview-control separation, navigation, representative long Rune labels in the twelve-slot layout, and keyboard focus styling on review buttons. These checks do not constitute controller testing, a complete overlap audit or a player comprehension study.

Native harness rerun: **50 named cases pass** (14 integrity + 10 expedition + 26 foundation), plus built-in assertions. `native-regression.txt` (local validation output; removed during cleanup). No game source files changed in this deliverable. Browser rendering is not proof of identical LÖVE font metrics.

## Remaining before integration

Owner visual review of hierarchy and overall direction. Then implement real selection/hover/controller details, all Rune names and inventories, higher-tier merge rejection, empty/invalid programs, deeper scopes, paging/overflow, shop locks and actual test output. Preserve existing save, undo/redo, socket-only merge and safe spell contracts. No claim of usability acceptance or full interaction coverage is made here.
