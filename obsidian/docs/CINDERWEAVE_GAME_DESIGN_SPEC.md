# Cinderweave

> [!IMPORTANT]
> Arena v2 update, 2026-09-10: the user delegated completion of the recommended work order. [[ARENA_FOUNDATION_IMPLEMENTATION]] records the selected subset and implementation evidence; [[ARENA_SPELL_RULES_V2]] controls current arena semantics. Proposal-only language, audit findings and old content counts below preserve their earlier scope. They do not override the new runtime contract.

> [!IMPORTANT]
> Latest design discussion: [[FOCUS_RUNE_FOUNDATION_RESEARCH]]. Focus/Rune foundations precede Weaver selection; basic spells safe with optional high-risk self-damage is accepted direction. The historical ordinary self-damage, content counts and names below are not finalized overhaul rules.

> [!IMPORTANT]
> The fixed-arena direction is current again as of 2026-09-10; expedition development is shelved. This GDD remains the arena baseline with historical, unfinalized production targets. [[WEAVER_RUNE_RESEARCH]] and [[ARENA_WEAVER_RUNE_PROPOSAL]] record the latest research and proposed changes. Specific roster and v2 grammar rules are not approved or implemented. [[FORMULA_LANGUAGE]] and [[IMPLEMENTATION_MATRIX]] distinguish current behavior from targets.

> **Program the storm. Survive the fallout.**

| Field | Specification |
|---|---|
| Document | Concept game design specification v1.0 |
| Status | Prototype-ready; numbers are initial tuning targets |
| Genre | Top-down horde roguelite + systemic spellcrafter |
| Mode | Single-player at 1.0; local co-op is a post-launch investigation |
| Camera | Fixed orthographic top-down tactical view |
| Core input | Move; optional aim bias; all Foci cast automatically |
| Standard run | 12 Surges, approximately 20–24 minutes |
| Initial platform | Windows PC / Steam, full controller and handheld support |
| Audience | Horde-roguelite players, buildcrafters, systems experimenters |
| Business model | Premium game; no consumable sales or in-run monetization |
| Research basis | [Research synthesis](RESEARCH_SYNTHESIS.md) |

## 1. High concept

**Cinderweave is a top-down arena roguelite in which the player programs six self-casting relics, then survives the chemical weather those relics create.**

Each run alternates short combat Surges with a safe Forge. During a Surge, the player moves through a compact evolving arena while their Foci cast automatically, enemies flood in, and water, oil, acid, frost, fire, metal dust, and steam change the battlefield. Picking up Aether both levels the character and funds the next Forge visit. In the Forge, the player buys, locks, fuses, and rearranges Runes into deterministic formulas, tests them instantly, and chooses which dangerous interaction to build around.

The emotional arc is:

1. **Fragile:** one crude relic barely opens a lane.
2. **Intentional:** two or three formulas begin to complement each other.
3. **Transformative:** a discovered reaction becomes the build’s engine.
4. **Masterful:** a Focus evolves into a behavior-changing Masterwork.
5. **Catastrophic:** six formulas turn the arena into a controlled storm.
6. **Precarious:** the final boss attacks the safe geometry the player created.

The game’s differentiator is not the raw number of enemies or upgrades. It is the ability to author a repeatable magical machine, watch that machine alter the field, and then physically navigate its consequences.

## 2. Player promise

Every successful run should produce at least one story the player can explain causally:

- “I electrified the flood I had created two waves earlier.”
- “My frost orbit built walls until the boss shattered them into ammunition.”
- “I accepted an unstable Overload loop because it funded a shield pulse.”
- “I turned an acid spell meant for damage into a path-making tool.”

The player should feel clever before they feel statistically strong. The game provides spectacular output, but the reward is authorship: **this storm exists because I assembled it.**

## 3. Design pillars

### 3.1 Program, then pilot

The Forge supports deep, paused construction. Combat asks the player to pilot the resulting machine through enemy lanes and reactive terrain. The formula is deterministic; success depends on both planning and movement.

### 3.2 The arena is the seventh weapon

Materials are persistent tactical state. Water is a conductor, oil is a future fire lane, acid is path creation, ice is temporary geometry, steam is concealment, and metal dust is a chain-lightning route. No reaction exists only as decoration.

### 3.3 Short experiments, fast evidence

A Surge lasts 45–120 seconds. The player edits a hypothesis in the Forge, observes it under pressure, and returns with enough information to revise it. Failure should usually teach within one wave rather than after a 40-minute run.

### 3.4 Earn the storm

The build begins weak and ends extravagant. Power is delivered through changes in behavior, targeting, geometry, and reactions—not only larger numbers.

### 3.5 Legible chaos

Threat telegraphs, the player silhouette, safe ground, pickups, and material hazards retain visual priority even at maximum output. Spectacle that hides decisions is a bug.

## 4. Anti-pillars

Cinderweave is explicitly not:

- A universal falling-sand sandbox in which every wall can collapse.
- A passive idle game whose solved build plays the final third without new questions.
- A twin-stick shooter that requires constant manual firing.
- A loot game with hundreds of percentage-only affixes.
- A wiki-dependent puzzle box that hides fundamental formula rules.
- A permanent-stat treadmill that makes early difficulty irrelevant.
- A simulation showcase allowed to compromise frame rate or causal clarity.

## 5. Originality boundary

The project takes high-level lessons from the reference set while giving them a coherent new expression.

| Design source | High-level lesson retained | Cinderweave transformation |
|---|---|---|
| Compact wave/shop horde roguelites | Short execution tests make economic choices easy to evaluate | Twelve authored Surges, a live formula test chamber, and a shop that explains its weighting |
| Time-survival auto-combat games | Minimal input frees attention and makes a dramatic snowball accessible | Six programmable Foci, optional aim bias, reactive field routing, and late enemies that challenge solved patterns |
| Systemic magic roguelikes | Ordered spell grammar and material rules make knowledge powerful | Explicit brackets, deterministic overloads, bounded material cells, in-game recording, and fair hazard arming |

The game does not use the reference games’ characters, worlds, names, exact items, art styles, maps, balance tables, interfaces, or code.

## 6. Setting and tone

### 6.1 Premise

The old city kept its sun in an underground machine called the Crucible. When the machine fractured, weather, matter, and memory began repeating in twelve violent pulses. The player is a **Weaver**, an alchemical salvage specialist who enters these repeating Surges to recover Laws from the machine before the final pulse resets the ruin.

Each run is an expedition into a “remembered” arena. The geography is compact because the Crucible is rebuilding a single disastrous moment, not an entire world. Materials persist and mutate because the memory cannot decide whether they are substance, spell, or history.

### 6.2 Tone

- Mysterious but playful rather than grimdark.
- Industrial alchemy, cracked instruments, masked workers, improbable material behavior.
- Sparse story in the run; richer implications in item descriptions and Codex experiments.
- Failure is presented as useful notation added to the next Weaver’s ledger.
- Humor comes from practical field notes about ridiculous outcomes, not parody of another game.

### 6.3 Narrative delivery

No dialogue interrupts combat. Story appears through:

- One-sentence Weaver introductions.
- Boss phase titles.
- Short Codex notes unlocked by reactions.
- Environmental vignettes at the Forge backdrop.
- Challenge descriptions that imply past failed experiments.
- Optional post-run “Recovered Memory” cards, 80–140 words each.

## 7. Product definition

### 7.1 Target audience

Primary:

- Players who enjoy making and optimizing roguelite builds.
- Players who want horde-action immediacy with more systemic authorship.
- Players attracted to surprising combinations but frustrated by opaque rules.

Secondary:

- Casual action players who can succeed with movement-only controls.
- Challenge players who want seeded runs, high difficulty, and low permanent power.
- Content creators who benefit from explainable, shareable formula outcomes.

### 7.2 Session profile

| Activity | Target duration |
|---|---:|
| First-run onboarding | 8–12 minutes before expected death or clear |
| Standard run | 20–24 minutes |
| Experienced Forge visit | 20–35 seconds |
| New-player Forge visit | 45–90 seconds, with no timer |
| Daily Crucible | 18–22 minutes |
| Test Chamber sandbox | Unbounded |

### 7.3 Platform and input

PC is the first shipping target. The UI is designed at 1920×1080 but must remain readable at a handheld 1280×800 presentation. Controller navigation is a first-class constraint, not a porting task. Console ports follow only after input, text scaling, and performance are proven.

### 7.4 Commercial position

- Premium purchase.
- Target concept price band: USD $12.99–$17.99, validated closer to launch.
- A complete base game at 1.0.
- Expansions may add biomes and formula families; they must not sell raw power.
- Mod support is desirable after the formula schema and save format stabilize.

## 8. Core loop

```mermaid
flowchart LR
    A["Choose Weaver, starter Focus, and Contract"] --> B["Enter Surge"]
    B --> C["Move, route hordes, collect Aether"]
    C --> D["Take fast Insight choices"]
    D --> E["Survive timer or defeat boss"]
    E --> F["Forge: shop, lock, fuse, program, test"]
    F --> B
    E --> G["Final Surge clear or death"]
    G --> H["Unlock breadth, record knowledge, review run"]
    H --> A
```

### 8.1 Pre-run

The player selects:

1. **Weaver:** the character rule set.
2. **Starter Focus:** one chassis with a two-Rune formula.
3. **Contract:** an optional objective that alters the run and pays a targeted unlock.
4. **Temper:** difficulty tier.
5. **Blueprint:** one unlocked Rune or Focus family whose shop weight is tripled. The choice reduces frustration without guaranteeing completion.

### 8.2 Combat Surge

During a Surge:

