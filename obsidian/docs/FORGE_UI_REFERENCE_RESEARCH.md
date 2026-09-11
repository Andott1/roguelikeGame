---
type: visual-reference-research
status: proposal-not-implemented
updated: 2026-09-10
---

# Forge UI: reference study and composition reset

> Follow-up: [[FORGE_COMPOSITION_MOCKUPS]] now supplies the four-state review deliverable at 720p/1080p. The research below retains its original boundary; runtime integration and owner acceptance remain pending.

## Outcome

The owner rejected the current Forge after the nine-slice and PixelCode passes. Those passes changed surfaces without fixing composition. The next redesign should start with the player's editing task and a reviewed full-screen mockup, before more skin production or runtime changes. Keep PixelCode, socket-only merging, visible tiers and accessible payload previews.

This is a visual study of three actual screenshots, inspected in a browser, against `forge-pixelcode.png` (local validation output; removed during cleanup). They are historical/community-published captures, not a claim about the newest builds. Observations below describe visible screens; recommendations are our design inferences, not documented developer intent or measured usability results.

## Reference evidence

### Noita: make the spell's order spatial

[Source discussion and screenshot](https://gaming.stackexchange.com/questions/400751/how-come-the-second-wand-configuration-shoots-faster-than-the-first) · [Inspected image](https://i.sstatic.net/lUytB.png)

The inventory has compact item/spell cells across the top and four wand panels down the left. Each wand's spell slots form a horizontal strip. The selected wand has a stronger outline. Only short wand properties appear in this capture; most of the screen still shows the world. Small icons work because they sit in consistent cells without individual paragraphs.

Adopt the correspondence between left-to-right slot position and program order, compact owned inventory, and restrained selection emphasis. Cinderweave needs additional scope brackets and explicit branch labels for its nested language. Do not copy the sparse explanations wholesale: our owner explicitly needs tiers and a payload preview. Nor should the editor suggest left-to-right execution for any mechanic that does not actually follow that order.

### Brotato: give the current decision the most space

[Community guide](https://steamcommunity.com/sharedfiles/filedetails/?id=2896126855) · [Inspected shop image](https://images.steamusercontent.com/ugc/2374046728412268236/2A10D99995AD8B209B0F4DA4063CFD52E616E13F/)

Four tall purchase cards dominate the upper-left area. Item art, names and descriptions occupy the top; large prices align near the bottom. Lock controls are separate and consistent. Owned items and six weapons use compact icons below. Stats occupy a distinct right column and the next-wave action is conspicuous. Its surfaces are largely simple rectangles: the useful lesson is proportion and emphasis, not elaborate decoration.

Adopt large, comparable shop offers when shopping, aligned costs, and compact owned objects. Avoid squeezing shopping, spell programming and diagnostics into equally prominent permanent regions. Preserve Cinderweave's explicit socket merge rule; a reference game's combine behavior is not authorization to change it.

### Vampire Survivors: short, consistent choices

[Published review](https://www.badenoughdudes.com/2022/03/vampire-survivors) · [Inspected level-up image](https://www.badenoughdudes.com/assets/img/screenshots/pc/vampireSurvivors2.jpg)

Three large choice rows share an icon/name/description pattern in one central panel. The left stats panel is secondary. Short descriptions explain immediate behavior, and the gold framing groups the choice surface. The game world remains visible around it. This screenshot demonstrates an understandable decision layout even with relatively plain boxes.

Adopt the consistent reading order and short action-oriented descriptions. This three-choice layout is not a substitute for a deep spell editor; use the lesson for Rune inspection, upgrade comparison and merge feedback.

## What fails in the current Forge

1. **Border density overwhelms content.** Brass frames repeat on panels, inventory cards, sockets, tabs and buttons. Too many objects have equal visual weight; details consume space without explaining state.
2. **Program order looks like inventory.** The four-column socket grid wraps a sequence into several card rows. Nested payload meaning lives in a separate panel, so the player must reconcile two different layouts.
3. **Art is too subordinate.** Small Rune symbols compete with larger ornamental edges and repeated tier text. The Focus has a portrait, but the primary editable objects have little visual identity.
4. **Every task is exposed at once.** Inventory, Focus selection, editing tools, payload tree, test results, shop and progression buttons all compete in the same screen.
5. **Typography has no breathing room.** PixelCode is the requested font and should stay. Current small labels, clipped shop descriptions, single-letter filters and repeated metadata undermine it. Changing the font alone cannot repair allocation of space.
6. **Technical preview dominates without showing enough action.** Textual payload cards are valuable, but permanently framing each branch uses substantial space. The static test summary is not a visual demonstration of spell behavior.

## Proposed next composition — not implemented

Use two explicit views, **Build** and **Shop**, retaining the selected Focus and edited program when switching. This is a proposal for the mockup, not a newly accepted runtime contract. Shop purchases must not force a view switch; provide a direct Edit action after purchase.

**Build:** a compact left loadout rail with Focus art and names; a dominant central selected-Focus work area; a right inspector; a compact Rune inventory beneath the work area. Show up to twelve sockets in one horizontal sequence where readable at 720p. If it does not fit, use explicit continuation and numbered slots rather than an ambiguous card grid. Show group scopes with brackets linked to their source sockets. Keep deep program paging available without hiding which portion is visible.

**Rune inventory:** larger recognizable symbols, a consistent corner numeral I–IV, clear selection and duplicate counts. Show the selected Rune's full name, plain-language effect and exact tier changes in the inspector. Any icon-only cell must expose its name on keyboard/controller focus as well as hover. Use readable category names rather than unexplained letters.

**Inspector and payload:** selected Rune information is contextual. A permanently discoverable Spell Preview control opens the full payload tree in the same inspector area; retain compact whole-spell mana/heat/validity above the sequence. Preview must remain reachable during placement and show before/after changes. A visual test area with replay and an optional detailed trace is a later implementation candidate; do not label the current numeric test summary an animated preview.

**Merge:** highlight compatible installed sockets only. At the destination show a concrete before/after, such as Bolt I → Bolt II, and the consumed copy. Use a short fusion animation and persistent upgraded numeral; retain undo. Do not depend on color alone to communicate tiers or valid targets.

**Shop:** give four offers enough height for their actual descriptions, prices and locks. Keep the owned loadout compact and provide easy return to Build. Separate the primary next-wave action from secondary tools.

**Visual language:** keep soot-dark surfaces, selective aged brass, teal interaction emphasis, and red-orange danger. Reserve ornamental nine-slices for major surfaces; use quiet recessed cells and simple selected-state borders inside them. Author details at their displayed pixel scale. More texture is not the next deliverable.

## Next work order and acceptance gates

1. Create full-screen Build and Shop mockups at 1280×720, plus a 1920×1080 readability check, using PixelCode and representative real content. Show normal editing, a nested spell and a socket merge state. Review composition before generating replacement skins.
2. Verify in the mockup that the selected Focus, Rune order, tier, costs and primary action can be found without opening instructions. A five-second identification exercise is a proposed validation target, not an industry benchmark.
3. Fit the longest Rune/Focus names and actual shop descriptions without clipping. Test keyboard/controller focus visibility and an inspector that never covers its selected socket.
4. Only then implement layout, interaction states and restrained pixel assets. Preserve transactional editing, socket-only merging, payload previews and isolated test behavior. Run native regression and render checks after implementation.

## Verification boundary

Research and documentation only. Three reference screenshots and the existing local 720p Forge capture were visually inspected. No gameplay or renderer changes, no new mockup yet, and no new test run. The preceding 50-case result remains historical executable evidence; it does not establish usability or owner acceptance of this design.
