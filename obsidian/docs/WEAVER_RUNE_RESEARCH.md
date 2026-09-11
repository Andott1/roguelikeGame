---
type: design-research
status: research-complete-proposal-unvalidated
updated: 2026-09-10
tags: [research, weavers, runes, arena, source-of-truth]
---

# Weavers and Runes — reference research

> [!IMPORTANT]
> Arena v2 update, 2026-09-10: the user delegated completion of the recommended work order. [[ARENA_FOUNDATION_IMPLEMENTATION]] records the selected subset and implementation evidence; [[ARENA_SPELL_RULES_V2]] controls current arena semantics. Proposal-only language, audit findings and old content counts below preserve their earlier scope. They do not override the new runtime contract.

> [!NOTE]
> The follow-up [[FOCUS_RUNE_FOUNDATION_RESEARCH]] is now the current recommendation. It audits hazards and Mirror Spindle, revises the elemental vocabulary and postpones Weaver selection. Findings below remain research history; ordinary-fire immunity is no longer a suitable exclusive character benefit under the accepted basic safety direction.

## Finding and scope

Cinderweave should concentrate its ambition in **spell construction inside a fixed arena**. A shared Rune language can support a distinctive roster when each Weaver changes the value of particular combinations throughout the run. Familiar identities—spellwright, brawler, alchemist, defender, summoner, elemental controller, and unstable caster—give players an understandable starting point. The interesting discoveries should happen inside those identities and across their boundaries.

The accepted direction is the arena game, with different environments and bosses, and **deep Noita-style programming and experimentation**. Expedition development is shelved. The individual roster, grammar, counts, tuning and milestones in [[ARENA_WEAVER_RUNE_PROPOSAL]] are recommendations, not approved implementation decisions. The current executable language remains documented in [[FORMULA_LANGUAGE]]. This research changes no gameplay.

There is no single industry-standard roster or spell grammar, and commercial success does not establish that one mechanic caused enjoyment. The evidence below identifies shipped patterns and documented development practices. Their transfer to Cinderweave is a design judgment that needs playtesting.

## Reference comparison

| Reference | Documented pattern | Useful transfer to Cinderweave | Boundary |
|---|---|---|---|
| Noita | Custom spells coexist with a simulated, destructible material world. [1] | Order, composition and material consequences should generate discoveries. | Its simulation, exploration, secrets and full wand behavior are separate production commitments. |
| Brotato | Six weapons, automatic firing by default, short waves and purchases between waves. [5] | Keep arena action readable and provide recurring uninterrupted build decisions. | Character penalties and weapon limits need to fit a programmable spell game. |
| Vampire Survivors | Minimal controls, escalating horde survival and repeated growth during runs. [9] | Make the result of a successful build immediately visible during combat. | A fixed evolution recipe alone cannot satisfy the requested programming depth. |
| Nova Drift | Modular upgrades combine into builds such as seeking cluster grenades and offensive shield systems. [10] | Let several simple interactions transform the use of a familiar component. | Its movement and gear model are not Cinderweave's six independent Foci. |
| Magicraft | Staff and spell combinations support multiple play styles, including summoning and elemental combat. [12] | A top-down game can make spell assembly its central attraction. | Its rooms, aiming and content scale are not requirements for an arena game. |
| 20 Minutes Till Dawn | Characters and weapons are selectable build components; upgrades and summons develop the run. [13] | Separate character identity from the weapon a player starts with. | Its “Runes” are persistent progression, unlike Cinderweave's socketed programs. |
| Slay the Spire development | Iteration, playtester feedback and metrics inform balance; data alone does not settle a conclusion. [14] | Test whether each Rune has useful contexts and inspect why players choose it. | Card pick rates are not a substitute for observing whether a spell editor is understandable. |

## Noita: retain the expressive structure

Noita's official description connects spell crafting to consequences in the world. Petri Purho's GDC session abstract describes the technology and emergent possibilities behind its falling-sand simulation. Those sources support the importance of interacting systems; they do not specify a complete wand interpreter. [1][2]