- Foci cast automatically when their targeting rules find a valid target.
- The player moves, optionally biases targeting, gathers Aether, routes enemies through material states, and protects access to Catalyst Wells.
- Aether immediately fills the experience bar and is also banked as Forge currency.
- Level-ups pause the simulation and present three concise Insights.
- Elites drop Seals that may upgrade or evolve formulas at the Forge.
- The Surge ends when its timer expires, except boss Surges that require the boss to be defeated before the maximum overtime limit.

### 8.3 Forge intermission

The Forge is safe and untimed. The player can:

- Claim the Surge reward.
- Buy one of four offers.
- Reroll, lock, or salvage offers.
- Fuse duplicate Runes.
- Move Runes freely between Foci.
- Inspect formula brackets and calculated outputs.
- Run a three-second or continuous test against configurable dummies.
- Review new Codex evidence.
- Commit with **Ready**.

The game autosaves when entering the Forge. Quitting resumes at that Forge with identical offers and state.

### 8.4 End of run

Death or victory opens a causal summary:

- Final build and per-Focus contribution.
- Reaction damage and control time.
- Most valuable purchase.
- Damage timeline for the final five seconds.
- Cause chain for the lethal event.
- Challenges and Codex discoveries.
- Ember Thread earned for breadth unlocks.

The summary must make a loss actionable without turning the game into a spreadsheet.

## 9. Run structure and pacing

### 9.1 Standard schedule

| Surge | Duration | Arena state | Primary purpose |
|---:|---:|---|---|
| 1 | 45 s | Inner ring | Establish movement and first formula |
| 2 | 45 s | Inner ring | Introduce material source |
| 3 | 45 s | Inner ring | First mixed enemy question |
| 4 | 60 s | Inner ring | Mini-boss and first Seal |
| 5 | 60 s | Middle ring opens | Route choice and second Catalyst Well |
| 6 | 60 s | Middle ring | Build economy pressure |
| 7 | 75 s | Middle ring | Two-material reaction test |
| 8 | 75 s | Middle ring | Guardian boss and Masterwork opportunity |
| 9 | 75 s | Outer ring opens | High-value edge objectives |
| 10 | 90 s | Full arena | Counter-enemy package appears |
| 11 | 90 s | Full arena | Build stress test and final Forge budget |
| 12 | 120 s | Full arena | Final boss plus horde; overtime capped at 60 s |

Base combat time totals 14 minutes. Eleven Forge visits at a median 30 seconds add 5.5 minutes. Selection, boss transitions, and level-up decisions bring an experienced run to approximately 20–24 minutes.

### 9.2 Tension curve

- Surges 1–3: scarcity and identity.
- Surges 4–7: synergy and field control.
- Surge 8: proof that the build works.
- Surges 9–11: the game introduces counters to the build’s dominant geometry.
- Surge 12: the boss changes terrain and safe-space assumptions rather than merely gaining health.

### 9.3 Overtime

If a boss survives its normal timer:

- Aether stops spawning.
- Arena edge pressure increases every 15 seconds.
- At 60 seconds the Crucible collapses and the run ends.

This prevents stall builds from creating indefinite combat while still allowing low-damage control builds a rescue window.

## 10. Controls and camera

### 10.1 Combat controls

| Action | Keyboard/mouse | Controller | Notes |
|---|---|---|---|
| Move | WASD | Left stick | Required input |
| Aim bias | Mouse position | Right stick | Optional; affects Foci that allow directional bias |
| Focus detail overlay | Hold Tab | Hold left trigger | Slows game to 25% in solo play; no formula editing |
| Pause | Esc | Menu | Full pause |

There is no basic attack button and no mandatory dodge button. Positioning, formula planning, material routing, and optional aim bias consume the intended attention budget.

### 10.2 Targeting modes

Each Focus declares one targeting mode:

- Nearest threat.
- Highest vitality.
- Densest cluster.
- Forward-biased.
- Cursor/stick-biased.
- Material-seeking.
- Lowest affected status.
- Orbit/self-centered.

Aim bias rotates or reweights a valid target set; it does not turn every Focus into a manually aimed gun.

### 10.3 Camera rules

- Fixed arena framing during normal play.
- At most 8% zoom-out as outer rings open.
- No hit shake by default on routine attacks.
- Boss attacks may produce positional camera impulse capped at four pixels at 1080p.
- The player is never within the outermost 6% of the viewport due to camera framing.

## 11. Player model

### 11.1 Base values

| Attribute | Base | Function |
|---|---:|---|
| Vitality | 100 | Persistent health within a run |
| Ward | 20 | Recharges after avoiding damage for 4 s |
| Ward recharge | 8/s | Stops for 1 s when spending or taking damage |
| Move speed | 5.0 m/s | Arena traversal |
| Armor | 0 | Reduces direct physical/elemental damage |
| Magnet | 2.4 m | Aether pickup range |
| Stability | 100% | Global modifier on Focus strain capacity |

### 11.2 Global stats

| Stat | Effect |
|---|---|
| Power | Multiplicative damage and healing strength |
| Haste | Reduces cast and reset times |
| Reach | Projectile range, beam length, and chain distance |
| Area | Radius and width |
| Duration | Field, summon, and status lifetime |
| Force | Knockback and material displacement |
| Precision | Critical chance and spread control |
| Fortune | Rarity, elite reward quality, and reaction-drop chance |
| Magnet | Pickup radius |
| Alchemy | Material volume and reaction potency |
| Armor | Direct damage reduction |
| Evasion | Chance to ignore a direct hit, capped at 35% |
| Stability | Focus strain capacity and Overload recovery |

### 11.3 Initial formulas

- Armor reduction: `Armor / (Armor + 100)`, capped at 65% for positive player Armor.
- Cast interval: `Base Interval / (1 + Haste)`, with no interval below 0.08 s.
- Critical damage: 150% base; excess critical chance converts to +0.5% critical damage per excess 1%.
- Movement speed has a soft cap after +80%; additional bonuses are 40% effective.
- Ward cannot prevent health costs explicitly marked **Sacrifice**.

### 11.4 Damage and recovery

- Contact damage grants 0.35 s contact immunity against the same enemy, preventing multi-frame shredding.
- Projectile and area attacks use separate immunity groups only when visually distinct.
- Small recovery globes are uncommon elite drops, not routine sustain.
- Ward is the primary forgiveness layer; Vitality damage should feel meaningful.
- All health-loss events greater than 25% of maximum Vitality trigger a one-frame high-contrast impact read and an accessible log entry.

## 12. Six-Focus arsenal

The player can equip up to six independent **Foci**. A Focus is a relic chassis with its own timing, energy, strain, capacity, and targeting behavior. Runes installed in its formula define the action it automatically performs.

### 12.1 Focus chassis stats

| Stat | Meaning |
|---|---|
| Capacity | Number of Rune sockets, normally 2–7 |
| Cast interval | Delay between cast groups |
| Reset time | Delay after reaching the formula’s end |
| Reservoir | Maximum mana |
| Charge | Mana restored per second |
| Strain limit | Heat that can accumulate before Overload |
| Cooling | Strain removed per second |
| Targeting | Default valid-target rule |
| Quirk | One behavior that gives the chassis an identity |

### 12.2 Example chassis

| Focus | Identity | Strength | Constraint |
|---|---|---|---|
| Surveyor Lens | Precise long-range formula | High Reach and cursor bias | Low Area |
| Crucible Coil | Elemental reaction engine | High Alchemy and Reservoir | High Strain |
| Pilgrim Bell | Self-centered pulse/orbit | High Area and Force | Slow reset |
| Needle Engine | Rapid projectile stream | Fast interval and cooling | Small Reservoir |
| Mortar Reliquary | Cluster and terrain delivery | High payload capacity | Minimum target range |
| Mirror Spindle | Repeats or redirects casts | Strong Logic Rune efficiency | Lower base Power |
| Graven Shield | Ward and repulsion formulas | Defensive scaling | Weak direct damage |
| Maw Lantern | Collects and consumes materials | Economy and utility | Requires field setup |
| Volatile Orrery | Overload engine | Large bonuses while strained | Frequent hazard patterns |
| Rooted Choir | Summons stationary constructs | Excellent lane control | Loses output while relocating |

The 1.0 target is ten chassis. A player begins with one occupied slot. Shops 1 and 2 guarantee at least one Focus or Form Rune; the expected time to six occupied slots is Surge 6–8, depending on the build.

## 13. Rune formula system

### 13.1 Rune classes

| Class | Role | Examples |
|---|---|---|
| Form | Creates an action or object | Needle, Pulse, Beam, Blade, Mortar, Familiar |
| Element | Changes damage and field interaction | Ember, Frost, Storm, Acid, Brine, Force |
| Vector | Changes motion or geometry | Split, Orbit, Return, Pierce, Spiral, Seek |
| Logic | Controls sequence and conditions | Repeat, On Hit, On Kill, On Expire, If Wet, Every Sixth Cast |
| Utility | Alters defense, collection, terrain, or economy | Ward, Repel, Excavate, Magnetize, Transmute |

### 13.2 Formula grammar

The Forge represents a formula left to right as large icon tiles and explicit brackets.

Rules:

1. A formula must contain at least one Form or executable Utility Rune.
2. Prefix Runes modify the next valid Form.
3. A Logic trigger captures a visible bracketed payload of one to three subsequent executable groups.
4. A Vector Rune inside a payload affects that payload, not the carrier action.
5. The parser never silently skips a Rune because of low mana; the Focus waits until the complete cast group can be paid.
6. When the parser reaches the end, the Focus pays Reset time and starts again.
7. Ordered execution is the default. A rare Volatile modifier may randomize a labeled subset, but the Forge displays every possible branch and its probability.
8. Invalid arrangements show a broken connection and plain-language repair suggestion; they cannot be committed accidentally.

Example:

```text
SEEK → SPLIT II → NEEDLE III → ON HIT [ STORM II → CHAIN III ]
```

The Focus fires seeking needles split into three. Each hit applies Storm and launches a rank-three chain from the struck target. The right-side calculation panel reports targets, damage, mana, interval, expected strain, and applicable field reactions.

