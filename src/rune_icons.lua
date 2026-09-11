local D=require("src.data")
local Icons={}
local cache={}
local ids={}
for _,id in ipairs(D.runeOrder) do ids[D.runes[id]]=id end

function Icons.get(rune)
  local id=ids[rune]
  if not id then return nil end
  if cache[id]==nil then
    local path="game_assets/ui/runes-v1/"..id..".png"
    if love.filesystem.getInfo(path) then
      local ok,img=pcall(love.graphics.newImage,path)
      if ok and img:getWidth()==48 and img:getHeight()==48 then img:setFilter("nearest","nearest");cache[id]=img
      else cache[id]=false end
    else cache[id]=false end
  end
  return cache[id] or nil
end

function Icons.draw(rune,x,y,size)
  local img=Icons.get(rune);if not img then return false end
  love.graphics.setColor(1,1,1,1)
  love.graphics.draw(img,math.floor(x+.5),math.floor(y+.5),0,size/48,size/48)
  return true
end
return Icons
