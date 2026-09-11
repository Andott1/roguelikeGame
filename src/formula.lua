local Data = require("src.data")

local Formula = {}

local function runeId(entry)
  return type(entry) == "table" and entry.id or entry
end

local function runeRank(entry)
  return type(entry) == "table" and (entry.rank or 1) or 1
end

local function ranked(value, rank)
  if not value then return 0 end
  return value * (1 + (rank - 1) * 0.34)
end

local function title(value)
  return (value or ""):gsub("_", " "):gsub("^%l", string.upper)
end

local triggerNames = {
  on_hit="On hit",
  on_kill="On kill",
  on_expire="When the cast ends",
  on_overload="On overload",
}

local formActions = {
  needle="fires a ranged shot",
  pulse="hits enemies around you",
  mortar="lobs an area shot",
  blade="cuts enemies around you",
  beam="pierces enemies in a line",
  familiar="sends out a short-lived helper",
  utility="uses its support effects",
}

local function pushStep(target, rune)
  target[#target+1] = rune.name
end

function Formula.compile(entries, focusData, playerStats)
  local result = {
    valid=false, errors={}, form=nil, element=nil, vectors={}, utilities={}, trigger=nil,
    payload={element=nil,chainElement=nil,vectors={},utilities={},form=nil,condition=nil,damage=0,chainRuneDamage=0,steps={}},
    condition=nil, repeatCount=1, mana=0, strain=0, damage=0, area=1, reach=1,
    projectileCount=1, pierce=0, ranks={}, ids={}, steps={}, reactionPower=1,
    utilityRadius=1, forcePower=1, familiarDuration=1,
    range=0,
  }
  local inPayload=false
  local seenForm=false

  for _,entry in ipairs(entries or {}) do
    local id,rank=runeId(entry),runeRank(entry)
    local rune=Data.runes[id]
    if not rune then
      result.errors[#result.errors+1]="Unknown Rune: "..tostring(id)
    else
      result.ids[#result.ids+1]=id
      result.ranks[id]=math.max(result.ranks[id] or 0,rank)
      local costScale=(focusData and rune.class=="logic" and focusData.logicCostMultiplier) or 1
      result.mana=result.mana+ranked(rune.mana,rank)*costScale
      result.strain=result.strain+ranked(rune.strain,rank)*costScale

      local isTrigger=rune.class=="logic" and (rune.logic=="on_hit" or rune.logic=="on_kill" or rune.logic=="on_expire" or rune.logic=="on_overload")
      if isTrigger then
        result.trigger=rune.logic
        inPayload=true
      elseif rune.class=="logic" and rune.logic=="repeat" then
        result.repeatCount=result.repeatCount+math.max(1,math.floor(ranked(rune.amount or 1,rank)))
        pushStep(inPayload and result.payload.steps or result.steps,rune)
      elseif rune.class=="logic" and rune.logic=="if_wet" then
        if inPayload then
          result.payload.condition="wet"
        elseif seenForm then
          -- A condition after an action starts an implicit on-hit payload.
          result.trigger="on_hit"
          result.payload.condition="wet"
          inPayload=true
        else
          result.errors[#result.errors+1]="Place If Wet after the main Attack."
        end
      elseif rune.class=="logic" and rune.logic=="every_sixth" then
        result.condition="sixth"
        pushStep(inPayload and result.payload.steps or result.steps,rune)
      elseif rune.class=="form" then
        if inPayload then
          result.payload.form=result.payload.form or rune.form
          result.payload.damage=result.payload.damage+ranked(rune.damage,rank)
          pushStep(result.payload.steps,rune)
        elseif not seenForm then
          result.form=rune.form
          seenForm=true
          result.damage=result.damage+ranked(rune.damage,rank)
          pushStep(result.steps,rune)
        else
          result.payload.form=result.payload.form or rune.form
          result.payload.damage=result.payload.damage+ranked(rune.damage,rank)
          pushStep(result.payload.steps,rune)
        end
      elseif rune.class=="element" then
        if inPayload then
          if result.payload.element and (result.payload.vectors.chain or 0)>0 then
            result.payload.chainElement=rune.element
            result.payload.chainRuneDamage=result.payload.chainRuneDamage+ranked(rune.damage,rank)
          else
            result.payload.element=rune.element
            result.payload.damage=result.payload.damage+ranked(rune.damage,rank)
          end
          pushStep(result.payload.steps,rune)
        else
          if result.element then result.errors[#result.errors+1]="Place a Trigger before adding a second Effect." end
          result.element=rune.element
          result.damage=result.damage+ranked(rune.damage,rank)
          pushStep(result.steps,rune)
        end
      elseif rune.class=="vector" then
        local target=inPayload and result.payload.vectors or result.vectors
        target[rune.vector]=(target[rune.vector] or 0)+ranked(rune.amount or 1,rank)
        pushStep(inPayload and result.payload.steps or result.steps,rune)
      elseif rune.class=="utility" then
        local target=inPayload and result.payload.utilities or result.utilities
        local amount=ranked(rune.amount or 1,rank)
        if rune.utility=="ward" and focusData then amount=amount*(focusData.wardMultiplier or 1) end
        if rune.utility=="repel" and focusData then amount=amount*(focusData.forceMultiplier or 1) end
        target[rune.utility]=(target[rune.utility] or 0)+amount
        pushStep(inPayload and result.payload.steps or result.steps,rune)
      end
    end
  end

  if not result.form and next(result.utilities) then result.form="utility" end
  if not result.form then result.errors[#result.errors+1]="Add an Attack Rune or a Support Rune that can cast alone." end
  if result.payload.form and not result.trigger then result.errors[#result.errors+1]="Place a Trigger before adding a second Attack." end
  if result.trigger and not result.payload.element and not result.payload.form and not next(result.payload.utilities) then
    result.errors[#result.errors+1]="Add an Effect, Attack, or Support Rune after the Trigger."
  end
  if focusData and #entries>focusData.capacity then result.errors[#result.errors+1]="This Focus has no free sockets." end

  local projectileForm=result.form=="needle" or result.form=="mortar" or result.form=="familiar"
  for _,vector in ipairs({"split","seek","return","orbit","spiral"}) do
    if result.vectors[vector] and not projectileForm then result.errors[#result.errors+1]=title(vector).." works with Bolt or Bomb." end
  end
  if result.vectors.pierce and not (projectileForm or result.form=="beam") then result.errors[#result.errors+1]="Pierce works with Bolt, Bomb, or Beam." end
  if result.vectors.chain then result.errors[#result.errors+1]="Place Chain after a Trigger or If Wet." end

  local statPower=1+((playerStats and playerStats.power) or 0)
  result.projectileCount=1+math.floor(result.vectors.split or 0)
  result.pierce=math.floor(result.vectors.pierce or 0)
  result.area=(1+0.25*(result.vectors.wide or 0))*(1+((playerStats and playerStats.area) or 0))
  result.reach=1+((playerStats and playerStats.reach) or 0)
  if focusData then
    result.area=result.area*(focusData.areaMultiplier or 1)
    result.reach=result.reach*(focusData.reachMultiplier or 1)
    result.reactionPower=focusData.reactionMultiplier or 1
    result.utilityRadius=focusData.utilityRadiusMultiplier or 1
    result.forcePower=focusData.forceMultiplier or 1
    result.familiarDuration=focusData.familiarDurationMultiplier or 1
    result.payload.areaMultiplier=focusData.payloadAreaMultiplier or 1
  else
    result.payload.areaMultiplier=1
  end
  result.reactionPower=result.reactionPower*(1+((playerStats and playerStats.alchemy) or 0))
  local baseRanges={needle=470,mortar=340,familiar=410,beam=460,pulse=86,blade=68}
  result.range=baseRanges[result.form] or 0
  if result.form=="needle" or result.form=="mortar" or result.form=="beam" then result.range=result.range*result.reach
  elseif result.form=="familiar" then result.range=result.range*result.reach*result.familiarDuration
  elseif result.form=="pulse" or result.form=="blade" then result.range=result.range*result.area end
  if result.form=="needle" or result.form=="mortar" or result.form=="familiar" then result.range=math.min(result.range,760) end
  result.damage=math.max(1,result.damage)*statPower
  local payloadScale=statPower*(focusData and focusData.payloadDamageMultiplier or 1)
  result.payload.damage=math.max(result.payload.element and 7 or 1,result.payload.damage)*payloadScale
  result.payload.chainDamage=result.payload.chainElement and math.max(7,result.payload.chainRuneDamage)*payloadScale or result.payload.damage*0.72
  result.mana=math.max(1,result.mana)
  result.strain=math.max(1,result.strain)
  result.valid=#result.errors==0
  return result
end

function Formula.compileProgram(entries,focus,stats)
  return require("src.spell_program").compile(entries,focus,stats,Formula.compile)
end

function Formula.name(compiled)
  if compiled and compiled.version==2 then return compiled.valid and compiled.name or "Incomplete spell" end
  if not compiled or not compiled.valid then return "Incomplete formula" end
  local base=table.concat(compiled.steps," > ")
  if compiled.trigger then
    local trigger=compiled.payload.condition=="wet" and "If target is Wet" or (triggerNames[compiled.trigger] or title(compiled.trigger))
    return base.." > "..trigger..": "..table.concat(compiled.payload.steps," > ")
  end
  return base
end

function Formula.explain(compiled)
  if compiled and compiled.version==2 then return compiled.valid and ("Costs the full tree up front, including conditional branches. "..compiled.actions.." bounded actions. Basic spells are safe; Dangerous fields can hurt you.") or table.concat(compiled.errors," ") end
  if not compiled or not compiled.valid then return compiled and table.concat(compiled.errors," ") or "Incomplete formula." end
  local sentence="This Focus "..(formActions[compiled.form] or "casts")
  if compiled.element then sentence=sentence.." and applies "..title(compiled.element) end
  sentence=sentence.."."
  if compiled.utilities.ward then sentence=sentence..string.format(" It restores %.0f Shield.",compiled.utilities.ward) end
  if compiled.utilities.repel then sentence=sentence.." It pushes nearby enemies away." end
  if compiled.utilities.magnetize then sentence=sentence.." It pulls nearby Aether toward you." end
  if compiled.utilities.transmute then sentence=sentence.." It converts nearby hostile ground to your control." end
  if compiled.utilities.excavate then sentence=sentence..string.format(" It deals %.0f damage to nearby enemies on Acid or enemy ground.",compiled.utilities.excavate) end
  if compiled.utilities.oil_bloom then sentence=sentence.." It leaves Oil at the cast point." end
  if compiled.repeatCount>1 then sentence=sentence.." It casts "..compiled.repeatCount.." times." end
  if compiled.vectors.seek then sentence=sentence.." It steers toward nearby enemies." end
  if compiled.vectors.orbit then sentence=sentence.." It curves around you before flying outward." end
  if compiled.projectileCount>1 then sentence=sentence.." It fires "..compiled.projectileCount.." shots." end
  if compiled.pierce>0 then sentence=sentence.." Each shot can hit "..(compiled.pierce+1).." targets." end
  if compiled.vectors["return"] then sentence=sentence.." The shot returns after half its range." end
  if compiled.vectors.wide then sentence=sentence.." Its hit area is larger." end
  if compiled.range>0 then
    if compiled.form=="pulse" or compiled.form=="blade" then sentence=sentence..string.format(" It reaches %.0f units from you.",compiled.range)
    else sentence=sentence..string.format(" It ends after %.0f units.",compiled.range) end
  end
  if compiled.trigger then
    local condition=compiled.payload.condition=="wet" and " When a hit target is Wet," or (" "..(triggerNames[compiled.trigger] or title(compiled.trigger))..",")
    sentence=sentence..condition
    if compiled.payload.element then sentence=sentence.." "..title(compiled.payload.element).." strikes that target" end
    if compiled.payload.form then sentence=sentence.." it casts "..title(compiled.payload.form) end
    if compiled.payload.utilities.ward then sentence=sentence..string.format(" it restores %.0f Shield",compiled.payload.utilities.ward) end
    if compiled.payload.utilities.repel then sentence=sentence.." it pushes nearby enemies" end
    if compiled.payload.utilities.excavate then sentence=sentence..string.format(" it deals %.0f ground damage",compiled.payload.utilities.excavate) end
    local jumps=math.floor(compiled.payload.vectors.chain or 0)
    if jumps>0 then
      sentence=sentence..", then Chain jumps to up to "..jumps.." nearby target"..(jumps==1 and "" or "s")
      if compiled.payload.chainElement then sentence=sentence.." and applies "..title(compiled.payload.chainElement).." to each" end
    end
    sentence=sentence.."."
  end
  return sentence
end

function Formula.describe(compiled)
  if not compiled.valid then return table.concat(compiled.errors," ") end
  local parts={string.format("%.0f damage",compiled.damage),string.format("%.0f Mana",compiled.mana),string.format("%.0f Heat",compiled.strain)}
  if compiled.projectileCount>1 then parts[#parts+1]=compiled.projectileCount.." shots" end
  if compiled.pierce>0 then parts[#parts+1]="hits "..(compiled.pierce+1).." targets" end
  if compiled.trigger then parts[#parts+1]=string.format("trigger: %.0f damage",compiled.payload.damage) end
  if compiled.range>0 then parts[#parts+1]=string.format("%.0f range",compiled.range) end
  return table.concat(parts," · ")
end

function Formula.has(compiled,id)
  for _,runeIdValue in ipairs(compiled.ids or {}) do if runeIdValue==id then return true end end
  return false
end

function Formula.masterworkEligibility(compiled,principles,evidence)
  if not compiled or not compiled.valid then return nil end
  local formRank,elementRank=0,0
  for id,rank in pairs(compiled.ranks) do
    local r=Data.runes[id]
    if r.class=="form" and r.form==compiled.form then formRank=math.max(formRank,rank) end
    if r.class=="element" and r.element==compiled.element then elementRank=math.max(elementRank,rank) end
  end
  if formRank<4 or elementRank<4 then return nil end
  for id,masterwork in pairs(Data.masterworks) do
    if masterwork.form==compiled.form and masterwork.element==compiled.element and principles[masterwork.principle] and evidence[compiled.element] then return id,masterwork end
  end
  return nil
end

function Formula.validateAll()
  local errors={}
  for _,id in ipairs(Data.runeOrder) do if not Data.runes[id] then errors[#errors+1]="Missing Rune "..id end end
  for _,id in ipairs(Data.focusOrder) do if not Data.foci[id] then errors[#errors+1]="Missing Focus "..id end end
  for _,id in ipairs(Data.weaverOrder) do
    local w=Data.weavers[id]
    if not w then
      errors[#errors+1]="Missing Weaver "..id
    else
      local compiled=Formula.compileProgram(w.runes,Data.foci[w.focus],{})
      if not compiled.valid then errors[#errors+1]="Invalid starter for "..id..": "..table.concat(compiled.errors,", ") end
    end
  end
  return errors
end

return Formula