### 13.3 Mana

- Each Focus has an independent Reservoir and Charge rate.
- The full cast group’s mana cost is reserved before execution.
- If mana is insufficient, a visible arc around the Focus fills until the cast is ready.
- A formula may intentionally have burst output followed by downtime.
- Mana cannot go negative.
- Refund Runes apply after a cast and are capped at the group’s paid cost unless a Masterwork explicitly overrides the cap.

### 13.4 Strain and Overload

Powerful Runes generate Strain. Strain is deterministic heat, not a hidden failure chance.

- The Focus cools continuously.
- If a cast would cross the Strain limit, it completes and the Focus enters **Overload**.
- Overload performs the chassis’s labeled behavior after a 0.8 s player-visible telegraph, then disables the Focus for its recovery time.
- Example Overloads: vent a steam ring, drop a burning slag pool, discharge current through the nearest material, or grant Ward while silenced.
- Logic Runes can listen for **On Overload**, making danger a build resource.
- The Forge predicts “time to first Overload” and “Overloads per minute.”

The UI’s **Hazard** value is not a random chance. It estimates what percentage of the formula’s generated area can become player-dangerous through self-cost, Overload, or environment reaction.

### 13.5 Rune ranks and fusion

- Runes have ranks I–IV.
- Two identical Runes of the same rank fuse into the next rank at no currency cost.
- During a run, a matching copy in the Satchel can be dragged onto an installed Rune to fuse that socket in place; the Formula order does not change.
- A purchased copy only auto-fuses with a matching Satchel Rune. If its match is installed, the purchase goes to the Satchel and the Forge points to the compatible socket so the player chooses whether to merge it.
- Fusing improves one primary parameter and, at ranks III and IV, may add a behavior breakpoint.
- Rank does not increase socket cost.
- A max-rank duplicate can be salvaged for 70% of its current shop value or converted to a research mark.
- The player may unfuse only in the permanent Test Chamber, not during a run.

### 13.6 Example formulas

| Name | Formula | Tactical result |
|---|---|---|
| Floodwire | Seek → Needle → Brine → If Wet [Storm → Chain] | Creates wet targets, then propagates lightning through clustered lanes |
| Kiln Spiral | Orbit → Blade → Ember → On Expire [Oil Bloom] | Maintains a close ring, then leaves delayed fuel outside it |
| Rime Gate | Wide → Pulse → Frost → On Freeze [Repel] | Freezes a crescent and pushes enemies behind the new barrier |
| Acid Survey | Pierce → Beam → Acid → On Kill [Excavate] | Opens terrain seams while forming a damage lane |
| Mercy Engine | Repeat → Pulse → On Overload [Ward → Magnetize] | Intentionally overheats to create a recovery-and-collection window |
| Glass Choir | Mortar → Split → Resin → On Impact [Ember → Shatter] | Pins a cluster, detonates brittle resin, and launches fragments |

### 13.7 Masterworks

A Masterwork is a behavior-changing evolution, not simply a fifth rank.

Requirements:

1. A rank-IV Form.
2. A compatible rank-IV Element or Vector.
3. A named **Principle** passive.
4. Evidence that the formula performed its defining interaction during the current run.
5. A Seal from a mini-boss or Guardian.

At the Forge, the eligible Focus glows and the transformation preview explains what is retained, removed, and added. The player may defer the evolution.

Examples:

| Masterwork | Ingredients | Transformation |
|---|---|---|
| Storm Needle | Needle IV + Storm IV + Principle of Conduction | Chains only through wet targets, refunds mana per unique target, and leaves no random arcs |
| Hoarfrost Halo | Blade IV + Frost IV + Principle of Momentum | Orbit radius grows with movement; frozen enemies become temporary barrier anchors |
| Sunspall Reliquary | Mortar IV + Ember IV + Principle of Volatility | Impacts launch delayed molten fragments that ignite oil but cannot damage the player before arming |
| Pilgrim’s Breakwater | Pulse IV + Brine IV + Principle of Boundaries | Pulses push liquid into walls and raise short-lived water bulwarks |
| Verdigris Maw | Beam IV + Acid IV + Principle of Hunger | Consumes dissolved terrain and enemies to widen the next beam |

The Codex displays silhouette clues when one ingredient is known, class clues when two are known, and the exact recipe after the player has witnessed or completed it once.

## 14. Field alchemy

### 14.1 Simulation scope

Cinderweave does not simulate every visual pixel. It uses a gameplay field grid over authored collision geometry.

- Logical cell size target: 0.25 world meters.
- Simulation rate target: 15 Hz, interpolated for 60 Hz rendering.
- Arena diameter target: 48–56 meters.
- Cells are divided into 16×16 active chunks.
- Only chunks containing moving material, temperature change, active reactions, or nearby actors update.
- Each cell stores dominant material, fill, temperature, conductivity, and one transient state.
- Static walls are authored. Only marked seams and deposits can dissolve, freeze, or break.
- Gas is a low-resolution overlay, not a second full particle fluid.

This architecture must be prototyped before broad content production. The simulation budget is a design constraint, not a later optimization task.

### 14.2 Base materials

| Material | Default behavior | Combat use |
|---|---|---|
| Water | Flows, cools, conducts | Shock network, extinguishing, freezing |
| Oil | Flows slowly, floats, burns | Delayed damage lane and area denial |
| Brine | Conducts strongly, resists freezing | Reliable shock path with less wall creation |
| Acid | Dissolves marked seams and armor | Route creation and defense reduction |
| Resin | Sticky, flammable, hardens when cold | Slow field, brittle trap, fragment source |
| Metal dust | Falls, clumps, conducts | Player-authored lightning rails |
| Ice | Temporary solid state | Barrier, bridge, shatter projectile source |
| Steam | Drifting gas state | Obscures targeting, softens fire, carries pressure |

### 14.3 Canonical reactions

| Inputs | Result | Telegraph | Tactical purpose |
|---|---|---|---|
| Oil + Ember | Burning oil | Amber rim, 0.65 s arming | Persistent damage lane |
| Water + Frost | Ice | White-blue crystallization | Temporary wall or bridge |
| Ice + Force | Shatter | Radial fracture lines | Directional fragment burst |
| Water/Brine + Storm | Conductive arc | Blue path preview, 0.25 s | Chain damage along a chosen route |
| Water + strong Ember | Steam | Expanding pale ring | Vision/targeting disruption and fire suppression |
| Acid + marked seam | Dissolved opening | Green corrosion countdown | Create shortcut or escape route |
| Resin + Frost | Brittle resin | Magenta-white crack texture | Prepare a shatter trap |
| Resin/Oil + Ember | Flash burn | Amber triangle hatch, 0.8 s | High-risk burst |
| Metal dust + Storm | Lightning rail | Blue line traced through dust | Deterministic long chain |
| Steam + Frost | Rime cloud | Pale-blue stipple | Area slow without a solid wall |

### 14.4 Ownership and self-harm

- A player-created attack does not directly damage its owner unless marked **Sacrifice** or **Forbidden**.
- Environment reactions caused by the player can damage the player at 20% of their enemy damage after an arming telegraph.
- Neutral reactions caused by stage events use full listed hazard damage.
- Enemy-created materials carry a red-orange rim until cleansed or transformed.
- Ownership transfers only through an explicit Transmute effect; merely touching a material does not recolor it.
- Forbidden Runes may remove arming protection or increase self-damage in exchange for output and Ember Thread bonuses.

### 14.5 Material fairness rules

1. No damaging reaction may begin under the player without an escape corridor at base move speed.
2. Lethal reactions require both color and shape telegraphs.
3. Offscreen reactions cannot propagate into the player’s immediate safe radius without a directional warning.
4. Enemies cannot spawn inside opaque steam within six meters of the player.
5. A chain reaction processes a maximum number of damaging hops per frame and carries excess work forward deterministically.
6. The death recap names the source Rune, material, reaction, and owner.

## 15. Combat readability contract

### 15.1 Color language

| Information | Default language |
|---|---|
| Player body and selection | Pale teal outline |
| Player projectiles | Teal, pale blue, amber, or magenta by formula family |
| Enemy body | Charcoal silhouette with warm core |
| Enemy damage | Red-orange, never used for safe player effects |
| Neutral hazard | Gold with black hatch |
| Aether pickup | Cyan-white crystal |
| Health recovery | Green cross silhouette plus glow |
| Interactable objective | Brass ring with white pulse |

Color is never the only signal. Enemy cones are striped, circles have toothed rims, delayed lines pulse inward, and field hazards use animated edge direction.

### 15.2 Renderer priorities

1. Background and inert decoration.
2. Materials and non-damaging reactions.
3. Player effects.
4. Enemies and enemy projectiles.
5. Pickups and objectives.
6. Damage telegraphs.
7. Player silhouette, outline, and immediate damage ring.
8. Critical HUD alerts.

When overlap exceeds the screen-space budget, low-priority player particles fade before enemies or telegraphs do.

### 15.3 Density limits

- The player’s body retains a 12-pixel equivalent clear outline at 1080p.
- No more than 35% of visible safe ground may be covered by opaque player effects for longer than 0.3 s.
- Routine hit numbers are off by default; aggregate numbers appear at most four times per second per target cluster.
- Pickups merge visually and numerically when more than 40 are nearby.
- Repeated identical projectiles batch into ribbons at high density while preserving collision results.

## 16. Aether, Insights, and the Forge economy

### 16.1 Dual-purpose Aether

Picked-up Aether performs two functions at once:

- Adds one unit to the experience bar.
- Adds one unit to the current run’s Forge bank.

Spending Aether never removes earned experience. At Surge end, uncollected Aether crystallizes into the bank at 40% value but grants no experience. This preserves pickup routing without making a missed crystal a total loss.

