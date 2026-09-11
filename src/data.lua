local C = require("src.config")

local D = {}

D.runes = {
  needle = {name="Needle", class="form", form="needle", damage=12, mana=5, strain=4, color=C.colors.teal, desc="Fires a fast precise projectile."},
  pulse = {name="Pulse", class="form", form="pulse", damage=9, mana=8, strain=5, color=C.colors.cyan, desc="Damages a circle around the Focus."},
  mortar = {name="Mortar", class="form", form="mortar", damage=24, mana=14, strain=9, color=C.colors.brassLight, desc="Lobs a shot that bursts over an area at maximum range."},
  blade = {name="Blade", class="form", form="blade", damage=15, mana=9, strain=6, color=C.colors.brassLight, desc="Cuts in an orbiting arc."},
  beam = {name="Beam", class="form", form="beam", damage=20, mana=13, strain=8, color=C.colors.teal, desc="Draws an instant piercing line."},
  familiar = {name="Familiar", class="form", form="familiar", damage=8, mana=11, strain=8, color=C.colors.magenta, desc="Creates a short-lived orbiting helper."},

  ember = {name="Ember", class="element", element="ember", damage=5, mana=4, strain=3, color=C.colors.fire, desc="High damage. Burns targets and ignites Oil or Resin."},
  frost = {name="Frost", class="element", element="frost", damage=4, mana=5, strain=3, color=C.colors.ice, desc="Slows targets. Freezes Water or Brine for Force to shatter."},
  storm = {name="Storm", class="element", element="storm", damage=4, mana=7, strain=5, color={0.40,0.72,1,1}, desc="Strikes once. Wet or Metal lets it arc to nearby targets."},
  acid = {name="Acid", class="element", element="acid", damage=5, mana=5, strain=3, color=C.colors.acid, desc="Deals damage over time and makes later hits stronger."},
  brine = {name="Brine", class="element", element="brine", damage=3, mana=3, strain=2, color=C.colors.brine, desc="Deals light damage and makes targets Wet for Storm or Frost."},
  force = {name="Force", class="element", element="force", damage=4, mana=4, strain=3, color=C.colors.brassLight, desc="Pushes targets and deals bonus damage to frozen enemies."},

  split = {name="Split", class="vector", vector="split", amount=2, mana=5, strain=4, color=C.colors.teal, desc="Adds two angled copies."},
  seek = {name="Seek", class="vector", vector="seek", mana=4, strain=3, color=C.colors.teal, desc="Steers toward the nearest valid target."},
  orbit = {name="Orbit", class="vector", vector="orbit", mana=4, strain=4, color=C.colors.brassLight, desc="Curves projectile attacks around you before they fly outward."},
  pierce = {name="Pierce", class="vector", vector="pierce", amount=2, mana=3, strain=2, color=C.colors.text, desc="Passes through additional targets."},
  wide = {name="Wide", class="vector", vector="wide", amount=1.45, mana=3, strain=2, color=C.colors.cyan, desc="Increases action area."},
  chain = {name="Chain", class="vector", vector="chain", amount=3, mana=6, strain=5, color={0.40,0.72,1,1}, desc="The triggered effect jumps to three nearby targets."},
  returner = {name="Return", class="vector", vector="return", mana=4, strain=3, color=C.colors.magenta, desc="Projectile returns toward the Weaver."},
  spiral = {name="Spiral", class="vector", vector="spiral", mana=5, strain=4, color=C.colors.magenta, desc="Rotates successive cast angles."},

  on_hit = {name="On Hit", class="logic", logic="on_hit", mana=2, strain=3, color=C.colors.magenta, desc="After each hit, run the Runes to its right on that target."},
  on_kill = {name="On Kill", class="logic", logic="on_kill", mana=1, strain=2, color=C.colors.magenta, desc="After a kill, run the Runes to its right at that position."},
  on_expire = {name="When Done", class="logic", logic="on_expire", mana=1, strain=2, color=C.colors.magenta, desc="When the attack reaches maximum range, run the Runes to its right."},
  repeat_cast = {name="Repeat", class="logic", logic="repeat", amount=1, mana=5, strain=6, color=C.colors.magenta, desc="Casts the main action one extra time."},
  if_wet = {name="If Wet", class="logic", logic="if_wet", mana=1, strain=1, color=C.colors.magenta, desc="On hit, run the following effect only if that target is Wet."},
  every_sixth = {name="Every Sixth", class="logic", logic="every_sixth", mana=0, strain=1, color=C.colors.magenta, desc="Only casts this formula on every sixth attempt."},
  on_overload = {name="On Overload", class="logic", logic="on_overload", mana=0, strain=4, color=C.colors.danger, desc="When this Focus Overloads, run the Runes to its right."},

  ward = {name="Ward", class="utility", utility="ward", amount=8, mana=8, strain=4, color=C.colors.ward, desc="Restores Ward."},
  repel = {name="Repel", class="utility", utility="repel", amount=90, mana=6, strain=3, color=C.colors.brassLight, desc="Pushes nearby enemies."},
  excavate = {name="Rupture", class="utility", utility="excavate", amount=12, mana=5, strain=4, color=C.colors.acid, desc="Deals damage to nearby enemies standing on Acid or enemy ground."},
  magnetize = {name="Magnetize", class="utility", utility="magnetize", amount=70, mana=5, strain=2, color=C.colors.cyan, desc="Pulls Aether inward."},
  transmute = {name="Transmute", class="utility", utility="transmute", amount=1, mana=8, strain=5, color=C.colors.green, desc="Claims nearby hostile material."},
  oil_bloom = {name="Oil Bloom", class="utility", utility="oil_bloom", amount=0.7, mana=5, strain=3, color=C.colors.oil, desc="Deposits oil at the action point."},
}

