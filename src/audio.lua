local Audio = {}
Audio.__index = Audio

local TAU=math.pi*2

local function clamp(value,minimum,maximum)
  return math.max(minimum,math.min(maximum,value))
end

local function synthEffect(duration,volume,frequencies,noiseAmount,shape,chirp)
  local rate=16000
  local samples=math.floor(rate*duration)
  local data=love.sound.newSoundData(samples,rate,16,1)
  local seed=173
  for i=0,samples-1 do
    local t=i/rate
    local progress=t/duration
    local attack=math.min(1,t*90)
    local env=attack*(1-progress)^2
    local sample=0
    for band,frequency in ipairs(frequencies) do
      local f=frequency*(1+(chirp or 0)*progress)
      local phase=math.sin(TAU*f*t)
      if shape=="square" and band==1 then phase=phase>=0 and 1 or -1 end
      sample=sample+phase/(band^0.7)
    end
    seed=(seed*48271)%2147483647
    local noise=(seed/1073741823.5-1)*(noiseAmount or 0)
    data:setSample(i,clamp((sample/math.max(1,#frequencies)+noise)*env*volume,-1,1))
  end
  return love.audio.newSource(data,"static")
end

local arenaRoots={foundry=55.00,archive=49.00,garden=58.27}

local function musicLayer(root,kind)
  local rate=11025
  local duration=8
  local samples=rate*duration
  local data=love.sound.newSoundData(samples,rate,16,1)
  local chordRatios={1,1.12246,0.89090,0.94387}
  local seed=kind:byte(1)*97
  for i=0,samples-1 do
    local t=i/rate
    local chord=root*chordRatios[math.floor(t/2)%#chordRatios+1]
    local edge=math.min(1,t/0.035,(duration-t)/0.035)
    local sample=0
    if kind=="bed" then
      local tremolo=0.84+0.16*math.sin(TAU*0.25*t)
      sample=(math.sin(TAU*chord*t)+0.42*math.sin(TAU*chord*1.5*t)+0.26*math.sin(TAU*chord*2*t))*0.15*tremolo
      sample=sample+math.sin(TAU*(chord*4.01)*t+math.sin(t*0.7))*0.025
    elseif kind=="pulse" then
      local beat=(t*2)%1
      local hit=math.exp(-beat*10)
      local offbeat=((t*4+0.5)%1)
      sample=math.sin(TAU*(chord*0.50)*t)*hit*0.32
      sample=sample+math.sin(TAU*(chord*3)*t)*math.exp(-offbeat*16)*0.07
    elseif kind=="pressure" then
      local beat=(t*4)%1
      local hit=math.exp(-beat*13)
      seed=(seed*48271)%2147483647
      local noise=seed/1073741823.5-1
      sample=noise*hit*0.16+math.sin(TAU*(chord*2.02)*t)*hit*0.13
      sample=sample+math.sin(TAU*(chord*5.03)*t+math.sin(t*3))*0.025
    else
      local beat=(t*1.5)%1
      local hit=math.exp(-beat*8)
      sample=math.sin(TAU*(chord*0.25)*t)*0.25
      sample=sample+math.sin(TAU*(chord*0.3535)*t)*0.16
      sample=sample+math.sin(TAU*(chord*1.01)*t)*hit*0.14
    end
    data:setSample(i,clamp(sample*edge,-0.72,0.72))
  end
  local source=love.audio.newSource(data,"static")
  source:setLooping(true)
  source:setVolume(0)
  return source
end

function Audio.new(settings)
  local self=setmetatable({settings=settings or {},muted=false,sounds={},music={},cooldowns={}},Audio)
  local ok=pcall(function()
    self.sounds={
      select=synthEffect(0.08,0.28,{520,780},0.00,"sine",0.08),
      buy=synthEffect(0.16,0.30,{360,720,1080},0.01,"sine",0.18),
      install=synthEffect(0.11,0.27,{280,560,840},0.02,"sine",0.10),
      remove=synthEffect(0.09,0.22,{420,210},0.01,"square",-0.28),
      cast=synthEffect(0.08,0.15,{240,480},0.03,"sine",0.30),
      charge=synthEffect(0.24,0.20,{150,225,450},0.025,"sine",0.62),
      enemy_attack=synthEffect(0.13,0.27,{92,184,276},0.20,"square",0.18),
      boss_slam=synthEffect(0.42,0.38,{48,72,96},0.30,"square",-0.20),
      hit=synthEffect(0.055,0.18,{105},0.42,"square",-0.25),
      reaction=synthEffect(0.20,0.28,{180,360,540},0.08,"sine",0.34),
      pickup=synthEffect(0.075,0.20,{740,1110},0.00,"sine",0.15),
      ward=synthEffect(0.18,0.30,{330,495,990},0.02,"sine",0.16),
      hurt=synthEffect(0.18,0.34,{82,123},0.25,"square",-0.18),
      danger=synthEffect(0.22,0.33,{72,108},0.10,"square",0.02),
      level=synthEffect(0.26,0.25,{440,660,880},0.00,"sine",0.32),
      overload=synthEffect(0.32,0.34,{62,124,248},0.16,"square",-0.10),
      boss=synthEffect(0.52,0.38,{46,69,92},0.18,"square",-0.04),
      win=synthEffect(0.55,0.28,{330,495,660,990},0.00,"sine",0.24),
    }
  end)
  if not ok then self.sounds={} end
  return self
end

function Audio:ensureMusic(arena)
  arena=arenaRoots[arena] and arena or "foundry"
  if self.music[arena]~=nil then return self.music[arena] or nil end
  local pack
  local ok=pcall(function()
    local root=arenaRoots[arena]
    pack={bed=musicLayer(root,"bed"),pulse=musicLayer(root,"pulse"),pressure=musicLayer(root,"pressure"),boss=musicLayer(root,"boss")}
    for _,source in pairs(pack) do source:play() end
  end)
  self.music[arena]=ok and pack or false
  return ok and pack or nil
end

function Audio:update(dt,state,arena,combat,previousState)
  for id,time in pairs(self.cooldowns) do self.cooldowns[id]=math.max(0,time-dt) end
  if self.muted then return end
  local pack=self:ensureMusic(arena)
  if not pack then return end
  local mode=state
  if state=="pause" or state=="levelup" or (state=="help" and previousState=="combat") then mode="combat" end
  local targets={bed=0.18,pulse=0,pressure=0,boss=0}
  if mode=="forge" then targets.bed,targets.pulse=0.16,0.10
  elseif mode=="combat" then
    local enemyPressure=combat and math.min(1,#combat.enemies/90) or 0
    local wavePressure=combat and math.min(1,((combat.run.wave or 1)-1)/11) or 0
    local pressure=clamp(enemyPressure*0.55+wavePressure*0.45,0,1)
    targets.bed=0.15
    targets.pulse=0.09+pressure*0.13
    targets.pressure=0.02+pressure*0.15
    if combat and combat.boss and combat.boss.hp>0 then targets.bed,targets.pulse,targets.pressure,targets.boss=0.07,0.05,0.03,0.25 end
    if state=="pause" or state=="levelup" then for id,value in pairs(targets) do targets[id]=value*0.45 end end
  elseif mode=="result" then targets.bed,targets.pulse=0.20,0.035
  elseif mode=="title" or mode=="setup" or mode=="codex" or mode=="settings" or mode=="help" then targets.bed,targets.pulse=0.20,0.025 end
  local gain=(self.settings.master or 0.75)*(self.settings.music or 0.45)
  for arenaId,cached in pairs(self.music) do
    if cached then
      for id,source in pairs(cached) do
        local target=arenaId==arena and (targets[id] or 0)*gain or 0
        source:setVolume(source:getVolume()+(target-source:getVolume())*math.min(1,dt*3.5))
        if not source:isPlaying() then source:play() end
      end
    end
  end
end

function Audio:play(id,pitch)
  local source=self.sounds[id]
  if not source or self.muted or (self.settings.master or 0.75)<=0 or (self.settings.effects or 0.75)<=0 then return end
  local minimumGap=({cast=0.045,charge=0.12,enemy_attack=0.08,boss_slam=0.18,hit=0.05,pickup=0.045,reaction=0.10,danger=0.18})[id] or 0.025
  if (self.cooldowns[id] or 0)>0 then return end
  self.cooldowns[id]=minimumGap
  local clone=source:clone()
  clone:setVolume((self.settings.effects or 0.75)*(self.settings.master or 0.75))
  clone:setPitch(pitch or 1)
  clone:play()
end

function Audio:stop()
  for _,pack in pairs(self.music) do if pack then for _,source in pairs(pack) do source:stop() end end end
  love.audio.stop()
end

return Audio