Initial experience curve:

```text
XP to next level = 8 + 4L + floor(0.35L²)
```

where `L` is the current level. The curve will be tuned to approximately 3–5 level-ups per early Surge and 1–3 per late Surge.

### 16.2 Insight choices

On level-up, the simulation pauses and offers three choices drawn from:

- New common Rune sent to the satchel.
- Upgrade one installed Rune by one rank step toward its next fusion requirement.
- Global stat increase.
- Material technique, such as increased freeze thickness or acid duration.
- One-use Forge voucher, reroll token, or repair.

Rules:

- The panel shows the affected Foci before selection.
- At least one choice improves the currently equipped build.
- No more than one new uninstalled Rune is offered at a time.
- The median decision should take under eight seconds after the first hour of play.
- “Banish” removes one offer from the run’s future pool; one use is available by default.

### 16.3 Shop

The Forge shop offers four cards. A card may be a Focus, Rune, Principle, consumable service, or rare material technique.

Initial base prices:

| Rarity | Base price |
|---|---:|
| Common | 18 |
| Uncommon | 32 |
| Rare | 58 |
| Mythic | 100 |

Price multiplier by Surge: `1 + 0.04 × (Surge - 1)`.

Reroll cost: `6 + 2 × Surge + 4 × rerolls_this_visit`.

The player may:

- Lock any number of offers for free.
- Reroll unlocked slots.
- Sell an uninstalled, run-owned Rune for 50% current base value; an installed Rune must be removed to the Satchel first.
- Salvage an unwanted shop offer for a small one-time discount on the next reroll instead of buying it.

### 16.4 Anti-frustration rules

- Forge 1 and 2 each contain at least one Focus or Form Rune.
- Forge 1 contains at least two offers that can improve immediate damage.
- At least one offer per visit has an affinity with the current build.
- The UI states why an offer was weighted: Blueprint, owned Element, empty Focus, Weaver rule, or pity protection.
- If no offered card is purchased across two consecutive visits, the next visit contains a discounted compatible card.
- A maxed Rune is removed from normal offers unless it is useful for a named fusion or research conversion.
- The pre-run Blueprint multiplies one family’s weight by three but does not remove alternatives.
- The player can unlock three pre-run ban slots through challenges; bans change breadth, not raw power.

### 16.5 Economy targets

- A player who collects 75% of Aether should afford 1.5 average cards and one reroll per early Forge.
- Hoarding must support a visible later payoff but never be the only optimal strategy.
- Economy builds trade immediate safety for future offer quality, not exponential interest without a cap.
- No build should require a unique Mythic card to function.
- A complete Masterwork should be achievable in roughly 45% of standard successful runs, not guaranteed every run.

## 17. Weavers

A Weaver changes the rules of a run more than its base numbers. Each has a benefit, constraint, starting formula, and unlock challenge. The roster should force players to reinterpret familiar Runes.

| Weaver | Starting identity | Benefit | Constraint | Intended play |
|---|---|---|---|---|
| Mara, Field Apprentice | Surveyor Lens: Seek → Needle | +1 socket to the first three Foci acquired | −12% Power | Flexible onboarding and experimentation |
| Ivo, Bellwright | Pilgrim Bell: Pulse → Repel | Pulses gain Area from current Ward | Cast interval rises while Ward is empty | Defensive close-range rhythm |
| Sen, Brine Conductor | Crucible Coil: Needle → Brine | Wet chains can jump one extra time | Fire output −25%; shock reactions add Strain | Water-routing and lightning logic |
| Orra, Cinderskin | Needle Engine: Split → Ember → Needle | Immune to player-owned burning ground | Brine and water slow movement by 20% | Aggressive ignition and lane denial |
| Pell, Salvage Clerk | Mirror Spindle: Repeat → Needle | First locked card each Forge is 20% cheaper next visit | −20% Aether experience, currency unchanged | Deliberate economy and planning |
| Vey, Glass Saint | Graven Shield: Ward → Pulse | Excess Ward becomes Precision and Force | Vitality capped at 65; healing is 50% effective | High-risk Ward engine |
| Kest, Hazardist | Volatile Orrery: Ember → Mortar | Overload rewards Aether and +20% Power for 3 s | Player reaction damage rises from 20% to 45% | Intentional instability |
| Nera, Rime Cartographer | Mortar Reliquary: Frost → Mortar | Frozen terrain and seams appear on the minimap; ice lasts longer | Oil offers are less common; base move speed −8% | Geometry and shatter control |

Launch target: eight Weavers. Their narrative is limited to field notes, masks, posture, color accents, and short recovered memories, keeping production focused on systems.

### 17.1 Weaver unlock philosophy

- The first three are unlocked through ordinary milestones.
- The next three ask for a specific reaction or Masterwork.
- The final two ask the player to accept unusual risk, not simply grind currency.
- Unlock conditions are visible from the start in silhouette form.
- No Weaver is a strict upgrade over another.

## 18. Arenas and biomes

Each arena is a compact three-sector structure with authored modular collision, procedural deposits, marked reactive seams, Catalyst Wells, and multiple path loops. The current provisional schedule opens sectors after Surges 4 and 8. Expansion shatters the active wall shell and reveals additional prebuilt tile sectors at the same projection, source-pixel density, and camera scale, converting familiar ground into a larger routing problem.

Production arenas use a true orthographic top-down square-grid kit rather than pseudo-isometric single-image plates. The assembled fixed-dimension world is larger than the 640 × 360 viewport. The current illustrated plates remain runtime fallbacks until their modular replacements pass verification.

### 18.1 Crucible Foundry

**Material identity:** oil, metal dust, fire, steam.

**Visual identity:** true top-down charcoal refractory floor, soot-black modular iron walls, brass rails and pressure fittings, broken furnaces, restrained cyan guidance lamps, and orange internal heat.

**Tactical identity:** reliable ignition lanes and conductive machinery, balanced by furnaces that can make edge routes temporarily unsafe.

**Boss:** Kilnheart.

**Unique events:**

- Pressure vents push gas and projectiles.
- Broken feed pipes spill oil toward low ground.
- Magnet cranes pull metal dust into new rails.

### 18.2 Drowned Archive

**Material identity:** water, brine, steam, frost.

**Visual identity:** submerged shelves, pale ceramic tablets, green-blue pools, copper drains.

**Tactical identity:** large conductive networks and fluid routing. Safe paths can disappear when water rises, but freezing creates temporary causeways.

**Boss:** Tidemaw, the Index Below.

**Unique events:**

- Sluice gates reverse water direction.
- Brine shelves collapse into conductive channels.
- Archive seals create dry islands worth defending.

### 18.3 Glass Garden

**Material identity:** resin, acid, frost, brittle glass.

**Visual identity:** dark greenhouse, translucent growths, magenta sap, mirrored irrigation frames.

**Tactical identity:** slower, more positional traps. Resin captures crowds, acid opens shortcuts, and cold prepares high-velocity shatter fields.

**Boss:** The Glass Choir.

**Unique events:**

- Mirrored beds redirect beams.
- Resin trees drip in predictable rhythms.
- Acid rain opens one of several marked routes per run.

### 18.4 Procedural assembly rules

- The arena’s macro sectors and boss zone are authored from reusable 32 × 32 primary modules with optional 16 × 16 detail modules.
- Floors, walls, corners, end caps, thresholds, machinery, and shattered expansion transitions follow one square-grid connection grammar.
- Deposit locations, seam availability, objective positions, and decorative cover vary by seed.
- Every generated inner sector has at least two loops and three safe route widths.
- Material sources never block all exits at once.
- Catalyst Wells spawn at comparable travel costs, not arbitrary Euclidean distance.
- The player can preview the next sector’s major material bias one Forge before it opens.
- Perimeter walls and machinery may animate and react cosmetically; gameplay material simulation remains on floors, floor channels, vents, and placed machinery.

## 19. Catalyst Wells and movement objectives

Pure survival can encourage circling a single safe route. Catalyst Wells create optional movement goals without replacing the horde loop.

- One or two Wells activate per Surge.
- Standing within a Well for a cumulative three seconds extracts a charge; progress persists if the player leaves.
- Completing a Well grants a targeted choice: Form, Element, Logic, or Utility evidence.
- Later Wells sit in material-rich or elite-controlled space.
- A missed Well does not invalidate the run.
- Boss Surges disable Wells.

The system asks the player to leave a solved orbit and makes arena expansion meaningful.

## 20. Enemy design

Enemies are designed as pathing and material questions, not bags of health. A late wave combines at most four routine families plus one specialist and an elite modifier so the horde remains readable.

### 20.1 Routine families

| Enemy | Read | Behavior | Build question |
|---|---|---|---|
| Ashling | Small warm core, ragged outline | Direct swarm path | Basic lane clearing |
| Brass Mite | Low circular shell | Fast bursts, pauses to turn | Close interception and orbit coverage |
| Wickrunner | Tall flame-tail silhouette | Leaves hostile oil, flees when struck | Cleanse, ignite early, or redirect |
| Silt Bearer | Bulging blue vessel | Spills water on death | Use or avoid conductive ground |
| Rivet Guard | Broad shield arc | Blocks frontal projectiles | Pierce, rear routing, area damage |
| Bell Husk | Large hollow body | Emits timed repulsion rings | Timing and projectile displacement |
| Acid Scribe | Thin green staff | Marks seams and fires acid lines | Mobility and route awareness |
| Rime Crawler | Pale segmented body | Freezes the ground behind itself | Adapt to enemy-created geometry |
| Dust Moth | Gold powder wings | Deposits conductive dust overhead | Convert a threat into infrastructure |
| Steam Wraith | Soft translucent shape | Hidden in steam, visible by rim | Non-visual targeting and area coverage |
| Glass Hound | Sharp magenta silhouette | Charges, becomes brittle after impact | Sidestep and shatter timing |
| Ledger Thief | White satchel icon | Steals nearby uncollected Aether and flees | Target priority and collection routing |

