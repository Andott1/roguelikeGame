local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local Materials = require("src.materials")
local Save = require("src.save")
local UI = require("src.ui")
local Audio = require("src.audio")
local Assets = require("src.assets")
local Combat = require("src.combat")
local Forge = require("src.forge")
local FoundryMap = require("src.foundry_map")
local Expedition = require("src.expedition")
local ExpeditionView = require("src.expedition_view")

local Game = {}
Game.__index = Game

local runeJobs={form="ATTACK",element="EFFECT",vector="MODIFIER",logic="TRIGGER",utility="SUPPORT"}

local function hasArg(args, wanted)
  for _,v in ipairs(args or {}) do if v==wanted then return true end end
  return false
end

local insightStats = {
  {id="power",name="Power",amount=0.10,short="All Focus damage +10%."},
  {id="haste",name="Haste",amount=0.10,short="Focus cooldowns resolve 10% faster."},
  {id="area",name="Area",amount=0.10,short="Pulse radius, blast radius, and beam width +10%."},
  {id="reach",name="Reach",amount=0.10,short="Projectile maximum range and Beam length +10%."},
  {id="armor",name="Armor",amount=10,short="Add 10 Armor to reduce incoming Health damage."},
  {id="magnet",name="Magnet",amount=0.10,short="Aether attraction radius +10%."},
  {id="stability",name="Stability",amount=0.10,short="Heat cooling and Max Heat +10%."},
  {id="speed",name="Speed",amount=0.10,short="Weaver movement speed +10%."},
}

local reactionDetails = {
  burning_oil="Fire ignites explicitly placed Oil. Ordinary owned fire is safe.",
  steam="Historical material reaction; ordinary Water and Fire hits do not make pools.",
  freeze="Ice builds freeze faster on Wet targets. Earth consumes freeze for a burst.",
  conduction="Lightning from a Wet enemy arcs to up to two nearby enemies without recursive arcs.",
  corrosion="Acid increases later hits by up to 30%. Use Field to leave an area.",
  shatter="Earth consumes freeze for a 65% damage bonus; Nera strengthens this payoff.",
  rime_cloud="Historical material reaction; ordinary Ice is a target effect.",
}

local function ranked(value,rank)
  return (value or 0)*(1+((rank or 1)-1)*0.34)
end

local function armorReduction(armor)
  return U.clamp(armor/(armor+100),0,0.65)
end

function Game.new(args)
  local verification=os.getenv("CINDERWEAVE_TEST")=="1" or hasArg(args,"--test")
  for _,suffix in ipairs({"","_FORGE","_SETUP","_UI","_TITLE","_WORLD","_BOSS","_VFX","_TOOLTIP","_HIRES","_INTEGRITY","_EXPEDITION","_FOUNDATION"}) do
    verification=verification or os.getenv("CINDERWEAVE_SMOKE"..suffix)=="1"
  end
  if verification then Save.useMemory({}) end
  local self=setmetatable({state="title",previousState=nil,settingsReturnState=nil,buttons={},profile=Save.loadProfile(),run=nil,combat=nil,forge=nil,levelChoices=nil,result=nil,showFocus=false,helpPage=1,setup={weaver=1,arena=1,temper=0,mode="standard",contract=1,blueprint="storm"},scale=1,offsetX=0,offsetY=0,args=args or {}},Game)
  self.assets=Assets.new()
  UI.setSkin(self.assets.uiTexture)
  self.audio=Audio.new(self.profile.settings)
  self:resize(love.graphics.getDimensions())
  if os.getenv("CINDERWEAVE_TEST") ~= "1" and (self.profile.settings.displayMode or "windowed") ~= "windowed" then self:applyDisplayMode(self.profile.settings.displayMode) end
  if os.getenv("CINDERWEAVE_TEST") == "1" or hasArg(args,"--test") then self:runSelfTests(); love.event.quit(0) end
  if os.getenv("CINDERWEAVE_SMOKE_EXPEDITION") == "1" then
    self:openExpedition()
    local scene=os.getenv("CINDERWEAVE_EXPEDITION_SCENE") or "field"
    if scene~="setup" then self.expedition:start(1729) end
    if scene=="boss" or scene=="shelter" or scene=="result" then
      self.expedition:beginBoss()
      self.expedition:update(2.1,{x=0,y=0})
      if scene=="shelter" then self.expedition:clearBoss()
      elseif scene=="result" then
        self.expedition.run.front=3; self.expedition.run.activeTime=795
        self.expedition.run.player.x=12800+5856
        self.expedition:finish(true,"All three gates cleared")
      end
    end
    self.smokeTimer=0; self.smokeFile="smoke-expedition-"..scene..".png"
  elseif os.getenv("CINDERWEAVE_SMOKE_FOUNDATION") == "1" then
    self.setup.arena=2;self:newRun();self.run.practice=true
    self.run.foci={}
    local kits={{"mortar_reliquary",{"acid","field"}},{"choir",{"familiar","needle"}},{"mirror",{"brine","needle","on_hit","storm","pulse"}}}
    for i,kit in ipairs(kits) do
      local f={id=kit[1],runes={},mana=Data.foci[kit[1]].reservoir,strain=0,cooldown=0}
      for _,id in ipairs(kit[2]) do f.runes[#f.runes+1]={id=id,rank=1} end
      self.run.foci[i]=f
    end
    self.combat:refreshFoci()
    for i=1,3 do local e=self.combat:spawnEnemy("ashling",self.run.player.x+70+i*25,self.run.player.y+50,false);e.hp=10000;e.maxHp=10000;e.speed=0 end
    self.smokeTimer=0;self.smokeFile="smoke-foundation.png"
  elseif os.getenv("CINDERWEAVE_SMOKE") == "1" then
    self.setup.weaver=3
    self.setup.arena=1
    self:newRun()
    self.run.wave=6
    self.combat:startWave(6)
    self.smokeTimer=0
    self.smokeFile="smoke-combat.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_FORGE") == "1" then
    self:openTestChamber()
    self.forge.selectedFocus=2
    self.run.foci[2].runes={}
    for _,id in ipairs({"brine","needle","on_hit","double_cast","wind","pulse","ember","field"}) do self.run.foci[2].runes[#self.run.foci[2].runes+1]={id=id,rank=1} end
    self.combat:refreshFoci()
    self.forge:runSpellTest();self.forge.showTrace=true
    self.forge.inspectorMode=os.getenv("CINDERWEAVE_FORGE_INSPECTOR") or "payload"
    self.forge.showTrace=false
    self.forge.forgeView=os.getenv("CINDERWEAVE_FORGE_VIEW") or "build"
    if os.getenv("CINDERWEAVE_SATCHEL_MERGE")=="1" then
      self.run.inventory={}
      for _,id in ipairs({"needle","ember","frost","storm","acid"}) do for _=1,4 do self.run.inventory[#self.run.inventory+1]={id=id,rank=1} end end
      self.forge.inspectorMode="merge";self.forge.padActive=true;self.forge.padId="merge_satchel"
    elseif os.getenv("CINDERWEAVE_SATCHEL_MERGE")=="single" then
      self.run.inventory={{id="needle",rank=2},{id="needle",rank=1},{id="needle",rank=1},{id="needle",rank=2}}
      self.forge.inspectorMode="details";self.forge.padActive=true;self.forge.padId="inventory:2"
    end
    if self.forge.forgeView=="foci" then
      self.run.reserveFoci={U.copy(self.run.foci[2]),U.copy(self.run.foci[1])}
      self.run.reserveFoci[1].purchasePrice=32
      self.forge.storageSelection={kind="reserve",index=1};self.forge.swapReserve=1
      self.forge.padActive=true;self.forge.padId="storage:equipped:1"
    end
    if os.getenv("CINDERWEAVE_FORGE_STRESS")=="1" then
      self.run.foci[2].id="mortar_reliquary";self.run.foci[2].runes={}
      for i=1,12 do self.run.foci[2].runes[i]={id="ward",rank=4} end
      self.combat:refreshFoci()
    end
    if os.getenv("CINDERWEAVE_FORGE_UPGRADE")=="1" then
      self.run.foci[2].runes={{id="ember",rank=1},{id="needle",rank=2}}
      self.run.inventory={{id="needle",rank=1},{id="needle",rank=1},{id="ember",rank=1}}
      self.forge.selectedSlot=2;self.forge.inspectorMode="details"
      self.combat:refreshFoci()
    end
    if os.getenv("CINDERWEAVE_FORGE_WIDTH")=="1920" then
      love.window.setMode(1920,1080,{resizable=true,vsync=0});self:resize(love.graphics.getDimensions())
    end
    if os.getenv("CINDERWEAVE_FORGE_MERGE")=="1" then
      self.run.foci[2].runes[2].rank=2
      table.insert(self.run.inventory,1,{id="needle",rank=2});self.forge.selectedRune=1
      self.forge.selectedSlot=2;self.forge.inspectorMode="details"
      self.combat:refreshFoci()
      love.window.setMode(1920,1080,{resizable=true,vsync=0});self:resize(love.graphics.getDimensions())
      love.mouse.setPosition(451,469)
    end
    self.smokeTimer=0
    self.smokeFile="smoke-forge.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_INTEGRITY") == "1" then
    self:newRun()
    self:openForge(self.combat)
    self.smokeTimer=0
    self.smokeFile="smoke-integrity.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_SETUP") == "1" then
    self.state="setup"
    if os.getenv("CINDERWEAVE_SETUP_WIDTH")=="1920" then love.window.setMode(1920,1080,{resizable=true,vsync=0});self:resize(love.graphics.getDimensions()) end
    if os.getenv("CINDERWEAVE_SETUP_MENU") then self:openSetupMenu(os.getenv("CINDERWEAVE_SETUP_MENU"));self.setupKeyboard=true end
    self.smokeTimer=0
    self.smokeFile="smoke-setup.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_UI") == "1" then
    self.state="settings"
    self.smokeTimer=0
    self.smokeFile="smoke-ui.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_TITLE") == "1" then
    self.state="title"
    self.smokeTimer=0
    self.smokeFile="smoke-title.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_WORLD") == "1" then
    self.setup.weaver=6
    self.setup.arena=3
    self:newRun()
    self.run.wave=6
    self.combat:startWave(6)
    self.smokeTimer=0
    self.smokeFile="smoke-world.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_BOSS") == "1" then
    self.setup.weaver=2
    self.setup.arena=2
    self:newRun()
    self.run.wave=12
    self.combat:startWave(12)
    self.smokeTimer=0
    self.smokeFile="smoke-boss.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_VFX") == "1" then
    self.setup.weaver=3
    self.setup.arena=1
    self:newRun()
    self.run.wave=12
    self.combat:startWave(12)
    self.combat.enemies={}
    self.combat:spawnBoss(0.80)
    local boss=self.combat.boss
    boss.x,boss.y,boss.skillClock=760,220,99
    local elite=self.combat:spawnEnemy("guard",355,255,true)
    elite.chargeWindup,elite.chargeDirX,elite.chargeDirY=0.22,1,0.2
    local caster=self.combat:spawnEnemy("scribe",945,430,false)
    caster.attackWindup,caster.attackTargetX,caster.attackTargetY=0.18,640,360
    self.combat.materials:deposit(285,475,"fire",1,"enemy",70)
    self.combat.materials:deposit(510,515,"acid",1,"enemy",75)
    self.combat.materials:deposit(790,505,"water",1,"player",90)
    self.combat.materials:deposit(995,530,"brine",1,"enemy",65)
    self.combat.materials.time=1.0
    self.combat.telegraphs={
      {kind="circle",x=760,y=220,tx=640,ty=360,radius=122,time=0.42,maxTime=1.15,damage=18,owner="enemy",effect="kilnheart",color=C.colors.danger,boss=true},
      {kind="line",x=760,y=220,tx=1060,ty=430,radius=70,time=0.68,maxTime=1.15,damage=18,owner="enemy",effect="kilnheart",color=C.colors.danger,boss=true},
      {kind="cone",x=355,y=255,tx=500,ty=365,radius=70,time=0.86,maxTime=1.15,damage=10,owner="enemy",effect="charge",color=C.colors.danger},
    }
    self.combat.enemyProjectiles={{x=910,y=420,vx=-120,vy=-40,radius=6,damage=8,material="acid",life=5}}
    self.combat:combatBurst("hit_spark",610,340,88,1.0,0)
    self.combat.active=false
    self.smokeTimer=0
    self.smokeFile="smoke-vfx.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_TOOLTIP") == "1" then
    self:openTestChamber()
    self.run.foci[3]={id="shield",runes={{id="ward",rank=1},{id="pulse",rank=1}},mana=Data.foci.shield.reservoir,strain=0,cooldown=0}
    self.combat:refreshFoci()
    self.forge.selectedFocus=3
    love.mouse.setPosition(330,235)
    self.smokeTimer=0
    self.smokeFile="smoke-tooltip.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_HIRES") == "1" then
    love.window.setMode(1920,1080,{resizable=true,vsync=0,msaa=2})
    self:resize(love.graphics.getDimensions())
    self.state="setup"
    self.smokeTimer=0
    self.smokeFile="smoke-hires.png"
  end
  return self
