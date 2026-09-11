local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local UI = require("src.ui")

local Forge = {}
Forge.__index = Forge

local rarityPrice = {common=12,uncommon=24,rare=48,mythic=80}
local classNames = {form="ATTACK",element="EFFECT",vector="MODIFIER",logic="TRIGGER",utility="SUPPORT"}
local classRole = {
  form="ATTACK · What this Focus casts.",
  element="EFFECT · Added to every hit before a Trigger is checked.",
  vector="MODIFIER · Changes shots, movement, range, or area.",
  logic="TRIGGER · Starts a second effect when its condition happens.",
  utility="SUPPORT · Shield, push, pickups, or ground control.",
}

local classOrder={"form","element","vector","logic","utility"}

local targetingText = {
  biased="Tracks an enemy near your aim.",
  material="Targets an enemy standing near useful ground effects.",
  self="Casts around you.",
  nearest="Targets the nearest enemy.",
  cluster="Targets the largest nearby group.",
}

local valueLabels = {
  split="extra projectiles",pierce="extra penetrations",wide="area-vector strength",chain="potential conductive jumps",
  ward="Shield restored",repel="push strength",excavate="ground-hit damage",magnetize="pickup pull strength",
  transmute="material-claim strength",oil_bloom="oil deposited",repeat_cast="extra primary casts",
}

local function ranked(value,rank)
  return (value or 0)*(1+((rank or 1)-1)*0.34)
end

local function formulaState(compiled)
  if compiled.valid then return "READY" end
  local error=compiled.errors[1] or "Incomplete formula."
  if error:find("Attack Rune") then return "ADD ATTACK / SUPPORT" end
  if error:find("after the Trigger") then return "ADD TRIGGER EFFECT" end
  if error:find("works with") then return "INCOMPATIBLE MODIFIER" end
  if error:find("Chain") then return "CHAIN NEEDS TRIGGER" end
  if error:find("second") then return "ADD TRIGGER FIRST" end
  return "FIX ORDER"
end

function Forge.new(game, combat, testOnly)
  local self=setmetatable({game=game,combat=combat,run=combat.run,testOnly=testOnly or false,buttons={},selectedFocus=1,selectedRune=nil,dragRune=nil,runeFilter="all",testTime=0,testOn=true,undo={},redo={},message="",messageTime=0,previewCompiled=nil,previewRunes=nil,previewSlot=nil},Forge)
  self.run.shopLocks=self.run.shopLocks or {}
  self.run.reserveFoci=self.run.reserveFoci or {}
  if not self.run.shopOffers then self:generateOffers(false) end
  return self
end

