local C = require("src.config")
local U = require("src.util")

local UI = {}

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

local function texturedRect(x,y,w,h,alpha,tint)
  if not UI.skinTexture or w<=0 or h<=0 then return false end
  local iw,ih=UI.skinTexture:getDimensions()
  local key=math.floor(w).."x"..math.floor(h)..":"..(math.floor(x)%97)..":"..(math.floor(y)%89)
  local quad=UI.skinQuads[key]
  if not quad then
    local qx=math.floor(x*1.7)%iw
    local qy=math.floor(y*1.3)%ih
    quad=love.graphics.newQuad(qx,qy,math.floor(w),math.floor(h),iw,ih)
    UI.skinQuads[key]=quad
  end
  local c=tint or {1,1,1,1}
  love.graphics.setColor(c[1],c[2],c[3],alpha or 1)
  love.graphics.draw(UI.skinTexture,quad,x,y)
  return true
end

local function rivets(x,y,w,h,color,alpha)
  UI.setColor(color or C.colors.brassLight,alpha or 0.6)
  love.graphics.circle("fill",x+7,y+7,1.7)
  love.graphics.circle("fill",x+w-7,y+7,1.7)
  love.graphics.circle("fill",x+7,y+h-7,1.7)
  love.graphics.circle("fill",x+w-7,y+h-7,1.7)
end

function UI.panel(x, y, w, h, title, active)
  UI.setColor({0,0,0,0.60}); love.graphics.rectangle("fill",x+5,y+7,w,h,9,9)
  UI.setColor(active and C.colors.panel2 or C.colors.panel)
  love.graphics.rectangle("fill", x, y, w, h, 7, 7)
  texturedRect(x+2,y+2,w-4,h-4,active and 0.34 or 0.25,active and {0.72,0.82,0.82,1} or {0.68,0.70,0.68,1})
  UI.setColor(C.colors.background,0.92); love.graphics.setLineWidth(5); love.graphics.rectangle("line",x+2,y+2,w-4,h-4,7,7)
  UI.setColor(active and C.colors.teal or C.colors.brass, active and 0.9 or 0.65)
  love.graphics.setLineWidth(active and 3 or 2)
  love.graphics.rectangle("line", x, y, w, h, 7, 7)
  UI.setColor(active and C.colors.cyan or C.colors.brassLight,active and 0.30 or 0.20)
  love.graphics.setLineWidth(1); love.graphics.rectangle("line",x+5,y+5,w-10,h-10,5,5)
  rivets(x,y,w,h,active and C.colors.teal or C.colors.brassLight,0.65)
  if title then
    UI.setColor(C.colors.background,0.74); love.graphics.rectangle("fill",x+8,y+5,w-16,25,4,4)
    UI.setColor(active and C.colors.teal or C.colors.brass,0.85); love.graphics.rectangle("fill",x+9,y+29,w-18,2,1,1)
    UI.setColor(C.colors.text)
    love.graphics.print(title, x+12, y+8)
  end
end

