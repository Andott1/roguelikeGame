-- Run setup uses an exclusive popup input layer: background controls never
-- receive the click or confirmation key that selects/dismisses a dropdown.
local D=require("src.data")
local UI=require("src.ui")
local U=require("src.util")
local P={bg={.045,.075,.09},panel={.085,.13,.15},line={.20,.28,.29},text={.9,.9,.82},muted={.59,.67,.66},gold={.77,.64,.42},teal={.51,.89,.80}}
local modes={"standard","daily","endless","custom"}
local modeHelp={standard="The normal twelve-Surge arena run.",daily="Seeds the run using today's date. Your selected Weaver and run settings still apply.",endless="After Surge 12, continues by repeating Surges 10-12.",custom="Uses your selected arena settings. Currently follows the standard twelve-Surge rules."}
local names={arena="Arena",contract="Contract",blueprint="Blueprint",mode="Mode"}
local function rect(x,y,w,h,c) UI.setColor(c);love.graphics.rectangle("fill",x,y,w,h) end
local function text(s,x,y,c,w,align) UI.setColor(c or P.text);if w then love.graphics.printf(s,x,y,w,align or "left") else love.graphics.print(s,x,y) end end
local function outline(x,y,w,h,c) UI.setColor(c);love.graphics.setLineWidth(2);love.graphics.rectangle("line",x,y,w,h) end
local function para(s,x,y,w,c) local _,lines=love.graphics.getFont():getWrap(s,w);text(s,x,y,c,w);return y+#lines*love.graphics.getFont():getHeight()+10 end

