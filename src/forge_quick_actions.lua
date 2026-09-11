local D=require("src.data")
local U=require("src.util")
local F=require("src.formula")
local tiers={"I","II","III","IV"}

return function(Forge)
  function Forge:satchelUpgradePlan(index)
    local entry=self.run.inventory[index]
    if not entry or D.runes[entry.id].structural or entry.rank>=4 then return nil end
    local used={[index]=true};local indices={}
    local function donor(rank)
      for i,e in ipairs(self.run.inventory) do
        if not used[i] and e.id==entry.id and e.rank==rank then used[i]=true;indices[#indices+1]=i;return true end
      end
      return rank>1 and donor(rank-1) and donor(rank-1)
    end
    if not donor(entry.rank) then return nil end
    local counts={};for _,i in ipairs(indices) do local rank=self.run.inventory[i].rank;counts[rank]=(counts[rank] or 0)+1 end
    local parts={};for rank=1,3 do if counts[rank] then parts[#parts+1]=counts[rank].." x "..tiers[rank] end end
    return {index=index,indices=indices,from=entry.rank,to=entry.rank+1,ingredients=table.concat(parts," + ")}
  end

  function Forge:upgradeSatchel(index)
    if self.forgeView=="shop" or self.forgeView=="foci" then return false end
    local plan=self:satchelUpgradePlan(index)
    if not plan then self:setMessage("Need matching satchel copies; Tier IV is the maximum.");return false end
    self:pushUndo();local entry=self.run.inventory[index];entry.rank=plan.to
    table.sort(plan.indices,function(a,b) return a>b end)
    local newIndex=index
    for _,i in ipairs(plan.indices) do table.remove(self.run.inventory,i);if i<index then newIndex=newIndex-1 end end
    self.selectedRune=nil;self.satchelInspectIndex=newIndex;self.dragRune=nil;self.previewCompiled=nil;self.previewTarget=nil
    self.padId="inventory:"..newIndex;self.inspectorMode="details";self.lastSatchelMerge=nil
    local position=0
    for i,e in ipairs(self.run.inventory) do if self.runeFilter=="all" or D.runes[e.id].class==self.runeFilter then position=position+1 end;if i==newIndex then break end end
    self.inventoryPage=math.floor(math.max(0,position-1)/24);self.buttons={}
    self:commit();self.game.audio:play("level",1);self:setMessage(D.runes[entry.id].name.." > "..tiers[entry.rank].." / upgraded one copy")
    return true
  end

  function Forge:satchelMergePlan()
    local groups,order={},{}
    for _,e in ipairs(self.run.inventory) do
      if D.runes[e.id] and not D.runes[e.id].structural then
        if not groups[e.id] then groups[e.id]={before={0,0,0,0},after={0,0,0,0}};order[#order+1]=e.id end
        local g=groups[e.id];g.before[e.rank]=g.before[e.rank]+1;g.after[e.rank]=g.after[e.rank]+1
      end
    end
    local changes,merges={},0
    local function describe(counts)
      local parts={};for rank=1,4 do if counts[rank]>0 then parts[#parts+1]=counts[rank].." x "..tiers[rank] end end
      return table.concat(parts," + ")
    end
    for _,id in ipairs(order) do
      local g=groups[id];local count=0
      for rank=1,3 do local pairs=math.floor(g.after[rank]/2);g.after[rank]=g.after[rank]%2;g.after[rank+1]=g.after[rank+1]+pairs;count=count+pairs end
      if count>0 then changes[#changes+1]={id=id,before=describe(g.before),after=describe(g.after)};g.changed=true;merges=merges+count end
    end
    -- Rewrite only changed Rune families at their first occurrence. Preserve
    -- unrelated entries, and never consult equipped or reserve builds.
    local inventory,emitted={},{}
    for _,e in ipairs(self.run.inventory) do
      local g=groups[e.id]
      if not g or not g.changed then inventory[#inventory+1]=U.copy(e)
      elseif not emitted[e.id] then
        emitted[e.id]=true
        for rank=4,1,-1 do for _=1,g.after[rank] do inventory[#inventory+1]={id=e.id,rank=rank} end end
      end
    end
    return {inventory=inventory,changes=changes,merges=merges,before=#self.run.inventory,after=#inventory}
  end

  function Forge:mergeSatchel()
    if self.forgeView=="shop" or self.forgeView=="foci" then return false end
    local plan=self:satchelMergePlan()
    if plan.merges==0 then self:setMessage("No matching satchel pairs to merge.");return false end
    self:pushUndo();self.run.inventory=plan.inventory
    self.selectedRune=nil;self.satchelInspectIndex=nil;self.dragRune=nil;self.previewCompiled=nil;self.previewTarget=nil
    self.inventoryPage=0;self.padId="merge_satchel";self.inspectorMode="merge";self.mergePreviewPage=0
    self.lastSatchelMerge=plan;self.buttons={};self:commit();self.game.audio:play("level",1)
    self:setMessage("Satchel merged / "..plan.before.." > "..plan.after.." copies / Ctrl+Z to undo")
    return true
  end

  -- Build one equivalent matching-tier donor, preferring an exact copy. Lower
  -- tiers can combine recursively; higher tiers and installed Runes are never used.
  function Forge:socketUpgradePlan(slot)
    local focus=self.run.foci[self.selectedFocus];local entry=focus and focus.runes[slot]
    if not entry or D.runes[entry.id].structural then return nil,"Choose an installed Rune." end
    if entry.rank>=4 then return nil,"Already Tier IV." end
    local used={};local indices={}
    local function donor(rank)
      for i,e in ipairs(self.run.inventory) do
        if not used[i] and e.id==entry.id and e.rank==rank then used[i]=true;indices[#indices+1]=i;return true end
      end
      if rank<=1 then return false end
      return donor(rank-1) and donor(rank-1)
    end
    if not donor(entry.rank) then return nil,"Need matching copies worth one Tier "..tiers[entry.rank].." Rune." end
    local counts={};for _,i in ipairs(indices) do local rank=self.run.inventory[i].rank;counts[rank]=(counts[rank] or 0)+1 end
    local ingredients={};for rank=1,entry.rank do if counts[rank] then ingredients[#ingredients+1]=counts[rank].." x "..D.runes[entry.id].name.." "..tiers[rank] end end
    local runes=U.copy(focus.runes);runes[slot].rank=entry.rank+1
    local compiled=F.compileProgram(runes,D.foci[focus.id],self.run.player.stats)
    if focus.masterwork and D.masterworks[focus.masterwork] then compiled.damage=compiled.damage*1.45;compiled.strain=compiled.strain*.82 end
    return {slot=slot,indices=indices,from=entry.rank,to=entry.rank+1,ingredients=table.concat(ingredients," + "),compiled=compiled}
  end

  function Forge:upgradeSocket(slot)
    local plan,reason=self:socketUpgradePlan(slot)
    if not plan then self:setMessage(reason);return false end
    self:pushUndo()
    local focus=self.run.foci[self.selectedFocus];focus.runes[slot].rank=plan.to
    table.sort(plan.indices,function(a,b) return a>b end)
    for _,index in ipairs(plan.indices) do table.remove(self.run.inventory,index) end
    self.selectedSlot=slot;self.selectedRune=nil;self.dragRune=nil
    self.mergeFlash={focus=self.selectedFocus,slot=slot,untilTime=love.timer.getTime()+.7}
    self.combat:refreshFoci();self:commit();self.game.audio:play("level",1)
    self:setMessage("Tier "..tiers[plan.to].." / used "..plan.ingredients)
    return true
  end

  function Forge:quickEquip(index)
    local focus=self.run.foci[self.selectedFocus]
    if not focus or not self.run.inventory[index] then return false end
    local count=0;for _,e in ipairs(focus.runes) do if not D.runes[e.id].structural then count=count+1 end end
    if count>=D.foci[focus.id].capacity or #focus.runes>=48 then self:setMessage("Focus is full. Upgrade an installed Rune or use manual placement.");return false end
    local slot=#focus.runes+1
    self:installRune(index,slot);self.selectedSlot=slot
    -- Keep the player on the next visible satchel item, including after filtering.
    local available={}
    for i,e in ipairs(self.run.inventory) do if self.runeFilter=="all" or D.runes[e.id].class==self.runeFilter then available[#available+1]=i end end
    local nextIndex,position
    for p,i in ipairs(available) do if i>=index then nextIndex=i;position=p;break end end
    if not nextIndex then nextIndex=available[#available];position=#available end
    if nextIndex then self.padId="inventory:"..nextIndex;self.inventoryPage=math.floor((position-1)/24)
    else self.padId=self:socketButtonId(self.selectedFocus,slot);self.socketPage=math.floor((slot-1)/12) end
    return true
  end

  function Forge:focusedForgeItem()
    if self.padActive then local r=self.buttons[self.padId or ""];return r and r.enabled and self.padId or nil end
    local UI=require("src.ui")
    for id,r in pairs(self.buttons) do if r.enabled and (id:match("^inventory:") or id:match("^socket:")) and UI.isHovered(r.x,r.y,r.w,r.h) then return id end end
  end
  function Forge:jumpForgeRegion()
    if self.forgeView=="shop" then return end
    if (self.padId or ""):match("^inventory:") then
      self.padId=self:socketButtonId(self.selectedFocus,self.selectedSlot or 1)
      self.socketPage=math.floor(((self.selectedSlot or 1)-1)/12)
    else
      local first
      for id,r in pairs(self.buttons) do if r.enabled and id:match("^inventory:") then local i=tonumber(id:match("(%d+)$"));if not first or i<first then first=i end end end
      if first then self.padId="inventory:"..first end
    end
    self.padActive=true
  end
end
