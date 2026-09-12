---
type: decision-workbook
status: partially-answered
updated: 2026-09-12
tags:
  - open-questions
  - decisions
  - user-input
  - source-of-truth
---

# Cinderweave open-question workbook

## 2026-09-12 — Current arena direction

The owner clarified that the expedition redesign was an idea, not the intended game. Cinderweave currently follows a simple **Brotato-style arena survival and between-wave build loop**, with the implemented simplified Focus/Rune vocabulary. The 36-Rune, seven-Focus, eight-Weaver arena v2 baseline remains current; this clarification does not replace its executable spell rules. Expedition documents and Stage A code are retained only as historical experiments, not a roadmap or a dependency.

All three arenas use their original illustrated backgrounds with the same following 640 × 360 camera over the 1280 × 720 world. The owner clarified that Drowned Archive and Glass Garden must follow like Crucible Foundry. Character and orbiting Focus artwork matches the other arenas' screen size. The test-layout central damage rectangles, doors, consoles and interior collision are removed. Outer arena bounds and the wave loop remain. Old checkpoints cannot restore retired map fixtures. See [[docs/ARENA_SIMPLIFICATION]] for implementation and verification.


## Arena direction and research — 2026-09-10

**2026-09-11 satchel upgrades:** The owner requested explicit bulk merging and clarified that individual one-tier upgrades must remain available for parallel builds. [[docs/SATCHEL_UPGRADES]] implements both. This supersedes the earlier installed-target-only merge restriction, without introducing automatic merging on purchase.

**2026-09-11 Focus management:** The owner explicitly authorized implementation of the proposed six-equipped/two-reserve system, Forge swaps/sales and keyboard socket removal. [[docs/FOCUS_STORAGE_AND_SALES]] records the result. Resale at 50% is initial implementation tuning; human balance remains unverified. Unrelated questions stay open.

**2026-09-11 Forge direction:** The owner accepted the composition mockups and explicitly authorized implementation, then requested continuation after the usage cutoff. [[docs/FORGE_COMPOSITION_IMPLEMENTATION]] records the completed native layout. This resolves the mockup review gate only; native owner playtesting and unrelated open decisions remain separate.

| ID | Status | Decision / open work |
|---|---|---|
| ARENA-01 | Answered by user | Prioritize the current fixed arena, different environments and bosses; shelve continued expedition redesign. |
| ARENA-02 | Answered by user | Rune complexity: **Deep Noita-style programming and experimentation**. This does not approve every proposed grammar rule. |
| ARENA-03 | Delegated selection implemented | Eight personal rules selected after Focus/Rune integration; see [[docs/ARENA_SPELL_RULES_V2]]. Human preference testing pending. |
| ARENA-04 | Delegated selection implemented | Full-tree upfront costs, scoped groups, bounded events/helpers, separate v2 checkpoint namespace. |
| ARENA-05 | Delegated selection implemented | 36 shared Runes, I-IV numeric damage/support ranks, seven Foci with 6-12 sockets. |
| ARENA-06 | Answered by user; implemented | Basic spells safe; optional high-risk self-damage. Mixed-source safety and explicit Dangerous Field tested. |
| ARENA-07 | Delegated selection implemented | Familiar seven elements and seven useful Focus roles; plain names. Human vocabulary validation pending. |
| ARENA-08 | Explicit user authorization | "Proceed and do all of the recommended work order", then "Continue all of the recommended work order because it got cut off" authorizes the scoped selections and implementation above. These are delegated baseline decisions, not individually authored owner answers or final balance approval. |

[[docs/ARENA_FOUNDATION_IMPLEMENTATION]] records outcomes and remaining human work. These selected arena rules supersede conflicting historical CHAR/FORM details only within the implemented slice. Unrelated open questions remain open.

> [!IMPORTANT]
> The active direction is now the fixed arena with deep Rune programming. `EXP-01` through `EXP-12` preserve delegated answers for the shelved expedition only; they do not restrict arena formulas or content. The delegated arena foundation selections above supersede proposal-only gates within this slice. Historical owner answers remain preserved.

## Expedition v0.1 delegated decisions — 2026-09-09

**Authority:** The user asked Codex to lock the smallest playable expedition version and document the decisions on their behalf, informed by Brotato, Vampire Survivors, and Noita. These are Codex's selected design answers under that explicit delegation, not verbatim personal answers from the user. Every row is **Answered for v0.1**; executable coverage is partial and tracked separately in [[docs/IMPLEMENTATION_MATRIX]]. Exact mechanics, numbers, tests, and rationale live in [[docs/EXPEDITION_PROTOTYPE_V0_1]]; evidence is in [[docs/EXPEDITION_REFERENCE_RESEARCH]].

**Subsequent Stage A implementation — 2026-09-09:** EXP-06 cadence, EXP-07 sector routing, the boss-recovery portion of EXP-05, and the skeleton checkpoint subset of EXP-11 now run and pass dedicated tests. EXP-12 has a fixed authored map and seeded weather order; seeded content sockets and procedural terrain are not built. EXP-09 has a neutral test Weaver and controller menus but only one placeholder weapon. None of this marks the broader build, economy, weather/material or content answers fully implemented.

| ID | Question | Selected answer | Historical scope affected |
|---|---|---|---|
| EXP-01 | Can non-Elemental families have affinities? | Yes, one replacing affinity, half dedicated-Elemental buildup per equivalent base damage; no direct field creation | Formula/weapon affinity questions; no arbitrary trigger expansion |
| EXP-02 | Is rarity found, promoted, or both? | Both; Common/Rare/Epic only; deterministic boss quality; scarce Seals; ranks 1–5 via rank-1 duplicates or paid investment | Rank/rarity/merge/shop rules for the slice |
| EXP-03 | Which three major landmarks? | Upgrade Kiln, Weather Beacon, Sluice Works; once each, 45-second exposed commitments | CORE-08, WORLD-04; Catalyst Wells beyond these templates remain later work |
| EXP-04 | How much should a shelter buy? | Target 80–100 earned Aether; two investments and a small action, with a useful 40-Aether poor-route fallback | Shelter economy; exact budget/examples in contract |
| EXP-05 | What recovery is allowed? | Vitality persists; first two bosses restore 15% max; one 20-Aether/25%-max repair per shelter; no waiting recovery/full refill | Recovery and paused-state behavior |
| EXP-06 | How long is each chapter? | 180 active seconds including 60 severe, 15-second evacuation, 2-second boss intro; boss target 60–90 seconds; ~13–15 active minutes | Legacy twelve-Surge cadence superseded for expeditions |
| EXP-07 | Are branches locked? | Revisit branches within a sector; close previous sector when departing shelter; warn about forfeited opportunities | CORE-09, WORLD-03; ring expansion is outside this slice |
| EXP-08 | Which biomes/weather/interactions? | Grassland/Snowfield; all three seeded Rainstorm/Heatwave/Cold Snap fronts; six bounded reactions, traversable ice | CORE-05/07, WORLD-01/02/05; broader material roster deferred |
| EXP-09 | What is the minimum combat/UX roster? | One neutral test Weaver, four Focus slots/chassis, five enemy roles, three boss kits; controller focus UI; inspectable formulas | CORE-02, CHAR roster, UX-01/02, META-10/11; no final roster or 1.0 UI settlement |
| EXP-10 | How do XP and persistence interact? | Separate XP/Aether as already requested; three capped Insights/front; no XP→currency/Ward conversion or permanent power rewards | CORE-03/04, META-01/12; full meta economy deferred |
| EXP-11 | How does saving work? | Separate versioned expedition namespace; front-start rollback, shelter transaction persistence, no legacy migration; terminal death | META-08, TECH-04; exact-frame replay/cloud recovery remain later work |
| EXP-12 | Must full procedural generation ship first? | No; authored graph plus seeded content sockets first; full CA/WFC only after v0.1 evidence | WORLD-06; retains accepted future multi-stage generation direction |

### Historical expedition scope of remaining questions

The old 35-answered/72-unanswered audit below is a dated historical count, not a current blocker count. Linked legacy entries can remain Unanswered for final production while their v0.1 subset is answered above. Their original text is intentionally preserved. Unlisted narrative, final roster, launch platforms, business model, localization, online features, broad accessibility, and post-launch questions are not resolved by this delegation.

Historical v0.1 uncertainties (not current work) were evidence tasks: route completion cost, income distribution, mandatory healing, family viability, reaction readability, and measured performance. This is retained context only; do not continue the expedition skeleton or its later stages under the current arena direction.

