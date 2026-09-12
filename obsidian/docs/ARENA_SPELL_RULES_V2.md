# Arena spell rules v2

> [!IMPORTANT]
> Current Forge rules: [[FORGE_COMPOSITION_IMPLEMENTATION]], [[FOCUS_STORAGE_AND_SALES]] and [[SATCHEL_UPGRADES]]. Purchases add separate copies; explicit socket upgrades, individual satchel upgrades and bulk satchel merges are available. Six Foci equip and two remain in reserve. [[ARENA_SIMPLIFICATION]] establishes the current simple arena direction.


Implemented 2026-09-10 under the user's delegated instruction to complete the recommended work order. This is the current arena runtime reference. [[FORMULA_LANGUAGE]] preserves the earlier language. Selection rationale and remaining validation: [[ARENA_FOUNDATION_IMPLEMENTATION]]. Research: [[FOCUS_RUNE_FOUNDATION_RESEARCH]]. Values are a playable baseline, not proven final balance.

## Vocabulary

The shared loot pool contains **36 Runes**, **7 Foci** and **8 Weavers**, with six equipped Focus slots. Every Weaver can use every element. Stable internal IDs retain existing art mappings; visible names have changed.

| Job | Active Runes |
|---|---|
| Attack (7) | Bolt, Blast, Bomb, Slash, Beam, Summon, Field |
| Effect (7) | Fire, Water, Earth, Wind, Ice, Lightning, Acid |
| Modifier (9) | Split, Homing, Orbit, Pierce, Larger Area, Chain Hits, Return, Spiral, Dangerous |
| Logic (8) | On Hit, On Kill, On Expire, On Overload, If Wet, Repeat, Double Cast, Delay |
| Support (5) | Restore Shield, Push, Collect, Clear Ground, Oil Pool |

End Group is an additional **free editor marker**, not loot, a ranked Rune, a socket cost or a sellable item. Every Sixth and Rupture are excluded from new loot. Coil, Maw and Orrery are excluded from new Focus offers; their historical data/art remains.

## Elements and safety

| Element | Job |
|---|---|
| Fire | Burns the target for 3.2 seconds at base burn power 2.4; no automatic fire pool. Can ignite explicitly placed Oil. |
| Water | Makes the target Wet for four seconds and removes burning. |
| Earth | Direct impact; consumes freeze for 1.65x hit damage, or 2.05x for Nera. |
| Wind | Pushes the target 24 units away from the hit origin; bosses move four. |
| Ice | Chills for two seconds and adds one freeze buildup, two against Wet enemies. Three buildup freezes for 2.5 seconds, 0.6 on bosses. Buildup persists until freeze or shatter. |
| Lightning | A hit on a Wet target arcs for six damage to at most two nearby enemies within 175 units. These arcs do not recurse or spawn child events. |
| Acid | Adds 10 percentage points of vulnerability per hit, capped at 30%, decaying by four percentage points per second; no separate damage-over-time or automatic acid pool. |

Field places an area at the target, or the event's position for delivered children. It lasts four seconds and applies up to eight half-second damage ticks. Its element supplies target effects. Restore Shield and other prefix supports execute once when the Field is created.

Basic player spells and ordinary player-owned material damage cannot hurt their caster. Enemy and neutral sources remain dangerous even when player effects overlap them. Fire and Acid source strengths are tracked and decayed independently; changing the last visible owner cannot erase hostile attribution. Clear Ground removes fire/acid strengths and their source records. Ordinary player-owned ice does not slow its caster.

**Dangerous only works on Field:** +50% Field damage, with caster damage at 20% of that value, subject to normal incoming damage rules. A red boundary identifies the risk. Safe fields use a teal boundary. No Weaver immunity is needed to use basic spells.

## Program structure

Read left to right. Effects, modifiers and supports prefix an Attack; supports can also form a standalone action. A leaf has at most one element. Unsupported combinations produce errors and cannot fire.

- Double Cast consumes the next **two complete expressions**. Prefixes before it apply to both; prefixes inside a child affect that child only.
- Repeat consumes one expression and executes it twice immediately. Echo repeats the complete root program after 0.18 seconds.
- Delay consumes one expression and schedules it one second later.
- If Wet consumes one expression and tests the current target when executed. A missing or dry target skips it.
- Summon consumes one child expression. A stationary helper aims at nearby enemies, first casting after 0.2 seconds, then every 0.7 seconds. It casts four times, six with Totem. Place effects, modifiers and support inside its child; prefixes on Summon are rejected.
- On Hit and On Kill attach child expressions to an Attack. Each handler fires at most once per executed action, shared across that action's Split projectiles, targets or Field ticks. A child may contain further handlers. Damage-over-time does not dispatch these direct-hit handlers.
- On Expire works on Bolt/Bomb natural expiry, a Field ending, or a helper completing its casts. Projectile collision is not expiry. Instant Blast/Slash/Beam cannot use it.
- On Overload attaches only to a top-level Attack or Support. Its child uses the most recent paid root's remaining budget when that Focus overheats. Nested placement is rejected.
- End Group closes the current expression, allowing independent sibling handlers instead of deeper nesting.

Examples (square brackets explain tree grouping; the editor uses End Group markers):

