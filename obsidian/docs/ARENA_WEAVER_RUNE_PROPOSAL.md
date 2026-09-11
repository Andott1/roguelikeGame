---
type: design-proposal
status: superseded-in-part-foundation-review
version: 0.1
updated: 2026-09-10
tags: [weavers, runes, arena, proposal, source-of-truth]
---

# Arena Weavers and Rune programming — proposal v0.1

> [!IMPORTANT]
> Arena v2 update, 2026-09-10: the user delegated completion of the recommended work order. [[ARENA_FOUNDATION_IMPLEMENTATION]] records the selected subset and implementation evidence; [[ARENA_SPELL_RULES_V2]] controls current arena semantics. Proposal-only language, audit findings and old content counts below preserve their earlier scope. They do not override the new runtime contract.

> [!IMPORTANT]
> **Foundation review takes priority (2026-09-10).** [[FOCUS_RUNE_FOUNDATION_RESEARCH]] supersedes the next-step roster and Rune-count recommendations here. The user selected familiar, simple components and safe basic spells with optional high-risk self-damage. Focus/Rune jobs must be settled before Weaver rules; the 40-Rune target and Mara/Sen/Vey-first sequence are no longer the active baseline. Earlier candidates remain historical proposals, not accepted designs.

## Authority and recommendation

**Accepted:** return priority to the fixed-arena game with environmental and boss variation; preserve deep Noita-style programming and experimentation. Expedition Stage A remains an implemented, shelved experiment. Its four-Focus, restricted-formula and rank/rarity fixtures do not govern this arena proposal.

**Proposed:** the eight identities, new Rune inventory, grammar version, capacity experiments, resource rules and implementation sequence below. They are design recommendations informed by [[WEAVER_RUNE_RESEARCH]], not finalized roster decisions or executable features. Existing owner answers remain intact in [[../open-questions/OPEN_QUESTIONS]]. [[FORMULA_LANGUAGE]] describes the current game.

The central rule is **one shared Rune language, eight different reasons to use it**. Weavers change incentives. Foci retain their casting properties and base Overload identity. Runes describe the program. No proposed Weaver has an exclusive elemental library, a required single Focus, or a passive that disappears when the starter is sold.

Keep masked characters and existing working names. Titles below describe candidate mechanics; final naming and visual identities remain open. Exact magnitudes must follow prototype evidence. A cap or cooldown stated without a number is an implementation decision still to be settled, not permission to ship an unbounded effect.

## Candidate roster

| Weaver | Persistent rule to prototype | Familiar role | Two different build routes | Main constraint |
|---|---|---|---|---|
| Mara — Spellwright | One designated modifier-only bonus socket on each of her first three equipped Foci; normal Mana/Heat costs still apply. | Flexible builder | Seeking precision carrier; wide/orbiting local control | No extra Attack or control operator in the bonus socket; benefit does not scale to all six Foci. |
| Ivo — Bellwright | Close hostile hits build capped Resonance; the next eligible close cast spends it for stronger impact and push. | Close-range brawler | Pulse + Repel crowd control; returning Blade delivery | Must fight near danger; one contribution per root cast, not per projectile. |
| Sen — Brine Conductor | Applying a different Effect to the same enemy earns a capped reaction bonus. Repeating the same Effect does not. | Alchemist | Brine then Storm; Frost then Force | Target history and internal cooldown; no reward from self-generated bonus events. |
| Orra — Cinderskin | Own-burn immunity; occupying her own active fire during combat builds capped Embers for the next cast. | Fire-field specialist | Oil Bloom + Ember zone engine; mobile burning projectile build | Enemy fire remains dangerous; ownership and eligible combat time are explicit. |
| Vey — Glass Saint | Excess Ward restoration becomes capped charge for the next damaging root cast. | Defensive resource engineer | Ward + Needle engine; Ward + close Pulse build | Low Vitality; charge is spent once before branching and never multiplied independently per child. |
| Nera — Rime Cartographer | Slowed/frozen targets accumulate a visible fracture mark; a later Force hit consumes it for a burst. | Controller with delayed payoff | Frost Mortar then Force Pulse; Frost Beam then Force Needle | Control-resistant bosses receive a capped mark route without requiring hard freeze. |
| Kest — Hazardist | A genuine Focus Overload readies a capped offensive bonus on a later cast, while retaining that Focus's base Overload consequence. | Volatile engine builder | Fast Needle heat engine; expensive payload burst | No passive Aether farming; bonus casts cannot recursively create another free reward. |
| Pell — Threadkeeper | Bind one Familiar that executes a child program from its own location, paying through its parent Focus. | Summoner/programmer | Mobile Needle turret; Familiar carrying local Repel/Pulse support | One bound helper, finite lifetime and paid upkeep; autonomous programs share normal execution budgets. |

