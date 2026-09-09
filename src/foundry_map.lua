local U = require("src.util")
local Map = {}
Map.__index = Map

-- The map is twice the viewport in both axes. Runtime gameplay coordinates remain
-- compatible with the current 1280 x 720 simulation space; the Foundry renderer
-- presents a 640 x 360 camera window into this larger world.
Map.name = "Crucible Foundry — Large World Test Layout"
Map.logicalWidth = 1280
Map.logicalHeight = 720
Map.tileSize = 20
Map.columns = Map.logicalWidth / Map.tileSize
Map.rows = Map.logicalHeight / Map.tileSize
Map.runtimeScale = 1
Map.viewportWidth = 640
Map.viewportHeight = 360
Map.viewportScale = 1

Map.rooms = {
  north = {x = 360, y = 20, w = 560, h = 100, role = "furnace"},
  west = {x = 20, y = 200, w = 220, h = 320, role = "maintenance"},
  center = {x = 160, y = 100, w = 960, h = 520, role = "combat"},
  east = {x = 1040, y = 200, w = 220, h = 320, role = "pressure_control"},
  south = {x = 360, y = 600, w = 560, h = 100, role = "slag_processing"},
}

Map.portals = {
  {id = "north_center", x = 600, y = 100, w = 80, h = 40, connects = {"north", "center"}},
  {id = "west_center", x = 200, y = 320, w = 40, h = 80, connects = {"west", "center"}},
  {id = "east_center", x = 1040, y = 320, w = 40, h = 80, connects = {"east", "center"}},
  {id = "south_center", x = 600, y = 580, w = 80, h = 40, connects = {"center", "south"}},
}

Map.tileTypes = {
  floor = {solid = false, material = "iron"},
  floor_oil = {solid = false, material = "oil"},
  wall = {solid = true},
  wall_corner = {solid = true},
  grate = {solid = false, material = "metal"},
  vent = {solid = false, material = "steam"},
  furnace = {solid = true, material = "fire"},
  slag_h = {solid = false, material = "fire", hazard = true},
  slag_v = {solid = false, material = "fire", hazard = true},
  cracked_wall = {solid = true, destructible = true},
  pipe = {solid = true, decorative = true},
  console = {solid = true, interactive = true},
  chevron = {solid = false, readable = true},
}

-- Placements are in 20 x 20 logical tiles on the 64 x 36 world grid. The
-- composite blueprint is a visual fallback; these placements are the stable
-- contract for a future sliceable modular atlas.
Map.placements = {
  {tile = "floor", x = 0, y = 0, w = 64, h = 36, layer = "base"},
  {tile = "floor_oil", x = 2, y = 10, w = 9, h = 16, layer = "material"},
  {tile = "floor_oil", x = 53, y = 10, w = 9, h = 16, layer = "material"},
  {tile = "grate", x = 16, y = 10, w = 2, h = 2, layer = "detail"},
  {tile = "grate", x = 46, y = 10, w = 2, h = 2, layer = "detail"},
  {tile = "grate", x = 16, y = 26, w = 2, h = 2, layer = "detail"},
  {tile = "grate", x = 46, y = 26, w = 2, h = 2, layer = "detail"},
  {tile = "furnace", x = 24, y = 2, w = 4, h = 2, layer = "prop"},
  {tile = "furnace", x = 30, y = 2, w = 4, h = 2, layer = "prop"},
  {tile = "furnace", x = 36, y = 2, w = 4, h = 2, layer = "prop"},
  {tile = "console", x = 54, y = 12, w = 2, h = 2, layer = "prop"},
  {tile = "console", x = 58, y = 12, w = 2, h = 2, layer = "prop"},
  {tile = "console", x = 54, y = 20, w = 2, h = 2, layer = "prop"},
  {tile = "console", x = 58, y = 20, w = 2, h = 2, layer = "prop"},
  {tile = "slag_h", x = 22, y = 30, w = 20, h = 2, layer = "hazard"},
  {tile = "slag_v", x = 31, y = 30, w = 2, h = 4, layer = "hazard"},
  {tile = "chevron", x = 28, y = 32, w = 2, h = 2, layer = "detail"},
  {tile = "chevron", x = 32, y = 32, w = 2, h = 2, layer = "detail"},
  {tile = "chevron", x = 36, y = 32, w = 2, h = 2, layer = "detail"},
  {tile = "pipe", x = 4, y = 12, w = 8, h = 2, layer = "prop"},
  {tile = "pipe", x = 4, y = 22, w = 8, h = 2, layer = "prop"},
  {tile = "pipe", x = 52, y = 22, w = 10, h = 2, layer = "prop"},
  {tile = "cracked_wall", x = 2, y = 14, w = 2, h = 6, layer = "wall"},
  {tile = "cracked_wall", x = 60, y = 14, w = 2, h = 6, layer = "wall"},
}

