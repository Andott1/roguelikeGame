local Audio = {}
Audio.__index = Audio

local function tone(frequency, duration, volume, wave)
  local rate = 22050
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i=0,samples-1 do
    local t = i/rate
    local env = math.max(0, 1-t/duration)
    local s
    if wave == "square" then s = math.sin(2*math.pi*frequency*t) >= 0 and 1 or -1 else s = math.sin(2*math.pi*frequency*t) end
    data:setSample(i, s * env * volume)
  end
  return love.audio.newSource(data, "static")
end

function Audio.new(settings)
  local self = setmetatable({settings=settings or {}, muted=false}, Audio)
  local ok = pcall(function()
    self.sounds = {
      select=tone(520,0.07,0.18),
      buy=tone(720,0.10,0.18),
      hit=tone(150,0.04,0.10,"square"),
      hurt=tone(90,0.14,0.20,"square"),
      level=tone(880,0.18,0.16),
      overload=tone(65,0.28,0.22,"square"),
      boss=tone(48,0.45,0.25,"square"),
      win=tone(660,0.35,0.16),
    }
  end)
  if not ok then self.sounds = {} end
  return self
end

function Audio:play(id, pitch)
  local source = self.sounds[id]
  if not source or self.muted then return end
  local clone = source:clone()
  clone:setVolume((self.settings.effects or 0.75) * (self.settings.master or 0.75))
  clone:setPitch(pitch or 1)
  clone:play()
end

return Audio

