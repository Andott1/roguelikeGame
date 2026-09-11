local C=require("src.config")
local D=require("src.data")
local F=require("src.formula")
local U=require("src.util")
local UI=require("src.ui")
local tiers={"I","II","III","IV"}
local function text(s,x,y,w,color)
  UI.setColor(color or C.colors.text);love.graphics.printf(s,x,y,w,"left")
end
return function(Forge)
  function Forge:canBuyFocus()
    return #self.run.foci<C.maxFoci or #(self.run.reserveFoci or {})<C.maxReserveFoci
  end
  function Forge:focusSaleValue(f)
    return math.floor((f.purchasePrice or C.focusBasePrice)*C.focusResaleRate)
  end
  function Forge:focusPurchaseDestination()
    if #self.run.foci<C.maxFoci then return "To equipped slot "..(#self.run.foci+1) end
    if self:canBuyFocus() then return "To reserve slot "..(#(self.run.reserveFoci or {})+1) end
    return "Full / sell a Focus first"
  end
  function Forge:finishFocusChange()
    self.selectedFocus=U.clamp(self.selectedFocus,1,#self.run.foci)
    self.selectedRune=nil;self.dragRune=nil;self.selectedSlot=1;self.socketPage=0
    self.storageSelection=nil;self.swapReserve=nil;self.buttons={};self.padId="storage:equipped:"..self.selectedFocus
    self.combat:refreshFoci();self:commit()
  end
  function Forge:swapFocus(reserve,index)
    local list=self.run.reserveFoci;local f=list[reserve]
    if not f or index<1 or index>math.min(C.maxFoci,#self.run.foci+1) then return false end
    self:pushUndo()
    if self.run.foci[index] then list[reserve],self.run.foci[index]=self.run.foci[index],f
    else self.run.foci[index]=table.remove(list,reserve) end
    self.selectedFocus=index;self:finishFocusChange();self:setMessage("Focus equipped. Both builds preserved.");return true
  end
  function Forge:storeFocus(index)
    if not self.run.foci[index] or #self.run.foci<=1 or #self.run.reserveFoci>=C.maxReserveFoci then return false end
    self:pushUndo();self.run.reserveFoci[#self.run.reserveFoci+1]=table.remove(self.run.foci,index)
    self:finishFocusChange();self:setMessage("Focus moved to reserves. Its Runes stay installed.");return true
  end
  function Forge:sellFocus(kind,index)
    local list=kind=="reserve" and self.run.reserveFoci or kind=="equipped" and self.run.foci
    local f=list and list[index]
    if not f or (kind=="equipped" and #list<=1) then self:setMessage("Keep at least one equipped Focus.");return false end
    self:pushUndo();local value=self:focusSaleValue(f)
    for _,e in ipairs(f.runes) do if not D.runes[e.id].structural then self.run.inventory[#self.run.inventory+1]=e end end
    table.remove(list,index);self.run.bank=self.run.bank+value
    self:finishFocusChange();self:setMessage("Sold "..D.foci[f.id].name.." / +"..value.." A / Runes returned. Undo available.");return true
  end
  function Forge:focusSummary(f)
    local c=F.compileProgram(f.runes,D.foci[f.id],self.run.player.stats)
    if f.masterwork and D.masterworks[f.masterwork] then c.damage=c.damage*1.45;c.strain=c.strain*.82 end
    local names={};for _,e in ipairs(f.runes) do names[#names+1]=D.runes[e.id].name..(D.runes[e.id].structural and "" or " "..tiers[e.rank or 1]) end
    return c,table.concat(names," > ")
  end
  function Forge:drawFocusStorage()
    self:uiFont("small")
    text("EQUIPPED / "..#self.run.foci.." OF 6 / cast during combat",24,111,800,C.colors.cyan)
    text("RESERVES / "..#self.run.reserveFoci.." OF 2 / inactive",856,111,400,C.colors.muted)
    text(self.swapReserve and "Choose an equipped Focus to exchange, or an empty slot to equip." or "Select a reserve, then an equipped slot to swap. Builds stay intact.",24,137,1220)
    local function card(kind,index,x,y,w)
      local list=kind=="reserve" and self.run.reserveFoci or self.run.foci;local f=list[index]
      local id="storage:"..kind..":"..index
      local selected=self.storageSelection and self.storageSelection.kind==kind and self.storageSelection.index==index
      local enabled=f~=nil or (kind=="equipped" and self.swapReserve and index==#list+1)
      local hover=self:uiButton(id,x,y,w,108,"",enabled,selected)
      if f then
        self:uiFocus(f,x+8,y+8,42);text(D.foci[f.id].name,x+60,y+12,w-68)
        local c=self:focusSummary(f)
        text(string.format("%.1f Mana / %.1f Heat",c.mana,c.strain),x+60,y+36,w-68,C.colors.muted)
        local visible=w<300 and 6 or 7
        for i=1,math.min(visible,#f.runes) do UI.runeGlyph(D.runes[f.runes[i].id],x+12+(i-1)*31,y+68,24) end
        if #f.runes>visible then text("+"..(#f.runes-visible),x+w-38,y+77,35) end
      else text("Empty "..kind.." slot",x+16,y+43,w-24,C.colors.muted) end
      return hover
    end
    for i=1,6 do card("equipped",i,24+((i-1)%3)*272,177+math.floor((i-1)/3)*126,256) end
    for i=1,2 do card("reserve",i,856,177+(i-1)*126,400) end
    local selection=self.storageSelection
    local f=selection and (selection.kind=="reserve" and self.run.reserveFoci or self.run.foci)[selection.index]
    local function detail(f,x,w,label)
      local c,spell=self:focusSummary(f)
      text(label.." / "..D.foci[f.id].name,x,438,w,C.colors.brassLight)
      text(D.foci[f.id].summary,x,462,w,C.colors.muted)
      -- Bound long programs to three lines; all Runes remain editable in Build.
      local _,lines=love.graphics.getFont():getWrap(spell~="" and spell or "No Runes installed",w)
      local shown={};for i=1,math.min(3,#lines) do shown[i]=lines[i] end
      if #lines>3 then shown[3]=shown[3].." ..." end
      text(table.concat(shown,"\n"),x,505,w)
      text(string.format("%.1f Mana / %.1f Heat / %.1f damage",c.mana,c.strain,c.damage),x,561,w,C.colors.cyan)
    end
    if f then
      detail(f,24,580,selection.kind=="reserve" and "INACTIVE RESERVE" or "EQUIPPED")
      local target=self.padActive and self.padId or nil
      if not self.padActive then for id,r in pairs(self.buttons) do if r.enabled and UI.isHovered(r.x,r.y,r.w,r.h) then target=id;break end end end
      local targetIndex=target and tonumber(target:match("^storage:equipped:(%d+)$"))
      local other=selection.kind=="reserve" and self.run.foci[targetIndex or self.selectedFocus]
      if other then detail(other,656,580,"EXCHANGE WITH") end
      local count=0;for _,e in ipairs(f.runes) do if not D.runes[e.id].structural then count=count+1 end end
      self:uiButton("storage_sell",24,606,354,34,"Sell / "..self:focusSaleValue(f).." A / Returns "..count.." Runes",selection.kind=="reserve" or #self.run.foci>1)
      if selection.kind=="equipped" then
        self:uiButton("storage_store",394,606,218,34,"Move to reserves",#self.run.foci>1 and #self.run.reserveFoci<C.maxReserveFoci)
        self:uiButton("storage_edit",628,606,188,34,"Edit this Focus",true)
      end
    else text("Only equipped Foci cast or grant effects. Swaps are free; sales return socketed Runes.",24,447,1200,C.colors.muted) end
    self:uiButton("undo_ui",1056,606,92,34,"Undo",#self.undo>0)
    self:uiButton("redo_ui",1164,606,92,34,"Redo",#self.redo>0)
  end
  local mouse=Forge.mousepressed
  function Forge:mousepressed(x,y,button)
    self.padActive=false
    for id,r in pairs(self.buttons) do if button==1 and r.enabled and U.rectContains(r,x,y) then
      if id=="foci_ui" then self:setForgeView("foci");return end
      local kind,index=id:match("^storage:(%a+):(%d+)$")
      if kind then
        index=tonumber(index)
        if kind=="equipped" and self.swapReserve then self:swapFocus(self.swapReserve,index)
        else self.storageSelection={kind=kind,index=index};self.swapReserve=kind=="reserve" and index or nil end
        return
      elseif id=="storage_sell" then local s=self.storageSelection;if s then self:sellFocus(s.kind,s.index) end;return
      elseif id=="storage_store" then self:storeFocus(self.storageSelection.index);return
      elseif id=="storage_edit" then self:selectForgeFocus(self.storageSelection.index);self:setForgeView("build");return end
    end end
    return mouse(self,x,y,button)
  end
  local view=Forge.setForgeView
  function Forge:setForgeView(v) self.storageSelection=nil;self.swapReserve=nil;self.selectedRune=nil;return view(self,v) end
  local key=Forge.keypressed
  function Forge:keypressed(k)
    if k=="tab" then self:setForgeView(self.forgeView=="shop" and "foci" or self.forgeView=="foci" and "build" or "shop");return end
    if self.forgeView=="foci" then
      if k=="escape" then self.storageSelection=nil;self.swapReserve=nil;return end
      if k~="left" and k~="right" and k~="up" and k~="down" and k~="return" and k~="space" and k~="z" and k~="y" then return end
    end
    if (k=="delete" or k=="backspace") and self.forgeView~="shop" and self.forgeView~="foci" then
      local slot=tonumber((self:focusedForgeItem() or ""):match("^socket:%d+:(%d+)$")) or self.selectedSlot or 1
      self:removeRune(slot);self.selectedSlot=slot;self.padId=self:socketButtonId(self.selectedFocus,slot);return
    end
    return key(self,k)
  end
  local pad=Forge.gamepadpressed
  function Forge:gamepadpressed(b)
    if self.forgeView=="foci" then
      if b=="b" then self.storageSelection=nil;self.swapReserve=nil;return end
      if b~="a" and not b:match("^dp") then return end
    end
    return pad(self,b)
  end
end
