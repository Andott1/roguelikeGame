local C = require("src.config")
local U = require("src.util")

local UI = {}
local NineSlice=require("src.ui_nine_slice")
local forgeGlyphs=require("src.forge_glyphs")
local RuneIcons=require("src.rune_icons")

local runeClassColors = {
  form=C.colors.brassLight,
  element=C.colors.cyan,
  vector=C.colors.teal,
  logic=C.colors.magenta,
  utility=C.colors.green,
}

-- Internal class names stay stable for saves; these are the player-facing jobs.
local runeClassCodes = {form="A",element="E",vector="M",logic="T",utility="S"}

UI.pointerX,UI.pointerY=0,0
UI.pendingTooltip=nil
UI.skinTexture=nil
UI.skinQuads={}

function UI.setSkin(texture)
  UI.skinTexture=texture
  UI.skinQuads={}
  UI.skinAtlas=NineSlice.load("game_assets/ui/forge-nine-slice-v1.png")
end

function UI.beginFrame(x,y)
  UI.pointerX,UI.pointerY=x or 0,y or 0
  UI.pendingTooltip=nil
end

function UI.getPointer()
  return UI.pointerX,UI.pointerY
end

function UI.isHovered(x,y,w,h)
  return UI.pointerX>=x and UI.pointerY>=y and UI.pointerX<=x+w and UI.pointerY<=y+h
end

function UI.queueTooltip(x,y,w,h,title,body,width)
  if UI.isHovered(x,y,w,h) then
    UI.pendingTooltip={title=title or "",body=body or "",width=width or 280}
    return true
  end
  return false
end

function UI.setColor(color, alpha)
  love.graphics.setColor(color[1], color[2], color[3], (color[4] or 1) * (alpha or 1))
end

-- Opaque, grid-aligned surfaces keep spell information clear of world texture.
local function texturedRect() return false end
local function rect(x,y,w,h,color)
  UI.setColor(color);love.graphics.rectangle("fill",math.floor(x),math.floor(y),math.floor(w),math.floor(h))
end
local function frame(x,y,w,h,color)
  rect(x,y,w,2,color);rect(x,y+h-2,w,2,color)
  rect(x,y,2,h,color);rect(x+w-2,y,2,h,color)
end

function UI.nineSlice(style,x,y,w,h,border,alpha)
  return NineSlice.draw(UI.skinAtlas,style,x,y,w,h,border,alpha)
end

function UI.panel(x,y,w,h,title,active)
  rect(x+4,y+4,w,h,{0.015,0.02,0.025,0.85})
  if not UI.nineSlice("panel",x,y,w,h,18) then
  rect(x,y,w,h,{0.055,0.075,0.085,1})
  frame(x,y,w,h,active and {0.19,0.43,0.43,1} or {0.23,0.29,0.31,1})
  rect(x+2,y+2,w-4,2,{0.32,0.38,0.39,0.4})
  end
  if title then
    if not UI.skinAtlas then rect(x+2,y+4,w-4,28,{0.08,0.12,0.14,1}) end
    rect(x+10,y+11,3,12,active and C.colors.teal or C.colors.brassLight)
    UI.setColor(C.colors.text);love.graphics.print(title,x+20,y+8)
  end
end