This is the single canonical inbox for unresolved Cinderweave decisions. It combines the original GDD Section 43 questions with every material clarification currently discoverable in the codebase, GDD, status, implementation matrix, production standards, and known limitations.

Answer directly in this file. Images, sketches, audio, spreadsheets, and other supporting files may be placed in `open-questions/attachments/` and embedded with:

```md
![[open-questions/attachments/example.png]]
```

## How to answer

For each entry:

1. Replace `Unanswered` with `Answered`, `Deferred`, or `Use project judgment`.
2. Write the decision beneath **Answer**.
3. Add attachment links beneath **Attachments** when useful.
4. Leave the question and context intact so the reasoning remains auditable.

Short answers are valid. `Use project judgment` explicitly authorizes implementation using the documented goals and current evidence. `Deferred` means the prototype fixture remains temporary and must not be described as final.

## Already accepted—not open

- Love2D 11.5 is the runtime target.
- `projectroot/obsidian` is the dedicated Obsidian vault and source of truth.
- Pixel art is the required final direction for every asset family.
- Asset conversion proceeds piece by piece with the prior fallback retained until verification passes.
- The production rendering target is a 640 × 360 integer-scaled world plus a separate native-resolution information UI.
- The current 1280 × 720 direct-to-native renderer remains authoritative until the target renderer is implemented and verified.
- Routine character movement may use static-sprite deformation, travel-facing, and bottom-center anchors rather than requiring locomotion strips.
- Player identity defaults to cool teal/cyan; hostile danger defaults to warm red-orange and cannot rely on hue alone.
- Open gameplay questions are discussion-gated and cannot be silently resolved by prototype code.

## Immediate decision order

The sections are arranged by likely production impact. The most immediate blockers for the next art family are `CHAR-*`, `ART-*`, and `NAME-*`. The original gameplay gates are `CORE-*`.

## Answer audit and implementation readiness — 2026-08-05

The first answer review found **35 entries marked Answered**: ten `CORE-*`, ten `CHAR-*`, and fifteen `ART-*`. Seventy-two entries remain unanswered, and no supporting files were present under `open-questions/attachments/` at review time.

An Answered status records design authority; it does not mean the current executable already matches the answer. Entries that explicitly say **Use project judgment** authorize the project to choose documented production values without another user decision. Entries that defer work or depend on the final Weaver roster remain blocked even if their status currently says Answered.

### Work authorized without more user input

| Priority | Work package | Answer authority | Implementation response |
|---|---|---|---|
| P0 | Pixel renderer migration | `ART-11`, `ART-13`, `ART-14` | Render the world at 640 × 360 with nearest-filtered integer scaling, fixed 16:9 framing, centered letterbox/pillarbox, correct input remapping, and a separate native-resolution text and information layer. |
| P0 | Pixel-ready UI foundation | `ART-11`, `ART-12` | Build reusable nine-slice panels, buttons, tabs, slots, bars, tooltips, selection states, disabled states, and input states. Keep text native-resolution and smooth until dedicated bitmap typography is authored. |
| P0 | Weaver sprite runtime | `CHAR-02` through `CHAR-05` | Support 96 × 96 source cells, bottom-center anchors, 52–64 px occupied height, shared gameplay collision, horizontal travel-facing, and idle, walk, hurt, death, victory, and selection states. Final integration still requires supplied sprite sheets. |
| P1 | Pixel production rules | `ART-02`, `ART-03`, `ART-05`, `ART-06`, `ART-10` | Finalize the palette, material ramps, outline rules, animation budgets, atlas naming, import validation, and gameplay-versus-portrait fallback rules using project judgment. |
| P1 | Focus combat LOD | Accepted production standard | Add runtime support for manually authored 32 × 32 combat Foci while retaining the current 64 × 64 masters for Forge, Codex, and fallback presentation. |
| P1 | Pixel VFX framework | `ART-09`, `ART-10` | Support pixel-effect animation, restrained shader lighting, density budgets, and effect accessibility without making smooth procedural geometry the primary art. Final effect sheets remain asset-dependent. |
| P1 | One-arena vertical slice | `ART-01`, `ART-07`, `ART-08`, `CORE-09` | Use Crucible Foundry as the first playable pixel arena and prove modular expansion, floor materials, animated perimeter dressing, collision, and dense-combat readability before converting other arenas. |
| P1 | Combat and HUD clarity | `CORE-01`, `CORE-03`, `CORE-05`, `CORE-06` | Add the aim-override setting and state feedback, separate Insight XP from Forge Aether, keep frozen Water/Brine as non-colliding slow fields, and expose each Focus's base Overload consequence separately from Rune modifiers. |
| P2 | Delegated balance decisions | `CORE-02`, `CORE-04`, `CORE-07`, `CORE-10` | Select and document production values for Focus capacity, end-Surge conversion, player reaction damage, and Masterwork clue visibility, then verify them through playtesting. |

### Answered entries that are not fully resolved

| Entry | Remaining dependency or ambiguity |
|---|---|
| `CHAR-01` | The answer establishes the desired diversity and specialization, but not final names, titles, pronouns, roster count, Element roster, or individual specialty table. |
| `CHAR-06`, `CHAR-07`, `CHAR-08` | Weaver rules, starting loadouts, onboarding order, and unlock challenges explicitly wait for the final roster identity. |
| `CORE-08` | Catalyst Wells are approved conceptually, but activation, reward/harm tables, cadence, telegraphing, and persistence remain unspecified. A prototype may use project judgment; final balance is not yet defined. |
| `CORE-09` | Shattering expansion walls are accepted. Exact Surge boundaries remain provisional; retaining the current post-Surge 4 and 8 expansion events is the least disruptive temporary rule. |
| `ART-12` | The nine-slice/component system is actionable, but final authored UI textures require art files. |
| `CHAR-09`, `ART-15` | Explicitly deferred. |
| `CHAR-10` | The temporary decision is to retain no voice content, so no new production work is required. |

The unanswered `UX-01` through `UX-08` entries still gate major structural UX decisions such as controller-only Forge navigation, HUD density, tooltip verbosity modes, glossary structure, remapping, localization, accessibility breadth, and destructive-action confirmations. Visual consistency, native-resolution legibility, nine-slice infrastructure, exact existing explanations, and the explicit aim setting may proceed without resolving those broader choices.

### Recommended piece-by-piece conversion order

1. Complete the 640 × 360 world/native-resolution UI renderer boundary.
2. Build the Weaver atlas, anchor, facing, and authored-state pipeline.
3. Integrate the base Weaver and then all roster variants as their art arrives.
4. Add manually authored 32 × 32 Focus combat LODs.
5. Convert Crucible Foundry, its modular floor/wall tiles, materials, and common VFX as one vertical slice.
6. Convert the Foundry routine enemies, specialists, and boss.
7. Replace UI panels, controls, slots, bars, cursors, and icons with final nine-slice pixel assets.
8. Reuse the verified pipeline for the remaining arenas and content families.

### Crucible Foundry modular clarification — 2026-08-05