```text
Fire > Bolt
Double Cast [Fire > Bolt] [Ice > Bolt]
Water > Bolt > On Hit [Double Cast [Wind > Blast] [Fire > Field]]
Summon [Homing > Bolt]
Acid > Dangerous > Field
Bolt > On Hit [Fire > Blast] > End Group > On Expire [Ice > Blast]
```

Bolt/Bomb accept projectile modifiers; Pierce also works on Beam. Chain Hits reaches three additional nearby targets per card, capped at six, at 60% damage without recursive chains or child events. Larger Area affects area geometry. Modifier effects and discrete counts do not grow with rank.

## Cost, scheduling and limits

Every activation pays the **entire bounded tree up front**, including children that never trigger and conditional branches that are skipped. Repeat, Echo and all finite helper casts are included. The editor displays total Mana, Heat, actions and cadence. Programs exceeding the Focus reservoir are rejected. Resource shortages delay casting; Overload pauses the Focus for 1.8 seconds and performs its safe base discharge.

Ranks I-IV add 25% base damage/Support output per rank and 10% base Mana/Heat per rank. They do not add copies, branches, trigger depth or stronger modifier geometry. Logic operator costs and execution counts remain fixed. Masterwork scales executed spell damage by 1.45 and Heat by 0.82 while preserving the program.

Limits: six nested groups, three event/helper levels, 48 tokens including boundaries, 64 executed actions per root, 256 queued jobs, 24 live helpers and 96 live Fields globally. Projectile capacity remains 720. Limits stop extra work and report a bounded trace. A Field's finite ticks and a leaf's fixed projectile copies are not separate AST actions. Pause does not advance scheduler time. Death, wave transitions and Forge entry clear pending work.

## Focus roles

| Focus | Sockets | Base interval | Role |
|---|---:|---:|---|
| Wand | 6 | 0.42s | Fast small spells; 100 Mana reservoir |
| Staff | 10 | 0.85s | Ranged spells travel 25% farther |
| Bell | 10 | 1.10s | Self-origin Blast/Slash area is 30% larger |
| Orb | 12 | 1.25s | Delivered areas, Bombs and Fields are 35% larger |
| Shield | 10 | 1.10s | Restore Shield is 40% stronger |
| Totem | 12 | 1.30s | Six helper casts instead of four; 260 Mana reservoir |
| Echo | 12 | 1.15s | Repeats the whole program once, paying for both executions |

Other reservoirs are 180. Baseline Mana recharge is 32/s, Heat limit 90 and cooling 22/s. Actual cadence includes the Focus's reset time and Haste; the interval column alone is not shots/second. Overloads: Wand bolt, Staff beam, Bell push, Orb blast, Shield restores 22 Shield, Totem restores 12 Shield, Echo two blasts. These are safe base effects; an explicitly Dangerous child retains its warning/risk.

## Weaver roles

| Weaver | Persistent rule | Starting kit |
|---|---|---|
| Mara / Spellwright | Modifier Mana costs -25% | Staff: Homing > Bolt |
| Ivo / Brawler | Hits within 130 units +25%; 20 starting Shield bonus | Bell: Wind > Blast |
| Sen / Alchemist | Changing an enemy's element +20% damage, gated once per 0.5s per target | Staff: Water > Bolt > On Hit [Lightning > Blast] |
| Orra / Firestarter | Hits against burning targets +25% | Wand: Fire > Bolt |
| Pell / Summoner | Summoned spell damage +25% | Totem: Summon [Bolt] |
| Vey / Guardian | Excess explicit Shield restoration banks up to 20 bonus damage for the next damaging spell's first hit; 80 Health, 35 starting Shield bonus | Shield: Restore Shield > Bolt |
| Kest / Repeater | Extra Repeat/Echo executions cost 25% less: two executions cost 1.75x before operator overhead | Echo: Bolt |
| Nera / Ice Mage | Freeze buildup +50%; Earth shatter multiplier 2.05 | Orb: Ice > Bomb > On Hit [Earth > Blast] |

Personal rules survive changing the starting Focus. No mandatory elemental immunity, damage-from-own-acid penalty or idle-Overload currency rule remains in v2.

## Editing, rewards and saves

Select a slot to move/copy its expression. Copy consumes matching-rank satchel Runes atomically; Test Chamber copying is free. End Group never returns to inventory. Ctrl+Z/Y retains transactional undo/redo. Socket and inventory pages prevent overflow. The tree preview, validation errors, Test Cast and bounded trace expose what executes. The lab's six-second, four-stationary-target simulation restores RNG and never writes progression/checkpoints. Change Focus in the lab reaches all seven roles.

Gamepad: D-pad cycles enabled controls; A selects; X removes a socket Rune; shoulders select Focus; Y tests; B clears selection/leaves the lab. Callback behavior is tested; a physical-controller usability session remains unrun.

Runs start with 12 spendable Aether. Common/uncommon/rare/mythic base prices are 12/24/48/80; the early Attack guarantee supplies Bolt, and early Focus access remains available. The shared pool retains weighted build/Blueprint affinities. Earned XP and spendable Aether use separate counters; pickups currently feed both. Spending does not remove XP. This is not a new separate physical XP-drop system.

New arena checkpoints use **arena-v2.lua**, with rulesVersion 2. Old **run.lua** is preserved and not silently converted. Profile progression is shared; expedition checkpoints remain separate. Combat resumes from the start-of-wave rollback checkpoint, with no replay of queued work; Forge resumes exact saved edits. [[TESTING]] records verification and known limits.
