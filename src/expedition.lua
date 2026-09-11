local D=require("src.data").expedition
local U=require("src.util")
local Save=require("src.save")
local Map=require("src.expedition_map")
local E={}
E.__index=E

local active={field=true,evacuation=true,intro=true,boss=true}
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<1e12 end

function E.new(game)
  return setmetatable({game=game,phase="setup",seed=1729,focus=1,accumulator=0},E)
end

function E.snapshot(run)
  return {rulesVersion=D.rulesVersion,skeletonVersion=D.skeletonVersion,
    phase=run.phase,run=U.copy(run)}
end

function E:write(snapshot)
  local ok,saved,reason=pcall(Save.writeExpedition,snapshot)
  if not ok or not saved then
    self.error="Checkpoint could not be saved. Retry before leaving. "..tostring(ok and reason or saved)
    return false
  end
  self.error=nil
  return true
end

function E:enter(run)
  self.run=run
  self.phase=run.phase
  self.focus=1
  self.paused=false
  self.departConfirm=false
  self.accumulator=0
  self.notice=nil
end

function E:start(seed)
  seed=math.floor(tonumber(seed) or self.seed)
  if not finite(seed) or seed<0 or seed>2147483646 then self.error="Use a seed from 0 to 2147483646."; return false end
  local rng=love.math.newRandomGenerator(seed)
  local weather=U.copy(D.weather)
  for i=#weather,2,-1 do local j=rng:random(i); weather[i],weather[j]=weather[j],weather[i] end
  local x,y=Map.point(1,D.map.spawn)
  local run={phase="field",seed=seed,weather=weather,weatherRng=rng:getState(),front=1,
    fieldTime=0,phaseTime=0,activeTime=0,player={x=x,y=y,hp=D.maxHP,maxHP=D.maxHP,ward=D.maxWard,maxWard=D.maxWard,facing=1},
    cleared={},closed={},visited={},projectiles={},telegraphs={},shotClock=0,
    -- Build/economy fields are placeholders, carried through checkpoints unchanged.
    build={{id="needle",rank=1,rarity="Common"}},aether=0,xp=0,siteState={}}
  local snapshot=E.snapshot(run)
  if not self:write(snapshot) then return false end
  self:enter(run)
  self.checkpoint=U.copy(snapshot)
  return true
end

function E.valid(snapshot)
  if type(snapshot)~="table" or snapshot.rulesVersion~=D.rulesVersion or snapshot.skeletonVersion~=D.skeletonVersion then return false end
  local r=snapshot.run
  if type(r)~="table" or (snapshot.phase~="field" and snapshot.phase~="shelter") or r.phase~=snapshot.phase then return false end
  if not finite(r.front) or r.front%1~=0 or r.front<1 or r.front>3 or (r.phase=="shelter" and r.front==3) then return false end
  if not finite(r.seed) or type(r.weather)~="table" or #r.weather~=3 or type(r.weatherRng)~="string" then return false end
  local seen={}
  for _,w in ipairs(r.weather) do if not U.contains(D.weather,w) or seen[w] then return false end; seen[w]=true end
  local p=r.player
  if type(p)~="table" then return false end
  for _,key in ipairs({"x","y","hp","maxHP","ward","maxWard","facing"}) do if not finite(p[key]) then return false end end
  if p.hp<=0 or p.maxHP<=0 or p.hp>p.maxHP or p.ward<0 or p.ward>p.maxWard then return false end
  if not Map.walkable(r.front,p.x,p.y,D.radius,r.phase=="shelter") then return false end
  for _,key in ipairs({"fieldTime","phaseTime","activeTime","shotClock","aether","xp"}) do
    if not finite(r[key]) or r[key]<0 then return false end
  end
  if r.phase=="field" and (r.fieldTime~=0 or r.phaseTime~=0) then return false end
  for _,key in ipairs({"cleared","closed","visited","projectiles","telegraphs","build","siteState"}) do if type(r[key])~="table" then return false end end
  if #r.projectiles~=0 or #r.telegraphs~=0 then return false end
  for i=1,r.front-1 do if not r.cleared[i] or not r.closed[i] then return false end end
  if r.phase=="shelter" and not r.cleared[r.front] then return false end
  return true
end

function E:continue()
  local snapshot=Save.loadExpedition()
  if not E.valid(snapshot) then
    self.error="No compatible expedition checkpoint. Legacy saves are separate."
    return false
  end
  self:enter(U.copy(snapshot.run))
  self.checkpoint=U.copy(snapshot)
  self.error=nil
  return true
end

function E:saveCheckpoint()
  if self.phase=="setup" then return true end
  local snapshot=self.phase=="result" and E.snapshot(self.run) or self.checkpoint
  if not snapshot then self.error="No checkpoint available."; return false end
  return self:write(snapshot)
end

function E:leave()
  if not self:saveCheckpoint() then return false end
  self.game.state="title"
  return true
end