D.runeOrder = {
  "needle","pulse","mortar","blade","beam","familiar",
  "ember","frost","storm","acid","brine","force",
  "split","seek","orbit","pierce","wide","chain","returner","spiral",
  "on_hit","on_kill","on_expire","repeat_cast","if_wet","every_sixth","on_overload",
  "ward","repel","excavate","magnetize","transmute","oil_bloom"
}

D.foci = {
  surveyor = {name="Surveyor Lens", role="Ranged", summary="Tracks enemies near your aim. Shots travel 25% farther.", pairs="Best with Needle, Mortar, Seek, or Pierce.", capacity=5, interval=0.72, reset=0.25, reservoir=80, charge=24, strainLimit=55, cooling=15, targeting="biased", reachMultiplier=1.25, quirk="Shots travel 25% farther", color=C.colors.teal},
  coil = {name="Crucible Coil", role="Reactions", summary="Targets useful ground effects. Reactions are 30% stronger.", pairs="Best with Brine + Storm, Frost + Force, or Oil + Ember.", capacity=6, interval=0.90, reset=0.35, reservoir=120, charge=20, strainLimit=62, cooling=11, targeting="material", reactionMultiplier=1.30, quirk="Reactions are 30% stronger", color=C.colors.cyan},
  bell = {name="Pilgrim Bell", role="Area control", summary="Casts around you. Area and push strength are 25% larger.", pairs="Best with Pulse, Blade, Brine, Frost, or Force.", capacity=5, interval=1.10, reset=0.40, reservoir=95, charge=22, strainLimit=70, cooling=16, targeting="self", areaMultiplier=1.25, forceMultiplier=1.25, quirk="Area and push +25%", color=C.colors.brassLight},
  needle_engine = {name="Needle Engine", role="Rapid fire", summary="Small, fast Focus with the quickest cooling.", pairs="Best with Needle plus one Effect or Modifier.", capacity=4, interval=0.28, reset=0.18, reservoir=55, charge=32, strainLimit=45, cooling=20, targeting="nearest", quirk="Cools 20 Heat per second", color=C.colors.teal},
  mortar_reliquary = {name="Mortar Reliquary", role="Triggered blasts", summary="Triggered effects make 35% larger impact areas.", pairs="Best with Mortar, On Hit, On Kill, or Wide.", capacity=6, interval=1.25, reset=0.45, reservoir=130, charge=18, strainLimit=72, cooling=12, targeting="cluster", payloadAreaMultiplier=1.35, quirk="Triggered areas +35%", color=C.colors.brassLight},
  mirror = {name="Mirror Spindle", role="Triggers", summary="Trigger Runes cost 30% less Mana and Heat.", pairs="Best with On Hit, If Wet, On Kill, or Repeat.", capacity=6, interval=0.85, reset=0.30, reservoir=90, charge=22, strainLimit=58, cooling=14, targeting="biased", logicCostMultiplier=0.70, quirk="Triggers cost 30% less", color=C.colors.magenta},
  shield = {name="Graven Shield", role="Defense", summary="Casts around you. Ward Runes restore 40% more Ward.", pairs="Best with Pulse, Ward, Repel, or On Overload.", overloadText="Overload restores 22 Ward.", capacity=5, interval=1.0, reset=0.25, reservoir=110, charge=24, strainLimit=80, cooling=18, targeting="self", wardMultiplier=1.40, quirk="Ward restored +40%", color=C.colors.ward},
  maw = {name="Maw Lantern", role="Field control", summary="Targets useful ground effects. Support range is 35% larger.", pairs="Best with Transmute, Magnetize, Repel, or Oil Bloom.", capacity=5, interval=0.95, reset=0.35, reservoir=90, charge=25, strainLimit=60, cooling=14, targeting="material", utilityRadiusMultiplier=1.35, quirk="Support range +35%", color=C.colors.green},
  orrery = {name="Volatile Orrery", role="Overload", summary="Casts quickly but overheats easily. Overload leaves friendly fire.", pairs="Best with Ember, Mortar, Repeat, or On Overload.", overloadText="Overload creates burning ground and gives Kest 4 Aether.", capacity=7, interval=0.65, reset=0.25, reservoir=105, charge=19, strainLimit=38, cooling=8, targeting="cluster", quirk="Fast casts; frequent Overloads", color=C.colors.danger},
  choir = {name="Rooted Choir", role="Familiars", summary="Familiars remain active 35% longer.", pairs="Best with Familiar, Seek, Split, or an Effect.", capacity=6, interval=1.20, reset=0.30, reservoir=135, charge=20, strainLimit=75, cooling=13, targeting="cluster", familiarDurationMultiplier=1.35, quirk="Familiars last 35% longer", color=C.colors.resin},
}