Community technical documentation describes draw operations, modifiers, multicasts and separate shot state for triggered spells. The indexed extracts distinguish drawing several spells from modifying the same projectile several times. Direct access to the wiki was unavailable during this research, so these are corroborating indexed descriptions, not a fully verified specification of Noita's edge cases. [4] The grammar proposed for Cinderweave is an original, explicit contract; it does not claim exact Noita compatibility.

Five properties are especially valuable:

1. **Order changes behavior.** Rearranging a formula should sometimes change its meaning, not just its display. A modifier applied to a whole multicast differs from one applied inside one branch.
2. **A spell can carry another spell.** A cheap delivery projectile can place an expensive local effect precisely. Delivery speed, lifetime and collision become build decisions.
3. **Casting properties matter.** Capacity, cadence, resource recovery and reset timing can make the same program behave differently on different Foci.
4. **Resources are part of the construction puzzle.** A fast but inefficient formula and a slow self-sustaining formula should both be possible. Strong engine combinations are a feature when their execution remains bounded and intelligible.
5. **Consequences are systemic.** Wet targets, fire fields and frozen enemies create opportunities that another spell can exploit. The arena provides enough space for this without requiring a procedural expedition.

The important distinction is between depth and obscurity. Hidden execution order, unexplained skipped casts and undocumented scope are not necessary for experimentation. Discovery can concern a powerful combination while the rules themselves remain inspectable. Cinderweave can expose a tree and step-by-step trace without revealing every possible build.

Noita's production history is also relevant. Kultima, Ojanen and Nylund's research examines a development trajectory exceeding a decade through interviews, development material and community involvement. [3] This is evidence of an unusually iterative project, not an estimate for how long Cinderweave needs. It supports a narrower production choice: invest in a reusable spell language and existing material interactions before expanding worlds, characters, art families and content counts simultaneously.

## Character identity: make the rule survive the starter

Brotato's community character documentation provides useful structural examples. Engineer changes the value and arrangement of structures; One Armed imposes a one-weapon constraint; Pacifist rewards surviving enemies at wave end. [6][7][8] These are different ways of changing build incentives, rather than merely supplying different starter weapons. Exact balance values are unnecessary to transfer that principle.

Cinderweave should avoid copying a constraint without its surrounding game. A Pacifist-style survival economy can conflict with mandatory boss kills. A one-Focus Weaver can undermine the pleasure of assembling several interacting programs unless it gains an equally expressive alternative. A penalty to general damage or experience does little to establish personality by itself.

The most useful test is simple: **replace the starting Focus and starting Runes, then ask what still makes this Weaver different**. A character should retain an affirmative rule with at least two plausible routes through the shared library. Their advantage need not apply to every build, but the shop should regularly present choices that mean something different for them.

Nova Drift provides a complementary lesson. Its official examples show ordinary components combining into a changed combat role. [10] Its Glistering update also documents reduced burn terminology, a more cohesive Viper design, and a Sanctuary redesign intended to transform a build. [11] More text is not inherently more depth. One rule with several consequences is preferable to four unrelated percentage bonuses.

Magicraft is particularly relevant as a top-down spell-construction reference, while 20 Minutes Till Dawn provides a familiar character-plus-weapon selection pattern. [12][13] Neither establishes the correct roster size or exact grammar. Together they support separating three decisions:

- **Weaver:** the persistent rule that changes build incentives and positioning.
- **Focus:** the device's casting properties, targeting and base Overload behavior.
- **Rune program:** the attacks, effects, control flow and support actions executed by that device.

Sharing Runes preserves discovery across characters. A familiar spell can become useful for a different reason on another Weaver. Element-exclusive libraries would reduce that transfer and multiply content and shop-balancing work. Elemental specialists can instead receive advantages for states, sequencing or material ownership without prohibiting other elements.

## Audit of the current game

The current data contains **8 Weavers, 10 Foci and 33 Runes**: six Attacks, six Effects, eight Modifiers, seven Logic Runes and six Supports. These are executable inventory counts, not the expedition's restricted build set. The relevant implementation is `src/data.lua`, `src/formula.lua` and `src/combat.lua` in the project root.

