-- Simple arena geometry. The former room/door/vent test layout is retired.
local Map={}
Map.__index=Map
Map.name="Crucible Foundry"
Map.logicalWidth=1280
Map.logicalHeight=720
Map.runtimeScale=1
Map.viewportWidth=640
Map.viewportHeight=360
Map.viewportScale=1
Map.rooms={center={x=20,y=20,w=1240,h=680}}
Map.interactables={}
Map.hazards={}

function Map.new()
  return setmetatable({interactables={},hazards={}},Map)
end
function Map:resetInteractive() self.interactables={};self.hazards={} end
function Map:nearestInteractable() return nil end
function Map:interactAt() return nil end
function Map:updateInteractive() end
function Map:drawInteractive() end
function Map:isWalkable(x,y,radius)
  local r=radius or 0
  return x>=r and y>=r and x<=self.logicalWidth-r and y<=self.logicalHeight-r
end
function Map:resolveMovement(x,y,nextX,nextY,radius)
  local rx,ry=x,y
  if self:isWalkable(nextX,y,radius) then rx=nextX end
  if self:isWalkable(rx,nextY,radius) then ry=nextY end
  return rx,ry
end
function Map:toRuntime(x,y) return x,y end
function Map:runtimeBounds() return 0,0,self.logicalWidth,self.logicalHeight end
function Map:cameraBounds() return 0,0,self.logicalWidth-self.viewportWidth,self.logicalHeight-self.viewportHeight end
return Map
