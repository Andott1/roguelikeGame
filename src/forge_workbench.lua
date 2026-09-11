local D=require("src.data")
local UI=require("src.ui")
local U=require("src.util")
local F=require("src.formula")
local tiers={"I","II","III","IV"}
local brass={0.66,0.49,0.25,1}
local teal={0.22,0.87,0.78,1}
local ink={0.045,0.065,0.075,1}
local function box(x,y,w,h,color)
  if w>=60 and h>=40 and UI.nineSlice("socket",x,y,w,h,h<=54 and 4 or 9) then return end
  UI.setColor(color);love.graphics.rectangle("fill",x,y,w,h)
end
local function trim(text,width)
  local font=love.graphics.getFont()
  if font:getWidth(text)<=width then return text end
  while #text>0 and font:getWidth(text.."...")>width do text=text:sub(1,-2) end
  return text.."..."
end
local function tier(x,y,rank)
  UI.setColor({0.94,0.78,0.44,1});love.graphics.print("TIER "..(tiers[rank] or "?"),x,y)
  for i=1,4 do box(x+i*10-10,y+17,7,3,i<=rank and brass or {0.17,0.21,0.22,1}) end
end
local function frame(x,y,w,h,title)
  UI.panel(x,y,w,h,title,false)
  if UI.skinAtlas then return end
  for _,px in ipairs({x+4,x+w-12}) do for _,py in ipairs({y+4,y+h-12}) do
    box(px,py,8,8,brass);box(px+2,py+2,3,3,{0.94,0.77,0.43,1})
  end end