| Weaver | Current personal identity | What the starter supplies | Design issue |
|---|---|---|---|
| Mara | General damage penalty | Surveyor Lens targeting/range and Seek + Needle | Weak affirmative reason to select her after replacing the starter. |
| Ivo | Additional starting Ward | Pilgrim Bell area/push benefits; Pulse + Repel | Much of the advertised brawler identity belongs to the Focus. |
| Sen | Increased alchemy effectiveness | Crucible Coil reaction benefit; Brine setup | Has a real specialty, but can become an additive reaction-stat stack. |
| Orra | Own-burn immunity and water/brine movement interaction | Split + Ember + Needle | Stronger systemic identity; needs a clear reason to use her own fields. |
| Pell | Reduced experience gain | Mirror Spindle logic discount and Repeat + Needle | The repeat behavior is a Rune, leaving a penalty after the loadout changes. |
| Vey | Low Vitality and high Ward | Graven Shield Ward restoration | A recognizable defensive profile, but little spell-construction identity of its own. |
| Kest | Overload grants Aether and sets a power timer; increased own-field danger | Volatile Orrery's heat profile and base Overload | Already has a distinct engine; reward farming and feedback loops need careful treatment. Setting the timer alone does not prove an applied damage bonus. |
| Nera | Movement penalty | Frost + Mortar | Most of the control fantasy disappears with the starter. |

This does not mean all eight need replacement. Orra and Kest already point toward persistent systemic identities. Existing names and masked visual direction can remain while passives are explored. Final names, titles, attributes and starting kits remain open decisions.

### The current parser limits the proposed depth

`Formula.compile` primarily aggregates one main action, one trigger and one payload. A boolean payload state switches where later cards accumulate. Further trigger cards overwrite the trigger field; they do not create a general nested event tree. Many modifier permutations therefore produce the same aggregate result. Current Repeat is not a general delayed child program, and Split is not a multicast of independently authored expressions.

These are architectural differences, not missing tooltip polish. A deeper design requires scoped expressions, an execution plan and scheduled event contexts. Existing deterministic budgets and once-only rewards remain valuable foundations.

One particularly important behavior to make explicit is Every Sixth: skipped activations currently still pass through resource spending and count advancement. A player can reasonably mistake this for a free condition check. The proposal recommends visible gate semantics and a separate paid charging mechanic, rather than silently changing costs on saved formulas.

The current generic rank multiplier also needs review before grammar expansion. Increasing numeric strength is different from increasing the number of branches, payloads or repetitions. Each Rune should declare what rank changes; control-flow shape should remain stable unless the editor clearly shows otherwise.

## What would make the setup enjoyable?

The following are hypotheses to validate, not claims proven by reference-game sales or reviews.

**Immediate authorship:** one early edit should visibly change a spell. Seek, Split, Orbit, Pulse and a triggered payload are stronger demonstrations than a small hidden damage increase. A starter teaches one idea, while subsequent choices open alternatives.

**Readable specialization:** the roster screen should explain the character's persistent rule in one sentence, then offer examples. A player should be able to predict at least one useful Rune before entering a run.

**Recoverable experimentation:** the paused Forge and Test Chamber should support reversible rearrangement and safe test casts. Resource failure should explain itself. A discovered combination should be repeatable with the same program, state and seed.

**Cross-build surprise:** the controller can use fire as well as frost; the defender can turn support spells into an offensive engine; the alchemist can exploit several pairs of effects. Specialization should shift value without reducing each character to one required shopping list.

**A visible power curve:** Vampire Survivors' minimal-control growth and Brotato's recurring shop cadence offer useful pacing references. [9][5] Cinderweave should show increasingly capable spells while keeping the editing workload manageable. Six Foci containing deep programs could become tiring; duplicate, compare and collapse controls should be tested before increasing equipped Focus count or socket capacity.

**Trustworthy consequences:** self-created hazards can be exciting when ownership and damage sources are clear. The player needs to distinguish their own fire from hostile fire, and understand whether an Overload came from the Focus, a Rune or a Weaver interaction.

## Production and validation recommendation

Prototype **Mara, Sen and Vey** first: general construction, status sequencing and defensive resource conversion exercise different reasons to build formulas. Keep all eight existing characters available until replacements are evaluated. Orra, Ivo and Nera are the next candidates; Kest's economy and Pell's autonomous casting require additional safeguards. This is an order of experiments, not an approved cut to the launch roster.