### 20.2 Specialists and counters

Counter enemies appear from Surge 9 onward only when the player’s build demonstrates the behavior they counter. The director never reads the build and then creates an absolute immunity.

| Specialist | Counter pressure | Fairness rule |
|---|---|---|
| Grounded Bailiff | Reduces incoming chain jumps nearby | Visible grounding rod can be broken by Force or Acid |
| Cinder Leech | Feeds on burning ground and gains speed | Converts fire into a readable temporary buff, not immunity |
| Thaw Priest | Melts nearby ice barriers | Long channel interruptible by direct damage |
| Null Beetle | Reduces repeated hits from one Focus | Resistance decays when another Focus hits it |
| Vapor Judge | Turns dense steam hostile | Telegraphs conversion for 1.2 s and cannot affect player-made steam within four meters immediately |

The purpose is to ask for the rest of the arsenal, not invalidate the player’s central synergy.

### 20.3 Elite modifiers

Elites use one modifier, two only at Temper 4–5:

- Armored: breakable external plates.
- Catalytic: leaves a stage-native material on attacks.
- Echoing: repeats its last telegraph once at lower strength.
- Warded: shield collapses when it enters a reaction.
- Gravitic: bends projectiles with a visible field.
- Divided: splits at 50% health, preserving total health budget.

Elites always drop a Seal or equivalent high-value reward. Their threat is communicated by silhouette attachments, not only an aura.

## 21. Bosses

Bosses coexist with the horde and attack the build’s spatial assumptions. Each has three phases, a phase-transition safety beat, and an explicit maximum overtime.

### 21.1 Kilnheart

**Fantasy:** a furnace machine dragging itself out of the wall.

**Questions:** Can the player preserve safe ground, manage ignition, and use cooling materials?

Phases:

1. **Stoke:** two wide furnace cones and slow slag pools divide the inner arena.
2. **Pressure:** water channels open; the player can create steam cover, but pressure vents redirect it.
3. **Rupture:** the boss breaks its own armor, exposing a weak core while launching telegraphed molten fragments.

The boss is vulnerable to cooling and brittle states but never hard-immune to fire.

### 21.2 Tidemaw, the Index Below

**Fantasy:** a huge ceramic archive-eel moving through the floor’s water network.

**Questions:** Can the player choose when water is infrastructure and when it is danger?

Phases:

1. Floods channels and surfaces at predicted nodes.
2. Electrifies one water region at a time, showing the entire connected path before discharge.
3. Drains the arena, exposing breakable brine tablets that control the final route.

### 21.3 The Glass Choir

**Fantasy:** a ring of mirrored bodies singing one shared formula.

**Questions:** Can the player redirect, shatter, and break symmetry?

Phases:

1. Mirrors duplicate safe-looking versions of player projectiles with red-orange cores.
2. Resin roots connect Choir bodies; breaking the network opens damage windows.
3. The arena freezes in sectors, allowing a single planned shatter to hit multiple bodies.

### 21.4 Boss reward

- Surge 4 mini-boss: one Seal plus a targeted uncommon choice.
- Surge 8 Guardian: one Seal, one Principle choice, and first expected Masterwork opportunity.
- Surge 12 final boss: run victory, Ember Thread, and a boss-specific Blueprint unlock path.

## 22. Enemy director and wave composition

The director uses authored wave recipes with deterministic budget variation rather than unconstrained random spawning.

### 22.1 Budget model

Each enemy has:

- Spawn cost.
- Active cost.
- Navigation footprint.
- Projectile budget.
- Material budget.
- Readability group.

The director maintains separate caps for actor count, collision pressure, projectile count, and active reaction area. A cheap enemy that spills material is not cheap in the material budget.

Initial density targets:

| Point in run | Active routine enemies | Active specialists/elites | Enemy projectiles |
|---|---:|---:|---:|
| Surge 1 | 35–60 | 0 | 0–12 |
| Surge 4 | 100–160 | 1–2 | 20–45 |
| Surge 8 | 220–350 | 2–4 | 45–80 |
| Surge 11 | 400–650 | 4–7 | 80–130 |
| Final boss | 250–450 plus boss | 2–4 | 70–120 plus telegraphs |

These are playtest ceilings, not promises. Perceived pressure matters more than actor count.

### 22.2 Spawn fairness

- Routine enemies spawn outside the visible safe band.
- Burrow or teleport enemies show a ground marker for at least 0.8 s.
- Spawn points are rejected if every path to the player crosses a newly armed neutral hazard.
- Specialists cannot enter within two seconds of a level-up resume.
- Elite combinations are checked against the current arena state, not just the clock.

## 23. Build archetypes

The system must support recognizable archetypes without enforcing fixed classes.

| Archetype | Primary tools | Strength | Weakness |
|---|---|---|---|
| Floodwire | Brine, Storm, Chain, material-seeking | Exceptional clustered damage | Weak before conductive routes form |
| Kiln Spiral | Orbit, Ember, Oil, Duration | Close defense and persistent lanes | Can consume safe ground |
| Rime Gate | Frost, Force, Pulse, Shatter | Geometry control and burst | Bosses can break setup timing |
| Acid Survey | Beam, Pierce, Acid, Excavate | Path creation and armor stripping | Narrow output and positioning demand |
| Overload Mercy | Strain, On Overload, Ward | Converts downtime into defense/economy | Vulnerable if cycles desynchronize |
| Dust Rail | Metal dust, Storm, Reach | Deterministic long-range routing | Requires deposit placement |
| Glass Choir | Resin, Frost, Shatter, Mortar | Prepared trap burst | Slow setup and poor emergency response |
| Familiar Foundry | Summons, On Kill, Transmute | Distributed control and pickup safety | Active-cost and targeting limits |

### 23.1 Synergy rule

A healthy build has:

- One primary damage engine.
- One reliable lane opener.
- One defense or control answer.
- One economy or pickup tool.
- At least two Foci that function when the dominant reaction is unavailable.

The UI’s build summary flags missing functions but does not label a build “wrong.”

## 24. Persistent progression

### 24.1 Philosophy

Persistent progression primarily expands possibility. Player knowledge and breadth should matter more than permanent damage.

### 24.2 Ember Thread

Ember Thread is earned from:

- First clears and higher Temper clears.
- Contracts.
- New reactions and Masterworks.
- Boss challenges.
- Daily Crucible participation, capped weekly.

It unlocks:

- Weavers.
- Foci and Rune families.
- Principles.
- Arena variants.
- Test Chamber tools.
- Cosmetic masks, Focus shells, and ledger themes.

### 24.3 Workshop comfort grid

A small refundable grid contains capped conveniences:

- One additional pre-run Blueprint choice, only one active.
- Up to three ban slots.
- One free reroll on Forge 1.
- +5% base pickup radius.
- One additional Test Chamber dummy preset.

There is no permanent global Power, Vitality, or Haste tree. Refunds are free and available at any time.

### 24.4 Codex as knowledge progression

The Codex records:

- Material properties the player has observed.
- Reactions with discovered inputs and outputs.
- Formula parsing examples.
- Masterwork clues and recipes.
- Enemy attacks and material affinities.
- Personal best formulas, exportable as compact share codes.

An entry begins as a question, gains partial evidence, and becomes explicit after proof. Core grammar rules are fully documented immediately; only discoveries and content recipes are concealed.

## 25. Contracts and challenge web

Contracts create directed goals and unlock breadth. Examples:

- Freeze 80 total meters of Water in one run.
- Clear Surge 8 while owning no Ember Rune.
- Trigger three different reactions with one cast group.
- Defeat Kilnheart after cooling all active slag vents.
- Cause a Focus to Overload exactly six times in one Surge.
- Complete a run with four or fewer occupied Foci.

Rules:

- The player can track up to three Contracts.
- Progress is shown after a Surge, not as combat spam.
- A Contract never requires a hidden recipe without first granting a clue.
- Grind-only goals are avoided; challenges should change play.

## 26. Difficulty and modes

### 26.1 Temper tiers

| Temper | Added rule | Reward |
|---:|---|---|
| 0 — Annealed | Standard rules | Base unlock progress |
| 1 — Hot | Events begin earlier; elites recover faster | +15% Ember Thread |
| 2 — Reactive | Enemies leave more hostile material on death | +30% Ember Thread |
| 3 — Lean | Shop inflation +8%; missed Aether crystallizes at 25% | +50% Ember Thread |
| 4 — Fractured | Elites may carry two compatible modifiers; seams are less forgiving | +75% Ember Thread |
| 5 — White Heat | Guardian traits remix the final boss; no free Forge repairs | +100% Ember Thread and mastery mark |

Difficulty adds system pressure before adding raw health. Enemy health and damage still rise moderately, but the primary change is what the player must solve.

### 26.2 Modes

**Standard Crucible:** canonical 12-Surge run.

**Daily Crucible:** shared seed, Weaver, arena, and limited Blueprint pool; separate score based on clear time, Aether collection, and damage taken. No permanent-stat advantage.

**Test Chamber:** unrestricted formula construction from unlocked or research-preview Runes, configurable materials, dummies, and frame-by-frame parser view. No rewards.

**Endless Tempering:** unlocked after the first clear. Four-Surge loops continue with arena mutations. Leaderboards are separate because extreme builds and performance caps change the experience.

**Custom Crucible:** accessibility, enemy packages, material density, and draft rules. Custom runs do not block ordinary unlocks unless a challenge specifically requires canonical rules.

## 27. Onboarding

The goal is to teach authorship without front-loading the full parser.

### 27.1 First launch

The title screen leads directly to a two-minute playable lesson:

