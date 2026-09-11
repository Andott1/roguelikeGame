local U=require("src.util")
local D=require("src.data")
local UI=require("src.ui")
local Formula=require("src.formula")
return function(Forge)
  function Forge:runeStatLine(id,rank)
    local r=D.runes[id];rank=rank or 1
    return string.format("%.1f damage · %.1f Mana · %.1f Heat",(r.damage or 0)*(1+(rank-1)*0.25),(r.mana or 0)*(1+(rank-1)*0.10),(r.strain or 0)*(1+(rank-1)*0.10))
  end
  function Forge:runeDetail(id,rank)
    return D.runes[id].desc.."\n"..self:runeStatLine(id,rank).."\nDamage and Support strength improve with rank; modifier strength and branch counts stay fixed. The full spell tree determines the total cost."
  end
  function Forge:editBoundary()
    local f=self.run.foci[self.selectedFocus];if not f or #f.runes>=48 then return end
    self:pushUndo();table.insert(f.runes,math.min(#f.runes+1,(self.selectedSlot or #f.runes)+1),{id="end_group",rank=1})
    self.combat:refreshFoci();self:commit()
  end

  function Forge:moveSpell(direction)
    local f=self.run.foci[self.selectedFocus];local slot=self.selectedSlot or 1
    if not f or not f.runes[slot] then return end
    local last=slot
    for _,group in ipairs(f.compiled.groups or {}) do if group.first==slot then last=math.max(last,group.last) end end
    if direction<0 and slot>1 then self:pushUndo();local prior=table.remove(f.runes,slot-1);table.insert(f.runes,last,prior);self.selectedSlot=slot-1
    elseif direction>0 and last<#f.runes then self:pushUndo();local following=table.remove(f.runes,last+1);table.insert(f.runes,slot,following);self.selectedSlot=slot+1
    else return end
    self.combat:refreshFoci();self:commit()
  end

  function Forge:copySpell()
    local f=self.run.foci[self.selectedFocus];local slot=self.selectedSlot or 1
    if not f or not f.runes[slot] then return end
    local last=slot
    for _,g in ipairs(f.compiled.groups or {}) do if g.first==slot then last=math.max(last,g.last) end end
    local copy={};local inventory=U.copy(self.run.inventory);local count=0
    for _,e in ipairs(f.runes) do if not D.runes[e.id].structural then count=count+1 end end
    for i=slot,last do
      local e=f.runes[i];copy[#copy+1]=U.copy(e)
      if not D.runes[e.id].structural then
        count=count+1
        if not self.testOnly then
          local found
          for j,owned in ipairs(inventory) do if owned.id==e.id and owned.rank==e.rank then found=j;break end end
          if not found then self:setMessage("Copy needs matching Runes in your satchel.");return end
          table.remove(inventory,found)
        end
      end
    end
    if count>D.foci[f.id].capacity or #f.runes+#copy>48 then self:setMessage("Not enough sockets for this group.");return end
    self:pushUndo();self.run.inventory=inventory
    for i=#copy,1,-1 do table.insert(f.runes,last+1,copy[i]) end
    self.combat:refreshFoci();self:commit()
  end

  function Forge:runSpellTest()
    local focus=self.run.foci[self.selectedFocus]
    if not focus or not focus.compiled.valid then self:setMessage("Complete the selected spell first.");return end
    local Combat=require("src.combat")
    local run=U.copy(self.run);run.arena="archive";run.practice=true;run.ended=false;run.player.hp=10000;run.player.maxHp=10000;run.pendingInsights=0
    local rng=love.math.getRandomState()
    local labGame={profile=self.game.profile,audio=self.game.audio,endRun=function() run.ended=true end}
    local lab=Combat.new(labGame,run);lab.enemies={};lab.pickups={};lab.materials.cells={};lab.materials.active={}
    for i=1,4 do local e=lab:spawnEnemy("ashling",run.player.x+70+(i-1)*22,run.player.y,false);e.hp=10000;e.maxHp=10000;e.speed=0 end
    lab:castFocus(run.foci[self.selectedFocus],self.selectedFocus,lab.enemies[1])
    for _=1,360 do lab.elapsed=lab.elapsed+1/60;lab:updateSpells(1/60);lab:updateProjectiles(1/60);lab:updateEnemies(1/60) end
    love.math.setRandomState(rng)
    self.labTrace=lab.spellTrace;self.labDamage=lab.stats.damage;self:setMessage(string.format("Test cast: %.0f damage across four targets. No rewards or saves.",lab.stats.damage))
  end

  function Forge:drawFoci()
    UI.panel(274,60,620,455,"SPELL EDITOR",true)
    self.previewCompiled=nil
    for i,f in ipairs(self.run.foci) do UI.button("focus:"..i,288+(i-1)*97,96,92,32,D.foci[f.id].name,true,self.buttons,i==self.selectedFocus and D.foci[f.id].color or nil) end
    local f=self.run.foci[self.selectedFocus];if not f then return end
    local fd=D.foci[f.id]
    love.graphics.setFont(self.game.fonts.small);UI.setColor(D.foci[f.id].color);love.graphics.printf(fd.summary,290,139,575,"left")
    local page=self.socketPage or 0;local first=page*12+1
    local maxSlot=math.min(48,math.max(fd.capacity,#f.runes+1))
    for offset=0,11 do
      local slot=first+offset
      if slot<=maxSlot then
        local x=290+(offset%4)*146;local y=170+math.floor(offset/4)*74
        local e=f.runes[slot];local rune=e and D.runes[e.id]
        local label=rune and rune.name or "+ ADD RUNE"
        UI.button(self:socketButtonId(self.selectedFocus,slot),x,y,137,63,label,e~=nil or slot==#f.runes+1,self.buttons,slot==self.selectedSlot and D.foci[f.id].color or nil,{title=label,body=rune and (rune.desc.."\nSelect to move/copy its group. Right click removes it.") or "Select a satchel Rune, then install here.",width=320})
        if rune then
          UI.setColor(UI.runeClassColor(rune.class));love.graphics.rectangle("fill",x+2,y+2,133,3)
          love.graphics.setFont(self.game.fonts.small);love.graphics.print(string.format("%02d  %s",slot,rune.structural and "GROUP" or UI.runeClassCode(rune.class)),x+9,y+8)
        end
        if self.selectedRune and (e or slot==#f.runes+1) and UI.isHovered(x,y,137,63) then self.previewCompiled=self:previewPlacement(f,slot,self.selectedRune) end
      end
    end
    UI.button("group_end",290,397,110,31,"END GROUP",true,self.buttons)
    UI.button("move_left",406,397,91,31,"MOVE <",true,self.buttons)
    UI.button("move_right",503,397,91,31,"MOVE >",true,self.buttons)
    UI.button("copy_group",600,397,91,31,"COPY",true,self.buttons)
    UI.button("page_prev",697,397,80,31,"PAGE <",page>0,self.buttons)
    UI.button("page_next",783,397,91,31,"PAGE >",first+12<=maxSlot,self.buttons)
    UI.setColor(f.compiled.valid and D.foci[f.id].color or {1,0.3,0.2,1})
    love.graphics.printf(f.compiled.valid and string.format("%.1f Mana · %.1f Heat · %d actions · %.2fs cadence",f.compiled.mana,f.compiled.strain,f.compiled.actions or 0,(fd.interval+fd.reset/f.compiled.repeatCount)/(1+(self.run.player.stats.haste or 0))) or table.concat(f.compiled.errors," "),290,442,580,"left")
    UI.setColor({0.7,0.75,0.75,1});love.graphics.printf("End Group is free. Copy consumes matching satchel Runes. Ctrl+Z/Y undo/redo. Pad: D-pad, A select, X remove, shoulders choose Focus.",290,477,580,"left")
    love.graphics.setFont(self.game.fonts.normal)
  end

  function Forge:drawTestChamber()
    UI.panel(904,60,362,455,"CAST PREVIEW",true)
    local f=self.run.foci[self.selectedFocus];if not f then return end
    local c=self.previewCompiled or f.compiled
    love.graphics.setFont(self.game.fonts.small);UI.setColor({0.8,0.9,0.9,1})
    local tree=c.valid and (c.lines or {}) or c.errors
    local visible={};for i=1,math.min(11,#tree) do visible[#visible+1]=tree[i] end
    if #tree>11 then visible[#visible+1]="... Hover to read the full tree" end
    love.graphics.printf(table.concat(visible,"\n"),920,101,325,"left")
    UI.queueTooltip(920,100,325,205,"FULL SPELL TREE",table.concat(c.lines or c.errors,"\n"),480)
    UI.button("test_cast",920,315,154,32,"TEST CAST (T)",c.valid,self.buttons)
    UI.button("trace_toggle",1084,315,160,32,self.showTrace and "SHOW RULES" or "SHOW TRACE",true,self.buttons)
    UI.setColor({0.7,0.8,0.8,1})
    local text="Whole tree paid up front. Child scopes do not inherit carrier modifiers. End Group closes a child. Basic spells are safe; Dangerous fields can hurt you."
    if self.showTrace and self.labTrace then local rows={};for i=math.max(1,#self.labTrace-7),#self.labTrace do rows[#rows+1]=self.labTrace[i] end;text=table.concat(rows,"\n") end
    love.graphics.printf(text,920,363,325,"left");love.graphics.setFont(self.game.fonts.normal)
    local id=not f.masterwork and Formula.masterworkEligibility(c,self.run.principles,self.run.evidence)
    UI.button("evolve",920,477,154,27,"UPGRADE",id~=nil and self.run.seals>0,self.buttons,nil,{title="MASTERWORK / 1 SEAL",body="Costs one Seal. Requires an eligible Rank-IV spell, matching Principle and evidence. Damage x1.45; Heat x0.82."})
    UI.button("back",1084,477,160,27,"LEAVE LAB",self.testOnly,self.buttons)
  end

  local mousepressed=Forge.mousepressed
  function Forge:mousepressed(x,y,button)
    for _,id in ipairs({"group_end","move_left","move_right","copy_group","page_prev","page_next","test_cast","trace_toggle","inventory_prev","inventory_next","focus_cycle"}) do
      local rect=self.buttons[id]
      if rect and rect.enabled and U.rectContains(rect,x,y) then
        if id=="inventory_prev" then self.inventoryPage=math.max(0,(self.inventoryPage or 0)-1)
        elseif id=="inventory_next" then self.inventoryPage=(self.inventoryPage or 0)+1
        elseif id=="focus_cycle" then
          if self.testOnly then local f=self.run.foci[self.selectedFocus];local _,i=U.contains(D.focusOrder,f.id);f.id=D.focusOrder[(i or 0)%#D.focusOrder+1];self.combat:refreshFoci() end
        elseif id=="group_end" then self:editBoundary() elseif id=="move_left" then self:moveSpell(-1) elseif id=="move_right" then self:moveSpell(1)
        elseif id=="copy_group" then self:copySpell() elseif id=="page_prev" then self.socketPage=math.max(0,(self.socketPage or 0)-1)
        elseif id=="page_next" then self.socketPage=(self.socketPage or 0)+1 elseif id=="test_cast" then self:runSpellTest();self.showTrace=true else self.showTrace=not self.showTrace end
        return
      end
    end
    for id,rect in pairs(self.buttons) do if id:match("^socket:") and U.rectContains(rect,x,y) then self.selectedSlot=tonumber(id:match(":(%d+)$")) end end
    return mousepressed(self,x,y,button)
  end
  local keypressed=Forge.keypressed
  function Forge:keypressed(key) if key=="t" then self:runSpellTest();self.showTrace=true else keypressed(self,key) end end

  function Forge:gamepadpressed(button)
    if button=="b" then self.selectedRune=nil;self.dragRune=nil;if self.testOnly then self.game.state="title" end;return end
    if button=="leftshoulder" then self.selectedFocus=math.max(1,self.selectedFocus-1);return end
    if button=="rightshoulder" then self.selectedFocus=math.min(#self.run.foci,self.selectedFocus+1);return end
    if button=="y" then self:runSpellTest();self.showTrace=true;return end
    local targets={}
    for id,r in pairs(self.buttons) do if r.enabled then targets[#targets+1]={id=id,r=r} end end
    table.sort(targets,function(a,b) if a.r.y==b.r.y then if a.r.x==b.r.x then return a.id<b.id end;return a.r.x<b.r.x end;return a.r.y<b.r.y end)
    if #targets==0 then return end
    self.padIndex=math.min(self.padIndex or 1,#targets)
    if button=="dpdown" or button=="dpright" then self.padIndex=self.padIndex%#targets+1
    elseif button=="dpup" or button=="dpleft" then self.padIndex=(self.padIndex-2)%#targets+1
    elseif button=="a" or button=="x" then local r=targets[self.padIndex].r;self:mousepressed(r.x+r.w/2,r.y+r.h/2,button=="x" and 2 or 1) end
    self.padRect=targets[self.padIndex] and targets[self.padIndex].r
  end
  local draw=Forge.draw
  function Forge:draw()
    draw(self)
    UI.button("inventory_prev",28,432,104,25,"< PREV",(self.inventoryPage or 0)>0,self.buttons)
    UI.button("inventory_next",140,432,104,25,"NEXT >",(self.inventoryFilteredCount or 0)>((self.inventoryPage or 0)+1)*10,self.buttons)
    if self.testOnly then UI.button("focus_cycle",712,133,160,25,"CHANGE FOCUS",true,self.buttons) end
    if self.padRect then UI.setColor({1,0.85,0.3,1});love.graphics.setLineWidth(2);local r=self.padRect;love.graphics.rectangle("line",r.x-2,r.y-2,r.w+4,r.h+4) end
  end
end