Mara's extra sockets are a capacity experiment, not a final advantage. If they make her the universal best choice, test a narrower modifier discount or a single enhanced Focus instead. Do not compensate immediately with the current generic damage penalty; first determine which benefit actually teaches construction while leaving room for other identities.

Ivo and Vey deliberately value different behaviors. Ivo wants proximity and impact; Vey wants restoration efficiency and protection. Sen rewards changing states; Nera rewards a setup and a later payoff. Orra uses the space occupied by a material field; Kest uses the Focus's resource cycle. These distinctions should remain visible even when they equip the same attacks.

Pell is the largest departure from the existing Salvage Clerk concept. A summon-oriented candidate fills a missing use for Familiar and Rooted Choir, but it adds autonomous scheduling and ownership questions. Treat this as an alternative to evaluate, not an approved rename or removal of the salvage fantasy. If preserving that fantasy matters more, test a separate salvage-to-program resource rule before committing.

### Starter demonstrations and growth

These are teaching kits, not locked loadouts. Tokens use proposed v2 syntax where brackets occur. Every kit must fit its actual socket/cost budget once tuned.

| Weaver | Candidate starter demonstration | First useful extension |
|---|---|---|
| Mara | Surveyor Lens: `Seek > Needle` | Compare `Wide > Pulse` against guided delivery on a different Focus. |
| Ivo | Pilgrim Bell: `Pulse` plus a close-control support example | Add Repel as a second cast group; later compare returning Blade. |
| Sen | Crucible Coil: `Brine > Needle > On Hit [Storm > Pulse]` | Replace both effects with Frost/Force and observe the changed reaction. |
| Orra | A cheap Ember projectile plus access to Oil Bloom | Test field ownership, safe occupation and leaving the fire before hostile pressure arrives. |
| Vey | Graven Shield: alternating `Ward` and `Needle` groups | Compare frequent small restoration with slower, larger restoration. |
| Nera | Frost delivery and an accessible Force follow-up | Move the follow-up into a timed or collision payload. |
| Kest | Volatile Orrery with a plainly displayed expensive cast | Compare high-Heat branching against faster low-cost casts. |
| Pell | Rooted Choir: `Familiar [Needle]` | Replace the child's attack with a local control or support program. |

Do not require a lucky first shop to activate a character's basic rule. More elaborate versions should still need discoveries and tradeoffs. A passive description must distinguish enemy fire from owned fire, restored Ward from overheal, root casts from child events, and slows from boss-immune hard control.

## A small library with a deep grammar

Retain the current **33 Rune identities** as the starting content pool. Evaluate seven additions for a **40-Rune candidate library**, staged by dependency. Forty is a bounded research proposal, not a target that must be filled before the next playable test. There is no evidence yet supporting the historical 72-Rune production target.

| Family | Current identities retained | Proposed additions | Candidate total |
|---|---|---|---:|
| Attack | Needle, Pulse, Mortar, Blade, Beam, Familiar | — | 6 |
| Effect | Ember, Frost, Storm, Acid, Brine, Force | — | 6 |
| Modifier | Split, Seek, Orbit, Pierce, Wide, Chain, Return, Spiral | — | 8 |
| Control | On Hit, On Kill, When Done, Repeat, If Wet, Every Sixth, On Overload | Double Cast, Delay, If Burning, If Frozen, Wrap | 12 |
| Support/resource | Ward, Repel, Rupture, Magnetize, Transmute, Oil Bloom | Mana Well, Coolant | 8 |
| **Total** | **33** | **7** | **40** |

“When Done” corresponds to current `on_expire`; consistent event naming is a UI decision. Every Sixth can remain its initial identity while a later generalized periodic gate is explored. Do not change either stored identifier merely to match new terminology.

### Preserve distinct jobs

- **Split:** copies the same projectile pattern. It does not author two different spells.
- **Double Cast:** evaluates two explicit sibling expressions in the same cast group. The siblings can have different attacks, effects and costs.
- **Repeat:** repeats one expression a displayed, finite number of times and pays for each execution. It does not advance to the next authored sibling.
- **Delay:** schedules a child expression after a displayed interval. Scheduled execution carries its original ownership, budget and resource reservation.
- **On Hit / On Kill / When Done:** bind a child expression to a carrier event. Event meaning must be precise, particularly for piercing and destruction.
- **If Wet / If Burning / If Frozen:** inspect event context and conditionally evaluate their child; they do not secretly invent an On Hit carrier.
- **Wrap:** explicitly reuses a marked prefix once per cycle. This is an advanced, bounded Cinderweave operator, not a claim to duplicate Noita's implicit deck behavior.
- **Mana Well / Coolant:** trade cadence or another resource for sustainability. They cannot create free infinite evaluation by repeatedly refunding themselves.

