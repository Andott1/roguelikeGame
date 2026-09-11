---
type: priority-design-rebuild
status: shelved
priority: shelved
updated: 2026-09-10
tags:
  - design
  - rebuild
  - source-of-truth
  - priority
---

# Priority design rebuild — bounded expedition

> [!WARNING]
> **Shelved as of 2026-09-10.** The user selected the fixed-arena game and deep Rune programming. This document preserves the earlier expedition contract and implementation history; references below to locked scope, future direction or next stages are historical. Stage A remains executable, but Stages B–D are not the active queue. Expedition formula, rank and Focus limits do not govern [[ARENA_WEAVER_RUNE_PROPOSAL]]. See [[../STATUS]] for current authority.


> [!IMPORTANT]
> This document defines the broad rebuild direction. **[[EXPEDITION_PROTOTYPE_V0_1]] is the locked first-playable contract and overrides the provisional scope and numbers below for v0.1.** Stage A is now playable alongside the legacy prototype; build/economy, environment effects, and full validation remain pending. See [[IMPLEMENTATION_MATRIX]] for executable coverage.

## Purpose

Rebuild the game around a coherent, easy-to-explain loop: enter a seeded bounded environment, explore and build while three weather fronts reshape combat, defeat a boss at the end of each front, and use untimed shelters between fronts to make deliberate build decisions.

The design should combine:

- the readable item/build choices and compact combat pressure associated with *Brotato*;
- the escalating crowd pressure, reward reveals, and run build growth associated with *Vampire Survivors*;
- the systemic material and element interactions associated with *Noita*;
- stronger roguelike route commitment, scarcity, risk, and run-specific adaptation than a pure survivors-like arena.

This is not an unbounded open world. Each run uses one generated expedition map large enough to support route choice but constrained enough to validate, balance, finish, and remember.

## Decision language

- **Accepted** — direct user direction; safe to use as a design constraint.
- **Locked for v0.1** — delegated design choice recorded in [[EXPEDITION_PROTOTYPE_V0_1]]; actionable design, not verified runtime behavior or a permanent 1.0 commitment.
- **Provisional** — recommended starting value; discuss and tune before implementation.
- **Open** — requires an explicit decision or prototype evidence.

## Accepted foundation

- The run is a deterministic, seed-based bounded expedition.
- A run contains three weather fronts.
- Weather-front 1 ends with miniboss 1.
- Weather-front 2 ends with miniboss 2.
- Weather-front 3 ends with the final boss.
- Safe build intermissions are untimed and fully pause the expedition.
- The four core attack families are Projectile, Melee, Elemental, and Engineering.
- Melee attacks use readable sweeps or arcs as their common spatial grammar.
- The initial elements are Kinetic, Heat, Cold, and Electric. Similar concepts remain expansion content.
- The initial biome/environment and weather-interaction direction is retained.
- The five enemy behavior roles are retained: Pursuer, Shooter, Charger, Controller, and Support.

## Core run loop

```mermaid
flowchart LR
    A["Enter seeded expedition"] --> B["Explore, fight, and choose a route"]
    B --> C["Weather front escalates interactions"]
    C --> D["Front boss"]
    D --> E{"Front 3?"}
    E -- No --> F["Untimed safe shelter"]
    F --> B
    E -- Yes --> G["Run result and unlock progress"]
```

### Provisional cadence

| Chapter | Field play | End encounter | Intermission |
|---|---|---|---|
| Front 1 | Learn the seed, secure a first build direction, encounter weather 1 | Miniboss 1 and a rarity-biased reward reveal | Untimed shelter |
| Front 2 | Commit to a route and build, weather 2 introduces a stronger interaction | Miniboss 2 and a stronger reward reveal | Untimed shelter |
| Front 3 | Final preparation under the most disruptive weather | Final boss | Results; no combat-power chest for an already finished run |

The boss transition should begin after the weather front resolves, with a short deterministic warning and cleanup window rather than an abrupt spawn on the exact timer boundary.

### Untimed shelter contract

While a shelter is open:

- the run clock, weather, enemies, projectiles, hazards, cooldowns, and status durations are paused;
- the player can inspect the build, map, discovered landmarks, and next-weather forecast;
- purchases, rerolls, repairs, upgrades, and weapon management are allowed;
- waiting does not generate healing, currency, cooldown recovery, or any other advantage;
- the run autosaves on entry and requires a deliberate resume action;
- any future score timer excludes shelter time.