- Crucible Foundry is the first pixel-arena vertical slice and the temporary single playable arena while arena production is proven.
- The current pseudo-isometric single-image plate is a transitional fallback, not the target.
- The production arena uses a true top-down modular tileset. It is larger than the 640 × 360 viewport and assembled inside fixed gameplay dimensions from floor, wall, trim, threshold, machinery, and transition modules.
- Arena expansion reveals prebuilt modular sectors. The enclosing wall shell breaks apart at expansion events, exposes thresholds, and reconnects the walkable floor without changing camera perspective or tile scale.
- Architectural animation and cosmetic combat response may exist around the perimeter. Gameplay materials and reactions remain floor-bound so wall simulation does not multiply production scope.
- The concept-art prompt and modular deliverable specification are recorded in [[assets/mockups/PROMPTS#4. Crucible Foundry modular top-down pixel concept and tileset]].

---

# 1. Core gameplay gates

These ten questions originated in GDD Section 43. Current executable values are fixtures, not decisions.

## CORE-01 — Optional aim bias

- **Status:** Answered
- **Question:** Should optional mouse/right-stick aim bias remain, or should combat communicate that movement is the only direct control?
- **Current fixture:** Mouse/right-stick bias influences compatible automatic targeting, but all Foci still cast automatically.
- **Clarify:** Keep as-is, remove it, strengthen it toward twin-stick control, or restrict it to selected Foci/modes?
- **Answer: There should be mouse/right stick aim feature to be toggled in settings, it wont replace the automatic targeting but using mouse/right stick overrides the auto aim, and if the override becomes idle it falls back to auto aim**
- **Attachments:**

## CORE-02 — Maximum simultaneous Foci

- **Status:** Answered
- **Question:** Is six the correct maximum once formulas commonly contain five sockets and every Focus has independent Mana, Heat, targeting, and effects?
- **Current fixture:** Six simultaneous Foci.
- **Clarify:** Final maximum; whether empty slots appear from run start; whether some Weavers may exceed or reduce the cap.
- **Answer: Use project judgment**
- **Attachments:**

## CORE-03 — Dual-purpose Aether

- **Status:** Answered
- **Question:** Should one pickup continue granting both Insight experience and spendable Forge Aether, or should progression and currency be separated?
- **Current fixture:** Every pickup adds its unmodified value to the bank and a Weaver-adjusted value to Insight XP.
- **Clarify:** Keep dual-purpose, split into two resources, or make conversion conditional.
- **Answer: Experience and Forge Aether should be separate, this affects the feature of converting experience to shield as regen, so both should be separated.**
- **Attachments:**

## CORE-04 — Uncollected Aether conversion

- **Status:** Answered
- **Question:** How much uncollected Aether should convert at the end of a Surge without making movement and collection routes irrelevant?
- **Current fixture:** 40%; Temper 3 caps it at 25%.
- **Clarify:** Final percentage, difficulty interaction, and whether nearby/unreachable pickups receive different treatment.
- **Answer: Use project judgment**
- **Attachments:**

## CORE-05 — Temporary ice geometry

- **Status:** Answered
- **Question:** Should frozen Water/Brine create true temporary collision or remain a visible slowing/shatterable field at horde density?
- **Current fixture:** Ice is visible, slows movement, and can be shattered; it does not provide production-complete navigation geometry.
- **Clarify:** Player collision, enemy collision, pathfinding rules, duration, and escape safeguards.
- **Answer: Water/Brine should only create visible slowing field**
- **Attachments:**

## CORE-06 — Ownership of Overload behavior

- **Status:** answered
- **Question:** Must the Focus identity always define the base Overload consequence, or may Runes replace it instead of only listening through `On Overload`?
- **Current fixture:** Focus-defined effect; Runes may react with `On Overload`.
- **Clarify:** Replace, augment, suppress, or never override the Focus effect.
- **Answer: Each focus should have its own base overload consequence that gets modified by runes, not that the actual overload consequence can be changed by runes **
- **Attachments:**

## CORE-07 — Player reaction damage

**2026-09-10 superseding direction:** The user selected basic spells safe with optional high-risk self-damage (`ARENA-06`). The historical 20%/45% values below remain executable fixtures, not the target for ordinary player spells. See [[docs/FOCUS_RUNE_FOUNDATION_RESEARCH]].

- **Status:** answered
- **Question:** What player-owned reaction damage preserves consequence without producing unfair-feeling self-deaths?
- **Current fixture:** General player reaction damage is 20%; Kest receives 45%.
- **Clarify:** Final percentages, grace time, immunity windows, Ward interaction, and lethal/nonlethal policy.
- **Answer: Use project judgment**
- **Attachments:**

## CORE-08 — Catalyst Wells

- **Status:** answered
- **Question:** Do Catalyst Wells improve movement variety enough to justify another arena objective, or do they distract from material routing?
- **Current fixture:** Documented but not implemented.
- **Clarify:** Keep/remove, activation method, reward, spawn cadence, risk, and map prominence.
- **Answer: Yes, this helps prevent camping for the player, and gives risk and reward aspect as claiming catalyst wells will be either beneficial or will harm the player's run**
- **Attachments:**

## CORE-09 — Arena expansion cadence

- **Status:** answered
- **Question:** Should arenas open in large readable stages or change through smaller topology events every Surge?
- **Current fixture:** Rings expand after Surges 4 and 8; GDD wording also refers to Surges 5 and 9 from the player's perspective.
- **Clarify:** Exact Surge boundaries, presentation, enemy-spawn behavior during expansion, and whether every arena follows the same cadence.
- **Answer: Yes, I was thinking of making it walls, and as the arena expands the previous walls of the smaller arena shatters so the arena expands**
- **Follow-up (2026-08-05):** Build the enclosing walls from top-down modular tiles. Expansion shatters the current wall shell and reveals additional prebuilt tile sectors and connecting thresholds. Retain the current post-Surge 4 and 8 events as a provisional cadence until timing is separately finalized.
- **Attachments:**

## CORE-10 — Masterwork clue transparency

- **Status:** answered
- **Question:** How much of each Masterwork recipe and proof requirement should be shown before discovery loses its appeal?
- **Current fixture:** Codex supports proof-based reveal, but reveal pacing and exact clue count are unfinished.
- **Clarify:** Hidden, silhouette, partial ingredients, full recipe after first proof, community discovery, or accessibility option.
- **Answer: Use project judgment**
- **Attachments:**

---

# 2. Weaver roster, identity, and narrative

## CHAR-01 — Final Weaver names, titles, and pronouns

- **Status:** answered
- **Question:** Are the eight names and occupational titles final, and what pronouns or presentation should official copy use?
- **Current fixture:** Faces are hidden and runtime copy avoids pronouns where possible.
- **Answer in the table:**

| Current name | Current title | Keep? | Replacement | Pronouns/presentation | Notes |
|---|---|---|---|---|---|
| Mara | Field Apprentice |  |  |  |  |
| Ivo | Bellwright |  |  |  |  |
| Sen | Brine Conductor |  |  |  |  |
| Orra | Cinderskin |  |  |  |  |
| Pell | Salvage Clerk |  |  |  |  |
| Vey | Glass Saint |  |  |  |  |
| Kest | Hazardist |  |  |  |  |
| Nera | Rime Cartographer |  |  |  |  |

- **Answer: The weaver roster should be diverse and distinct, each weaver should hint on preferred speciality that is based on each foci and effect combination. like mara is a needle + element specialist. This would mean that the number of elements and what not should be established**
- **Attachments:**

## CHAR-02 — Canonical silhouettes and props

- **Status:** answered
- **Question:** Which parts of each current painted design are mandatory in the pixel conversion, and which may be redesigned?
- **Current fixture:** Mara—beaked survey mask; Ivo—bell helmet/shield; Sen—brine pressure suit; Orra—cracked furnace shell; Pell—goggles/ledger/satchel; Vey—crystal armor/shield; Kest—caged hazard helmet/canister; Nera—wide compass hat/map.
- **Clarify:** Locked mask, prop, dominant material, body shape, and accent for each Weaver.
- **Answer Every weaver and assets will be converted into pixel art, and all weavers will be redesigned to have a streamlined art, there will be a base weaver that i will build upon and modify to fit each redesigned weaver:**
- **Attachments:**

## CHAR-03 — Face visibility and human features

- **Status:** answered
- **Question:** Must every Weaver remain fully masked, or may portraits, damage states, memories, or alternate skins expose faces or skin?
- **Current fixture:** Every runtime face is concealed.
- **Clarify:** Face policy, visible hands, species/human status, and whether anonymity is part of the narrative.
- **Answer: All weavers should be masked.**
- **Attachments:**

## CHAR-04 — Weaver animation scope

- **Status:** answered
- **Question:** Beyond flip and quantized squash/stretch, which authored Weaver states are required?
- **Current fixture:** One static painted sprite per Weaver; code supplies idle, movement, lean, and hit compression.
- **Clarify:** Separate idle frame, walk frames, hurt, Ward break, death, victory, selection pose, unique passive trigger, cast gesture, or none.
- **Answer: The important weaver states for now are; idle, walk, hurt, death, victory, selection pose**
- **Attachments:**

## CHAR-05 — Weaver scale variation

- **Status:** answered
- **Question:** Should all Weavers share nearly identical gameplay height, or may heavy/fragile identities differ substantially inside the 96 × 96 cells?
- **Current target:** Typical occupied height 52–64 pixels with exceptional width for hats, shields, and gauntlets.
- **Clarify:** Maximum acceptable variation and whether collision remains identical regardless of art size.
- **Answer: Weavers will have varying gameplay height, but the difference will not be massive since weaver heights will just be between 52 to 64px**
- **Attachments:**

## CHAR-06 — Final Weaver rules

- **Status:** answered
- **Question:** Should each Weaver receive the full authored GDD identity, retain the simpler executable identity, or be redesigned individually?
- **Current gap table:**

| Weaver | Executable identity | Authored but incomplete identity | Decision |
|---|---|---|---|
| Mara | Seek Needle; all damage −12% | +1 socket on first three acquired Foci |  |
| Ivo | 40 starting Ward; Pilgrim Bell gives area/push | Pulse Area from current Ward; slower casts at zero Ward |  |
| Sen | Brine Needle; reactions +25% | Extra Wet-chain jump; fire penalty; shock adds Heat |  |
| Orra | Own-fire immunity; Water/Brine slow | Largely aligned |  |
| Pell | Repeat Needle; Insight XP −20% | First locked Forge card discount |  |
| Vey | 65 Vitality/65 Ward; stronger Ward restoration | Excess Ward to Precision/Force; reduced healing |  |
| Kest | Overload grants 4 Aether; reaction self-damage 45% | Functional +20% Power for 3 seconds |  |
| Nera | Frost Mortar; movement −8% | Frozen map information, longer ice, reduced Oil offers |  |

- **Answer: This will be discussed after the final weaver roster identity is established since each weaver will have distinct identity and will be the basis for the attributes, modifiers, etc. of each weaver for a diverse gameplay**
- **Attachments:**

## CHAR-07 — Starting loadouts and onboarding order

- **Status:** answered
- **Question:** Are all current starting Focus/formula combinations final, and which Weavers are available on first launch?
- **Current fixture:** Mara is the intended first-run Weaver; eight are selectable in the prototype.
- **Clarify:** Starting unlocks, tutorial Weaver, locked-card presentation, and whether any starter formula should change for clarity or balance.
- **Answer: All starting focus/formula combination is not final as it still needs the final weaver roster identity for balancing**
- **Attachments:**

## CHAR-08 — Unlock challenges

- **Status:** answered
- **Question:** What exact visible challenge unlocks each Weaver?
- **Current design:** First three through ordinary milestones, next three through reaction/Masterwork challenges, final two through unusual risk.
- **Clarify:** Exact conditions, retroactive progress, Test Chamber eligibility, assist eligibility, and hidden-versus-visible progress.
- **Answer: Again this will be discussed further after the final weaver roster is established**
- **Attachments:**

## CHAR-09 — Narrative depth and recovered memories

- **Status:** answered
- **Question:** How much narrative should each Weaver receive beyond title, mask, posture, field notes, and short recovered memories?
- **Current target:** Minimal narrative with a 1.0 target of 36 Recovered Memories.
- **Clarify:** Biography length, relationships, dialogue, narrator, memory format, and whether lore can affect unlocks.
- **Answer: This will be deferred as the main focus is on gameplay, art, and balancing**
- **Attachments:**

## CHAR-10 — Voice and vocal identity

- **Status:** answered
- **Question:** Are Weavers silent, limited to nonverbal exertion/mechanical cues, or fully/partially voiced?
- **Current fixture:** No voice content.
- **Answer: This will be deferred, for now they will have no voice content**
- **Attachments:**

---

# 3. Pixel-art production and visual direction

## ART-01 — Authority of generated style references

- **Status:** answered
- **Question:** How strictly should the whole-game and three arena reference images be followed?
- **Current fixture:** They establish palette, density, scale, quiet-center composition, and biome hierarchy but are documented as directional rather than literal assets.
- **Clarify:** Strict target, loose mood reference, or reference per specific element.
- **Answer: The current three arenas is subjected to redesign and balancing after the final weaver roster identity is established, for now it should be reduced to 1 arena playable**
- **Follow-up (2026-08-05):** Crucible Foundry is the first arena vertical slice and temporary single playable arena. Existing arena images remain loose mood and hierarchy references; they are not literal production plates or tilemaps.
- **Attachments:**

## ART-02 — Final shared palette

- **Status:** answered
- **Question:** Should Cinderweave use one fixed indexed master palette, family-specific limited palettes, or flexible RGB ramps under shared color rules?
- **Current standard:** Approximately 10–16 colors per Weaver, fewer for routine enemies, with shared soot/brass/teal/danger language.
- **Clarify:** Exact palette file or swatches, maximum colors, permitted transparency, and whether lighting may introduce colors outside the base palette.
- **Answer: Follow whatever is industry standard and appropriate for this game, reference and inspiration should be taken from noita and vampire survivors with heavily leaning towards noita as the environmental interaction is based on theirs**
- **Attachments:**

## ART-03 — Outline and shadow language

- **Status:** answered
- **Question:** Should all subjects use a uniform one-pixel near-black outline, selective outlines, material-colored outlines, or a mixture?
- **Current standard:** Shared near-black one-pixel outline with selective two-pixel shadow-side mass.
- **Clarify:** Contact shadow style, ambient occlusion, outline breaks, and outline response to bright effects.
- **Answer: Use project judgment, and again based on industry standard and appropriate for this game, reference and inspiration should be taken from noita and vampire survivors with heavily leaning towards noita as the environmental interaction is based on theirs**
- **Attachments:**

## ART-04 — Conversion order after Weavers

- **Status:** answered
- **Question:** Which asset family follows the Weaver conversion?
- **Candidates:** Routine enemies; specialists/bosses; environments; materials/VFX; workshop/UI; Focus combat LOD.
- **Clarify:** Preferred order and whether a full arena vertical slice should be completed before converting every character family.
- **Answer: Everything, starting on the weaver, foci, environment, all enemies, etc.**
- **Attachments:**

## ART-05 — Asset-authoring workflow

- **Status:** answered
- **Question:** Will final pixel assets be drawn manually by you, generated then manually cleaned, generated by Codex from approved references, or use a mixed workflow?
- **Clarify:** Source editor, layered source-file format, who owns cleanup, naming convention, and whether Codex may normalize/repack supplied art automatically.
- **Answer: Itll be a mixed workflow but itll be mostly drawn manually by me based on a generated art of pixellab which is an extension of aesprite thats ai powered**
- **Attachments:**

## ART-06 — Separate gameplay and portrait art

- **Status:** answered
- **Question:** Should Weavers, enemies, Foci, and bosses use the same pixel sprite everywhere, or receive separate larger portraits for setup, Codex, Forge, and result screens?
- **Current fixture:** Painted atlas cells are reused across several surfaces; Focus 64 px masters are reused in orbit and UI.
- **Clarify:** Which families need portraits and their target sizes/poses.
- **Answer: they will have dedicated pixel sprites on places necessary like codex, forge, and result screens, but on some parts itll just be resized or cropped from the original gameplay sprite**
- **Attachments:**

## ART-07 — Environment construction method

- **Status:** answered
- **Question:** Should each arena be one authored 640 × 360 pixel plate, a tilemap assembled from 16/32 px modules, or a hybrid plate with modular animated props?
- **Current fixture:** One static illustrated plate per arena plus code-driven ambience and material overlays.
- **Clarify:** Reusability, variants, collision authoring, parallax, and source-layer requirements.
- **Answer:The arena should be bigger than the internal res of 640x360 so im thinking of making it a hybrid plate with modular animated props so each run will have some variation but will still have a fixed gameplay arena dimensions to follow.**
- **Follow-up (2026-08-05, superseding the single-plate portion):** Use a true top-down modular tileset rather than a pseudo-isometric single-image or hybrid base plate. Assemble a fixed-dimension world larger than the 640 × 360 viewport from reusable floor, wall, trim, threshold, machinery, and transition modules. Expansion reveals additional modular sectors without changing projection or scale.
- **Attachments:** [[assets/mockups/PROMPTS#4. Crucible Foundry modular top-down pixel concept and tileset]]

## ART-08 — Animated and destructible set dressing

- **Status:** answered
- **Question:** How much of the arena perimeter should animate or react to combat?
- **Candidates:** Ambient loops only; destructible props; material-leaking machinery; boss phase damage; cosmetic debris.
- **Clarify:** Gameplay relevance, persistence during a run, and performance budget.
- **Answer: Use project judgment, but i was thinking of making the whole arena perimeter animate and react to combat but the gameplay react like the elements that affect gameplay should only be on floor to save time since adding wall interaction or other interaction would need more time.**
- **Follow-up (2026-08-05):** Wall modules may have ambient loops, shatter frames, debris, vents, pistons, and cosmetic hit reactions. Only floor modules, deposits, and placed machinery participate in material simulation unless a future question explicitly expands wall gameplay.
- **Attachments:**

## ART-09 — Pixel VFX versus modern smooth effects

- **Status:** answered
- **Question:** Should attacks and reactions be strictly low-resolution pixel animation, or may lighting, additive bloom, continuous rotation, trails, and distortion render at higher resolution over pixel sprites?
- **Current standard:** Pixel sources with expressive whole-sprite transforms and restrained additive light are allowed; no shader-driven bloom or distortion is implemented.
- **Clarify:** Allowed exceptions and the desired Noita-versus-Vampire-Survivors balance.
- **Answer: Adding shader driven lighting and effects will be added to elevate the experience and as to not rely on pure pixel sprites. But this is also subject to Use of project judgment**
- **Attachments:**

## ART-10 — VFX animation budget

- **Status:** answered
- **Question:** What standard frame counts and playback rates should casts, impacts, statuses, reactions, fields, auras, deaths, and boss attacks use?
- **Current fixture:** Focus casts use six frames; most other effects are static cells plus code animation.
- **Clarify:** Default frame counts, frames per second, loop rules, and whether animation strips or packed atlases are preferred.
- **Answer: I have no idea on things like these so Use project judgment and whatever is industry standard and used by noita and vampire survivors and use it as reference or inspiration**
- **Attachments:**

## ART-11 — UI typography

- **Status:** answered
- **Question:** Should gameplay and menu text use a true bitmap pixel font, the current smooth density-aware font, or a hybrid by text size?
- **Accepted constraint:** Information UI remains native-resolution and must not become coarse at full-window sizes.
- **Clarify:** Heading/body/number fonts, minimum size, lowercase support, localization glyph coverage, and whether text shadows/outlines are permitted.
- **Answer: texts should always use native resolution for now, but if i have the time to make true pixel art texts then itll be updated.**
- **Attachments:**

## ART-12 — Pixel UI surface scope

- **Status:** answered
- **Question:** Which UI components require authored pixel textures versus clean procedural drawing?
- **Candidates:** Panels, buttons, bars, tabs, tooltips, Rune slots, cursor, scrollbar, checkbox, icons, portraits, backgrounds.
- **Current exception:** Procedural Rune grammar symbols may remain for exact communication.
- **Answer: All UI components will have authored pixel textures and nine slices.**
- **Attachments:**

## ART-13 — Odd-resolution presentation

- **Status:** answered
- **Question:** At window sizes that are not exact integer multiples of 640 × 360, must the world always letterbox at the largest lower integer, or may players enable a fractional-fit mode?
- **Current standard:** Integer scaling and centered letterbox/pillarbox are the production default; fallback behavior is not implemented.
- **Clarify:** Minimum window size, fractional accessibility option, and decorative versus black bars.
- **Answer: it should always letterbox at the largest lower interger, window size fractional fit should not be implemented as it will ruin the whole game's art and design**
- **Attachments:**

## ART-14 — Ultrawide behavior

- **Status:** answered
- **Question:** Should ultrawide displays retain a fixed 16:9 tactical viewport, show noninteractive decorative sides, or reveal additional world space?
- **Current standard:** Fixed 16:9 is assumed to protect balance.
- **Answer: Fixed 16:9 for now**
- **Attachments:**

## ART-15 — Color-blind and reduced-effects visual patterns

- **Status:** answered
- **Question:** Which non-color patterns identify Water, Brine, Acid, Oil, Resin, Fire, Ice, Steam, Metal, player ownership, elite status, and hostile warnings?
- **Current fixture:** Color and some silhouette differences exist; a full pattern toggle is not implemented.
- **Clarify:** Always-on patterns versus accessibility toggle, outline controls, and reduced-flash variants.
- **Answer: Defer this**
- **Attachments:**

---

# 4. Names, terminology, and tone

## NAME-01 — Game title and tagline

- **Status:** Unanswered
- **Question:** Are **Cinderweave** and **Program the storm. Survive the fallout.** final public-facing names?
- **Clarify:** Capitalization, subtitle, logo text, and store-page title.
- **Answer:**
- **Attachments:**

## NAME-02 — Core vocabulary

- **Status:** Unanswered
- **Question:** Are `Weaver`, `Focus/Foci`, `Rune`, `Formula`, `Forge`, and `Salvage Market` the final terms?
- **Context:** Earlier playtests found the Forge and socket language difficult; current UI uses Attack/Effect/Modifier/Trigger/Support to explain execution.
- **Clarify:** Terms to keep, replace, or show with a simpler alias.
- **Answer:**
- **Attachments:**

## NAME-03 — Resource and stat vocabulary

- **Status:** Unanswered
- **Question:** Which names are final for Vitality, Ward, Mana, Heat/Strain, Power, Haste, Reach, Area, Duration, Force, Precision, Fortune, Magnet, Alchemy, Armor, Evasion, Stability, Aether, Insight, Seals, Temper, Contracts, Blueprints, Principles, and Masterworks?
- **Known inconsistency:** Internal code often uses `strain` while player-facing copy says `Heat`.
- **Clarify:** Final display term, allowed synonyms, and words that require a permanent tooltip.
- **Answer:**
- **Attachments:**

## NAME-04 — Focus names

- **Status:** Unanswered
- **Question:** Are all ten Focus names understandable and final?

| Current name | Keep? | Replacement/short display name | Notes |
|---|---|---|---|
| Surveyor Lens |  |  |  |
| Crucible Coil |  |  |  |
| Pilgrim Bell |  |  |  |
| Needle Engine |  |  |  |
| Mortar Reliquary |  |  |  |
| Mirror Spindle |  |  |  |
| Graven Shield |  |  |  |
| Maw Lantern |  |  |  |
| Volatile Orrery |  |  |  |
| Rooted Choir |  |  |  |

- **Answer:**
- **Attachments:**

## NAME-05 — Rune naming standard

- **Status:** Unanswered
- **Question:** Should all Rune names prioritize immediate mechanical meaning, occult flavor, or a consistent two-part pattern?
- **Current examples:** Needle, Pulse, Mortar, Ember, Brine, Split, Seek, Repeat, If Wet, On Hit, Ward, Repel.
- **Clarify:** Maximum name length, Trigger phrasing, rank notation, and whether any of the current 33 should be renamed before expanding toward 72.
- **Answer:**
- **Attachments:**

## NAME-06 — Enemy and specialist names

- **Status:** Unanswered
- **Question:** Are the current enemy names final and sufficiently descriptive?
- **Routine roster:** Ashling, Brass Mite, Wickrunner, Silt Bearer, Rivet Guard, Bell Husk, Acid Scribe, Rime Crawler, Dust Moth, Steam Wraith, Glass Hound, Ledger Thief.
- **Specialists:** Grounded Bailiff, Cinder Leech, Thaw Priest, Null Beetle, Vapor Judge.
- **Clarify:** Replacements, naming grammar for future enemies, and whether tactical role appears beside the proper name.
- **Answer:**
- **Attachments:**

## NAME-07 — Arena and boss names

- **Status:** Unanswered
- **Question:** Are Crucible Foundry/Kilnheart, Drowned Archive/Tidemaw, and Glass Garden/The Glass Choir final pairings and names?
- **Clarify:** Definite articles, subtitles, Guardian/mini-boss naming, and whether arena names should be more literal.
- **Answer:**
- **Attachments:**

## NAME-08 — Tone and description density

- **Status:** Unanswered
- **Question:** How much occult-industrial flavor may remain in descriptions before it interferes with clarity?
- **Current direction:** Names may be flavorful, but tooltips should state exact executable outcomes in plain language and avoid chassis/compiler jargon.
- **Clarify:** Preferred tooltip pattern, maximum lines, acceptable lore line, and whether advanced details should require an inspect key.
- **Answer:**
- **Attachments:**

---

# 5. Foci, Runes, formulas, and Masterworks

## FORM-01 — Final Focus roster and passive identities

- **Status:** Unanswered
- **Question:** Are all ten current Foci final for 1.0, and are their current passive roles the intended production identities?
- **Current roles:** Ranged, Reactions, Area Control, Rapid Fire, Triggered Blasts, Triggers, Defense, Field Control, Overload, Familiars.
- **Clarify:** Any removal/replacement, role overlap, passive redesign, capacity changes, or targeting changes.
- **Answer:**
- **Attachments:**

## FORM-02 — Multiple independent Trigger branches

- **Status:** Unanswered
- **Question:** Must a production Formula support multiple independent Trigger branches inside one Focus?
- **Current fixture:** One main action with a bounded triggered payload; ordering supports explicit nested-looking sequences but not a general arbitrary spell graph.
- **Clarify:** Maximum branches, nesting depth, UI representation, and whether 1.0 needs this complexity.
- **Answer:**
- **Attachments:**

## FORM-03 — Invalid Formula handling

- **Status:** Unanswered
- **Question:** Should the Forge prevent invalid placement, allow it with an error, or offer automatic repair suggestions?
- **Current fixture:** Legal-socket highlighting, next-socket guidance, parser errors, and previews exist.
- **Clarify:** Drag rejection, temporary invalid states, auto-ordering policy, and controller behavior.
- **Answer:**
- **Attachments:**

## FORM-04 — Rune rank ceiling and fusion pace

- **Status:** Unanswered
- **Question:** What is the final maximum Rune rank, and how quickly should same-rank fusion reach it during a standard run?
- **Current fixture:** Installed and Satchel Runes of the same identity/rank can merge manually; production economy is not fully balanced.
- **Clarify:** Rank cap, stat scaling, visual changes, partial progress, and whether Masterwork transformation consumes ranks.
- **Answer:**
- **Attachments:**

## FORM-05 — Rune breadth and distribution

- **Status:** Unanswered
- **Question:** Is the GDD target of 72 Runes final, and how should they be distributed across Attack, Effect, Modifier, Trigger, and Support?
- **Current executable:** 33 Runes.
- **Clarify:** Target counts by class, rarity, element, unlock pool, and whether every Effect needs equal standalone viability.
- **Answer:**
- **Attachments:**

## FORM-06 — Targeting control and visibility

- **Status:** Unanswered
- **Question:** How much can players configure each Focus's targeting behavior?
- **Current fixture:** Focus identity owns a targeting rule such as nearest, cluster, self, material, or aim-biased.
- **Clarify:** Targeting Runes, per-Focus priority UI, enemy-type filters, manual aim interaction, and whether targeting consumes sockets.
- **Answer:**
- **Attachments:**

## FORM-07 — Final Overload identity per Focus

- **Status:** Unanswered
- **Question:** What exact Overload effect belongs to each of the ten Foci?
- **Current fixture:** Shield restores Ward, Coil creates Storm, Orrery creates Fire, and several others share a generic Force response.
- **Clarify:** Unique effect, warning art, downtime, Heat reset, self-risk, and interaction with `On Overload` for every Focus.
- **Answer:**
- **Attachments:**

## FORM-08 — Masterwork scope and permanence

- **Status:** Unanswered
- **Question:** Is the target of 24 Masterworks final, and must each have a persistent unique behavior rather than only stronger numbers?
- **Current executable:** Five representative recipes with simplified transformations.
- **Clarify:** Recipe ingredients, proof requirements, Seal cost, permanence, exclusivity, and whether a Focus can hold more than one Masterwork.
- **Answer:**
- **Attachments:**

## FORM-09 — Familiar archetype

- **Status:** Unanswered
- **Question:** What should Familiars physically be and how autonomous should they become?
- **Current fixture:** Familiar exists as an attack form and Rooted Choir extends duration; production visuals and behavior breadth are incomplete.
- **Clarify:** Creature versus construct, collision, targeting, lifetime, count cap, vulnerability, and Rune interactions.
- **Answer:**
- **Attachments:**

## FORM-10 — Principles

- **Status:** Unanswered
- **Question:** What are Principles in player-facing terms, and how strongly may they alter general run rules?
- **Current executable:** Six representative Principles; GDD target is 24.
- **Clarify:** Acquisition source, rarity, stacking, replacement, whether they consume a choice, naming style, visibility in formulas, and final count.
- **Answer:**
- **Attachments:**

## FORM-11 — Blueprints

- **Status:** Unanswered
- **Question:** What exact promise does selecting a Blueprint before a run make?
- **Current fixture:** Setup exposes a Blueprint that biases or grants element-related opportunities, but the complete production system is not authored.
- **Clarify:** Guaranteed Rune, weighted offers, recipe guidance, starting inventory, unlock method, charges, and whether Blueprints are consumed.
- **Answer:**
- **Attachments:**

## FORM-12 — Salvage Market economy

- **Status:** Unanswered
- **Question:** What are the final offer, rarity, pricing, reroll, lock, pity, discount, and sale rules for the Salvage Market?
- **Current fixture:** Four offers, visible prices, locks, rerolls, Blueprint influence, Focus/Rune purchases, installed-match guidance, and 50%-base-value Satchel Rune sales.
- **Clarify:** Final prices, inflation, free rerolls, duplicate protection, shop-offer salvage, Focus frequency, and whether the existing 50% sale value is final.
- **Answer:**
- **Attachments:**

---

# 6. Combat, balance, enemies, and bosses

## BAL-01 — Standard run duration and Surge schedule

- **Status:** Unanswered
- **Question:** Is the 20–24 minute, 12-Surge standard run still the final target?
- **Clarify:** Surge duration curve, Forge time expectations, boss Surge positions, and whether pause/choice time counts.
- **Answer:**
- **Attachments:**

## BAL-02 — Desired power-fantasy curve

- **Status:** Unanswered
- **Question:** How dominant should a successful build become in late Surges?
- **Context:** Earlier playtests found Storm/Water disproportionately viable and other elements too weak; recent code raises non-Storm baselines but needs human testing.
- **Clarify:** Whether late game should become near-automatic spectacle, retain constant positioning pressure, or alternate power and counter waves.
- **Answer:**
- **Attachments:**

## BAL-03 — Player baseline and stat caps

- **Status:** Unanswered
- **Question:** Are 100 Vitality, 20 Ward, current movement speed, and the planned soft caps final baselines?
- **Clarify:** Armor formula, Evasion cap, Haste/Area/Reach caps, healing availability, Ward recovery, and minimum/maximum movement speed.
- **Answer:**
- **Attachments:**

## BAL-04 — Projectile range and population budgets

- **Status:** Unanswered
- **Question:** Are the current player/enemy projectile ranges and hard caps production targets or temporary safety limits?
- **Current fixture:** Player projectile range capped at 760, player projectiles at 720, enemy ranges around 300–460, enemy projectiles at 150.
- **Clarify:** Desired typical range by Attack, offscreen policy, fade/expire behavior, and cap degradation strategy.
- **Answer:**
- **Attachments:**

## BAL-05 — Enemy density target

- **Status:** Unanswered
- **Question:** Should production target the GDD's 650 visible routine enemies, the prototype's lower active cap, or a visually equivalent pressure system?
- **Current fixture:** Explicit 420-enemy cap with director-controlled cadence.
- **Clarify:** Target hardware, visual density, collision behavior, and whether distant pressure may batch or simplify.
- **Answer:**
- **Attachments:**

## BAL-06 — Specialist counter severity

- **Status:** Unanswered
- **Question:** How strongly may specialists counter a successful build without becoming hard immunities?
- **Current fixture:** Five representative specialists; eight are targeted for 1.0.
- **Clarify:** Maximum resistance, adaptation timing, spawn frequency, required counterplay, and telegraph duration.
- **Answer:**
- **Attachments:**

## BAL-07 — Boss structure and phase authorship

- **Status:** Unanswered
- **Question:** What complete attack identity and phase structure should Kilnheart, Tidemaw, and The Glass Choir have?
- **Current fixture:** Distinct arena/material identity over shared prototype slam, beam, charge, and phase primitives.
- **Clarify:** Phase count, health thresholds, adds, arena transformation, enrage, guaranteed rewards, and expected fight duration.
- **Answer:**
- **Attachments:**

## BAL-08 — Death, recovery, and run rewards

- **Status:** Unanswered
- **Question:** What is retained after death, and how generous should failed-run progression be?
- **Current fixture:** Result ledger and persistent profile exist; complete reward economy is unfinished.
- **Clarify:** Ember Thread payout, Codex proof retention, unlock progress, Contract progress, save deletion, and retry flow.
- **Answer:**
- **Attachments:**

## BAL-09 — Aether pickup clustering

- **Status:** Unanswered
- **Question:** Should dense Aether continue collapsing into counted spatial clusters, merge into larger crystals, or vacuum automatically at thresholds?
- **Current fixture:** Counted cluster rendering above 40 objects preserves performance while logical values remain.
- **Clarify:** Visual size, magnet interaction, pickup sound aggregation, and end-Surge collection behavior.
- **Answer:**
- **Attachments:**

## BAL-10 — Temper rules

- **Status:** Unanswered
- **Question:** What exact rule changes belong to Temper 0–5?
- **Current executable:** Six selectable tiers with representative health, damage, economy, and conversion scaling; not every authored edge rule is final.
- **Clarify:** Unlock sequence, score/reward multiplier, Director changes, specialist frequency, self-damage, conversion rules, and whether tiers are linear or introduce bespoke modifiers.
- **Answer:**
- **Attachments:**

## BAL-11 — Elite modifier identities

- **Status:** Unanswered
- **Question:** Are the six current elite modifiers the final roster, and how visually/mechanically severe may combinations become?
- **Current target:** Six modifiers with visible attached parts or aura language.
- **Clarify:** Stacking, immunity limits, reward scaling, spawn timing, name visibility, and whether bosses may inherit them.
- **Answer:**
- **Attachments:**

---

# 7. Arenas, materials, and environmental systems

## WORLD-01 — Final material set

- **Status:** Unanswered
- **Question:** Are Water, Oil, Brine, Acid, Resin, Metal Dust, Ice, Steam, and Fire the complete 1.0 material set?
- **Clarify:** Additions/removals, natural versus created materials, arena exclusivity, and which materials can directly damage actors.
- **Answer:**
- **Attachments:**

## WORLD-02 — Visual simulation fidelity

- **Status:** Unanswered
- **Question:** Should materials only look pixel-reactive over the current coarse deterministic grid, or should the simulation itself become finer and closer to per-pixel behavior?
- **Current decision boundary:** Cinderweave does not currently simulate every visual pixel.
- **Clarify:** Desired visual illusion, grid resolution, flow behavior, performance budget, and Noita influence limit.
- **Answer:**
- **Attachments:**

## WORLD-03 — Arena collision and path loops

- **Status:** Unanswered
- **Question:** How much static collision should exist inside each arena's quiet center?
- **Current fixture:** Broad open center with authored bounds; GDD describes multiple path loops and ring expansion.
- **Clarify:** Pillars, machinery islands, chokepoints, player/enemy collision differences, and anti-stuck rules.
- **Answer:**
- **Attachments:**

## WORLD-04 — Arena-specific events

- **Status:** Unanswered
- **Question:** Which environmental events are required for each arena at 1.0?
- **Authored examples:** Foundry pressure vents/oil pipes/magnet cranes; Archive floods/pumps/storage; Garden crystal/alchemy mechanisms.
- **Clarify:** Exact event list, frequency, telegraphs, player control, rewards, and boss interaction.
- **Answer:**
- **Attachments:**

## WORLD-05 — Material ownership and arming

- **Status:** Unanswered
- **Question:** How should ownership transfer when player and enemy effects modify the same material field?
- **Current fixture:** Owner and reaction arming time determine self-damage and warnings.
- **Clarify:** Last-hit ownership, shared ownership, neutral fields, delayed danger, conversion credit, and kill attribution.
- **Answer:**
- **Attachments:**

## WORLD-06 — Arena variants and procedural generation

- **Status:** Unanswered
- **Question:** How different should seeded variants of the same arena be?
- **Current fixture:** Three fixed illustrated plates with basic procedural material deposits.
- **Clarify:** Layout variants, prop placement, event selection, material seams, collision changes, and Daily fairness.
- **Answer:**
- **Attachments:**

---

# 8. Progression, modes, content, and onboarding

## META-01 — Persistent progression philosophy

- **Status:** Unanswered
- **Question:** How much permanent power should exist outside runs?
- **Current design:** Profile, Ember Thread, unlocks, Codex, settings, challenges, and cosmetics are planned; the full spending grid is incomplete.
- **Clarify:** Horizontal unlocks only, permanent stats, optional power grid, refund policy, and Daily separation.
- **Answer:**
- **Attachments:**

## META-02 — Unlock order and visibility

- **Status:** Unanswered
- **Question:** Which Weavers, Foci, Runes, arenas, modes, and systems are available immediately, and which are unlocked?
- **Clarify:** First-three-run onboarding, silhouette hints, spoiler policy, and whether experienced players may skip staged teaching.
- **Answer:**
- **Attachments:**

## META-03 — Contracts

- **Status:** Unanswered
- **Question:** What are Contracts mechanically, how are they completed, and what do they reward?
- **Current executable:** Five selectable definitions; completion and authored rewards are not wired. GDD target is 80–100.
- **Clarify:** Final count, rotation, stacking, failure, reward types, rerolls, and Daily interaction.
- **Answer:**
- **Attachments:**

## META-04 — Daily mode and leaderboards

- **Status:** Unanswered
- **Question:** Does Daily require online score submission and version-segmented leaderboards for 1.0?
- **Current fixture:** Date seed only; no network submission.
- **Clarify:** Scoring formula, anti-cheat expectations, offline behavior, assists, retries, and historical boards.
- **Answer:**
- **Attachments:**

## META-05 — Endless mode purpose

- **Status:** Unanswered
- **Question:** What is the objective and scaling model of Endless beyond surviving longer?
- **Clarify:** Boss repetition, arena expansion, score, reward cap, Formula growth after six Foci, performance pressure, and voluntary extraction.
- **Answer:**
- **Attachments:**

## META-06 — Custom mode scope

- **Status:** Unanswered
- **Question:** Which rules must the full Custom editor expose?
- **Current fixture:** Global assists and basic entry exist; bespoke rule editing is incomplete.
- **Clarify:** Enemy pools, material rules, Rune pools, timers, bosses, starting inventory, seeds, share codes, and unlock eligibility.
- **Answer:**
- **Attachments:**

## META-07 — Test Chamber access and powers

- **Status:** Unanswered
- **Question:** Is the Test Chamber unrestricted from first launch, unlocked later, or separated into sandbox and progression-valid versions?
- **Current fixture:** Unrestricted prototype entry point.
- **Clarify:** Spawn controls, DPS readout, material setup, saved formulas, share codes, and whether discoveries count.
- **Answer:**
- **Attachments:**

## META-08 — Save and resume policy

- **Status:** Unanswered
- **Question:** Where may a run be saved and resumed?
- **Current design:** Forge entry and pre-final-boss transition; persistence API exists but restricted environments may block saves.
- **Clarify:** Suspend-anywhere, save scumming prevention, crash recovery, Daily rules, schema migration, and cloud sync.
- **Answer:**
- **Attachments:**

## META-09 — Codex and discovery

- **Status:** Unanswered
- **Question:** What information does the Codex reveal by default versus after observation, experimentation, or completion?
- **Clarify:** Enemy stats, reaction recipes, Masterwork proof, exact numbers, lore, search/filter, spoiler settings, and imported knowledge.
- **Answer:**
- **Attachments:**

## META-10 — Final 1.0 content counts

- **Status:** Unanswered
- **Question:** Are the current GDD targets still desired for 1.0?
- **Targets:** 8 Weavers, 10 Foci, 72 Runes, 24 Principles, 24 Masterworks, 3 arenas plus variants, 24 routine enemies, 8 specialists, 6 elite modifiers, 3 final bosses plus 6 mini/Guardian variants, 80–100 Contracts, 36 Recovered Memories.
- **Clarify:** Confirm, reduce, increase, or stage post-launch per category.
- **Answer:**
- **Attachments:**

## META-11 — Guided first-launch experience

- **Status:** Unanswered
- **Question:** Should onboarding be a playable tutorial, contextual prompts during Mara's first run, optional demonstrations, or a combination?
- **Current fixture:** Field Manual, contextual help, starter loadouts, and staged GDD plan; no complete guided first-launch lesson.
- **Clarify:** Skip option, controller teaching, Forge tutorial, material reaction lesson, and failure recovery.
- **Answer:**
- **Attachments:**

## META-12 — Insight offer system

- **Status:** Unanswered
- **Question:** What is the final composition and control set for Insight choices?
- **Current fixture:** Combat pauses for one of three fully described upgrades; broader choice types and Banish UI are unfinished.
- **Clarify:** Offer count, rerolls, banishes, skip reward, duplicate weighting, stat-versus-Rune-versus-Principle balance, pause behavior, and controller flow.
- **Answer:**
- **Attachments:**

---

# 9. UI, UX, controls, and accessibility

## UX-01 — Controller-only Forge navigation

- **Status:** Unanswered
- **Question:** What controller focus model should make every Forge operation possible without a mouse?
- **Current limitation:** Combat controller input exists; complete Forge navigation does not.
- **Clarify:** Cursor versus focus graph, drag substitute, socket merge, sell confirmation, tooltips, undo/redo, and Test Chamber control.
- **Answer:**
- **Attachments:**

## UX-02 — Combat HUD density

- **Status:** Unanswered
- **Question:** Which information must always be visible, conditional, or inspect-only during combat?
- **Current HUD:** Vitality, Ward, timer, boss bar, Insight XP, banked Aether, six Focus icons, resources, and contextual tooltips.
- **Clarify:** Per-Focus Mana/Heat, cooldown, Overload warning, statuses, material ownership, damage numbers, and compact mode.
- **Answer:**
- **Attachments:**

## UX-03 — Tooltip verbosity modes

- **Status:** Unanswered
- **Question:** Should players choose concise, standard, and advanced tooltip detail?
- **Current direction:** Plain-language exact outcomes with hover details; earlier versions were too wordy and jargon-heavy.
- **Clarify:** Default mode, formula math visibility, comparison layout, and controller inspect behavior.
- **Answer:**
- **Attachments:**

## UX-04 — Permanent glossary and formula notation

- **Status:** Unanswered
- **Question:** Should every special term and sequence symbol be available through one persistent glossary?
- **Clarify:** `>` meaning, Trigger brackets, Attack/Effect/Modifier/Trigger/Support categories, status definitions, examples, and context links.
- **Answer:**
- **Attachments:**

## UX-05 — Input remapping

- **Status:** Unanswered
- **Question:** Is complete keyboard, mouse, and controller remapping required for 1.0?
- **Current limitation:** Complete remapping UI is not built.
- **Clarify:** Multiple bindings, conflict resolution, analog dead zones, rumble, Steam Input, and accessibility presets.
- **Answer:**
- **Attachments:**

## UX-06 — Accessibility scope

- **Status:** Unanswered
- **Question:** Which additional accessibility controls are mandatory for 1.0?
- **Already present:** Effect opacity, shake, flashes, simulation speed, enemy assists, reaction arming time, separate audio controls, native-resolution rendering.
- **Candidates:** Material patterns, outline thickness, high contrast, font scaling, dyslexia-friendly font, hold/toggle behavior, auto-pause, aim assist, remapping, photosensitivity preset.
- **Answer:**
- **Attachments:**

## UX-07 — Localization scope

- **Status:** Unanswered
- **Question:** Which languages and text-expansion constraints should 1.0 support?
- **Current limitation:** Localization is not production-complete.
- **Clarify:** Launch languages, CJK font support, plural/gender handling, terminology glossary, community translation, and right-to-left support.
- **Answer:**
- **Attachments:**

## UX-08 — Confirmation and destructive-action policy

- **Status:** Unanswered
- **Question:** Which Forge and profile actions require confirmation?
- **Candidates:** Selling Runes, replacing an installed Rune, spending a Seal, abandoning a run, deleting a save, resetting progression, rerolling a locked shop.
- **Answer:**
- **Attachments:**

---

# 10. Audio and music

## AUDIO-01 — Final music production method

- **Status:** Unanswered
- **Question:** Should the final score be recorded/live, sample-based, synthesized, or hybrid?
- **Current fixture:** Runtime-generated layered placeholder score.
- **Clarify:** Composer workflow, stems, loop lengths, mastering target, and whether generated runtime synthesis remains anywhere.
- **Answer:**
- **Attachments:**

## AUDIO-02 — Musical identity by arena

- **Status:** Unanswered
- **Question:** What instruments, tempo, harmony, and intensity identity belong to Foundry, Archive, Garden, Forge, bosses, and menus?
- **Current GDD direction:** Prepared percussion, bowed metal, pump-organ texture, and alchemical pulses.
- **Answer:**
- **Attachments:**

## AUDIO-03 — Adaptive music rules

- **Status:** Unanswered
- **Question:** Which gameplay states should alter music?
- **Candidates:** Surge pressure, boss phase, low Vitality, Formula coherence, Overload chain, Masterwork completion, material dominance, Forge entry.
- **Clarify:** Number of layers, transition speed, and whether intensity may obscure danger cues.
- **Answer:**
- **Attachments:**

## AUDIO-04 — Final sound-effect style

- **Status:** Unanswered
- **Question:** Should final SFX be crunchy pixel/retro sounds, industrial recordings, synthetic alchemy, or a layered hybrid?
- **Current fixture:** Eighteen prioritized synthesized cues with aggregation and cooldowns.
- **Clarify:** Per-element identity, weapon variation, impact weight, enemy vocalizations, and loudness target.
- **Answer:**
- **Attachments:**

## AUDIO-05 — Spatial audio and mixer scope

- **Status:** Unanswered
- **Question:** How much stereo positioning and category control should be available?
- **Clarify:** Offscreen elite cues, boss direction, separate telegraph/player attack/impact/ambience/UI sliders, mono mode, dynamic range presets, and controller speaker support.
- **Answer:**
- **Attachments:**

---

# 11. Platform, technical, release, and post-launch scope

## TECH-01 — Launch platforms

- **Status:** Unanswered
- **Question:** Is Windows/Steam the only 1.0 target, or should macOS, Linux, Steam Deck verification, or consoles be included at launch?
- **Current target:** Windows PC/Steam with controller and handheld support; console certification is incomplete.
- **Answer:**
- **Attachments:**

## TECH-02 — Minimum and recommended hardware

- **Status:** Unanswered
- **Question:** What hardware tiers should define performance and effect-density budgets?
- **Current GDD target:** 60 fps on a Steam Deck-class device and 1080p recommended PC.
- **Clarify:** CPU/GPU/RAM targets, integrated graphics, battery target, and acceptable late-game degradation.
- **Answer:**
- **Attachments:**

## TECH-03 — Performance degradation policy

- **Status:** Unanswered
- **Question:** When budgets are exceeded, which visuals or simulations may degrade first?
- **Candidates:** Cosmetic particles, shadows, lighting, pickup rendering, distant enemies, material animation, audio event density.
- **Constraint:** Logical damage, targeting, reactions, and deterministic outcomes should not silently change.
- **Answer:**
- **Attachments:**

## TECH-04 — Deterministic replay scope

- **Status:** Unanswered
- **Question:** Are deterministic replays required for 1.0, debugging only, Daily verification, or post-launch?
- **Current fixture:** Seeded systems and run records exist conceptually; replay streams are not implemented.
- **Clarify:** Input recording, version compatibility, death recap, share files, and privacy.
- **Answer:**
- **Attachments:**

## TECH-05 — Mod support

- **Status:** Unanswered
- **Question:** What level of mod support is intended, and when?
- **Current design:** Post-launch investigation; mod schema is incomplete.
- **Clarify:** Data-only content, Lua code, Steam Workshop, sandboxing, save separation, multiplayer restrictions, and documentation.
- **Answer:**
- **Attachments:**

## TECH-06 — Telemetry and privacy

- **Status:** Unanswered
- **Question:** Will the game collect opt-in balance/crash telemetry?
- **Current limitation:** Consent UI and anonymous schema are not implemented.
- **Clarify:** Events, retention, offline mode, regional compliance, crash reports, and public disclosure.
- **Answer:**
- **Attachments:**

## TECH-07 — Local co-op

- **Status:** Unanswered
- **Question:** Should local co-op remain post-launch research, become a planned expansion, or be removed from scope?
- **Clarify:** Shared camera, player count, Formula ownership, pickup economy, Forge interaction, performance, and save ownership.
- **Answer:**
- **Attachments:**

## TECH-08 — Network features

- **Status:** Unanswered
- **Question:** Beyond Daily leaderboards, should any online feature exist?
- **Candidates:** Formula share codes, seeded challenge links, ghosts/replays, cloud saves, Workshop, achievements, no networking.
- **Answer:**
- **Attachments:**

## TECH-09 — Business model and post-launch content

- **Status:** Unanswered
- **Question:** Is premium purchase with no consumables still final, and what post-launch content model is acceptable?
- **Current GDD:** Premium game; no consumable sales or in-run monetization.
- **Clarify:** Free updates, paid expansions, cosmetic DLC, soundtrack, supporter pack, and content cadence.
- **Answer:**
- **Attachments:**

---

# 12. New-question inbox

Add newly discovered decisions here before they are implemented. Once categorized, move them into the appropriate section without changing their ID.

## NEW-01 — Unsorted

- **Status:** Unanswered
- **Question:**
- **Current context:**
- **Answer:**
- **Attachments:**

---

# Resolution protocol

When an entry is answered:

1. Preserve the answer and attachments in this workbook.
2. Add the accepted decision and reasoning to [[docs/DECISION_LOG]].
3. Update affected GDD and production-standard sections.
4. Replace any conflicting prototype fixture in code only when implementation is authorized.
5. Update [[docs/IMPLEMENTATION_MATRIX]], [[STATUS]], [[docs/TESTING]], and [[CHANGELOG]] as appropriate.
6. Mark the entry `Implemented` only after executable behavior and verification agree with the answer.

An answer changes design authority; it does not by itself prove implementation.