D.focusOrder = {"surveyor","coil","bell","needle_engine","mortar_reliquary","mirror","shield","maw","orrery","choir"}

D.weavers = {
  mara = {name="Mara", title="Field Apprentice", focus="surveyor", runes={"seek","needle"}, color=C.colors.teal, desc="Starts with a long-range seeking Needle. All damage -12%.", runtimeDesc="Seek > Needle · ranged tracking · all damage -12%.", mods={power=-0.12}},
  ivo = {name="Ivo", title="Bellwright", focus="bell", runes={"pulse","repel"}, color=C.colors.brassLight, desc="Starts with 40 Ward and a wide Pulse that pushes enemies away.", runtimeDesc="Pulse > Repel · 40 starting Ward · area and push +25%.", mods={ward=20}},
  sen = {name="Sen", title="Brine Conductor", focus="coil", runes={"needle","brine"}, color=C.colors.cyan, desc="Starts with a Brine Needle. Reactions are 25% stronger.", runtimeDesc="Needle > Brine · makes targets Wet · reactions +25%.", mods={alchemy=0.25}},
  orra = {name="Orra", title="Cinderskin", focus="needle_engine", runes={"split","ember","needle"}, color=C.colors.fire, desc="Immune to owned burning ground; water slows movement.", runtimeDesc="Player-owned burning fields deal no damage; water or brine reduces movement speed by 20%.", mods={fireImmune=true}},
  pell = {name="Pell", title="Salvage Clerk", focus="mirror", runes={"repeat_cast","needle"}, color=C.colors.magenta, desc="Starts with a repeating Needle. Gains 20% less Insight XP.", runtimeDesc="Repeat > Needle · two rapid casts · Insight XP -20%.", mods={xp=-0.20}},
  vey = {name="Vey", title="Glass Saint", focus="shield", runes={"ward","pulse"}, color=C.colors.ward, desc="Starts with 65 Vitality, 65 Ward, and a defensive Pulse.", runtimeDesc="Ward > Pulse · 65 Vitality · 65 Ward · Ward restored +40%.", mods={maxHp=65, ward=45}},
  kest = {name="Kest", title="Hazardist", focus="orrery", runes={"ember","mortar"}, color=C.colors.danger, desc="Overload pays Aether and Power; owned reactions hurt more.", runtimeDesc="Each Focus Overload adds 4 Forge Aether; player-owned reactions deal 45% of their field damage to Kest.", mods={reactionDamage=0.45}},
  nera = {name="Nera", title="Rime Cartographer", focus="mortar_reliquary", runes={"frost","mortar"}, color=C.colors.ice, desc="Starts with a slowing Frost Mortar. Movement speed -8%.", runtimeDesc="Frost > Mortar · slowing area hits · movement speed -8%.", mods={speed=-0.08}},
}