Keep all six Effects broadly available. Sen may prefer alternating them; Nera may prefer Frost/Force; another Weaver should still be able to construct those combinations. Elemental affinity should affect incentives, not forbid syntax.

Ranks should strengthen declared numeric fields such as damage, duration or radius. Branch count, trigger depth, wrap count and evaluation order should not change through a generic multiplier. Retain current rank behavior for current saves until an explicit progression decision and migration exist; do not import expedition Common–Epic ranks 1–5 into this work.

## Proposed language v2

### Editing and meaning

Keep ordered Rune cards, with child groups shown visually underneath their parent. Brackets in this document denote editor structure; they are not additional purchasable Runes. A player should be able to collapse a group, duplicate it, move it and see its scope without typing code.

Prefix Modifiers and Effects apply to the next expression. Applying a modifier before Double Cast supplies it to both branches; a modifier inside one branch stays local. A triggered child starts its own modifier scope. Persistent caster bonuses still apply according to their own explicit rules. This prevents accidental leakage from a carrier into every descendant while allowing deliberate group-wide construction.

```text
Ember > Double Cast [Needle | Pulse]
```

Both attacks receive Ember. Compare:

```text
Double Cast [Ember > Needle | Frost > Pulse]
```

Only the Needle burns; the Pulse applies Frost. This is a meaningful reason to rearrange the cards.

```text
Seek > Needle > On Hit [Double Cast [Frost > Pulse | Force > Pulse]]
```

A guided carrier delivers two local effects. Seek belongs to the carrier. Siblings execute in displayed left-to-right order, making Frost-before-Force deliberate and deterministic. The inspector must state whether the first effect reaches freeze/shatter thresholds; the syntax alone does not guarantee a reaction.

```text
Brine > Needle > On Hit [If Wet [Storm > Pulse]]
```

The hit first applies the carrier's effect, then checks Wet. The child can benefit from the same-hit Brine application, preserving an important current interaction explicitly.

```text
Needle > On Hit [Ember > Pulse] > When Done [Frost > Pulse]
```

These are sibling event handlers attached to the Needle, not nested handlers that overwrite each other. Proposed default On Hit fires once on the carrier's first eligible hostile hit. When Done means natural lifetime completion; a projectile destroyed on collision does not also gain a free expiration payload. Piercing carriers can hit and later expire. This differs from aspects of current behavior and therefore requires versioning and clear preview text.

```text
Needle > On Hit [Pulse > On Hit [Force > Pulse]]
```

This is a genuinely nested payload. The final Pulse is attached to the intermediate Pulse's first eligible hit. It shares the original root's ownership and budget; it is not an independent source of rewards or a fresh unlimited event tree.

### Cast cycle and cost rules

A Focus should have a visible read position through top-level cast groups: cast one group, wait its delay, advance, then apply the cycle reset delay at the end. This is an additional proposed timing model, not current runtime behavior. Begin with deterministic order; shuffle Foci can be considered later only if their previews and identity justify the extra complexity.

Mana and Heat remain separate per Focus. Compile the finite program's maximum resource reservation before a root cast; reserve child costs when the root is accepted, settle actual executed costs, and release unused reservations once handlers finish or expire. The implementation must define and test reservation persistence across pauses, saves and death. If that proves too complex for the first slice, use an explicitly documented up-front full-tree cost instead; do not silently choose a different payment point for individual operators.

A failed condition should not charge the child expression's Mana or Heat under the recommended reservation model. Evaluating a displayed gate may advance cadence/counters, but it must say so. Every Sixth should count six eligible cast opportunities visibly, with costs on the executed spell rather than unexplained expenditure on five skipped spells. A charged attack that deliberately pays while waiting should be a separately described mechanic.

Base Overload remains the Focus's identity, respecting the existing owner answer. Weaver and Rune effects can alter or respond to it. A child event must not reset the overload-reward guard. Kest's proposed bonus replaces the incentive to farm currency while idle; the current behavior is retained until a tested change is authorized.

### Bounded experimentation