Map.renderTileSize = 32
Map.arenaTileOriginX = 160
Map.arenaTileOriginY = 100
Map.arenaTileColumns = 30
Map.arenaTileRows = 16
Map.arenaTileRowsData = {}
for row=1,Map.arenaTileRows do
  local edge = row==1 or row==Map.arenaTileRows
  Map.arenaTileRowsData[row] = edge and string.rep("W",Map.arenaTileColumns) or ("W"..string.rep("F",Map.arenaTileColumns-2).."W")
end
Map.interactables = {
  {id="west_door", type="door", x=160, y=324, w=32, h=32, open=false, label="MAINTENANCE DOOR"},
  {id="east_door", type="door", x=1088, y=324, w=32, h=32, open=false, label="PRESSURE DOOR"},
  {id="north_console", type="console", x=608, y=132, w=32, h=32, powered=false, label="FURNACE CONTROL"},
  {id="south_console", type="console", x=608, y=548, w=32, h=32, powered=false, label="SLAG CONTROL"},
}
Map.hazards = {
  {id="left_slag_vent", x=480, y=324, w=96, h=32, phase=0, tick=0, active=false},
  {id="right_slag_vent", x=768, y=324, w=96, h=32, phase=1.7, tick=0, active=false},
}

function Map:resetInteractive()
  for _,item in ipairs(self.interactables) do
    if item.type=="door" then item.open=false else item.powered=false end
  end
  for _,hazard in ipairs(self.hazards) do hazard.phase=0; hazard.tick=0; hazard.active=false end
end

local function rectContains(rect,x,y)
  return x>=rect.x and x<=rect.x+rect.w and y>=rect.y and y<=rect.y+rect.h
end

local function distanceToRect(rect,x,y)
  local cx=U.clamp(x,rect.x,rect.x+rect.w)
  local cy=U.clamp(y,rect.y,rect.y+rect.h)
  return math.sqrt(U.distance2(x,y,cx,cy))
end

function Map:isOpenDoorTile(tx,ty)
  local x=self.arenaTileOriginX+(tx-1)*self.renderTileSize
  local y=self.arenaTileOriginY+(ty-1)*self.renderTileSize
  for _,door in ipairs(self.interactables) do
    if door.type=="door" and door.open and rectContains(door,x+16,y+16) then return true end
  end
  return false
end

function Map:nearestInteractable(x,y,maxDistance)
  local best,bestDistance=nil,maxDistance or 58
  for _,item in ipairs(self.interactables) do
    local distance=distanceToRect(item,x,y)
    if distance<=bestDistance then best,bestDistance=item,distance end
  end
  return best
end

function Map:interactAt(x,y,maxDistance)
  local item=self:nearestInteractable(x,y,maxDistance)
  if not item then return nil end
  if item.type=="door" then
    item.open=not item.open
    return item.open and (item.label.." OPEN") or (item.label.." CLOSED")
  end
  item.powered=not item.powered
  return item.powered and (item.label.." ONLINE") or (item.label.." OFFLINE")
end

function Map:updateInteractive(dt,combat)
  for _,hazard in ipairs(self.hazards) do
    hazard.phase=hazard.phase+dt
    hazard.tick=math.max(0,hazard.tick-dt)
    hazard.active=(math.sin(hazard.phase*4.2)>-0.15)
    local p=combat and combat.run and combat.run.player
    if p and hazard.active and hazard.tick<=0 and rectContains(hazard,p.x,p.y) then
      combat:damagePlayer(4,"crucible_slag","hazard")
      hazard.tick=0.65
    end
  end
end

function Map:drawInteractive(assets)
  for _,hazard in ipairs(self.hazards) do
    local pulse=hazard.active and 0.86 or 0.28
    love.graphics.setColor(0.95,0.24,0.04,pulse)
    love.graphics.rectangle("fill",hazard.x,hazard.y,hazard.w,hazard.h)
    love.graphics.setColor(1,0.62,0.08,pulse)
    for x=hazard.x+6,hazard.x+hazard.w-6,16 do
      love.graphics.rectangle("fill",x,hazard.y+6,7,hazard.h-12)
    end
    love.graphics.setColor(0.16,0.12,0.08,0.9)
    love.graphics.rectangle("line",hazard.x,hazard.y,hazard.w,hazard.h)
  end
  for _,item in ipairs(self.interactables) do
    if item.type=="door" then
      if item.open then
        love.graphics.setColor(0.03,0.03,0.03,0.94)
        love.graphics.rectangle("fill",item.x,item.y,item.w,item.h)
        love.graphics.setColor(0.24,0.75,0.68,0.9)
        love.graphics.rectangle("line",item.x+2,item.y+2,item.w-4,item.h-4)
      elseif assets then
        assets:drawFoundryTile("wall",item.x,item.y,item.w,1)
        love.graphics.setColor(0.78,0.52,0.18,1)
        love.graphics.rectangle("line",item.x+3,item.y+3,item.w-6,item.h-6)
      end
    else
      love.graphics.setColor(0.08,0.09,0.10,0.98)
      love.graphics.rectangle("fill",item.x+2,item.y+2,item.w-4,item.h-4)
      love.graphics.setColor(item.powered and 0.22 or 0.52,item.powered and 0.92 or 0.38,item.powered and 0.82 or 0.16,1)
      love.graphics.rectangle("line",item.x+3,item.y+3,item.w-6,item.h-6)
      love.graphics.rectangle("fill",item.x+8,item.y+10,5,7)
      love.graphics.rectangle("fill",item.x+18,item.y+10,5,7)
    end
  end
