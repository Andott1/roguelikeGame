---
type: research-and-design-proposal
status: discussion-draft-not-implemented
updated: 2026-09-10
tags: [foci, runes, elements, usability, research, source-of-truth]
---

# Focus and Rune foundations — simple parts, deep combinations

> [!IMPORTANT]
> Arena v2 update, 2026-09-10: the user delegated completion of the recommended work order. [[ARENA_FOUNDATION_IMPLEMENTATION]] records the selected subset and implementation evidence; [[ARENA_SPELL_RULES_V2]] controls current arena semantics. Proposal-only language, audit findings and old content counts below preserve their earlier scope. They do not override the new runtime contract.

## Current authority

**Accepted direction:** establish useful, understandable Foci and Runes before continuing Weaver design. Use familiar names and individual mechanics; put complexity in combinations. Keep the fixed arena and deep spell programming. The user explicitly selected **basic spells safe; optional high-risk self-damage**.

**Still proposed:** seven elements, seven Focus candidates, individual renames, field separation, exact reactions, shop availability and implementation sequence below. This is a discussion and research artifact, not an implemented overhaul. Current behavior remains in [[FORMULA_LANGUAGE]] and [[IMPLEMENTATION_MATRIX]].

This note takes priority over the implementation sequence and content recommendations in [[ARENA_WEAVER_RUNE_PROPOSAL]]. Its eight Weaver candidates and 40-Rune pool are no longer the baseline to preserve. In particular, ordinary-fire immunity cannot remain Orra's defining advantage under universally safe basic spells. The earlier research remains useful evidence, but character rules must be revisited after the foundations are selected.

## Recommendation

Build a small vocabulary of spell parts that explain themselves. A Focus should tell the player **how it casts**. An Attack Rune should tell them **what the spell does spatially**. An Element should tell them **what happens to the target**. A Modifier or Trigger should tell them **how the spell changes or when another spell happens**.

Do not make a character-specific immunity the entrance fee for a basic element. Do not make every elemental hit deposit a persistent hazard. Do not preserve ten Foci or a planned Rune count if some choices have no distinct purpose. A smaller useful pool supports more practical experimentation than a larger pool containing traps.

The familiar four—Fire, Water, Earth and Wind—are useful anchors, but there is no universal complete elemental set. Ice, Lightning and Acid can remain separate, understandable tools when each has a clear job. This is a proposed vocabulary for this game, not an assertion that all players expect seven elements.

## What the current code actually does

The following findings come from static inspection, not a new balance playtest. Paths are relative to the project root, outside this vault.

| Concern | Executable evidence | Implication |
|---|---|---|
| Acid creates dangerous ground | `src/materials.lua`, `Materials:applyElement`: Acid deposits acid on ordinary application. `Materials:update` sends recurring hazard damage. | The cost of choosing Acid includes arena contamination even when the player only wanted a target debuff. |
| Basic Fire also creates ground | Ember ignites oil/resin, creates steam on water/brine, or otherwise deposits fire. | The element implicitly includes several material operations not communicated by its short name. |
| Most Weavers already have reduced own-field damage | `src/config.lua`: `playerReactionDamage = 0.20`. `Combat:fieldDamage` uses this for player-owned fields; Kest uses 0.45. | There is an 80% baseline reduction, but repeated damage can still disrupt survival and Ward recovery. Lack of immunity is not proof that Acid is mathematically unusable; the reported experience identifies a design problem worth addressing. |
| Orra has a narrow exception | `Combat:fieldDamage` bypasses player-owned fields labeled burning for Orra. | Enemy and neutral fields remain dangerous. There is no corresponding dedicated Acid immunity in this path. |
| General defenses exist | `Combat:damagePlayer` applies armor reduction, absorbs damage with Ward and sets a short invulnerability interval. | Those defenses do not make self-created floor damage a pleasant or clear default. |
| Mirror's discount is narrow | `src/formula.lua`, `Formula.compile`: `logicCostMultiplier` applies only to each Logic card's own cost. | It does not discount the main Attack, payload Attack or elemental cards. |
| Ground ownership is coarse | A material cell has one `owner`; deposits and elemental applications can replace it. Fire and Acid share the cell's damage callback and cause selection. | Safe-player/hostile-field rules need finer attribution. Simply skipping all player-owned cells could misclassify mixed hazards. |
| Overloads are not ten unique behaviors | `Combat:updateTelegraphs` has separate Shield, Coil and Orrery cases; other Foci share the fallback impact/push action. | Do not describe every current Focus as having an implemented unique Overload. |

