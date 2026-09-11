---
type: prototype-contract
status: shelved-stage-a-playable
version: 0.1.0
updated: 2026-09-10
tags:
  - rebuild
  - source-of-truth
  - decisions
---

# Expedition prototype v0.1 — Weatherbound

> [!WARNING]
> **Shelved as of 2026-09-10.** The user selected the fixed-arena game and deep Rune programming. This document preserves the earlier expedition contract and implementation history; references below to locked scope, future direction or next stages are historical. Stage A remains executable, but Stages B–D are not the active queue. Expedition formula, rank and Focus limits do not govern [[ARENA_WEAVER_RUNE_PROPOSAL]]. See [[../STATUS]] for current authority.


## Authority and purpose

**Design locked; Stage A authored skeleton is implemented as of 2026-09-09. Stages B–D remain pending.** The user explicitly delegated selection and documentation of the smallest expedition rebuild on 2026-09-09, then requested implementation of the authored skeleton. Codex selected the decisions below under that authority. These are delegated design decisions, not claims that the user personally chose each value or that human playtests have validated them.

This contract governs v0.1 wherever it differs from [[BOUNDED_EXPEDITION_REBUILD]] or the legacy GDD. The broader rebuild remains the future direction. Existing workbook answers remain intact; scoped resolutions are indexed under `EXP-01` through `EXP-12` in [[../open-questions/OPEN_QUESTIONS]]. The original design-lock task changed documentation only; the subsequent Stage A work adds the runtime subset recorded below.

## Stage A implementation record — 2026-09-09

Open **Expedition Prototype** on the title, or press P / gamepad Y. Use arrows/Tab and Enter or D-pad/A for menu focus. Select the seed row to type digits/Backspace; confirm increments it for controller use. In the field, use WASD/arrows/left stick/D-pad to move; Esc/Start pauses. Shelters require a separate departure confirmation. Continue restores the shelter or rolls back the current field/boss to its original front start.

Implemented: an authored three-sector map with two revisitable branches per sector, collision, camera and route overview; 180/15/2-second field/evacuation/introduction cadence; auto-firing placeholder Needle; three wardens with circle/lane warning primitives; two paused shelters with once-only 15% recovery; irreversible prior-sector closure; death/results; fixed-step simulation; a seed-local weather permutation; `expedition.lua` checkpoint isolation with `rulesVersion=0.1.0` and `skeletonVersion=1`. Failed saves leave the current state available for retry, including cancellation of normal quit. Terminal saves are non-resumable result records, not legacy progression awards.

Scope fixtures: one Needle, 100 Vitality/25 Ward, speed 180, three boss HP values 1440/1560/1680, 12-damage shots every 0.5 seconds within 440 units. The neutral test character reuses Mara's image without her passive. Warden warnings use patterned shapes and the existing danger audio cue. The upper/lower branches add about 16.1/17.1 seconds at baseline movement; the direct start-to-safe-entry path is about 31.1 seconds. Sector layouts repeat deliberately to isolate state-flow tests. Weather windows do not yet alter materials; branch squares are markers without rewards; field traversal has no enemies. Grassland/Snowfield/Thawline colors are temporary presentation, not implemented biome systems.

Stage B supplies actual starting Foci/four families, formulas, ranks, rarity, economy, XP, and enemy pressure. Stage C supplies materials, weather effects and landmarks. These are not inferred complete from carried-through placeholder save fields. Seed tests cover forecast permutation, not procedural maps or complete replay streams. See [[TESTING]] for the ten native cases and rendering evidence; human Stage D validation remains pending.

**Player promise:** prepare a small set of self-casting Foci, choose which opportunities to pursue before the weather closes in, and use the environment to survive three boss encounters.

The experiment succeeds when route choice, build investment, and weather manipulation affect the same decisions. More content is not an exit criterion. All numerical values below are versioned starting fixtures selected for Cinderweave, not industry standards. Change tuning through recorded v0.1.x revisions after evidence; changes to the three-front loop or content boundary require a new contract revision.