D.weaverOrder = {"mara","ivo","sen","orra","pell","vey","kest","nera"}

D.principles = {
  conduction={name="Principle of Conduction", desc="Wet and metallic reactions gain one deterministic jump.", element="storm"},
  momentum={name="Principle of Momentum", desc="Movement strengthens orbit and force actions.", element="frost"},
  volatility={name="Principle of Volatility", desc="Overload arms faster and rewards Aether.", element="ember"},
  boundaries={name="Principle of Boundaries", desc="Pulses move material and reinforce Ward.", element="brine"},
  hunger={name="Principle of Hunger", desc="Acid and beam actions grow by consuming seams.", element="acid"},
  echoes={name="Principle of Echoes", desc="Every sixth cast repeats at reduced strain.", element="logic"},
}

D.masterworks = {
  storm_needle={name="Storm Needle", form="needle", element="storm", principle="conduction", desc="Wet chains refund mana and follow only visible conductors."},
  hoarfrost_halo={name="Hoarfrost Halo", form="blade", element="frost", principle="momentum", desc="Orbit radius grows while moving; frozen targets anchor barriers."},
  sunspall={name="Sunspall Reliquary", form="mortar", element="ember", principle="volatility", desc="Impacts launch delayed molten fragments."},
  breakwater={name="Pilgrim's Breakwater", form="pulse", element="brine", principle="boundaries", desc="Pulses push water into temporary bulwarks."},
  verdigris={name="Verdigris Maw", form="beam", element="acid", principle="hunger", desc="Consumed seams widen the next beam."},
}

D.arenas = {
  foundry={name="Crucible Foundry", material="oil", boss="kilnheart", colors={{0.08,0.075,0.07,1},{0.20,0.13,0.07,1}}, desc="Oil, metal dust, fire, and pressure vents.", runtimeDesc="12 alternating oil/metal deposits · Kilnheart boss"},
  archive={name="Drowned Archive", material="water", boss="tidemaw", colors={{0.04,0.09,0.12,1},{0.05,0.22,0.25,1}}, desc="Water, brine, steam, and frozen causeways.", runtimeDesc="14 water/brine deposits · Tidemaw boss"},
  garden={name="Glass Garden", material="resin", boss="choir", colors={{0.08,0.05,0.10,1},{0.25,0.06,0.20,1}}, desc="Resin, acid, frost, and brittle glass.", runtimeDesc="13 resin/acid deposits · Glass Choir boss"},
}

D.arenaOrder = {"foundry","archive","garden"}

D.enemies = {
  ashling={name="Ashling", hp=18, speed=62, radius=8, damage=8, cost=1, shape="circle", color={0.22,0.20,0.19,1}},
  mite={name="Brass Mite", hp=24, speed=92, radius=7, damage=7, cost=1.4, shape="diamond", color={0.50,0.34,0.13,1}, behavior="burst"},
  wickrunner={name="Wickrunner", hp=36, speed=72, radius=10, damage=10, cost=2.2, shape="triangle", color={0.40,0.19,0.08,1}, behavior="oil"},
  silt={name="Silt Bearer", hp=48, speed=45, radius=13, damage=11, cost=2.4, shape="square", color={0.08,0.31,0.46,1}, behavior="water_death"},
  guard={name="Rivet Guard", hp=72, speed=40, radius=14, damage=14, cost=3.0, shape="hex", color={0.38,0.34,0.27,1}, behavior="shield"},
  bell={name="Bell Husk", hp=85, speed=34, radius=15, damage=13, cost=3.5, shape="ring", color={0.45,0.32,0.16,1}, behavior="repel"},
  scribe={name="Acid Scribe", hp=44, speed=43, radius=10, damage=12, cost=3.3, shape="kite", color={0.25,0.54,0.09,1}, behavior="ranged_acid"},
  rime={name="Rime Crawler", hp=50, speed=48, radius=11, damage=10, cost=2.8, shape="diamond", color={0.45,0.75,0.86,1}, behavior="ice"},
  moth={name="Dust Moth", hp=38, speed=66, radius=10, damage=8, cost=2.6, shape="wing", color={0.66,0.52,0.20,1}, behavior="metal"},
  wraith={name="Steam Wraith", hp=42, speed=56, radius=12, damage=12, cost=2.8, shape="circle", color={0.65,0.70,0.72,0.6}, behavior="steam"},
  hound={name="Glass Hound", hp=58, speed=85, radius=11, damage=16, cost=3.2, shape="triangle", color={0.65,0.14,0.48,1}, behavior="charge"},
  thief={name="Ledger Thief", hp=32, speed=105, radius=9, damage=5, cost=3.0, shape="kite", color={0.78,0.75,0.62,1}, behavior="thief"},
  bailiff={name="Grounded Bailiff", hp=110, speed=36, radius=16, damage=15, cost=5.0, shape="hex", color={0.35,0.32,0.28,1}, behavior="ground"},
  leech={name="Cinder Leech", hp=78, speed=55, radius=13, damage=14, cost=4.2, shape="triangle", color={0.55,0.12,0.05,1}, behavior="feed_fire"},
  thaw={name="Thaw Priest", hp=82, speed=35, radius=13, damage=11, cost=4.6, shape="ring", color={0.70,0.36,0.12,1}, behavior="thaw"},
  null={name="Null Beetle", hp=105, speed=44, radius=15, damage=15, cost=5.0, shape="diamond", color={0.24,0.13,0.30,1}, behavior="null"},
  vapor={name="Vapor Judge", hp=96, speed=38, radius=15, damage=14, cost=5.2, shape="square", color={0.45,0.48,0.50,1}, behavior="vapor"},
}