### Mirror Spindle example

At rank 1, `Needle > On Hit > Pulse` costs **15 Mana and 12 Heat** before the Mirror passive. The Logic card itself contributes only 2 Mana and 3 Heat. A 30% Logic discount therefore changes the total to **14.4 Mana and 11.1 Heat**: savings of **4% Mana and 7.5% Heat**. These are arithmetic consequences of current data, before other build differences; they are not measured DPS differences.

The passive is wired, but the advertised 30% sounds much larger than its effect on this complete spell. The Focus also has different capacity, cadence and resource stats, so the calculation alone does not prove it is always inferior. It does show why the identity can feel weak and why the UI should compare whole-spell results.

### The larger mismatch

Current names mix different kinds of concepts: Ember is a small piece of fire, Frost is a condition, Storm describes weather, Brine is a material and Force is an abstract interaction. A player must first translate the words, then learn the actual mechanical categories. Acid also does damage over time, increases subsequent damage and creates a pool. Naming improvements should accompany a reduction in these bundled responsibilities.

## Reference research and transfer

### Magicka: combinations can carry the depth

Magicka 2's official description explicitly presents element combination, hybrid elements and always-on friendly fire as part of its cooperative identity. It permits combining up to five elements at a time. [1] The transferable idea is a small vocabulary supporting many spells; its friendly-fire policy is a separate design choice.

Johan Pilestedt's first-person Magicka postmortem explains why the team rejected suggestions that conflicted with its vision, including removal of friendly fire, and describes restoring the prototype's chaotic fun. [2] That is valuable counterevidence to any blanket claim that self-damage is inherently bad design. Cinderweave has a different context: continuous automatic casting, a confined arena and several simultaneously active Foci. Adapting the grammar while choosing safe basic spells is consistent with its own intended experience.

Do not infer Magicka's complete elemental rules from memory. Its official manual was found, but the web reader could not load the large PDF; its full rules are not treated as verified evidence here. The recommendation below does not depend on copying those rules.

### Noita: clarity is compatible with experimentation

Noita's official premise combines crafted spells with a simulated material world. [3] Its historical November 24, 2020 release notes also document clearer resistance descriptions, more functional names, perk descriptions before pickup and an attempt to distinguish Acid visually from toxic sludge. [4] Even a game built around discovery benefits from telling players what tools and hazards mean.

These historical notes are evidence of design iteration, not a current exhaustive resistance table. This report does not claim Noita supplies an immunity for every danger. Cinderweave should borrow compositional expression and consistent material rules without assuming every Noita risk is necessary for a different game.

### Wizard of Legend: spell roles can be familiar

The official description emphasizes combining elemental spells and supporting different styles, including direct combat and minions. [5] This supports a useful presentation model: the player can recognize a combat role before mastering every interaction. It does not establish that a particular element roster or weakness wheel is mandatory.

For Cinderweave, a clear Bolt, Blast, Beam or Summon is a better first explanation than a special name that obscures its purpose. A weakness wheel would add another memorization task; begin with visible reactions such as Water enabling Lightning, rather than unexplained damage bonuses between arbitrary element pairs.

### Nova Drift: make equipment change the build

Nova Drift's official examples show guided fragments and offensive shield combinations assembled from modular parts. [6] Its Glistering update describes simplifying burn terminology and replacing wordy or weak mechanics with more cohesive identities. [7] Both suggest a stronger Focus test: changing the Focus should produce a useful, inspectable difference in the whole program.

That difference can be cadence, effective range, area, support output or a repeat. It does not need a new private subsystem for every Focus. A modest stat benefit can work when its effect is obvious and valuable; Mirror's problem is not merely that it uses a percentage.

### Arena context