## Fixed content boundary

| Area | v0.1 commitment |
|---|---|
| Runtime | Single-player Windows, LÖVE 11.5; existing world/UI renderer and reusable assets |
| Entry | Separate Expedition Prototype entry; legacy run and saves remain separately accessible |
| Character | One neutral masked test Weaver using an existing sprite; no roster redesign or permanent stat bonuses |
| Map | One bounded three-sector expedition; Grassland and Snowfield terrain palettes with a visible transition |
| Run | Three field chapters, two minibosses, two untimed shelters, one final boss, death/results |
| Combat | Four Focus slots; four weapon chassis, one per family; automatic attacks and optional aim bias |
| Elements | Kinetic, Heat, Cold, Electric; limited floor-material reactions |
| Build | Common/Rare/Epic; ranks 1–5; one affinity and at most one simple modifier per Focus |
| Encounters | Five routine enemy roles; two miniboss kits; one final kit assembled from tested primitives |
| Exploration | Three major sites total; eight minor sites using four templates |
| Saves | Front-start rollback checkpoints and persistent shelter transactions, isolated from legacy saves |
| Generation | Authored graph first; seed-stable content placement in v0.1. Full CA/WFC terrain generation follows only after the loop passes |

Excluded: Legendary/Mythic acquisition, Masterworks, arbitrary trigger programming, additional characters/weapons, permanent power economy, contracts, Daily/Endless, online services, co-op, final art/audio production, freeform terrain destruction, and exact-frame replay. These exclusions apply to this slice, not automatically to 1.0.

## Run state and timing — EXP-06

`Setup → Front 1 → Transition → Miniboss 1 → Reward → Shelter 1 → Front 2 → Transition → Miniboss 2 → Reward → Shelter 2 → Front 3 → Transition → Final boss → Result`

Death from any combat state goes directly to Result and wins over pickups, rewards, or transitions in the same update. Pause, Insight selection, reward selection, and shelters stop simulation completely.

Each field chapter lasts **180 active seconds**: 0–90 exploration with rising enemy pressure, 90–120 weather warning/ramp, 120–180 severe weather. The next pattern and its effects are visible at chapter entry. Patterns occur once each; their order is a seeded permutation of Rainstorm, Heatwave, and Cold Snap.

At 180 seconds, stop optional-site progress and new routine spawns. A **15-second evacuation countdown** points to the sector's authored boss arena. Players can walk there; at countdown expiry survivors are transferred to its validated safe entry. This prevents travel distance from causing a soft lock. Existing enemies can still damage the player during evacuation; transition death has priority. Then clear residual enemies, hostile projectiles, and transient damaging fields without drops; preserve build, health, collected resources, and permanent map changes. Give a two-second non-damaging boss introduction. Persistent boss-arena materials are authored and cannot obstruct the entry.

Boss duration targets are **60–90 seconds**, with no instant-death timeout. At 90 seconds, clearly announce a capped pressure increase; tune the encounter to finish rather than introducing an unwinnable damage check. Severe weather ends before the boss; the boss uses explicit local material mechanics. A typical run targets roughly **13–15 active minutes**, excluding pauses and shelters. This replaces the earlier four-minute exploration plus 90–120-second weather proposal for v0.1 only.

Boss kills 1 and 2 grant their reward once, recover 15% maximum Vitality capped at maximum, resolve all queued Insights, then open the shelter. Final victory grants only a result/discovery record; there is no unusable final weapon reward or spendable post-final payout.

## Routes, layout, and landmarks — EXP-03, EXP-07, EXP-08

Start with an authored navigable graph: start, three sector loops, two shelter gates, three boss arenas. Each sector has a short safer path and a longer opportunity path that reconnect before the boss approach. Branches remain revisitable within the active sector. Departing a shelter permanently closes the previous sector, with a visible confirmation of forfeited sites. Weather changes risk, never deletes the only traversable route.