function E:finish(won,cause)
  if self.phase=="result" then return end
  self.run.phase="result"
  self.run.result={won=won,cause=cause,front=self.run.front,time=self.run.activeTime}
  self.run.projectiles={}; self.run.telegraphs={}
  self.phase="result"; self.paused=false; self.focus=1; self.checkpoint=nil; self.run.boss=nil
  -- A terminal tombstone supersedes the resumable checkpoint without touching legacy saves.
  self:saveCheckpoint()
end

function E:damage(amount)
  if not active[self.phase] or self.phase=="intro" or self.paused then return end
  local p=self.run.player
  local absorbed=math.min(p.ward,amount)
  p.ward=p.ward-absorbed
  p.hp=math.max(0,p.hp-(amount-absorbed))
  if p.hp<=0 then self:finish(false,"Caught by the gate warden") end
end

function E:beginBoss()
  local r=self.run
  r.player.x,r.player.y=Map.point(r.front,D.map.entry)
  r.projectiles={}; r.telegraphs={}; r.phase="intro"; r.phaseTime=0
  local x,y=Map.point(r.front,D.map.boss)
  r.boss={x=x,y=y,hp=D.sectors[r.front].hp,maxHP=D.sectors[r.front].hp,clock=0,elapsed=0,attack=0}
  self.phase="intro"
end

function E:clearBoss()
  local r=self.run
  if self.phase~="boss" or r.player.hp<=0 or r.cleared[r.front] then return end
  r.cleared[r.front]=true
  r.projectiles={}; r.telegraphs={}; r.boss=nil
  if r.front==3 then self:finish(true,"All three gates cleared"); return end
  r.player.hp=math.min(r.player.maxHP,r.player.hp+r.player.maxHP*0.15)
  r.phase="shelter"; r.phaseTime=0; self.phase="shelter"; self.focus=1
  self.checkpoint=E.snapshot(r)
  self:saveCheckpoint()
end

function E:depart()
  if self.phase~="shelter" then return false end
  local nextRun=U.copy(self.run)
  nextRun.closed[nextRun.front]=true
  nextRun.front=nextRun.front+1
  nextRun.phase="field"; nextRun.fieldTime=0; nextRun.phaseTime=0; nextRun.shotClock=0
  nextRun.player.x,nextRun.player.y=Map.point(nextRun.front,D.map.spawn)
  local snapshot=E.snapshot(nextRun)
  -- Commit the next checkpoint before retiring the current safe shelter.
  if not self:write(snapshot) then return false end
  self:enter(nextRun); self.checkpoint=U.copy(snapshot)
  return true
end

function E:weatherStage()
  if not self.run or self.phase~="field" then return "Front resolved" end
  local t=self.run.fieldTime
  return t<90 and "Exploration" or t<120 and "Weather warning" or "Severe weather window"
end

function E:input()
  local x,y=0,0
  if love.keyboard.isDown("a","left") then x=x-1 end
  if love.keyboard.isDown("d","right") then x=x+1 end
  if love.keyboard.isDown("w","up") then y=y-1 end
  if love.keyboard.isDown("s","down") then y=y+1 end
  for _,pad in ipairs(love.joystick.getJoysticks()) do
    if pad:isGamepad() then
      local ax,ay=pad:getGamepadAxis("leftx"),pad:getGamepadAxis("lefty")
      if U.length(ax,ay)>0.2 then x,y=ax,ay end
      if pad:isGamepadDown("dpleft") then x=x-1 end
      if pad:isGamepadDown("dpright") then x=x+1 end
      if pad:isGamepadDown("dpup") then y=y-1 end
      if pad:isGamepadDown("dpdown") then y=y+1 end
    end
  end
  if U.length(x,y)>1 then x,y=U.normalize(x,y) end
  return {x=x,y=y}
end

function E:update(dt,input)
  if self.paused or not active[self.phase] then return end
  input=input or self:input()
  self.accumulator=self.accumulator+dt
  while self.accumulator>=1/60 do
    self.accumulator=self.accumulator-1/60
    self:step(1/60,input)
    if not active[self.phase] then self.accumulator=0; break end
  end
end

function E:step(dt,input)
  local r=self.run
  if not active[self.phase] or self.paused then return end
  if r.player.hp<=0 then self:finish(false,"Vitality depleted"); return end
  local p=r.player
  r.activeTime=r.activeTime+dt
  r.phaseTime=r.phaseTime+dt
  if self.phase~="intro" then
    local mx,my=input.x or 0,input.y or 0
    if U.length(mx,my)>1 then mx,my=U.normalize(mx,my) end
    Map.move(r.front,p,mx*D.speed*dt,my*D.speed*dt,self.phase=="boss")
    if mx~=0 then p.facing=mx>0 and 1 or -1 end
  end
  if self.phase=="field" then
    r.fieldTime=math.min(D.fieldDuration,r.fieldTime+dt)
    for i,site in ipairs(D.map.sites) do
      local sx,sy=Map.point(r.front,site)
      if U.distance2(p.x,p.y,sx,sy)<64^2 then r.visited[r.front..":"..i]=true end
    end
    if r.fieldTime>=D.fieldDuration then self.phase="evacuation"; r.phase="evacuation"; r.phaseTime=0 end
  elseif self.phase=="evacuation" then
    if r.phaseTime>=D.transitionDuration then self:beginBoss() end
  elseif self.phase=="intro" then
    if r.phaseTime>=D.introDuration then self.phase="boss"; r.phase="boss"; r.phaseTime=0 end
  elseif self.phase=="boss" then self:updateBoss(dt) end