Brotato's official description places default automatic firing inside short waves with purchases between them. [8] This remains the most relevant structural reference for Cinderweave's action/build rhythm. The design inference is to spend complexity on Forge decisions while keeping ongoing output predictable enough for movement and dodging. None of these sources proves that the proposed roster will be enjoyable; the playtests below are necessary.

## Proposed elemental lineup

Use **Fire, Water, Earth, Wind, Ice, Lightning and Acid** as the candidate pool. The first six form the initial presentation; Acid is a clearly explained corrosion option, not an immunity-gated advanced trap. All seven should be usable by every Weaver. A neutral Attack also remains valid without an Element.

| Element | Proposed short description | Distinct job | Ordinary hit does not automatically… |
|---|---|---|---|
| Fire | “Burns enemies for damage over time.” | Sustained damage | Leave fire under every target. |
| Water | “Wets enemies and puts out burning.” | Reaction setup and cleanup | Create a water pool. |
| Earth | “Hits with extra impact. Shatters frozen enemies.” | Heavy hits, stagger and shatter | Raise blocking walls. |
| Wind | “Pushes enemies away from the hit.” | Displacement and space control | Move every material in the arena. |
| Ice | “Slows enemies. Repeated hits can freeze them.” | Control | Create slippery ground. |
| Lightning | “Arcs from Wet enemies to nearby enemies.” | Conditional crowd damage | Electrify every floor cell or stun indefinitely. |
| Acid | “Corrodes enemies so later hits deal more damage.” | Damage amplification against durable targets | Leave acid pools or duplicate Fire's damage-over-time role. |

These descriptions are proposed behavior, not current tooltips. Every damaging Attack still deals its base damage without a reaction partner. Water's setup utility should not require a second element just to make the equipped Attack functional. Exact damage contributions and costs need comparison against a neutral build.

Fire/Acid separation is intentional: Fire damages over time; Acid amplifies later hits. Do not invent an enemy armor system merely to justify the word corrosion—plainly describe the actual effect. If Acid proves universally mandatory, cap its amplification and adjust its opportunity cost before adding Acid-immune enemies that invalidate an entire build.

Earth and Wind split the present Force identity. Earth gets impact and frozen-target shatter; Wind gets directional push. This is a semantic redesign, not an automatic ID rename. Keep Brine as a possible environment material or lore term while presenting the equipped Rune as Water. Ice stays a directly accessible Rune so a player does not need two prerequisites for an ordinary ice spell.

### Reactions with a small, explicit contract

| Setup → follow-up | Proposed result | Tradeoff or limit |
|---|---|---|
| Water → Lightning | A capped arc to additional nearby enemies | Each enemy is visited once per reaction; arcs cannot create unlimited arcs. |
| Water → Ice | Faster freeze buildup | Bosses can resist hard control but still receive a useful capped slow or buildup payoff. |
| Ice/frozen → Earth | Consume freeze for a damage burst | Giving up control is part of the decision. |
| Fire/burning → Water | Extinguish burning | Useful cleanup; no free damage bonus is necessary for every combination. |
| Acid/corroded → any damaging Attack | Amplify the later hit | Capped, finite-duration debuff; no damage amplification recursion. |
| Fire + a separately authored Oil field | Ignite that field | Explicit field interaction; ownership and risk remain visible. |

Keep Wind useful through positioning: pushing enemies back into an existing field is already synergy. Earth also benefits from Acid without needing an invented “acid rock” reaction. Do not promise all 21 pairs a special result. Add Steam, Mud, charged pools or broad wind-driven field movement only after their purpose, visibility and implementation cost justify them. Existing reaction behavior must be preserved in old saves or explicitly migrated.

## Separate hits, fields and danger

The accepted safety rule concerns gameplay behavior, not just a tooltip badge. Basic player attacks, their normal descendants and ordinary player-created fields should not damage their caster. Enemy attacks and enemy/neutral hazardous ground remain dangerous. A dangerous optional Rune or Focus must say **“Can hurt you”** before acquisition and while editing.

Recommend a separate **Field** Attack Rune for intentionally leaving an area. `Acid > Bolt` corrodes a target; `Acid > Field` deliberately leaves a corrosion zone. A Field can consume a slot, Mana, Heat and area budget without also imposing self-damage. This separates persistent area output from elemental identity and leaves room for powerful deliberate hazard builds.