Use a typed expression tree and a deterministic event queue. Every root cast owns a shared ledger for descendants, scheduled work, field creation, resource refunds and reward attribution. A multi-hit kill awards once regardless of how many handlers observe it. A Familiar's casts must have both per-cast budgets and an ongoing scheduler limit; finite lifetime alone is insufficient protection.

For the first parser experiment, test a maximum of **three trigger levels and 64 descendant action executions per root**. These are proposed safety fixtures, not measured performance limits. Preserve global projectile and field budgets as an independent constraint. Reject a statically excessive formula in the Forge with the offending branch highlighted. If a dynamic event limit is reached in combat, terminate that branch deterministically and expose the reason in the trace.

Wrap may revisit the marked prefix once per cycle; refund operators get one credit per physical Rune per cycle. Full costs and delays still apply to repeated actions. These rules allow powerful sustained engines without letting a refund recursively pay itself forever. Hidden truncation is unacceptable: preview both nominal output and limits.

Existing four-to-seven-socket capacities may constrain meaningful nested programs. Measure that before changing all Foci. Test one expanded-capacity Focus with eight sockets and, if necessary, twelve in the chamber. Keep six equipped Foci as the arena baseline while measuring editing burden and performance. Neither a capacity increase nor a Focus-count change is approved here.

## Teach the language without replacing discovery

The Forge should provide three synchronized views: ordered cards, a collapsible expression tree and a plain-language result. A step-cast trace should identify the current node, target/event context, resource changes and reason for any skipped branch. Run previews through the same evaluator as combat to avoid an attractive but inaccurate second implementation.

Show starter examples for direct attack, modifier, material setup, trigger, multicast and nested payload in that order. Experienced players should be able to skip explanations. Keep recipes as editable examples rather than mandatory evolution pairs. A successful unfamiliar arrangement should work because the grammar allows it, even if no designer named it.

The shared shop pool needs sufficient support for the current build. Prototype a guaranteed useful early component and modest weighting toward owned attack/effect families, with unweighted alternatives available. Do not guarantee an entire optimal sequence. Measure dead offers and the frequency of abandoning an intended build before selecting exact weights. Existing separation of XP and Forge Aether remains an accepted economy direction; this proposal does not settle the broader upgrade economy.

For gamepad use, moving a grouped expression must be one coherent operation. Highlight the destination's resulting scope before confirming it. Undo/redo should preserve group structure, paid transactions and resource previews. Cosmetic Rune icons cannot carry scope information by themselves.

## Implementation sequence and acceptance

| Experiment | Deliverable | Evidence to collect |
|---|---|---|
| 1. Language proof | Isolated v2 compiler/evaluator and chamber examples: modifier scope, Double Cast, one trigger, two-level nesting | Different permutations produce predicted differences; deterministic trace; costs and budgets reconciled. |
| 2. Three identity proofs | Mara, Sen and Vey as optional test candidates using a shared small Rune pool | Two builds per Weaver on different Foci; starter-swap identity remains; no dominant universal candidate. |
| 3. Arena integration | Versioned saves, Forge grouping, combat events, explicit error feedback | No reward duplication; pause/death cancel or preserve scheduled work correctly; controller editing complete. |
| 4. Roster comparison | Ivo, Orra and Nera candidates alongside existing characters | Proximity, field ownership and delayed payoff produce distinct decisions; bosses remain viable. |
| 5. Advanced engines | Kest and Pell candidates; Delay, resource operators and finally Wrap | No idle economy exploit, unbounded familiar queue or refund cycle; performance under combined six-Focus loads. |
| 6. Content selection | Keep, revise or cut candidates based on observed use | Final names, roster, loadouts, rank rules and counts explicitly decided; human playtest evidence recorded. |

Keep v1 saves on v1 semantics while the prototype is evaluated. Adding a parser-version field is preferable to silently rearranging old formulas into a new meaning. Migration requires example-by-example equivalence checks or an explicit player rebuild flow. Do not overwrite the current executable formula documentation with this design.

Minimum formative acceptance: players can explain their starter's personal rule, predict the two multicast examples, identify why a conditional branch failed and create a second useful build after changing Focus. Record editing time and explanation errors rather than inventing a universal “fun” score. Balance numbers follow observed behavior; this proposal does not claim a tested launch roster.

## Decisions still needed

The next design discussion should select which candidate personal rules deserve prototypes, especially Mara's capacity rule and Pell's change of fantasy. Exact passive amounts, event cooldowns, socket capacities, rank progression, condition cost policy, final operator inventory and launch roster size remain open. Research establishes a defensible direction; those choices require explicit decisions and playable evidence.