Use Grassland (dry growth, oil pockets, water) and Snowfield (ice, water, metal), both present in every run. Their mechanical distinction is material availability: Snowfield supplies more ice/water; Grassland supplies more ignitable surfaces. No additional biome stat multipliers in v0.1. Ice is a non-solid slow/shatter field, preserving the accepted `CORE-05` answer. No random critical-path destruction or affinity-required gate.

Size by measured travel rather than arbitrary pixel count: start-to-arena travel without combat should take 25–40 seconds; each optional branch adds 15–25 seconds of travel. Every required path supports two player collision diameters plus dodge clearance; arenas must allow all telegraphed attacks to be escaped by baseline movement. Adjust dimensions during the authored-map gate before adding layout variation.

| Major site | Placement and commitment | Deterministic payoff and limit |
|---|---|---|
| Upgrade Kiln | Sector 1 opportunity branch; 45 seconds inside its marked zone against guards | Promote one owned Common to Rare free; if none qualifies, +1 rank to an owned non-max Focus; otherwise 20 Aether |
| Sluice Works | Other sector 1 branch; 45 seconds defending a console | Choose drain or flood a marked optional corridor, opening a shorter dry path or a conductive pool; receive 10 Aether |
| Weather Beacon | Sector 2 branch; 45 seconds defending a relay | Reduce front 3 severe-weather duration from 60 to 30 seconds; its first 30 seconds become the warned ramp state; chapter stays 180 seconds; receive 10 Aether |

Site progress advances only while the player is inside the marked zone, pauses outside it, and expires on evacuation. Taking damage does not reset progress. Each site pays once. Major-site zones have no purchase overlay or time stop. Intended normal route: complete about two sites per run; completing all three is allowed if the player earns the time. No hidden cap forces the target.