This makes the shelter both the build phase and a real pause screen.

## Combat model

### Four attack families

| Family | Primary spatial identity | Environment role | Main balancing risk |
|---|---|---|---|
| Projectile | Discrete ranged shots, volleys, piercing lines, or aimed travel | Safely triggers distant materials and reactions | Can become the universal safest option |
| Melee | Close-range sweeps, arcs, spins, or thrust-followed sweeps | Pushes through or clears nearby material zones | Must remain readable in crowds and worth its exposure |
| Elemental | Fields, bursts, streams, pulses, or direct material manipulation | Highest buildup and terrain-reaction authority | Can overlap every other family if its boundary is vague |
| Engineering | Placed or deployed turrets, traps, emitters, mines, and utility gadgets | Creates persistent control points and prepared reactions | Can encourage passive camping or excessive object counts |

The user-selected taxonomy is retained, with one boundary: **Elemental** is treated as a delivery family specializing in direct status and environment manipulation, not merely a damage color. Projectile, Melee, and Engineering may later receive limited elemental affinities, but they should not match a dedicated Elemental weapon's buildup or terrain control.

### Four core elements

| Element | Combat identity | Environment examples | Counterweight |
|---|---|---|---|
| Kinetic | Impact, knockback, stagger, armor break, shatter | Moves loose objects, breaks brittle terrain, spreads material by force | Low persistent area control |
| Heat | Burn, ignition, damage over time, thaw | Ignites dry growth or oil, melts ice, creates steam with water | Can remove useful frozen terrain and increase hazard spread |
| Cold | Slow, freeze, brittleness, preservation | Freezes water or wet targets, creates ice, suppresses fire | Lower immediate damage and can create slippery danger |
| Electric | Chain, stun buildup, device interaction | Conducts through wet ground and metal, powers or overloads devices | Needs conductive routes and strict chain limits |

Biomes and weather modify **buildup and environmental opportunity**, not binary immunity. Example: snow makes Cold buildup easier and Heat decay faster, but a snow enemy is not automatically immune to Cold.

### Open combat boundary

Decide whether non-Elemental weapons can roll elemental affinities at all. The recommendation is yes, but at lower buildup and with one affinity maximum. This preserves cross-family build variety without erasing the Elemental family's reason to exist.

## Weapon rank and rarity

### Recommended structure

Rank and rarity should be orthogonal:

- **Rank 1–5** represents investment in the current copy: reliable numerical growth and one rank-capstone improvement.
- **Rarity** represents the weapon's base power budget, behavior complexity, modifier capacity, and reward excitement.
- A rank-5 Common is intentionally weaker than a rank-5 Mythic, but should still be capable of completing a coherent run.
- Duplicate merging raises rank. Rarity promotion should be a scarce, explicit boss/landmark/forge choice rather than automatic duplicate fusion.

### Provisional five-tier curve

| Rarity | Power-budget multiplier | Behavior budget | Intended source |
|---|---:|---|---|
| Common | 1.00× | Core behavior | Routine offers and early rewards |
| Rare | 1.08× | Core behavior plus one modifier allowance | Routine offers, landmarks, miniboss 1 |
| Epic | 1.18× | Strong modifier or interaction hook | Major landmarks, miniboss rewards |
| Legendary | 1.30× | Build-defining behavior | Late major rewards and miniboss 2 |
| Mythic | 1.45× | Exceptional rule change with a constraint | Extremely rare late promotion or reward |

Provisional rank multipliers are 1.00×, 1.15×, 1.30×, 1.45×, and 1.60×. Under this curve, rank-5 Common has a 1.60 budget and rank-5 Mythic has a 2.32 budget before behavior differences.

Do not multiply every stat by the full rarity budget. Spend part of that budget on behavior, reach, reliability, or utility so rarity creates distinct decisions rather than five colors of raw damage.

### Scope control

The five named tiers are a valid full-design target, but implementing five rarities across five ranks immediately creates 25 balance states per weapon before modifiers. The first playable rebuild should expose Common, Rare, and Epic only. Legendary and Mythic remain data-model slots until the loot loop is fun and the earlier bands are balanced.

