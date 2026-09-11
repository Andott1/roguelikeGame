local U = require("src.util")

local Save = {}
local memoryStore

-- Tests use a session-local store, including profile loading and shutdown.
function Save.useMemory(store)
  local previous=memoryStore
  memoryStore=store
  return previous
end

local function exists(path)
  if memoryStore then return memoryStore[path]~=nil end
  return love.filesystem.getInfo(path)~=nil
end

local function loadTable(path)
  if not exists(path) then return nil end
  local ok,chunk=pcall(function()
    if memoryStore then return loadstring(memoryStore[path]) end
    return love.filesystem.load(path)
  end)
  if not ok or not chunk then return nil end
  setfenv(chunk,{})
  local loaded,value=pcall(chunk)
  return loaded and type(value)=="table" and value or nil
end

local function write(path,bytes)
  if memoryStore then memoryStore[path]=bytes; return true end
  return love.filesystem.write(path,bytes)
end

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
    settings={master=0.75,music=0.45,effects=0.75,playerEffects=0.72,shake=0.35,uiScale=1.0,gameSpeed=1.0,dangerArm=1.0,colorMode=1,damageNumbers="aggregate",enemyHealth=1.0,enemyDamage=1.0,enemySpeed=1.0,aetherConversion=0.40,flashes=1.0,displayMode="windowed"},
    stats={runs=0,wins=0,bestSurge=0},
    tutorialSeen=false,
  }
end

function Save.loadProfile()
  local profile = Save.defaults()
  local loaded=loadTable("profile.lua")
  if loaded then
    for k, v in pairs(loaded) do
      if k=="settings" and type(v)=="table" then
        for setting,value in pairs(v) do profile.settings[setting]=value end
      else profile[k]=v end
    end
  end
  return profile
end

function Save.writeProfile(profile)
  return write("profile.lua", "return " .. serialize(profile))
end

function Save.writeRun(run)
  return write("arena-v2.lua", "return " .. serialize(run))
end

-- Incompatible expedition state never shares the legacy run namespace.
function Save.writeExpedition(snapshot)
  return write("expedition.lua", "return " .. serialize(snapshot))
end

function Save.loadExpedition()
  return loadTable("expedition.lua")
end

function Save.loadRun()
  return loadTable("arena-v2.lua")
end

function Save.clearRun()
  if memoryStore then memoryStore["arena-v2.lua"]=nil; return true end
  if exists("arena-v2.lua") then return love.filesystem.remove("arena-v2.lua") end
  return true
end

return Save