return function(Game)
  function Game:setupOptions(kind)
    local result={}
    if kind=="arena" then for i,id in ipairs(D.arenaOrder) do local a=D.arenas[id];result[#result+1]={value=i,name=a.name,desc=a.desc.."\n"..(a.runtimeDesc or "")} end
    elseif kind=="contract" then for i,c in ipairs(D.contracts) do result[#result+1]={value=i,name=c.name,desc=c.desc} end
    elseif kind=="blueprint" then for _,id in ipairs(D.runeOrder) do local r=D.runes[id];result[#result+1]={value=id,name=r.name,desc=r.desc.."\nBlueprint: this Rune is weighted more often in the shop. It is not added to your starting spell."} end
    elseif kind=="mode" then for _,id in ipairs(modes) do result[#result+1]={value=id,name=id:sub(1,1):upper()..id:sub(2),desc=modeHelp[id]} end end
    return result
  end
  function Game:openSetupMenu(kind)
    if self.setup.dropdown==kind then self:closeSetupMenu();return end
    local options=self:setupOptions(kind);if #options==0 then return end
    self.setup.dropdown=kind;self.setup.menuIndex=1
    for i,o in ipairs(options) do if o.value==self.setup[kind] then self.setup.menuIndex=i end end
    self.setup.menuPage=math.floor((self.setup.menuIndex-1)/6);self.setupPopupTargets={};self.setupTooltip=nil
  end
  function Game:closeSetupMenu()
    self.setup.dropdown=nil;self.setupPopupTargets={};self.setupTooltip=nil
    self.buttons={}
  end
  function Game:chooseSetupOption(index)
    local kind=self.setup.dropdown;local option=self:setupOptions(kind)[index]
    if not option then return end
    self.setup[kind]=option.value;self:closeSetupMenu();self.audio:play("select",1)
  end
  function Game:setupMenuStep(delta)
    local options=self:setupOptions(self.setup.dropdown);if #options==0 then return end
    self.setup.menuIndex=U.clamp((self.setup.menuIndex or 1)+delta,1,#options)
    self.setup.menuPage=math.floor((self.setup.menuIndex-1)/6);self.setupKeyboard=true;self.setupPopupTargets={}
  end
  function Game:setupAction(id)
    local kind=id:match("^(%a+)_dropdown$")
    if kind then self:openSetupMenu(kind)
    elseif id:match("^weaver%d+$") then self.setup.weaver=tonumber(id:match("%d+"))
    elseif id=="temper_down" then self.setup.temper=math.max(0,self.setup.temper-1)
    elseif id=="temper_up" then self.setup.temper=math.min(5,self.setup.temper+1)
    elseif id=="back" then self:closeSetupMenu();self.state="title"
    elseif id=="start" then self:closeSetupMenu();self:newRun() end
  end
  function Game:setupButton(id,x,y,w,h,label,enabled,selected,tip,plain)
    local available=enabled~=false;local r={x=x,y=y,w=w,h=h,enabled=available}
    self.buttons[id]=r;self.setupOrder[#self.setupOrder+1]=id
    local hovered=not self.setup.dropdown and ((self.setupKeyboard and self.setupFocus==id) or (not self.setupKeyboard and UI.isHovered(x,y,w,h)))
    if not plain then rect(x,y,w,h,selected and {.13,.24,.21} or P.panel);rect(x,y+h-1,w,1,selected and P.teal or P.line) end
    if hovered and available then outline(x+1,y+1,w-2,h-2,P.teal) end
    text(label,x+12,y+(h-love.graphics.getFont():getHeight())/2,available and (selected and P.teal or P.text) or P.muted,w-24)
    if hovered and tip then self.setupTooltip={title=tip.title or label,body=tip.body,x=x,y=y,w=w,h=h} end
    return hovered
  end
  function Game:drawSetupTooltip()
    local tip=self.setupTooltip;if not tip then return end
    love.graphics.setFont(self.fonts.small)
    local w=340;local _,lines=love.graphics.getFont():getWrap(tip.body,w-32)
    local _,titleLines=self.fonts.medium:getWrap(tip.title,w-32)
    local titleH=#titleLines*self.fonts.medium:getHeight()
    local h=40+titleH+#lines*love.graphics.getFont():getHeight()
    local x=tip.x>=640 and tip.x-w-16 or tip.x+tip.w+16
    if x+w>1256 then x=1256-w end;x=math.max(24,x)
    local y=U.clamp(tip.y,94,644-h)
    rect(x+4,y+4,w,h,{0,0,0,.7});rect(x,y,w,h,{.09,.16,.18});rect(x,y,w,2,P.teal)
    love.graphics.setFont(self.fonts.medium);text(tip.title,x+16,y+14,P.text,w-32)
    love.graphics.setFont(self.fonts.small);text(tip.body,x+16,y+22+titleH,P.muted,w-32)
    self.setupTooltipRect={x=x,y=y,w=w,h=h}
  end
  function Game:drawSetupPopup()
    local kind=self.setup.dropdown;if not kind then return end
    self.setupTooltip=nil;UI.pendingTooltip=nil;self.setupPopupTargets={}
    local options=self:setupOptions(kind);local page=U.clamp(self.setup.menuPage or 0,0,math.max(0,math.ceil(#options/6)-1));self.setup.menuPage=page
    local trigger=self.buttons[kind.."_dropdown"];if not trigger then self:closeSetupMenu();return end
    local first=page*6+1;local count=math.min(6,#options-first+1);local h=48+count*38+36
    local x,w=trigger.x,trigger.w;local y=trigger.y+trigger.h+6
    if y+h>644 then y=math.max(94,trigger.y-h-6) end
    self.setupPopupRect={x=x,y=y,w=w,h=h}
    rect(0,86,1280,570,{0,0,0,.35});rect(x+4,y+4,w,h,{0,0,0,.75});rect(x,y,w,h,{.095,.16,.18});rect(x,y,w,2,P.gold)
    love.graphics.setFont(self.fonts.small);text("CHOOSE "..names[kind]:upper(),x+16,y+16,P.gold)
    for offset=0,count-1 do
      local index=first+offset;local o=options[index];local cy=y+40+offset*38
      local r={x=x+8,y=cy,w=w-16,h=36,enabled=true,index=index};self.setupPopupTargets[#self.setupPopupTargets+1]=r
      local hover=self.setupKeyboard and self.setup.menuIndex==index or not self.setupKeyboard and UI.isHovered(r.x,r.y,r.w,r.h)
      if hover then rect(r.x,r.y,r.w,r.h,{.15,.29,.26});outline(r.x,r.y,r.w,r.h,P.teal) end
      text(o.value==self.setup[kind] and "*" or " ",r.x+10,r.y+10,P.teal)
      text(o.name,r.x+34,r.y+10,hover and P.teal or P.text,r.w-48)
      if hover then self.setupTooltip={title=o.name,body=o.desc,x=x,y=cy,w=w,h=36} end
    end
    local bottom=y+h-32
    local prev={x=x+8,y=bottom,w=64,h=26,enabled=page>0,delta=-6};local nextPage={x=x+w-72,y=bottom,w=64,h=26,enabled=(page+1)*6<#options,delta=6}
    self.setupPopupTargets[#self.setupPopupTargets+1]=prev;self.setupPopupTargets[#self.setupPopupTargets+1]=nextPage
    text("< Prev",prev.x+7,prev.y+6,prev.enabled and P.text or P.muted)
    text("Next >",nextPage.x+7,nextPage.y+6,nextPage.enabled and P.text or P.muted)
    text((page+1).." / "..math.max(1,math.ceil(#options/6)),x+92,bottom+6,P.muted,w-184,"center")
  end
  function Game:drawSetup()
    love.graphics.push("all");rect(0,0,1280,720,P.bg);self.buttons={};self.setupOrder={};self.setupTooltip=nil;self.setupTooltipRect=nil
    love.graphics.setFont(self.fonts.forgeHeading or self.fonts.medium);text("PREPARE THE CRUCIBLE",24,21)
    love.graphics.setFont(self.fonts.small);text("Choose your Weaver. Shape your run.",24,59,P.muted);text("CINDERWEAVE",1070,42,P.gold,186,"right");rect(24,85,1232,1,P.gold)
    text("01 / CHOOSE A WEAVER",24,101,P.muted)
    for i,id in ipairs(D.weaverOrder) do
      local w=D.weavers[id];local x=24+(i-1)*155;local selected=self.setup.weaver==i
      self:setupButton("weaver"..i,x,125,142,214,"",true,selected,{title=w.name.." / "..w.title,body=w.desc})
      if self.assets and self.assets.drawWeaverAligned then self.assets:drawWeaverAligned(id,x+71,282,142,1,false,1,1,0) end
      rect(x,280,142,59,selected and {.13,.24,.21} or P.panel)
      text(w.name,x+6,290,selected and P.teal or P.text,130,"center")
      text(w.title,x+6,314,P.muted,130,"center")
      if selected then rect(x,337,142,3,P.teal) end
    end
    local selected=D.weavers[D.weaverOrder[self.setup.weaver]]
    love.graphics.setFont(self.fonts.medium);text(selected.name.." / "..selected.title,24,365,P.text,308)
    love.graphics.setFont(self.fonts.small);para(selected.desc,24,421,300,P.muted)
    text("STARTING SPELL",24,514,P.gold)
    local focus=D.foci[selected.focus]
    if self.assets then self.assets:drawFocus(selected.focus,48,560,44,1,0) end
    text(focus.name,82,543);local kit={};for _,id in ipairs(selected.runes) do kit[#kit+1]=D.runes[id].name end
    para(table.concat(kit," > "),82,567,244,P.muted)
    rect(338,365,1,272,P.line);text("02 / CONFIGURE YOUR RUN",366,369,P.muted)
    local fields={{"arena",366,422,430},{"blueprint",824,422,432},{"contract",366,504,430},{"mode",366,586,430}}
    for _,f in ipairs(fields) do
      local kind,x,y,w=f[1],f[2],f[3],f[4];local option
      for _,o in ipairs(self:setupOptions(kind)) do if o.value==self.setup[kind] then option=o;break end end
      text(names[kind]:upper(),x,y-21,P.gold)
      self:setupButton(kind.."_dropdown",x,y,w,44,(option and option.name or "Select").."    v",true,self.setup.dropdown==kind,{title=names[kind],body=option and option.desc or "Choose an option."})
    end
    text("TEMPER",824,483,P.gold);rect(824,504,432,44,P.panel)
    self:setupButton("temper_down",824,504,52,44,"-",self.setup.temper>0,false,{title="Lower Temper",body="Reduce enemy difficulty. Minimum Temper is 0."})
    text(tostring(self.setup.temper).." / 5",903,518,P.text,272,"center")
    self:setupButton("temper_up",1204,504,52,44,"+",self.setup.temper<5,false,{title="Raise Temper",body="Increase enemy difficulty and the Ember Thread reward. Maximum Temper is 5."})
    para("Hover an option to read its effect. Your starting spell comes from your Weaver.",824,573,422,P.muted)
    rect(24,656,1232,1,P.gold)
    self:setupButton("back",24,670,132,36,"< Back",true,false,{title="Return to title",body="Leave setup without starting a run."},true)
    text("[Tab] Focus / [Enter] Select / [Esc] Back",190,682,P.muted)
    self:setupButton("start",1032,668,224,40,"Enter surge 1 >",true,true,{title="Begin your run",body="Start with "..selected.name.." in "..D.arenas[D.arenaOrder[self.setup.arena]].name.." at Temper "..self.setup.temper.."."})
    if self.setup.dropdown then self:drawSetupPopup() end
    self:drawSetupTooltip();love.graphics.pop()
  end
  local mousepressed=Game.mousepressed
  function Game:mousepressed(x,y,button)
    if self.state~="setup" then return mousepressed(self,x,y,button) end
    x,y=self:toVirtual(x,y);self.setupKeyboard=false
    if self.setup.dropdown then
      if button==1 then
        for _,r in ipairs(self.setupPopupTargets or {}) do if U.rectContains(r,x,y) then
          if r.enabled then if r.index then self:chooseSetupOption(r.index) else
            local count=#self:setupOptions(self.setup.dropdown);self.setup.menuPage=U.clamp((self.setup.menuPage or 0)+(r.delta>0 and 1 or -1),0,math.ceil(count/6)-1)
            self.setup.menuIndex=self.setup.menuPage*6+1;self.setupPopupTargets={}
          end end
          return
        end end
        if self.setupPopupRect and U.rectContains(self.setupPopupRect,x,y) then return end
      end
      self:closeSetupMenu();return
    end
    if button~=1 then return end
    for _,id in ipairs(self.setupOrder or {}) do local r=self.buttons[id];if r and r.enabled and U.rectContains(r,x,y) then self.setupFocus=id;self:setupAction(id);return end end
  end
  function Game:moveSetupFocus(delta)
    local available={};for _,id in ipairs(self.setupOrder or {}) do if self.buttons[id] and self.buttons[id].enabled then available[#available+1]=id end end
    if #available==0 then return end
    local index=delta>0 and 0 or 1;for i,id in ipairs(available) do if id==self.setupFocus then index=i end end
    self.setupFocus=available[(index-1+delta)%#available+1];self.setupKeyboard=true
  end
  local keypressed=Game.keypressed
  function Game:keypressed(key,...)
    if self.state~="setup" then return keypressed(self,key,...) end
    if self.setup.dropdown then
      if key=="escape" then self:closeSetupMenu()
      elseif key=="down" then self:setupMenuStep(1) elseif key=="up" then self:setupMenuStep(-1)
      elseif key=="pagedown" or key=="right" then self:setupMenuStep(6) elseif key=="pageup" or key=="left" then self:setupMenuStep(-6)
      elseif key=="home" then self:setupMenuStep(-100) elseif key=="end" then self:setupMenuStep(100)
      elseif key=="return" or key=="space" then self:chooseSetupOption(self.setup.menuIndex or 1) end
      return
    end
    if key=="tab" then self:moveSetupFocus(love.keyboard.isDown("lshift","rshift") and -1 or 1)
    elseif key=="down" then self:moveSetupFocus(1) elseif key=="up" then self:moveSetupFocus(-1)
    elseif key=="left" or key=="right" then self.setup.weaver=(self.setup.weaver-1+(key=="right" and 1 or -1))%#D.weaverOrder+1;self.setupFocus="weaver"..self.setup.weaver;self.setupKeyboard=true
    elseif key=="return" or key=="space" then local r=self.buttons[self.setupFocus or ""];if r and r.enabled then self:setupAction(self.setupFocus) end
    elseif key=="escape" then self:setupAction("back") elseif key=="f1" then keypressed(self,key,...) end
  end
  local gamepadpressed=Game.gamepadpressed
  function Game:gamepadpressed(joystick,button)
    if self.state~="setup" then return gamepadpressed(self,joystick,button) end
    local keys={a="return",b="escape",dpup="up",dpdown="down",dpleft="left",dpright="right"}
    if keys[button] then self:keypressed(keys[button]) end
  end
  local wheelmoved=Game.wheelmoved
  function Game:wheelmoved(x,y)
    if self.state=="setup" and self.setup.dropdown then if y~=0 then self:setupMenuStep(y>0 and -1 or 1) end;return end
    return wheelmoved(self,x,y)
  end
  local update=Game.update
  function Game:update(dt)
    if self.state=="setup" then local x,y=love.mouse.getPosition();if self.setupPointerX and (x~=self.setupPointerX or y~=self.setupPointerY) then self.setupKeyboard=false end;self.setupPointerX,self.setupPointerY=x,y end
    return update(self,dt)
  end
end
