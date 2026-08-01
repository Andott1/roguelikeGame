local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local Materials = require("src.materials")
local Save = require("src.save")
local UI = require("src.ui")
local Audio = require("src.audio")
local Combat = require("src.combat")
local Forge = require("src.forge")

local Game = {}
Game.__index = Game

local function hasArg(args, wanted)
  for _,v in ipairs(args or {}) do if v==wanted then return true end end
  return false
end

function Game.new(args)
  local self=setmetatable({state="title",previousState=nil,buttons={},profile=Save.loadProfile(),run=nil,combat=nil,forge=nil,levelChoices=nil,result=nil,showFocus=false,helpPage=1,setup={weaver=1,arena=1,temper=0,mode="standard",contract=1,blueprint="storm"},scale=1,offsetX=0,offsetY=0,args=args or {}},Game)
  self.fonts={small=love.graphics.newFont(12),normal=love.graphics.newFont(15),medium=love.graphics.newFont(21),large=love.graphics.newFont(40)}
  love.graphics.setFont(self.fonts.normal)
  self.canvas=love.graphics.newCanvas(C.virtualWidth,C.virtualHeight)
  self.audio=Audio.new(self.profile.settings)
  self:resize(love.graphics.getDimensions())
  if os.getenv("CINDERWEAVE_TEST") == "1" or hasArg(args,"--test") then self:runSelfTests(); love.event.quit(0) end
  if os.getenv("CINDERWEAVE_SMOKE") == "1" then
    self.setup.weaver=3
    self.setup.arena=1
    self:newRun()
    self.smokeTimer=0
    self.smokeFile="smoke-combat.png"
  elseif os.getenv("CINDERWEAVE_SMOKE_FORGE") == "1" then
    self:openTestChamber()
    self.smokeTimer=0
    self.smokeFile="smoke-forge.png"
  end
  return self
end

function Game:resize(w,h)
  self.scale=math.min(w/C.virtualWidth,h/C.virtualHeight)
  self.offsetX=(w-C.virtualWidth*self.scale)/2
  self.offsetY=(h-C.virtualHeight*self.scale)/2
end

function Game:toVirtual(x,y)
  return (x-self.offsetX)/self.scale,(y-self.offsetY)/self.scale
end

function Game:shutdown()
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
    player={x=C.virtualWidth/2,y=C.virtualHeight/2,radius=12,hp=maxHp,maxHp=maxHp,ward=maxWard,maxWard=maxWard,wardDelay=0,invuln=0,speed=195*(1+(w.mods.speed or 0)),magnet=68,level=1,xp=0,xpNext=12,stats={power=w.mods.power or 0,haste=0,reach=0,area=0,duration=0,force=0,precision=0,fortune=0,magnet=0,alchemy=w.mods.alchemy or 0,armor=0,evasion=0,stability=0,speed=0}},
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
  local stats={"power","haste","area","reach","armor","magnet","stability","speed","alchemy"}
  U.shuffle(stats)
  local runePool=U.copy(Data.runeOrder); U.shuffle(runePool)
  return {
    {kind="stat",id=stats[1],name=stats[1]:gsub("^%l",string.upper),desc="Increase global "..stats[1].." by 10%."},
    {kind="rune",id=runePool[1],name=Data.runes[runePool[1]].name,desc="Send a rank-I Rune to the Forge satchel."},
    {kind="upgrade",name="Polish Formula",desc="Raise one installed Rune rank, or repair 12 Vitality."},
  }
end