function UI.button(id,x,y,w,h,label,enabled,registry,accent,tooltip)
  local hovered=UI.isHovered(x,y,w,h);local available=enabled~=false
  local color=accent or {0.34,0.43,0.45,1}
  rect(x+2,y+3,w,h,{0.015,0.02,0.025,0.8})
  local inset=id:match("^socket:") or id:match("^inventory:")
  local style=(available and (hovered or accent) and inset) and "selected" or (inset and "socket" or "button")
  if not UI.nineSlice(style,x,y,w,h,inset and 10 or 8,available and 1 or 0.45) then
  rect(x,y,w,h,available and (hovered and {0.14,0.23,0.25,1} or {0.09,0.13,0.15,1}) or {0.055,0.07,0.08,1})
  frame(x,y,w,h,available and color or {0.15,0.19,0.20,1})
  end
  if available and (hovered or accent) then rect(x+4,y+4,3,h-8,color) end
  local padding=w<45 and 3 or 8
  local font=love.graphics.getFont();local _,lines=font:getWrap(label,w-padding*2)
  UI.setColor(C.colors.text,available and 1 or 0.42)
  love.graphics.printf(label,x+padding,math.floor(y+(h-#lines*font:getHeight())/2),w-padding*2,"center")
  if registry then registry[id]={x=x,y=y,w=w,h=h,enabled=available} end
  if hovered and tooltip then
    if type(tooltip)=="table" then UI.queueTooltip(x,y,w,h,tooltip.title,tooltip.body,tooltip.width)
    else UI.queueTooltip(x,y,w,h,label,tooltip) end
  end
  return hovered
end

function UI.bar(x,y,w,h,value,maxValue,color,back)
  rect(x-2,y-2,w+4,h+4,{0.01,0.02,0.025,1})
  rect(x,y,w,h,back or {0.12,0.17,0.18,1})
  local ratio=maxValue>0 and U.clamp(value/maxValue,0,1) or 0
  local fill=math.floor((w-4)*ratio)
  if fill>0 then rect(x+2,y+2,fill,h-4,color);rect(x+2,y+2,fill,2,{1,1,1,0.18}) end
end

function UI.wrap(text, x, y, width, color, align)
  UI.setColor(color or C.colors.text)
  love.graphics.printf(text, x, y, width, align or "left")
end

function UI.runeClassColor(class)
  return runeClassColors[class] or C.colors.text
end

function UI.runeClassCode(class)
  return runeClassCodes[class] or "?"
end

function UI.runeClassChip(x,y,w,h,class,label,active)
  local color=UI.runeClassColor(class)
  UI.setColor(active and color or C.colors.panel2,active and 0.30 or 1)
  love.graphics.rectangle("fill",x,y,w,h)
  texturedRect(x+1,y+1,w-2,h-2,active and 0.34 or 0.20,active and color or {0.7,0.72,0.70,1})
  UI.setColor(color,active and 1 or 0.72)
  love.graphics.setLineWidth(active and 2 or 1)
  love.graphics.rectangle("line",x,y,w,h)
  UI.setColor(C.colors.text,active and 1 or 0.82)
  love.graphics.printf(label or UI.runeClassCode(class),x,y+(h-love.graphics.getFont():getHeight())/2,w,"center")
end

local function drawArrow(x1,y1,x2,y2,head)
  head=head or 4
  love.graphics.line(x1,y1,x2,y2)
  local angle=math.atan2(y2-y1,x2-x1)
  love.graphics.line(x2,y2,x2-math.cos(angle-0.65)*head,y2-math.sin(angle-0.65)*head)
  love.graphics.line(x2,y2,x2-math.cos(angle+0.65)*head,y2-math.sin(angle+0.65)*head)
end

local function drawRuneSymbol(rune,cx,cy,r)
  local key=rune.form or rune.element or rune.vector or rune.logic or rune.utility
  love.graphics.setLineWidth(math.max(1.5,r*0.13))
  if key=="needle" then
    drawArrow(cx-r,cy,cx+r,cy,r*0.48)
  elseif key=="pulse" then
    love.graphics.circle("line",cx,cy,r*0.55); love.graphics.circle("line",cx,cy,r)
  elseif key=="mortar" then
    love.graphics.arc("line","open",cx-r*0.45,cy+r*0.48,r*1.05,-2.15,-0.48); love.graphics.circle("fill",cx+r*0.72,cy-r*0.30,r*0.22)
  elseif key=="blade" then
    love.graphics.arc("line","open",cx,cy,r,0.45,5.35); love.graphics.line(cx+r*0.15,cy-r*0.85,cx+r*0.72,cy-r*0.30)
  elseif key=="beam" then
    drawArrow(cx-r,cy,cx+r,cy,r*0.38); love.graphics.line(cx-r*0.85,cy-r*0.36,cx+r*0.65,cy-r*0.36)
  elseif key=="familiar" then
    love.graphics.circle("line",cx,cy,r); love.graphics.circle("fill",cx-r*0.62,cy+r*0.35,r*0.25); love.graphics.circle("fill",cx,cy,r*0.20)
  elseif key=="wind" then
    for i=-1,1 do drawArrow(cx-r,cy+i*r*0.55,cx+r,cy+i*r*0.55,r*0.28) end
  elseif key=="field" then
    love.graphics.rectangle("line",cx-r,cy-r,r*2,r*2);love.graphics.line(cx-r,cy,cx+r,cy);love.graphics.line(cx,cy-r,cx,cy+r)
  elseif key=="dangerous" then
    love.graphics.polygon("line",cx,cy-r,cx+r,cy+r,cx-r,cy+r);love.graphics.line(cx,cy-r*0.35,cx,cy+r*0.30);love.graphics.points(cx,cy+r*0.65)
  elseif key=="ember" then
    love.graphics.polygon("fill",cx,cy-r,cx+r*0.66,cy+r*0.18,cx+r*0.18,cy+r,cx-r*0.58,cy+r*0.32)
  elseif key=="frost" then
    for i=0,2 do local a=i*math.pi/3; love.graphics.line(cx-math.cos(a)*r,cy-math.sin(a)*r,cx+math.cos(a)*r,cy+math.sin(a)*r) end
    love.graphics.circle("fill",cx,cy,r*0.18)
  elseif key=="storm" then
    love.graphics.line(cx-r*0.30,cy-r,cx+r*0.28,cy-r*0.18,cx-r*0.06,cy-r*0.18,cx+r*0.34,cy+r,cx-r*0.48,cy+r*0.08,cx-r*0.08,cy+r*0.08)
  elseif key=="acid" then
    love.graphics.polygon("fill",cx,cy-r,cx+r*0.68,cy+r*0.28,cx+r*0.42,cy+r*0.82,cx,cy+r,cx-r*0.42,cy+r*0.82,cx-r*0.68,cy+r*0.28)
  elseif key=="brine" then
    love.graphics.line(cx-r,cy-r*0.36,cx-r*0.45,cy-r*0.60,cx,cy-r*0.36,cx+r*0.45,cy-r*0.60,cx+r,cy-r*0.36)
    love.graphics.line(cx-r,cy+r*0.34,cx-r*0.45,cy+r*0.10,cx,cy+r*0.34,cx+r*0.45,cy+r*0.10,cx+r,cy+r*0.34)
  elseif key=="force" then
    love.graphics.circle("line",cx,cy,r*0.35); for i=0,3 do local a=i*math.pi/2; drawArrow(cx+math.cos(a)*r*0.38,cy+math.sin(a)*r*0.38,cx+math.cos(a)*r,cy+math.sin(a)*r,r*0.28) end
  elseif key=="split" then
    love.graphics.line(cx-r,cy,cx-r*0.15,cy); drawArrow(cx-r*0.15,cy,cx+r,cy-r*0.68,r*0.32); drawArrow(cx-r*0.15,cy,cx+r,cy+r*0.68,r*0.32)
  elseif key=="seek" then
    love.graphics.circle("line",cx+r*0.18,cy,r*0.62); love.graphics.line(cx+r*0.18,cy-r,cx+r*0.18,cy+r); drawArrow(cx-r,cy,cx+r*0.78,cy,r*0.30)
  elseif key=="orbit" then
    love.graphics.circle("line",cx,cy,r*0.76); love.graphics.circle("fill",cx+r*0.76,cy,r*0.24); love.graphics.circle("fill",cx,cy,r*0.20)
  elseif key=="pierce" then
    drawArrow(cx-r,cy,cx+r,cy,r*0.38); love.graphics.line(cx-r*0.30,cy-r*0.72,cx-r*0.30,cy+r*0.72); love.graphics.line(cx+r*0.26,cy-r*0.72,cx+r*0.26,cy+r*0.72)
  elseif key=="wide" then
    drawArrow(cx,cy,cx-r,cy,r*0.34); drawArrow(cx,cy,cx+r,cy,r*0.34); love.graphics.line(cx,cy-r*0.70,cx,cy+r*0.70)
  elseif key=="chain" then
    love.graphics.line(cx-r*0.72,cy+r*0.48,cx,cy-r*0.52,cx+r*0.72,cy+r*0.48); love.graphics.circle("line",cx-r*0.72,cy+r*0.48,r*0.25); love.graphics.circle("line",cx,cy-r*0.52,r*0.25); love.graphics.circle("line",cx+r*0.72,cy+r*0.48,r*0.25)
  elseif key=="return" then
    love.graphics.arc("line","open",cx,cy,r,-0.25,3.95); drawArrow(cx-r*0.70,cy-r*0.58,cx-r*0.94,cy-r*0.16,r*0.30)
  elseif key=="spiral" then
    love.graphics.arc("line","open",cx,cy,r*0.38,0,math.pi*1.65); love.graphics.arc("line","open",cx,cy,r*0.82,math.pi*0.15,math.pi*1.72)
  elseif rune.class=="logic" then
    local labels={on_hit="H",on_kill="K",on_expire="X",["repeat"]="R",if_wet="W",every_sixth="6",on_overload="O",double_cast="2",delay="D",end_group="]"}
    love.graphics.rectangle("line",cx-r,cy-r,r*2,r*2)
    love.graphics.printf(labels[key] or "L",cx-r,cy-love.graphics.getFont():getHeight()/2,r*2,"center")
  elseif key=="ward" then
    love.graphics.polygon("line",cx,cy-r,cx+r*0.78,cy-r*0.55,cx+r*0.62,cy+r*0.48,cx,cy+r,cx-r*0.62,cy+r*0.48,cx-r*0.78,cy-r*0.55)
  elseif key=="repel" then
    drawArrow(cx,cy,cx-r,cy,r*0.34); drawArrow(cx,cy,cx+r,cy,r*0.34)
  elseif key=="excavate" then
    love.graphics.line(cx-r*0.75,cy-r*0.62,cx+r*0.72,cy+r*0.72); love.graphics.line(cx-r,cy-r*0.30,cx-r*0.32,cy-r); love.graphics.line(cx-r,cy-r*0.30,cx-r*0.16,cy-r*0.12)
  elseif key=="magnetize" then
    love.graphics.arc("line","open",cx,cy-r*0.12,r,0,math.pi); love.graphics.line(cx-r,cy-r*0.12,cx-r,cy+r*0.72); love.graphics.line(cx+r,cy-r*0.12,cx+r,cy+r*0.72)
  elseif key=="transmute" then
    love.graphics.circle("line",cx,cy,r*0.82); drawArrow(cx-r*0.70,cy-r*0.34,cx-r*0.28,cy-r*0.78,r*0.28); drawArrow(cx+r*0.70,cy+r*0.34,cx+r*0.28,cy+r*0.78,r*0.28)
  elseif key=="oil_bloom" then
    love.graphics.circle("line",cx,cy+r*0.30,r*0.58); love.graphics.line(cx,cy-r,cx-r*0.55,cy+r*0.05,cx+r*0.55,cy+r*0.05,cx,cy-r)
  else
    love.graphics.circle("line",cx,cy,r)
  end
end

-- Unframed symbols for the compact Forge cells; other screens retain their skin.
function UI.runeGlyph(rune,x,y,size)
  if RuneIcons.draw(rune,x,y,size) then return end
  UI.setColor(rune.color or UI.runeClassColor(rune.class))
  local pixels=forgeGlyphs[rune.name]
  if pixels then
    local scale=math.max(1,math.floor(size/32));x=math.floor(x+(size-32*scale)/2);y=math.floor(y+(size-32*scale)/2)
    for i=1,#pixels,3 do love.graphics.rectangle("fill",x+pixels[i]*scale,y+pixels[i+1]*scale,pixels[i+2]*scale,scale) end
    return
  end
  drawRuneSymbol(rune,x+size/2,y+size/2,size*0.39)
end

function UI.iconRune(rune, x, y, size, rank, selected)
  local classColor=UI.runeClassColor(rune.class)
  if not UI.nineSlice(selected and "selected" or "socket",x,y,size,size,5) then
  UI.setColor(selected and classColor or C.colors.panel2,selected and 0.32 or 1)
  love.graphics.rectangle("fill", x, y, size, size)
  texturedRect(x+2,y+2,size-4,size-4,selected and 0.42 or 0.25,selected and classColor or {0.72,0.74,0.70,1})
  UI.setColor(classColor)
  love.graphics.setLineWidth(selected and 3 or 2)
  love.graphics.rectangle("line", x, y, size, size)
  end
  UI.setColor(rune.color or classColor)
  local cx, cy, r = x+size/2, y+size/2, size*0.21
  if not RuneIcons.draw(rune,x+size*.15,y+size*.15,size*.7) then drawRuneSymbol(rune,cx,cy,r) end
  if size>=32 then
  UI.setColor(classColor)
  love.graphics.rectangle("fill",x+3,y+3,12,12)
  UI.setColor(C.colors.background)
  love.graphics.printf(UI.runeClassCode(rune.class),x+3,y+1,12,"center")
  end
  if rank then
    for i=1,4 do
      UI.setColor(i<=rank and classColor or C.colors.background,i<=rank and 1 or 0.75)
      love.graphics.rectangle("fill",x+size-4-i*5,y+size-6,4,3,1,1)
    end
  end
end

function UI.tooltip(text, x, y, width)
  width = width or 260
  local title,body=text:match("([^\n]+)\n?(.*)")
  title=title or text
  body=body or ""
  local font=love.graphics.getFont()
  local _,lines=font:getWrap(body,width-24)
  local bodyHeight=body~="" and math.max(1,#lines)*font:getHeight() or 0
  local h=30+font:getHeight()+bodyHeight
  local tx=U.clamp(x,5,C.virtualWidth-width-5)
  local ty=U.clamp(y,5,C.virtualHeight-h-5)
  UI.setColor({0,0,0,0.55}); love.graphics.rectangle("fill",tx+5,ty+6,width,h,8,8)
  UI.panel(tx,ty,width,h,nil,true)
  UI.setColor(C.colors.brassLight); love.graphics.print(title,tx+12,ty+9)
  if body~="" then UI.wrap(body,tx+12,ty+14+font:getHeight(),width-24,C.colors.text) end
end

function UI.drawPendingTooltip()
  if not UI.pendingTooltip then return end
  local tip=UI.pendingTooltip
  local text=tip.title
  if tip.body~="" then text=text.."\n"..tip.body end
  UI.tooltip(text,UI.pointerX+18,UI.pointerY+20,tip.width)
end

return UI
