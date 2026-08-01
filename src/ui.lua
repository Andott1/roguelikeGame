local C = require("src.config")
local U = require("src.util")

local UI = {}

function UI.setColor(color, alpha)
  love.graphics.setColor(color[1], color[2], color[3], (color[4] or 1) * (alpha or 1))
end

function UI.panel(x, y, w, h, title, active)
  UI.setColor(active and C.colors.panel2 or C.colors.panel)
  love.graphics.rectangle("fill", x, y, w, h, 7, 7)
  UI.setColor(active and C.colors.teal or C.colors.brass, active and 0.9 or 0.65)
  love.graphics.setLineWidth(active and 3 or 2)
  love.graphics.rectangle("line", x, y, w, h, 7, 7)
  if title then
    UI.setColor(C.colors.text)
    love.graphics.print(title, x+12, y+8)
  end
end

function UI.button(id, x, y, w, h, label, enabled, registry, accent)
  local mx, my = love.mouse.getPosition()
  local hovered = mx >= x and my >= y and mx <= x+w and my <= y+h
  local color = accent or C.colors.brass
  UI.setColor(hovered and color or C.colors.panel2, enabled == false and 0.35 or 1)
  love.graphics.rectangle("fill", x, y, w, h, 5, 5)
  UI.setColor(color, enabled == false and 0.25 or (hovered and 1 or 0.75))
  love.graphics.rectangle("line", x, y, w, h, 5, 5)
  UI.setColor(C.colors.text, enabled == false and 0.35 or 1)
  local font = love.graphics.getFont()
  love.graphics.printf(label, x, y + (h-font:getHeight())/2, w, "center")
  if registry then registry[id] = {x=x,y=y,w=w,h=h,enabled=enabled~=false} end
  return hovered
end

function UI.bar(x, y, w, h, value, maxValue, color, back)
  UI.setColor(back or {0.03,0.03,0.03,0.8})
  love.graphics.rectangle("fill", x, y, w, h, h/3, h/3)
  local ratio = maxValue > 0 and U.clamp(value/maxValue,0,1) or 0
  UI.setColor(color)
  love.graphics.rectangle("fill", x+2, y+2, math.max(0,(w-4)*ratio), h-4, h/3, h/3)
end

function UI.wrap(text, x, y, width, color, align)
  UI.setColor(color or C.colors.text)
  love.graphics.printf(text, x, y, width, align or "left")
end

function UI.iconRune(rune, x, y, size, rank, selected)
  UI.setColor(selected and rune.color or C.colors.panel2)
  love.graphics.rectangle("fill", x, y, size, size, 5, 5)
  UI.setColor(rune.color)
  love.graphics.setLineWidth(selected and 3 or 2)
  love.graphics.rectangle("line", x, y, size, size, 5, 5)
  local cx, cy, r = x+size/2, y+size/2, size*0.22
  if rune.class == "form" then
    love.graphics.polygon("fill", cx+r,cy, cx-r,cy-r*0.7, cx-r*0.5,cy, cx-r,cy+r*0.7)
  elseif rune.class == "element" then
    love.graphics.circle("fill", cx,cy,r)
    love.graphics.circle("line", cx,cy,r*1.45)
  elseif rune.class == "vector" then
    love.graphics.line(cx-r,cy+r, cx,cy-r, cx+r,cy+r)
    love.graphics.line(cx-r,cy, cx+r,cy)
  elseif rune.class == "logic" then
    love.graphics.circle("line",cx-r*0.6,cy,r*0.6)
    love.graphics.circle("line",cx+r*0.6,cy,r*0.6)
  else
    love.graphics.rectangle("line",cx-r,cy-r,r*2,r*2)
    love.graphics.line(cx-r,cy,cx+r,cy)
    love.graphics.line(cx,cy-r,cx,cy+r)
  end
  if rank then
    UI.setColor(C.colors.text)
    love.graphics.print(string.rep("·", rank), x+4, y+size-16)
  end
end

function UI.tooltip(text, x, y, width)
  width = width or 260
  local _, lines = love.graphics.getFont():getWrap(text, width-20)
  local h = 20 + #lines * love.graphics.getFont():getHeight()
  UI.panel(U.clamp(x,5,C.virtualWidth-width-5), U.clamp(y,5,C.virtualHeight-h-5), width, h)
  UI.wrap(text, U.clamp(x,5,C.virtualWidth-width-5)+10, U.clamp(y,5,C.virtualHeight-h-5)+10, width-20)
end

return UI
