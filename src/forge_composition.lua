-- Native implementation of the approved Forge composition. Transactional editing
-- remains in Forge/spell_editor; this module owns layout and visible navigation.
local D=require("src.data")
local UI=require("src.ui")
local U=require("src.util")
local Formula=require("src.formula")
local P={bg={.045,.075,.09},surface={.085,.13,.15},cell={.06,.10,.12},line={.20,.28,.29},text={.90,.90,.82},muted={.59,.67,.66},gold={.77,.64,.42},teal={.51,.89,.80},purple={.78,.64,.92},danger={1,.43,.28}}
local tiers={"I","II","III","IV"}
local filters={{"all","All"},{"form","Attacks"},{"element","Elements"},{"vector","Modifiers"},{"logic","Logic"},{"utility","Support"}}
local function rect(x,y,w,h,c) UI.setColor(c);love.graphics.rectangle("fill",x,y,w,h) end
local function line(x,y,w,c) rect(x,y,w,1,c or P.line) end
local function outline(x,y,w,h,c) UI.setColor(c);love.graphics.setLineWidth(2);love.graphics.rectangle("line",x,y,w,h) end
local function text(s,x,y,c,w,align) UI.setColor(c or P.text);if w then love.graphics.printf(tostring(s),x,y,w,align or "left") else love.graphics.print(tostring(s),x,y) end end
local function paragraph(s,x,y,w,c)
  local font=love.graphics.getFont();local _,rows=font:getWrap(s,w)
  text(s,x,y,c,w);return y+#rows*font:getHeight()*font:getLineHeight()+8