function Forge:runeWeightDetails(id)
  local rune=Data.runes[id]
  local weight=1
  local reasons={}
  if id==self.run.blueprint then weight=weight*3; reasons[#reasons+1]="Blueprint ×3.00" end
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
  if rune.element and affinities[rune.element] then
    local factor=1+affinities[rune.element]*0.35
    weight=weight*factor
    reasons[#reasons+1]=string.format("owned %s ×%.2f",rune.element,factor)
  end
  if affinities[rune.class] then
    local factor=1+affinities[rune.class]
    weight=weight*factor
    reasons[#reasons+1]=string.format("owned %s Runes ×%.2f",rune.class,factor)
  end
  if rune.class=="form" and #self.run.foci<3 then
    weight=weight*1.8
    reasons[#reasons+1]="early Form support ×1.80"
  end
  if #reasons==0 then reasons[1]="base Rune pool ×1.00" end
  return weight,reasons
end

function Forge:runeWeight(id)
  local weight=self:runeWeightDetails(id)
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
    if self:canBuyFocus() and roll<0.17 then kind="focus" elseif roll<0.88 then kind="rune" else kind="principle" end
  end
  if kind=="focus" then
    local id=Data.focusOrder[love.math.random(#Data.focusOrder)]
    local reason=#self.run.foci<3 and "OPEN FOCUS SLOTS" or "FOCUS VARIETY"
    local detail=#self.run.foci<3 and string.format("You use %d of %d Focus slots, so a new independent cast is more likely.",#self.run.foci,C.maxFoci) or "This Focus offers a different role from your equipped Foci."
    return {kind="focus",id=id,rarity="uncommon",price=math.floor(rarityPrice.uncommon*(1+0.04*(wave-1))),locked=false,reason=reason,reasonDetail=detail}
  elseif kind=="principle" then
    local ids={}; for id in U.stablePairs(Data.principles) do if not self.run.principles[id] then ids[#ids+1]=id end end
    if #ids==0 then for id in U.stablePairs(Data.principles) do ids[#ids+1]=id end end
    local id=ids[love.math.random(#ids)]
    return {kind="principle",id=id,rarity="rare",price=math.floor(rarityPrice.rare*(1+0.04*(wave-1))),locked=false,reason="MASTERWORK",reasonDetail="Principles occupy no socket. In the current prototype they satisfy a named Masterwork requirement after matching Form/Element ranks and field proof."}
  else
    local class=forceType=="form" and "form" or nil
    local id=class=="form" and "needle" or self:randomRune(class)
    local rarity=(Data.runes[id].class=="logic" and "uncommon" or "common")
    local weight,reasons=self:runeWeightDetails(id)
    return {kind="rune",id=id,rank=1,rarity=rarity,price=math.floor(rarityPrice[rarity]*(1+0.04*(wave-1))),locked=false,reason=reasons[1]:upper(),reasonDetail=table.concat(reasons,"; "),weight=weight}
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
      if force=="form" then
        offers[slot].reason="EARLY ATTACK GUARANTEE"
        offers[slot].reasonDetail="After Surges 1–2, offer 1 is always an Attack Rune so a usable cast cannot be withheld."
      elseif force=="focus" then
        offers[slot].reason="EARLY FOCUS GUARANTEE"
        offers[slot].reasonDetail="Forge visits after Surges 1–2 reserve offer 2 for a Focus while you have fewer than two independent auto-casters."
      end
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
  self:pushUndo()
  self.run.bank=self.run.bank-cost
  self:generateOffers(true)
  self.game.audio:play("select",0.8)
  self:commit()
end

function Forge:commit()
  if self.testOnly then return end
  self.game:captureCheckpoint("forge")
  self.game:saveCheckpoint()
end

function Forge:setMessage(text)
  self.message,self.messageTime=text,2.0
end

function Forge:snapshot()
  return {
    foci=U.copy(self.run.foci),reserveFoci=U.copy(self.run.reserveFoci or {}),inventory=U.copy(self.run.inventory),bank=self.run.bank,
    shopOffers=U.copy(self.run.shopOffers),principles=U.copy(self.run.principles),seals=self.run.seals,
    rerolls=self.run.rerolls,rngState=love.math.getRandomState(),
  }
end

function Forge:pushUndo()
  self.undo[#self.undo+1]=self:snapshot()
  if #self.undo>20 then table.remove(self.undo,1) end
  self.redo={}
end

function Forge:restore(snapshot,target)
  if not snapshot then return end
  target[#target+1]=self:snapshot()
  self.run.foci=U.copy(snapshot.foci); self.run.inventory=U.copy(snapshot.inventory)
  self.run.reserveFoci=U.copy(snapshot.reserveFoci or {})
  self.storageSelection=nil;self.swapReserve=nil
  self.satchelInspectIndex=nil;self.lastSatchelMerge=nil
  if snapshot.bank~=nil then self.run.bank=snapshot.bank end
  if snapshot.shopOffers then self.run.shopOffers=U.copy(snapshot.shopOffers) end
  if snapshot.principles then self.run.principles=U.copy(snapshot.principles) end
  if snapshot.seals~=nil then self.run.seals=snapshot.seals end
  if snapshot.rerolls~=nil then self.run.rerolls=snapshot.rerolls end
  if snapshot.rngState then love.math.setRandomState(snapshot.rngState) end
  self.selectedFocus=math.min(self.selectedFocus,#self.run.foci)
  self.selectedRune=nil; self.dragRune=nil
  if self.combat then self.combat:refreshFoci() end
  self:commit()
end

function Forge:addRune(id,rank)
  if not Data.runes[id] or Data.runes[id].structural then return end
  rank=rank or 1
  self.run.inventory[#self.run.inventory+1]={id=id,rank=rank}
  self:setMessage(Data.runes[id].name.." added to satchel")
end

function Forge:buy(slot)
  local offer=self.run.shopOffers[slot]
  if not offer then return end
  if self.run.bank<offer.price then self:setMessage("Not enough Aether") return end
  if offer.kind=="focus" and not self:canBuyFocus() then self:setMessage("Six equipped and two reserves are full. Sell a Focus first.") return end
  self:pushUndo()
  self.run.bank=self.run.bank-offer.price
  if offer.kind=="rune" then self:addRune(offer.id,offer.rank)
  elseif offer.kind=="focus" then
    local list=#self.run.foci<C.maxFoci and self.run.foci or self.run.reserveFoci
    list[#list+1]={id=offer.id,runes={},mana=Data.foci[offer.id].reservoir,strain=0,cooldown=0,purchasePrice=offer.price}
    if list==self.run.foci then self.selectedFocus=#list end
    self:setMessage(Data.foci[offer.id].name..(list==self.run.foci and " equipped" or " added to reserves"))
  elseif offer.kind=="principle" then self.run.principles[offer.id]=true; self:setMessage(Data.principles[offer.id].name.." learned") end
  self.run.shopOffers[slot]=self:makeOffer(slot)
  self.game.audio:play("buy",1)
  if self.combat then self.combat:refreshFoci() end
  self:commit()
end

function Forge:sellValue(entry)
  local rune=entry and Data.runes[entry.id]
  if not rune or rune.structural then return 0 end
  local rarity=rune.class=="logic" and "uncommon" or "common"
  return math.floor(rarityPrice[rarity]*0.5*(2^((entry.rank or 1)-1)))
end

function Forge:sellRune(inventoryIndex)
  local entry=self.run.inventory[inventoryIndex]
  if not entry then return end
  local value=self:sellValue(entry)
  local name=Data.runes[entry.id].name.." "..string.rep("I",entry.rank or 1)
  self:pushUndo()
  table.remove(self.run.inventory,inventoryIndex)
  self.run.bank=self.run.bank+value
  self.selectedRune=nil; self.dragRune=nil
  self:setMessage("Sold "..name.." for "..value.." Aether")
  self.game.audio:play("buy",0.78)
  self:commit()
end

function Forge:toggleLock(slot)
  local offer=self.run.shopOffers[slot]
  if offer then
    self:pushUndo()
    offer.locked=not offer.locked
    self.game.audio:play("select",offer.locked and 1.2 or 0.8)
    self:commit()
  end
end

function Forge:installRune(inventoryIndex,slot)
  local focus=self.run.foci[self.selectedFocus]
  if not focus then return end
  local fd=Data.foci[focus.id]
  local count=0;for _,e in ipairs(focus.runes) do if not Data.runes[e.id].structural then count=count+1 end end
  if (not focus.runes[slot] or Data.runes[focus.runes[slot].id].structural) and count>=fd.capacity then self:setMessage("That Focus has no free sockets") return end
  if slot>#focus.runes+1 then self:setMessage("Fill formula sockets from left to right") return end
  local entry=self.run.inventory[inventoryIndex]
  if not entry then return end
  local installed=focus.runes[slot]
  if installed and installed.id==entry.id and installed.rank==entry.rank and installed.rank>=4 then
    self:setMessage(Data.runes[installed.id].name.." is already Rank IV")
    return
  end
  self:pushUndo()
  if installed and installed.id==entry.id and installed.rank==entry.rank and installed.rank<4 then
    self.mergeFlash={focus=self.selectedFocus,slot=slot,untilTime=love.timer.getTime()+0.7}
    installed.rank=installed.rank+1
    table.remove(self.run.inventory,inventoryIndex)
    self.selectedRune=nil; self.dragRune=nil
    self.combat:refreshFoci()
    self:setMessage(Data.runes[installed.id].name.." merged to Rank "..string.rep("I",installed.rank).." in Focus "..self.selectedFocus)
    self.game.audio:play("level",0.92+installed.rank*0.04)
    self:commit()
    return
  end
  if focus.runes[slot] and not Data.runes[focus.runes[slot].id].structural then self.run.inventory[#self.run.inventory+1]=focus.runes[slot] end
  focus.runes[slot]=entry
  table.remove(self.run.inventory,inventoryIndex)
  self.selectedRune=nil; self.dragRune=nil
  self.combat:refreshFoci()
  local compiled=focus.compiled
  if not compiled.valid then self:setMessage(compiled.errors[1]) else self:setMessage(Formula.name(compiled)) end
  self.game.audio:play("install",0.92+slot*0.035)
  self:commit()
end

function Forge:removeRune(slot)
  local focus=self.run.foci[self.selectedFocus]
  if not focus or not focus.runes[slot] then return end
  self:pushUndo()
  if not Data.runes[focus.runes[slot].id].structural then self.run.inventory[#self.run.inventory+1]=focus.runes[slot] end
  table.remove(focus.runes,slot)
  self.combat:refreshFoci()
  self.game.audio:play("remove",1.02-slot*0.025)
  self:commit()
end

function Forge:evolveSelected()
  local focus=self.run.foci[self.selectedFocus]
  if not focus or self.run.seals<=0 then self:setMessage("A Seal is required") return end
  if focus.masterwork then self:setMessage("This Focus is already awakened") return end
  local id,m=Formula.masterworkEligibility(focus.compiled,self.run.principles,self.run.evidence)
  if not id then self:setMessage("No proven Masterwork recipe is complete") return end
  self:pushUndo()
  self.run.seals=self.run.seals-1
  focus.masterwork=id
  self.combat:refreshFoci()
  if not self.testOnly then self.game.profile.codex.masterworks[id]=true end
  self:setMessage(m.name.." awakened")
  self.game.audio:play("level",0.8)
  self:commit()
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

function Forge:socketButtonId(focusIndex,slot)
  return string.format("socket:%d:%d",focusIndex,slot)
end

function Forge:mousepressed(x,y,button)
  -- Lock controls sit inside buy cards and must win hit testing.
  for slot=1,4 do
    local rect=self.buttons["lock:"..slot]
    if rect and rect.enabled and U.rectContains(rect,x,y) then self:toggleLock(slot); return end
  end
  for id,rect in pairs(self.buttons) do
    if U.rectContains(rect,x,y) and rect.enabled then
      local kind,a,b=id:match("([^:]+):?(%d*):?(%d*)")
      if kind=="shop" then self:buy(tonumber(a))
      elseif kind=="lock" then self:toggleLock(tonumber(a))
      elseif kind=="filter" then self.runeFilter=a=="0" and "all" or classOrder[tonumber(a)]; self.selectedRune=nil
      elseif kind=="focus" then self.selectedFocus=tonumber(a); self.selectedRune=nil
      elseif kind=="inventory" then
        if button==1 then
          self.selectedRune=tonumber(a)
          self.dragRune={index=self.selectedRune,startX=x,startY=y}
        end
      elseif kind=="socket" then
        local focusIndex,slot=tonumber(a),tonumber(b)
        if focusIndex and slot and self.run.foci[focusIndex] then
          self.selectedFocus=focusIndex
          if button==2 then self:removeRune(slot) elseif self.selectedRune then self:installRune(self.selectedRune,slot) end
        end
      elseif kind=="reroll" then self:reroll()
      elseif kind=="sell_selected" then if self.selectedRune then self:sellRune(self.selectedRune) end
      elseif kind=="ready" then if not self.testOnly then self.game:startNextWave() end
      elseif kind=="evolve" then self:evolveSelected()
      elseif kind=="preview" then self.testOn=not self.testOn
      elseif kind=="back" then self.game.state="title"
      end
      return
    end
  end
end

function Forge:mousereleased(x,y,button)
  local drag=self.dragRune
  if not drag or button~=1 then return end
  self.dragRune=nil
  if not self.run.inventory[drag.index] then return end
  for id,rect in pairs(self.buttons) do
    if id:match("^socket:") and rect.enabled and U.rectContains(rect,x,y) then
      local focusIndex,slot=id:match("^socket:(%d+):(%d+)$")
      self.selectedFocus=tonumber(focusIndex)
      self:installRune(drag.index,tonumber(slot))
      return
    end
  end
end

function Forge:runeStatLine(id,rank)
  local rune=Data.runes[id]
  rank=rank or 1
  local parts={}
  local damage=ranked(rune.damage,rank)
  if damage>0 then parts[#parts+1]=string.format("+%.0f DMG",damage) end
  parts[#parts+1]=string.format("+%.0f MANA",ranked(rune.mana,rank))
  parts[#parts+1]=string.format("+%.0f HEAT",ranked(rune.strain,rank))
  if rune.amount then parts[#parts+1]=string.format("%.2g EFFECT",ranked(rune.amount,rank)) end
  return table.concat(parts,"  ·  ")
end

function Forge:previewPlacement(focus,slot,inventoryIndex)
  local entry=self.run.inventory[inventoryIndex]
  if not focus or not entry or slot>#focus.runes+1 then return nil,nil,"FILL LEFT FIRST" end
  local runes=U.copy(focus.runes)
  local installed=runes[slot]
  local maxed=installed and installed.id==entry.id and installed.rank==entry.rank and installed.rank>=4
  local merging=installed and installed.id==entry.id and installed.rank==entry.rank and installed.rank<4
  if merging then installed.rank=installed.rank+1 elseif not maxed then runes[slot]=U.copy(entry) end
  local compiled=Formula.compileProgram(runes,Data.foci[focus.id],self.run.player.stats)
  if focus.masterwork and Data.masterworks[focus.masterwork] then
    compiled.damage=compiled.damage*1.45;compiled.strain=compiled.strain*0.82
  end
  return compiled,runes,maxed and "MAX RANK" or (merging and ("MERGE TO "..string.rep("I",installed.rank)) or formulaState(compiled)),merging,maxed
end

function Forge:drawFormulaGuide()
  local y=484
  love.graphics.setFont(self.game.fonts.small)
  UI.setColor(C.colors.muted); love.graphics.print("START",288,y+3)
  local x=334
  for _,class in ipairs({"form","element","vector"}) do
    UI.runeClassChip(x,y,22,21,class,UI.runeClassCode(class),false); x=x+27
    if class~="element" then UI.setColor(C.colors.muted); love.graphics.print(">",x-4,y+2) end
  end
  UI.setColor(C.colors.muted); love.graphics.print("THEN",446,y+3)
  x=504
  for _,class in ipairs({"form","logic","element","vector"}) do
    UI.runeClassChip(x,y,22,21,class,UI.runeClassCode(class),false); x=x+27
    if class=="logic" then UI.setColor(C.colors.magenta); love.graphics.print("[",x-5,y+2)
    elseif class=="vector" then UI.setColor(C.colors.magenta); love.graphics.print("]",x-5,y+2)
    else UI.setColor(C.colors.muted); love.graphics.print(">",x-4,y+2) end
  end
  UI.setColor(C.colors.muted); love.graphics.print("A = ATTACK",632,y+3)
  love.graphics.setFont(self.game.fonts.normal)
  UI.queueTooltip(282,y-3,600,28,"READ LEFT TO RIGHT","START: Attack > Effect > Modifier. THEN: Attack > Trigger [Effect > Modifier]. The first Effect applies before a Trigger checks its target, so Brine > If Wet works immediately.",410)
end

function Forge:drawRuneInventory()
  UI.panel(14,60,250,455,"RUNE SATCHEL",true)
  love.graphics.setFont(self.game.fonts.small)
  local filters={{"all","ALL"}}
  for _,class in ipairs(classOrder) do filters[#filters+1]={class,UI.runeClassCode(class)} end
  for filterIndex,filter in ipairs(filters) do
    local x=28+(filterIndex-1)*36
    local active=self.runeFilter==filter[1]
    local accent=filter[1]=="all" and C.colors.brassLight or UI.runeClassColor(filter[1])
    UI.button("filter:"..(filterIndex-1),x,90,32,24,filter[2],true,self.buttons,accent,{title=filter[1]=="all" and "ALL RUNES" or classNames[filter[1]].." RUNES",body=filter[1]=="all" and "Show every Rune in the satchel." or classRole[filter[1]],width=285})
    if active then UI.setColor(accent); love.graphics.rectangle("fill",x+5,111,22,2,1,1) end
  end
  love.graphics.setFont(self.game.fonts.normal)
  local total=0;for _,entry in ipairs(self.run.inventory) do if self.runeFilter=="all" or Data.runes[entry.id].class==self.runeFilter then total=total+1 end end
  self.inventoryPage=math.min(self.inventoryPage or 0,math.max(0,math.ceil(total/10)-1));self.inventoryFilteredCount=total
  local shown=0
  for inventoryIndex,entry in ipairs(self.run.inventory) do
    local rune=Data.runes[entry.id]
    if self.runeFilter=="all" or rune.class==self.runeFilter then
      local col=shown%2;local row=math.floor(shown/2)-(self.inventoryPage or 0)*5;shown=shown+1
      if row>=0 and row<5 then
        local x,y=28+col*112,124+row*60
        local selected=self.selectedRune==inventoryIndex
        UI.button("inventory:"..inventoryIndex,x,y,104,54,"",true,self.buttons,selected and UI.runeClassColor(rune.class) or nil)
        UI.iconRune(rune,x+8,y+5,22,nil,false)
        love.graphics.setFont(self.game.fonts.small);UI.setColor(UI.runeClassColor(rune.class))
        love.graphics.printf("TIER "..({"I","II","III","IV"})[entry.rank],x+34,y+8,62,"left")
        for pip=1,4 do UI.setColor(pip<=entry.rank and C.colors.brassLight or C.colors.panel);love.graphics.rectangle("fill",x+34+(pip-1)*11,y+24,8,3) end
        UI.setColor(C.colors.text);love.graphics.printf(rune.name,x+4,y+31,96,"center")
        UI.queueTooltip(x,y,104,54,rune.name.."  "..string.rep("I",entry.rank),self:runeDetail(entry.id,entry.rank).."\nDRAG: INSTALL / MERGE\nCLICK: SELECT",340)
      end
    end
  end
  love.graphics.setFont(self.game.fonts.small)
  local selected=self.selectedRune and self.run.inventory[self.selectedRune]
  if selected then
    UI.setColor(UI.runeClassColor(Data.runes[selected.id].class)); love.graphics.printf(Data.runes[selected.id].name:upper().." "..string.rep("I",selected.rank),28,466,138,"left")
    UI.setColor(C.colors.text); love.graphics.printf("DRAG TO SOCKET",28,489,138,"left")
    local sell=self:sellValue(selected)
    UI.button("sell_selected",174,463,76,39,"SELL\n"..sell.." A",true,self.buttons,C.colors.brass,{title="SELL "..Data.runes[selected.id].name:upper().." "..string.rep("I",selected.rank),body="Removes this uninstalled Rune and adds "..sell.." Aether. Installed Runes must be removed to the Satchel first. Ctrl+Z restores both the Rune and Aether.",width=330})
  else
    UI.setColor(C.colors.muted); love.graphics.printf("CHOOSE RUNE > NEXT + SOCKET",28,480,222,"left")
  end
  love.graphics.setFont(self.game.fonts.normal)
end

function Forge:drawFoci()
  UI.panel(274,60,620,455,"BUILD FORMULA · READ LEFT > RIGHT",true)
  self.previewCompiled,self.previewRunes,self.previewSlot=nil,nil,nil
  local selectedEntry=self.selectedRune and self.run.inventory[self.selectedRune]
  for i=1,C.maxFoci do
    local y=94+(i-1)*64
    local focus=self.run.foci[i]
    UI.setColor(self.selectedFocus==i and C.colors.teal or C.colors.panel2,0.9)
    love.graphics.rectangle("fill",288,y,592,55,5,5)
    self.buttons["focus:"..i]={x=288,y=y,w=92,h=55,enabled=focus~=nil}
    if focus then
      local fd=Data.foci[focus.id]
      local focusDrawn=self.game.assets and self.game.assets:drawFocus(focus.id,310,y+27,33,1,self.testTime*0.08+i*0.17)
      if not focusDrawn then UI.setColor(fd.color); love.graphics.circle("fill",310,y+27,13) end
      UI.setColor(C.colors.text); love.graphics.printf(i.."  "..fd.name,330,y+8,210,"left")
      local compiled=focus.compiled
      UI.setColor(compiled.valid and C.colors.muted or C.colors.danger)
      love.graphics.printf(compiled.valid and (compiled.trigger and ((compiled.steps[1] or "Cast").." + Trigger") or table.concat(compiled.steps," + ")) or formulaState(compiled),330,y+30,210,"left")
      local haste=1+(self.run.player.stats.haste or 0)
      local stability=1+(self.run.player.stats.stability or 0)
      local cadence=(fd.interval+fd.reset/compiled.repeatCount)/haste
      UI.queueTooltip(288,y,252,55,fd.name.." · "..fd.role,string.format("%s\n%s\n%s\nCURRENT: %s\nEvery %.2fs · %d/%d sockets · %.0f Max Mana · %.0f Max Heat%s",fd.summary,fd.pairs,targetingText[fd.targeting] or fd.targeting,compiled.valid and Formula.explain(compiled) or table.concat(compiled.errors," "),cadence,#focus.runes,fd.capacity,fd.reservoir,fd.strainLimit*stability,fd.overloadText and ("\n"..fd.overloadText) or ""),440)
      for slot=1,fd.capacity do
        local sx=548+(slot-1)*48
        local entry=focus.runes[slot]
        local isNext=slot==#focus.runes+1
        local canPlace=selectedEntry and (entry~=nil or isNext)
        local preview,previewRunes,previewState,merging,maxed
        if canPlace then preview,previewRunes,previewState,merging,maxed=self:previewPlacement(focus,slot,self.selectedRune) end
        if slot>1 then
          UI.setColor(C.colors.muted,0.45); love.graphics.line(sx-8,y+27,sx-2,y+27)
          love.graphics.polygon("fill",sx-4,y+24,sx-1,y+27,sx-4,y+30)
        end
        if entry then
          local rune=Data.runes[entry.id]
          UI.iconRune(rune,sx,y+7,40,entry.rank,false)
          local action=maxed and "MAX RANK · CANNOT MERGE" or (merging and ("DROP / CLICK: MERGE TO "..string.rep("I",entry.rank+1)) or (canPlace and "DROP / CLICK: SWAP" or ""))
          UI.queueTooltip(sx,y+7,40,40,slot.." · "..rune.name.." "..string.rep("I",entry.rank),self:runeDetail(entry.id,entry.rank)..(action~="" and ("\n"..action) or "").."\nRIGHT CLICK: REMOVE",340)
        else
          local emptyColor=isNext and (selectedEntry and UI.runeClassColor(Data.runes[selectedEntry.id].class) or C.colors.brassLight) or C.colors.brass
          UI.setColor(emptyColor,isNext and 0.95 or 0.22); love.graphics.setLineWidth(isNext and 2 or 1); love.graphics.rectangle("line",sx,y+7,40,40,4,4)
          UI.setColor(emptyColor,isNext and 1 or 0.28); love.graphics.line(sx+13,y+27,sx+27,y+27); love.graphics.line(sx+20,y+20,sx+20,y+34)
          local body=isNext and (selectedEntry and (previewState.." · Drop or click to place "..Data.runes[selectedEntry.id].name.." here.") or "Choose any Attack, Effect, Modifier, Trigger, or Support Rune.") or "Fill the previous socket first; formulas are read left to right."
          UI.queueTooltip(sx,y+7,40,40,isNext and "NEXT SOCKET · ANY RUNE" or "READ LEFT TO RIGHT",body,315)
        end
        if canPlace then
          local stateColor=maxed and C.colors.brass or (merging and C.colors.green or (preview and preview.valid and C.colors.green or C.colors.brassLight))
          UI.setColor(stateColor,0.95); love.graphics.setLineWidth(2); love.graphics.rectangle("line",sx-2,y+5,44,44,5,5)
          if merging then
            UI.setColor({0.025,0.09,0.05,0.96}); love.graphics.rectangle("fill",sx+1,y+33,38,13,2,2)
            love.graphics.setFont(self.game.fonts.small)
            UI.setColor(C.colors.green); love.graphics.printf("↑ "..string.rep("I",entry.rank+1),sx+1,y+31,38,"center")
            love.graphics.setFont(self.game.fonts.normal)
          end
          if UI.isHovered(sx,y+7,40,40) then self.previewCompiled,self.previewRunes,self.previewSlot=preview,previewRunes,slot end
        end
        self.buttons[self:socketButtonId(i,slot)]={x=sx,y=y+7,w=40,h=40,enabled=(entry~=nil or isNext)}
      end
      local triggerSlot=nil
      for slot,installed in ipairs(focus.runes) do local rr=Data.runes[installed.id]; if rr.class=="logic" and (rr.logic=="on_hit" or rr.logic=="on_kill" or rr.logic=="on_expire" or rr.logic=="on_overload" or rr.logic=="if_wet") then triggerSlot=slot; break end end
      if triggerSlot and triggerSlot<#focus.runes then
        local bx1=548+triggerSlot*48-5; local bx2=548+(#focus.runes-1)*48+45
        UI.setColor(C.colors.magenta); love.graphics.setLineWidth(2); love.graphics.line(bx1,y+4,bx2,y+4); love.graphics.line(bx1,y+4,bx1,y+10); love.graphics.line(bx2,y+4,bx2,y+10)
      end
    else
      UI.setColor(C.colors.muted); love.graphics.printf("EMPTY FOCUS SLOT",288,y+18,592,"center")
    end
  end
  self:drawFormulaGuide()
end

function Forge:drawTestChamber()
  local focus=self.run.foci[self.selectedFocus]
  local previewing=self.previewCompiled~=nil
  UI.panel(904,60,362,455,previewing and "PLACEMENT PREVIEW" or "FORMULA SUMMARY",true)
  if focus then
    local c=previewing and self.previewCompiled or focus.compiled
    local fd=Data.foci[focus.id]
    local haste=1+(self.run.player.stats.haste or 0)
    local stability=1+(self.run.player.stats.stability or 0)
    local cadence=(fd.interval+fd.reset/c.repeatCount)/haste
    UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",920,92,330,178,6,6)
    UI.queueTooltip(920,92,330,178,previewing and "UNCOMMITTED PREVIEW" or "LIVE FORMULA","Hover a glowing socket to preview its result. Click the socket to commit. Press T to pause or resume the cast preview.",335)
    if self.game.assets then
      self.game.assets:drawFocus(focus.id,950,181,64,0.92,-self.testTime*0.08)
      self.game.assets:drawFieldStatus("target",1180,181,88,self.testTime*0.12,0.58)
    end
    if c.valid and self.testOn then
      local phase=(self.testTime%(cadence+0.15))/(cadence+0.15)
      local x=950+(1180-950)*phase
      UI.setColor(self.combat:elementColor(c.element))
      if c.form=="beam" then love.graphics.setLineWidth(6); love.graphics.line(950,181,1180,181)
      elseif c.form=="pulse" or c.form=="blade" then love.graphics.circle("line",950,181,25+phase*70)
      else for i=1,c.projectileCount do
        local py=181+(i-(c.projectileCount+1)/2)*14
        local drawn=self.game.assets and self.game.assets:drawEffect(self.game.assets:effectForElement(c.element),x,py,50,0,0.85)
        if not drawn then love.graphics.circle("fill",x,py,5) end
      end end
    end
    UI.setColor(c.valid and (previewing and C.colors.brassLight or C.colors.text) or C.colors.danger)
    love.graphics.printf(c.valid and Formula.name(c) or (c.errors[1] or "Incomplete formula"),920,278,330,"left")
    love.graphics.setFont(self.game.fonts.small)
    UI.setColor(C.colors.muted); love.graphics.printf(c.valid and Formula.explain(c) or "Add an Attack or executable Support Rune.",920,302,330,"left")
    local function statCard(x,y,label,value,color,tip)
      UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",x,y,157,42,5,5)
      UI.setColor(color); love.graphics.print(label,x+9,y+6)
      love.graphics.setFont(self.game.fonts.normal); UI.setColor(C.colors.text); love.graphics.printf(value,x+58,y+11,89,"right"); love.graphics.setFont(self.game.fonts.small)
      UI.queueTooltip(x,y,157,42,label,tip,315)
    end
    statCard(920,337,"HIT",string.format("%.0f",c.damage),C.colors.teal,string.format("The main cast deals %.0f damage before defenses.%s",c.damage,c.trigger and string.format(" Its triggered effect deals %.0f.",c.payload.damage) or ""))
    statCard(1093,337,"EVERY",string.format("%.2fs",cadence),C.colors.brassLight,string.format("This Focus casts once every %.2f seconds at your current Haste.",cadence))
    statCard(920,387,"COST",string.format("%.0f / %.0f",c.mana,fd.reservoir),C.colors.cyan,string.format("Uses %.0f Mana per cast. This Focus holds %.0f and restores %.0f per second.",c.mana,fd.reservoir,fd.charge))
    statCard(1093,387,"HEAT",string.format("%.0f / %.0f",c.strain,fd.strainLimit*stability),C.colors.danger,string.format("Adds %.0f Heat per cast. At %.0f it Overloads; cooling removes %.0f per second.",c.strain,fd.strainLimit*stability,fd.cooling*stability))
    love.graphics.setFont(self.game.fonts.normal)
    local hazard=(c.element=="ember" or focus.id=="orrery") and "REACTIVE" or "LOW"
    UI.setColor(hazard=="LOW" and C.colors.green or C.colors.danger); love.graphics.print("HAZARD  "..hazard,920,441)
    if previewing then UI.setColor(C.colors.brassLight); love.graphics.printf("CLICK TO APPLY",1068,441,167,"right") end
    local id,m
    if not previewing and not focus.masterwork then id,m=Formula.masterworkEligibility(c,self.run.principles,self.run.evidence) end
    UI.button("evolve",920,465,155,34,previewing and "PLACE RUNE FIRST" or (id and ("EVOLVE · "..self.run.seals) or "NO EVOLUTION"),not previewing and id~=nil and self.run.seals>0,self.buttons,C.colors.magenta,{title=id and m.name or "MASTERWORK",body=id and "Consumes one Seal. Damage ×1.45; Heat ×0.82." or "Needs Rank-IV Form + Element, matching Principle, field proof, and one Seal.",width=330})
  end
  UI.button(self.testOnly and "back" or "preview",1090,465,145,34,self.testOnly and "BACK" or "TEST: "..(self.testOn and "ON" or "OFF"),true,self.buttons,C.colors.brass,{title=self.testOnly and "LEAVE CHAMBER" or "TOGGLE PREVIEW",body=self.testOnly and "Return to the title ledger." or "Pause or resume the safe live formula preview."})
end

function Forge:offerName(offer)
  if offer.kind=="rune" then return Data.runes[offer.id].name elseif offer.kind=="focus" then return Data.foci[offer.id].name else return Data.principles[offer.id].name end
end

function Forge:offerDesc(offer)
  if offer.kind=="rune" then
    local rune=Data.runes[offer.id]
    return string.format("%s · %s",classNames[rune.class],rune.desc)
  elseif offer.kind=="focus" then
    local focus=Data.foci[offer.id]
    return string.format("%s · %d sockets. %s",focus.role,focus.capacity,focus.summary)
  else
    return Data.principles[offer.id].desc
  end
end

function Forge:runeDetail(id,rank)
  local rune=Data.runes[id]
  rank=rank or 1
  local lines={classNames[rune.class].."  "..UI.runeClassCode(rune.class).."  ·  "..classRole[rune.class],self:runeStatLine(id,rank),rune.desc}
  if rune.amount then
    lines[#lines+1]=string.format("%.2g %s",ranked(rune.amount,rank),valueLabels[id] or "effect")
  end
  if id=="wide" then lines[#lines+1]=string.format("+%.0f%% AREA",ranked(rune.amount,rank)*25) end
  local compatibility={
    split="WORKS WITH: Needle, Mortar, Familiar.",seek="WORKS WITH: Needle, Mortar, Familiar.",returner="WORKS WITH: Needle, Mortar, Familiar.",orbit="WORKS WITH: Needle, Mortar, Familiar.",spiral="WORKS WITH: Needle, Mortar, Familiar.",
    pierce="WORKS WITH: Needle, Mortar, Familiar, Beam.",chain="PLACE AFTER: On Hit, On Kill, When Done, On Overload, or If Wet.",if_wet="PLACE AFTER: the main Attack and its setup Effect.",
  }
  if compatibility[id] then lines[#lines+1]=compatibility[id] end
  return table.concat(lines,"\n")
end

function Forge:findInstalledMatch(id,rank)
  local order={self.selectedFocus}
  for i=1,#self.run.foci do if i~=self.selectedFocus then order[#order+1]=i end end
  for _,focusIndex in ipairs(order) do
    local focus=self.run.foci[focusIndex]
    if focus then
      for slot,entry in ipairs(focus.runes) do
        if entry.id==id and entry.rank==rank and entry.rank<4 then return focusIndex,slot end
      end
    end
  end
end

function Forge:offerPurchaseText(offer)
  local after=math.floor(self.run.bank-offer.price)
  if offer.kind=="rune" then
    local merge=nil
    for _,entry in ipairs(self.run.inventory) do if entry.id==offer.id and entry.rank==(offer.rank or 1) and entry.rank<4 then merge=entry.rank+1; break end end
    local focusIndex,slot=self:findInstalledMatch(offer.id,offer.rank or 1)
    local free=0
    for _,focus in ipairs(self.run.foci) do free=free+math.max(0,Data.foci[focus.id].capacity-#focus.runes) end
    local destination
    if merge then
      destination="Immediately fuses with the matching Satchel copy into Rank "..string.rep("I",merge).."."
    elseif focusIndex then
      destination=string.format("Adds a Rank-I copy to the Satchel. Drag it onto Focus %d, socket %d to merge that installed Rune to Rank II.",focusIndex,slot)
    else
      destination="Adds a Rank-I copy to the Rune Satchel; drag it onto a socket to install it."
    end
    return string.format("PURCHASE: %s\nCURRENT FIT: %d open sockets across %d equipped Foci. Runes before a Trigger change the main cast; Runes after it form the triggered effect.\nBANK AFTER PURCHASE: %d Aether.",destination,free,#self.run.foci,after)
  elseif offer.kind=="focus" then
    local fd=Data.foci[offer.id]
    return string.format("PURCHASE: %s / %d empty sockets. Only equipped Foci cast. Swap or sell in the Foci view.\nBANK AFTER PURCHASE: %d Aether.",self:focusPurchaseDestination(),fd.capacity,after)
  else
    local owned=self.run.principles[offer.id]
    return string.format("PURCHASE: %s It occupies no Focus socket and remains active for this run.\nBANK AFTER PURCHASE: %d Aether.",owned and "Already recorded; buying another copy adds no second stack." or "Records this Principle for Masterwork eligibility.",after)
  end
end

function Forge:offerTooltip(offer,index)
  local detail
  if offer.kind=="rune" then
    local merge=nil
    for _,entry in ipairs(self.run.inventory) do if entry.id==offer.id and entry.rank==(offer.rank or 1) and entry.rank<4 then merge=entry.rank+1; break end end
    local focusIndex,slot=self:findInstalledMatch(offer.id,offer.rank or 1)
    local action=merge and ("FUSE IN SATCHEL TO "..string.rep("I",merge)) or (focusIndex and string.format("SATCHEL · DRAG TO FOCUS %d.%d TO MERGE",focusIndex,slot) or "SATCHEL · DRAG TO INSTALL")
    detail=self:runeDetail(offer.id,offer.rank or 1).."\nBUY: "..action
  elseif offer.kind=="focus" then
    local fd=Data.foci[offer.id]
    detail=string.format("%s FOCUS · %d SOCKETS · %.2fs\n%s\n%s\n%s\nBUY: %s",fd.role:upper(),fd.capacity,fd.interval,fd.summary,fd.pairs,targetingText[fd.targeting] or fd.targeting,self:focusPurchaseDestination())
  else
    detail="NO SOCKET  ·  RUN-WIDE\nMasterwork requirement: "..Data.principles[offer.id].name.."."
  end
  local reason=offer.reasonDetail or offer.reason or "Base offer pool."
  local balance=self.run.bank-offer.price
  local funds=balance>=0 and ("BANK AFTER "..math.floor(balance)) or ("NEED "..math.ceil(-balance).." MORE")
  return detail.."\n"..offer.price.." AETHER  ·  "..funds.."\nWHY IT APPEARED: "..reason.."\n"..index.." / CLICK BUY  ·  L LOCK"
end

function Forge:drawShop()
  UI.panel(14,526,1252,180,"SALVAGE MARKET · BUY 1–4 · HOVER FOR EXACT EFFECT · L LOCK · R REROLL")
  for i,offer in ipairs(self.run.shopOffers) do
    local x=28+(i-1)*236
    if not UI.nineSlice("socket",x,558,224,126,12) then UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",x,558,224,126,6,6) end
    if offer.kind=="rune" then UI.iconRune(Data.runes[offer.id],x+10,566,38,offer.rank or 1,false)
    elseif offer.kind=="focus" and self.game.assets and self.game.assets:drawFocus(offer.id,x+28,584,38,1,self.testTime*0.10) then
    else UI.setColor(offer.kind=="focus" and Data.foci[offer.id].color or C.colors.magenta); love.graphics.circle("fill",x+28,584,13); love.graphics.circle("line",x+28,584,18) end
    local title=offer.kind=="rune" and Data.runes[offer.id].name or self:offerName(offer);local font=love.graphics.getFont();if font:getWidth(title)>126 then while font:getWidth(title.."...")>126 do title=title:sub(1,-2) end;title=title.."..." end
    UI.setColor(C.colors.text); love.graphics.print(title,x+54,570)
    love.graphics.setFont(self.game.fonts.small)
    if offer.kind=="rune" then UI.setColor(C.colors.brassLight);love.graphics.print("TIER "..({"I","II","III","IV"})[offer.rank or 1],x+54,590) end
    UI.setColor(C.colors.muted); local desc=self:offerDesc(offer);local _,lines=love.graphics.getFont():getWrap(desc,200);while #lines>2 do table.remove(lines) end;love.graphics.printf(table.concat(lines,"\n"),x+12,611,200,"left")
    love.graphics.setFont(self.game.fonts.normal)
    UI.setColor(C.colors.cyan); love.graphics.print(offer.price.." A",x+12,656)
    local fit=offer.kind=="focus" and "NEW FOCUS" or (offer.kind=="principle" and "MASTERWORK" or ((offer.weight or 1)>1.2 and "MATCHES BUILD" or "NEW OPTION"))
    UI.setColor(C.colors.brassLight); love.graphics.printf(fit,x+72,655,137,"right")
    self.buttons["shop:"..i]={x=x,y=558,w=224,h=126,enabled=true}
    UI.queueTooltip(x,558,224,126,self:offerName(offer),self:offerTooltip(offer,i),430)
    UI.button("lock:"..i,x+188,566,26,24,offer.locked and "X" or "L",true,self.buttons,C.colors.brassLight,{title=offer.locked and "UNLOCK OFFER "..i or "LOCK OFFER "..i,body=(offer.locked and "This slot is protected from every reroll for the rest of the current Forge visit. Click X to let rerolls replace it again." or "Free. Click L to protect this offer from every reroll during the current Forge visit; the lock resets when you enter the next Surge.").." Current reroll cost: "..self:rerollCost().." Aether.",width=370})
  end
  local reroll=self:rerollCost()
  local locked=0; for _,offer in ipairs(self.run.shopOffers) do if offer.locked then locked=locked+1 end end
  UI.button("reroll",990,558,116,52,"REROLL\n"..reroll.." A",true,self.buttons,C.colors.brass,{title="REROLL "..(4-locked).." UNLOCKED OFFERS",body=string.format("Costs %d Aether now, leaving %d. Replaces every unlocked slot; %d locked slot%s remain. The following reroll this visit will cost %d Aether.",reroll,math.max(0,self.run.bank-reroll),locked,locked==1 and "" or "s",reroll+4),width=390})
  UI.button("ready",1116,558,136,126,self.testOnly and "PRACTICE" or "READY",not self.testOnly,self.buttons,C.colors.teal,{title=self.testOnly and "TEST CHAMBER ONLY" or "ENTER SURGE "..(self.run.wave+1),body=self.testOnly and "This unrestricted build laboratory does not spend progression, save a run, or advance a Surge." or "Keep the current Foci, installed formulas, satchel Runes, Aether, and Seals; close this Forge and begin the next combat Surge.",width=370})
end

function Forge:draw()
  self.game:drawMenuBackground(0.82)
  self.buttons={}
  UI.setColor(C.colors.text); love.graphics.printf(self.testOnly and "FORMULA TEST CHAMBER" or "THE FORGE — AFTER SURGE "..self.run.wave,0,18,C.virtualWidth,"center")
  UI.setColor(C.colors.cyan); love.graphics.print("AETHER  "..math.floor(self.run.bank),18,25)
  UI.setColor(C.colors.brassLight); love.graphics.print("SEALS  "..self.run.seals,170,25)
  UI.queueTooltip(14,16,140,32,"FORGE AETHER · "..math.floor(self.run.bank),"One collected Aether permanently counted toward Insight XP and also added one to this bank; spending the bank never removes earned XP. Current reroll costs "..self:rerollCost()..". Uncollected end-Surge Aether entered only the bank at the active conversion rate.",390)
  UI.queueTooltip(162,16,112,32,"SEALS · "..self.run.seals,"Bosses and qualifying elite rewards add Seals. Awakening an eligible Masterwork consumes exactly one Seal after the selected Focus has Rank-IV Form and Element Runes, the matching Principle, and field proof.",390)
  self:drawRuneInventory(); self:drawFoci(); self:drawTestChamber(); self:drawShop()
  if self.dragRune then
    local entry=self.run.inventory[self.dragRune.index]
    if entry then
      local mx,my=love.mouse.getPosition(); mx,my=self.game:toVirtual(mx,my)
      UI.setColor({0.01,0.015,0.02,1},0.72); love.graphics.circle("fill",mx,my,27)
      UI.iconRune(Data.runes[entry.id],mx-22,my-22,44,entry.rank,true)
      love.graphics.setFont(self.game.fonts.small); UI.setColor(C.colors.text)
      love.graphics.printf("DROP TO INSTALL / MERGE",mx-80,my+27,160,"center")
      love.graphics.setFont(self.game.fonts.normal)
    end
  end
  if self.messageTime>0 then UI.setColor(C.colors.brassLight); love.graphics.printf(self.message,280,34,610,"center") end
end

require("src.spell_editor")(Forge)
require("src.forge_workbench")(Forge)
require("src.forge_quick_actions")(Forge)
require("src.forge_composition")(Forge)
require("src.forge_storage")(Forge)

return Forge
