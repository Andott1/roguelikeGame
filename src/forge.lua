local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local UI = require("src.ui")

local Forge = {}
Forge.__index = Forge

local rarityPrice = {common=18,uncommon=32,rare=58,mythic=100}

function Forge.new(game, combat, testOnly)
  local self=setmetatable({game=game,combat=combat,run=combat.run,testOnly=testOnly or false,buttons={},selectedFocus=1,selectedRune=nil,hovered=nil,testTime=0,testOn=true,undo={},redo={},message="",messageTime=0},Forge)
  self.run.shopLocks=self.run.shopLocks or {}
  self:generateOffers(false)
  return self
end

function Forge:runeWeight(id)
  local rune=Data.runes[id]
  local weight=1
  if id==self.run.blueprint then weight=weight*3 end
  local affinities={}
  for _,focus in ipairs(self.run.foci) do
    for _,entry in ipairs(focus.runes) do
      local owned=Data.runes[type(entry)=="table" and entry.id or entry]
      if owned then
        if owned.element then affinities[owned.element]=(affinities[owned.element] or 0)+1 end
        affinities[owned.class]=(affinities[owned.class] or 0)+0.15
      end
    end
  end
  if rune.element and affinities[rune.element] then weight=weight*(1+affinities[rune.element]*0.35) end
  if affinities[rune.class] then weight=weight*(1+affinities[rune.class]) end
  if rune.class=="form" and #self.run.foci<3 then weight=weight*1.8 end
  return weight
end