The first comparison should use the same small Rune set and multiple Foci. Do not add dozens of cards to conceal a weak character rule. Give each candidate two contrasting builds, then deliberately swap the starter. If the character ceases to matter, revise the passive before adding content.

Giovannetti's Slay the Spire presentation argues for iteration, giving cards useful places, and combining metrics with feedback. It explicitly cautions against treating data as a conclusion. [14] For Cinderweave, record formula edits, abandoned purchases, condition failures, time spent in the Forge, actual damage/support contribution and the player's explanation of their spell. Compare players with similar experience and difficulty. A high win rate may reflect an easy starter or experienced players rather than a healthy character rule.

An initial formative study can use three experienced buildcrafters and three players unfamiliar with Noita. This is a small usability sample, not statistical proof of balance. Ask each player to predict a formula, modify it, explain the result and make a second build with a different Focus. Include gamepad editing. Revise the language where predictions repeatedly fail, and revise the roster where players repeatedly choose the same Runes for the same reason.

## Sources and evidence limits

All sources accessed **2026-09-10**. Store pages and living documentation describe products, not controlled enjoyment studies. No reference game was newly playtested for this report. Source descriptions are separated from the proposed Cinderweave rules above and in the companion proposal.

1. **Nolla Games. “Noita.”** Official game site, undated living page. [Official site](https://noitagame.com/). Product premise and simulated-world features.
2. **Petri Purho. “Exploring the Tech and Design of Noita.” GDC, 2019.** [Official session abstract](https://www.gdcvault.com/play/1025695/Exploring-the-Tech-and-DesignAt). Abstract consulted; the full presentation was not reviewed.
3. **Annakaisa Kultima, Riina Ojanen and Niklas Nylund. “Noita: A Long Journey of a Game Idea.” Transactions of the Digital Games Research Association 7(1), 2024.** [Open research paper](https://acris.aalto.fi/ws/portalfiles/portal/165507727/06_-_Kultima_et_al_-_Noita.pdf), [DOI](https://doi.org/10.26503/todigra.v7i1.2186). Development case study; not a wand implementation manual or causal player study.
4. **Noita Wiki contributors. “Expert Guide: Draw.”** Living community reference, undated. [Guide](https://noita.wiki.gg/wiki/Expert_Guide%3A_Draw). Search-index excerpts only; direct page access returned an access error. No unobserved wrapping or recursion edge cases are asserted from it.
5. **Blobfish. “Brotato.”** Official Steam description, living page. [Store page](https://store.steampowered.com/app/1942280/Brotato/).
6. **Brotato Wiki contributors. “Engineer.”** Living community documentation. [Character page](https://brotato.wiki.spellsandguns.com/Engineer).
7. **Brotato Wiki contributors. “One Armed.”** Living community documentation. [Character page](https://brotato.wiki.spellsandguns.com/One_Armed).
8. **Brotato Wiki contributors. “Pacifist.”** Living community documentation. [Character page](https://brotato.wiki.spellsandguns.com/Pacifist).
9. **poncle. “Vampire Survivors.”** Official Steam description, living page. [Store page](https://store.steampowered.com/app/1794680/Vampire_Survivors/).
10. **Chimeric. “Nova Drift.”** Official game site, living page. [Build examples](https://www.novadrift.io/).
11. **Jeffrey / Chimeric. “Nova Drift: Glistering Update is now live!”** Official developer update; retrieved page provides a relative date, so no exact publication date is asserted. [Developer article](https://blog.novadrift.io/glistering/).
12. **Wave Games / bilibili. “Magicraft.”** Official Steam description, living page. [Store page](https://store.steampowered.com/app/2103140/Magicraft/).
13. **flanne. “20 Minutes Till Dawn.”** Official Steam description, living page. [Store page](https://store.steampowered.com/app/1966900/20_Minutes_Till_Dawn/).
14. **Anthony Giovannetti / Mega Crit. “Slay the Spire: Metrics Driven Design and Balance.” GDC, 2019.** [Official presentation slides](https://media.gdcvault.com/gdc2019/presentations/Giovannetti_Anthony_SlayTheSpire.pdf). Slides consulted, particularly iteration, card relevance, feedback and limits of metrics.
