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
  {id="armor",name="Armor",amount=10,short="Add 10 Armor to reduce incoming Vitality damage."},
  {id="magnet",name="Magnet",amount=0.10,short="Aether attraction radius +10%."},
  {id="stability",name="Stability",amount=0.10,short="Heat cooling and Max Heat +10%."},
  {id="speed",name="Speed",amount=0.10,short="Weaver movement speed +10%."},
}

local reactionDetails = {
  burning_oil="Ember consumes part of an oil/resin cell, creates an armed burning field, and records Ember field proof. Player-owned fire waits for the configured reaction-arm delay before it can hurt the Weaver.",
  steam="Ember converts part of water or brine into translucent steam. Frost can then turn that steam into rime.",
  freeze="Frost consumes most water and part of brine in the struck cell, creates ice, slows movement over it, and records Frost field proof.",
  conduction="Storm striking conductivity above 0.12 arcs once through up to two wet or conductive enemies within 175 units. A short per-target lock prevents recursive Storm loops.",
  corrosion="Acid deposits a persistent damaging field, increases subsequent damage to affected enemies up to 45%, and records Acid field proof.",
  shatter="Force removes 85% of the ice in the struck cell and records an Ice Shatter reaction.",
  rime_cloud="Frost converts part of a steam cell into ice while reducing the remaining steam.",
}

local function ranked(value,rank)
  return (value or 0)*(1+((rank or 1)-1)*0.34)
end

local function armorReduction(armor)
  return U.clamp(armor/(armor+100),0,0.65)
end

function Game.new(args)
  local self=setmetatable({state="title",previousState=nil,settingsReturnState=nil,buttons={},profile=Save.loadProfile(),run=nil,combat=nil,forge=nil,levelChoices=nil,result=nil,showFocus=false,helpPage=1,setup={weaver=1,arena=1,temper=0,mode="standard",contract=1,blueprint="storm"},scale=1,offsetX=0,offsetY=0,args=args or {}},Game)
  self.assets=Assets.new()
  UI.setSkin(self.assets.uiTexture)
  self.audio=Audio.new(self.profile.settings)
  self:resize(love.graphics.getDimensions())
  if os.getenv("CINDERWEAVE_TEST") == "1" or hasArg(args,"--test") then self:runSelfTests(); love.event.quit(0) end
  if os.getenv("CINDERWEAVE_SMOKE") == "1" then
    self.setup.weaver=3
    self.setup.arena=1
    self:newRun()
    self.run.wave=6
    self.combat:startWave(6)
    self.smokeTimer=0
    self.smokeFile="smoke-combat.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_FORGE") == "1" then
    self:openTestChamber()
    self.run.inventory[1].rank=1
    self.run.foci[1].runes[1]={id=self.run.inventory[1].id,rank=1}
    self.combat:refreshFoci()
    self.forge.selectedFocus=1
    self.forge.selectedRune=1
    self.smokeTimer=0
    self.smokeFile="smoke-forge.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_SETUP") == "1" then
    self.state="setup"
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

function Game:resize(w,h)
  self.scale=math.min(w/C.virtualWidth,h/C.virtualHeight)
  self.offsetX=(w-C.virtualWidth*self.scale)/2
  self.offsetY=(h-C.virtualHeight*self.scale)/2
  self.dpiScale=love.graphics.getDPIScale()
  local density=math.max(1,math.floor(self.scale*self.dpiScale*4+0.5)/4)
  if density~=(self.fontDensity or 0) then
    self.fontDensity=density
    self.fonts={
      small=love.graphics.newFont(12,"normal",density),
      normal=love.graphics.newFont(15,"normal",density),
      medium=love.graphics.newFont(21,"normal",density),
      large=love.graphics.newFont(40,"normal",density),
    }
    love.graphics.setFont(self.fonts.normal)
  end
end

function Game:toVirtual(x,y)
  return (x-self.offsetX)/self.scale,(y-self.offsetY)/self.scale
end