1. Move through a line of Aether.
2. Observe a Needle Focus auto-targeting.
3. Add Split in the Forge by dragging one large tile.
4. Fire in the Test Chamber and see the result.
5. Enter a 30-second Surge.
6. Apply Storm to a water pool and observe the highlighted path.

The player may skip immediately. The lesson uses game rules, not a separate fake tutorial.

### 27.2 First three runs

**Run 1:** Mara only, Crucible Foundry, reduced Rune pool, no nested trigger before Forge 3. The first Masterwork is not expected.

**Run 2:** Full shop controls, Blueprint selection, one simple `On Hit` bracket, Codex evidence.

**Run 3:** Strain/Overload and a Catalyst Well appear. All standard systems are now active.

After the third run, no systems remain silently disabled.

### 27.3 Contextual teaching

- A first invalid formula shows the broken link and one repair animation.
- A first dangerous reaction freezes for 0.4 s, outlines the propagation route, and labels the owner.
- A first Masterwork eligibility opens a side-by-side transformation preview.
- Help may be reopened from any Forge without losing state.

## 28. Forge UX specification

![Forge UI mockup](../assets/mockups/cinderweave-forge-ui.png)

The mockup establishes hierarchy, not final density or numerical values.

### 28.1 Layout

- **Left:** Rune inventory with class filters, search, rank, compatibility, and controller tabs.
- **Center:** six Focus rows; selected row expands formula sockets and payload brackets.
- **Right:** live Test Chamber, calculated outputs, strain timeline, reaction opportunities, and warnings.
- **Bottom:** shop offers, currency, reroll, locks, and Ready.

### 28.2 Interaction

- Drag-and-drop with mouse; pick-up/place with controller.
- Dropping a Rune between tiles previews the complete result before commit.
- Holding compare highlights every changed output and affected reaction.
- One-button auto-tidy moves unused Runes to the satchel but never rewrites a formula.
- Undo/redo history persists for the current Forge visit.
- Test Chamber starts within 100 ms of a formula change and can loop the first three seconds.
- The parser can step cast group by cast group for advanced inspection.

### 28.3 Plain-language calculations

The default panel answers:

- What does it fire?
- How often?
- What does it target?
- What material can it create or consume?
- When will it Overload?
- Can any result hurt me?

Advanced math is a collapsible layer. Tooltips show final values first, then the additive and multiplicative sources.

## 29. Combat HUD

![Mid-run gameplay mockup](../assets/mockups/cinderweave-gameplay-midrun.png)

### 29.1 Persistent elements

- Top center: Surge number and timer.
- Lower left: Vitality and Ward.
- Bottom center: level and experience.
- Lower right: six Focus icons with mana arc, strain ring, and Overload state.
- World space: player outline, Catalyst Wells, boss telegraphs, and high-value drops.

### 29.2 Conditional elements

- Boss health and phase title.
- Material-reaction warning near the affected field, never at screen center unless lethal.
- Compact Masterwork eligibility icon.
- Level-up panel.
- Focus detail overlay while held.

### 29.3 HUD constraints

- No routine quest tracker during combat.
- No full damage-number fountain.
- Focus icons communicate state by shape and fill as well as hue.
- Timers can be hidden, but audio cues at 30, 10, and 3 seconds remain configurable.

## 30. Accessibility

Accessibility options are available before first play and can be changed during a run.

### 30.1 Visual

- Player-effect opacity from 20–100%, separate from telegraphs.
- Enemy projectile outline thickness.
- Player outline color and thickness.
- Three color-vision palettes plus custom danger hue.
- Material pattern overlay.
- Disable flashes, chromatic aberration, bloom, vignette, and hit shake independently.
- Damage numbers: off, aggregate, detailed.
- UI scale 80–160% and handheld preset.
- High-contrast pickups and large cursor.

### 30.2 Motor and cognitive

- Full remapping.
- Movement-only default; aim bias is optional.
- Toggle or hold Focus overlay.
- Auto-resume delay after level-up: off, 1 s, or 3 s.
- Game speed presets from 70–110% in custom/standard play; daily score requires 100%.
- Pause at any time in solo play.
- Formula auto-explanation and simplified stat panel.
- Shop purchase confirmation for Sacrifice/Forbidden cards only.

### 30.3 Difficulty assists

Independent sliders:

- Enemy health: 50–150%.
- Enemy damage: 50–150%.
- Enemy speed: 75–125%.
- Reaction arming time: 100–200%.
- Aether crystallization: 25–100%.

Assists do not block story, Weaver, Rune, or arena unlocks. They disable only canonical Daily leaderboard submission.

## 31. Art direction

### 31.1 Visual thesis

**Readable industrial alchemy:** crisp pixel-art subjects, soot-dark ground, aged brass machinery, pale teal player identity, and materials that read as broad tactical shapes.

The game should look handcrafted rather than like generic retro nostalgia. Pixel art is the required final style for every asset family. Production conversion proceeds system by system; Foci are the first completed pixel-art family, Weavers are next, and other subjects temporarily retain their preceding illustrated cutouts only as migration fallbacks. Pixel assets use deliberate clusters, limited value ramps, and little detail below the size at which it can affect play. Materials, telegraphs, and UI remain clean at output resolution.

[[docs/PIXEL_ART_PRODUCTION_STANDARD]] is the canonical art-production and scale contract. [[docs/ART_ASSET_PIPELINE]] records which families are actually integrated.

### 31.1.1 Pixel presentation system

- The gameplay world targets a fixed 640 × 360 canvas presented with centered integer scaling and nearest-neighbor sampling.
- The information UI remains a separate native-resolution layer so text, tooltips, Forge explanations, and settings do not inherit coarse world pixels.
- Existing 1280 × 720 simulation/layout coordinates may map to the world canvas at exactly 0.5 during migration; gameplay ranges do not need to change with the renderer.
- Final world positions for strict-grid subjects snap to whole internal pixels even when simulation remains subpixel.
- 720p, 1080p, 1440p, and 4K present the world at exact 2×, 3×, 4×, and 6× scales.
- The current direct-to-native framebuffer renderer remains executable until the 640 × 360 world path passes input, window, and dense-combat verification.

### 31.2 Character

- Weavers are small but identifiable by mask silhouette, coat shape, and one accent color.
- Weaver production uses 96 × 96 cells, bottom-center anchors, and a typical occupied height of 52–64 pixels rather than filling the complete cell.
- The player uses a persistent pale outline and a subdued circular foot marker.
- Foci orbit at six fixed visual lanes so their state can be read without checking the HUD.
- Each Focus keeps a 64 px master/UI base and a named six-frame, 64 px cast strip. Any successful cast restarts frames 1–6 once; Beam holds frame 6 until its persistent beam visual ends.
- A manually cleaned 32 × 32 combat LOD with approximately 18–24 visible pixels is the production target for orbit and small HUD presentation; the current executable still downsizes the 64 px master.
- Orbital placement and local axial rotation transform the complete current Focus frame as one square quad. Runtime rotation never rewrites or rotates individual pixel clusters inside the sprite.
- Normal combat draws no dark debug or readability circle over the Focus artwork. Any future bounds visualization must be restricted to an explicit debug mode.
- Routine locomotion is code-driven deformation of one approved static sprite: quantized squash, stretch, whole-pixel vertical bob, and directional lean around a bottom-center anchor.
- Hit response briefly widens and compresses the same sprite. Authored frame animation is reserved for state changes that cannot read through deformation alone.

### 31.3 Enemies

- Warm internal cores contrast with cool player identity.
- Families share shape grammar, not only palette.
- Routine enemies use 48 × 48 production cells, specialists use 64 × 64 cells, and bosses use 128 × 128 cells. Occupied bounds remain smaller than cells and are normalized around bottom-center anchors.
- Elite modifiers add visible parts: plates, rods, echo bells, or gravity rings.
- Death effects collapse inward and fade quickly to preserve field information.

### 31.4 Materials and effects

- Materials use large contiguous regions with animated edges.
- Reactions begin at boundaries so cause is visible.
- Player effects are brightest near their leading edge and fade behind.
- Enemy danger uses red-orange and a consistent toothed or striped shape language.
- Smoke and steam are translucent and cannot hide the player outline.

### 31.5 Environment and interface

- Assembled arena sectors keep approximately 70–75% of the walkable space dark and visually quiet; machinery, biome color, and architectural density concentrate around the perimeter.
- Environment construction uses true top-down 32 × 32 primary modules and optional 16 × 16 detail modules without exposing a repetitive tile grid.
- Crucible Foundry is the first modular environment vertical slice; its expansion breaks a tile-built wall shell to expose already-authored adjacent sectors and grid-aligned thresholds.
- World materials and effects use irregular connected clusters rather than repeated circles or generic polygons.
- Screen-space information renders at native resolution with pixel-art frames, icons, and aligned borders; the complete UI is never enlarged from the 640 × 360 world canvas.
- Visual references are retained at [[assets/pixel-style-reference/cinderweave-whole-game-style-reference-v1.png]], [[assets/pixel-style-reference/crucible-foundry-reference-v1.png]], [[assets/pixel-style-reference/drowned-archive-reference-v1.png]], and [[assets/pixel-style-reference/glass-garden-reference-v1.png]].

### 31.6 Final-wave target

![Final boss mockup](../assets/mockups/cinderweave-final-boss.png)

The final battle must communicate power and danger simultaneously. Large effects are allowed only when safe ground and enemy telegraphs remain visible.

## 32. Audio direction

### 32.1 Music

The score blends prepared percussion, bowed metal, pump-organ texture, and synthetic alchemical pulses.

- Four intensity layers correspond to Surge pressure.
- A fifth “formula coherence” layer enters when three or more Foci share a reaction engine.
- Forge music strips to warm mechanical rhythm and preserves the current biome motif.
- Boss phases replace rather than simply add layers, avoiding an undifferentiated wall.

### 32.2 Combat sound hierarchy

Priority, highest first:

