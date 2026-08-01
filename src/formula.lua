local Data = require("src.data")
local U = require("src.util")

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

function Formula.compile(entries, focusData, playerStats)
  local result = {
    valid = false,
    errors = {},
    form = nil,
    element = nil,
    vectors = {},
    utilities = {},
    trigger = nil,
    payload = {element=nil, vectors={}, utilities={}, form=nil, condition=nil},
    condition = nil,
    repeatCount = 1,
    mana = 0,
    strain = 0,
    damage = 0,
    area = 1,
    reach = 1,
    projectileCount = 1,
    pierce = 0,
    ranks = {},
    ids = {},
  }
  local inPayload = false
  local seenForm = false
  for _, entry in ipairs(entries or {}) do
    local id, rank = runeId(entry), runeRank(entry)
    local rune = Data.runes[id]
    if rune then
      result.ids[#result.ids + 1] = id
      result.ranks[id] = math.max(result.ranks[id] or 0, rank)
      result.mana = result.mana + ranked(rune.mana, rank)
      result.strain = result.strain + ranked(rune.strain, rank)
      result.damage = result.damage + ranked(rune.damage, rank)
      if rune.class == "logic" and (rune.logic == "on_hit" or rune.logic == "on_kill" or rune.logic == "on_expire" or rune.logic == "on_overload") then
        result.trigger = rune.logic
        inPayload = true
      elseif rune.class == "logic" and rune.logic == "repeat" then
        result.repeatCount = result.repeatCount + math.max(1, math.floor(ranked(rune.amount or 1, rank)))
      elseif rune.class == "logic" and rune.logic == "if_wet" then
        if inPayload then result.payload.condition = "wet" else result.condition = "wet" end
      elseif rune.class == "logic" and rune.logic == "every_sixth" then
        result.condition = "sixth"
      elseif rune.class == "form" then
        if inPayload then
          result.payload.form = result.payload.form or rune.form
        elseif not seenForm then
          result.form = rune.form
          seenForm = true
        else
          result.payload.form = result.payload.form or rune.form
        end
      elseif rune.class == "element" then
        if inPayload then result.payload.element = rune.element else result.element = rune.element end
      elseif rune.class == "vector" then
        local target = inPayload and result.payload.vectors or result.vectors
        target[rune.vector] = (target[rune.vector] or 0) + ranked(rune.amount or 1, rank)
      elseif rune.class == "utility" then
        local target = inPayload and result.payload.utilities or result.utilities
        target[rune.utility] = (target[rune.utility] or 0) + ranked(rune.amount or 1, rank)
      end
    else
      result.errors[#result.errors + 1] = "Unknown Rune: " .. tostring(id)
    end
  end

  if not result.form and next(result.utilities) then result.form = "utility" end
  if not result.form then result.errors[#result.errors + 1] = "Formula needs a Form or executable Utility." end
  if result.trigger and not result.payload.element and not result.payload.form and not next(result.payload.utilities) then
    result.errors[#result.errors + 1] = "Trigger needs a payload after it."
  end
  if focusData and #entries > focusData.capacity then
    result.errors[#result.errors + 1] = "Formula exceeds Focus capacity."
  end

  result.projectileCount = 1 + math.floor(result.vectors.split or 0)
  result.pierce = math.floor(result.vectors.pierce or 0)
  result.area = (1 + 0.25 * (result.vectors.wide or 0)) * (1 + ((playerStats and playerStats.area) or 0))
  result.reach = (1 + ((playerStats and playerStats.reach) or 0))
  if focusData and focusData.quirk:find("area") then result.area = result.area * 1.25 end
  if focusData and focusData.quirk:find("reaction") then result.reactionPower = 1.30 else result.reactionPower = 1 end
  result.valid = #result.errors == 0
  result.damage = math.max(1, result.damage) * (1 + ((playerStats and playerStats.power) or 0))
  result.mana = math.max(1, result.mana)
  result.strain = math.max(1, result.strain)
  return result
end

function Formula.name(compiled)
  if not compiled or not compiled.valid then return "Broken Formula" end
  local parts = {}
  if compiled.vectors.seek then parts[#parts + 1] = "Seeking" end
  if compiled.vectors.split then parts[#parts + 1] = "Split" end
  if compiled.element then parts[#parts + 1] = compiled.element:gsub("^%l", string.upper) end
  parts[#parts + 1] = (compiled.form or "utility"):gsub("^%l", string.upper)
  if compiled.trigger then parts[#parts + 1] = "+ " .. compiled.trigger:gsub("_", " ") end
  return table.concat(parts, " ")
end

function Formula.describe(compiled)
  if not compiled.valid then return table.concat(compiled.errors, " ") end
  local out = {
    string.format("%s | %.0f power | %.0f mana | %.0f strain", Formula.name(compiled), compiled.damage, compiled.mana, compiled.strain)
  }
  if compiled.projectileCount > 1 then out[#out + 1] = compiled.projectileCount .. " projectiles" end
  if compiled.pierce > 0 then out[#out + 1] = compiled.pierce .. " pierce" end
  if compiled.trigger then out[#out + 1] = compiled.trigger:gsub("_", " ") .. " payload" end
  return table.concat(out, " · ")
end

function Formula.has(compiled, id)
  for _, runeIdValue in ipairs(compiled.ids or {}) do if runeIdValue == id then return true end end
  return false
end

function Formula.masterworkEligibility(compiled, principles, evidence)
  if not compiled or not compiled.valid then return nil end
  local formRank, elementRank = 0, 0
  for id, rank in pairs(compiled.ranks) do
    local r = Data.runes[id]
    if r.class == "form" and r.form == compiled.form then formRank = math.max(formRank, rank) end
    if r.class == "element" and r.element == compiled.element then elementRank = math.max(elementRank, rank) end
  end
  if formRank < 4 or elementRank < 4 then return nil end
  for id, masterwork in pairs(Data.masterworks) do
    if masterwork.form == compiled.form and masterwork.element == compiled.element and principles[masterwork.principle] and evidence[compiled.element] then
      return id, masterwork
    end
  end
  return nil
end

function Formula.validateAll()
  local errors = {}
  for _, id in ipairs(Data.runeOrder) do
    if not Data.runes[id] then errors[#errors + 1] = "Missing Rune " .. id end
  end
  for _, id in ipairs(Data.focusOrder) do
    if not Data.foci[id] then errors[#errors + 1] = "Missing Focus " .. id end
  end
  for _, id in ipairs(Data.weaverOrder) do
    local w = Data.weavers[id]
    if not w then
      errors[#errors + 1] = "Missing Weaver " .. id
    else
      local compiled = Formula.compile(w.runes, Data.foci[w.focus], {})
      if not compiled.valid then errors[#errors + 1] = "Invalid starter for " .. id .. ": " .. table.concat(compiled.errors, ", ") end
    end
  end
  return errors
end

return Formula