end
Map.tileset = {
  path = "game_assets/environment/crucible-foundry-tileset.png",
  sourceWidth = 1920,
  sourceHeight = 1920,
  floorSource = {x=820,y=60,w=120,h=120},
  wallSource = {x=1390,y=250,w=120,h=120},
  contract = "16x16 runtime tiles assembled from the supplied atlas",
}

Map.spawnPoints = {
  {x = 640, y = 360}, {x = 260, y = 240}, {x = 1020, y = 240},
  {x = 640, y = 140}, {x = 640, y = 580}, {x = 140, y = 360}, {x = 1140, y = 360},
}

local function inside(rect, x, y)
  return x >= rect.x and x < rect.x + rect.w and y >= rect.y and y < rect.y + rect.h
end

function Map:isWalkable(x, y, radius)
  radius = radius or 0
  if x < radius or y < radius or x > self.logicalWidth - radius or y > self.logicalHeight - radius then
    return false
  end
  local points = {
    {x, y}, {x - radius, y}, {x + radius, y}, {x, y - radius}, {x, y + radius},
  }
  for _, point in ipairs(points) do
    local walkable = false
    for _, room in pairs(self.rooms) do
      if inside(room, point[1], point[2]) then walkable = true; break end
    end
    if not walkable then
      for _, portal in ipairs(self.portals) do
        if inside(portal, point[1], point[2]) then walkable = true; break end
      end
    end
    if not walkable then return false end
    local tx = math.floor((point[1]-self.arenaTileOriginX)/self.renderTileSize)+1
    local ty = math.floor((point[2]-self.arenaTileOriginY)/self.renderTileSize)+1
    if tx>=1 and tx<=self.arenaTileColumns and ty>=1 and ty<=self.arenaTileRows then
      local tile = self.arenaTileRowsData[ty]:sub(tx,tx)
      if tile=="W" and not self:isOpenDoorTile(tx,ty) then return false end
    end
    for _, placement in ipairs(self.placements) do
      local tile = self.tileTypes[placement.tile]
      if tile and tile.solid then
        local rx = placement.x * self.tileSize
        local ry = placement.y * self.tileSize
        local rw = placement.w * self.tileSize
        local rh = placement.h * self.tileSize
        if point[1] >= rx and point[1] < rx + rw and point[2] >= ry and point[2] < ry + rh then
          return false
        end
      end
    end
  end
  return true
end

function Map:resolveMovement(x, y, nextX, nextY, radius)
  radius = radius or 0
  local resolvedX, resolvedY = x, y
  if self:isWalkable(nextX, y, radius) then resolvedX = nextX end
  if self:isWalkable(resolvedX, nextY, radius) then resolvedY = nextY end
  return resolvedX, resolvedY
end
function Map:toRuntime(x, y)
  return x * self.runtimeScale, y * self.runtimeScale
end

function Map:runtimeBounds()
  return 0, 0, self.logicalWidth * self.runtimeScale, self.logicalHeight * self.runtimeScale
end

function Map:cameraBounds()
  return 0, 0, self.logicalWidth - self.viewportWidth, self.logicalHeight - self.viewportHeight
end

function Map:randomSpawn()
  local point = self.spawnPoints[love.math.random(#self.spawnPoints)]
  return self:toRuntime(point.x, point.y)
end

function Map:drawTileset(assets)
  if not assets or not assets.drawFoundryTile then return false end
  local size=self.renderTileSize
  local drawn=false
  for row=1,self.arenaTileRows do
    local layout=self.arenaTileRowsData[row]
    for column=1,self.arenaTileColumns do
      local kind=layout:sub(column,column)=="W" and "wall" or "floor"
      local x=self.arenaTileOriginX+(column-1)*size
      local y=self.arenaTileOriginY+(row-1)*size
      drawn=assets:drawFoundryTile(kind,x,y,size,1) or drawn
    end
  end
  return drawn
end

function Map:drawBlueprint(assets)
  if not assets or not assets.foundryMap then return false end
  return assets:drawImage(assets.foundryMap, 0, 0, self.logicalWidth * self.runtimeScale, self.logicalHeight * self.runtimeScale, 1)
end

return Map