Use borders, reveal timing, audio, and restrained VFX to communicate rarity. Do not require separate sprite art for all 25 combinations. Legendary and Mythic may earn a more significant visual change later.

### Provisional reward rules

- Miniboss 1 guarantees at least Rare and has a modest Epic chance.
- Miniboss 2 guarantees at least Epic and has a modest Legendary chance.
- The final boss grants account progression, unlock choices, or future-run discovery rather than a weapon that cannot be used in the completed run.
- Mythic should be earned through a rare promotion path or exceptional late-run condition, not a routine shop roll.

Exact odds remain open until the number of reward opportunities per run is known.

## Landmarks

Landmarks exist to make the generated map strategically legible. A landmark should ask a route, resource, or risk question; it should not be only a differently shaped loot container.

### Major landmarks

Major landmarks are optional 60–120 second commitments that can change the build or the rest of the run. Generate **three candidates per expedition**, positioned so a normal route can reasonably complete two.

| Function | Player decision | Example payoff |
|---|---|---|
| Upgrade site | Spend currency or survive a guarded interaction now | Rank increase, rarity promotion, or one-of-three weapon transformation |
| Weather site | Spend time/resources to alter a future front | Reveal, delay, weaken, redirect, or trade one weather effect for another |
| Resource site | Remain exposed while pressure increases | A large currency/material extraction payout |
| Environment site | Permanently change part of the generated map | Drain/flood a basin, open a shortcut, create a conductive route, or prepare a boss approach |
| Challenge site | Accept a visible rule until the next boss | Rarity-biased chest or special promotion resource |

These are functional templates, not final lore names. A seed selects three and binds each to the local biome/material grammar.

### Minor landmarks

Minor landmarks are 5–20 second discoveries. Generate **about eight per expedition**, with exact count scaled by map size.

- small cache with currency or a consumable;
- repair/rest point that trades another resource for recovery;
- reroll token or shop discount;
- temporary weather shelter or resistance zone;
- local material source such as water, oil, metal, or dry growth;
- scouting point that reveals nearby routes, weather, or points of interest;
- one-use environmental trigger such as a gate, pump, heater, or conductor;
- bargain that grants a temporary advantage plus a visible weather or combat penalty.

At least half of minor landmarks should involve a decision or map interaction. Pure caches should be capped so exploration does not become icon collection.

## Progression and expedition economy

Routine combat should feel rewarding, but unlimited ordinary-enemy currency creates a farming incentive in an untimed exploration space. Use a **seeded per-front payout budget**:

| Source | Provisional share of spendable run currency |
|---|---:|
| Routine combat drops, capped per front | 20% |
| Elites and dangerous optional encounters | 20% |
| Minor and major landmarks/objectives | 25% |
| Weather-front completion and bosses | 35% |

Experience can remain the frequent reward from ordinary enemies. Currency drops stop after the current front's routine-combat budget is exhausted; the UI need not expose this as a hard bar, but the director must not reward infinite stalling.

### Provisional normalized shelter prices

Normalize one expected front's total income to **100 currency** before setting real denominations:

| Purchase | Starting price |
|---|---:|
| Common weapon/card | 20 |
| Rare weapon/card | 35 |
| Epic weapon/card | 60 |
| Legendary offer | 90 and late-run gated |
| Mythic offer | Not sold routinely |
| First reroll in a shelter | 10, then +8 for each additional reroll |

These prices are placeholders for simulation. Rarity promotion, healing, selling, duplicate value, and unspent-currency conversion remain open. Prices should be retuned only after a deterministic run-income model says how many meaningful purchases each shelter is expected to support.

## Biomes, weather, and environment

The initial environment model remains:

- each biome changes terrain composition and probabilities rather than functioning as a cosmetic skin;
- weather modifies material state, movement, visibility, element buildup, and route safety;
- every weather effect should present both a danger and an exploitable opportunity;
- generated climate and weather schedules are reproducible from the expedition seed;
- biome modifiers never create untelegraphed hard immunities.

The first prototype needs only two biomes and three weather patterns. Additional biomes should wait until one material interaction produces a meaningful route or combat decision in both prototype biomes.

## Deterministic procedural-generation pipeline

Cellular automata and Wave Function Collapse solve different layers. They should be combined, but neither should own the expedition's macro structure.

