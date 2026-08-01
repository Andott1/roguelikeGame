local U = {}

function U.clamp(v, lo, hi)
  return math.max(lo, math.min(hi, v))
end

function U.lerp(a, b, t)
  return a + (b - a) * t
end

function U.distance2(x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  return dx * dx + dy * dy
end

function U.length(x, y)
  return math.sqrt(x * x + y * y)
end

function U.normalize(x, y)
  local d = U.length(x, y)
  if d < 0.0001 then return 0, 0 end
  return x / d, y / d
end

function U.angleTo(x1, y1, x2, y2)
  return math.atan2(y2 - y1, x2 - x1)
end

function U.copy(value)
  if type(value) ~= "table" then return value end
  local out = {}
  for k, v in pairs(value) do out[U.copy(k)] = U.copy(v) end
  return out
end

function U.contains(list, value)
  for i, v in ipairs(list) do if v == value then return true, i end end
  return false
end

function U.removeValue(list, value)
  local found, index = U.contains(list, value)
  if found then table.remove(list, index) end
  return found
end

function U.shuffle(list)
  for i = #list, 2, -1 do
    local j = love.math.random(i)
    list[i], list[j] = list[j], list[i]
  end
  return list
end

function U.weighted(items, weightFn)
  local total = 0
  for _, item in ipairs(items) do total = total + math.max(0, weightFn(item)) end
  if total <= 0 then return items[love.math.random(#items)] end
  local roll = love.math.random() * total
  for _, item in ipairs(items) do
    roll = roll - math.max(0, weightFn(item))
    if roll <= 0 then return item end
  end
  return items[#items]
end

function U.rectContains(rect, x, y)
  return rect and x >= rect.x and y >= rect.y and x <= rect.x + rect.w and y <= rect.y + rect.h
end

function U.round(v, places)
  local p = 10 ^ (places or 0)
  return math.floor(v * p + 0.5) / p
end

function U.formatTime(seconds)
  seconds = math.max(0, math.ceil(seconds))
  return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

function U.sign(v)
  return v < 0 and -1 or (v > 0 and 1 or 0)
end

function U.pointSegmentDistance(px, py, x1, y1, x2, y2)
  local vx, vy = x2 - x1, y2 - y1
  local wx, wy = px - x1, py - y1
  local c2 = vx * vx + vy * vy
  if c2 <= 0.0001 then return U.length(px - x1, py - y1) end
  local t = U.clamp((wx * vx + wy * vy) / c2, 0, 1)
  return U.length(px - (x1 + t * vx), py - (y1 + t * vy))
end

function U.stablePairs(tbl)
  local keys = {}
  for k in pairs(tbl) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  local i = 0
  return function()
    i = i + 1
    local key = keys[i]
    if key ~= nil then return key, tbl[key] end
  end
end

return U