D.enemyOrder = {"ashling","mite","wickrunner","silt","guard","bell","scribe","rime","moth","wraith","hound","thief"}
D.specialists = {"bailiff","leech","thaw","null","vapor"}

D.bosses = {
  kilnheart={name="KILNHEART", hp=2200, color={0.62,0.18,0.05,1}, material="fire", desc="A furnace that divides safe ground with slag."},
  tidemaw={name="TIDEMAW", hp=2100, color={0.08,0.42,0.52,1}, material="water", desc="A ceramic eel that weaponizes connected water."},
  choir={name="THE GLASS CHOIR", hp=2000, color={0.58,0.10,0.43,1}, material="resin", desc="Mirrored bodies linked by brittle roots."},
}

D.contracts = {
  {id="freeze_water", name="Cold Ledger", desc="Create 40 ice cells in one run.", stat="iceCreated", goal=40, reward=4},
  {id="three_reactions", name="Compound Proof", desc="Discover three reaction types in one run.", stat="reactionTypes", goal=3, reward=5},
  {id="overload_six", name="Measured Failure", desc="Overload six times in one Surge.", stat="surgeOverloads", goal=6, reward=5},
  {id="four_foci", name="Economy of Means", desc="Clear with four or fewer occupied Foci.", stat="lowFocusClear", goal=1, reward=8},
  {id="collect_aether", name="Clean Sweep", desc="Collect 500 Aether in one run.", stat="aetherCollected", goal=500, reward=4},
}

-- Stage A fixtures. These do not replace legacy arena or combat definitions.
D.expedition = {
  rulesVersion="0.1.0", skeletonVersion=1,
  fieldDuration=180, transitionDuration=15, introDuration=2,
  speed=180, radius=12, maxHP=100, maxWard=25,
  weather={"Rainstorm","Heatwave","Cold Snap"},
  sectors={
    {name="Grassland Approach",biome="grass",offset=0,boss="First Gate Warden",hp=1440},
    {name="Snowfield Crossing",biome="snow",offset=6400,boss="Second Gate Warden",hp=1560},
    {name="Thawline Terminus",biome="thaw",offset=12800,boss="Expedition Warden",hp=1680},
  },
  map={width=6272,height=3584,spawn={x=256,y=1800},
    arena={x=5632,y=1504,w=640,h=592},entry={x=5856,y=1800},boss={x=6040,y=1800},
    -- Two independently revisitable opportunity loops join the main route.
    floors={
      {x=128,y=1704,w=5696,h=192},
      {x=1024,y=256,w=192,h=1640},{x=1024,y=256,w=3456,h=192},{x=4288,y=256,w=192,h=1640},
      {x=1920,y=1704,w=192,h=1728},{x=1920,y=3240,w=3264,h=192},{x=4992,y=1704,w=192,h=1728},
      {x=5632,y=1504,w=640,h=592},
    },
    sites={{x=2752,y=352,label="UPPER BRANCH"},{x=3520,y=3336,label="LOWER BRANCH"}},
  },
  placeholder={damage=12,cooldown=0.5,range=440,shotSpeed=650,
    attackInterval=2.8,warning=1.1,blastRadius=66,damageToPlayer=12},
}

require("src.foundation_data")(D, C)

return D