end

function Game:displayModeLabel()
  local mode=self.profile.settings.displayMode or "windowed"
  if mode=="borderless" then return "BORDERLESS FULLSCREEN" end
  if mode=="fullscreen" then return "FULLSCREEN" end
  return "WINDOWED"
end

function Game:applyDisplayMode(mode)
  mode=mode or self.profile.settings.displayMode or "windowed"
  local currentW,currentH,flags=love.window.getMode()
  if mode=="windowed" then
    if flags and flags.fullscreen then currentW=self.windowedWidth or 1280; currentH=self.windowedHeight or 720 else self.windowedWidth=currentW; self.windowedHeight=currentH end
    love.window.setMode(currentW,currentH,{fullscreen=false,borderless=false,resizable=true,highdpi=true,usedpiscale=true,vsync=1,msaa=2})
  else
    if not (flags and flags.fullscreen) then self.windowedWidth=currentW; self.windowedHeight=currentH end
    local dw,dh=love.window.getDesktopDimensions()
    love.window.setMode(dw,dh,{fullscreen=true,fullscreentype=(mode=="fullscreen" and "exclusive" or "desktop"),borderless=(mode=="borderless"),resizable=false,highdpi=true,usedpiscale=true,vsync=1,msaa=2})
  end
  self.profile.settings.displayMode=mode
  Save.writeProfile(self.profile)
  self:resize(love.graphics.getDimensions())
end

