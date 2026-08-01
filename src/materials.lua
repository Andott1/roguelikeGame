local C = require("src.config")
local U = require("src.util")

local Materials = {}
Materials.__index = Materials

local types = {"water","oil","brine","acid","resin","metal","ice","steam","fire"}

function Materials.new()
  return setmetatable({
    cellSize = C.cellSize,
    cols = math.ceil(C.virtualWidth / C.cellSize),
    rows = math.ceil(C.virtualHeight / C.cellSize),
    cells = {},
    active = {},
    accumulator = 0,
    time = 0, armMultiplier=1,
    stats = {iceCreated=0},
  }, Materials)
end

function Materials:index(cx, cy)
  return cy * self.cols + cx
end

function Materials:coords(x, y)
  return U.clamp(math.floor(x / self.cellSize), 0, self.cols - 1), U.clamp(math.floor(y / self.cellSize), 0, self.rows - 1)
end

function Materials:getCell(x, y, create)
  local cx, cy = self:coords(x, y)
  local index = self:index(cx, cy)
  local cell = self.cells[index]
  if not cell and create then
    cell = {cx=cx, cy=cy, owner="neutral", armedAt=0, lastDamage=0}
    for _, t in ipairs(types) do cell[t] = 0 end
    self.cells[index] = cell
    self.active[index] = true
  end
  return cell, index
end

function Materials:deposit(x, y, material, amount, owner, radius)
  radius = radius or 0
  local steps = math.max(0, math.floor(radius / self.cellSize))
  for oy = -steps, steps do
    for ox = -steps, steps do
      if ox * ox + oy * oy <= steps * steps + 0.5 then
        local cell = self:getCell(x + ox * self.cellSize, y + oy * self.cellSize, true)
        cell[material] = U.clamp((cell[material] or 0) + amount * (steps > 0 and 0.55 or 1), 0, 1)
        cell.owner = owner or cell.owner
        if material == "fire" or material == "acid" then cell.armedAt = self.time + C.reactionArmTime * self.armMultiplier end
      end
    end
  end
end

function Materials:isWet(x, y)
  local c = self:getCell(x, y, false)
  return c and ((c.water or 0) + (c.brine or 0) > 0.15)
end

function Materials:conductivity(x, y)
  local c = self:getCell(x, y, false)
  if not c then return 0 end
  return c.water * 0.7 + c.brine * 1.25 + c.metal * 1.4
end

function Materials:dominant(x, y)
  local c = self:getCell(x, y, false)
  if not c then return nil, 0 end
  local best, amount = nil, 0
  for _, t in ipairs(types) do if c[t] > amount then best, amount = t, c[t] end end
  return best, amount
end