An explicitly dangerous modifier or Focus can allow self-damage in exchange for a demonstrated benefit. Do not silently make every Overload lethal: ordinary Foci can Overload through a cooldown and a safe device-specific discharge. High-risk Overloads must be an identifiable equipment choice. The existing decision that the Focus owns its base Overload remains in force.

Mixed fields need per-effect origin and risk attribution. A safe player Water hit must not relabel an enemy Acid pool as safe. An enemy effect should not turn a previously safe player field lethal merely by touching the same grid cell unless that conversion is an authored, warned mechanic. Reaction-created fire should inherit explicit source/risk information; a last-writer `cell.owner` string is insufficient.

Whether ordinary player Ice slows the player is still open: the accepted answer resolves self-damage, not all self-interference. Recommend safe movement for ordinary owned fields too, but validate and select that separately. Preserve the existing decision that ice is a non-colliding field; Earth walls are not part of this proposal.

Orra should later gain an offensive or positional advantage from Fire, not exclusive access to using it safely. An optional dangerous-Fire specialty could exist, but its equipment must be available and legible rather than randomly forcing her entire identity. No other Weaver needs mandatory acid boots, fire armor or a protection tax to use a basic Rune.

## Proposed Focus lineup

Test seven roles rather than preserve ten names. These are whole-program equipment candidates, not seven mandatory equipped slots. Keep the current six-equipped baseline until editing and combat evidence supports a change.

| Candidate display name | One-line identity | Two useful program directions |
|---|---|---|
| Wand | “Casts small spells quickly.” | Fast Fire Bolts; repeated Ice hits. |
| Staff | “Gives ranged spells more reach.” | Long-range Earth shots; Water carrier delivering a Lightning payload. |
| Bell | “Makes spells around you larger.” | Wind Blast for space; close Ice/Fire area control. |
| Orb | “Makes distant blasts and fields larger.” | Acid Field placement; ranged Fire Bombs. |
| Shield | “Restores more shield from support spells.” | Shield restoration with a Bolt; defense with close Wind control. |
| Totem | “Keeps summoned helpers active longer.” | A ranged helper; a helper with a local control program. |
| Echo | “Repeats your spell once. The repeat costs Mana and builds Heat.” | A simple repeated Bolt; a repeated carrier/payload program. |

The short text must be followed by real values and restrictions in the detailed view. Wand needs displayed capacity and resource limits; Staff must identify attacks whose reach can change; Bell must distinguish self-centered spells from remotely delivered blasts. Orb and Bell are worth keeping separately only if this distinction leads to different useful builds. Otherwise merge them.

Echo is a replacement candidate for Mirror, not an additional invisible discount. A built-in repeat saves a Rune slot, with the repeat's strength, price and delay displayed and tuned. It repeats a compiled program once; it cannot repeat its own equipment echo indefinitely. An explicit Repeat Rune can compose with it under a shared execution budget. If that is too expensive or redundant, the simpler fallback is to retain a renamed Mirror with a meaningful discount on the **entire triggered child**, not just the trigger card. Test these alternatives rather than stack both benefits.

A Focus should remain element-neutral. Fire Staff, Acid Staff and Ice Staff variants would multiply loot without necessarily adding decisions. The Rune already supplies the element. Likewise, do not make a Focus merely the immunity item needed to survive its advertised use.

### Disposition of all ten current Foci

| Current Focus | Proposed disposition |
|---|---|
| Surveyor Lens | Test as Staff; retain clear ranged role. |
| Needle Engine | Test as Wand; make fast/small tradeoff visible. |
| Pilgrim Bell | Shorten to Bell; self-centered area role. |
| Mortar Reliquary | Test its distant-area role as Orb, including explicit Field support. |
| Graven Shield | Shorten to Shield; distinguish Focus item from shield resource in the UI. |
| Rooted Choir | Test as Totem; summoned-program support must actually exist. |
| Mirror Spindle | Compare Echo replacement with whole-payload efficiency alternative. |
| Crucible Coil | Hold outside the first comparison; reaction bonuses may become a Rune/upgrade instead of a second elemental equipment layer. |
| Maw Lantern | Hold outside the first comparison; its support-range niche needs to beat a general area Focus on useful programs. |
| Volatile Orrery | Hold as a later explicitly dangerous Focus candidate, after safe base behavior is established. |