function Game:cycleDisplayMode()
  local modes={"windowed","borderless","fullscreen"}
  local current=self.profile.settings.displayMode or "windowed"
  local index=1
  for i,value in ipairs(modes) do if value==current then index=i end end
  self:applyDisplayMode(modes[index%#modes+1])
end
function Game:resize(w,h)
  self.scale=math.min(w/C.virtualWidth,h/C.virtualHeight)
  self.offsetX=(w-C.virtualWidth*self.scale)/2
  self.offsetY=(h-C.virtualHeight*self.scale)/2
  self.worldScale=math.max(1,math.floor(math.min(w/C.worldViewportWidth,h/C.worldViewportHeight)))
  self.worldOffsetX=(w-C.worldViewportWidth*self.worldScale)/2
  self.worldOffsetY=(h-C.worldViewportHeight*self.worldScale)/2
  self.dpiScale=love.graphics.getDPIScale()
  if not self.worldCanvas or self.worldCanvas:getWidth()~=C.worldViewportWidth or self.worldCanvas:getHeight()~=C.worldViewportHeight then
    self.worldCanvas=love.graphics.newCanvas(C.worldViewportWidth,C.worldViewportHeight)
    self.worldCanvas:setFilter("nearest","nearest")
  end
  local density=math.max(1,math.floor(self.scale*self.dpiScale*4+0.5)/4)
  if density~=(self.fontDensity or 0) then
    self.fontDensity=density
    self.fonts={
      small=love.graphics.newFont("game_assets/fonts/PixelCode.ttf",12,"mono",density),
      normal=love.graphics.newFont("game_assets/fonts/PixelCode.ttf",14,"mono",density),
      medium=love.graphics.newFont("game_assets/fonts/PixelCode-Bold.ttf",20,"mono",density),
      forgeHeading=love.graphics.newFont("game_assets/fonts/PixelCode-Bold.ttf",28,"mono",density),
      forgeTiny=love.graphics.newFont("game_assets/fonts/PixelCode.ttf",10,"mono",density),
      large=love.graphics.newFont("game_assets/fonts/PixelCode-Bold.ttf",40,"mono",density),
    }
    love.graphics.setFont(self.fonts.normal)
  end
end

function Game:toWorldViewport(x,y)
  return (x-self.worldOffsetX)/self.worldScale,(y-self.worldOffsetY)/self.worldScale
end
function Game:toVirtual(x,y)
  return (x-self.offsetX)/self.scale,(y-self.offsetY)/self.scale
end

function Game:shutdown()
  if self.state=="expedition" and self.expedition and not self.expedition:saveCheckpoint() then
    self.expedition.paused=true
    return true
  end
  if self.audio then self.audio:stop() end
  Save.writeProfile(self.profile)
end

function Game:openExpedition()
  self.expedition=Expedition.new(self)
  self.state="expedition"
  self.saveError=nil
end

function Game:captureCheckpoint(phase)
  if not self.run or self.run.practice or self.run.ended then return end
  local map=self.combat.map
  self.checkpoint={version=2,phase=phase,run=U.copy(self.run),
    materials=U.copy(self.combat.materials),rngState=love.math.getRandomState(),
    map=map and {interactables=U.copy(map.interactables),hazards=U.copy(map.hazards)} or nil}
end

function Game:saveCheckpoint()
  if not self.run or self.run.practice or self.run.ended or not self.checkpoint then return false end
  local ok,err=Save.writeRun(self.checkpoint)
  self.saveError=not ok and ("Save failed: "..tostring(err)) or nil
  return ok
end

function Game:saveAndReturnToTitle()
  if self:saveCheckpoint() then self.state="title" end
end

function Game:newRun(skipState,practice)
  self.result=nil
  self.levelChoices=nil
  self.checkpoint=nil
  self.saveError=nil
  local weaverId=Data.weaverOrder[self.setup.weaver]
  local w=Data.weavers[weaverId]
  local maxHp=w.mods.maxHp or 100
  local maxWard=20+(w.mods.ward or 0)
  if self.setup.mode=="daily" then love.math.setRandomSeed(tonumber(os.date("%Y%m%d"))) end
  local startRunes={}
  for _,id in ipairs(w.runes) do startRunes[#startRunes+1]={id=id,rank=1} end
  self.run={
    version=1,rulesVersion=2,practice=practice or false,pendingInsights=0,weaver=weaverId,arena=Data.arenaOrder[self.setup.arena],temper=self.setup.temper,mode=self.setup.mode,contract=self.setup.contract,blueprint=self.setup.blueprint,
    wave=1,bank=12,seals=0,rerolls=0,principles={},evidence={},inventory={{id="pulse",rank=1},{id="frost",rank=1},{id="on_hit",rank=1}},shopOffers=nil,shopLocks={},
    foci={{id=w.focus,runes=startRunes,mana=Data.foci[w.focus].reservoir,strain=0,cooldown=0}},
    player={x=C.virtualWidth/2,y=C.virtualHeight/2,radius=12,hp=maxHp,maxHp=maxHp,ward=maxWard,maxWard=maxWard,wardDelay=0,invuln=0,speed=195*(1+(w.mods.speed or 0)),facing=1,magnet=68,level=1,xp=0,xpNext=12,stats={power=w.mods.power or 0,haste=0,reach=0,area=0,duration=0,force=0,precision=0,fortune=0,magnet=0,alchemy=w.mods.alchemy or 0,armor=0,evasion=0,stability=0,speed=0}},
    stats={kills=0,damage=0,damageTaken=0,reactions={},overloads=0,aetherCollected=0,bestSurge=1,started=os.time()},deathLog={},
  }
  self.combat=Combat.new(self,self.run)
  self.forge=nil
  if not skipState then self.state="combat" end
  if not practice then
    self.profile.stats.runs=(self.profile.stats.runs or 0)+1
    Save.writeProfile(self.profile)
    self:captureCheckpoint("combat_start")
    self:saveCheckpoint()
  end
end

function Game:continueRun()
  local saved=Save.loadRun()
  if not saved then return end
  -- Old saves do not distinguish a cleared Forge from unfinished combat.
  -- Restart their recorded Surge conservatively rather than silently skipping it.
  local snapshot=saved.version==2 and saved or {version=2,phase="combat_start",run=saved}
  if snapshot.phase~="forge" and snapshot.phase~="combat_start" then return end
  if not snapshot.run or snapshot.run.ended or snapshot.run.practice then return end
  if snapshot.run.rulesVersion~=2 then self.saveError="Old spell rules: start a new arena run. Your old checkpoint is preserved.";return end
  self.result=nil; self.levelChoices=nil; self.saveError=nil
  self.run=U.copy(snapshot.run)
  self.run.pendingInsights=self.run.pendingInsights or 0
  self.combat=Combat.new(self,self.run)
  self.run.player=U.copy(snapshot.run.player)
  self.run.foci=U.copy(snapshot.run.foci)
  self.combat:refreshFoci()
  if snapshot.materials then self.combat.materials=setmetatable(U.copy(snapshot.materials),Materials) end
  if snapshot.map and self.combat.map then
    self.combat.map.interactables=U.copy(snapshot.map.interactables)
    self.combat.map.hazards=U.copy(snapshot.map.hazards)
  end
  self.forge=nil
  self.state="combat"
  if snapshot.phase=="forge" then
    self.combat.active=false
    self.combat.waveAccounted=true
    self.forge=Forge.new(self,self.combat,false)
    self.state="forge"
  end
  if snapshot.rngState then love.math.setRandomState(snapshot.rngState) end
  self:captureCheckpoint(snapshot.phase)
end

function Game:openTestChamber()
  self:newRun(true,true)
  self.run.bank=9999
  self.run.seals=9
  self.run.principles={conduction=true,momentum=true,volatility=true,boundaries=true,hunger=true,echoes=true}
  self.run.evidence={storm=true,frost=true,ember=true,acid=true}
  self.run.inventory={}
  for _,id in ipairs(Data.runeOrder) do self.run.inventory[#self.run.inventory+1]={id=id,rank=4} end
  self.run.foci={}
  local kits={{"ember","needle"},{"brine","needle","on_hit","storm","pulse"},{"wind","pulse"},{"acid","field"},{"ward","pulse"},{"familiar","needle"}}
  for i=1,C.maxFoci do local id=Data.focusOrder[i];local runes={};for _,rid in ipairs(kits[i]) do runes[#runes+1]={id=rid,rank=1} end;self.run.foci[i]={id=id,runes=runes,mana=Data.foci[id].reservoir,strain=0,cooldown=0} end
  self.combat:refreshFoci()
  self.combat.active=false
  self.forge=Forge.new(self,self.combat,true)
  self.state="forge"
end

function Game:openForge(combat)
  if self.run.ended or (self.run.pendingInsights or 0)>0 then return end
  self.combat=combat
  if combat.waveAccounted then return end
  self.run.stats.kills=self.run.stats.kills+combat.stats.kills
  self.run.stats.damage=self.run.stats.damage+combat.stats.damage
  combat.waveAccounted=true
  combat.active=false
  combat.spellQueue={};combat.spellFields={};combat.helpers={}
  self.forge=Forge.new(self,combat,false)
  self.state="forge"
  self:captureCheckpoint("forge")
  self:saveCheckpoint()
end

function Game:startNextWave()
  if self.run.ended or self.run.practice or (self.run.pendingInsights or 0)>0 then return end
  if self.run.mode=="endless" and self.run.wave>=12 then self.run.wave=9 else self.run.wave=self.run.wave+1 end
  self.run.rerolls=0
  self.run.shopOffers=nil
  self.combat:startWave(self.run.wave)
  self.state="combat"
  self:captureCheckpoint("combat_start")
  self:saveCheckpoint()
end

function Game:queueLevelUp()
  if self.run.ended or self.run.player.hp<=0 then return end
  self.run.pendingInsights=(self.run.pendingInsights or 0)+1
  if self.levelChoices then return end
  self.levelChoices=self:makeLevelChoices()
  self.state="levelup"
  self.audio:play("level",1)
end

function Game:makeLevelChoices()
  local stats=U.copy(insightStats)
  U.shuffle(stats)
  local stat=stats[1]
  local current=self.run.player.stats[stat.id] or 0
  local detail
  if stat.id=="armor" then
    detail=string.format("Incoming-hit reduction changes from %.1f%% to %.1f%%. Armor reduces the complete hit first, then Shield absorbs the reduced damage before Health.",armorReduction(current)*100,armorReduction(current+stat.amount)*100)
  elseif stat.id=="speed" then
    detail=string.format("Current movement multiplier %.0f%% > %.0f%%; base Weaver speed is %.0f world units/second.",(1+current)*100,(1+current+stat.amount)*100,self.run.player.speed)
  elseif stat.id=="magnet" then
    detail=string.format("Aether attraction radius %.0f > %.0f world units.",self.run.player.magnet*(1+current),self.run.player.magnet*(1+current+stat.amount))
  elseif stat.id=="stability" then
    detail=string.format("Heat cooling and Max Heat multipliers %.0f%% > %.0f%% for every Focus.",(1+current)*100,(1+current+stat.amount)*100)
  elseif stat.id=="haste" then
    detail=string.format("Cast-speed multiplier %.2f > %.2f. Each Focus still pays its full Mana and Heat cost per cast.",1+current,1+current+stat.amount)
  else
    detail=string.format("Current %s multiplier %.0f%% > %.0f%% for every compatible Focus cast.",stat.name,(1+current)*100,(1+current+stat.amount)*100)
  end
  local runePool=U.copy(Data.runeOrder); U.shuffle(runePool)
  local runeId=runePool[1]; local rune=Data.runes[runeId]
  local upgrades={}
  for focusIndex,focus in ipairs(self.run.foci) do
    for slot,entry in ipairs(focus.runes) do
      if entry.rank<4 and not Data.runes[entry.id].structural then upgrades[#upgrades+1]={focusIndex=focusIndex,slot=slot,id=entry.id,rank=entry.rank} end
    end
  end
  local upgrade=#upgrades>0 and upgrades[love.math.random(#upgrades)] or nil
  local upgradeChoice
  if upgrade then
    local installed=Data.runes[upgrade.id]
    upgradeChoice={kind="upgrade",focusIndex=upgrade.focusIndex,slot=upgrade.slot,id=upgrade.id,fromRank=upgrade.rank,name="Upgrade "..installed.name,desc=string.format("Focus %d socket %d: Rank %s > %s.",upgrade.focusIndex,upgrade.slot,string.rep("I",upgrade.rank),string.rep("I",upgrade.rank+1)),detail=string.format("This Rune gains numeric strength; branch counts stay fixed. Damage %.0f > %.0f, Mana %.0f > %.0f, and Heat %.0f > %.0f where that value applies.",(installed.damage or 0)*(1+(upgrade.rank-1)*0.25),(installed.damage or 0)*(1+upgrade.rank*0.25),(installed.mana or 0)*(1+(upgrade.rank-1)*0.10),(installed.mana or 0)*(1+upgrade.rank*0.10),(installed.strain or 0)*(1+(upgrade.rank-1)*0.10),(installed.strain or 0)*(1+upgrade.rank*0.10))}
  else
    upgradeChoice={kind="repair",name="Field Repair",desc="Restore 12 Health now.",detail=string.format("Health %.0f / %.0f > %.0f / %.0f. No installed Rune is below Rank IV, so this Insight becomes a repair.",self.run.player.hp,self.run.player.maxHp,math.min(self.run.player.maxHp,self.run.player.hp+12),self.run.player.maxHp)}
  end
  return {
    {kind="stat",id=stat.id,amount=stat.amount,name=stat.name,desc=stat.short,detail=detail},
    {kind="rune",id=runeId,name=rune.name,desc="Gain Rank-I "..runeJobs[rune.class].." Rune: "..rune.desc,detail=string.format("Sent to the Forge satchel; it is not installed automatically. Rank I contributes %.0f Damage, %.0f Mana, and %.0f Heat where those values apply. Drop a matching-tier copy onto an installed Rune to merge it.",ranked(rune.damage,1),ranked(rune.mana,1),ranked(rune.strain,1))},
    upgradeChoice,
  }
end

function Game:chooseLevel(index)
  if self.run.ended or self.state~="levelup" then return end
  local choice=self.levelChoices and self.levelChoices[index]
  if not choice then return end
  local p=self.run.player
  if choice.kind=="stat" then p.stats[choice.id]=(p.stats[choice.id] or 0)+(choice.amount or 0.10)
  elseif choice.kind=="rune" then self.run.inventory[#self.run.inventory+1]={id=choice.id,rank=1}
  elseif choice.kind=="upgrade" then
    local focus=self.run.foci[choice.focusIndex]
    local entry=focus and focus.runes[choice.slot]
    if entry and entry.id==choice.id and entry.rank==choice.fromRank then entry.rank=entry.rank+1 end
  elseif choice.kind=="repair" then
    p.hp=math.min(p.maxHp,p.hp+12)
  end
  self.combat:refreshFoci()
  self.levelChoices=nil
  self.run.pendingInsights=math.max(0,(self.run.pendingInsights or 1)-1)
  if self.run.pendingInsights>0 then
    self.levelChoices=self:makeLevelChoices()
    self.state="levelup"
  else
    self.state="combat"
    self.combat:checkWaveEnd(0)
  end
  self.audio:play("select",1.15)
end

function Game:endRun(won,cause)
  if not self.run or self.run.ended or self.run.practice then return end
  self.run.ended=true
  self.run.pendingInsights=0
  self.levelChoices=nil
  self.checkpoint=nil
  if self.combat then self.combat.active=false;self.combat.spellQueue={};self.combat.spellFields={};self.combat.helpers={} end
  local reactions=0; for _ in pairs(self.run.stats.reactions) do reactions=reactions+1 end
  local reward=math.max(1,math.floor(self.run.wave/2))+self.run.temper*2+(won and 8 or 0)+math.min(5,reactions)
  self.profile.emberThread=(self.profile.emberThread or 0)+reward
  self.profile.stats.bestSurge=math.max(self.profile.stats.bestSurge or 0,self.run.wave)
  if won then self.profile.stats.wins=(self.profile.stats.wins or 0)+1 end
  local pending=self.combat and not self.combat.waveAccounted and self.combat.stats or {kills=0,damage=0}
  self.result={won=won,cause=cause,reward=reward,wave=self.run.wave,kills=self.run.stats.kills+pending.kills,damage=self.run.stats.damage+pending.damage,damageTaken=self.run.stats.damageTaken,reactions=reactions,build=U.copy(self.run.foci),deathLog=U.copy(self.run.deathLog)}
  Save.clearRun(); Save.writeProfile(self.profile)
  self.state="result"
  self.audio:play(won and "win" or "hurt",won and 1 or 0.6)
end

function Game:update(dt)
  if self.state=="expedition" then self.expedition:update(dt)
  elseif self.state=="combat" then self.combat:update(dt)
  elseif self.state=="forge" then self.forge:update(dt)
  end
  local arenaId=self.run and self.run.arena or Data.arenaOrder[self.setup.arena]
  self.audio:update(dt,self.state,arenaId,self.combat,self.previousState)
  if self.smokeTimer then
    self.smokeTimer=self.smokeTimer+dt
    if self.smokeTimer>3 and not self.smokeCaptureRequested then self.smokeCaptureRequested=true end
  end
end

function Game:keypressed(key,scancode,isrepeat)
  if self.state=="expedition" then self.expedition:keypressed(key); return end
  if self.state=="title" and key=="p" then self:openExpedition(); return end
  if key=="f1" then
    if self.state=="help" then self.state=self.previousState or "title" else self.previousState=self.state; self.state="help" end
    return
  end
  if self.state=="combat" then
    if key=="escape" then self.state="pause"
    elseif key=="tab" then self.showFocus=true
    elseif key=="e" then self.combat:interact()
    elseif key=="f10" then self.combat:skipWave()
    end
  elseif self.state=="pause" then if key=="escape" then self.state="combat" elseif key=="q" then self:saveAndReturnToTitle() end
  elseif self.state=="forge" then self.forge:keypressed(key)
  elseif self.state=="levelup" then if key>="1" and key<="3" then self:chooseLevel(tonumber(key)) end
  elseif self.state=="setup" then if key=="left" then self.setup.weaver=(self.setup.weaver-2)%#Data.weaverOrder+1 elseif key=="right" then self.setup.weaver=self.setup.weaver%#Data.weaverOrder+1 elseif key=="escape" and self.setup.dropdown then self.setup.dropdown=nil elseif key=="return" or key=="space" then self:newRun() elseif key=="escape" then self.state="title" end
  elseif self.state=="result" then if key=="return" or key=="space" or key=="escape" then self.state="title" end
  elseif self.state=="codex" then if key=="escape" then self.state="title" end
  elseif self.state=="settings" then if key=="escape" then self.state=self.settingsReturnState or "title"; self.settingsReturnState=nil end
  elseif self.state=="help" then if key=="escape" or key=="f1" then self.state=self.previousState or "title" end
  elseif self.state=="title" and key=="escape" then love.event.quit() end
end

function Game:keyreleased(key)
  if key=="tab" then self.showFocus=false end
end

function Game:gamepadpressed(joystick,button)
  if self.state=="forge" and button~="start" and button~="back" then self.forge:gamepadpressed(button);return end
  if self.state=="expedition" then self.expedition:gamepadpressed(button); return end
  if self.state=="title" and button=="y" then self:openExpedition(); return end
  if button=="start" then self:keypressed("escape") elseif button=="back" then self:keypressed("f1") elseif button=="x" and self.state=="combat" then self.combat:interact() elseif button=="a" and self.state=="levelup" then self:chooseLevel(1) end
end

function Game:mousepressed(x,y,button)
  x,y=self:toVirtual(x,y)
  if self.state=="expedition" then
    if button~=1 then return end
    for id,rect in pairs(self.buttons) do
      if id:match("^exp_") and rect.enabled and U.rectContains(rect,x,y) then self.expedition:action(id:sub(5)); return end
    end
    return
  end
  if self.state=="forge" then self.forge:mousepressed(x,y,button); return end
  for id,rect in pairs(self.buttons) do
    if U.rectContains(rect,x,y) and rect.enabled then
      if id=="expedition" then self:openExpedition()
      elseif id=="new" then self.state="setup"
      elseif id=="continue" then self:continueRun()
      elseif id=="test" then self:openTestChamber()
      elseif id=="codex" then self.state="codex"
      elseif id=="settings" then self.settingsReturnState="title"; self.state="settings"
      elseif id=="pause_settings" then self.settingsReturnState="pause"; self.state="settings"
      elseif id=="quit" then love.event.quit()       elseif id=="weaver_prev" then self.setup.weaver=(self.setup.weaver-2)%#Data.weaverOrder+1
       elseif id=="weaver_next" then self.setup.weaver=self.setup.weaver%#Data.weaverOrder+1
       elseif id:match("^weaver%d+$") then self.setup.weaver=tonumber(id:match("%d+"))
       elseif id=="arena_dropdown" then self.setup.dropdown=self.setup.dropdown=="arena" and nil or "arena"
       elseif id:match("^arena_option%d+$") then self.setup.arena=tonumber(id:match("%d+")); self.setup.dropdown=nil
       elseif id=="contract_dropdown" then self.setup.dropdown=self.setup.dropdown=="contract" and nil or "contract"
       elseif id:match("^contract_option%d+$") then self.setup.contract=tonumber(id:match("%d+")); self.setup.dropdown=nil
       elseif id=="blueprint_dropdown" then self.setup.dropdown=self.setup.dropdown=="blueprint" and nil or "blueprint"
       elseif id:match("^blueprint_option%d+$") then self.setup.blueprint=Data.runeOrder[tonumber(id:match("%d+"))]; self.setup.dropdown=nil
       elseif id=="arena" then self.setup.arena=self.setup.arena%#Data.arenaOrder+1
       elseif id=="temper_down" then self.setup.temper=math.max(0,self.setup.temper-1)
       elseif id=="temper_up" then self.setup.temper=math.min(5,self.setup.temper+1)
       elseif id=="mode" then local modes={"standard","daily","endless","custom"}; local _,i=U.contains(modes,self.setup.mode); self.setup.mode=modes[i%#modes+1]
       elseif id=="contract" then self.setup.contract=self.setup.contract%#Data.contracts+1
       elseif id=="blueprint" then local _,i=U.contains(Data.runeOrder,self.setup.blueprint); self.setup.blueprint=Data.runeOrder[i%#Data.runeOrder+1]
       elseif id=="start" then self:newRun()
      elseif id=="back" then self.state="title"
      elseif id:match("level") then self:chooseLevel(tonumber(id:match("%d+")))
      elseif id=="resume" then self.state="combat"
      elseif id=="savequit" then self:saveAndReturnToTitle()
      elseif id=="result_back" then self.state="title"
      elseif id=="display_mode" then self:cycleDisplayMode()
       elseif id:match("setting_") then self:changeSetting(id)
      elseif id=="settings_back" then self.state=self.settingsReturnState or "title"; self.settingsReturnState=nil
      elseif id=="help_back" then self.state=self.previousState or "title"
      elseif id=="codex_back" then self.state="title"
      end
      self.audio:play("select",1)
      return
    end
  end
end

function Game:mousereleased(x,y,button)
  if self.state=="forge" and self.forge then
    x,y=self:toVirtual(x,y)
    self.forge:mousereleased(x,y,button)
  end
end
function Game:wheelmoved() end

function Game:changeSetting(id)
  local s=self.profile.settings
  if id=="setting_opacity_down" then s.playerEffects=U.clamp(s.playerEffects-0.1,0.2,1)
  elseif id=="setting_opacity_up" then s.playerEffects=U.clamp(s.playerEffects+0.1,0.2,1)
  elseif id=="setting_speed_down" then s.gameSpeed=U.clamp(s.gameSpeed-0.1,0.7,1.1)
  elseif id=="setting_speed_up" then s.gameSpeed=U.clamp(s.gameSpeed+0.1,0.7,1.1)
  elseif id=="setting_shake_down" then s.shake=U.clamp((s.shake or 0.35)-0.1,0,1)
  elseif id=="setting_shake_up" then s.shake=U.clamp((s.shake or 0.35)+0.1,0,1)
  elseif id=="setting_flash_down" then s.flashes=U.clamp((s.flashes or 1)-0.1,0,1)
  elseif id=="setting_flash_up" then s.flashes=U.clamp((s.flashes or 1)+0.1,0,1)
  elseif id=="setting_ui_down" then s.uiScale=U.clamp(s.uiScale-0.1,0.8,1.6)
  elseif id=="setting_ui_up" then s.uiScale=U.clamp(s.uiScale+0.1,0.8,1.6) end
  if id=="setting_health_down" then s.enemyHealth=U.clamp((s.enemyHealth or 1)-0.1,0.5,1.5)
  elseif id=="setting_health_up" then s.enemyHealth=U.clamp((s.enemyHealth or 1)+0.1,0.5,1.5)
  elseif id=="setting_damage_down" then s.enemyDamage=U.clamp((s.enemyDamage or 1)-0.1,0.5,1.5)
  elseif id=="setting_damage_up" then s.enemyDamage=U.clamp((s.enemyDamage or 1)+0.1,0.5,1.5)
  elseif id=="setting_enemy_speed_down" then s.enemySpeed=U.clamp((s.enemySpeed or 1)-0.05,0.75,1.25)
  elseif id=="setting_enemy_speed_up" then s.enemySpeed=U.clamp((s.enemySpeed or 1)+0.05,0.75,1.25)
  elseif id=="setting_arm_down" then s.dangerArm=U.clamp((s.dangerArm or 1)-0.1,1.0,2.0)
  elseif id=="setting_arm_up" then s.dangerArm=U.clamp((s.dangerArm or 1)+0.1,1.0,2.0)
  elseif id=="setting_master_down" then s.master=U.clamp((s.master or 0.75)-0.05,0,1)
  elseif id=="setting_master_up" then s.master=U.clamp((s.master or 0.75)+0.05,0,1)
  elseif id=="setting_music_down" then s.music=U.clamp((s.music or 0.45)-0.05,0,1)
  elseif id=="setting_music_up" then s.music=U.clamp((s.music or 0.45)+0.05,0,1)
  elseif id=="setting_sfx_down" then s.effects=U.clamp((s.effects or 0.75)-0.05,0,1)
  elseif id=="setting_sfx_up" then s.effects=U.clamp((s.effects or 0.75)+0.05,0,1) end
  self.audio.settings=s
  Save.writeProfile(self.profile)
end

function Game:drawWorldPass()
  if not self.worldCanvas or (self.state~="expedition" and not self.combat) then return end
  love.graphics.setCanvas(self.worldCanvas)
  love.graphics.clear(0.01,0.01,0.015,1)
  love.graphics.push("all")
  if self.state=="expedition" then ExpeditionView.world(self.expedition) else self.combat:drawWorld() end
  love.graphics.pop()
  love.graphics.setCanvas()
  love.graphics.push("all")
  love.graphics.setColor(1,1,1,1)
  love.graphics.draw(self.worldCanvas,self.worldOffsetX,self.worldOffsetY,0,self.worldScale,self.worldScale)
  love.graphics.pop()
end

function Game:drawNativePass()
  love.graphics.push("all")
  love.graphics.translate(self.offsetX,self.offsetY)
  love.graphics.scale(self.scale,self.scale)
  love.graphics.setFont(self.fonts.normal)
  local mouseX,mouseY=self:toVirtual(love.mouse.getPosition())
  UI.beginFrame(mouseX,mouseY)
  self.buttons={}
  if self.state=="expedition" then ExpeditionView.ui(self.expedition)
  elseif self.state=="combat" then
    self.combat:drawUI()
    if self.showFocus then self:drawFocusOverlay() end
  elseif self.state=="forge" then self.forge:draw()
  elseif self.state=="title" then self:drawTitle()
  elseif self.state=="setup" then self:drawSetup()
  elseif self.state=="levelup" then self.combat:drawUI(); self:drawLevelUp()
  elseif self.state=="pause" then self.combat:drawUI(); self:drawPause()
  elseif self.state=="result" then self:drawResult()
  elseif self.state=="codex" then self:drawCodex()
  elseif self.state=="settings" then self:drawSettings()
  elseif self.state=="help" then
    if self.previousState=="combat" and self.combat then self.combat:drawUI() end
    self:drawHelp()
  end
  UI.drawPendingTooltip()
  if self.saveError then
    UI.setColor(C.colors.danger)
    love.graphics.printf(self.saveError,30,130,C.virtualWidth-60,"center")
  end
  love.graphics.pop()
end

function Game:draw()
  love.graphics.origin()
  love.graphics.clear(0.01,0.01,0.015,1)
  local worldState=(self.state=="expedition" or self.state=="combat" or self.state=="levelup" or self.state=="pause" or (self.state=="help" and self.previousState=="combat"))
  if worldState then self:drawWorldPass() end
  self:drawNativePass()
  if self.smokeCaptureRequested and not self.smokeCaptured then
    self.smokeCaptured=true
    love.graphics.captureScreenshot(function(imageData)
      local fileData=imageData:encode("png")
      local path=os.getenv("CINDERWEAVE_SMOKE_OUTPUT") or (love.filesystem.getWorkingDirectory().."/"..(self.smokeFile or "smoke.png"))
      local file=assert(io.open(path,"wb"))
      file:write(fileData:getString())
      file:close()
      print("CINDERWEAVE_SMOKE_PASS "..path)
      love.event.quit(0)
    end)
  end
end
function Game:drawMenuBackground(dim)
  love.graphics.clear(C.colors.background)
  UI.setColor({0.035,0.055,0.065,1});love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  UI.setColor({0.075,0.105,0.12,1})
  for x=0,C.virtualWidth,32 do love.graphics.rectangle("fill",x,0,1,C.virtualHeight) end
  for y=0,C.virtualHeight,32 do love.graphics.rectangle("fill",0,y,C.virtualWidth,1) end
  UI.setColor({0.025,0.045,0.055,0.7});love.graphics.rectangle("fill",16,16,C.virtualWidth-32,C.virtualHeight-32)

end

function Game:drawTitle()
  self:drawMenuBackground(0.42)
  love.graphics.setFont(self.fonts.large); love.graphics.setColor(0,0,0,0.75); love.graphics.printf("CINDERWEAVE",2,95,C.virtualWidth,"center"); UI.setColor(C.colors.text); love.graphics.printf("CINDERWEAVE",0,92,C.virtualWidth,"center")
  UI.setColor(C.colors.teal,0.75); love.graphics.rectangle("fill",490,137,300,2,1,1)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.brassLight); love.graphics.printf("PROGRAM THE STORM. SURVIVE THE FALLOUT.",0,145,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  UI.panel(430,205,420,418)
  UI.button("new",475,238,330,52,"NEW CRUCIBLE",true,self.buttons,C.colors.teal,{title="START A NEW RUN",body="Opens run setup. Choose one of eight Weaver starters, one of three material arenas, Temper 0–5, a stored but not-yet-evaluated Contract target, and a Rune Blueprint before Surge 1.",width=390})
  UI.button("continue",475,302,330,46,"CONTINUE CHECKPOINT",Save.loadRun()~=nil,self.buttons,C.colors.brassLight,{title="RESUME CHECKPOINT",body="Restores the latest Forge edits or restarts the saved Surge from its original starting build, health, currency, materials, and random state. Old run.lua files are retained separately and are not converted to these spell rules.",width=380})
  UI.button("test",475,360,330,46,"FORMULA TEST CHAMBER",true,self.buttons,C.colors.magenta,{title="UNRESTRICTED BUILD LAB",body="Starts a non-progression Forge with 9,999 Aether, 9 Seals, all current Runes at Rank IV, six Foci, every Principle, and field proof. It cannot advance a run.",width=390})
  UI.button("codex",475,418,330,46,"CODEX",true,self.buttons,C.colors.brass,{title="REACTIONS, MASTERWORKS, AND FORMULAS",body="Shows proven reactions, revealed Masterwork requirements, and the left-to-right rules used by Formula sockets.",width=380})
  UI.button("settings",475,476,330,46,"ACCESSIBILITY & SETTINGS",true,self.buttons,C.colors.brass,{title="ACCESSIBILITY, FEEDBACK, AND AUDIO",body="Adjust effect opacity, screen shake, combat flashes, simulation speed, reaction warnings, enemy assists, and separate Master, Music, and Sound Effects levels.",width=400})
  UI.button("quit",475,534,330,46,"QUIT",true,self.buttons,C.colors.danger)
  UI.panel(895,238,345,230,"SHELVED EXPERIMENT")
  UI.setColor(C.colors.text); love.graphics.printf("Weatherbound / Stage A\nThree fronts, authored routes,\nboss gates and safe shelters.",917,285,300,"left")
  UI.button("expedition",915,374,305,48,"EXPEDITION PROTOTYPE",true,self.buttons,C.colors.teal)
  UI.setColor(C.colors.muted); love.graphics.print("P / gamepad Y to open",917,437)
  UI.setColor(C.colors.muted); love.graphics.printf("Illustrated prototype · Love2D 11.5 · F1 for controls",0,660,C.virtualWidth,"center")
  UI.setColor(C.colors.cyan); love.graphics.print("EMBER THREAD  "..(self.profile.emberThread or 0),24,680)
end

function Game:weaverContext(id)
  local w=Data.weavers[id]
  local fd=Data.foci[w.focus]
  local maxHp=w.mods.maxHp or 100
  local maxWard=20+(w.mods.ward or 0)
  local speed=195*(1+(w.mods.speed or 0))
  local compiled=Formula.compileProgram(w.runes,fd,{power=w.mods.power or 0,area=0,reach=0})
  local runeNames={}; for _,runeId in ipairs(w.runes) do runeNames[#runeNames+1]=Data.runes[runeId].name end
  return string.format("%d Health · %d Shield · %.0f movement speed\n%s · %s · %d sockets\n%s\nSTART: %s\nRESULT: %s\nEvery %.2fs · %s\nWEAVER: %s",maxHp,maxWard,speed,fd.name,fd.role,fd.capacity,fd.summary,table.concat(runeNames," > "),Formula.explain(compiled),fd.interval+fd.reset/compiled.repeatCount,Formula.describe(compiled),w.runtimeDesc or w.desc)
end

function Game:arenaContext(id)
  local arena=Data.arenas[id]
  local details={
    foundry="FIELD SEED: 12 random deposits alternating oil and metal, each at 0.70 density with a 20–55 unit radius. Oil ignites under Ember; metal increases Storm conductivity.",
    archive="FIELD SEED: 14 random deposits: two water for each brine deposit, each at 0.75 density with a 30–70 unit radius. Both freeze, conduct Storm, and become steam under Ember.",
    garden="FIELD SEED: 13 random deposits: two resin for each acid deposit, each at 0.65 density with a 25–60 unit radius. Resin ignites; acid is already hazardous material.",
  }
  local boss=Data.bosses[arena.boss]
  return details[id].."\nBOSS: "..boss.name.." · "..boss.hp.." base HP at full scale. The prototype uses it at 35%, 60%, and 100% scale on Surges 4, 8, and 12. Its phases switch from cone to circle to line telegraphs at 66% and 33% HP; resolved attacks deposit "..arena.material.."."
end

function Game:drawSetup()
  self:drawMenuBackground(0.54)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.text); love.graphics.printf("PREPARE THE CRUCIBLE",0,18,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  local selectedId=Data.weaverOrder[self.setup.weaver]
  local selected=Data.weavers[selectedId]
  local arena=Data.arenas[Data.arenaOrder[self.setup.arena]]
  local contract=Data.contracts[self.setup.contract]
  local blueprint=Data.runes[self.setup.blueprint]

  -- PRIMARY FOCUS: one stable row containing all eight Weavers.
  UI.panel(24,62,1232,304,nil,false)
  UI.setColor(C.colors.brassLight); love.graphics.print("WEAVER CAROUSEL",48,82)
  local cardW=138; local cardH=234; local cardGap=6; local cardY=104; local firstX=68
  UI.button("weaver_prev",24,194,38,52,"P",true,self.buttons,C.colors.brass,{title="PREVIOUS WEAVER",body="Move left through the Weaver carousel."})
  UI.button("weaver_next",1218,194,38,52,"N",true,self.buttons,C.colors.brass,{title="NEXT WEAVER",body="Move right through the Weaver carousel."})
  for idx,id in ipairs(Data.weaverOrder) do
    local w=Data.weavers[id]
    local x=firstX+(idx-1)*(cardW+cardGap)
    local hovered=UI.isHovered(x,cardY,cardW,cardH)
    local isSelected=idx==self.setup.weaver
    UI.panel(x,cardY,cardW,cardH,nil,isSelected or hovered)
    self.buttons["weaver"..idx]={x=x,y=cardY,w=cardW,h=cardH,enabled=true}
    local portraitScale=isSelected and 1.04 or 1
    local drawn=self.assets and self.assets.drawWeaverAligned and self.assets:drawWeaverAligned(id,x+cardW/2,cardY+181,158,1,false,portraitScale,portraitScale,0)
    if not drawn then UI.setColor(w.color); love.graphics.circle("fill",x+cardW/2,cardY+110,28) end
    UI.setColor(C.colors.background,0.88); love.graphics.rectangle("fill",x+5,cardY+180,cardW-10,48,3,3)
    UI.setColor(isSelected and C.colors.text or C.colors.muted); love.graphics.printf(w.name:upper(),x+6,cardY+185,cardW-12,"center")
    love.graphics.setFont(self.fonts.small); UI.setColor(isSelected and C.colors.brassLight or C.colors.muted); love.graphics.printf(w.title,x+6,cardY+208,cardW-12,"center"); love.graphics.setFont(self.fonts.normal)
    if isSelected then
      UI.setColor(C.colors.cyan,0.95); love.graphics.setLineWidth(2); love.graphics.rectangle("line",x+4,cardY+4,cardW-8,cardH-8,4,4)
      love.graphics.setFont(self.fonts.small); UI.setColor(C.colors.cyan); love.graphics.print("SELECT",x+9,cardY+9); love.graphics.setFont(self.fonts.normal)
    elseif hovered then
      UI.setColor(C.colors.brassLight,0.5); love.graphics.setLineWidth(1); love.graphics.rectangle("line",x+5,cardY+5,cardW-10,cardH-10,4,4)
    end
  end

  -- LOWER CONTENT: expanded selected Weaver details and run parameters.
  local lowerY=378; local lowerH=260
  UI.panel(24,lowerY,310,lowerH,"SELECTED WEAVER",false)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.text); love.graphics.print(selected.name:upper(),46,402); love.graphics.setFont(self.fonts.small); UI.setColor(C.colors.brassLight); love.graphics.print(selected.title,46,428); love.graphics.setFont(self.fonts.normal)
  UI.setColor(C.colors.muted); love.graphics.printf(selected.desc or selected.runtimeDesc or "",46,456,266,"left")
  UI.setColor(C.colors.brassLight); love.graphics.print("STARTING BUILD",46,522); UI.setColor(C.colors.muted); local kit={};for _,id in ipairs(selected.runes) do kit[#kit+1]=Data.runes[id].name end; love.graphics.printf(Data.foci[selected.focus].name.." / "..table.concat(kit," > "),46,544,266,"left")

  UI.panel(346,lowerY,910,lowerH,"RUN PARAMETERS",false)
  local leftX=372; local rightX=832; local fieldW=400
  UI.setColor(C.colors.brassLight); love.graphics.print("ARENA",leftX,414)
  UI.button("arena_dropdown",leftX,432,fieldW,52,"ARENA: "..arena.name.." v",true,self.buttons,C.colors.brass,{title="ARENA SELECTOR",body=arena.runtimeDesc or arena.desc,width=460})
  UI.setColor(C.colors.ice); love.graphics.print("BLUEPRINT",rightX,414)
  UI.button("blueprint_dropdown",rightX,432,fieldW,52,"BLUEPRINT: "..blueprint.name.." v",true,self.buttons,blueprint.color,{title="BLUEPRINT SELECTOR",body=blueprint.desc,width=460})
  UI.setColor(C.colors.brassLight); love.graphics.print("CONTRACT",leftX,492)
  UI.button("contract_dropdown",leftX,510,fieldW,52,"CONTRACT: "..contract.name.." v",true,self.buttons,C.colors.brassLight,{title=contract.name,body=contract.desc,width=460})
  UI.setColor(C.colors.brassLight); love.graphics.print("TEMPER",rightX,492)
  UI.panel(rightX,510,fieldW,52,nil,false)
  UI.button("temper_down",rightX+12,520,70,32,"MINUS",true,self.buttons,C.colors.brass)
  UI.setColor(C.colors.text); love.graphics.printf("TEMPER "..self.setup.temper.." / 5",rightX+100,526,200,"center")
  UI.button("temper_up",rightX+318,520,70,32,"PLUS",true,self.buttons,C.colors.brass)
  UI.setColor(C.colors.magenta); love.graphics.print("MODE",leftX,570)
  UI.button("mode",leftX,588,fieldW,42,"MODE: "..self.setup.mode:upper().." v",true,self.buttons,C.colors.magenta,{title="MODE SELECTOR",body="Cycle between Standard, Daily, Endless, and Custom modes."})
  UI.setColor(C.colors.muted); love.graphics.printf("Select one Weaver, then choose Arena, Contract, and Blueprint from focused selectors.",rightX,578,400,"left")
  local dropdown=self.setup.dropdown
  if dropdown=="arena" then
    local h=#Data.arenaOrder*34+12; local oy=math.min(486,C.virtualHeight-h-8); UI.panel(leftX,oy,fieldW,h,"SELECT ARENA",true)
    for j,id in ipairs(Data.arenaOrder) do local a=Data.arenas[id]; UI.button("arena_option"..j,leftX+10,oy+34+(j-1)*34,fieldW-20,28,a.name,true,self.buttons,self.setup.arena==j and C.colors.teal or C.colors.brass) end
  elseif dropdown=="contract" then
    local h=#Data.contracts*32+12; local oy=math.min(564,C.virtualHeight-h-8); UI.panel(leftX,oy,fieldW,h,"SELECT CONTRACT",true)
    for j,c in ipairs(Data.contracts) do UI.button("contract_option"..j,leftX+10,oy+34+(j-1)*32,fieldW-20,26,c.name,true,self.buttons,self.setup.contract==j and C.colors.teal or C.colors.brassLight) end
  elseif dropdown=="blueprint" then
    local _,current=U.contains(Data.runeOrder,self.setup.blueprint); local visible=math.min(6,#Data.runeOrder); local start=math.max(1,math.min(current-2,#Data.runeOrder-visible+1)); local finish=math.min(#Data.runeOrder,start+visible-1); local h=(finish-start+1)*30+12; local oy=math.min(486,C.virtualHeight-h-8); UI.panel(rightX,oy,fieldW,h,"SELECT BLUEPRINT",true)
    for j=start,finish do local id=Data.runeOrder[j]; local r=Data.runes[id]; UI.button("blueprint_option"..j,rightX+10,oy+34+(j-start)*30,fieldW-20,24,r.name,true,self.buttons,id==self.setup.blueprint and C.colors.teal or r.color) end
  end

  UI.button("back",24,654,210,48,"BACK",true,self.buttons,C.colors.brass,{title="RETURN TO TITLE",body="Leave setup without starting or changing profile progression."})
  UI.button("start",1008,654,248,48,"ENTER SURGE",true,self.buttons,C.colors.danger,{title="BEGIN SURGE 1",body="Start with "..selected.name.." in "..arena.name.." at Temper "..self.setup.temper..".",width=380})
end
function Game:drawLevelUp()
  UI.setColor({0,0,0,0.72}); love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.text); love.graphics.printf("INSIGHT — LEVEL "..self.run.player.level,0,170,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  for i,choice in ipairs(self.levelChoices) do
    local x=214+(i-1)*294
    UI.panel(x,225,270,230,nil,true)
    UI.setColor(i==1 and C.colors.teal or (i==2 and C.colors.magenta or C.colors.brassLight)); love.graphics.circle("fill",x+135,270,26)
    UI.setColor(C.colors.text); love.graphics.printf(i.."  "..choice.name,x+18,315,234,"center")
    UI.setColor(C.colors.muted); love.graphics.printf(choice.desc,x+22,352,226,"center")
    UI.button("level"..i,x+48,406,174,34,"CHOOSE",true,self.buttons,C.colors.teal)
    UI.queueTooltip(x,225,270,230,choice.name,choice.desc.."\n\n"..(choice.detail or "").."\nDURATION: current run only. INPUT: click CHOOSE or press "..i..".",390)
  end
end

function Game:drawPause()
  UI.setColor({0,0,0,0.72}); love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  UI.panel(450,175,380,360,"PAUSED",true)
  UI.button("resume",490,260,300,52,"RESUME",true,self.buttons,C.colors.teal)
  UI.button("pause_settings",490,330,300,52,"SETTINGS & AUDIO",true,self.buttons,C.colors.magenta)
  UI.button("savequit",490,400,300,52,"SAVE AT SURGE START & TITLE",true,self.buttons,C.colors.brassLight)
  UI.setColor(C.colors.muted); love.graphics.printf("Audio, flashes, and camera feedback can be changed without ending the run.",480,475,320,"center")
end

function Game:drawFocusOverlay()
  UI.setColor({0,0,0,0.64}); love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  UI.panel(170,110,940,500,"FOCUS DETAIL — release Tab to resume",true)
  for i,focus in ipairs(self.run.foci) do
    local y=155+(i-1)*68; local fd=Data.foci[focus.id]; UI.setColor(fd.color); love.graphics.circle("fill",205,y+22,13)
    UI.setColor(C.colors.text); love.graphics.print(i.."  "..fd.name,230,y+4)
    UI.setColor(C.colors.muted); love.graphics.printf(Formula.describe(focus.compiled),230,y+28,820,"left")
  end
end

function Game:drawResult()
  self:drawMenuBackground(0.68)
  love.graphics.setFont(self.fonts.large); UI.setColor(self.result.won and C.colors.teal or C.colors.danger); love.graphics.printf(self.result.won and "CRUCIBLE CLEARED" or "WEAVE BROKEN",0,62,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal); UI.setColor(C.colors.text); love.graphics.printf(self.result.cause,0,122,C.virtualWidth,"center")
  UI.panel(140,170,1000,430,"RUN LEDGER",true)
  local stats={{"SURGE",self.result.wave.." / 12"},{"KILLS",math.floor(self.result.kills)},{"DAMAGE",math.floor(self.result.damage)},{"DAMAGE TAKEN",math.floor(self.result.damageTaken)},{"REACTIONS",self.result.reactions},{"EMBER THREAD","+"..self.result.reward}}
  for i,s in ipairs(stats) do local col=(i-1)%3;local row=math.floor((i-1)/3);local x=180+col*310;local y=215+row*70;UI.setColor(C.colors.muted);love.graphics.print(s[1],x,y);UI.setColor(C.colors.text);love.graphics.print(s[2],x,y+24) end
  UI.setColor(C.colors.brassLight); love.graphics.print("FINAL FORMULAS",180,370)
  for i,f in ipairs(self.result.build) do local fd=Data.foci[f.id]; UI.setColor(fd.color);love.graphics.circle("fill",190,404+(i-1)*25,7);UI.setColor(C.colors.text);love.graphics.print(fd.name.." — "..Formula.name(f.compiled or Formula.compile(f.runes,fd,{})),208,395+(i-1)*25) end
  if #self.result.deathLog>0 then local last=self.result.deathLog[#self.result.deathLog];UI.setColor(C.colors.danger);love.graphics.printf("FINAL CAUSE CHAIN: "..last.cause.." · "..math.floor(last.amount).." damage",720,400,360,"left") end
  UI.button("result_back",490,625,300,52,"RETURN TO LEDGER",true,self.buttons,C.colors.teal)
end

function Game:drawCodex()
  self:drawMenuBackground(0.76)
  love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.text);love.graphics.printf("CODEX OF PROVEN EFFECTS",0,24,C.virtualWidth,"center");love.graphics.setFont(self.fonts.normal)
  UI.panel(30,70,390,570,"REACTIONS",true);local y=108
  local reactionNames={burning_oil="Oil + Ember > Burning field",steam="Water + Ember > Steam",freeze="Water + Frost > Ice",conduction="Wet/Metal + Storm > Arc",corrosion="Acid + Seam > Opening",shatter="Ice + Force > Shatter",rime_cloud="Steam + Frost > Rime"}
  for id,label in U.stablePairs(reactionNames) do local rowY=y; local known=self.profile.codex.reactions[id]; UI.setColor(known and C.colors.teal or C.colors.muted,known and 1 or 0.35);love.graphics.print((known and "◆ " or "◇ ")..label,52,y);UI.queueTooltip(44,rowY-5,360,30,known and label or "UNPROVEN REACTION",known and reactionDetails[id] or "This profile has not observed the interaction yet. Reproduce the visible material/element pairing in combat to record its exact effect here.",390);y=y+34 end
  UI.panel(445,70,390,570,"MASTERWORKS",true);y=108
  for id,m in U.stablePairs(Data.masterworks) do local rowY=y; local known=self.profile.codex.masterworks[id]; local currentEffect="Awakening gives that Focus +45% damage and -18% Heat."; UI.setColor(known and C.colors.magenta or C.colors.muted,known and 1 or 0.35);love.graphics.print((known and "◆ " or "◇ ")..m.name,468,y);UI.setColor(C.colors.muted,0.7);love.graphics.printf(known and currentEffect or "Ingredients remain unproven.",488,y+20,320);UI.queueTooltip(460,rowY-5,360,66,known and m.name or "UNPROVEN MASTERWORK",known and (currentEffect.." Requires Rank-IV "..m.form..", Rank-IV "..m.element..", "..Data.principles[m.principle].name..", matching field proof, and one Seal. "..m.desc) or "Collect proof, a matching Principle, and a Seal to reveal this evolution.",420);y=y+72 end
  UI.panel(860,70,390,570,"HOW FORMULAS READ",true);UI.setColor(C.colors.text);love.graphics.printf("Read every socket from left to right.\n\nATTACK says what is cast.\nEFFECT is applied by that hit.\nMODIFIER changes the cast.\nTRIGGER starts a second effect.\nSUPPORT adds defense or field control.\n\nThe first Effect applies before a Trigger checks its target.",882,110,346,"left")
  UI.setColor(C.colors.brassLight);love.graphics.printf("Pulse > Brine > If Wet: Storm > Chain",882,300,346,"left")
  UI.setColor(C.colors.muted);love.graphics.printf("Pulse hits and makes targets Wet. Each wet target is struck by Storm, then the Storm effect jumps to three nearby targets.\n\nMana is the cast cost. Heat rises on each cast; reaching Max Heat causes the Focus's listed Overload.",882,342,346,"left")
  UI.button("codex_back",30,655,180,44,"BACK",true,self.buttons,C.colors.brass)
end

function Game:drawSettings()
  self:drawMenuBackground(0.76);love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.text);love.graphics.printf("ACCESSIBILITY & SETTINGS",0,24,C.virtualWidth,"center");love.graphics.setFont(self.fonts.normal)
  UI.panel(70,70,550,535,"READABILITY & SIMULATION",true)
  UI.panel(650,70,560,535,"DIFFICULTY & AUDIO",true)
  local function settingRow(x,y,w,label,key,value,tip,accent)
    UI.setColor(C.colors.text); love.graphics.print(label,x,y+4)
    UI.button("setting_"..key.."_down",x+w-176,y-6,40,36,"−",true,self.buttons,accent or C.colors.brass)
    UI.setColor(accent or C.colors.cyan); love.graphics.printf(string.format("%.0f%%",value*100),x+w-130,y+4,82,"center")
    UI.button("setting_"..key.."_up",x+w-42,y-6,40,36,"+",true,self.buttons,accent or C.colors.brass)
    UI.queueTooltip(x-8,y-10,w+16,46,label,tip,390)
  end
  local s=self.profile.settings
  settingRow(102,108,480,"PLAYER EFFECT OPACITY","opacity",s.playerEffects,"Player projectiles, material fields, impact art, and Overload effects. Aether and enemy telegraphs remain fully visible.",C.colors.teal)
  settingRow(102,162,480,"SCREEN SHAKE","shake",s.shake or 0.35,"Camera impulse from casts, impacts, Shield breaks, damage, boss attacks, and phase changes. The HUD remains stationary; zero disables it.",C.colors.brassLight)
  settingRow(102,216,480,"COMBAT FLASHES","flash",s.flashes or 1,"Brief cast, hit, damage, and boss-phase color washes. Telegraph shapes remain active when this is zero.",C.colors.magenta)
  settingRow(102,270,480,"GAME SPEED","speed",s.gameSpeed,"Combat simulation multiplier, including movement, attacks, materials, and timer. Menus remain real-time.",C.colors.brassLight)
  settingRow(102,324,480,"REACTION ARMING","arm",s.dangerArm or 1,"Warning-time multiplier before player-owned fire and acid can hurt the Weaver.",C.colors.danger)
     local rw,rh=love.graphics.getDimensions()
   UI.setColor(C.colors.brassLight);love.graphics.print("DISPLAY MODE",102,390)
   UI.button("display_mode",102,414,480,42,self:displayModeLabel(),true,self.buttons,C.colors.teal,{title="DISPLAY MODE",body="Windowed keeps a resizable window. Borderless Fullscreen fills the desktop without a title bar. Fullscreen uses the display mode. The world keeps nearest integer scaling while text and HUD stay on the native UI pass.",width=430})
   UI.setColor(C.colors.brassLight);love.graphics.print("NATIVE DISPLAY",102,474)
   UI.setColor(C.colors.cyan);love.graphics.printf(string.format("%d × %d · world canvas 640 × 360 · integer %d×",rw,rh,self.worldScale or 1),102,500,480,"left")
   UI.setColor(C.colors.muted);love.graphics.printf("The camera follows the player through the 1280 × 720 world. HUD and text render after the world upscale.",102,530,450,"left")settingRow(682,116,490,"ENEMY HEALTH","health",s.enemyHealth or 1,"Routine and elite maximum-health multiplier after Surge, Temper, and Endless scaling.",C.colors.danger)
  settingRow(682,174,490,"ENEMY DAMAGE","damage",s.enemyDamage or 1,"Routine and elite contact-damage multiplier after Surge and Temper scaling.",C.colors.danger)
  settingRow(682,232,490,"ENEMY SPEED","enemy_speed",s.enemySpeed or 1,"Routine and specialist movement multiplier after Temper scaling.",C.colors.danger)
  UI.setColor(C.colors.brassLight); love.graphics.print("AUDIO MIX",682,304); UI.setColor(C.colors.brass,0.65); love.graphics.rectangle("fill",682,330,490,2)
  settingRow(682,350,490,"MASTER","master",s.master or 0.75,"Final volume applied to music and sound effects.",C.colors.brassLight)
  settingRow(682,408,490,"MUSIC","music",s.music or 0.45,"State-aware layered score: arena motif, Forge rhythm, combat pressure, and boss replacement layer.",C.colors.teal)
  settingRow(682,466,490,"SOUND EFFECTS","sfx",s.effects or 0.75,"UI, cast, impact, reaction, pickup, Shield, damage, Overload, and boss cues.",C.colors.magenta)
  UI.setColor(C.colors.muted);love.graphics.printf("Difficulty assists preserve profile unlock eligibility; canonical Daily scoring expects 100%.",682,535,490,"left")
  UI.button("settings_back",70,625,180,44,"BACK",true,self.buttons,C.colors.brass)
end

function Game:drawHelp()
  UI.setColor({0,0,0,0.86});love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  UI.panel(180,70,920,580,"FIELD MANUAL",true)
  love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.teal);love.graphics.print("COMBAT",220,115);love.graphics.setFont(self.fonts.normal)
  UI.setColor(C.colors.text);love.graphics.printf("WASD / LEFT STICK — move\nMOUSE / RIGHT STICK — optional targeting bias\nTAB / LEFT TRIGGER — inspect all Foci\nESC / START — pause\nF10 — skip current Surge (prototype verification shortcut)",220,160,380,"left")
  love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.magenta);love.graphics.print("FORGE",650,115);love.graphics.setFont(self.fonts.normal)
  UI.setColor(C.colors.text);love.graphics.printf("Drag a Rune onto a socket to install.\nDrop it on an identical rank to merge.\nSelect a Satchel Rune to sell it.\nRight-click a socket to remove.\n1–4 — buy shop card\nR — reroll unlocked cards\nSpace / Enter — Ready\nCtrl+Z / Ctrl+Y — edit history",650,160,360,"left")
  UI.setColor(C.colors.brassLight);love.graphics.printf("FIELD ALCHEMY",220,360,380,"left");UI.setColor(C.colors.text);love.graphics.printf("Oil + Ember burns. Water + Frost freezes. Wet ground and metal conduct Storm. Acid marks routes. Force shatters ice. Player-owned reactions arm before causing reduced self-damage.",220,395,380,"left")
  UI.setColor(C.colors.brassLight);love.graphics.printf("READABILITY",650,360,360,"left");UI.setColor(C.colors.text);love.graphics.printf("Teal and cool colors identify your actions. Red-orange shapes are enemy danger. Hazard patterns remain visible when effects are reduced. Pause to adjust shake, flashes, music, and sound effects.",650,395,360,"left")
  UI.button("help_back",470,600,340,44,"RETURN",true,self.buttons,C.colors.teal)
end

function Game:runSelfTests()
  local function countEntries(registry)
    local count=0
    for _ in pairs(registry) do count=count+1 end
    return count
  end
  local errors=Formula.validateAll()
  assert(#errors==0,table.concat(errors,"\n"))
  assert(#Data.weaverOrder==8,"Expected 8 Weavers")
  assert(#Data.focusOrder==7,"Expected seven selected Foci")
  assert(#Data.runeOrder==36,"Expected 36 selected Runes")
  assert(#Data.arenaOrder==3,"Expected 3 arenas")
  assert(#Data.enemyOrder==12,"Expected 12 routine enemies")
  assert(#Data.specialists==5,"Expected 5 specialists")
  assert(countEntries(Data.principles)==6,"Expected 6 Principles")
  assert(countEntries(Data.masterworks)==5,"Expected 5 Masterworks")
  assert(countEntries(Data.bosses)==3,"Expected 3 final bosses")
  assert(countEntries(Data.contracts)==5,"Expected 5 prototype Contracts")
  assert(self.assets.ready,"Required character, enemy, or effect atlas failed to load")
  assert(#self.assets.weavers.quads==8 and #self.assets.enemies.quads==12 and #self.assets.effects.quads==8,"Asset atlas layout mismatch")
  assert(self.assets.focusPixelArt and self.assets.focusAnimationReady and #self.assets.foci.quads==10 and self.assets.foci.cellWidth==64 and self.assets.foci.cellHeight==64,"Pixel Focus base strip failed its 10 × 64px layout contract")
  for id in pairs(self.assets.focusIndex) do
    local cast=self.assets.focusCasts[id]
    assert(cast and #cast.quads==6 and cast.cellWidth==64 and cast.cellHeight==64,"Focus cast strip failed its 6 × 64px layout contract: "..id)
  end
  assert(self.assets.environmentReady and #self.assets.impacts.quads==8 and #self.assets.combatFeedback.quads==8 and #self.assets.materialFields.quads==8 and #self.assets.fieldStatus.quads==8 and #self.assets.foci.quads==10 and #self.assets.specialistsBosses.quads==8,"Environment, UI texture, Focus, specialist/boss, material, status, impact, or combat-feedback atlas failed to load")
  assert(self.assets.arenas.foundryMap and FoundryMap.logicalWidth==1280 and FoundryMap.logicalHeight==720 and FoundryMap.viewportWidth==640 and FoundryMap.viewportHeight==360,"Large 1280x720 Crucible Foundry world or 640x360 viewport failed to load")
  assert(FoundryMap.rooms.center.w>=960 and FoundryMap.rooms.center.h>=520,"Large Crucible Foundry center is not substantially larger")
  assert(self.audio.sounds.cast and self.audio.sounds.charge and self.audio.sounds.enemy_attack and self.audio.sounds.boss_slam and self.audio.sounds.reaction and self.audio.sounds.pickup,"Expanded sound-effect bank failed to synthesize")
  local score=self.audio:ensureMusic("foundry"); assert(score and score.bed and score.pulse and score.pressure and score.boss,"Layered background score failed to synthesize")
  local f=Formula.compile({{id="seek",rank=1},{id="split",rank=1},{id="needle",rank=2},{id="on_hit",rank=1},{id="storm",rank=1},{id="chain",rank=1}},Data.foci.coil,{})
  assert(f.valid and f.form=="needle" and f.payload.element=="storm","Formula parser failed trigger payload")
  local chainedStorm=Formula.compile({"pulse","on_hit","storm","chain","storm"},Data.foci.coil,{})
  assert(chainedStorm.valid and chainedStorm.trigger=="on_hit" and chainedStorm.payload.element=="storm" and chainedStorm.payload.chainElement=="storm" and math.floor(chainedStorm.payload.vectors.chain)==3,"Explicit On Hit + Storm + Chain + Storm order did not compile as shown")
  local wetStorm=Formula.compile({"pulse","brine","if_wet","storm","chain"},Data.foci.coil,{})
  assert(wetStorm.valid and wetStorm.element=="brine" and wetStorm.trigger=="on_hit" and wetStorm.payload.condition=="wet" and wetStorm.payload.element=="storm" and math.floor(wetStorm.payload.vectors.chain)==3,"Brine + If Wet + Storm + Chain order did not compile as shown")
  assert(Formula.name(wetStorm)=="Blast > Water > If target is Wet: Lightning > Chain Hits","Formula summary does not mirror socket order")
  for _,element in ipairs({"ember","frost","acid","brine","force"}) do
    local elemental=Formula.compile({"needle",element},Data.foci.surveyor,{})
    assert(elemental.valid and elemental.damage>=15,"Non-Storm element lacks a viable baseline: "..element)
  end
  local returning=Formula.compile({{id="returner",rank=1},{id="needle",rank=1}},Data.foci.mirror,{})
  assert(returning.valid and returning.vectors["return"],"Return vector failed compilation")
  assert(not Formula.compile({"pulse","split"},Data.foci.bell,{}).valid,"Incompatible Split + Pulse formula was accepted")
  assert(not Formula.compile({"pulse","chain"},Data.foci.bell,{}).valid,"Chain outside a triggered effect was accepted")
  assert(Formula.compile({"orbit","needle"},Data.foci.surveyor,{}).valid,"Orbit + Needle compatibility failed")
  local m=Materials.new();m:deposit(100,100,"water",1,"player",0);local events=m:applyElement(100,100,"frost",1,"player",0);assert(#events>0 and events[1].id=="freeze","Material freeze reaction failed")
  self:newRun(true)
  local animationFocus=self.run.foci[1]
  self.combat:beginFocusCastAnimation(animationFocus,"needle")
  assert(animationFocus.castFrame==1 and not animationFocus.castBeam,"Ordinary Focus cast animation did not start on frame one")
  self.combat:updateFocusCastAnimations(0.12)
  assert(animationFocus.castFrame==3,"Ordinary Focus cast animation did not advance at the configured frame rate")
  self.combat:updateFocusCastAnimations(0.30)
  assert(animationFocus.castFrame==nil,"Ordinary Focus cast animation did not return to its base sprite")
  self.combat:beginFocusCastAnimation(animationFocus,"beam")
  self.combat:updateFocusCastAnimations(0.30)
  assert(animationFocus.castFrame==6 and animationFocus.castBeam,"Beam Focus cast did not reach and hold its final frame")
  self.combat:updateFocusCastAnimations(0.10)
  assert(animationFocus.castFrame==6,"Beam Focus cast returned to base before the beam visual ended")
  self.combat:updateFocusCastAnimations(0.05)
  assert(animationFocus.castFrame==nil,"Beam Focus cast did not return to base after the beam visual ended")
  self.combat.enemies={}
  local wetTarget=self.combat:spawnEnemy("guard",620,360,false); wetTarget.hp=1000; wetTarget.maxHp=1000
  local chainTargets={}
  for index=1,3 do local enemy=self.combat:spawnEnemy("guard",620+index*38,360,false); enemy.hp=1000; enemy.maxHp=1000; chainTargets[#chainTargets+1]=enemy end
  self.combat:damageEnemy(wetTarget,wetStorm.damage,1,wetStorm.element,600,360,wetStorm)
  local chainHits=0; for _,enemy in ipairs(chainTargets) do if enemy.hp<1000 then chainHits=chainHits+1 end end
  assert(wetTarget.wet>0 and wetTarget.hp<1000-wetStorm.damage and chainHits==3,"Brine > If Wet > Storm > Chain did not execute in visible left-to-right order")
  self.combat.enemies={}
  self.combat:spawnProjectile(400,360,0,500,10,180,{form="needle"})
  local bounded=self.combat.projectiles[1]
  assert(bounded and bounded.maxRange==180 and bounded.travel==0,"Player projectile did not receive an explicit range budget")
  self.combat:updateProjectiles(1/60); local launchSpeed=U.length(bounded.vx,bounded.vy)
  for _=1,10 do self.combat:updateProjectiles(1/60) end
  assert(self.combat.projectiles[1] and U.length(bounded.vx,bounded.vy)>launchSpeed*1.2,"Player projectile speed remained linear through launch")
  for _=1,90 do self.combat:updateProjectiles(1/60) end
  assert(#self.combat.projectiles==0,"Player projectile survived beyond its maximum travel range")
  for _=1,C.maxEnemyProjectiles+30 do self.combat:spawnEnemyProjectile(200,200,600,200,150,5,"acid") end
  assert(#self.combat.enemyProjectiles==C.maxEnemyProjectiles,"Enemy projectile cap was not enforced")
  assert(self.combat.enemyProjectiles[1].maxRange<=460,"Enemy projectile exceeded its maximum travel range")
  self.combat.enemyProjectiles={}
  self.combat.enemies={}
  for index=1,4 do local enemy=self.combat:spawnEnemy("ashling",500+index*24,360,false); enemy.hp=100; enemy.maxHp=100; enemy.wet=4 end
  self.combat.materials:deposit(500,360,"water",1,"player",90)
  self.combat:applyElement(500,360,"storm",1,1,30)
  local conducted=0; for _,enemy in ipairs(self.combat.enemies) do if enemy.hp<100 then conducted=conducted+1 end end
  assert(conducted<=2,"Storm conduction recursively amplified beyond its two-target cap")
  self.combat.enemies={}
  local savedShake=self.profile.settings.shake
  self.profile.settings.shake=0; self.combat.shake=1
  local shakeX,shakeY=self.combat:cameraOffset(); assert(shakeX==0 and shakeY==0,"Zero screen-shake setting still moved the camera")
  self.profile.settings.shake=1
  shakeX,shakeY=self.combat:cameraOffset(); assert(math.abs(shakeX)<=2.67 and math.abs(shakeY)<=2.67,"Camera impulse exceeded its four-pixel-at-1080p cap")
  self.profile.settings.shake=savedShake
  local savedFlashes=self.profile.settings.flashes
  self.profile.settings.flashes=0; self.combat.flash=0; self.combat:addFlash(C.colors.danger,1); assert(self.combat.flash==0,"Zero combat-flash setting still queued a screen flash")
  self.profile.settings.flashes=savedFlashes
  self.combat:combatBurst("hit_spark",100,100,40,0.2,0); assert(self.combat.particles[#self.combat.particles].kind=="combat_effect","Combat-feedback burst was not queued")
  self.combat:updateFacing(self.run.player,-1); assert(self.run.player.facing==-1,"Player sprite did not face left from leftward travel")
  self.combat:updateFacing(self.run.player,1); assert(self.run.player.facing==1,"Player sprite did not face right from rightward travel")
  local facingEnemy=self.combat:spawnEnemy("ashling",self.run.player.x+100,self.run.player.y,false); local priorX=facingEnemy.x
  self.combat:updateEnemyBehavior(facingEnemy,0.1); self.combat:updateFacing(facingEnemy,facingEnemy.x-priorX); assert(facingEnemy.facing==-1,"Enemy sprite did not face its leftward travel")
  self.combat.enemies={}
  for _=1,120 do self.combat:update(1/60) end
  assert(self.run.player.hp>0,"Combat smoke test killed player unexpectedly")
  assert(#self.run.foci==1 and self.run.foci[1].compiled.valid,"Starter Focus invalid after combat")
  local completedWave=self.run.wave
  self.combat.timeLeft=0
  self.combat.enemies={}
  self.combat:checkWaveEnd(1/60)
  assert(self.state=="forge" and self.forge,"Combat did not transition into the Forge")
  local selectedFocus=self.run.foci[self.forge.selectedFocus]; local runeCount=#selectedFocus.runes; local inventoryCount=#self.run.inventory
  self.forge:installRune(1,runeCount+2); assert(#selectedFocus.runes==runeCount and #self.run.inventory==inventoryCount,"Forge allowed a gap in the left-to-right formula")
  local placement=self.forge:previewPlacement(selectedFocus,runeCount+1,1); assert(placement and placement.valid,"Forge valid-placement preview failed")
  self.run.foci[2]={id="coil",runes={},mana=Data.foci.coil.reservoir,strain=0,cooldown=0}
  self.combat:refreshFoci()
  local olderSocketId=self.forge:socketButtonId(1,runeCount+1)
  local newerSocketId=self.forge:socketButtonId(2,1)
  assert(olderSocketId~=newerSocketId,"Forge socket controls collide across Focus rows")
  self.forge.selectedFocus=1; self.forge.selectedRune=1
  self.forge.buttons={[olderSocketId]={x=0,y=0,w=20,h=20,enabled=true}}
  self.forge:mousepressed(10,10,1)
  assert(#selectedFocus.runes==runeCount+1 and #self.run.foci[2].runes==0,"Forge could not edit an older Focus after acquiring a newer Focus")
  local mergeSlot=1; local installed=selectedFocus.runes[mergeSlot]; installed.rank=math.min(installed.rank or 1,3)
  local rankBefore=installed.rank
  for i=#self.run.inventory,1,-1 do local entry=self.run.inventory[i]; if entry.id==installed.id and entry.rank==rankBefore then table.remove(self.run.inventory,i) end end
  self.run.bank=self.run.bank+10
  local bankBeforeMergePurchase=self.run.bank
  self.run.shopOffers[1]={kind="rune",id=installed.id,rank=rankBefore,rarity="common",price=1,locked=false}
  self.forge:buy(1)
  local dragIndex=nil; for i,entry in ipairs(self.run.inventory) do if entry.id==installed.id and entry.rank==rankBefore then dragIndex=i; break end end
  assert(dragIndex and installed.rank==rankBefore and self.run.bank==bankBeforeMergePurchase-1,"Buying a match for an installed Rune did not send the copy to the Satchel for a manual merge")
  local mergeSocketId=self.forge:socketButtonId(1,mergeSlot)
  self.forge.selectedRune=dragIndex; self.forge.dragRune={index=dragIndex,startX=0,startY=0}
  self.forge.buttons={[mergeSocketId]={x=0,y=0,w=20,h=20,enabled=true}}
  self.forge:mousereleased(10,10,1)
  assert(selectedFocus.runes[mergeSlot].rank==rankBefore+1 and not self.run.inventory[dragIndex],"Dragging an identical same-rank Satchel Rune did not merge the installed socket")
  local inventoryBeforeSale=#self.run.inventory; local bankBeforeSale=self.run.bank
  self.run.inventory[#self.run.inventory+1]={id="ember",rank=2}
  local saleIndex=#self.run.inventory; local saleValue=self.forge:sellValue(self.run.inventory[saleIndex])
  self.forge:sellRune(saleIndex)
  assert(#self.run.inventory==inventoryBeforeSale and self.run.bank==bankBeforeSale+saleValue,"Selling a Satchel Rune did not remove it and credit the exact displayed Aether value")
  local saleSnapshot=table.remove(self.forge.undo); self.forge:restore(saleSnapshot,self.forge.redo)
  assert(#self.run.inventory==inventoryBeforeSale+1 and self.run.bank==bankBeforeSale,"Forge undo did not restore both the sold Rune and its Aether")
     local foundry=FoundryMap
   assert(foundry:isWalkable(640,360,12),"Foundry center should be walkable")
   assert(not foundry:isWalkable(500,50,12),"Foundry furnace placement should be solid")
   assert(not foundry:isWalkable(140,260,12),"Foundry pipe placement should be solid")
   local blockedX,blockedY=foundry:resolveMovement(100,360,-100,360,12)
   assert(blockedX==100 and blockedY==360,"Foundry outer movement boundary failed")
   local clearX,clearY=foundry:resolveMovement(640,360,700,360,12)
   assert(clearX==700 and clearY==360,"Foundry walkable movement was incorrectly blocked")
   assert(#foundry.interactables>=4 and #foundry.hazards>=2,"Foundry interactive metadata is incomplete")
   foundry:resetInteractive()
   local doorMessage=foundry:interactAt(176,340,64)
   assert(doorMessage and foundry.interactables[1].open,"Foundry door did not toggle open")
   assert(foundry:isWalkable(176,340,12),"Open Foundry door remained blocked")
   foundry:interactAt(176,340,64)
   assert(not foundry.interactables[1].open,"Foundry door did not toggle closed")
   local consoleMessage=foundry:interactAt(624,148,64)
   assert(consoleMessage and foundry.interactables[3].powered,"Foundry console did not toggle powered state")
   foundry:resetInteractive()self:startNextWave()
  assert(self.state=="combat" and self.run.wave==completedWave+1,"Forge did not transition into the next Surge")
  Save.clearRun()
  require("tests.run_integrity").run()
  require("tests.expedition").run()
  require("tests.foundation").run()
  print("CINDERWEAVE_TEST_PASS")
end

require("src.setup_screen")(Game)
return Game