```mermaid
flowchart TD
    S["Root expedition seed"] --> R["Independent deterministic RNG streams"]
    R --> G["Macro region graph and critical route"]
    G --> C["Climate and biome field"]
    C --> A["Cellular automata inside region masks"]
    A --> P["Connectivity repair and path guarantees"]
    P --> W["WFC for local tiles, transitions, and landmark dressing"]
    W --> L["Place encounters, landmarks, weather, and loot"]
    L --> V["Validate reachability, fairness, and arena dimensions"]
    V --> O["Playable deterministic expedition"]
```

### 1. Seed and independent random streams

Derive stable sub-seeds for macro layout, climate, cellular terrain, WFC decoration, landmarks, weather, encounters, loot, and cosmetics. Changing loot code must not silently move a landmark or change the weather schedule for the same root seed.

### 2. Macro region graph

Generate the critical structure first: start, two shelter gates, two miniboss approaches, final arena, major route alternatives, loops, and landmark regions. Use a graph or constrained room/region planner. This layer guarantees that the run has an understandable beginning, middle, and end.

### 3. Climate and biome field

Assign broad biome and material tendencies using low-frequency noise, Voronoi regions, or weighted region labels. The exact field technique is secondary to keeping transitions broad, seed-stable, and subordinate to route guarantees.

### 4. Cellular automata for organic terrain

Within each region mask, use seeded cellular automata with fixed initial fill probabilities, neighborhood rules, and iteration counts to form caves, grass clusters, snowbanks, pools, burnable growth, or rubble. Then flood-fill and repair disconnected required paths. Cellular automata must not be allowed to close a critical route after validation.

### 5. WFC for local construction

Use WFC after entrances, exits, path widths, collision boundaries, and boss arenas are pinned. Its role is local tile adjacency: ruins, settlements, transitions, walls, room dressing, and landmark modules. Use bounded retries and a deterministic fallback module when constraints contradict. Do not depend on unlimited rerolls.

### 6. Deterministic validation and repair

Validate at minimum:

- start-to-boss and boss-to-shelter reachability;
- at least two meaningful route choices where promised;
- safe spawn radii and attack-telegraph space;
- boss-arena dimensions and exits;
- landmark accessibility and intended route cost;
- weather-specific safe and hazardous routes;
- absence of critical soft locks after environmental state changes.

Prefer deterministic repair over discarding an entire seed. If rejection is unavoidable, record the rejection count in the seed derivation so replay produces the same accepted map.

## Enemy behavior roles

The accepted initial roles are intentionally content-neutral:

| Role | Pressure created |
|---|---|
| Pursuer | Occupies nearby space and tests movement |
| Shooter | Creates ranged lanes and forces repositioning |
| Charger | Telegraphs a burst path and punishes static play |
| Controller | Alters terrain, hazards, visibility, or movement options |
| Support | Protects, accelerates, repairs, or empowers other enemies |

Enemy identity should emerge from role plus biome/weather interaction. Names, factions, and final rosters are deferred.

## First rebuild prototype boundary

The smallest useful prototype should contain:

- one deterministic bounded map with graph-first generation;
- two biome regions with one meaningful transition;
- three short weather fronts;
- two miniboss gates, two untimed shelters, and one final boss gate;
- one weapon in each of the four attack families;
- Kinetic, Heat, Cold, and Electric interactions at a minimal systemic level;
- Common, Rare, and Epic rarity only, with ranks 1–5;
- three major-landmark templates and four minor-landmark templates;
- one enemy implementation for each of the five behavior roles;
- deterministic seed replay plus automated reachability and generation checks.

This prototype should answer whether route choice, weather interaction, and build growth reinforce one another before expanding content or rebuilding presentation.

### Historical recommended defaults — superseded for v0.1