end

function E:updateBoss(dt)
  local r,p=self.run,self.run.player
  local b=r.boss
  b.elapsed=b.elapsed+dt; b.clock=b.clock+dt
  -- Resolve hostile damage before outgoing shots or a clear in the same tick.
  for i=#r.telegraphs,1,-1 do
    local t=r.telegraphs[i]; t.time=t.time-dt
    if t.time<=0 then
      local hit=t.kind=="circle" and U.distance2(p.x,p.y,t.x,t.y)<(t.radius+D.radius)^2
      if t.kind=="lane" then hit=math.abs(p.y-t.y)<t.radius+D.radius end
      table.remove(r.telegraphs,i)
      if hit then self:damage(D.placeholder.damageToPlayer) end
      if self.phase=="result" then return end
    end
  end
  local interval=D.placeholder.attackInterval*(b.elapsed>=90 and 0.75 or 1)
  if b.clock>=interval then
    b.clock=b.clock-interval; b.attack=b.attack+1
    local lane=r.front>=2 and b.attack%3==0
    r.telegraphs[#r.telegraphs+1]={kind=lane and "lane" or "circle",x=p.x,y=p.y,
      radius=lane and 28 or D.placeholder.blastRadius,time=D.placeholder.warning}
    if self.game.audio then self.game.audio:play("danger") end
  end
  r.shotClock=math.max(0,r.shotClock-dt)
  if r.shotClock<=0 and U.distance2(p.x,p.y,b.x,b.y)<=D.placeholder.range^2 then
    local nx,ny=U.normalize(b.x-p.x,b.y-p.y)
    r.projectiles[#r.projectiles+1]={x=p.x,y=p.y,vx=nx*D.placeholder.shotSpeed,vy=ny*D.placeholder.shotSpeed,life=1}
    r.shotClock=D.placeholder.cooldown
  end
  for i=#r.projectiles,1,-1 do
    local shot=r.projectiles[i]
    shot.x=shot.x+shot.vx*dt; shot.y=shot.y+shot.vy*dt; shot.life=shot.life-dt
    if U.distance2(shot.x,shot.y,b.x,b.y)<30^2 then
      b.hp=math.max(0,b.hp-D.placeholder.damage)
      table.remove(r.projectiles,i)
    elseif shot.life<=0 then table.remove(r.projectiles,i) end
  end
  if b.hp<=0 then self:clearBoss() end
end

function E:actions()
  if self.phase=="setup" then return {"start","continue","seed","title"} end
  if self.phase=="result" then return {"title"} end
  if self.phase=="shelter" then return self.departConfirm and {"confirm","cancel"} or {"depart","save","title"} end
  if self.paused then return {"resume","save","title"} end
  return {}
end

function E:action(id)
  -- Ignore clicks belonging to the preceding frame/state.
  if not U.contains(self:actions(),id) then return end
  if id=="start" then self:start(self.seed)
  elseif id=="continue" then self:continue()
  elseif id=="seed" then self.seed=(self.seed+1)%2147483647; self.focus=3; self.seedEditing=false
  elseif id=="title" then self:leave()
  elseif id=="resume" then self.paused=false; self.focus=1
  elseif id=="save" then if self:saveCheckpoint() then self.notice="Checkpoint saved." end
  elseif id=="depart" then self.departConfirm=true; self.focus=1
  elseif id=="cancel" then self.departConfirm=false; self.focus=1
  elseif id=="confirm" then self:depart() end
end

function E:keypressed(key)
  if key=="escape" then
    if self.phase=="setup" or self.phase=="result" then self:leave()
    elseif self.departConfirm then self.departConfirm=false
    elseif active[self.phase] then self.paused=not self.paused; self.focus=1 end
    return
  end
  local actions=self:actions()
  if self.phase=="setup" and actions[self.focus]=="seed" then
    if key:match("^%d$") then
      local value=tonumber((self.seedEditing and tostring(self.seed) or "")..key)
      if value<=2147483646 then self.seed=value; self.seedEditing=true end
      return
    elseif key=="backspace" then
      self.seed=tonumber(tostring(self.seed):sub(1,-2)) or 0; self.seedEditing=true; return
    end
  end
  if #actions>0 then
    self.seedEditing=false
    if key=="up" then self.focus=(self.focus-2)%#actions+1
    elseif key=="down" or key=="tab" then self.focus=self.focus%#actions+1
    elseif key=="return" or key=="space" then self:action(actions[self.focus]) end
  end
end

function E:gamepadpressed(button)
  local keys={a="return",b="escape",start="escape",dpup="up",dpdown="down"}
  if keys[button] then self:keypressed(keys[button]) end
end

return E