Eight minor sites are distributed 3/3/2 across sectors, exactly two of each template: Scout (reveal that sector's branch hazards and rewards), Material Source (choose water or oil in a marked basin), Trigger (open a local bypass or activate a conductor), Cache (pick 10 Aether or immediate 10% maximum Vitality). Interaction is instant on deliberate proximity input; the opportunity cost is travel. Preview the consequence before input. No cache gives both rewards, no site regenerates, and no healing source may be farmed.

## Focus build and affinity rules — EXP-01, EXP-02, EXP-09

Start with a Common rank-1 Kinetic Needle (Projectile) and Common rank-1 Heat Emitter (Elemental). Two slots start empty. Every family is available through guaranteed shelter stock; no character passive biases this baseline test.

| Chassis | Behavior | Affinity limit |
|---|---|---|
| Needle / Projectile | Auto-targeted traveling shot | Kinetic default; Heat, Cold, or Electric can replace it |
| Cleaver / Melee | Visible forward sweep aimed at a nearby target | Same one-affinity rule |
| Emitter / Elemental | Short-range pulse that directly alters floor material | Heat default; Cold or Electric selectable; no Kinetic Emitter in v0.1 |
| Sentry / Engineering | Automatically deploy a stationary turret at a nearby validated point; expires after 10 seconds | Kinetic default; same three optional affinities |

Each Sentry Focus owns at most one turret and may replace it only when its deployment cooldown permits. Four global turrets maximum. No manual placement mode in the first slice.

Retain a small readable formula: fixed Attack → one Effect affinity → optional Modifier. Affinity replaces the previous damage identity, never stacks a second element. Projectile, Melee, and Engineering apply **50% of the Emitter's status buildup per equivalent base-damage unit** and cannot directly create water/oil/ice fields. They may ignite, freeze, or conduct through existing material. Dedicated Elemental attacks supply direct field control. Balance by sustained output, range, and exposure, not equal per-hit damage.

Rank damage multipliers: **1.00 / 1.15 / 1.30 / 1.45 / 1.60**. Rank 5 also grants 10% delivery range (sweep/pulse radius or turret targeting range as applicable). Rarity damage multipliers: **Common 1.00 / Rare 1.08 / Epic 1.18**. These multipliers affect damage only, not attack rate, status duration, currency, or reaction chain count. Common has no modifier slot; Rare and Epic have one. Available modifiers are Reach (+15% delivery range) or Tempo (10% shorter cast interval); no stacking. The modest Epic increment deliberately avoids another behavior subsystem in the first slice.

An extra rank-1 copy of the same chassis can be consumed to add one rank to an owned copy, preserving the target's affinity, rarity, and modifier. The donor's rarity gives no extra ranks. No same-rank doubling tree: with only two shelters it would make late ranks too dependent on duplicate luck. Rank upgrades can also be purchased directly. Max-rank copies cannot consume donors; compare and confirm the target/donor before merge.

Found rarity is intrinsic, and promotion is also possible. The Kiln grants the early promotion. Miniboss 1 grants one Seal, miniboss 2 grants two; shelter promotion costs one Seal for Common→Rare or two for Rare→Epic. No routine Seal drops. Promotion preserves rank and installed content; no promotion beyond Epic. Boss reward reveals offer a Rare rank-1 copy of each of the four chassis after boss 1, Epic copies after boss 2; choose one, or take 20 Aether instead. Elemental copies default to Heat, other copies to Kinetic. These fixed quality floors replace the proposal's Epic/Legendary random chances for this slice.

Editing, selling, merging, and replacing only occur in shelters. Use eight reserve slots; if full, a boss reward must replace a reserve copy or use the Aether alternative. Reward UI pauses; it cannot silently destroy equipped gear. Prototype starting damage/cadence should be calibrated against the acceptance encounters before broader balance: each chassis alone at Common rank 1 must defeat a baseline Pursuer, and matched-investment four-slot builds must beat each boss without requiring one specific affinity.

## Currency, XP, and recovery — EXP-04, EXP-05, EXP-10

**Insight XP and spendable Aether are separate**, honoring `CORE-03`. Ordinary kills grant XP; a separately capped subset grants Aether. XP never converts to Aether or Ward in this slice. Uncollected XP and ordinary currency expire at evacuation, with no end-front conversion. Earned queued Insights always resolve before the shelter. Show this policy in the warning and keep material/currency pickup shapes distinct.

Each chapter supplies at most 90 ordinary/elite XP: routine enemies grant 1, elites 5, stopping at the budget. Cumulative chapter thresholds 20/50/90 each award one Insight; chapter counters reset on advance, upgrades persist. At each Insight choose +5% additive base damage, +5 maximum Vitality (without healing), or +3% movement speed (total Insight movement bonus capped at 15%; replace capped offer with +5 Ward capacity without refill). No rerolls/banishes or random offer-generation subsystem yet. Maximum nine choices per run; rewards remain frequent without encouraging endless boss-add farming. Boss summons pay neither XP nor currency.

Target **80–100 Aether earned before each shelter**, conditional on collecting drops and accepting some opportunities. Start with zero. This is a target range, not guaranteed income:

| Front 1 or 2 source | Budget / rule |
|---|---|
| Ordinary kills | First 20 qualifying kills each pay 1; 20 maximum |
| Two scheduled elite encounters | 10 each, once; 20 maximum |
| Miniboss | 40 directly banked, once |
| Exploration | Cache currency and major-site payouts above; optional and separately ledgered |

Thus combat plus boss yields 80, and two 10-Aether opportunities yield 100. A less successful route may arrive with only the guaranteed 40 boss payout. Site completion does not secretly promise 100. Front 3 ordinary/elite currency is disabled because no shop remains; its currency Cache outcomes become a small XP bundle of 10 subject to the chapter cap. Clearly preview the substitution. Exploration geometry rewards remain useful. Unspent currency carries between shelters but has no permanent-power conversion at result.

| Shelter action | Cost and availability |
|---|---|
| Common / Rare / Epic rank-1 copy | 20 / 35 / 60 Aether |
| Direct +1 rank | 25 Aether; at most twice per shelter across the build |
| Replace an affinity | 15 Aether; compatible affinities always available |
| Install/replace Reach or Tempo | 15 Aether; requires a Rare/Epic slot |
| Repair | 20 Aether for 25% maximum Vitality; once per shelter; disabled at full Vitality |
| Reroll | 10, then 18, then 26, continuing +8 per visit |
| Sell reserve copy | 50% base rarity price rounded down; ignores rank, modifier, and prior spending |

Each shelter has four seeded rotating offers plus an always-available catalog of the four Common chassis. Rotating shelter 1 stock is two Common and two Rare; shelter 2 is two Rare and two Epic. Owned chassis occupies at least one rotating slot. A bought slot stays empty until rerolled. Locks persist through rerolls within a visit and saves, and clear on departure. Catalog copies are repeat purchases; no resale arbitrage because sale is below purchase price. Rerolls affect rotating stock only. Upgrades/affinities/repairs are explicit services, not lottery offers.

An 80-Aether visit can buy a Rare copy (35), a rank (25), and a repair (20). A 100-Aether visit can buy an Epic (60), a rank (25), and an affinity (15). A poor 40-Aether visit still supports two Common copies or a Common plus repair. These arithmetic checks establish purchasing power, not measured player income. Healing competes with build growth; neither boss recovery nor a shelter grants a free full heal. Ward persists and cannot regenerate by waiting in a paused screen. Legacy runtime Ward regeneration during active combat may be reused until separately tuned; entering or leaving shelter must not refill it.

## Weather and reaction minimum — EXP-08

Weather supplies readable opportunities and costs. Rainstorm applies Wet to exposed marked ground, enables capped conduction, and suppresses exposed fire. Heatwave dries those ground cells and enables oil/growth ignition. Cold Snap freezes marked water into slow/shatter fields. Each severe pattern changes only authored hazard patches; a visible safe path remains. Shelter roofs and bosses use their own authored safety masks. No opaque visibility reduction, uncontrolled flood simulation, or binary enemy immunities.

Required interactions: Heat + oil/growth ignites; Cold + water freezes; Heat + ice melts to water; Heat + water makes short-lived cosmetic steam; Electric + Wet/metal conducts; Kinetic + frozen target shatters and consumes freeze. Conduct once per target per event, at most four additional targets and one hop, with no reaction-trigger recursion. Status ticks never refresh their own duration. Reactions must behave identically for a fixed simulation state; weather changes substrate availability rather than hidden damage multipliers.

Player direct attacks do not damage their owner. Player-created hazardous material reactions can deal 20% of their nominal enemy damage to the player after a **one-second patterned/audio warning**, and can be lethal. Enemy/neutral fields use authored normal damage and the same minimum warning when created under the player. Retain the last converting actor as ownership for that reaction; subsequent independent reactions create new events. A target can take at most one material-damage tick per 0.5 seconds, choosing the strongest overlapping tick rather than summing all cells. Safety masks prohibit damaging field creation at shelter/boss entry. These bounded rules adapt material consequence without claiming Noita's physics fidelity.

## Enemy, readability, and input minimum — EXP-09

Introduce Pursuer and Shooter in front 1; add Charger in front 2; add Controller and Support in front 3. Optional elites reuse these roles with visible higher threat. Miniboss 1 combines a sweep and telegraphed charge. Miniboss 2 combines projectile lanes and marked conductive zones. Final boss combines those patterns in two health phases; no unique simulation subsystem. Supports cannot heal bosses; boss adds are capped and provide no farming rewards.

Movement, optional aim, interact, pause, and controller focus navigation cover the slice. Shelter UI uses directional focus and confirm/cancel; no required drag gestures. HUD always shows Vitality/Ward, current front/time, next weather, XP, Aether, four Foci, and objective direction. Put formula math and per-Focus resources in paused inspect. Hostile shapes/patterns remain legible with effects/shake/flashes disabled. A local prompt teaches the first affinity swap and environmental reaction; it can be dismissed and reopened. No new art prerequisite.

## Save and technical contract — EXP-11, EXP-12

Reuse the integrity invariants, not the legacy twelve-Surge state machine. Separate expedition save namespace and `rulesVersion=0.1.0`. Save at front start, shelter entry, and after every committed shelter transaction. Mid-field Continue restarts that front's original checkpoint, losing its later gains; disclose this beside Continue. Store seed/substream states, build, health, XP/currency budgets, site consumption, environment changes, forecast, and phase. Shelter Continue restores identical offers and undo/redo state. A failed save leaves the player in the current state with retry feedback. Death clears that expedition checkpoint and awards result/discovery once. Legacy saves are not migrated into expeditions.

Map construction order for this slice is authored macro graph → fixed biome masks → seeded placement into validated sockets → reachability check. Root seed plus rules version must reproduce placements, weather, encounters, and loot. Use independent named RNG streams; cosmetic changes cannot change gameplay. A fixed map is an intentional stepping stone: it validates travel and route pressure before topology randomness. The accepted graph→climate→CA→repair→WFC pipeline remains the later generation milestone, not a dependency for v0.1 acceptance.

Target fixed-step simulation and 60 fps on the recorded development machine at the dense reference encounter. Instrument active enemies, projectiles, turrets, material events, and frame time before setting new simulation caps. Keep legacy bounded formula/projectile protections where reused. Drop cosmetic work first; do not silently change logical damage to meet a frame budget. Steam Deck performance remains unverified until measured on that device.

## Implementation order and acceptance

**Stage A is implemented and passes its automated skeleton gates. Stages B–D are planned.** See [[IMPLEMENTATION_MATRIX]] and [[TESTING]]; full-v0.1 criteria below remain future requirements unless explicitly covered by Stage A evidence.

1. **A — Traversable skeleton:** authored branches, three timers, placeholder bosses, shelter pause/resume, death/result, separate checkpoint state. Prove one complete run before adding economy or a generator.
2. **B — Build and pressure:** four chassis, bounded formula subset, ranks/rarities, five enemy roles, separate XP/Aether, two functional shelters and transactional integrity.
3. **C — Expedition differentiation:** two material biomes, three weather patterns, six reactions, three major sites, eight minor sites, seeded content sockets and objective preview.
4. **D — Validate v0.1:** regression, deterministic seed corpus, keyboard/controller completion, human route/build tests. Only then consider CA/WFC and content expansion.

Required automated gates: death beats transition; each boss/site pays once; XP and currency caps stay independent; all Insight thresholds queue; no paused recovery; ranks/promotions preserve state; sales cannot generate profit; merges cannot discard a target silently; failed saves do not leave the run; checkpoint reload restores budgets/sites/forecast/RNG; all weather permutations preserve required routes; seed/version outputs match across repeat runs and cosmetic changes; every material reaction terminates within its bounds.

Required map corpus: seeds 0–99, all six weather orders, both environment-site choices; verify every start/boss/shelter path, safe spawn, site reachability, and no timer dead end. Seed replay here means reproducible initial conditions and checkpoint continuation, not an implemented input-video replay system.

Human gate: at least three testers, two runs each, logging seed, chosen routes, purchases, health at shelters, weather use, death cause, and active duration locally. At least two testers should independently use one material interaction deliberately and explain one skipped opportunity. Record at least one final victory and completions using two different dominant families; inspect whether one affinity is mandatory. Target 13–15 active minutes and roughly two sites on successful baseline runs; report deviations rather than forcing a pass. Check complete controller-only shelter flow and a dense encounter with cosmetic effects disabled.

Stop expansion and revise fixtures if landmarks are routinely ignored, all routes are trivially cleared, shops permit buying everything, recovery is a compulsory purchase every visit, or weather feels like unavoidable damage. These are prototype questions answered by evidence, not additional owner-decision gates.

## Research and decision trace

[[EXPEDITION_REFERENCE_RESEARCH]] separates verified source observations from our adaptations. [[DECISION_LOG]] records authority and tradeoffs; [[../open-questions/OPEN_QUESTIONS]] preserves the eight original questions and their scoped answers. Historical production questions outside this slice remain deferred rather than being marked globally solved.