“Hold” is a proposed test-pool decision, not deletion of runtime data, art or saves. Existing Focus base and cast sprites remain reusable. Final Focus-specific Overloads must be selected before implementation; do not quietly replace the accepted ownership rule with one generic effect.

## Rune vocabulary and triage

Use ordinary labels first, optional lore in secondary flavor text. Describe verbs and outcomes before numbers. Keep Mana, Heat, health and shield terminology consistent across the Forge, combat HUD and Codex. Replacing Ward with Shield in player-facing text is a proposal that must be applied consistently; save IDs do not need to change.

| Current Runes | Proposed treatment |
|---|---|
| Needle, Pulse, Mortar, Blade, Beam, Familiar | Bolt, Blast, Bomb, Slash, Beam, Summon. These remain Attack shapes; Summon requires explicit child-program semantics. |
| Ember, Frost, Storm, Brine, Acid, Force | Fire, Ice, Lightning, Water, Acid; split Force responsibilities into Earth and Wind. |
| Split | Keep a finite number of copies of the same projectile; show their count. |
| Seek | Homing: “Shots turn toward enemies.” |
| Orbit, Pierce, Wide, Return, Spiral | Retain if distinct and supported; use plain descriptions and visible compatibility. “Larger Area” can replace Wide if clearer in testing. |
| Chain | Chain Hits; distinguish target-to-target jumps from Double Cast's separate authored spells. |
| On Hit, On Kill, When Done | On Hit, On Kill, On Expire; each visibly owns a child group with an explicit event definition. |
| Repeat, If Wet | Keep; clarify finite repetition and event-context checks. |
| Every Sixth | Hold from the first teaching pool; unexplained paid skipped casts are a poor basic lesson. |
| On Overload | Retain as a later control option after base Overloads are readable. |
| Ward, Repel, Magnetize | Restore Shield, Push, Collect. Push is a support action; Wind modifies a damaging Attack. If players do not value the distinction, merge rather than maintain duplicate jobs. |
| Transmute | Replace the opaque claiming concept with a candidate Clear Ground support action. Removing dangerous material is a redesign, not a rename of current ownership transfer. |
| Rupture | Hold; its acid/enemy-ground conditional damage is too narrow for the first pool without clearer payoff. |
| Oil Bloom | Oil Pool; explicit material placement, with ignition rules shown. |

This accounts for the current 33 identities without pretending all should ship unchanged. Add **Field** for intentional persistent areas and **Double Cast** for independent expressions. Add Delay when scheduling is ready. Defer Wrap, mana refunds and further conditions until this smaller vocabulary is useful and the evaluator is trustworthy. The previous seven-addition/40-Rune target is withdrawn as the next milestone.

### Deep combinations with simple parts

These use proposed scoped syntax, not the current flat parser. Brackets represent editor groups, not purchasable bracket cards.

```text
Fire > Bolt
```

A shot that burns its target, with no automatic fire pool.

```text
Water > Bolt > On Hit [Lightning > Blast]
```

A carrier wets its target before a Lightning blast checks for conductive targets. Each part has a short description; their sequence produces the interesting behavior.

```text
Double Cast [Ice > Bolt | Earth > Bolt]
```

Two distinct projectiles are launched. Execution order does not guarantee impact order; range, speed and intervening enemies matter. Use `Ice > Bolt > On Hit [Earth > Blast]` when an explicit hit sequence is desired, and still check freeze buildup rather than promising an instant shatter.

```text
Acid > Bolt > On Hit [Fire > Field]
```

Corrode a durable enemy, then intentionally leave a burning area. Under the accepted basic safety policy, those ordinary owned effects do not damage the player.

```text
Homing > Bolt > On Hit [Double Cast [Wind > Blast | Fire > Field]]
```

A guided carrier displaces a group and places a field. Whether the push helps or harms field coverage is a discoverable spatial tradeoff. A recipe should not be labeled synergistic merely because it compiles.

