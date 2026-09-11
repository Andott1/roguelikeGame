-- Arena v2 content. Stable IDs preserve art and historical diagnostic fixtures.
return function(D,C)
  local names={needle="Bolt",pulse="Blast",mortar="Bomb",blade="Slash",familiar="Summon",ember="Fire",frost="Ice",storm="Lightning",brine="Water",force="Earth",seek="Homing",wide="Larger Area",chain="Chain Hits",ward="Restore Shield",repel="Push",magnetize="Collect",transmute="Clear Ground",oil_bloom="Oil Pool",on_expire="On Expire"}
  for id,name in pairs(names) do D.runes[id].name=name end
  D.runes.ward.desc="Restores Shield. Excess restoration can charge Vey's next spell."
  D.runes.chain.desc="Hits up to three nearby enemies for 60% damage. Two copies reach six enemies."
  D.runes.if_wet.desc="Casts the next spell only when the current target is Wet. Full cost is paid either way."
  D.runes.on_kill.desc="On the first kill, cast the following child spell."
  D.runes.ember.desc="Burns enemies. Ordinary hits leave no fire pool."
  D.runes.acid.desc="Corrodes enemies: later hits deal up to 30% more damage."
  D.runes.brine.desc="Wets enemies and extinguishes burning."
  D.runes.frost.desc="Slows enemies; repeated hits freeze. Wet enemies freeze faster."
  D.runes.force.desc="Heavy impact. Shatters frozen enemies for extra damage."
  D.runes.storm.desc="Arcs from Wet targets to up to two nearby enemies."
  D.runes.transmute.desc="Clears dangerous ground nearby."
  D.runes.familiar.desc="Summons a helper that casts its child spell four times."
  D.runes.repeat_cast.desc="Runs the next spell twice. Both casts cost Mana and Heat."
  D.runes.on_hit.desc="On the first hit, cast the following child spell."
  D.runes.on_overload.desc="When this Focus overheats, cast a child spell. Attach to a top-level Attack or Support."
  D.runes.on_expire.desc="On natural expiry, cast the child spell. Not on collision."
  D.runes.wind={name="Wind",class="element",element="wind",damage=3,mana=3,strain=2,color=C.colors.cyan,desc="Pushes enemies away from the hit."}
  D.runes.field={name="Field",class="form",form="field",damage=4,mana=12,strain=7,color=C.colors.green,desc="Leaves an elemental area for four seconds. Safe unless Dangerous."}
  D.runes.double_cast={name="Double Cast",class="logic",logic="double_cast",mana=2,strain=2,color=C.colors.magenta,desc="Casts the next two spells together. Each has its own effects."}
  D.runes.delay={name="Delay",class="logic",logic="delay",mana=1,strain=1,color=C.colors.magenta,desc="Casts the next spell after one second."}
  D.runes.dangerous={name="Dangerous",class="vector",vector="dangerous",mana=0,strain=3,color=C.colors.danger,desc="Can hurt you. Fields deal 50% more damage and can damage their caster."}
  D.runes.end_group={name="End Group",class="logic",logic="end_group",structural=true,mana=0,strain=0,color=C.colors.muted,desc="Free editor boundary: ends the current child group."}
  local order={}
  for _,id in ipairs(D.runeOrder) do if id~="every_sixth" and id~="excavate" then order[#order+1]=id end end
  for _,id in ipairs({"wind","field","double_cast","delay","dangerous"}) do order[#order+1]=id end
  D.runeOrder=order
  D.focusOrder={"needle_engine","surveyor","bell","mortar_reliquary","shield","choir","mirror"}
  local foci={
    needle_engine={"Wand","Fast small spells",6,0.42,1,"Casts small spells quickly."},
    surveyor={"Staff","Long range",10,0.85,1,"Ranged spells travel 25% farther."},
    bell={"Bell","Close area",10,1.10,1,"Blasts around you are 30% larger."},
    mortar_reliquary={"Orb","Distant area",12,1.25,1,"Delivered blasts and fields are 35% larger."},
    shield={"Shield","Protection",10,1.10,1,"Restore Shield is 40% stronger."},
    choir={"Totem","Summons",12,1.30,1,"Helpers cast six times instead of four."},
    mirror={"Echo","Paid repeat",12,1.15,2,"Repeats your whole spell once. Both casts cost Mana and Heat."},
  }
  for id,v in pairs(foci) do
    local f=D.foci[id]; f.name=v[1];f.role=v[2];f.capacity=v[3];f.interval=v[4];f.echoCount=v[5];f.summary=v[6];f.quirk=v[6]
    f.logicCostMultiplier=nil;f.reservoir=180;f.charge=32;f.strainLimit=90;f.cooling=22
    f.pairs="Works with every element. Compare full spell cost, range and area."
    f.overloadText="Overload: pauses 1.8 seconds and "..({needle_engine="fires a safe bolt.",surveyor="fires a safe beam.",bell="pushes nearby enemies.",mortar_reliquary="creates a safe blast.",shield="restores 22 shield.",choir="restores 12 shield.",mirror="releases two safe blasts."})[id]
  end
  D.foci.needle_engine.reservoir=100
  D.foci.bell.areaMultiplier=1.30
  D.foci.mortar_reliquary.remoteArea=1.35
  D.foci.choir.summonCasts=6
  D.foci.choir.reservoir=260
  -- Personal rules remain useful when the starting Focus is replaced.
  local weavers={
    mara={"Spellwright","surveyor",{"seek","needle"},"Modifiers cost 25% less Mana. Build flexible spells.",{}},
    ivo={"Brawler","bell",{"wind","pulse"},"Hits within 130 units deal 25% more damage.",{ward=20}},
    sen={"Alchemist","surveyor",{"brine","needle","on_hit","storm","pulse"},"Changing an enemy's element deals 20% more damage; once per 0.5 seconds.",{}},
    orra={"Firestarter","needle_engine",{"ember","needle"},"Hits against burning enemies deal 25% more damage.",{}},
    pell={"Summoner","choir",{"familiar","needle"},"Summoned spells deal 25% more damage.",{}},
    vey={"Guardian","shield",{"ward","needle"},"Excess shield restoration adds up to 20 damage to the next spell's first hit.",{maxHp=80,ward=35}},
    kest={"Repeater","mirror",{"needle"},"Extra Repeat and Echo casts cost 25% less Mana and Heat.",{}},
    nera={"Ice Mage","mortar_reliquary",{"frost","mortar","on_hit","force","pulse"},"Ice builds freeze 50% faster; Earth shatters deal 105% bonus damage.",{}},
  }
  for id,v in pairs(weavers) do local w=D.weavers[id];w.title=v[1];w.focus=v[2];w.runes=v[3];w.desc=v[4];w.runtimeDesc=v[4];w.mods=v[5] end
end
