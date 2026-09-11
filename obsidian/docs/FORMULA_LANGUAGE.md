---
type: historical-runtime-rules
status: historical-v1
updated: 2026-08-02
tags:
  - formulas
  - combat
  - source-of-truth
---

# Formula language and combat identities

> [!IMPORTANT]
> Historical v1 reference. The arena now executes [[ARENA_SPELL_RULES_V2]], selected and implemented under the user's complete-work-order delegation. The descriptions below preserve the earlier compiler/identity design and must not be used to infer current field safety, names, counts, or parser behavior. The legacy compiler remains a leaf calculator and regression fixture.

| UI job | Internal class | Meaning |
|---|---|---|
| Attack (`A`) | `form` | What the Focus casts: Needle, Pulse, Mortar, Blade, Beam, or Familiar. |
| Effect (`E`) | `element` | What each hit applies before a Trigger checks its target. |
| Modifier (`M`) | `vector` | Changes shots, movement, range, area, or triggered jumps. |
| Trigger (`T`) | `logic` | Starts a second effect when its stated event or condition occurs. |
| Support (`S`) | `utility` | Ward, push, pickups, or ground control. |

## Left-to-right execution

1. Read sockets from left to right.
2. Runes before a Trigger form the main cast.
3. The main hit and its Effect are resolved first.
4. A Trigger checks the result of that hit.
5. Runes to the Trigger's right execute as the triggered effect.
6. `If Wet` after an Attack starts an implicit `On Hit` Trigger. This means Brine applied by the same hit satisfies `If Wet` immediately.
7. `Chain` in a triggered effect selects at most its listed number of new nearby targets. An Effect after `Chain` is applied to the chain targets; otherwise the first triggered Effect is reused at reduced damage.

Examples:

- `Pulse > On Hit: Storm > Chain > Storm`: Pulse hits nearby enemies. Storm strikes each hit target. Chain selects up to three new nearby targets and the second Storm applies to each.
- `Pulse > Brine > If target is Wet: Storm > Chain`: Pulse applies Brine and Wet first. The Wet check then succeeds, Storm strikes that target, and the Storm effect jumps to up to three nearby targets.

The compiler and runtime both use this order. The Forge title, socket bracket, Formula Summary, Codex, Focus hover help, and automated tests expose the same sequence.

## Modifier compatibility

- Split, Seek, Return, Orbit, and Spiral work with Needle, Mortar, or Familiar.
- Pierce works with Needle, Mortar, Familiar, or Beam.
- Wide works with area, beam, and projectile hit sizes.
- Chain belongs after a Trigger or `If Wet`; it is not a main-cast Modifier.
- A second Attack or Effect requires a Trigger before it.
- Orbit now curves projectile motion around the Weaver before it flies outward; it is not a decorative/no-op socket.

The Forge includes these recipes in Rune hover help. Incompatible placement produces a specific correction instead of silently accepting a Rune with no runtime effect.

## Element roles

| Effect | Current combat role |
|---|---|
| Ember | High direct damage, a short burn, and ignition of Oil or Resin. |
| Frost | Direct damage, strong slow, and freezing of Water or Brine. |
| Storm | One direct strike; Wet or Metal permits at most two implicit conduction arcs with a per-target recursion lock. |
| Acid | Direct damage, damage over time, and up to 45% increased damage taken. |
| Brine | Light direct damage, Wet application, and setup for Storm or Frost. |
| Force | Direct damage, push, and 65% bonus damage against frozen enemies. |

Every non-Storm Effect plus a Rank-I Needle currently compiles to at least 15 base hit damage. Explicit Chain and implicit Storm conduction are separate capped mechanics.

## Focus roles

| Focus | Role | Executable identity |
|---|---|---|
| Surveyor Lens | Ranged | Tracks near aim; projectile maximum range +25%. |
| Crucible Coil | Reactions | Favors useful ground; reactions +30%. |
| Pilgrim Bell | Area control | Casts around the Weaver; area and push +25%. |
| Needle Engine | Rapid fire | Small resource pool, fast cadence, fastest base Heat cooling. |
| Mortar Reliquary | Triggered blasts | Triggered impact areas +35%. |
| Mirror Spindle | Triggers | Trigger Rune Mana and Heat costs -30%. |
| Graven Shield | Defense | Casts around the Weaver; Ward restored +40%; Overload restores 22 Ward. |
| Maw Lantern | Field control | Favors useful ground; Support range +35%. |
| Volatile Orrery | Overload | Fast cadence, low Max Heat; Overload creates friendly burning ground. |
| Rooted Choir | Familiars | Familiar maximum range/duration +35%. |

Every Focus tooltip states its role, passive, targeting behavior, suggested pairings, current Formula result, cadence, sockets, Max Mana, Max Heat, and special Overload behavior.

## Projectile budgets and motion

- Player projectiles use an explicit distance budget instead of lifetime as their primary range rule. Rank-I base ranges are Needle 470, Mortar 340, and Familiar 410 units before applicable Focus/stat modifiers; a projectile cannot exceed 760 units.
- Enemy projectiles use 300–460 unit distance budgets and have a global on-screen cap of 150.
- Player projectiles have a global on-screen cap of 720.
- Launch speed eases from roughly 56% to cruise speed, then falls off near maximum range. A small curved component prevents perfectly linear motion. Mortars also use a visual arc.
- Return begins after approximately half the projectile's range and consumes the remaining distance budget.
- At more than 40 uncollected Aether objects, rendering merges nearby pickups into counted visual clusters without changing individual collision or collection values.
- Ordinary active-enemy pressure is capped by `42 + Surge × 22`, up to the global limit of 420.

## Discussion boundary

These rules are implemented playtest fixtures. No answer in [[OPEN_QUESTIONS]] was selected or changed by this pass.