end
local function rowsFor(c)
  local rows={}
  local function visit(n,depth,event)
    local names={}
    for _,entry in ipairs(n.entries or {}) do
      local id=type(entry)=="table" and entry.id or entry
      local rank=type(entry)=="table" and entry.rank or 1
      names[#names+1]=D.runes[id].name.." "..tiers[rank]
    end
    rows[#rows+1]={depth=depth,event=event,node=n,title=n.cast and table.concat(names," + ") or (D.runes[n.kind].name.." "..tiers[n.rank or 1])}
    if n.summon then visit(n.summon,depth+1,"HELPER / "..n.casts.." CASTS") end
    for _,h in ipairs(n.cast and n.cast.handlers or {}) do visit(h.child,depth+1,D.runes[h.event].name:upper().." "..tiers[h.rank or 1]) end
    for _,child in ipairs(n.children or {}) do visit(child,depth+1,n.kind=="repeat_cast" and "REPEAT x2" or "BRANCH") end
  end
  for _,n in ipairs(c.program or {}) do visit(n,0,"CAST") end
  return rows
end

return function(Forge)
  Forge.payloadRows=rowsFor
  local offerPurchaseText=Forge.offerPurchaseText
  function Forge:offerPurchaseText(offer)
    if offer.kind=="rune" then
      return "Adds one separate Tier "..tiers[offer.rank or 1].." Rune to your satchel. Drop it onto the same Rune and tier in a socket to upgrade. Satchel copies never merge automatically."
    end
    return offerPurchaseText(self,offer)
  end
  local offerTooltip=Forge.offerTooltip
  function Forge:offerTooltip(offer,index)
    if offer.kind=="rune" then return self:runeDetail(offer.id,offer.rank or 1).."\n"..self:offerPurchaseText(offer) end
    return offerTooltip(self,offer,index)
  end
  local offerName=Forge.offerName
  function Forge:offerName(offer)
    return offerName(self,offer)..(offer.kind=="rune" and (" / "..tiers[offer.rank or 1]) or "")
  end

  function Forge:drawFoci()
    frame(274,60,620,455,"FOCUS WORKBENCH")
    self.previewCompiled=nil;self.previewAction=nil
    local f=self.run.foci[self.selectedFocus];if not f then return end
    local fd=D.foci[f.id]
    love.graphics.setFont(self.game.fonts.small)
    for i,focus in ipairs(self.run.foci) do
      UI.button("focus:"..i,288+(i-1)*97,96,92,28,D.foci[focus.id].name,true,self.buttons,i==self.selectedFocus and teal or nil)
    end
    box(290,137,68,68,ink)
    if self.game.assets then self.game.assets:drawFocus(f.id,324,171,60,1,0) end
    UI.setColor(brass);love.graphics.setFont(self.game.fonts.medium);love.graphics.print(fd.name,370,136)
    love.graphics.setFont(self.game.fonts.small);UI.setColor({0.75,0.82,0.81,1});love.graphics.printf(fd.summary,370,165,325,"left")
    UI.setColor(teal);love.graphics.printf(string.format("%.1f MANA  /  %.1f HEAT",f.compiled.mana,f.compiled.strain),370,187,350,"left")
    local maxSlot=math.min(48,math.max(fd.capacity,#f.runes+1))
    self.socketPage=math.min(self.socketPage or 0,math.floor((maxSlot-1)/12))
    local first=self.socketPage*12+1
    local selected=self.run.inventory[self.selectedRune or (self.dragRune and self.dragRune.index) or 0]
    local selectedIndex=self.selectedRune or (self.dragRune and self.dragRune.index)
    for offset=0,11 do
      local slot=first+offset
      if slot<=maxSlot then
        local x,y=290+(offset%4)*146,216+math.floor(offset/4)*63
        local entry=f.runes[slot];local rune=entry and D.runes[entry.id]
        local matches=selected and entry and selected.id==entry.id and selected.rank==entry.rank and entry.rank<4
        local flash=self.mergeFlash and self.mergeFlash.focus==self.selectedFocus and self.mergeFlash.slot==slot and love.timer.getTime()<self.mergeFlash.untilTime
        if offset%4<3 and slot<maxSlot then box(x+137,y+28,9,2,brass) end
        UI.button(self:socketButtonId(self.selectedFocus,slot),x,y,137,57,"",entry~=nil or slot==#f.runes+1,self.buttons,(matches or flash) and teal or (self.selectedSlot==slot and brass or nil))
        if rune then
          UI.iconRune(rune,x+8,y+8,24,nil,false)
          UI.setColor(UI.runeClassColor(rune.class));love.graphics.print(trim(rune.name,94),x+37,y+7)
          if not rune.structural then tier(x+37,y+26,entry.rank) else UI.setColor(brass);love.graphics.print("GROUP END",x+37,y+28) end
          if not selected then UI.queueTooltip(x,y,137,57,rune.name..(rune.structural and "" or " / TIER "..tiers[entry.rank]),rune.desc.."\nDrop an identical tier here to merge. Right-click removes this Rune.",350) end
        else UI.setColor({0.44,0.53,0.54,1});love.graphics.printf(string.format("%02d  + SOCKET",slot),x,y+22,137,"center") end
        if selected and UI.isHovered(x,y,137,57) and (entry or slot==#f.runes+1) then
          local preview,_,state,merging,maxed=self:previewPlacement(f,slot,selectedIndex)
          self.previewCompiled=preview
          self.previewAction=merging and ("MERGE "..tiers[entry.rank].." > "..tiers[entry.rank+1]) or (maxed and "MAX TIER / NO CHANGE" or (entry and "REPLACE RUNE" or "INSTALL RUNE"))
        end
      end
    end
    UI.button("group_end",290,409,110,28,"END GROUP",true,self.buttons)
    UI.button("move_left",406,409,91,28,"MOVE <",true,self.buttons)
    UI.button("move_right",503,409,91,28,"MOVE >",true,self.buttons)
    UI.button("copy_group",600,409,91,28,"COPY",true,self.buttons)
    UI.button("page_prev",697,409,80,28,"PAGE <",self.socketPage>0,self.buttons)
    UI.button("page_next",783,409,91,28,"PAGE >",first+12<=maxSlot,self.buttons)
    box(290,448,584,54,ink)
    UI.setColor(self.previewAction and teal or brass)
    love.graphics.print(self.previewAction or (selected and "GLOWING SOCKETS CAN MERGE" or "MERGE IN SOCKETS / MATCH RUNE + TIER"),302,456)
    UI.setColor({0.76,0.81,0.81,1})
    local detail="Drop a matching copy into a socket to merge."
    if self.previewCompiled then detail=string.format("Mana %.1f > %.1f   Heat %.1f > %.1f   %s",f.compiled.mana,self.previewCompiled.mana,f.compiled.strain,self.previewCompiled.strain,self.previewCompiled.valid and (self.dragRune and "Release to apply" or "Click to apply") or "INVALID SPELL") end
    love.graphics.printf(detail,302,477,560,"left")
    love.graphics.setFont(self.game.fonts.normal)
  end

  function Forge:drawTestChamber()
    frame(904,60,362,455,"SPELL & PAYLOAD")
    local focus=self.run.foci[self.selectedFocus];if not focus then return end
    local c=self.previewCompiled or focus.compiled
    love.graphics.setFont(self.game.fonts.small)
    UI.setColor(self.previewCompiled and brass or teal);love.graphics.print(self.previewCompiled and "PLACEMENT PREVIEW / NOT APPLIED" or "INSTALLED SPELL",920,100)
    UI.setColor({0.78,0.84,0.84,1});love.graphics.print(string.format("%.1f Mana / %.1f Heat / %d actions",c.mana,c.strain,c.actions or 0),920,120)
    local rows=rowsFor(c);self.payloadPage=math.min(self.payloadPage or 0,math.max(0,math.ceil(#rows/4)-1))
    if not c.valid then UI.setColor({1,0.45,0.3,1});love.graphics.printf(table.concat(c.errors,"\n"),920,153,325,"left") end
    for i=1,4 do
      local row=rows[self.payloadPage*4+i]
      if row and c.valid then
        local x,y=920+math.min(row.depth,3)*12,150+(i-1)*56
        local w=1248-x
        box(x,y,w,51,ink);box(x,y,2,51,row.depth>0 and brass or teal)
        if row.depth>0 then box(x-8,y+10,8,2,brass);box(x-8,y-5,2,16,brass) end
        UI.setColor(row.depth>0 and brass or teal);love.graphics.print(row.event,x+8,y+5)
        UI.setColor({0.92,0.94,0.9,1});love.graphics.print(trim(row.title,w-16),x+8,y+19)
        local n=row.node
        UI.setColor({0.57,0.68,0.70,1});love.graphics.print(string.format("%.1f M / %.1f H total%s",n.mana,n.heat,n.cast and (" / "..string.format("%.1f hit",n.cast.damage)) or ""),x+8,y+31)
        UI.queueTooltip(x,y,w,51,row.event,row.title.."\nCosts include all children. Basic spells are safe unless explicitly Dangerous.",430)
      end
    end
    UI.button("payload_prev",920,381,62,24,"<",self.payloadPage>0,self.buttons)
    UI.setColor(brass);love.graphics.printf("BRANCHES "..(self.payloadPage+1).." / "..math.max(1,math.ceil(#rows/4)),986,386,191,"center")
    UI.button("payload_next",1186,381,62,24,">",(self.payloadPage+1)*4<#rows,self.buttons)
    UI.setColor(teal);love.graphics.printf(self.labDamage and string.format("LAST TEST: %.0f DAMAGE / FOUR TARGETS",self.labDamage) or "TEST THE INSTALLED SPELL ON FOUR TARGETS",920,418,328,"left")
    UI.button("test_cast",920,441,156,30,"TEST SPELL (T)",focus.compiled.valid,self.buttons,teal)
    UI.button("trace_toggle",1084,441,164,30,"CAST TRACE",true,self.buttons,nil,{title="LAST CAST TRACE",body=self.labTrace and table.concat(self.labTrace,"\n") or "Run Test Cast to inspect execution.",width=400})
    if self.showTrace and self.labTrace then UI.queueTooltip(1084,441,164,30,"LAST CAST TRACE",table.concat(self.labTrace,"\n"),400) end
    local eligible=not focus.masterwork and F.masterworkEligibility(focus.compiled,self.run.principles,self.run.evidence)
    UI.button("evolve",920,479,156,25,"MASTERWORK / 1",not not eligible and self.run.seals>0,self.buttons,nil,{title="ONE SEAL",body="Requires eligible Tier IV Runes, a matching Principle and evidence."})
    UI.button("back",1084,479,164,25,"LEAVE LAB",self.testOnly,self.buttons)
    love.graphics.setFont(self.game.fonts.normal)
  end
  local mousepressed=Forge.mousepressed
  function Forge:mousepressed(x,y,button)
    for _,id in ipairs({"payload_prev","payload_next"}) do
      local r=self.buttons[id]
      if r and r.enabled and U.rectContains(r,x,y) then self.payloadPage=math.max(0,(self.payloadPage or 0)+(id=="payload_next" and 1 or -1));return end
    end
    return mousepressed(self,x,y,button)
  end
end
