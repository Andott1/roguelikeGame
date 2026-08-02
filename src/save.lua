local U = require("src.util")

local Save = {}

local function serialize(value, indent)
  indent = indent or ""
  local kind = type(value)
  if kind == "number" or kind == "boolean" then return tostring(value) end
  if kind == "string" then return string.format("%q", value) end
  if kind ~= "table" then return "nil" end
  local parts = {"{"}
  local nextIndent = indent .. "  "
  for k, v in U.stablePairs(value) do
    local key
    if type(k) == "number" then key = "[" .. k .. "]" else key = "[" .. string.format("%q", k) .. "]" end
    parts[#parts + 1] = "\n" .. nextIndent .. key .. "=" .. serialize(v, nextIndent) .. ","
  end
  parts[#parts + 1] = "\n" .. indent .. "}"
  return table.concat(parts)
end

function Save.defaults()
  return {
    version=1,
    emberThread=0,
    unlockedWeavers={mara=true,ivo=true,sen=true,orra=true,pell=true,vey=true,kest=true,nera=true},
    unlockedFoci={},
    unlockedRunes={},
    unlockedArenas={foundry=true,archive=true,garden=true},
    codex={reactions={},masterworks={},enemies={}},
    settings={master=0.75,music=0.45,effects=0.75,playerEffects=0.72,shake=0.35,uiScale=1.0,gameSpeed=1.0,dangerArm=1.0,colorMode=1,damageNumbers="aggregate",enemyHealth=1.0,enemyDamage=1.0,enemySpeed=1.0,aetherConversion=0.40,flashes=1.0},
    stats={runs=0,wins=0,bestSurge=0},
    tutorialSeen=false,
  }
end

function Save.loadProfile()
  local profile = Save.defaults()
  if love.filesystem.getInfo("profile.lua") then
    local chunk = love.filesystem.load("profile.lua")
    if chunk then
      local ok, loaded = pcall(chunk)
      if ok and type(loaded) == "table" then
        for k, v in pairs(loaded) do
          if k=="settings" and type(v)=="table" then
            for setting,value in pairs(v) do profile.settings[setting]=value end
          else profile[k]=v end
        end
      end
    end
  end
  return profile
end

function Save.writeProfile(profile)
  return love.filesystem.write("profile.lua", "return " .. serialize(profile))
end

function Save.writeRun(run)
  return love.filesystem.write("run.lua", "return " .. serialize(run))
end

function Save.loadRun()
  if not love.filesystem.getInfo("run.lua") then return nil end
  local chunk = love.filesystem.load("run.lua")
  if not chunk then return nil end
  local ok, run = pcall(chunk)
  return ok and type(run) == "table" and run or nil
end

function Save.clearRun()
  if love.filesystem.getInfo("run.lua") then love.filesystem.remove("run.lua") end
end

return Save