end
local function number(n) return string.format("%.1f",n or 0):gsub("%.0$","") end
local function tier(entry,x,y) if not D.runes[entry.id].structural then text(tiers[entry.rank or 1],x,y,P.gold) end end
local function glyph(entry,x,y,size) UI.runeGlyph(D.runes[entry.id],x,y,size) end
local function signature(f)
  local s={f.id,tostring(f.masterwork)};for _,e in ipairs(f.runes) do s[#s+1]=e.id..":"..e.rank end
  s[#s+1]=number(f.compiled.mana)..":"..number(f.compiled.damage);return table.concat(s,"|")
end

return function(Forge)
  local update=Forge.update
  function Forge:update(dt)
    update(self,dt)
    local x,y=love.mouse.getPosition()
    if self.lastPointerX and (x~=self.lastPointerX or y~=self.lastPointerY) then self.padActive=false end
    self.lastPointerX,self.lastPointerY=x,y
  end
  function Forge:uiFont(name) love.graphics.setFont(self.game.fonts[name] or self.game.fonts.normal) end
  function Forge:uiButton(id,x,y,w,h,label,enabled,active,plain)
    local r={x=x,y=y,w=w,h=h,enabled=enabled~=false};self.buttons[id]=r
    local hover=(self.padActive and self.padId==id) or (not self.padActive and UI.isHovered(x,y,w,h))
    if not plain then rect(x,y,w,h,active and {.14,.25,.22} or P.surface);line(x,y+h-1,w,active and P.teal or P.line) end
    if hover and r.enabled then outline(x+1,y+1,w-2,h-2,P.teal) end
    text(label,x+4,y+(h-love.graphics.getFont():getHeight())/2,r.enabled and (active and P.teal or P.text) or P.muted,w-8,"center")
    return hover
  end
  function Forge:setForgeView(view)
    self.forgeView=view;self.dragRune=nil;self.previewCompiled=nil;self.previewTarget=nil
    self.padId=nil;self.padRect=nil;self.buttons={}
  end
  function Forge:selectForgeFocus(index)
    self.selectedFocus=U.clamp(index,1,math.max(1,#self.run.foci))
    self.selectedSlot=1;self.socketPage=0;self.payloadPage=0;self.previewTarget=nil
  end
  function Forge:uiFocus(f,x,y,size)
    if self.game.assets then self.game.assets:drawFocus(f.id,x+size/2,y+size/2,size,1,0) end
  end
  function Forge:drawRuneInventory()
    self:uiFont("small");line(192,440,740)
    text("Rune satchel",192,454);local entries={}
    for i,e in ipairs(self.run.inventory) do if self.runeFilter=="all" or D.runes[e.id].class==self.runeFilter then entries[#entries+1]=i end end
    self.inventoryFilteredCount=#entries
    self.inventoryPage=U.clamp(self.inventoryPage or 0,0,math.max(0,math.ceil(#entries/24)-1))
    text(#entries.." copies",354,454,P.muted,130)
    local x=192
    for i,f in ipairs(filters) do
      local w=love.graphics.getFont():getWidth(f[2])+18
      self:uiButton("filter:"..(i-1),x,476,w,24,f[2],true,self.runeFilter==f[1],true);x=x+w+4
    end
    for offset=0,23 do
      local index=entries[self.inventoryPage*24+offset+1]
      if index then
        local e=self.run.inventory[index];local cx,cy=192+(offset%12)*62,506+math.floor(offset/12)*58
        local hover=self:uiButton("inventory:"..index,cx,cy,54,50,"",true,self.selectedRune==index or self.satchelInspectIndex==index)
        glyph(e,cx+10,cy+5,34);tier(e,cx+35,cy+34)
        if hover then self.inspectEntry=e;self.inspectSource="Satchel";self.satchelInspectIndex=index;if self.inspectorMode=="merge" then self.inspectorMode="details" end end
      end
    end
    local upgradeIndex=self.inspectSource=="Satchel" and self.satchelInspectIndex or self.selectedRune or self.satchelInspectIndex
    self.satchelUpgradeIndex=upgradeIndex
    local single=upgradeIndex and self:satchelUpgradePlan(upgradeIndex)
    if self:uiButton("upgrade_satchel",540,449,176,24,"Upgrade one [U]",single~=nil,nil,true) then self.inspectorMode="details" end
    local merge=self:satchelMergePlan()
    if self:uiButton("merge_satchel",724,449,208,24,"Merge all [G]",merge.merges>0,nil,true) then self.inspectorMode="merge" end
    self:uiButton("inventory_prev",192,623,44,25,"<",self.inventoryPage>0,nil,true)
    text((self.inventoryPage+1).." / "..math.max(1,math.ceil(#entries/24)),243,629,P.muted)
    self:uiButton("inventory_next",306,623,44,25,">",(self.inventoryPage+1)*24<#entries,nil,true)
    local entry=self.selectedRune and self.run.inventory[self.selectedRune]
    text(entry and (D.runes[entry.id].name.." "..tiers[entry.rank].." / manual placement") or "Enter/A: equip / Space/X: place",364,628,entry and P.teal or P.muted,420)
    if entry then self:uiButton("sell_selected",796,623,136,25,"Sell / "..self:sellValue(entry).." A",true,nil,true) end
  end
  function Forge:drawFoci()
    self:uiFont("small");text("YOUR FOCI / "..#self.run.foci,24,109,P.muted);rect(167,108,1,537,P.line)
    for i,f in ipairs(self.run.foci) do
      local y=144+(i-1)*68;local active=i==self.selectedFocus
      self:uiButton("focus:"..i,20,y,132,58,"",true,active,true)
      if active then rect(17,y,3,58,P.teal) end
      self:uiFocus(f,24,y+5,46);text(D.foci[f.id].name,77,y+11,active and P.text or P.muted)
      text(D.foci[f.id].capacity.." slots",77,y+31,P.muted)
    end
    text("[Q / E]\nChange Focus",24,603,P.muted)
    local f=self.run.foci[self.selectedFocus];if not f then return end
    local fd=D.foci[f.id];self:uiFocus(f,192,110,80)
    self:uiFont("forgeHeading");text(fd.name,290,113)
    self:uiFont("small");text(fd.summary,290,153,P.muted,630)
    text(fd.role:upper().." / "..fd.capacity.." SOCKETS",290,185,P.gold)
    if self.testOnly then self:uiButton("focus_cycle",770,108,162,26,"Change type",true,nil,true) end
    local maxSlot=math.min(48,math.max(fd.capacity,#f.runes+1));self.socketPage=U.clamp(self.socketPage or 0,0,math.floor((maxSlot-1)/12))
    local first=self.socketPage*12+1;local visible=math.min(12,maxSlot-first+1);local width=math.floor((740-(visible-1)*8)/visible)
    self.previewCompiled=nil;self.previewTarget=nil;self.previewAction=nil
    local inv=self.selectedRune or (self.dragRune and self.dragRune.index);local owned=inv and self.run.inventory[inv]
    local target=owned and self.selectedSlot
    for offset=0,visible-1 do
      local slot=first+offset;local x=192+offset*(width+8);local entry=f.runes[slot]
      local match=owned and entry and owned.id==entry.id and owned.rank==entry.rank and entry.rank<4
      local flash=self.mergeFlash and self.mergeFlash.focus==self.selectedFocus and self.mergeFlash.slot==slot and love.timer.getTime()<self.mergeFlash.untilTime
      text(string.format("%02d",slot),x,267,P.muted,width,"center")
      local hover=self:uiButton(self:socketButtonId(self.selectedFocus,slot),x,287,width,55,"",entry~=nil or slot==#f.runes+1,match or flash or slot==self.selectedSlot)
      if entry then
        glyph(entry,x+(width-36)/2,292,36);tier(entry,x+width-18,327)
        if width<66 then self:uiFont("forgeTiny") end
        text(D.runes[entry.id].name,x,350,entry.id=="end_group" and P.purple or P.text,width,"center")
        self:uiFont("small")
        if hover and not owned then self.inspectEntry=entry;self.inspectSource="Socket "..slot;self.inspectSlot=slot;self.satchelInspectIndex=nil end
      else text("+",x,304,P.muted,width,"center") end
      if hover and owned and (entry or slot==#f.runes+1) then target=slot end
    end
    if target and owned and target<=#f.runes+1 and target>=first and target<first+visible then
      local c,_,_,merge,maxed=self:previewPlacement(f,target,inv)
      self.previewCompiled=c;self.previewTarget=target;self.previewMerge=merge;self.previewMaxed=maxed
      self.previewAction=maxed and "Tier IV / no change" or merge and "Merge into socket "..target or "Place in socket "..target
    end
    local c=self.previewCompiled or f.compiled
    local mana=self.previewCompiled and (number(f.compiled.mana).." > "..number(c.mana)) or number(c.mana)
    local heat=self.previewCompiled and (number(f.compiled.strain).." > "..number(c.strain)) or number(c.strain)
    text(mana.." Mana",192,214,P.teal);text(heat.." Heat",368,214,P.text)
    local cadence=(fd.interval+(fd.reset or 0)/(f.compiled.repeatCount or 1))/(1+(self.run.player.stats.haste or 0))
    text(string.format("%.2fs cadence",cadence),535,214,P.muted)
    text(c.valid and "Valid spell" or "Needs editing",760,214,c.valid and P.teal or P.danger,172,"right")
    local count=0;for _,e in ipairs(f.runes) do if not D.runes[e.id].structural then count=count+1 end end
    text("Spell sequence",192,242);text(count.." / "..fd.capacity.." sockets / left to right >",594,242,P.muted,338,"right")
    if self.previewAction then text(self.previewAction.." / preview, not applied",192,388,P.teal,740)
    else
      local selected=self.selectedSlot or 1;local group
      for _,g in ipairs(f.compiled.groups or {}) do if g.first==selected and (not group or g.last>group.last) then group=g end end
      if group then
        local a=math.max(group.first,first);local b=math.min(group.last,first+visible-1)
        if a<=b then local x=192+(a-first)*(width+8);local w=(b-a+1)*(width+8)-8;line(x,382,w,P.purple);rect(x,376,1,6,P.purple);rect(x+w-1,376,1,6,P.purple) end
        text("Group "..group.first.."-"..group.last.." / follows its parent scope",192,388,P.purple,740)
      else text("Select a socket to inspect, move or copy its group.",192,388,P.muted,740) end
    end
    for _,b in ipairs({{"move_left",192,68,"< Move"},{"move_right",264,68,"Move >"},{"copy_group",342,94,"Copy group"},{"group_end",440,100,"End group"},{"undo_ui",544,66,"Undo"},{"redo_ui",614,66,"Redo"}}) do
      local enabled=b[1]=="undo_ui" and #self.undo>0 or b[1]=="redo_ui" and #self.redo>0 or b[1]~="undo_ui" and b[1]~="redo_ui"
      self:uiButton(b[1],b[2],409,b[3],24,b[4],enabled,nil,true)
    end
    self:uiButton("page_prev",706,409,38,24,"<",self.socketPage>0,nil,true)
    text((self.socketPage+1).."/"..math.ceil(maxSlot/12),754,415,P.muted)
    self:uiButton("page_next",819,409,38,24,">",first+12<=maxSlot,nil,true)
    self:uiButton("remove_ui",863,409,69,24,"Remove",f.runes[self.selectedSlot or 1]~=nil,nil,true)
  end
  function Forge:drawTestChamber()
    local f=self.run.foci[self.selectedFocus];if not f then return end
    rect(956,108,300,538,P.surface);line(956,108,300,P.gold);self:uiFont("small")
    self:uiButton("details_ui",970,123,118,28,"Rune details",true,self.inspectorMode~="payload",true)
    self:uiButton("payload_ui",1094,123,148,28,"Spell preview",true,self.inspectorMode=="payload",true)
    if self.inspectorMode=="merge" then
      local plan=self:satchelMergePlan();local applied=false
      if plan.merges==0 and self.lastSatchelMerge then plan=self.lastSatchelMerge;applied=true end
      text(applied and "LAST SATCHEL MERGE" or "MERGE ALL / PREVIEW",976,176,P.gold)
      paragraph("Entire satchel, all filters. Matching pairs combine up to IV. Installed Runes stay untouched.",976,203,260,P.muted)
      text(plan.before.." > "..plan.after.." copies",976,270,P.teal)
      local pages=math.max(1,math.ceil(#plan.changes/3));self.mergePreviewPage=U.clamp(self.mergePreviewPage or 0,0,pages-1)
      for i=1,3 do local change=plan.changes[self.mergePreviewPage*3+i];if change then
        local y=304+(i-1)*88;text(D.runes[change.id].name,976,y,P.text)
        text(change.before.." >\n"..change.after,976,y+19,P.teal,260)
      end end
      if #plan.changes==0 then text("No matching pairs.",976,304,P.muted) end
      self:uiButton("merge_prev",976,578,44,28,"<",self.mergePreviewPage>0,nil,true)
      text((self.mergePreviewPage+1).." / "..pages,1040,586,P.muted)
      self:uiButton("merge_next",1192,578,44,28,">",self.mergePreviewPage+1<pages,nil,true)
      text("One undo restores every copy.",976,622,P.muted)
      return
    end
    local c=self.previewCompiled or f.compiled
    local satchelIndex=self.satchelUpgradeIndex
    local entry=self.inspectEntry or (satchelIndex and self.run.inventory[satchelIndex]) or f.runes[self.selectedSlot or 1]
    local y=169
    if self.previewCompiled and self.inspectorMode~="payload" then
      self:uiFont("medium");y=paragraph(self.previewMaxed and "Already Tier IV" or self.previewMerge and "Upgrade this Rune" or "Placement preview",976,y,260,self.previewMaxed and P.gold or P.text)
      self:uiFont("small");local e=self.run.inventory[self.selectedRune or (self.dragRune and self.dragRune.index) or 0]
      if e then y=paragraph(D.runes[e.id].name.." "..tiers[e.rank]..(self.previewMerge and (" > "..tiers[e.rank+1]) or ""),976,y+4,260,P.gold) end
      local changes={{"Mana",f.compiled.mana,c.mana},{"Heat",f.compiled.strain,c.strain},{"First hit",f.compiled.damage,c.damage}}
      for _,change in ipairs(changes) do text(change[1],976,y,P.muted);text(number(change[2]).." > "..number(change[3]),1104,y,P.text,132,"right");y=y+28 end
      y=paragraph(self.previewMaxed and "No copy is consumed. Choose a different target." or "Consumes one satchel copy. This merges the installed target. Undo restores both.",976,y+12,260,P.teal)
      self:uiButton("apply_ui",976,484,260,32,self.previewMerge and "Merge into socket" or "Apply placement",not self.previewMaxed)
    elseif self.inspectorMode=="payload" or not c.valid then
      text(self.previewCompiled and "PLACEMENT / NOT APPLIED" or "INSTALLED SPELL",976,y,P.gold);y=y+24
      local rows={}
      if self.showTrace then
        if self.labSignature==signature(f) and self.labTrace then for _,s in ipairs(self.labTrace) do rows[#rows+1]={title=s,event="TRACE"} end
        else rows={{title="Test the current spell to see its execution trace.",event="NO CURRENT TEST"}} end
      elseif not c.valid then for _,s in ipairs(c.errors or {}) do rows[#rows+1]={title=s,event="NEEDS EDITING"} end
      else rows=self.payloadRows(c) end
      -- Variable-height rows are paged without discarding long names or errors.
      local pages={{}};local used=0
      for _,r in ipairs(rows) do
        local width=244-math.min(r.depth or 0,3)*10
        local _,wrap=love.graphics.getFont():getWrap(r.title,width)
        for firstLine=1,math.max(1,#wrap),8 do
          local part=U.copy(r);local slice={}
          for j=firstLine,math.min(#wrap,firstLine+7) do slice[#slice+1]=wrap[j] end
          part.title=table.concat(slice,"\n");part.node=firstLine+7>=#wrap and r.node or nil
          if firstLine>1 then part.event="CONTINUED" end
          local h=28+#slice*love.graphics.getFont():getHeight()+((part.node and 20) or 0)
          if used+h>276 and #pages[#pages]>0 then pages[#pages+1]={};used=0 end
          pages[#pages][#pages[#pages]+1]={row=part,height=h};used=used+h
        end
      end
      self.payloadPage=U.clamp(self.payloadPage or 0,0,#pages-1)
      love.graphics.setScissor(976*self.game.scale+self.game.offsetX,190*self.game.scale+self.game.offsetY,260*self.game.scale,286*self.game.scale)
      for _,item in ipairs(pages[self.payloadPage+1]) do
        local r=item.row;local x=982+math.min(r.depth or 0,3)*10
        rect(x-6,y,1,item.height-6,P.purple);text(r.event,x,y,P.purple,1236-x);local bottom=paragraph(r.title,x,y+17,1236-x,c.valid and P.text or P.danger)
        if r.node then
          local heat=r.node.heat*(f.masterwork and .82 or 1);local damage=r.node.cast and r.node.cast.damage*(f.masterwork and 1.45 or 1)
          text(number(r.node.mana).." M / "..number(heat).." H"..(damage and (" / "..number(damage).." hit") or ""),x,bottom,P.muted,1236-x)
        end
        y=y+item.height
      end
      love.graphics.setScissor()
      self:uiButton("payload_prev",976,484,40,26,"<",self.payloadPage>0,nil,true)
      text((self.payloadPage+1).." / "..#pages,1022,490,P.muted)
      self:uiButton("payload_next",1196,484,40,26,">",self.payloadPage+1<#pages,nil,true)
    elseif entry then
      glyph(entry,976,173,48);self:uiFont("medium")
      y=paragraph(D.runes[entry.id].name..(D.runes[entry.id].structural and "" or " "..tiers[entry.rank]),976,233,260)
      self:uiFont("small");text((self.inspectSource or (satchelIndex and "Satchel" or "Installed")).." / "..D.runes[entry.id].class,976,y,P.gold)
      y=paragraph(D.runes[entry.id].desc,976,y+26,260,P.muted)
      y=paragraph(self:runeStatLine(entry.id,entry.rank),976,y+8,260,P.text)
      if not D.runes[entry.id].structural then
        if self.inspectSource=="Satchel" or (not self.inspectSource and satchelIndex) then
          local plan=satchelIndex and self:satchelUpgradePlan(satchelIndex)
          paragraph(plan and ("Upgrade one "..tiers[plan.from].." > "..tiers[plan.to].."\nUses "..plan.ingredients.." matching copies. Other copies stay separate.") or "No upgrade pair, or already Tier IV.",976,y+8,260,P.teal)
          self:uiButton("upgrade_satchel_detail",976,484,260,32,"Upgrade one [U]",plan~=nil,true)
        else
          local slot=self.inspectSlot or self.selectedSlot or 1
          local plan,reason=self:socketUpgradePlan(slot);self.upgradeSlot=slot
          if plan then
            paragraph("Upgrade "..tiers[plan.from].." > "..tiers[plan.to].."\nUses "..plan.ingredients.."\nMana "..number(f.compiled.mana).." > "..number(plan.compiled.mana).." / Heat "..number(f.compiled.strain).." > "..number(plan.compiled.strain),976,y+6,260,P.teal)
          else paragraph(reason,976,y+6,260,P.muted) end
          self:uiButton("upgrade_ui",976,484,260,32,"Upgrade in place [M / A]",plan~=nil,true)
        end
      end
    else
      self:uiFont("medium");text("Build a spell",976,176);self:uiFont("small")
      paragraph("Choose a Rune below. Install an Attack or Support, then combine effects and logic. Select any socket to inspect it.",976,218,260,P.muted)
    end
    self:uiFont("small");line(976,528,260)
    local last=self.labSignature==signature(f) and self.labDamage
    text(last and ("Last test: "..number(last).." damage") or "Tests use four isolated targets.",976,537,P.muted,260)
    self:uiButton("test_cast",976,559,160,30,"Test spell [T]",f.compiled.valid,true)
    self:uiButton("trace_toggle",1144,559,92,30,"Trace",true,self.showTrace)
    local eligible=not f.masterwork and Formula.masterworkEligibility(f.compiled,self.run.principles,self.run.evidence)
    self:uiButton("evolve",976,607,260,26,f.masterwork and "Masterwork active" or "Masterwork / 1 Seal",not not eligible and self.run.seals>0,nil,true)
  end
  function Forge:drawShop()
    self:uiFont("medium");text("Find your next combination",24,119)
    self:uiFont("small");self:uiButton("reroll",714,112,218,36,"Reroll / "..self:rerollCost().." A [R]",self.run.bank>=self:rerollCost())
    for i,offer in ipairs(self.run.shopOffers) do
      local x=24+(i-1)*232;rect(x,176,216,352,P.surface);line(x,176,216,P.gold)
      local name=offer.kind=="rune" and D.runes[offer.id].name or self:offerName(offer)
      if offer.kind=="rune" then glyph({id=offer.id},x+16,205,52)
      elseif offer.kind=="focus" then self:uiFocus({id=offer.id},x+16,205,52)
      else text("*",x+24,222,P.purple) end
      self:uiButton("lock:"..i,x+137,187,67,26,offer.locked and "Locked" or "Lock",true,offer.locked,true)
      text(offer.kind:upper()..(offer.kind=="rune" and (" / TIER "..tiers[offer.rank or 1]) or ""),x+16,279,P.gold)
      self:uiFont("medium");local y=paragraph(name,x+16,303,184)
      self:uiFont("small");local desc=offer.kind=="rune" and D.runes[offer.id].desc or self:offerDesc(offer)
      paragraph(desc,x+16,math.max(342,y+8),184,P.muted)
      if offer.kind=="focus" then text(self:focusPurchaseDestination(),x+16,450,P.gold,184) end
      self:uiButton("shop:"..i,x+16,477,184,36,offer.price.." Aether ["..i.."]",self.run.bank>=offer.price and (offer.kind~="focus" or self:canBuyFocus()),true)
    end
    line(24,551,908);text("Your Rune satchel",24,571);text(#self.run.inventory.." copies",24,596,P.muted)
    for i=1,math.min(10,#self.run.inventory) do local e=self.run.inventory[i];local x=214+(i-1)*62;rect(x,567,54,50,P.surface);glyph(e,x+10,570,34);tier(e,x+35,602) end
    if #self.run.inventory>10 then text("+"..(#self.run.inventory-10),842,585,P.muted) end
    rect(956,108,300,536,P.surface);line(956,108,300,P.gold);text("CURRENT BUILD",976,133,P.muted)
    local f=self.run.foci[self.selectedFocus]
    if f then
      self:uiFocus(f,976,174,54);self:uiFont("medium");text(D.foci[f.id].name,1044,185);self:uiFont("small")
      for i=1,math.min(4,#f.runes) do local e=f.runes[i];glyph(e,976+(i-1)*60,243,36);tier(e,1009+(i-1)*60,275) end
      local c=f.compiled;text(number(c.mana).." Mana / "..number(c.strain).." Heat",976,311,P.muted)
      text(c.valid and "Valid spell" or "Needs editing",976,337,c.valid and P.teal or P.danger)
    end
    self:uiButton("edit_build_ui",976,380,260,36,"Edit this spell >",true,true)
    line(976,442,260);self:uiFont("medium");text("Merge duplicates",976,462)
    self:uiFont("small");paragraph("Upgrade an installed Rune using satchel copies. Lower tiers combine as needed. No temporary sockets or unequipping.",976,500,260,P.muted)
  end
  function Forge:draw()
    love.graphics.push("all");rect(0,0,1280,720,P.bg);self.buttons={};self.inspectEntry=nil;self.inspectSource=nil;self.inspectSlot=nil;self.upgradeSlot=nil
    self.selectedFocus=U.clamp(self.selectedFocus,1,math.max(1,#self.run.foci));self.selectedSlot=self.selectedSlot or 1
    self:uiFont("forgeHeading");text(self.testOnly and "FORGE LAB" or "THE FORGE",24,19)
    self:uiFont("small");text("CINDERWEAVE",24,55,P.muted)
    self:uiButton("build_ui",236,17,92,66,"Build",true,self.forgeView~="shop" and self.forgeView~="foci",true)
    self:uiButton("shop_ui",340,17,92,66,"Shop",true,self.forgeView=="shop",true)
    rect(self.forgeView=="shop" and 340 or self.forgeView=="foci" and 444 or 236,82,92,3,P.teal)
    self:uiButton("foci_ui",444,17,92,66,"Foci",true,self.forgeView=="foci",true)
    text("SURGE "..self.run.wave,570,39,P.muted)
    text(math.floor(self.run.bank).." AETHER / "..self.run.seals.." SEALS",870,35,P.gold,386,"right");line(24,85,1232,P.gold)
    if self.forgeView=="foci" then self:drawFocusStorage() elseif self.forgeView=="shop" then self:drawShop() else self:drawFoci();self:drawRuneInventory();self:drawTestChamber() end
    self:uiFont("small");line(24,656,1232,P.gold)
    text("Safe workshop",24,683,P.teal)
    text(self.forgeView=="foci" and "[Tab] View / [Esc / B] Cancel swap / [Ctrl+Z] Undo" or self.forgeView=="shop" and "[1-4] Buy / [L] Lock / [R] Reroll" or "[Del / X] Remove / [F] Equip / [M] Upgrade / [Home / R3] Jump",173,683,P.muted)
    self:uiButton(self.testOnly and "back" or "ready",1040,668,216,38,self.testOnly and "Leave lab" or ("Begin surge "..(self.run.wave+1).." >"),true,true)
    if self.messageTime>0 then rect(290,91,642,22,P.bg);text(self.message,296,94,P.gold,630,"center") end
    if self.padActive and self.padId and self.buttons[self.padId] then local r=self.buttons[self.padId];outline(r.x-2,r.y-2,r.w+4,r.h+4,P.gold) end
    if self.dragRune and not self.padActive then
      local entry=self.run.inventory[self.dragRune.index];if entry then local x,y=UI.getPointer();glyph(entry,x-18,y-18,36) end
    end
    love.graphics.pop()
  end
  local oldMouse=Forge.mousepressed
  function Forge:mousepressed(x,y,button)
    self.padActive=false
    for id,r in pairs(self.buttons) do if r.enabled and U.rectContains(r,x,y) then
      if button~=1 and not id:match("^socket:") then return end
      if id=="build_ui" or id=="shop_ui" or id=="edit_build_ui" then if button==1 then self:setForgeView(id=="shop_ui" and "shop" or "build") end;return
      elseif id=="details_ui" or id=="payload_ui" then self.inspectorMode=id=="payload_ui" and "payload" or "details";self.showTrace=false;self.payloadPage=0;return
      elseif id=="apply_ui" then if button==1 and self.previewTarget and self.selectedRune then self:installRune(self.selectedRune,self.previewTarget) end;return
      elseif id=="upgrade_ui" then self:upgradeSocket(self.upgradeSlot or self.selectedSlot or 1);return
      elseif id=="merge_satchel" then self:mergeSatchel();return
      elseif id=="upgrade_satchel" or id=="upgrade_satchel_detail" then self:upgradeSatchel(self.satchelUpgradeIndex);return
      elseif id=="merge_prev" or id=="merge_next" then self.mergePreviewPage=math.max(0,(self.mergePreviewPage or 0)+(id=="merge_next" and 1 or -1));return
      elseif id=="undo_ui" or id=="redo_ui" then if button==1 then local undo=id=="undo_ui";self:restore(table.remove(undo and self.undo or self.redo),undo and self.redo or self.undo) end;return
      elseif id=="remove_ui" then self:removeRune(self.selectedSlot or 1);return
      elseif id=="inventory_prev" or id=="inventory_next" then self.inventoryPage=math.max(0,(self.inventoryPage or 0)+(id=="inventory_next" and 1 or -1));return
      elseif id=="test_cast" then self:runSpellTest();return
      elseif id=="trace_toggle" then self.showTrace=not self.showTrace;self.inspectorMode="payload";self.payloadPage=0;return
      elseif id:match("^focus:") then self:selectForgeFocus(tonumber(id:match("(%d+)$")));return
      elseif id:match("^inventory:") then self.inspectorMode="details"
      elseif id:match("^filter:") then self.inventoryPage=0
      end
    end end
    return oldMouse(self,x,y,button)
  end
  local test=Forge.runSpellTest
  function Forge:runSpellTest() test(self);local f=self.run.foci[self.selectedFocus];if f and f.compiled.valid then self.labSignature=signature(f) end end
  function Forge:navigateForge(direction)
    local targets={};for id,r in pairs(self.buttons) do if r.enabled then targets[#targets+1]={id=id,r=r} end end
    table.sort(targets,function(a,b) if a.r.y~=b.r.y then return a.r.y<b.r.y end;if a.r.x~=b.r.x then return a.r.x<b.r.x end;return a.id<b.id end)
    local current=self.buttons[self.padId or ""];local best,score
    if current then
      local cx,cy=current.x+current.w/2,current.y+current.h/2
      for _,t in ipairs(targets) do
        local dx,dy=t.r.x+t.r.w/2-cx,t.r.y+t.r.h/2-cy
        local primary=(direction=="left" and -dx) or (direction=="right" and dx) or (direction=="up" and -dy) or dy
        local secondary=(direction=="left" or direction=="right") and math.abs(dy) or math.abs(dx)
        if primary>1 then local s=primary+secondary*3;if not score or s<score then best=t;score=s end end
      end
    else best=targets[1] end
    if best then
      self.padId=best.id
      if best.id:match("^inventory:") or best.id:match("^socket:") then self.inspectorMode="details" end
    end;self.padActive=true
  end
  function Forge:activateForge(button)
    local focused=self.buttons[self.padId or ""]
    if not focused or not focused.enabled then return end
    if button==1 and self.forgeView~="shop" then
      local index=(self.padId or ""):match("^inventory:(%d+)$")
      if index then self:quickEquip(tonumber(index));self.padActive=true;return end
      local slot=(self.padId or ""):match("^socket:%d+:(%d+)$")
      if slot and not self.selectedRune then
        slot=tonumber(slot);self.selectedSlot=slot
        local f=self.run.foci[self.selectedFocus]
        if f and f.runes[slot] then self:upgradeSocket(slot) else self:jumpForgeRegion() end
        self.padActive=true;return
      end
    end
    local r=self.buttons[self.padId or ""];if r and r.enabled then self:mousepressed(r.x+r.w/2,r.y+r.h/2,button or 1);self.dragRune=nil;self.padActive=true end
  end
  function Forge:manualForgePlacement()
    local focused=self.buttons[self.padId or ""]
    if not focused or not focused.enabled then return end
    local index=(self.padId or ""):match("^inventory:(%d+)$")
    if index then
      self.selectedRune=tonumber(index);self.dragRune=nil;self.inspectorMode="details";self:jumpForgeRegion()
    else self:activateForge(1) end
  end
  local oldKey=Forge.keypressed
  function Forge:keypressed(key)
    if key=="tab" then self:setForgeView(self.forgeView=="shop" and "build" or "shop")
    elseif key=="left" or key=="right" or key=="up" or key=="down" then self:navigateForge(key)
    elseif key=="return" then self:activateForge(1)
    elseif key=="space" then self:manualForgePlacement()
    elseif key=="home" then self:jumpForgeRegion()
    elseif key=="g" and self.forgeView~="shop" then self:mergeSatchel()
    elseif key=="u" and self.forgeView~="shop" then local index=tonumber((self:focusedForgeItem() or ""):match("^inventory:(%d+)$")) or self.selectedRune or self.satchelInspectIndex;self:upgradeSatchel(index)
    elseif key=="f" and self.forgeView~="shop" then local index=(self:focusedForgeItem() or ""):match("^inventory:(%d+)$");if index then self:quickEquip(tonumber(index)) end
    elseif key=="m" and self.forgeView~="shop" then local slot=(self:focusedForgeItem() or ""):match("^socket:%d+:(%d+)$");self:upgradeSocket(tonumber(slot) or self.selectedSlot or 1)
    elseif key=="q" or key=="e" then self:selectForgeFocus(self.selectedFocus+(key=="e" and 1 or -1))
    elseif key=="escape" then if self.selectedRune or self.dragRune then self.selectedRune=nil;self.dragRune=nil elseif self.testOnly then self.game.state="title" else self:setForgeView("build") end
    elseif key=="l" and self.forgeView=="shop" then
      for i=1,4 do local r=self.buttons["shop:"..i];local lock=self.buttons["lock:"..i];if (self.padActive and (self.padId=="shop:"..i or self.padId=="lock:"..i)) or (not self.padActive and r and UI.isHovered(r.x,r.y-301,r.w,337)) then self:toggleLock(i);break end end
    elseif (key>="1" and key<="4") or key=="r" then if self.forgeView=="shop" then oldKey(self,key) end
    elseif key=="t" then self:runSpellTest()
    else oldKey(self,key) end
  end
  function Forge:gamepadpressed(button)
    local dirs={dpleft="left",dpright="right",dpup="up",dpdown="down"}
    if dirs[button] then self:navigateForge(dirs[button])
    elseif button=="a" then self:activateForge(1)
    elseif button=="x" and self.padId and self.padId:match("^inventory:") then self:manualForgePlacement()
    elseif button=="x" and self.padId and self.padId:match("^socket:") then self:activateForge(2)
    elseif button=="rightstick" then self:jumpForgeRegion()
    elseif button=="b" then if self.selectedRune then self.selectedRune=nil;self.dragRune=nil else self:setForgeView("build") end
    elseif button=="y" then self:runSpellTest()
    elseif button=="leftshoulder" or button=="rightshoulder" then self:selectForgeFocus(self.selectedFocus+(button=="rightshoulder" and 1 or -1)) end
  end
end