1. Lethal/near-lethal telegraph.
2. Player damage and Ward break.
3. Boss phase and specialist action.
4. Focus Overload.
5. Masterwork or major reaction.
6. Routine attacks and impacts.
7. Pickups and ambient material motion.

Repeated attacks use aggregate loops and pitch-stable rhythms rather than playing one sound per projectile. The mix caps identical events per 50 ms window.

### 32.3 Accessibility audio

- Separate sliders for telegraphs, player attacks, impacts, ambience, music, and UI.
- Optional spatial cue for offscreen elites and Wells.
- Ward break, low Vitality, and final timer cues have distinct non-musical signatures.
- No essential cue relies solely on pitch direction.

## 33. Balance framework

### 33.1 Power curve target

The player’s effective output should feel approximately 1.7–1.9× stronger every three Surges, counting damage, coverage, control, and economy—not only tooltip DPS.

Enemy pressure rises through:

- Density.
- Approach vectors.
- Specialist questions.
- Projectile and material occupation.
- Boss geometry.

Raw health is the last lever. A build that doubles coverage should encounter more directional pressure, not simply double-health Ashlings.

### 33.2 Damage budget

For an average Temper 0 clear:

| Stage | Single-target sustained DPS target | Useful area coverage | Expected Focus occupancy |
|---|---:|---:|---:|
| Surge 1 | 18–28 | 15% of nearby approach arc | 1–2 |
| Surge 4 | 90–140 | 30% | 3–4 |
| Surge 8 | 420–650 | 50% | 5–6 |
| Surge 11 | 1,200–1,900 | 65% with gaps | 6 |

These targets are reference bands for encounters and automated tests. Control, reaction setup, and economy can justify lower direct DPS.

### 33.3 Stacking controls

- Multiplicative sources are grouped into no more than four buckets: base/rank, global Power, conditional, and target vulnerability.
- Repeated instances of the same vulnerability have diminishing returns after the first 40%.
- Chain count, projectile count, and trigger depth have explicit caps that upgrades may raise selectively.
- A cast group has a maximum trigger depth of four at 1.0.
- Recursive spawning is prohibited unless a Rune names a finite generation count.
- On-kill effects have per-Focus event budgets so swarms do not create exponential recursion.

### 33.4 Dominant build response

Balance should protect the fantasy of “breaking” the game while preventing one solution from erasing the system.

- First reduce unintended recursion or zero-cost loops.
- Then strengthen underused counterplay and alternative synergies.
- Avoid broad nerfs that make a visually coherent formula feel weak.
- Preserve discovered interactions when possible; change costs, cadence, or setup rather than deleting behavior.
- A top build may be 20–30% ahead of the median. It should not be ten times ahead without a severe, legible risk.

## 34. Example run

This sample shows the intended information cadence, not a scripted requirement.

### Setup

The player chooses Sen, Brine Conductor; a Crucible Coil with `Needle → Brine`; Temper 1; and a Storm Blueprint.

### Surges 1–3: establish

- The starter formula wets enemies but deals modest damage.
- Level 2 offers Storm, making the direct hit useful before a full reaction engine forms.
- Forge 1 offers Split, a Needle Engine, a defensive Pulse, and Fortune. The player buys Split and locks the Needle Engine.
- During Surge 2, Split Brine needles create several small conductive groups. Storm triggers on only one target, showing a partial synergy.
- Forge 2 adds `If Wet [Chain]`, making the relationship explicit in the parser preview.

### Surges 4–7: own the field

- The mini-boss Seal is earned by routing it through a water spill from a Silt Bearer.
- The middle ring opens with a metal-dust crane. The player buys a Pilgrim Bell and installs `Pulse → Repel` as emergency space.
- A Catalyst Well rewards a rank upgrade to Chain.
- Surge 7 mixes Grounded Bailiffs with Ashlings. The primary chain stalls near grounding rods, so the player uses Repel to expose the rods and direct needles to them.

### Surge 8: transform

- The Guardian dies after the player draws a Brine route through metal dust.
- `Needle IV + Storm IV + Principle of Conduction` becomes eligible because the defining wet chain occurred.
- The player spends the Seal to create **Storm Needle**, which refunds mana per unique wet target.

### Surges 9–11: stress

- The outer ring opens. Dense chains clear routine hordes, but Null Beetles reduce repeated hits from the same Focus.
- A Mortar Reliquary with Frost creates a second damage/control axis.
- The player passes on a higher-damage Storm Rune to buy Stability because the Crucible Coil now Overloads every nine seconds.
- By Surge 11, water, brine, and dust form visible lightning rails while Frost Mortars protect crossings.

### Final Surge

- Kilnheart ignites two water-adjacent sectors, turning them to steam and temporarily breaking the targeting network.
- The player moves to the dust rail, uses Frost Mortars to cool one slag arm, and rebuilds wet coverage when a Silt Bearer dies.
- The kill is caused by the authored interaction, not a cutscene: Storm Needle follows the restored conductor into the exposed furnace core.

### Post-run

The report shows 47% of total damage from Storm Needle, 21% reaction damage, 13 seconds of crowd delay from Frost, and one near-lethal player-owned conductive arc. The Codex records Kilnheart’s cooling vulnerability and the complete Storm Needle recipe.

## 35. Content scope

### 35.1 Vertical slice

Purpose: prove the core, not content breadth.

| Category | Slice target |
|---|---:|
| Weavers | 1 |
| Focus chassis | 3 |
| Runes | 18 |
| Principles | 4 |
| Masterworks | 3 |
| Arena | Crucible Foundry, inner and middle ring |
| Routine enemies | 6 |
| Specialists | 1 |
| Mini-boss/final boss | 1 mini-boss + Kilnheart |
| Surges | 8-surge abbreviated run |
| Canonical reactions | Oil/Fire, Water/Frost, Water/Storm, Acid/Seam |

### 35.2 Alpha

| Category | Alpha target |
|---|---:|
| Weavers | 4 |
| Focus chassis | 6 |
| Runes | 48 |
| Principles | 12 |
| Masterworks | 12 |
| Arenas | 2 |
| Routine enemies | 18 |
| Specialists | 5 |
| Bosses | 2 |

### 35.3 Version 1.0

| Category | 1.0 target |
|---|---:|
| Weavers | 8 |
| Focus chassis | 10 |
| Runes | 72 |
| Principles | 24 |
| Masterworks | 24 |
| Arenas | 3 plus seed variants |
| Routine enemies | 24 |
| Specialists | 8 |
| Elite modifiers | 6 |
| Bosses | 3 final, 6 mini/Guardian variants |
| Contracts | 80–100 |
| Recovered Memories | 36 |

The 1.0 scope is deliberately smaller than a mature live game. Replayability should come from interactions and rule-changing characters, not an unreviewable item count.

## 36. Technical design targets

### 36.1 Simulation architecture

- Deterministic fixed-step combat simulation.
- Material field at 15 Hz with active chunks and interpolation.
- Spatial hash for actors, projectiles, material queries, and target acquisition.
- Object pools for routine enemies, projectiles, decals, and pickups.
- Event queues with per-frame budgets and deterministic carryover.
- Formula compiled to an immutable cast graph when the player presses Ready; combat does not parse UI objects.
- Seeded random streams separated by domain: shop, wave, loot, material deposits, and cosmetic effects.

### 36.2 Performance budgets

Target: 60 fps at 1280×800 on a Steam Deck-class device and 1080p on the recommended PC specification.

Initial CPU frame budget at 60 fps:

| Subsystem | Target |
|---|---:|
| Actors and navigation | 3.0 ms |
| Projectiles and collision | 2.5 ms |
| Formula/events | 1.5 ms |
| Material field average | 2.0 ms |
| Material field 99th percentile | 4.0 ms |
| Rendering submission/other game thread | 3.0 ms |
| Margin | Remaining frame time |

Other caps:

- 650 fully simulated routine actors visible in standard mode; excess pressure uses spawn cadence, not background fake kills.
- 2,500 logical player projectiles before visual batching or formula throttling.
- 150 enemy projectiles plus boss telegraphs under ordinary 1.0 encounters.
- 48,000 active material cells average, 90,000 brief peak.
- Reaction event processing capped per frame with no change to deterministic result order.

Numbers remain provisional until the vertical slice profiler exists.

### 36.3 Determinism and replays

- Daily Crucible requires deterministic shop and wave state on a fixed build/version.
- Cosmetic particles do not affect simulation.
- Run records store seed, content version, player selections, and input at fixed ticks.
- A lightweight replay is desirable for bug reports and the final five-second death recap.
- Cross-version leaderboard comparisons are segmented when balance or content invalidates parity.

### 36.4 Save model

- Profile: unlocks, Codex, settings, challenges, cosmetics.
- Run save: only at Forge entry and pre-final-boss transition.
- Test Chamber formulas: named local library plus share-code export.
- Schema migrations are versioned and tested against representative old profiles.

## 37. Production plan

Assumption: a focused 5–7 person core team with external support for QA, localization, and porting.

### 37.1 Roles

- Creative/game director with systems design ownership.
- Gameplay/simulation engineer.
- Systems/UI engineer.
- 2D technical artist/VFX artist.
- Character/environment artist and animator.
- Audio designer/composer, part-time scaling to milestone needs.
- Producer/QA design support; dedicated QA increases near alpha.

### 37.2 Phases

| Phase | Duration | Exit condition |
|---|---:|---|
| Paper and graybox prototypes | 6 weeks | Movement, target acquisition, and wave rhythm are fun with placeholder attacks |
| Material/Formula proof | 8 weeks | Four reactions and 18 Runes run within budget and remain explainable |
| Vertical slice | 12 weeks | Eight-Surge Foundry run, Forge UX, one boss, handheld performance target |
| Production Alpha | 20 weeks | Two arenas, four Weavers, core content schema, meta loop, save/replay |
| Content Complete | 12 weeks | 1.0 roster and modes implemented; no placeholder critical assets |
| Beta and balance | 10 weeks | Accessibility, localization, performance, balance, onboarding, compatibility |
| Release candidate | 4 weeks | Certification-quality build, store assets, regression closure |