function Game:shutdown()
  if self.audio then self.audio:stop() end
  Save.writeProfile(self.profile)
end

function Game:newRun(skipState)
  local weaverId=Data.weaverOrder[self.setup.weaver]
  local w=Data.weavers[weaverId]
  local maxHp=w.mods.maxHp or 100
  local maxWard=20+(w.mods.ward or 0)
  if self.setup.mode=="daily" then love.math.setRandomSeed(tonumber(os.date("%Y%m%d"))) end
  local startRunes={}
  for _,id in ipairs(w.runes) do startRunes[#startRunes+1]={id=id,rank=1} end
  self.run={
    version=1,weaver=weaverId,arena=Data.arenaOrder[self.setup.arena],temper=self.setup.temper,mode=self.setup.mode,contract=self.setup.contract,blueprint=self.setup.blueprint,
    wave=1,bank=0,seals=0,rerolls=0,principles={},evidence={},inventory={{id="pulse",rank=1},{id="frost",rank=1},{id="on_hit",rank=1}},shopOffers=nil,shopLocks={},
    foci={{id=w.focus,runes=startRunes,mana=Data.foci[w.focus].reservoir,strain=0,cooldown=0}},
    player={x=C.virtualWidth/2,y=C.virtualHeight/2,radius=12,hp=maxHp,maxHp=maxHp,ward=maxWard,maxWard=maxWard,wardDelay=0,invuln=0,speed=195*(1+(w.mods.speed or 0)),facing=1,magnet=68,level=1,xp=0,xpNext=12,stats={power=w.mods.power or 0,haste=0,reach=0,area=0,duration=0,force=0,precision=0,fortune=0,magnet=0,alchemy=w.mods.alchemy or 0,armor=0,evasion=0,stability=0,speed=0}},
    stats={kills=0,damage=0,damageTaken=0,reactions={},overloads=0,aetherCollected=0,bestSurge=1,started=os.time()},deathLog={},
  }
  self.combat=Combat.new(self,self.run)
  self.forge=nil
  if not skipState then self.state="combat" end
  self.profile.stats.runs=(self.profile.stats.runs or 0)+1
  Save.writeProfile(self.profile)
end

function Game:continueRun()
  local run=Save.loadRun()
  if not run then return end
  self.run=run
  self.combat=Combat.new(self,run)
  self.combat.active=false
  self.forge=Forge.new(self,self.combat,false)
  self.state="forge"
end

function Game:openTestChamber()
  self:newRun(true)
  self.run.bank=9999
  self.run.seals=9
  self.run.principles={conduction=true,momentum=true,volatility=true,boundaries=true,hunger=true,echoes=true}
  self.run.evidence={storm=true,frost=true,ember=true,acid=true}
  self.run.inventory={}
  for _,id in ipairs(Data.runeOrder) do self.run.inventory[#self.run.inventory+1]={id=id,rank=4} end
  while #self.run.foci<C.maxFoci do local id=Data.focusOrder[#self.run.foci+1]; self.run.foci[#self.run.foci+1]={id=id,runes={},mana=Data.foci[id].reservoir,strain=0,cooldown=0} end
  self.combat:refreshFoci()
  self.combat.active=false
  self.forge=Forge.new(self,self.combat,true)
  self.state="forge"
end

function Game:openForge(combat)
  self.combat=combat
  self.run.stats.kills=self.run.stats.kills+combat.stats.kills
  self.run.stats.damage=self.run.stats.damage+combat.stats.damage
  self.forge=Forge.new(self,combat,false)
  self.state="forge"
  Save.writeRun(self.run)
end

function Game:startNextWave()
  if self.run.mode=="endless" and self.run.wave>=12 then self.run.wave=9 else self.run.wave=self.run.wave+1 end
  self.run.rerolls=0
  self.run.shopOffers=nil
  self.combat:startWave(self.run.wave)
  self.state="combat"
end

function Game:queueLevelUp()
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
    detail=string.format("Incoming-hit reduction changes from %.1f%% to %.1f%%. Armor reduces the complete hit first, then Ward absorbs the reduced damage before Vitality.",armorReduction(current)*100,armorReduction(current+stat.amount)*100)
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
      if entry.rank<4 then upgrades[#upgrades+1]={focusIndex=focusIndex,slot=slot,id=entry.id,rank=entry.rank} end
    end
  end
  local upgrade=#upgrades>0 and upgrades[love.math.random(#upgrades)] or nil
  local upgradeChoice
  if upgrade then
    local installed=Data.runes[upgrade.id]
    upgradeChoice={kind="upgrade",focusIndex=upgrade.focusIndex,slot=upgrade.slot,id=upgrade.id,fromRank=upgrade.rank,name="Polish "..installed.name,desc=string.format("Focus %d socket %d: Rank %s > %s.",upgrade.focusIndex,upgrade.slot,string.rep("I",upgrade.rank),string.rep("I",upgrade.rank+1)),detail=string.format("This installed Rune gains 34%% rank scaling: Damage %.0f > %.0f, Mana %.0f > %.0f, and Heat %.0f > %.0f where that value applies.",ranked(installed.damage,upgrade.rank),ranked(installed.damage,upgrade.rank+1),ranked(installed.mana,upgrade.rank),ranked(installed.mana,upgrade.rank+1),ranked(installed.strain,upgrade.rank),ranked(installed.strain,upgrade.rank+1))}
  else
    upgradeChoice={kind="repair",name="Field Repair",desc="Restore 12 Vitality now.",detail=string.format("Vitality %.0f / %.0f > %.0f / %.0f. No installed Rune is below Rank IV, so this Insight becomes a repair.",self.run.player.hp,self.run.player.maxHp,math.min(self.run.player.maxHp,self.run.player.hp+12),self.run.player.maxHp)}
  end
  return {
    {kind="stat",id=stat.id,amount=stat.amount,name=stat.name,desc=stat.short,detail=detail},
    {kind="rune",id=runeId,name=rune.name,desc="Gain Rank-I "..runeJobs[rune.class].." Rune: "..rune.desc,detail=string.format("Sent to the Forge satchel; it is not installed automatically. Rank I contributes %.0f Damage, %.0f Mana, and %.0f Heat where those values apply. Two equal-rank satchel copies fuse automatically.",ranked(rune.damage,1),ranked(rune.mana,1),ranked(rune.strain,1))},
    upgradeChoice,
  }
end

function Game:chooseLevel(index)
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
  self.state="combat"
  self.audio:play("select",1.15)
end

function Game:endRun(won,cause)
  if not self.run then return end
  local reactions=0; for _ in pairs(self.run.stats.reactions) do reactions=reactions+1 end
  local reward=math.max(1,math.floor(self.run.wave/2))+self.run.temper*2+(won and 8 or 0)+math.min(5,reactions)
  self.profile.emberThread=(self.profile.emberThread or 0)+reward
  self.profile.stats.bestSurge=math.max(self.profile.stats.bestSurge or 0,self.run.wave)
  if won then self.profile.stats.wins=(self.profile.stats.wins or 0)+1 end
  self.result={won=won,cause=cause,reward=reward,wave=self.run.wave,kills=self.run.stats.kills+(self.combat and self.combat.stats.kills or 0),damage=self.run.stats.damage+(self.combat and self.combat.stats.damage or 0),damageTaken=self.run.stats.damageTaken,reactions=reactions,build=U.copy(self.run.foci),deathLog=U.copy(self.run.deathLog)}
  Save.clearRun(); Save.writeProfile(self.profile)
  self.state="result"
  self.audio:play(won and "win" or "hurt",won and 1 or 0.6)
end

function Game:update(dt)
  if self.state=="combat" then self.combat:update(dt)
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
  if key=="f1" then
    if self.state=="help" then self.state=self.previousState or "title" else self.previousState=self.state; self.state="help" end
    return
  end
  if self.state=="combat" then
    if key=="escape" then self.state="pause"
    elseif key=="tab" then self.showFocus=true
    elseif key=="f10" then self.combat:skipWave()
    end
  elseif self.state=="pause" then if key=="escape" then self.state="combat" elseif key=="q" then Save.writeRun(self.run); self.state="title" end
  elseif self.state=="forge" then self.forge:keypressed(key)
  elseif self.state=="levelup" then if key>="1" and key<="3" then self:chooseLevel(tonumber(key)) end
  elseif self.state=="setup" then if key=="return" or key=="space" then self:newRun() elseif key=="escape" then self.state="title" end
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
  if button=="start" then self:keypressed("escape") elseif button=="back" then self:keypressed("f1") elseif button=="a" and self.state=="levelup" then self:chooseLevel(1) end
end

function Game:mousepressed(x,y,button)
  x,y=self:toVirtual(x,y)
  if self.state=="forge" then self.forge:mousepressed(x,y,button); return end
  for id,rect in pairs(self.buttons) do
    if U.rectContains(rect,x,y) and rect.enabled then
      if id=="new" then self.state="setup"
      elseif id=="continue" then self:continueRun()
      elseif id=="test" then self:openTestChamber()
      elseif id=="codex" then self.state="codex"
      elseif id=="settings" then self.settingsReturnState="title"; self.state="settings"
      elseif id=="pause_settings" then self.settingsReturnState="pause"; self.state="settings"
      elseif id=="quit" then love.event.quit()
      elseif id:match("weaver") then self.setup.weaver=tonumber(id:match("%d+"))
      elseif id:match("arena") then self.setup.arena=tonumber(id:match("%d+"))
      elseif id=="temper_down" then self.setup.temper=math.max(0,self.setup.temper-1)
      elseif id=="temper_up" then self.setup.temper=math.min(5,self.setup.temper+1)
      elseif id=="mode" then local modes={"standard","daily","endless","custom"}; local _,i=U.contains(modes,self.setup.mode); self.setup.mode=modes[i%#modes+1]
      elseif id=="contract" then self.setup.contract=self.setup.contract%#Data.contracts+1
      elseif id=="blueprint" then local _,i=U.contains(Data.runeOrder,self.setup.blueprint); self.setup.blueprint=Data.runeOrder[i%#Data.runeOrder+1]
      elseif id=="start" then self:newRun()
      elseif id=="back" then self.state="title"
      elseif id:match("level") then self:chooseLevel(tonumber(id:match("%d+")))
      elseif id=="resume" then self.state="combat"
      elseif id=="savequit" then Save.writeRun(self.run); self.state="title"
      elseif id=="result_back" then self.state="title"
      elseif id:match("setting_") then self:changeSetting(id)
      elseif id=="settings_back" then self.state=self.settingsReturnState or "title"; self.settingsReturnState=nil
      elseif id=="help_back" or id=="codex_back" then self.state="title"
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

function Game:draw()
  love.graphics.origin()
  love.graphics.clear(0.01,0.01,0.015,1)
  love.graphics.push("all")
  love.graphics.translate(self.offsetX,self.offsetY)
  love.graphics.scale(self.scale,self.scale)
  love.graphics.setFont(self.fonts.normal)
  local mouseX,mouseY=self:toVirtual(love.mouse.getPosition())
  UI.beginFrame(mouseX,mouseY)
  self.buttons={}
  if self.state=="combat" then self.combat:draw(); if self.showFocus then self:drawFocusOverlay() end
  elseif self.state=="forge" then self.forge:draw()
  elseif self.state=="title" then self:drawTitle()
  elseif self.state=="setup" then self:drawSetup()
  elseif self.state=="levelup" then self.combat:draw(); self:drawLevelUp()
  elseif self.state=="pause" then self.combat:draw(); self:drawPause()
  elseif self.state=="result" then self:drawResult()
  elseif self.state=="codex" then self:drawCodex()
  elseif self.state=="settings" then self:drawSettings()
  elseif self.state=="help" then if self.previousState=="combat" and self.combat then self.combat:draw() end; self:drawHelp() end
  UI.drawPendingTooltip()
  love.graphics.pop()
  if self.smokeCaptureRequested and not self.smokeCaptured then
    self.smokeCaptured=true
    love.graphics.captureScreenshot(function(imageData)
      local fileData=imageData:encode("png")
      local path=love.filesystem.getWorkingDirectory().."/"..(self.smokeFile or "smoke.png")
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
  if self.assets then self.assets:drawMenuBackdrop(0,0,C.virtualWidth,C.virtualHeight,1) end
  UI.setColor(C.colors.background,dim or 0.68); love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  love.graphics.setBlendMode("add","alphamultiply")
  UI.setColor(C.colors.teal,0.035); love.graphics.circle("fill",210,170,210)
  UI.setColor(C.colors.fire,0.028); love.graphics.circle("fill",1080,570,260)
  love.graphics.setBlendMode("alpha")
end

function Game:drawTitle()
  self:drawMenuBackground(0.42)
  love.graphics.setFont(self.fonts.large); love.graphics.setColor(0,0,0,0.75); love.graphics.printf("CINDERWEAVE",2,95,C.virtualWidth,"center"); UI.setColor(C.colors.text); love.graphics.printf("CINDERWEAVE",0,92,C.virtualWidth,"center")
  UI.setColor(C.colors.teal,0.75); love.graphics.rectangle("fill",490,137,300,2,1,1)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.brassLight); love.graphics.printf("PROGRAM THE STORM. SURVIVE THE FALLOUT.",0,145,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  UI.panel(430,205,420,418)
  UI.button("new",475,238,330,52,"NEW CRUCIBLE",true,self.buttons,C.colors.teal,{title="START A NEW RUN",body="Opens run setup. Choose one of eight Weaver starters, one of three material arenas, Temper 0–5, a stored but not-yet-evaluated Contract target, and a Rune Blueprint before Surge 1.",width=390})
  UI.button("continue",475,302,330,46,"CONTINUE AT FORGE",Save.loadRun()~=nil,self.buttons,C.colors.brassLight,{title="RESUME SAVED FORGE",body=Save.loadRun() and "Loads the last Forge-entry snapshot: Weaver, current Surge, Foci, installed formulas, satchel, Aether, Seals, shop offers, and locks." or "No Forge-entry snapshot exists. The game creates one automatically whenever combat enters the Forge.",width=380})
  UI.button("test",475,360,330,46,"FORMULA TEST CHAMBER",true,self.buttons,C.colors.magenta,{title="UNRESTRICTED BUILD LAB",body="Starts a non-progression Forge with 9,999 Aether, 9 Seals, all current Runes at Rank IV, six Foci, every Principle, and field proof. It cannot advance a run.",width=390})
  UI.button("codex",475,418,330,46,"CODEX",true,self.buttons,C.colors.brass,{title="REACTIONS, MASTERWORKS, AND FORMULAS",body="Shows proven reactions, revealed Masterwork requirements, and the left-to-right rules used by Formula sockets.",width=380})
  UI.button("settings",475,476,330,46,"ACCESSIBILITY & SETTINGS",true,self.buttons,C.colors.brass,{title="ACCESSIBILITY, FEEDBACK, AND AUDIO",body="Adjust effect opacity, screen shake, combat flashes, simulation speed, reaction warnings, enemy assists, and separate Master, Music, and Sound Effects levels.",width=400})
  UI.button("quit",475,534,330,46,"QUIT",true,self.buttons,C.colors.danger)
  UI.setColor(C.colors.muted); love.graphics.printf("Illustrated prototype · Love2D 11.5 · F1 for controls",0,660,C.virtualWidth,"center")
  UI.setColor(C.colors.cyan); love.graphics.print("EMBER THREAD  "..(self.profile.emberThread or 0),24,680)
end

function Game:weaverContext(id)
  local w=Data.weavers[id]
  local fd=Data.foci[w.focus]
  local maxHp=w.mods.maxHp or 100
  local maxWard=20+(w.mods.ward or 0)
  local speed=195*(1+(w.mods.speed or 0))
  local compiled=Formula.compile(w.runes,fd,{power=w.mods.power or 0,area=0,reach=0})
  local runeNames={}; for _,runeId in ipairs(w.runes) do runeNames[#runeNames+1]=Data.runes[runeId].name end
  return string.format("%d Vitality · %d Ward · %.0f movement speed\n%s · %s · %d sockets\n%s\nSTART: %s\nRESULT: %s\nEvery %.2fs · %s\nWEAVER: %s",maxHp,maxWard,speed,fd.name,fd.role,fd.capacity,fd.summary,table.concat(runeNames," > "),Formula.explain(compiled),fd.interval+fd.reset/compiled.repeatCount,Formula.describe(compiled),w.runtimeDesc or w.desc)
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
  self:drawMenuBackground(0.72)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.text); love.graphics.printf("PREPARE THE CRUCIBLE",0,20,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  UI.panel(18,60,780,420,"WEAVER — HOVER A CARD FOR STARTING STATS AND FORMULA")
  for i,id in ipairs(Data.weaverOrder) do
    local col=(i-1)%4; local row=math.floor((i-1)/4); local x=32+col*188; local y=96+row*178; local w=Data.weavers[id]
    local selected=self.setup.weaver==i
    UI.panel(x,y,174,162,nil,selected)
    local breath=selected and math.sin(love.timer.getTime()*3+i)*0.018 or 0
    if not self.assets:drawWeaver(id,x+28,y+82,58,1,false,1+breath,1-breath,selected and breath*0.18 or 0) then UI.setColor(w.color); love.graphics.circle("fill",x+28,y+42,16); love.graphics.polygon("fill",x+28,y+18,x+19,y+37,x+37,y+37) end
    UI.setColor(C.colors.text); love.graphics.print(w.name,x+60,y+14)
    love.graphics.setFont(self.fonts.small); UI.setColor(C.colors.brassLight); love.graphics.printf(w.title,x+60,y+38,104,"left")
    UI.setColor(C.colors.text,0.82); love.graphics.printf(w.runtimeDesc or w.desc,x+10,y+90,154,"left"); love.graphics.setFont(self.fonts.normal)
    self.buttons["weaver"..i]={x=x,y=y,w=174,h=162,enabled=true}
    UI.queueTooltip(x,y,174,162,w.name.." · "..w.title,self:weaverContext(id),430)
  end
  UI.panel(816,60,446,570,"RUN PARAMETERS",true)
  UI.setColor(C.colors.muted); love.graphics.print("ARENA",838,98)
  for i,id in ipairs(Data.arenaOrder) do local y=124+(i-1)*66; local a=Data.arenas[id]; UI.button("arena"..i,838,y,402,54,a.name.."\n"..(a.runtimeDesc or a.desc),true,self.buttons,self.setup.arena==i and C.colors.teal or C.colors.brass,{title=a.name,body=self:arenaContext(id),width=430}) end
  UI.setColor(C.colors.muted); love.graphics.print("TEMPER",838,334)
  UI.button("temper_down",838,360,48,42,"−",true,self.buttons,C.colors.brass)
  UI.setColor(C.colors.text); love.graphics.printf(self.setup.temper.." / 5",894,370,98,"center")
  UI.button("temper_up",1000,360,48,42,"+",true,self.buttons,C.colors.brass)
  local temper=self.setup.temper
  local conversion=temper>=3 and 25 or math.floor((self.profile.settings.aetherConversion or 0.40)*100+0.5)
  UI.queueTooltip(838,348,210,60,"TEMPER "..temper,string.format("ENEMY BASELINE: +%d%% health · +%d%% damage · +%.1f%% speed before Surge scaling and Settings assists.\nRUN REWARD: +%d Ember Thread at run end.\nMISSED AETHER: %d%% converts to Forge bank; it grants no Insight XP.",temper*10,temper*8,temper*2.5,temper*2,conversion),390)
  local modeTips={standard="12 Surges using the listed durations, ordinary profile unlocks, and the selected arena/Contract/Blueprint.",daily="Uses a date-derived random seed and 90% Surge duration. Current prototype keeps score locally; network submission is not implemented.",endless="Plays the canonical 12 Surges, then loops Surges 9–12 with +38% enemy health and +15% damage per completed loop.",custom="Uses the same run structure while applying the enemy health, damage, speed, and reaction-arm assists configured in Settings."}
  UI.button("mode",838,420,402,42,"MODE: "..self.setup.mode:upper(),true,self.buttons,C.colors.magenta,{title=self.setup.mode:upper().." MODE",body=modeTips[self.setup.mode],width=350})
  local contract=Data.contracts[self.setup.contract]
  UI.button("contract",838,470,402,52,"CONTRACT: "..contract.name.."\n"..contract.desc,true,self.buttons,C.colors.brassLight,{title=contract.name,body="AUTHORED CONDITION: "..contract.desc.."\nTARGET VALUE: "..contract.goal..". AUTHORED REWARD: "..contract.reward.." Ember Thread.\nCURRENT PROTOTYPE: setup stores this Contract's index in the run, but completion is not evaluated and the listed reward is not granted yet.",width=410})
  local blueprint=Data.runes[self.setup.blueprint]
  UI.button("blueprint",838,532,402,42,"BLUEPRINT ×3: "..blueprint.name,true,self.buttons,blueprint.color,{title="BLUEPRINT · "..blueprint.name,body="Multiplies this exact Rune's base Salvage Market draw weight by 3.00 before owned-element, owned-class, and early-Form factors. It does not guarantee the Rune, change its price, or remove alternatives.\nRUNE: "..blueprint.class:upper().." · "..blueprint.desc,width=410})
  UI.button("back",18,650,160,48,"BACK",true,self.buttons,C.colors.brass,{title="RETURN TO TITLE",body="Leave setup without starting or changing profile progression."})
  UI.button("start",1002,650,260,48,"ENTER SURGE",true,self.buttons,C.colors.teal,{title="BEGIN SURGE 1",body="Start with "..Data.weavers[Data.weaverOrder[self.setup.weaver]].name.." in "..Data.arenas[Data.arenaOrder[self.setup.arena]].name.." at Temper "..self.setup.temper..". The first Forge-entry autosave occurs after this Surge.",width=380})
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
  settingRow(102,162,480,"SCREEN SHAKE","shake",s.shake or 0.35,"Camera impulse from casts, impacts, Ward breaks, damage, boss attacks, and phase changes. The HUD remains stationary; zero disables it.",C.colors.brassLight)
  settingRow(102,216,480,"COMBAT FLASHES","flash",s.flashes or 1,"Brief cast, hit, damage, and boss-phase color washes. Telegraph shapes remain active when this is zero.",C.colors.magenta)
  settingRow(102,270,480,"GAME SPEED","speed",s.gameSpeed,"Combat simulation multiplier, including movement, attacks, materials, and timer. Menus remain real-time.",C.colors.brassLight)
  settingRow(102,324,480,"REACTION ARMING","arm",s.dangerArm or 1,"Warning-time multiplier before player-owned fire and acid can hurt the Weaver.",C.colors.danger)
  local rw,rh=love.graphics.getDimensions()
  UI.setColor(C.colors.brassLight);love.graphics.print("NATIVE DISPLAY",102,390)
  UI.setColor(C.colors.cyan);love.graphics.printf(string.format("%d × %d · %.2f× layout · %.2f× DPI",rw,rh,self.scale,self.dpiScale or 1),102,422,480,"left")
  UI.setColor(C.colors.muted);love.graphics.printf("The world can move under camera impulse; the HUD remains fixed and rasterizes directly at window resolution.",102,462,450,"left")
  settingRow(682,116,490,"ENEMY HEALTH","health",s.enemyHealth or 1,"Routine and elite maximum-health multiplier after Surge, Temper, and Endless scaling.",C.colors.danger)
  settingRow(682,174,490,"ENEMY DAMAGE","damage",s.enemyDamage or 1,"Routine and elite contact-damage multiplier after Surge and Temper scaling.",C.colors.danger)
  settingRow(682,232,490,"ENEMY SPEED","enemy_speed",s.enemySpeed or 1,"Routine and specialist movement multiplier after Temper scaling.",C.colors.danger)
  UI.setColor(C.colors.brassLight); love.graphics.print("AUDIO MIX",682,304); UI.setColor(C.colors.brass,0.65); love.graphics.rectangle("fill",682,330,490,2)
  settingRow(682,350,490,"MASTER","master",s.master or 0.75,"Final volume applied to music and sound effects.",C.colors.brassLight)
  settingRow(682,408,490,"MUSIC","music",s.music or 0.45,"State-aware layered score: arena motif, Forge rhythm, combat pressure, and boss replacement layer.",C.colors.teal)
  settingRow(682,466,490,"SOUND EFFECTS","sfx",s.effects or 0.75,"UI, cast, impact, reaction, pickup, Ward, damage, Overload, and boss cues.",C.colors.magenta)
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
  assert(#Data.focusOrder==10,"Expected 10 Focus chassis")
  assert(#Data.runeOrder==33,"Expected 33 prototype Runes")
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
  assert(self.audio.sounds.cast and self.audio.sounds.charge and self.audio.sounds.enemy_attack and self.audio.sounds.boss_slam and self.audio.sounds.reaction and self.audio.sounds.pickup,"Expanded sound-effect bank failed to synthesize")
  local score=self.audio:ensureMusic("foundry"); assert(score and score.bed and score.pulse and score.pressure and score.boss,"Layered background score failed to synthesize")
  local f=Formula.compile({{id="seek",rank=1},{id="split",rank=1},{id="needle",rank=2},{id="on_hit",rank=1},{id="storm",rank=1},{id="chain",rank=1}},Data.foci.coil,{})
  assert(f.valid and f.form=="needle" and f.payload.element=="storm","Formula parser failed trigger payload")
  local chainedStorm=Formula.compile({"pulse","on_hit","storm","chain","storm"},Data.foci.coil,{})
  assert(chainedStorm.valid and chainedStorm.trigger=="on_hit" and chainedStorm.payload.element=="storm" and chainedStorm.payload.chainElement=="storm" and math.floor(chainedStorm.payload.vectors.chain)==3,"Explicit On Hit + Storm + Chain + Storm order did not compile as shown")
  local wetStorm=Formula.compile({"pulse","brine","if_wet","storm","chain"},Data.foci.coil,{})
  assert(wetStorm.valid and wetStorm.element=="brine" and wetStorm.trigger=="on_hit" and wetStorm.payload.condition=="wet" and wetStorm.payload.element=="storm" and math.floor(wetStorm.payload.vectors.chain)==3,"Brine + If Wet + Storm + Chain order did not compile as shown")
  assert(Formula.name(wetStorm)=="Pulse > Brine > If target is Wet: Storm > Chain","Formula summary does not mirror socket order")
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
  local placement=self.forge:previewPlacement(selectedFocus,runeCount+1,2); assert(placement and placement.valid,"Forge valid-placement preview failed")
  self.run.foci[2]={id="coil",runes={},mana=Data.foci.coil.reservoir,strain=0,cooldown=0}
  self.combat:refreshFoci()
  local olderSocketId=self.forge:socketButtonId(1,runeCount+1)
  local newerSocketId=self.forge:socketButtonId(2,1)
  assert(olderSocketId~=newerSocketId,"Forge socket controls collide across Focus rows")
  self.forge.selectedFocus=1; self.forge.selectedRune=2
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
  self:startNextWave()
  assert(self.state=="combat" and self.run.wave==completedWave+1,"Forge did not transition into the next Surge")
  Save.clearRun()
  print("CINDERWEAVE_TEST_PASS")
end

return Game