function UI.button(id, x, y, w, h, label, enabled, registry, accent, tooltip)
  local hovered = UI.isHovered(x,y,w,h)
  local color = accent or C.colors.brass
  UI.setColor({0,0,0,0.48}); love.graphics.rectangle("fill",x+3,y+4,w,h,6,6)
  UI.setColor(C.colors.panel2, enabled == false and 0.38 or 1); love.graphics.rectangle("fill", x, y, w, h, 5, 5)
  texturedRect(x+2,y+2,w-4,h-4,enabled==false and 0.12 or (hovered and 0.42 or 0.26),hovered and color or {0.68,0.72,0.70,1})
  if hovered and enabled~=false then UI.setColor(color,0.16); love.graphics.rectangle("fill",x+2,y+2,w-4,h-4,4,4) end
  UI.setColor(C.colors.background,0.85); love.graphics.setLineWidth(4); love.graphics.rectangle("line",x+1,y+1,w-2,h-2,5,5)
  UI.setColor(color, enabled == false and 0.25 or (hovered and 1 or 0.76)); love.graphics.setLineWidth(2); love.graphics.rectangle("line", x, y, w, h, 5, 5)
  UI.setColor(color,enabled==false and 0.2 or (hovered and 1 or 0.65)); love.graphics.rectangle("fill",x+4,y+h-4,w-8,2,1,1)
  if w>=44 and h>=28 then rivets(x,y,w,h,color,enabled==false and 0.18 or 0.48) end
  UI.setColor(C.colors.text, enabled == false and 0.35 or 1)
  local font = love.graphics.getFont()
  love.graphics.setColor(0,0,0,enabled==false and 0.1 or 0.65); love.graphics.printf(label,x+1,y+1+(h-font:getHeight())/2,w,"center")
  UI.setColor(C.colors.text, enabled == false and 0.35 or 1)
  love.graphics.printf(label, x, y + (h-font:getHeight())/2, w, "center")
  if registry then registry[id] = {x=x,y=y,w=w,h=h,enabled=enabled~=false} end
  if hovered and tooltip then
    if type(tooltip)=="table" then UI.queueTooltip(x,y,w,h,tooltip.title,tooltip.body,tooltip.width)
    else UI.queueTooltip(x,y,w,h,label,tooltip) end
  end
  return hovered
end

function UI.bar(x, y, w, h, value, maxValue, color, back)
  UI.setColor({0,0,0,0.65}); love.graphics.rectangle("fill",x-2,y-2,w+4,h+4,h/3,h/3)
  UI.setColor(back or {0.03,0.03,0.03,0.8})
  love.graphics.rectangle("fill", x, y, w, h, h/3, h/3)
  local ratio = maxValue > 0 and U.clamp(value/maxValue,0,1) or 0
  UI.setColor(color)
  love.graphics.rectangle("fill", x+2, y+2, math.max(0,(w-4)*ratio), h-4, h/3, h/3)
  UI.setColor(C.colors.text,0.18); love.graphics.rectangle("fill",x+4,y+3,math.max(0,(w-8)*ratio),math.max(1,(h-6)*0.28),h/4,h/4)
  UI.setColor(C.colors.brassLight,0.42); love.graphics.setLineWidth(1); love.graphics.rectangle("line",x,y,w,h,h/3,h/3)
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
  love.graphics.rectangle("fill",x,y,w,h,4,4)
  texturedRect(x+1,y+1,w-2,h-2,active and 0.34 or 0.20,active and color or {0.7,0.72,0.70,1})
  UI.setColor(color,active and 1 or 0.72)
  love.graphics.setLineWidth(active and 2 or 1)
  love.graphics.rectangle("line",x,y,w,h,4,4)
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
    local labels={on_hit="H",on_kill="K",on_expire="X",["repeat"]="R",if_wet="W",every_sixth="6",on_overload="O"}
    love.graphics.rectangle("line",cx-r,cy-r,r*2,r*2,3,3)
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

function UI.iconRune(rune, x, y, size, rank, selected)
  local classColor=UI.runeClassColor(rune.class)
  UI.setColor(selected and classColor or C.colors.panel2,selected and 0.32 or 1)
  love.graphics.rectangle("fill", x, y, size, size, 5, 5)
  texturedRect(x+2,y+2,size-4,size-4,selected and 0.42 or 0.25,selected and classColor or {0.72,0.74,0.70,1})
  UI.setColor(classColor)
  love.graphics.setLineWidth(selected and 3 or 2)
  love.graphics.rectangle("line", x, y, size, size, 5, 5)
  UI.setColor(rune.color or classColor)
  local cx, cy, r = x+size/2, y+size/2, size*0.21
  drawRuneSymbol(rune,cx,cy,r)
  UI.setColor(classColor)
  love.graphics.rectangle("fill",x+3,y+3,12,12,3,3)
  UI.setColor(C.colors.background)
  love.graphics.printf(UI.runeClassCode(rune.class),x+3,y+1,12,"center")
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
