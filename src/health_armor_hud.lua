-- Screen-space pixel HUD, drawn after the camera pass into the 640x360 canvas.
local H={x=8,y=8}
local loaded,frame,bars=false,nil,{}
local function load()
  if loaded then return end
  loaded=true
  local function image(name,w,h)
    local path="game_assets/sprites/UI/"..name..".png"
    if not love.filesystem.getInfo(path) then return end
    local ok,img=pcall(love.graphics.newImage,path)
    if not ok or img:getWidth()~=w or img:getHeight()~=h then return end
    img:setFilter("nearest","nearest");return img
  end
  frame=image("HealthArmorFrame",160,64)
  for _,name in ipairs({"HealthBar","ArmorBar"}) do
    local img=image(name,13,12)
    if img then
      local rows={}
      for row=0,2 do
        rows[row+1]={love.graphics.newQuad(0,row*4,6,4,13,12),love.graphics.newQuad(6,row*4,1,4,13,12),love.graphics.newQuad(7,row*4,6,4,13,12)}
      end
      bars[name]={image=img,rows=rows}
    end
  end
end
function H.ready() load();return frame~=nil and bars.HealthBar~=nil and bars.ArmorBar~=nil end
function H.percent(value,maximum)
  if not maximum or maximum<=0 or not value or value<=0 then return 0 end
  return math.min(100,math.max(1,math.ceil(value/maximum*100-1e-9)))
end
function H.drawBar(name,x,y,value,maximum)
  load();local bar=bars[name];local percent=H.percent(value,maximum)
  if not bar or percent==0 then return end
  love.graphics.setColor(1,1,1,1)
  for row,quads in ipairs(bar.rows) do
    local yy=y+(row-1)*4
    love.graphics.draw(bar.image,quads[1],x,yy)
    for i=0,percent-1 do love.graphics.draw(bar.image,quads[2],x+6+i,yy) end
    love.graphics.draw(bar.image,quads[3],x+6+percent,yy)
  end
end
function H.draw(player)
  if not H.ready() then return false end
  love.graphics.push("all");love.graphics.origin()
  H.drawBar("HealthBar",H.x+40,H.y+16,player.hp,player.maxHp)
  H.drawBar("ArmorBar",H.x+40,H.y+36,player.ward,player.maxWard)
  love.graphics.setColor(1,1,1,1);love.graphics.draw(frame,H.x,H.y)
  love.graphics.pop();return true
end
-- Convert internal HUD rectangles to the native UI's virtual-layout coordinates.
function H.rect(game,x,y,w,h)
  local scale=game.worldScale or 2;local uiScale=game.scale or 1
  return ((game.worldOffsetX or 0)+x*scale-(game.offsetX or 0))/uiScale,
    ((game.worldOffsetY or 0)+y*scale-(game.offsetY or 0))/uiScale,w*scale/uiScale,h*scale/uiScale
end
-- Native text follows the displayed fill width, including its fixed end caps.
function H.valueLayout(game,value,maximum,top,font)
  local percent=H.percent(value,maximum)
  local width=percent>0 and 12+percent or 13
  local x,y,w,h=H.rect(game,H.x+40,H.y+top,width,12)
  local text=tostring(math.ceil(math.max(0,value or 0)))
  local scale=game.scale or 1
  x=x+(w-font:getWidth(text))/2;y=y+(h-font:getHeight())/2
  -- Snap native glyph origins to screen pixels, including letterbox offsets.
  x=(math.floor((game.offsetX or 0)+x*scale+0.5)-(game.offsetX or 0))/scale
  y=(math.floor((game.offsetY or 0)+y*scale+0.5)-(game.offsetY or 0))/scale
  return text,x,y
end
function H.drawValues(game,player)
  if not H.ready() then return end
  love.graphics.push("all")
  local font=(game.fonts and game.fonts.normal) or love.graphics.getFont()
  love.graphics.setFont(font)
  local function label(value,maximum,top)
    local text,x,y=H.valueLayout(game,value,maximum,top,font)
    local shadow=1/(game.scale or 1)
    love.graphics.setColor(0.02,0.02,0.025,1)
    love.graphics.print(text,x+shadow,y+shadow)
    love.graphics.setColor(1,1,1,1);love.graphics.print(text,x,y)
  end
  label(player.hp,player.maxHp,16)
  label(player.ward,player.maxWard,36)
  love.graphics.pop()
end
return H