function Game:chooseLevel(index)
  local choice=self.levelChoices and self.levelChoices[index]
  if not choice then return end
  local p=self.run.player
  if choice.kind=="stat" then p.stats[choice.id]=(p.stats[choice.id] or 0)+0.10
  elseif choice.kind=="rune" then self.run.inventory[#self.run.inventory+1]={id=choice.id,rank=1}
  else
    local candidates={}
    for _,focus in ipairs(self.run.foci) do for _,entry in ipairs(focus.runes) do if entry.rank<4 then candidates[#candidates+1]=entry end end end
    if #candidates>0 then local entry=candidates[love.math.random(#candidates)]; entry.rank=entry.rank+1 else p.hp=math.min(p.maxHp,p.hp+12) end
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
  elseif self.state=="codex" or self.state=="settings" then if key=="escape" then self.state="title" end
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
      elseif id=="settings" then self.state="settings"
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
      elseif id=="help_back" or id=="codex_back" or id=="settings_back" then self.state="title"
      end
      self.audio:play("select",1)
      return
    end
  end
end

function Game:mousereleased() end
function Game:wheelmoved() end

function Game:changeSetting(id)
  local s=self.profile.settings
  if id=="setting_effects_down" then s.playerEffects=U.clamp(s.playerEffects-0.1,0.2,1)
  elseif id=="setting_effects_up" then s.playerEffects=U.clamp(s.playerEffects+0.1,0.2,1)
  elseif id=="setting_speed_down" then s.gameSpeed=U.clamp(s.gameSpeed-0.1,0.7,1.1)
  elseif id=="setting_speed_up" then s.gameSpeed=U.clamp(s.gameSpeed+0.1,0.7,1.1)
  elseif id=="setting_shake_down" then s.shake=U.clamp(s.shake-0.1,0,1)
  elseif id=="setting_shake_up" then s.shake=U.clamp(s.shake+0.1,0,1)
  elseif id=="setting_ui_down" then s.uiScale=U.clamp(s.uiScale-0.1,0.8,1.6)
  elseif id=="setting_ui_up" then s.uiScale=U.clamp(s.uiScale+0.1,0.8,1.6) end
  if id=="setting_health_down" then s.enemyHealth=U.clamp((s.enemyHealth or 1)-0.1,0.5,1.5)
  elseif id=="setting_health_up" then s.enemyHealth=U.clamp((s.enemyHealth or 1)+0.1,0.5,1.5)
  elseif id=="setting_damage_down" then s.enemyDamage=U.clamp((s.enemyDamage or 1)-0.1,0.5,1.5)
  elseif id=="setting_damage_up" then s.enemyDamage=U.clamp((s.enemyDamage or 1)+0.1,0.5,1.5)
  elseif id=="setting_enemy_speed_down" then s.enemySpeed=U.clamp((s.enemySpeed or 1)-0.05,0.75,1.25)
  elseif id=="setting_enemy_speed_up" then s.enemySpeed=U.clamp((s.enemySpeed or 1)+0.05,0.75,1.25)
  elseif id=="setting_arm_down" then s.dangerArm=U.clamp((s.dangerArm or 1)-0.1,1.0,2.0)
  elseif id=="setting_arm_up" then s.dangerArm=U.clamp((s.dangerArm or 1)+0.1,1.0,2.0) end
  Save.writeProfile(self.profile)
end

function Game:draw()
  love.graphics.setCanvas(self.canvas)
  love.graphics.clear(C.colors.background)
  love.graphics.setFont(self.fonts.normal)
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
  love.graphics.setCanvas()
  love.graphics.clear(0.01,0.01,0.015,1)
  love.graphics.setColor(1,1,1,1)
  love.graphics.draw(self.canvas,self.offsetX,self.offsetY,0,self.scale,self.scale)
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

function Game:drawTitle()
  love.graphics.clear(C.colors.background)
  for i=1,14 do
    local a=i/14*math.pi*2+love.timer.getTime()*0.05
    UI.setColor(i%3==0 and C.colors.magenta or C.colors.teal,0.10)
    love.graphics.circle("line",C.virtualWidth/2+math.cos(a)*240,C.virtualHeight/2+math.sin(a)*180,20+i*3)
  end
  love.graphics.setFont(self.fonts.large); UI.setColor(C.colors.text); love.graphics.printf("CINDERWEAVE",0,92,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.brassLight); love.graphics.printf("PROGRAM THE STORM. SURVIVE THE FALLOUT.",0,145,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  UI.panel(430,205,420,418)
  UI.button("new",475,238,330,52,"NEW CRUCIBLE",true,self.buttons,C.colors.teal)
  UI.button("continue",475,302,330,46,"CONTINUE AT FORGE",Save.loadRun()~=nil,self.buttons,C.colors.brassLight)
  UI.button("test",475,360,330,46,"FORMULA TEST CHAMBER",true,self.buttons,C.colors.magenta)
  UI.button("codex",475,418,330,46,"CODEX",true,self.buttons,C.colors.brass)
  UI.button("settings",475,476,330,46,"ACCESSIBILITY & SETTINGS",true,self.buttons,C.colors.brass)
  UI.button("quit",475,534,330,46,"QUIT",true,self.buttons,C.colors.danger)
  UI.setColor(C.colors.muted); love.graphics.printf("Shape prototype · Love2D 11.5 · F1 for controls",0,660,C.virtualWidth,"center")
  UI.setColor(C.colors.cyan); love.graphics.print("EMBER THREAD  "..(self.profile.emberThread or 0),24,680)
end

function Game:drawSetup()
  love.graphics.clear(C.colors.background)
  love.graphics.setFont(self.fonts.medium); UI.setColor(C.colors.text); love.graphics.printf("PREPARE THE CRUCIBLE",0,20,C.virtualWidth,"center")
  love.graphics.setFont(self.fonts.normal)
  UI.panel(18,60,780,420,"WEAVER")
  for i,id in ipairs(Data.weaverOrder) do
    local col=(i-1)%4; local row=math.floor((i-1)/4); local x=32+col*188; local y=96+row*178; local w=Data.weavers[id]
    UI.setColor(self.setup.weaver==i and w.color or C.colors.panel2,0.9); love.graphics.rectangle("fill",x,y,174,162,6,6)
    UI.setColor(w.color); love.graphics.circle("fill",x+32,y+34,18); love.graphics.polygon("fill",x+32,y+8,x+22,y+28,x+42,y+28)
    UI.setColor(C.colors.text); love.graphics.print(w.name,x+60,y+16); UI.setColor(C.colors.brassLight); love.graphics.print(w.title,x+60,y+38)
    UI.setColor(C.colors.text,0.82); love.graphics.printf(w.desc,x+10,y+70,154,"left")
    self.buttons["weaver"..i]={x=x,y=y,w=174,h=162,enabled=true}
  end
  UI.panel(816,60,446,570,"RUN PARAMETERS",true)
  UI.setColor(C.colors.muted); love.graphics.print("ARENA",838,98)
  for i,id in ipairs(Data.arenaOrder) do local y=124+(i-1)*66; local a=Data.arenas[id]; UI.button("arena"..i,838,y,402,54,a.name.."\n"..a.desc,true,self.buttons,self.setup.arena==i and C.colors.teal or C.colors.brass) end
  UI.setColor(C.colors.muted); love.graphics.print("TEMPER",838,334)
  UI.button("temper_down",838,360,48,42,"−",true,self.buttons,C.colors.brass)
  UI.setColor(C.colors.text); love.graphics.printf(self.setup.temper.." / 5",894,370,98,"center")
  UI.button("temper_up",1000,360,48,42,"+",true,self.buttons,C.colors.brass)
  UI.button("mode",838,420,402,42,"MODE: "..self.setup.mode:upper(),true,self.buttons,C.colors.magenta)
  local contract=Data.contracts[self.setup.contract]
  UI.button("contract",838,470,402,52,"CONTRACT: "..contract.name.."\n"..contract.desc,true,self.buttons,C.colors.brassLight)
  UI.button("blueprint",838,532,402,42,"BLUEPRINT ×3: "..Data.runes[self.setup.blueprint].name,true,self.buttons,Data.runes[self.setup.blueprint].color)
  UI.button("back",18,650,160,48,"BACK",true,self.buttons,C.colors.brass)
  UI.button("start",1002,650,260,48,"ENTER SURGE",true,self.buttons,C.colors.teal)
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
  end
end

function Game:drawPause()
  UI.setColor({0,0,0,0.72}); love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  UI.panel(450,205,380,270,"PAUSED",true)
  UI.button("resume",490,260,300,52,"RESUME",true,self.buttons,C.colors.teal)
  UI.button("savequit",490,330,300,52,"SAVE AT CURRENT SURGE START & TITLE",true,self.buttons,C.colors.brassLight)
  UI.setColor(C.colors.muted); love.graphics.printf("Forge autosaves are canonical. This prototype also records current build state here.",480,404,320,"center")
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
  love.graphics.clear(C.colors.background)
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
  love.graphics.clear(C.colors.background)
  love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.text);love.graphics.printf("CODEX OF PROVEN EFFECTS",0,24,C.virtualWidth,"center");love.graphics.setFont(self.fonts.normal)
  UI.panel(30,70,390,570,"REACTIONS",true);local y=108
  local reactionNames={burning_oil="Oil + Ember → Burning field",steam="Water + Ember → Steam",freeze="Water + Frost → Ice",conduction="Wet/Metal + Storm → Arc",corrosion="Acid + Seam → Opening",shatter="Ice + Force → Shatter",rime_cloud="Steam + Frost → Rime"}
  for id,label in U.stablePairs(reactionNames) do UI.setColor(self.profile.codex.reactions[id] and C.colors.teal or C.colors.muted, self.profile.codex.reactions[id] and 1 or 0.35);love.graphics.print((self.profile.codex.reactions[id] and "◆ " or "◇ ")..label,52,y);y=y+34 end
  UI.panel(445,70,390,570,"MASTERWORKS",true);y=108
  for id,m in U.stablePairs(Data.masterworks) do UI.setColor(self.profile.codex.masterworks[id] and C.colors.magenta or C.colors.muted,self.profile.codex.masterworks[id] and 1 or 0.35);love.graphics.print((self.profile.codex.masterworks[id] and "◆ " or "◇ ")..m.name,468,y);UI.setColor(C.colors.muted,0.7);love.graphics.printf(self.profile.codex.masterworks[id] and m.desc or "Ingredients remain unproven.",488,y+20,320);y=y+72 end
  UI.panel(860,70,390,570,"FORMULA GRAMMAR",true);UI.setColor(C.colors.text);love.graphics.printf("Prefix Runes modify the next Form. Logic triggers capture the visible payload after them. A Focus waits for the complete mana cost; it never silently skips a Rune. Strain deterministically causes the labeled Overload.",882,110,346,"left")
  UI.setColor(C.colors.brassLight);love.graphics.printf("EXAMPLE\nSeek → Split → Needle → On Hit [Storm → Chain]",882,250,346,"left")
  UI.setColor(C.colors.muted);love.graphics.printf("Core grammar is documented immediately. Reactions and Masterwork recipes become explicit after proof.",882,340,346,"left")
  UI.button("codex_back",30,655,180,44,"BACK",true,self.buttons,C.colors.brass)
end

function Game:drawSettings()
  love.graphics.clear(C.colors.background);love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.text);love.graphics.printf("ACCESSIBILITY & SETTINGS",0,28,C.virtualWidth,"center");love.graphics.setFont(self.fonts.normal)
  UI.panel(320,75,640,555,nil,true)
  local rows={{"PLAYER EFFECT OPACITY","effects",self.profile.settings.playerEffects},{"GAME SPEED","speed",self.profile.settings.gameSpeed},{"SCREEN SHAKE","shake",self.profile.settings.shake},{"UI SCALE","ui",self.profile.settings.uiScale},{"ENEMY HEALTH","health",self.profile.settings.enemyHealth or 1},{"ENEMY DAMAGE","damage",self.profile.settings.enemyDamage or 1},{"ENEMY SPEED","enemy_speed",self.profile.settings.enemySpeed or 1},{"REACTION ARMING","arm",self.profile.settings.dangerArm or 1}}
  for i,row in ipairs(rows) do local y=105+(i-1)*61;UI.setColor(C.colors.text);love.graphics.print(row[1],360,y);UI.button("setting_"..row[2].."_down",690,y-10,44,36,"−",true,self.buttons,C.colors.brass);UI.setColor(C.colors.cyan);love.graphics.printf(string.format("%.0f%%",row[3]*100),742,y,90,"center");UI.button("setting_"..row[2].."_up",840,y-10,44,36,"+",true,self.buttons,C.colors.brass) end
  UI.setColor(C.colors.muted);love.graphics.printf("Assists retain normal unlock eligibility; Daily score requires canonical values.",360,594,560,"center")
  UI.button("settings_back",320,625,180,44,"BACK",true,self.buttons,C.colors.brass)
end

function Game:drawHelp()
  UI.setColor({0,0,0,0.86});love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  UI.panel(180,70,920,580,"FIELD MANUAL",true)
  love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.teal);love.graphics.print("COMBAT",220,115);love.graphics.setFont(self.fonts.normal)
  UI.setColor(C.colors.text);love.graphics.printf("WASD / LEFT STICK — move\nMOUSE / RIGHT STICK — optional targeting bias\nTAB / LEFT TRIGGER — inspect all Foci\nESC / START — pause\nF10 — skip current Surge (prototype verification shortcut)",220,160,380,"left")
  love.graphics.setFont(self.fonts.medium);UI.setColor(C.colors.magenta);love.graphics.print("FORGE",650,115);love.graphics.setFont(self.fonts.normal)
  UI.setColor(C.colors.text);love.graphics.printf("Click a Rune, then a socket to install.\nRight-click a socket to remove.\nQ / E — selected Focus\n1–4 — buy shop card\nR — reroll unlocked cards\nSpace / Enter — Ready\nCtrl+Z / Ctrl+Y — edit history",650,160,360,"left")
  UI.setColor(C.colors.brassLight);love.graphics.printf("FIELD ALCHEMY",220,360,380,"left");UI.setColor(C.colors.text);love.graphics.printf("Oil + Ember burns. Water + Frost freezes. Wet ground and metal conduct Storm. Acid marks routes. Force shatters ice. Player-owned reactions arm before causing reduced self-damage.",220,395,380,"left")
  UI.setColor(C.colors.brassLight);love.graphics.printf("READABILITY",650,360,360,"left");UI.setColor(C.colors.text);love.graphics.printf("Teal and cool colors identify your actions. Red-orange shapes are enemy danger. Hazard shape and edge patterns remain visible even when effects are reduced.",650,395,360,"left")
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
  local f=Formula.compile({{id="seek",rank=1},{id="split",rank=1},{id="needle",rank=2},{id="on_hit",rank=1},{id="storm",rank=1},{id="chain",rank=1}},Data.foci.coil,{})
  assert(f.valid and f.form=="needle" and f.payload.element=="storm","Formula parser failed trigger payload")
  local returning=Formula.compile({{id="returner",rank=1},{id="needle",rank=1}},Data.foci.spindle,{})
  assert(returning.valid and returning.vectors["return"],"Return vector failed compilation")
  local m=Materials.new();m:deposit(100,100,"water",1,"player",0);local events=m:applyElement(100,100,"frost",1,"player",0);assert(#events>0 and events[1].id=="freeze","Material freeze reaction failed")
  self:newRun(true)
  for _=1,120 do self.combat:update(1/60) end
  assert(self.run.player.hp>0,"Combat smoke test killed player unexpectedly")
  assert(#self.run.foci==1 and self.run.foci[1].compiled.valid,"Starter Focus invalid after combat")
  local completedWave=self.run.wave
  self.combat.timeLeft=0
  self.combat.enemies={}
  self.combat:checkWaveEnd(1/60)
  assert(self.state=="forge" and self.forge,"Combat did not transition into the Forge")
  self:startNextWave()
  assert(self.state=="combat" and self.run.wave==completedWave+1,"Forge did not transition into the next Surge")
  Save.clearRun()
  print("CINDERWEAVE_TEST_PASS")
end

return Game
