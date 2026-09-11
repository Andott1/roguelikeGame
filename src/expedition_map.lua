local D=require("src.data").expedition
local U=require("src.util")
local Map={}

function Map.offset(front) return D.sectors[front].offset end

function Map.point(front,point)
  return point.x+Map.offset(front),point.y
end

local function inRect(x,y,r)
  return x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h
end

function Map.walkable(front,x,y,radius,arenaOnly)
  x=x-Map.offset(front)
  local function inside(px,py)
    if arenaOnly then return inRect(px,py,D.map.arena) end
    for _,r in ipairs(D.map.floors) do if inRect(px,py,r) then return true end end
    return false
  end
  radius=radius or D.radius
  -- Corner samples prevent cutting through the inside corner of joined halls.
  for _,dx in ipairs({-radius,0,radius}) do
    for _,dy in ipairs({-radius,0,radius}) do
      if not inside(x+dx,y+dy) then return false end
    end
  end
  return true
end

function Map.move(front,p,dx,dy,arenaOnly)
  local steps=math.max(1,math.ceil(math.max(math.abs(dx),math.abs(dy))/8))
  for _=1,steps do
    if Map.walkable(front,p.x+dx/steps,p.y,D.radius,arenaOnly) then p.x=p.x+dx/steps end
    if Map.walkable(front,p.x,p.y+dy/steps,D.radius,arenaOnly) then p.y=p.y+dy/steps end
  end
end

function Map.camera(front,p)
  local ox=Map.offset(front)
  return math.floor(U.clamp(p.x-320,ox,ox+D.map.width-640)),
    math.floor(U.clamp(p.y-180,0,D.map.height-360))
end

return Map
