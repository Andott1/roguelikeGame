local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local UI = require("src.ui")

local Forge = {}
Forge.__index = Forge

local rarityPrice = {common=18,uncommon=32,rare=58,mythic=100}
local classRole = {
  form="ACTION · Required unless a Utility can cast alone.",
  element="DAMAGE TYPE · Adds a material reaction.",
  vector="MODIFIER · Changes movement, count, reach, or area.",
  logic="TRIGGER · Runes after it become the payload.",
  utility="UTILITY · Defense, pickup, force, or material action.",
}

local classOrder={"form","element","vector","logic","utility"}

local targetingText = {
  biased="Nearest enemy, adjusted toward the mouse or right-stick bias when supplied.",
  material="Enemy near useful reactive material; falls back to the nearest valid enemy.",
  self="Centered on the Weaver; no enemy target is required.",
  nearest="Nearest living enemy.",
  cluster="Enemy chosen from local horde pressure rather than manual aim.",
}

local valueLabels = {
  split="extra projectiles",pierce="extra penetrations",wide="area-vector strength",chain="potential conductive jumps",
  ward="Ward restored",repel="push strength",excavate="seam-operation strength",magnetize="pickup pull strength",
  transmute="material-claim strength",oil_bloom="oil deposited",repeat_cast="extra primary casts",
}

local function ranked(value,rank)
  return (value or 0)*(1+((rank or 1)-1)*0.34)
end