- **Biomes:** Grassland and Snowfield. Their contrast makes Cold naturally strong in snow, while Heat creates meltwater and Grassland can shift between wet/conductive and dry/flammable states.
- **Weather:** Rainstorm, Heatwave, and Cold Snap. Use all three once per prototype run in a seed-determined order. Later seeds may use weighted repetition only after each weather type is individually proven.
- **Major landmarks:** Upgrade Site, Weather Site, and Environment Site. These directly test build growth, forecast manipulation, and terrain authorship—the three central promises of the rebuild.
- **Minor landmarks:** Scouting Point, Material Source, one-use Environmental Trigger, and a pick-one Cache. Each can be implemented without a bespoke subsystem.
- **Field cadence:** roughly four minutes of exploration/escalation followed by 90–120 seconds of severe weather, then a 60–120 second boss. Tune each front separately after playtests rather than forcing identical lengths.
- **Shelter purchasing power:** target two meaningful purchases and one small action per shelter at expected income. A shop that routinely permits buying everything removes adaptation.
- **Recovery:** health persists. Each boss grants a modest fixed recovery and each shelter offers one capped paid recovery; there is no free full heal.
- **Routes:** branches are initially revisitable. Weather, enemy pressure, and opportunity cost discourage full clearing; hard route locks can be tested later only if backtracking dominates optimal play.

## Original decision questions — resolved for v0.1

1. Can Projectile, Melee, and Engineering weapons roll limited elemental affinities?
2. Is rarity intrinsic to a found weapon, promotable during the run, or both?
3. Which three major-landmark functions should enter the first prototype?
4. What is the desired expected purchase count at shelter 1 and shelter 2?
5. Does health persist unchanged through shelters, or can the player buy/cap recovery?
6. How long should each field chapter last before its weather-front boss transition?
7. Does choosing a route ever lock the unchosen branch, or can it be revisited at a time/opportunity cost?
8. Which two biomes and three weather patterns best prove the environment system with the least content?

All eight questions are now answered under delegated authority in [[EXPEDITION_PROTOTYPE_V0_1]] and `EXP-01` through `EXP-08` in [[../open-questions/OPEN_QUESTIONS]]. In order: limited single affinities; found and promotable rarity; Kiln/Beacon/Sluice; 80–100 income supporting two investments plus one small action; persistent health with capped recovery; 180-second fields; revisitable local branches with sector closure on departure; Grassland/Snowfield and Rainstorm/Heatwave/Cold Snap. Original wording is preserved for traceability, not as an active gate.

## Implementation boundary

The prototype design boundary is locked under the user's 2026-09-09 delegation. The subsequent authored-skeleton request implemented Stage A; [[IMPLEMENTATION_MATRIX]] tracks this separately from the remaining work. Next is Stage B build/economy and enemy pressure. Full graph/climate/CA/WFC generation remains later work; Stage A uses a fixed authored graph and seeded weather forecast, with seeded content sockets still to follow.

## Research basis

- [Noita official site](https://noitagame.com/) — procedural generation combined with simulated materials and permanent-death runs.
- [Risk of Rain 2 design interview](https://www.gamedeveloper.com/design/how-moving-from-2d-to-3d-shaped-the-design-of-i-risk-of-rain-2-i-) — a small team used authored maps with variations instead of fully procedural landscapes, supporting bounded and validated structure.
- [Ravenswatch official site](https://ravenswatch.com/en/) — randomly generated activity maps with exploration, build growth, and a boss deadline.
- [Unexplored 2 level-generation notes](https://www.ludomotion.com/blogs/level-generation/) and [place-generation notes](https://www.ludomotion.com/blogs/the-place/) — multi-stage generation that establishes higher-level structure before detailed terrain.
- [Original Wave Function Collapse repository](https://github.com/mxgmn/WaveFunctionCollapse) — local-pattern generation, propagation, and contradiction behavior.
- [Wave Function Collapse explained](https://www.boristhebrave.com/2020/04/13/wave-function-collapse-explained/) — WFC as local adjacency constraint solving and the need for additional techniques to guarantee large-scale structure.
- [Against the Storm seasons](https://wiki.hoodedhorse.com/Against_the_Storm/Seasons) and [biomes](https://wiki.hoodedhorse.com/Against_the_Storm/Biomes) — recurring weather phases and biome-specific run modifiers.
- [Noita biome modifiers](https://noita.wiki.gg/wiki/Biome_modifier) — seed-driven environmental variants that affect temperature, liquids, humidity, and projectile behavior.

## Related records

- [[STATUS]]
- [[docs/DECISION_LOG]]
- [[docs/IMPLEMENTATION_MATRIX]]
- [[open-questions/OPEN_QUESTIONS]]
- [[docs/CINDERWEAVE_GAME_DESIGN_SPEC|Legacy game design specification]]