function Forge:randomRune(class)
  local pool={}
  for _,id in ipairs(Data.runeOrder) do if not class or Data.runes[id].class==class then pool[#pool+1]=id end end
  return U.weighted(pool,function(id) return self:runeWeight(id) end)
end

function Forge:makeOffer(slot, forceType)
  local wave=self.run.wave
  local kind=forceType
  if not kind then
    local roll=love.math.random()
    if #self.run.foci<C.maxFoci and roll<0.17 then kind="focus" elseif roll<0.88 then kind="rune" else kind="principle" end
  end
  if kind=="focus" then
    local id=Data.focusOrder[love.math.random(#Data.focusOrder)]
    return {kind="focus",id=id,rarity="uncommon",price=math.floor(rarityPrice.uncommon*(1+0.04*(wave-1))),locked=false,reason=#self.run.foci<3 and "Empty arsenal" or "Focus variety"}
  elseif kind=="principle" then
    local ids={}; for id in pairs(Data.principles) do ids[#ids+1]=id end
    local id=ids[love.math.random(#ids)]
    return {kind="principle",id=id,rarity="rare",price=math.floor(rarityPrice.rare*(1+0.04*(wave-1))),locked=false,reason="Masterwork path"}
  else
    local class=forceType=="form" and "form" or nil
    local id=self:randomRune(class)
    local rarity=(Data.runes[id].class=="logic" and "uncommon" or "common")
    return {kind="rune",id=id,rank=1,rarity=rarity,price=math.floor(rarityPrice[rarity]*(1+0.04*(wave-1))),locked=false,reason=id==self.run.blueprint and "Blueprint ×3" or "Build affinity"}
  end
end

function Forge:generateOffers(reroll)
  local prior=self.run.shopOffers or {}
  local offers={}
  for slot=1,4 do
    if prior[slot] and prior[slot].locked then offers[slot]=prior[slot]
    else
      local force
      if self.run.wave<=2 and slot==1 then force="form" end
      if self.run.wave<=2 and slot==2 and #self.run.foci<2 then force="focus" end
      offers[slot]=self:makeOffer(slot,force)
    end
  end
  self.run.shopOffers=offers
  if reroll then self.run.rerolls=(self.run.rerolls or 0)+1 end
end

function Forge:rerollCost()
  return 6+2*self.run.wave+4*(self.run.rerolls or 0)
end

function Forge:reroll()
  local cost=self:rerollCost()
  if self.run.bank<cost then self:setMessage("Not enough Aether") return end
  self.run.bank=self.run.bank-cost
  self:generateOffers(true)
  self.game.audio:play("select",0.8)
end

function Forge:setMessage(text)
  self.message,self.messageTime=text,2.0
end

function Forge:pushUndo()
  self.undo[#self.undo+1]={foci=U.copy(self.run.foci),inventory=U.copy(self.run.inventory)}
  if #self.undo>20 then table.remove(self.undo,1) end
  self.redo={}
end

function Forge:restore(snapshot,target)
  if not snapshot then return end
  target[#target+1]={foci=U.copy(self.run.foci),inventory=U.copy(self.run.inventory)}
  self.run.foci=U.copy(snapshot.foci); self.run.inventory=U.copy(snapshot.inventory)
  if self.combat then self.combat:refreshFoci() end
end

function Forge:addRune(id,rank)
  rank=rank or 1
  for i,entry in ipairs(self.run.inventory) do
    if entry.id==id and entry.rank==rank and rank<4 then
      table.remove(self.run.inventory,i)
      return self:addRune(id,rank+1)
    end
  end
  self.run.inventory[#self.run.inventory+1]={id=id,rank=rank}
  self:setMessage(Data.runes[id].name.." added to satchel")
end

function Forge:buy(slot)
  local offer=self.run.shopOffers[slot]
  if not offer then return end
  if self.run.bank<offer.price then self:setMessage("Not enough Aether") return end
  if offer.kind=="focus" and #self.run.foci>=C.maxFoci then self:setMessage("All six Focus slots are occupied") return end
  self.run.bank=self.run.bank-offer.price
  self:pushUndo()
  if offer.kind=="rune" then self:addRune(offer.id,offer.rank)
  elseif offer.kind=="focus" then self.run.foci[#self.run.foci+1]={id=offer.id,runes={},mana=Data.foci[offer.id].reservoir,strain=0,cooldown=0}; self.selectedFocus=#self.run.foci; self:setMessage(Data.foci[offer.id].name.." acquired")
  elseif offer.kind=="principle" then self.run.principles[offer.id]=true; self:setMessage(Data.principles[offer.id].name.." learned") end
  self.run.shopOffers[slot]=self:makeOffer(slot)
  self.game.audio:play("buy",1)
  if self.combat then self.combat:refreshFoci() end
end

function Forge:toggleLock(slot)
  local offer=self.run.shopOffers[slot]; if offer then offer.locked=not offer.locked; self.game.audio:play("select",offer.locked and 1.2 or 0.8) end
end

function Forge:installRune(inventoryIndex,slot)
  local focus=self.run.foci[self.selectedFocus]
  if not focus then return end
  local fd=Data.foci[focus.id]
  if slot>fd.capacity then self:setMessage("That socket is outside this Focus's capacity") return end
  local entry=self.run.inventory[inventoryIndex]
  if not entry then return end
  self:pushUndo()
  if focus.runes[slot] then self.run.inventory[#self.run.inventory+1]=focus.runes[slot] end
  focus.runes[slot]=entry
  table.remove(self.run.inventory,inventoryIndex)
  self.selectedRune=nil
  self.combat:refreshFoci()
  local compiled=focus.compiled
  if not compiled.valid then self:setMessage(compiled.errors[1]) else self:setMessage(Formula.name(compiled)) end
end

function Forge:removeRune(slot)
  local focus=self.run.foci[self.selectedFocus]
  if not focus or not focus.runes[slot] then return end
  self:pushUndo()
  self.run.inventory[#self.run.inventory+1]=focus.runes[slot]
  table.remove(focus.runes,slot)
  self.combat:refreshFoci()
end

function Forge:evolveSelected()
  local focus=self.run.foci[self.selectedFocus]
  if not focus or self.run.seals<=0 then self:setMessage("A Seal is required") return end
  local id,m=Formula.masterworkEligibility(focus.compiled,self.run.principles,self.run.evidence)
  if not id then self:setMessage("No proven Masterwork recipe is complete") return end
  self.run.seals=self.run.seals-1
  focus.masterwork=id
  focus.compiled.damage=focus.compiled.damage*1.45
  focus.compiled.strain=focus.compiled.strain*0.82
  self.game.profile.codex.masterworks[id]=true
  self:setMessage(m.name.." awakened")
  self.game.audio:play("level",0.8)
end

function Forge:update(dt)
  self.testTime=self.testTime+dt
  self.messageTime=math.max(0,self.messageTime-dt)
end

function Forge:keypressed(key)
  if key>="1" and key<="4" then self:buy(tonumber(key))
  elseif key=="r" then self:reroll()
  elseif key=="space" or key=="return" then if not self.testOnly then self.game:startNextWave() end
  elseif key=="q" then self.selectedFocus=math.max(1,self.selectedFocus-1)
  elseif key=="e" then self.selectedFocus=math.min(#self.run.foci,self.selectedFocus+1)
  elseif key=="t" then self.testOn=not self.testOn
  elseif key=="z" and love.keyboard.isDown("lctrl","rctrl") then local snap=table.remove(self.undo); self:restore(snap,self.redo)
  elseif key=="y" and love.keyboard.isDown("lctrl","rctrl") then local snap=table.remove(self.redo); self:restore(snap,self.undo)
  elseif key=="escape" and self.testOnly then self.game.state="title" end
end

function Forge:mousepressed(x,y,button)
  for id,rect in pairs(self.buttons) do
    if U.rectContains(rect,x,y) and rect.enabled then
      local kind,a,b=id:match("([^:]+):?(%d*):?(%d*)")
      if kind=="shop" then self:buy(tonumber(a))
      elseif kind=="lock" then self:toggleLock(tonumber(a))
      elseif kind=="focus" then self.selectedFocus=tonumber(a); self.selectedRune=nil
      elseif kind=="inventory" then self.selectedRune=tonumber(a)
      elseif kind=="socket" then if button==2 then self:removeRune(tonumber(a)) elseif self.selectedRune then self:installRune(self.selectedRune,tonumber(a)) end
      elseif kind=="reroll" then self:reroll()
      elseif kind=="ready" then if not self.testOnly then self.game:startNextWave() end
      elseif kind=="evolve" then self:evolveSelected()
      elseif kind=="back" then self.game.state="title"
      end
      return
    end
  end
end

function Forge:drawRuneInventory()
  UI.panel(14,60,250,455,"RUNES",true)
  local x0,y0=28,100
  self.hovered=nil
  for i,entry in ipairs(self.run.inventory) do
    local col=(i-1)%4; local row=math.floor((i-1)/4)
    if row<6 then
      local x,y=x0+col*56,y0+row*64
      local rune=Data.runes[entry.id]
      UI.iconRune(rune,x,y,46,entry.rank,self.selectedRune==i)
      self.buttons["inventory:"..i]={x=x,y=y,w=46,h=46,enabled=true}
      local mx,my=love.mouse.getPosition(); if U.rectContains(self.buttons["inventory:"..i],mx,my) then self.hovered={text=rune.name.." "..string.rep("I",entry.rank).."\n"..rune.desc,x=x+50,y=y} end
    end
  end
  UI.setColor(C.colors.muted); love.graphics.printf("Click Rune > socket.\nRight-click removes.",28,478,222,"left")
end

function Forge:drawFoci()
  UI.panel(274,60,620,455,"FOCI — Q/E to select",true)
  for i=1,C.maxFoci do
    local y=94+(i-1)*64
    local focus=self.run.foci[i]
    UI.setColor(self.selectedFocus==i and C.colors.teal or C.colors.panel2,0.9)
    love.graphics.rectangle("fill",288,y,592,55,5,5)
    self.buttons["focus:"..i]={x=288,y=y,w=92,h=55,enabled=focus~=nil}
    if focus then
      local fd=Data.foci[focus.id]
      UI.setColor(fd.color); love.graphics.circle("fill",310,y+27,13)
      UI.setColor(C.colors.text); love.graphics.printf(i.."  "..fd.name,330,y+8,210,"left")
      local compiled=focus.compiled
      UI.setColor(compiled.valid and C.colors.muted or C.colors.danger)
      love.graphics.printf(compiled.valid and Formula.name(compiled) or "Broken formula",330,y+30,210,"left")
      for slot=1,fd.capacity do
        local sx=548+(slot-1)*48
        local entry=focus.runes[slot]
        if entry then UI.iconRune(Data.runes[entry.id],sx,y+7,40,entry.rank,false)
        else UI.setColor(C.colors.brass,0.35); love.graphics.rectangle("line",sx,y+7,40,40,4,4); love.graphics.line(sx+12,y+27,sx+28,y+27) end
        self.buttons["socket:"..slot]={x=sx,y=y+7,w=40,h=40,enabled=self.selectedFocus==i}
      end
    else
      UI.setColor(C.colors.muted); love.graphics.printf("EMPTY FOCUS SLOT",288,y+18,592,"center")
    end
  end
end

function Forge:drawTestChamber()
  UI.panel(904,60,362,455,"TEST CHAMBER",true)
  local focus=self.run.foci[self.selectedFocus]
  local cx,cy=1085,188
  UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",920,92,330,200,6,6)
  UI.setColor(C.colors.brassLight); love.graphics.circle("line",1180,190,25); love.graphics.line(1180,165,1180,215); love.graphics.line(1160,190,1200,190)
  if focus and focus.compiled.valid and self.testOn then
    local c=focus.compiled; local phase=(self.testTime%(Data.foci[focus.id].interval+0.15))/(Data.foci[focus.id].interval+0.15)
    local x=950+(1180-950)*phase
    UI.setColor(self.combat:elementColor(c.element));
    if c.form=="beam" then love.graphics.setLineWidth(6); love.graphics.line(950,190,1180,190)
    elseif c.form=="pulse" or c.form=="blade" then love.graphics.circle("line",950,190,25+phase*70)
    else for i=1,c.projectileCount do love.graphics.circle("fill",x,190+(i-(c.projectileCount+1)/2)*14,5) end end
  end
  if focus then
    local c=focus.compiled
    UI.setColor(C.colors.text); love.graphics.printf(Formula.describe(c),920,306,330,"left")
    local fd=Data.foci[focus.id]
    UI.setColor(C.colors.muted); love.graphics.print(string.format("Interval  %.2fs",fd.interval),920,362)
    love.graphics.print(string.format("Mana      %.0f / %.0f",c.mana,fd.reservoir),920,384)
    love.graphics.print(string.format("Strain    %.0f / %.0f",c.strain,fd.strainLimit),920,406)
    love.graphics.print("Hazard    "..((c.element=="ember" or focus.id=="orrery") and "ELEVATED" or "LOW"),920,428)
    local id,m=Formula.masterworkEligibility(c,self.run.principles,self.run.evidence)
    UI.button("evolve",920,465,155,34,id and ("EVOLVE · "..self.run.seals) or "NO EVOLUTION",id~=nil and self.run.seals>0,self.buttons,C.colors.magenta)
  end
  UI.button("back",1090,465,145,34,self.testOnly and "BACK" or "TEST: "..(self.testOn and "ON" or "OFF"),true,self.buttons,C.colors.brass)
end

function Forge:offerName(offer)
  if offer.kind=="rune" then return Data.runes[offer.id].name elseif offer.kind=="focus" then return Data.foci[offer.id].name else return Data.principles[offer.id].name end
end

function Forge:offerDesc(offer)
  if offer.kind=="rune" then return Data.runes[offer.id].desc elseif offer.kind=="focus" then return Data.foci[offer.id].quirk else return Data.principles[offer.id].desc end
end

function Forge:drawShop()
  UI.panel(14,526,1252,180,"SALVAGE MARKET")
  for i,offer in ipairs(self.run.shopOffers) do
    local x=28+(i-1)*236
    UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",x,558,224,126,6,6)
    UI.setColor(offer.kind=="rune" and Data.runes[offer.id].color or (offer.kind=="focus" and Data.foci[offer.id].color or C.colors.magenta))
    love.graphics.circle("fill",x+24,582,11)
    UI.setColor(C.colors.text); love.graphics.printf(self:offerName(offer),x+43,570,166,"left")
    UI.setColor(C.colors.muted); love.graphics.printf(self:offerDesc(offer),x+12,600,200,"left")
    UI.setColor(C.colors.cyan); love.graphics.print(offer.price.." A",x+12,656)
    UI.setColor(C.colors.brassLight); love.graphics.printf(offer.reason,x+72,655,137,"right")
    self.buttons["shop:"..i]={x=x,y=558,w=224,h=126,enabled=true}
    UI.button("lock:"..i,x+188,566,26,24,offer.locked and "◆" or "◇",true,self.buttons,C.colors.brassLight)
  end
  local reroll=self:rerollCost()
  UI.button("reroll",990,558,116,52,"REROLL\n"..reroll.." A",true,self.buttons,C.colors.brass)
  UI.button("ready",1116,558,136,126,self.testOnly and "PRACTICE" or "READY",not self.testOnly,self.buttons,C.colors.teal)
end

function Forge:draw()
  love.graphics.clear(C.colors.background)
  self.buttons={}
  UI.setColor(C.colors.text); love.graphics.printf(self.testOnly and "FORMULA TEST CHAMBER" or "THE FORGE — AFTER SURGE "..self.run.wave,0,18,C.virtualWidth,"center")
  UI.setColor(C.colors.cyan); love.graphics.print("AETHER  "..math.floor(self.run.bank),18,25)
  UI.setColor(C.colors.brassLight); love.graphics.print("SEALS  "..self.run.seals,170,25)
  self:drawRuneInventory(); self:drawFoci(); self:drawTestChamber(); self:drawShop()
  if self.messageTime>0 then UI.setColor(C.colors.brassLight); love.graphics.printf(self.message,280,34,610,"center") end
  if self.hovered then UI.tooltip(self.hovered.text,self.hovered.x,self.hovered.y,240) end
end

return Forge