No hidden exclusivity to a Weaver is needed. Foci alter cadence, reach, placement or repetition; later Weaver rules can change incentives around the resulting spells.

## Making the overhaul reviewable and testable

First compare a neutral baseline, a basic Fire build and a basic Acid build on the same non-specialist character and difficulty. Measure enemy damage, time spent avoiding owned ground, shield interruptions and deaths attributed to owned output. After implementing the accepted safety rule, ordinary owned effects must produce **zero player damage**, including triggered descendants and mixed-material cases where ownership is preserved correctly. Enemy fields must still hurt.

Then compare Wand, Staff and one area Focus with the same small pool. Each candidate needs two meaningful programs and a visible whole-spell comparison. Show effective range/area, Mana per cast, Heat per cast, expected cadence and resource stalls. Do not display a headline discount without the actual total. Echo versus Mirror should be a specific later comparison, not a name-only patch.

For naming tests, ask players to predict an item before reading its long explanation. Ask what “Fire Bolt,” “Acid Field,” “Homing,” “Echo” and “On Expire” mean. Record misunderstandings rather than assuming familiarity. Include gamepad users placing, copying and moving child groups. Three new players and three experienced spell-builders can reveal usability problems; this small study is not evidence of statistical balance.

Recommended work order:

1. Select elemental jobs, hit/field separation and Focus candidates from this discussion.
2. Implement the accepted basic safety policy with accurate mixed-effect attribution and regression coverage; revise Orra's obsolete immunity identity through a separate selected rule.
3. Prove the small Rune vocabulary and three Focus roles in the Test Chamber, including one scoped carrier/payload example.
4. Implement deeper groups, scheduling and save-version handling incrementally. Keep deterministic budgets, once-only rewards and current run-integrity protections.
5. Compare Echo, support and summon Foci; remove or revise choices with no useful niche.
6. Resume Weaver design against the selected tools, then tune upgrades and shop distribution.

Semantic changes require versioned saves or an explicit rebuild flow. Renaming Ember's display label is different from removing its automatic deposits. Splitting Force and replacing Transmute cannot silently preserve old program meaning. No runtime edits, migrations or playtest results are claimed by this research update.

## Sources and limits

All sources accessed **2026-09-10**. Official descriptions support stated features, not causal claims about enjoyment. Historical developer accounts explain their own games; transfer to Cinderweave is original design judgment. No new reference-game playtest was performed.

1. **Pieces Interactive / Paradox Interactive. Magicka 2, official Steam description.** Living page. Element combinations, hybrid elements and friendly-fire identity. [Source](https://store.steampowered.com/app/238370/Magicka_2/).
2. **Johan Pilestedt. “Postmortem: Arrowhead Game Studios' Magicka.” Game Developer, August 30, 2011.** First-person developer account; page notes a 2024 header-image update. [Source](https://www.gamedeveloper.com/business/postmortem-arrowhead-game-studios-i-magicka-i-).
3. **Nolla Games. Noita, official site.** Living page. Spellcraft and simulated world premise. [Source](https://noitagame.com/).
4. **Nolla Games. Noita release notes, November 24, 2020 section.** Historical comprehension and resistance-description changes in a living archive. [Source](https://noitagame.com/release_notes/).
5. **Contingent99. Wizard of Legend, official Steam description.** Living page. Elemental spell combinations and different combat styles; no exact weakness chart inferred. [Source](https://store.steampowered.com/app/445980/Wizard_of_Legend/).
6. **Chimeric. Nova Drift, official site.** Living page. Modular build examples. [Source](https://www.novadrift.io/).
7. **Jeffrey / Chimeric. “Nova Drift: Glistering Update is now live!”** Official developer article, retrieved with a relative publication date; no exact date asserted. [Source](https://blog.novadrift.io/glistering/).
8. **Blobfish. Brotato, official Steam description.** Living page. Auto-fire, waves and shop structure. [Source](https://store.steampowered.com/app/1942280/Brotato/).

The Magicka manual was discovered at its official Steam-hosted URL but could not be fully fetched by the web reader; it is not used as a verified mechanics specification. Existing comparative research is preserved in [[WEAVER_RUNE_RESEARCH]].