function Materials:applyElement(x, y, element, power, owner, radius)
  power = power or 1
  local events = {}
  local cell = self:getCell(x, y, true)
  local function event(id, label)
    events[#events + 1] = {id=id, label=label, x=x, y=y, owner=owner}
  end
  if element == "ember" then
    if cell.oil > 0.08 or cell.resin > 0.08 then
      cell.fire = U.clamp(cell.fire + math.max(cell.oil, cell.resin) * power, 0, 1)
      cell.oil = cell.oil * 0.45
      cell.resin = cell.resin * 0.55
      cell.armedAt = self.time + C.reactionArmTime * self.armMultiplier
      event("burning_oil", "Burning field")
    elseif cell.water > 0.08 or cell.brine > 0.08 then
      cell.steam = U.clamp(cell.steam + (cell.water + cell.brine) * 0.6, 0, 1)
      cell.water = cell.water * 0.55
      cell.brine = cell.brine * 0.72
      event("steam", "Steam")
    else
      self:deposit(x, y, "fire", 0.35 * power, owner, radius or 0)
    end
  elseif element == "frost" then
    if cell.water + cell.brine > 0.08 then
      local made = math.min(1 - cell.ice, (cell.water + cell.brine) * power)
      cell.ice = U.clamp(cell.ice + made, 0, 1)
      cell.water = cell.water * 0.18
      cell.brine = cell.brine * 0.55
      self.stats.iceCreated = self.stats.iceCreated + 1
      event("freeze", "Frozen field")
    elseif cell.steam > 0.08 then
      cell.ice = U.clamp(cell.ice + cell.steam * 0.35, 0, 1)
      cell.steam = cell.steam * 0.6
      event("rime_cloud", "Rime cloud")
    else
      self:deposit(x, y, "ice", 0.16 * power, owner, radius or 0)
    end
  elseif element == "storm" then
    if self:conductivity(x, y) > 0.12 then event("conduction", "Conductive arc") end
  elseif element == "acid" then
    self:deposit(x, y, "acid", 0.32 * power, owner, radius or 0)
    event("corrosion", "Corrosion")
  elseif element == "brine" then
    self:deposit(x, y, "brine", 0.35 * power, owner, radius or 0)
  elseif element == "force" then
    if cell.ice > 0.1 then
      cell.ice = cell.ice * 0.15
      event("shatter", "Ice shatter")
    end
  end
  cell.owner = owner or cell.owner
  return events
end

function Materials:claim(x, y, radius, owner)
  local steps = math.ceil(radius / self.cellSize)
  for oy=-steps,steps do for ox=-steps,steps do
    local cell = self:getCell(x + ox*self.cellSize, y + oy*self.cellSize, false)
    if cell and ox*ox+oy*oy <= steps*steps then cell.owner = owner end
  end end
end

function Materials:update(dt, damageCallback)
  self.time = self.time + dt
  self.accumulator = self.accumulator + dt
  if self.accumulator < C.materialTick then return end
  local step = self.accumulator
  self.accumulator = 0
  for index in pairs(self.active) do
    local c = self.cells[index]
    c.fire = math.max(0, c.fire - 0.055 * step)
    c.steam = math.max(0, c.steam - 0.040 * step)
    c.acid = math.max(0, c.acid - 0.018 * step)
    c.ice = math.max(0, c.ice - 0.010 * step)
    if c.fire > 0.05 and c.oil > 0.02 then
      c.fire = U.clamp(c.fire + c.oil * 0.08, 0, 1)
      c.oil = math.max(0, c.oil - 0.04 * step)
    end
    if damageCallback and self.time >= c.armedAt and self.time - c.lastDamage >= 0.35 then
      local hazard = math.max(c.fire, c.acid * 0.7)
      if hazard > 0.16 then
        damageCallback((c.cx + 0.5) * self.cellSize, (c.cy + 0.5) * self.cellSize, self.cellSize * 0.8, hazard * 10, c.owner, c.fire >= c.acid and "burning field" or "acid field")
        c.lastDamage = self.time
      end
    end
    local total = 0
    for _, t in ipairs(types) do total = total + c[t] end
    if total < 0.02 then self.active[index] = nil; self.cells[index] = nil end
  end
end

function Materials:seed(arenaId)
  if arenaId == "foundry" then
    for i=1,12 do self:deposit(love.math.random(100,1180), love.math.random(90,630), i%2==0 and "oil" or "metal", 0.7, "neutral", love.math.random(20,55)) end
  elseif arenaId == "archive" then
    for i=1,14 do self:deposit(love.math.random(80,1200), love.math.random(80,640), i%3==0 and "brine" or "water", 0.75, "neutral", love.math.random(30,70)) end
  else
    for i=1,13 do self:deposit(love.math.random(90,1190), love.math.random(80,640), i%3==0 and "acid" or "resin", 0.65, "neutral", love.math.random(25,60)) end
  end
end

function Materials:draw(opacity)
  opacity = opacity or 1
  for index in pairs(self.active) do
    local c = self.cells[index]
    local x, y, s = c.cx*self.cellSize, c.cy*self.cellSize, self.cellSize
    for _, t in ipairs(types) do
      local amount = c[t]
      if amount > 0.04 then
        local color = C.colors[t] or C.colors.text
        love.graphics.setColor(color[1], color[2], color[3], color[4] * U.clamp(amount, 0.12, 0.85) * opacity)
        if t == "steam" then
          love.graphics.circle("fill", x+s/2, y+s/2, s*(0.35+amount*0.25))
        else
          love.graphics.rectangle("fill", x+1, y+1, s-2, s-2, t=="ice" and 3 or 1)
        end
      end
    end
    if (c.fire > 0.12 or c.acid > 0.20) and self.time < c.armedAt then
      love.graphics.setColor(C.colors.danger[1], C.colors.danger[2], C.colors.danger[3], 0.85)
      love.graphics.rectangle("line", x+2, y+2, s-4, s-4)
    end
  end
end

return Materials