Nominal total: 72 weeks, with overlap and staffing capable of changing calendar time. Co-op and mod support are not on the 1.0 critical path.

### 37.3 Prototype order

1. One Focus auto-targeting in a gray arena.
2. Six independent Foci with object pooling.
3. Left-to-right formula graph with one trigger payload.
4. Water, oil, fire, frost, and conductivity on a coarse grid.
5. Enemy pathing around temporary ice.
6. Surge → Forge → Surge loop with Aether.
7. Renderer priority and opacity stress test.
8. Kilnheart phase prototype.
9. Handheld controller UX and frame-time validation.

Content production begins only after steps 3–7 pass their gates.

## 38. Playtest plan and success criteria

### 38.1 Core comprehension

- 80% of first-time players can add a modifier to the intended Form without instruction after the tutorial example.
- 70% can correctly predict the output of a simple `On Hit [payload]` formula by the end of run 2.
- 85% can identify why their Focus Overloaded from the Forge panel.
- 80% of deaths receive a player rating of “understandable” even when judged difficult.

### 38.2 Pacing

- Median standard clear: 20–24 minutes.
- Median experienced Forge visit: under 35 seconds.
- No more than 15% of testers describe Surges 9–11 as passive after a build comes online.
- Level-up decision median: under eight seconds after three runs.

### 38.3 Build health

- At least six archetypes achieve Temper 0 clear rates within ±10 percentage points in controlled bot/experienced-player samples.
- No Rune appears in more than 55% of successful builds unless it is explicitly a common foundation.
- At least 65% of successful runs use two or more reaction families.
- At least 40% of successful runs create a Masterwork; less than 70% prevents it from becoming routine.

### 38.4 Readability and performance

- The player can locate their character within 250 ms in 90% of late-game screenshot tests.
- Enemy telegraphs are correctly classified in 85% of one-second exposure tests.
- Player-effect coverage remains within the 35% opaque-ground budget.
- Target hardware maintains 60 fps average and no material-event spike longer than 50 ms in canonical final-boss stress tests.

### 38.5 Retention indicators

These are diagnostic, not design-at-all-costs KPIs:

- 70% of players who finish onboarding start a second run.
- 50% reach Surge 8 within their first five runs.
- 35% discover one Masterwork within three hours.
- Formula share-code use and Test Chamber time indicate authorship interest.

## 39. Telemetry and privacy

Opt-in analytics may collect:

- Anonymous run start/end, Surge reached, Weaver, Temper, and arena.
- Offer, purchase, lock, reroll, and salvage rates.
- Formula graph identifiers using content IDs, not player-entered names.
- Damage, reaction, Overload, and death-cause categories.
- Performance histograms by device class.
- Tutorial step completion and help-panel reopening.

Do not collect raw input replays, share-code names, or hardware identifiers without clear consent. Provide an offline mode with no analytics. Publish a plain-language telemetry description.

## 40. Major risks and mitigations

| Risk | Failure mode | Mitigation | Kill/scale gate |
|---|---|---|---|
| Combinatorial explosion | Runes interact in untestable ways | Typed cast graph, finite trigger depth, event budgets, pairwise/property tests | No new Rune class until automated graph tests exist |
| Visual clutter | Power fantasy hides threats and player | Renderer priority, batching, opacity budget, screenshot tests | Late-game read test must pass before content complete |
| Unfair reactions | Player cannot infer lethal chain | Ownership, arming, path preview, causal recap, offscreen rules | 80% understandable-death target |
| Simulation cost | Material spikes break frame rate | Coarse cells, active chunks, event carryover, authored destructibility | Vertical slice must hit handheld 60 fps target |
| Forge overload | Players spend more time reading than playing | Large icon grammar, live test, default/simple panel, limited offer count | Median experienced visit under 35 s |
| Shop frustration | Functional build never appears | Early guarantees, affinity explanation, Blueprint, pity, bans, locks | No-run failure attributable solely to absent Form offer in first two Forges |
| Solved late game | Player stops making meaningful movement decisions | Counter specialists, ring expansion, Wells, boss geometry | Fewer than 15% passive-late-game response |
| Dominant loops | One recursive build trivializes content/performance | Finite generations, cost floors, grouped multipliers | Automated max-event stress suite |
| Derivative identity | Game reads as a feature collage | Original fiction, field-alchemy thesis, formula UI, brass/teal direction | Blind pitch test should describe “programmed relics/material weather” first |
| Content burden | Every Rune needs too many special cases | Data-driven typed verbs, reusable VFX grammar, strict 1.0 count | Cut breadth before reducing interaction quality |
| Onboarding opacity | Players rely on external guides | Immediate parser documentation, staged complexity, Codex evidence | 70% trigger prediction by end of run 2 |
| Balance versus expression | Nerfs make discoveries feel invalid | Prefer cost/setup changes; preserve behavior | Patch notes explain causal reason and retained fantasy |

## 41. Vertical-slice acceptance criteria

The project proceeds to full production only if the slice demonstrates all of the following:

1. Moving while six Foci act independently is fun without a manual fire button.
2. At least four formulas feel behaviorally distinct with the same base damage budget.
3. A first-time tester can construct a trigger payload from the Forge UI.
4. Water/Storm, Water/Frost, Oil/Fire, and Acid/Seam each create useful tactical decisions in ordinary combat.
5. The Kilnheart prototype changes routing and tests field setup rather than serving only as a health wall.
6. A late-slice build looks powerful while the player and danger telegraphs remain readable.
7. The target handheld maintains the agreed performance budget.
8. A death recap identifies a multi-step reaction cause correctly.
9. The eight-Surge loop produces at least two meaningfully different viable build stories.
10. Experienced testers ask to start another run without external reward prompting.

If material simulation fails performance or readability, the fallback is not to remove field alchemy entirely. Reduce it to authored material patches with state transitions and limited flow while preserving the formula–terrain relationship. If formula editing fails comprehension, reduce simultaneous socket count and trigger depth before removing deterministic grammar.

## 42. Post-launch possibilities

Only after 1.0 stability:

- Local co-op with shared Surges and synchronized Forge voting or independent timed workbenches.
- Steam Workshop data packs for Runes, enemies, Contracts, and cosmetic Focus shells.
- A fourth arena built around wind, powder, and vacuum.
- Community formula challenges with fixed Rune inventories.
- Spectator-readable tournament Daily seeds.
- Cosmetic collaboration packs that do not alter mechanics.

Co-op is high risk because material ownership, screen legibility, and Forge downtime all become harder. It requires a dedicated prototype and is not assumed to be a simple feature toggle.

## 43. Open design questions

The prototype must resolve its discussion-gated choices before the affected systems reach content lock. All original Section 43 questions and later art, naming, content, UX, audio, platform, and production clarifications now live in the single answerable workbook at [[open-questions/OPEN_QUESTIONS]]. Supporting files belong in `open-questions/attachments/`.

The workbook contains current fixtures for context, but those fixtures are not accepted behavior until their entries are answered and propagated through the decision log, this specification, implementation, and verification records.

## 44. Deliverables and visual reference

The concept package includes:

- [Research synthesis](RESEARCH_SYNTHESIS.md)
- [Mid-run gameplay mockup](../assets/mockups/cinderweave-gameplay-midrun.png)
- [Forge UI mockup](../assets/mockups/cinderweave-forge-ui.png)
- [Final boss mockup](../assets/mockups/cinderweave-final-boss.png)
- [Exact image-generation prompt record](../assets/mockups/PROMPTS.md)

The images use the built-in generation workflow and are original direction-finding assets. They are not sprite sheets, final UI, or shippable production art. Exact numbers shown in them are illustrative.

## 45. Research references

The full source interpretation is in the [research synthesis](RESEARCH_SYNTHESIS.md). Core sources:

- [Brotato official Steam page](https://store.steampowered.com/app/1942280/Brotato/Brotato/)
- [Brotato shop mechanics reference](https://brotato.wiki.spellsandguns.com/Shop)
- [TouchArcade’s Brotato analysis](https://toucharcade.com/2023/04/01/toucharcade-game-of-the-week-brotato/)
- [Vampire Survivors official Steam page](https://store.steampowered.com/app/1794680/Vampire_Survivors/)
- [PC Gamer’s Vampire Survivors review](https://www.pcgamer.com/vampire-survivors-review/)
- [BAFTA Game Design winners](https://www.bafta.org/awards/games/game-design/)
- [The Guardian’s Luca Galante profile](https://www.theguardian.com/games/2023/aug/04/baftas-video-game-vampire-survivors-luca-galante)
- [Vampire Survivors level-up reference](https://vampire-survivors.fandom.com/wiki/Level_up)
- [Vampire Survivors weapon/evolution reference](https://vampire-survivors.fandom.com/wiki/Weapons)
- [Noita official site](https://noitagame.com/)
- [Noita official Steam page](https://store.steampowered.com/app/881100/Noita/)
- [Noita wand mechanics reference](https://noita.wiki.gg/wiki/Wands)
- [Noita spell mechanics reference](https://noita.wiki.gg/wiki/Magic)
- [Game Developer’s interview with Petri Purho](https://www.gamedeveloper.com/game-platforms/road-to-the-igf-nolla-games-i-noita-i-)
- [PC Gamer’s Noita review](https://www.pcgamer.com/noita-review/)
- [GameSpot’s Noita review](https://www.gamespot.com/reviews/noita-review/1900-6417589/)

---

**Canonical one-sentence pitch:** *Cinderweave is a 20-minute top-down horde roguelite where you program six self-casting relics and survive the reactive battlefield they create.*