function Forge.new(game, combat, testOnly)
  local self=setmetatable({game=game,combat=combat,run=combat.run,testOnly=testOnly or false,buttons={},selectedFocus=1,selectedRune=nil,runeFilter="all",testTime=0,testOn=true,undo={},redo={},message="",messageTime=0,previewCompiled=nil,previewRunes=nil,previewSlot=nil},Forge)
  self.run.shopLocks=self.run.shopLocks or {}
  self:generateOffers(false)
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
    if #self.run.foci<C.maxFoci and roll<0.17 then kind="focus" elseif roll<0.88 then kind="rune" else kind="principle" end
  end
  if kind=="focus" then
    local id=Data.focusOrder[love.math.random(#Data.focusOrder)]
    local reason=#self.run.foci<3 and "OPEN FOCUS SLOTS" or "FOCUS VARIETY"
    local detail=#self.run.foci<3 and string.format("You currently use %d of %d Focus slots, so another independent auto-caster is weighted up.",#self.run.foci,C.maxFoci) or "The Focus pool can offer a different targeting and resource profile from those already equipped."
    return {kind="focus",id=id,rarity="uncommon",price=math.floor(rarityPrice.uncommon*(1+0.04*(wave-1))),locked=false,reason=reason,reasonDetail=detail}
  elseif kind=="principle" then
    local ids={}; for id in pairs(Data.principles) do if not self.run.principles[id] then ids[#ids+1]=id end end
    if #ids==0 then for id in pairs(Data.principles) do ids[#ids+1]=id end end
    local id=ids[love.math.random(#ids)]
    return {kind="principle",id=id,rarity="rare",price=math.floor(rarityPrice.rare*(1+0.04*(wave-1))),locked=false,reason="MASTERWORK KEY",reasonDetail="Principles occupy no socket. In the current prototype they satisfy a named Masterwork requirement after matching Form/Element ranks and field proof."}
  else
    local class=forceType=="form" and "form" or nil
    local id=self:randomRune(class)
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
        offers[slot].reason="EARLY FORM GUARANTEE"
        offers[slot].reasonDetail="Forge visits after Surges 1–2 reserve offer 1 for a Form Rune so an executable attack shape cannot be withheld."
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
  if slot>#focus.runes+1 then self:setMessage("Fill formula sockets from left to right") return end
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
  self.game.audio:play("install",0.92+slot*0.035)
end

function Forge:removeRune(slot)
  local focus=self.run.foci[self.selectedFocus]
  if not focus or not focus.runes[slot] then return end
  self:pushUndo()
  self.run.inventory[#self.run.inventory+1]=focus.runes[slot]
  table.remove(focus.runes,slot)
  self.combat:refreshFoci()
  self.game.audio:play("remove",1.02-slot*0.025)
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

function Forge:socketButtonId(focusIndex,slot)
  return string.format("socket:%d:%d",focusIndex,slot)
end

function Forge:mousepressed(x,y,button)
  for id,rect in pairs(self.buttons) do
    if U.rectContains(rect,x,y) and rect.enabled then
      local kind,a,b=id:match("([^:]+):?(%d*):?(%d*)")
      if kind=="shop" then self:buy(tonumber(a))
      elseif kind=="lock" then self:toggleLock(tonumber(a))
      elseif kind=="filter" then self.runeFilter=a=="0" and "all" or classOrder[tonumber(a)]; self.selectedRune=nil
      elseif kind=="focus" then self.selectedFocus=tonumber(a); self.selectedRune=nil
      elseif kind=="inventory" then self.selectedRune=tonumber(a)
      elseif kind=="socket" then
        local focusIndex,slot=tonumber(a),tonumber(b)
        if focusIndex and slot and self.run.foci[focusIndex] then
          self.selectedFocus=focusIndex
          if button==2 then self:removeRune(slot) elseif self.selectedRune then self:installRune(self.selectedRune,slot) end
        end
      elseif kind=="reroll" then self:reroll()
      elseif kind=="ready" then if not self.testOnly then self.game:startNextWave() end
      elseif kind=="evolve" then self:evolveSelected()
      elseif kind=="back" then self.game.state="title"
      end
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
  runes[slot]=U.copy(entry)
  local compiled=Formula.compile(runes,Data.foci[focus.id],self.run.player.stats)
  local state="FIX ORDER"
  if compiled.valid then state="READY"
  elseif compiled.errors[1] and compiled.errors[1]:find("needs a Form") then state="ADD FORM / UTILITY"
  elseif compiled.errors[1] and compiled.errors[1]:find("payload") then state="ADD PAYLOAD" end
  return compiled,runes,state
end

function Forge:drawFormulaGuide()
  local y=484
  love.graphics.setFont(self.game.fonts.small)
  UI.setColor(C.colors.muted); love.graphics.print("QUICK",288,y+3)
  local x=334
  for _,class in ipairs({"vector","form","element"}) do
    UI.runeClassChip(x,y,22,21,class,UI.runeClassCode(class),false); x=x+27
    if class~="element" then UI.setColor(C.colors.muted); love.graphics.print(">",x-4,y+2) end
  end
  UI.setColor(C.colors.muted); love.graphics.print("TRIGGER",446,y+3)
  x=504
  for _,class in ipairs({"form","logic","element","vector"}) do
    UI.runeClassChip(x,y,22,21,class,UI.runeClassCode(class),false); x=x+27
    if class=="logic" then UI.setColor(C.colors.magenta); love.graphics.print("[",x-5,y+2)
    elseif class=="vector" then UI.setColor(C.colors.magenta); love.graphics.print("]",x-5,y+2)
    else UI.setColor(C.colors.muted); love.graphics.print(">",x-4,y+2) end
  end
  UI.setColor(C.colors.muted); love.graphics.print("F or U = CAST",632,y+3)
  love.graphics.setFont(self.game.fonts.normal)
  UI.queueTooltip(282,y-3,600,28,"TWO SAFE STARTS","QUICK: Vector > Form > Element.  TRIGGER: Form > Logic [Element > Vector]. Any class fits a socket; order decides whether it modifies the main cast or the trigger payload.",390)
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
    UI.button("filter:"..(filterIndex-1),x,90,32,24,filter[2],true,self.buttons,accent,{title=filter[1]=="all" and "ALL RUNES" or filter[1]:upper().." RUNES",body=filter[1]=="all" and "Show every Rune in the satchel." or classRole[filter[1]],width=285})
    if active then UI.setColor(accent); love.graphics.rectangle("fill",x+5,111,22,2,1,1) end
  end
  love.graphics.setFont(self.game.fonts.normal)
  local shown=0
  for inventoryIndex,entry in ipairs(self.run.inventory) do
    local rune=Data.runes[entry.id]
    if self.runeFilter=="all" or rune.class==self.runeFilter then
      local col=shown%5; local row=math.floor(shown/5); shown=shown+1
      if row<7 then
        local x,y=28+col*44,124+row*49
        UI.iconRune(rune,x,y,38,entry.rank,self.selectedRune==inventoryIndex)
        self.buttons["inventory:"..inventoryIndex]={x=x,y=y,w=38,h=38,enabled=true}
        UI.queueTooltip(x,y,38,38,rune.name.."  "..string.rep("I",entry.rank),self:runeDetail(entry.id,entry.rank).."\nCLICK: SELECT",340)
      end
    end
  end
  love.graphics.setFont(self.game.fonts.small)
  local selected=self.selectedRune and self.run.inventory[self.selectedRune]
  if selected then
    UI.setColor(UI.runeClassColor(Data.runes[selected.id].class)); love.graphics.printf(Data.runes[selected.id].name:upper().." SELECTED",28,472,222,"left")
    UI.setColor(C.colors.text); love.graphics.printf("Click a glowing socket",28,489,222,"left")
  else
    UI.setColor(C.colors.muted); love.graphics.printf("CHOOSE RUNE > NEXT + SOCKET",28,480,222,"left")
  end
  love.graphics.setFont(self.game.fonts.normal)
end

function Forge:drawFoci()
  UI.panel(274,60,620,455,"FORMULA BUILDER · ANY CLASS · LEFT > RIGHT",true)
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
      love.graphics.printf(compiled.valid and Formula.name(compiled) or (compiled.errors[1] and compiled.errors[1]:find("payload") and "ADD PAYLOAD" or "ADD FORM / UTILITY"),330,y+30,210,"left")
      local haste=1+(self.run.player.stats.haste or 0)
      local stability=1+(self.run.player.stats.stability or 0)
      local cadence=(fd.interval+fd.reset/compiled.repeatCount)/haste
      UI.queueTooltip(288,y,252,55,fd.name,string.format("FORMULA: %s\nTARGETING: %s\nCAPACITY: %d sockets; %d currently filled.\nCADENCE: %.2fs between eligible casts at current Haste.\nRESOURCES: %.0f mana; +%.0f/sec. %.0f effective Strain limit; −%.0f/sec.\nIMPLEMENTED CHASSIS RULE: %s",compiled.valid and Formula.name(compiled) or table.concat(compiled.errors," "),targetingText[fd.targeting] or fd.targeting,fd.capacity,#focus.runes,cadence,fd.reservoir,fd.charge,fd.strainLimit*stability,fd.cooling*stability,fd.runtimeRule or fd.quirk),450)
      for slot=1,fd.capacity do
        local sx=548+(slot-1)*48
        local entry=focus.runes[slot]
        local isSelectedFocus=self.selectedFocus==i
        local isNext=slot==#focus.runes+1
        local canPlace=isSelectedFocus and selectedEntry and (entry~=nil or isNext)
        local preview,previewRunes,previewState
        if canPlace then preview,previewRunes,previewState=self:previewPlacement(focus,slot,self.selectedRune) end
        if slot>1 then
          UI.setColor(C.colors.muted,0.45); love.graphics.line(sx-8,y+27,sx-2,y+27)
          love.graphics.polygon("fill",sx-4,y+24,sx-1,y+27,sx-4,y+30)
        end
        if entry then
          local rune=Data.runes[entry.id]
          UI.iconRune(rune,sx,y+7,40,entry.rank,false)
          UI.queueTooltip(sx,y+7,40,40,slot.." · "..rune.name.." "..string.rep("I",entry.rank),self:runeDetail(entry.id,entry.rank).."\nRIGHT CLICK: REMOVE",340)
        else
          local emptyColor=isSelectedFocus and isNext and (selectedEntry and UI.runeClassColor(Data.runes[selectedEntry.id].class) or C.colors.brassLight) or C.colors.brass
          UI.setColor(emptyColor,isSelectedFocus and isNext and 0.95 or 0.22); love.graphics.setLineWidth(isSelectedFocus and isNext and 2 or 1); love.graphics.rectangle("line",sx,y+7,40,40,4,4)
          UI.setColor(emptyColor,isSelectedFocus and isNext and 1 or 0.28); love.graphics.line(sx+13,y+27,sx+27,y+27); love.graphics.line(sx+20,y+20,sx+20,y+34)
          local body=isSelectedFocus and isNext and (selectedEntry and (previewState.." · Click to place "..Data.runes[selectedEntry.id].name.." here.") or "Accepts F, E, V, L, or U. Choose a Rune from the satchel first.") or "Fill the previous socket first; formulas are read left to right."
          UI.queueTooltip(sx,y+7,40,40,isSelectedFocus and isNext and "NEXT SOCKET · ANY CLASS" or "ORDERED SOCKET",body,315)
        end
        if canPlace then
          local stateColor=preview and preview.valid and C.colors.green or C.colors.brassLight
          UI.setColor(stateColor,0.95); love.graphics.setLineWidth(2); love.graphics.rectangle("line",sx-2,y+5,44,44,5,5)
          if UI.isHovered(sx,y+7,40,40) then self.previewCompiled,self.previewRunes,self.previewSlot=preview,previewRunes,slot end
        end
        self.buttons[self:socketButtonId(i,slot)]={x=sx,y=y+7,w=40,h=40,enabled=isSelectedFocus and (entry~=nil or isNext)}
      end
      local triggerSlot=nil
      for slot,installed in ipairs(focus.runes) do local rr=Data.runes[installed.id]; if rr.class=="logic" and (rr.logic=="on_hit" or rr.logic=="on_kill" or rr.logic=="on_expire" or rr.logic=="on_overload") then triggerSlot=slot; break end end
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
    UI.setColor(C.colors.brassLight); love.graphics.circle("line",1180,181,25); love.graphics.line(1180,156,1180,206); love.graphics.line(1160,181,1200,181)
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
    love.graphics.printf(c.valid and Formula.name(c) or (c.errors[1] or "Incomplete formula"),920,283,330,"left")
    love.graphics.setFont(self.game.fonts.small)
    UI.setColor(C.colors.muted); love.graphics.printf(string.format("%s  ·  %s TARGET  ·  %d PROJECTILE%s",(c.element or "neutral"):upper(),fd.targeting:upper(),c.projectileCount,c.projectileCount==1 and "" or "S"),920,310,330,"left")
    local function statCard(x,y,label,value,color,tip)
      UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",x,y,157,42,5,5)
      UI.setColor(color); love.graphics.print(label,x+9,y+6)
      love.graphics.setFont(self.game.fonts.normal); UI.setColor(C.colors.text); love.graphics.printf(value,x+58,y+11,89,"right"); love.graphics.setFont(self.game.fonts.small)
      UI.queueTooltip(x,y,157,42,label,tip,315)
    end
    statCard(920,337,"DMG",string.format("%.0f",c.damage),C.colors.teal,"Compiled damage before enemy defenses.")
    statCard(1093,337,"CAST",string.format("%.2fs",cadence),C.colors.brassLight,string.format("(%.2f interval + %.2f reset / %d repeats) ÷ %.2f Haste.",fd.interval,fd.reset,c.repeatCount,haste))
    statCard(920,387,"MANA",string.format("%.0f / %.0f",c.mana,fd.reservoir),C.colors.cyan,string.format("Costs %.0f; restores %.0f/sec.",c.mana,fd.charge))
    statCard(1093,387,"HEAT",string.format("%.0f / %.0f",c.strain,fd.strainLimit*stability),C.colors.danger,string.format("Adds %.0f; cools %.0f/sec.",c.strain,fd.cooling*stability))
    love.graphics.setFont(self.game.fonts.normal)
    local hazard=(c.element=="ember" or focus.id=="orrery") and "REACTIVE" or "LOW"
    UI.setColor(hazard=="LOW" and C.colors.green or C.colors.danger); love.graphics.print("HAZARD  "..hazard,920,441)
    if previewing then UI.setColor(C.colors.brassLight); love.graphics.printf("CLICK TO APPLY",1068,441,167,"right") end
    local id,m
    if not previewing then id,m=Formula.masterworkEligibility(c,self.run.principles,self.run.evidence) end
    UI.button("evolve",920,465,155,34,previewing and "PLACE RUNE FIRST" or (id and ("EVOLVE · "..self.run.seals) or "NO EVOLUTION"),not previewing and id~=nil and self.run.seals>0,self.buttons,C.colors.magenta,{title=id and m.name or "MASTERWORK",body=id and "Consumes one Seal. Damage ×1.45; Heat ×0.82." or "Needs Rank-IV Form + Element, matching Principle, field proof, and one Seal.",width=330})
  end
  UI.button("back",1090,465,145,34,self.testOnly and "BACK" or "TEST: "..(self.testOn and "ON" or "OFF"),true,self.buttons,C.colors.brass,{title=self.testOnly and "LEAVE CHAMBER" or "TOGGLE PREVIEW",body=self.testOnly and "Return to the title ledger." or "Pause or resume the safe live formula preview."})
end

function Forge:offerName(offer)
  if offer.kind=="rune" then return Data.runes[offer.id].name elseif offer.kind=="focus" then return Data.foci[offer.id].name else return Data.principles[offer.id].name end
end

function Forge:offerDesc(offer)
  if offer.kind=="rune" then
    local rune=Data.runes[offer.id]
    return string.format("%s RUNE · +%.0f power · +%.0f mana · +%.0f strain",rune.class:upper(),ranked(rune.damage,offer.rank or 1),ranked(rune.mana,offer.rank or 1),ranked(rune.strain,offer.rank or 1))
  elseif offer.kind=="focus" then
    local focus=Data.foci[offer.id]
    return string.format("NEW FOCUS · %d sockets · %.2fs base · %.0f mana",focus.capacity,focus.interval,focus.reservoir)
  else
    return "RUN PRINCIPLE · no socket · Masterwork requirement"
  end
end

function Forge:runeDetail(id,rank)
  local rune=Data.runes[id]
  rank=rank or 1
  local lines={rune.class:upper().."  "..UI.runeClassCode(rune.class).."  ·  "..classRole[rune.class],self:runeStatLine(id,rank),rune.desc}
  if rune.amount then
    lines[#lines+1]=string.format("%.2g %s",ranked(rune.amount,rank),valueLabels[id] or "effect")
  end
  if id=="wide" then lines[#lines+1]=string.format("+%.0f%% AREA",ranked(rune.amount,rank)*25) end
  return table.concat(lines,"\n")
end

function Forge:offerPurchaseText(offer)
  local after=math.floor(self.run.bank-offer.price)
  if offer.kind=="rune" then
    local merge=nil
    for _,entry in ipairs(self.run.inventory) do if entry.id==offer.id and entry.rank==(offer.rank or 1) and entry.rank<4 then merge=entry.rank+1; break end end
    local free=0
    for _,focus in ipairs(self.run.foci) do free=free+math.max(0,Data.foci[focus.id].capacity-#focus.runes) end
    local destination=merge and ("Immediately fuses with the matching satchel copy into Rank "..string.rep("I",merge)..".") or "Adds a Rank-I copy to the Rune satchel; it is not installed automatically."
    return string.format("PURCHASE: %s\nCURRENT FIT: %d open sockets across %d equipped Foci. Install order can change whether a Rune affects the primary cast or a trigger payload.\nBANK AFTER PURCHASE: %d Aether.",destination,free,#self.run.foci,after)
  elseif offer.kind=="focus" then
    local fd=Data.foci[offer.id]
    return string.format("PURCHASE: Adds this as Focus slot %d with an empty %d-socket formula. It starts with %.0f/%.0f mana and casts independently after you install a Form or executable Utility.\nBANK AFTER PURCHASE: %d Aether.",#self.run.foci+1,fd.capacity,fd.reservoir,fd.reservoir,after)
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
    detail=self:runeDetail(offer.id,offer.rank or 1).."\nBUY: "..(merge and ("FUSE TO "..string.rep("I",merge)) or "SATCHEL")
  elseif offer.kind=="focus" then
    local fd=Data.foci[offer.id]
    detail=string.format("%d SOCKETS  ·  %.2fs CAST  ·  %.0f MANA\n%s\nBUY: FOCUS SLOT %d",fd.capacity,fd.interval,fd.reservoir,targetingText[fd.targeting] or fd.targeting,#self.run.foci+1)
  else
    detail="NO SOCKET  ·  RUN-WIDE\nMasterwork requirement: "..Data.principles[offer.id].name.."."
  end
  local reason=offer.reasonDetail or offer.reason or "Base offer pool."
  local weight=offer.weight and string.format(" Draw weight after factors: %.2f.",offer.weight) or ""
  local balance=self.run.bank-offer.price
  local funds=balance>=0 and ("BANK AFTER "..math.floor(balance)) or ("NEED "..math.ceil(-balance).." MORE")
  return detail.."\n"..offer.price.." AETHER  ·  "..funds.."\nWHY: "..reason..weight.."\n"..index.." / CLICK BUY  ·  L LOCK"
end

function Forge:drawShop()
  UI.panel(14,526,1252,180,"SALVAGE MARKET — BUY 1–4 · HOVER = EXACT OUTCOME · L/X LOCK · R REROLL")
  for i,offer in ipairs(self.run.shopOffers) do
    local x=28+(i-1)*236
    UI.setColor(C.colors.panel2); love.graphics.rectangle("fill",x,558,224,126,6,6)
    if offer.kind=="rune" then UI.iconRune(Data.runes[offer.id],x+10,566,38,offer.rank or 1,false)
    elseif offer.kind=="focus" and self.game.assets and self.game.assets:drawFocus(offer.id,x+28,584,38,1,self.testTime*0.10) then
    else UI.setColor(offer.kind=="focus" and Data.foci[offer.id].color or C.colors.magenta); love.graphics.circle("fill",x+28,584,13); love.graphics.circle("line",x+28,584,18) end
    UI.setColor(C.colors.text); love.graphics.printf(self:offerName(offer),x+54,570,154,"left")
    love.graphics.setFont(self.game.fonts.small)
    UI.setColor(C.colors.muted); love.graphics.printf(self:offerDesc(offer),x+12,600,200,"left")
    love.graphics.setFont(self.game.fonts.normal)
    UI.setColor(C.colors.cyan); love.graphics.print(offer.price.." A",x+12,656)
    UI.setColor(C.colors.brassLight); love.graphics.printf(offer.reason or "BASE POOL",x+72,655,137,"right")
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
  if self.messageTime>0 then UI.setColor(C.colors.brassLight); love.graphics.printf(self.message,280,34,610,"center") end
end

return Forge
