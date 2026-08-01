local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local Materials = require("src.materials")
local UI = require("src.ui")

local Combat = {}
Combat.__index = Combat

local function entryId(entry) return type(entry)=="table" and entry.id or entry end

function Combat.new(game, run)
  local self = setmetatable({
    game=game, run=run, materials=Materials.new(), enemies={}, projectiles={}, enemyProjectiles={}, pickups={}, telegraphs={}, particles={}, floaters={},
    spawnClock=0, bossClock=0, elapsed=0, timeLeft=0, overtime=0, boss=nil, bossSpawned=false, active=true, stats={kills=0,damage=0,reactions={},surgeOverloads=0},
    shake=0, ring=1,
  }, Combat)
  self.materials:seed(run.arena)
  self.materials.armMultiplier=game.profile.settings.dangerArm or 1
  self:refreshFoci()
  self:startWave(run.wave or 1)
  return self
end

function Combat:refreshFoci()
  for _, focus in ipairs(self.run.foci) do
    local data = Data.foci[focus.id]
    focus.mana = focus.mana or data.reservoir
    focus.strain = focus.strain or 0
    focus.cooldown = focus.cooldown or love.math.random()*0.3
    focus.castCount = focus.castCount or 0
    focus.overload = focus.overload or 0
    focus.compiled = Formula.compile(focus.runes, data, self.run.player.stats)
  end
end

function Combat:startWave(wave)
  self.run.wave = wave
  self.elapsed = 0
  self.timeLeft = C.standardSurgeDurations[wave] or 90
  if self.run.mode == "daily" then self.timeLeft = self.timeLeft * 0.9 end
  self.overtime = 0
  self.spawnClock = 0
  self.bossClock = 0
  self.boss = nil
  self.bossSpawned = false
  self.active = true
  self.stats.surgeOverloads = 0
  self.enemies = {}
  self.projectiles = {}
  self.enemyProjectiles = {}
  self.telegraphs = {}
  if wave >= 9 then self.ring = 3 elseif wave >= 5 then self.ring = 2 else self.ring = 1 end
  local p = self.run.player
  p.x, p.y = C.virtualWidth/2, C.virtualHeight/2
  p.ward = math.min(p.maxWard, p.ward + p.maxWard*0.4)
  p.invuln = 1.2
  self:refreshFoci()
  self.game.audio:play((wave==4 or wave==8 or wave==12) and "boss" or "select", 0.8 + wave*0.02)
end

function Combat:arenaBounds()
  local expand = self.ring == 1 and 150 or (self.ring == 2 and 70 or 20)
  return expand, 52 + expand*0.25, C.virtualWidth-expand, C.virtualHeight-30-expand*0.25
end

function Combat:enemyPool()
  local wave = self.run.wave
  local maxIndex = math.min(#Data.enemyOrder, 2 + math.floor(wave*0.9))
  local pool = {}
  for i=1,maxIndex do pool[#pool+1] = Data.enemyOrder[i] end
  if wave >= 9 then
    local preferred = self:counterSpecialist()
    pool[#pool+1] = preferred
  end
  return pool
end

function Combat:counterSpecialist()
  local counts = {storm=0,ember=0,frost=0,other=0}
  for _, f in ipairs(self.run.foci) do
    local e = f.compiled and f.compiled.element
    if counts[e] ~= nil then counts[e]=counts[e]+1 else counts.other=counts.other+1 end
  end
  if counts.storm >= 2 then return "bailiff" end
  if counts.ember >= 2 then return "leech" end
  if counts.frost >= 2 then return "thaw" end
  return self.run.wave % 2 == 0 and "null" or "vapor"
end

function Combat:spawnEnemy(id, x, y, elite)
  if #self.enemies >= C.maxEnemies then return end
  local data = Data.enemies[id]
  if not data then return end
  if not x then
    local left, top, right, bottom = self:arenaBounds()
    local side = love.math.random(4)
    if side==1 then x,y=left,love.math.random(math.floor(top),math.floor(bottom))
    elseif side==2 then x,y=right,love.math.random(math.floor(top),math.floor(bottom))
    elseif side==3 then x,y=love.math.random(math.floor(left),math.floor(right)),top
    else x,y=love.math.random(math.floor(left),math.floor(right)),bottom end
  end
  local temper = self.run.temper or 0
  local endless=1+(self.run.endlessLoop or 0)*0.38
  local hpScale = (1 + (self.run.wave-1)*0.17 + temper*0.10)*endless*(self.game.profile.settings.enemyHealth or 1)
  local damageScale = (1 + (self.run.wave-1)*0.055 + temper*0.08)*(1+(self.run.endlessLoop or 0)*0.15)*(self.game.profile.settings.enemyDamage or 1)
  local e = {
    id=id,data=data,x=x,y=y,hp=data.hp*hpScale*(elite and 2.2 or 1),maxHp=data.hp*hpScale*(elite and 2.2 or 1),
    speed=data.speed*(1+temper*0.025)*(self.game.profile.settings.enemySpeed or 1),radius=data.radius*(elite and 1.25 or 1),damage=data.damage*damageScale,
    elite=elite,behavior=data.behavior,wet=0,frozen=0,acid=0,hitFlash=0,contactClock=0,skillClock=love.math.random()*2,
    modifier=elite and ({"armored","catalytic","echoing","warded","gravitic","divided"})[love.math.random(6)] or nil,
    lastFocus=nil,nullStacks=0,charge=0,
  }
  self.enemies[#self.enemies+1] = e
  return e
end

function Combat:spawnBoss(scale)
  local arena = Data.arenas[self.run.arena]
  local id = arena.boss
  local data = Data.bosses[id]
  local hpScale = scale or 1
  local temper = self.run.temper or 0
  local boss = {
    id=id,data=data,x=C.virtualWidth/2,y=105,radius=46 + 18*hpScale,
    hp=data.hp*hpScale*(1+temper*0.16),maxHp=data.hp*hpScale*(1+temper*0.16),damage=18*(1+temper*0.1),
    speed=26,skillClock=1.5,phase=1,isBoss=true,hitFlash=0,wet=0,frozen=0,acid=0,
  }
  self.enemies[#self.enemies+1] = boss
  self.boss, self.bossSpawned = boss, true
  self.game.audio:play("boss", hpScale)
end

function Combat:update(dt)
  if not self.active then return end
  dt = dt * (self.game.profile.settings.gameSpeed or 1)
  self.elapsed = self.elapsed + dt
  self.timeLeft = self.timeLeft - dt
  local p = self.run.player
  p.invuln = math.max(0, (p.invuln or 0)-dt)
  p.wardDelay = math.max(0, (p.wardDelay or 0)-dt)
  if p.wardDelay <= 0 then p.ward = math.min(p.maxWard,p.ward+8*dt) end
  self:updatePlayer(dt)
  self:updateDirector(dt)
  self:updateFoci(dt)
  self:updateProjectiles(dt)
  self:updateEnemies(dt)
  self:updateEnemyProjectiles(dt)
  self:updateTelegraphs(dt)
  self:updatePickups(dt)
  self.materials:update(dt, function(x,y,radius,damage,owner,cause) self:fieldDamage(x,y,radius,damage,owner,cause) end)
  self:updateEffects(dt)
  self:checkWaveEnd(dt)
end

function Combat:updatePlayer(dt)
  local p = self.run.player
  local dx, dy = 0, 0
  if love.keyboard.isDown("a","left") then dx=dx-1 end
  if love.keyboard.isDown("d","right") then dx=dx+1 end
  if love.keyboard.isDown("w","up") then dy=dy-1 end
  if love.keyboard.isDown("s","down") then dy=dy+1 end
  local js = love.joystick.getJoysticks()[1]
  if js and js:isGamepad() then
    local jx,jy=js:getGamepadAxis("leftx"),js:getGamepadAxis("lefty")
    if math.abs(jx)>0.18 or math.abs(jy)>0.18 then dx,dy=jx,jy end
  end
  dx,dy=U.normalize(dx,dy)
  p.moving = math.abs(dx)+math.abs(dy)>0
  local speed=p.speed*(1+(p.stats.speed or 0))
  local dominant = self.materials:dominant(p.x,p.y)
  if self.run.weaver=="orra" and (dominant=="water" or dominant=="brine") then speed=speed*0.8 end
  if dominant=="ice" then speed=speed*0.88 end
  local left,top,right,bottom=self:arenaBounds()
  p.x=U.clamp(p.x+dx*speed*dt,left+12,right-12)
  p.y=U.clamp(p.y+dy*speed*dt,top+12,bottom-12)
  p.aimX,p.aimY=love.mouse.getPosition()
  if js and js:isGamepad() then
    local ax,ay=js:getGamepadAxis("rightx"),js:getGamepadAxis("righty")
    if math.abs(ax)+math.abs(ay)>0.25 then p.aimX,p.aimY=p.x+ax*300,p.y+ay*300 end
  end
end

function Combat:updateDirector(dt)
  local wave=self.run.wave
  local bossWave=wave==4 or wave==8 or wave==12
  if bossWave and not self.bossSpawned then
    local threshold=wave==12 and 1 or (C.standardSurgeDurations[wave]*0.24)
    if self.elapsed>=threshold then self:spawnBoss(wave==4 and 0.35 or (wave==8 and 0.60 or 1.0)) end
  end
  local maxActive=math.min(C.maxEnemies,55+wave*45)
  self.spawnClock=self.spawnClock-dt
  if self.spawnClock<=0 and #self.enemies<maxActive then
    local pool=self:enemyPool()
    local count=1+math.floor(wave/4)
    for _=1,count do
      local id=pool[love.math.random(#pool)]
      local elite=wave>=4 and love.math.random()<math.min(0.09,0.01+wave*0.005)
      self:spawnEnemy(id,nil,nil,elite)
    end
    self.spawnClock=math.max(0.09,0.72-wave*0.045)
  end
end

function Combat:findTarget(focus, data)
  local p=self.run.player
  local best,bestScore=nil,math.huge
  if data.targeting=="cluster" then bestScore=-1 end
  for _,e in ipairs(self.enemies) do
    if e.hp>0 then
      local d2=U.distance2(p.x,p.y,e.x,e.y)
      local score=d2
      if data.targeting=="biased" then score=d2+U.distance2(p.aimX,p.aimY,e.x,e.y)*0.45 end
      if data.targeting=="material" then score=d2-self.materials:conductivity(e.x,e.y)*80000 end
      if data.targeting=="cluster" then
        local nearby=0
        for _,other in ipairs(self.enemies) do if U.distance2(e.x,e.y,other.x,other.y)<110*110 then nearby=nearby+1 end end
        score=nearby
        if score>bestScore then best,bestScore=e,score end
      elseif score<bestScore then best,bestScore=e,score end
    end
  end
  return best
end

function Combat:updateFoci(dt)
  local p=self.run.player
  for index,focus in ipairs(self.run.foci) do
    local data=Data.foci[focus.id]
    focus.mana=math.min(data.reservoir,focus.mana+data.charge*dt)
    focus.strain=math.max(0,focus.strain-data.cooling*(1+(p.stats.stability or 0))*dt)
    focus.cooldown=focus.cooldown-dt
    focus.overload=math.max(0,(focus.overload or 0)-dt)
    if focus.overload<=0 and focus.compiled.valid and focus.cooldown<=0 and focus.mana>=focus.compiled.mana then
      local target=self:findTarget(focus,data)
      if target or data.targeting=="self" or focus.compiled.form=="utility" then
        self:castFocus(focus,index,target)
        focus.mana=focus.mana-focus.compiled.mana
        focus.strain=focus.strain+focus.compiled.strain
        focus.castCount=focus.castCount+1
        local haste=1+(p.stats.haste or 0)
        focus.cooldown=(data.interval+data.reset/focus.compiled.repeatCount)/haste
        if focus.strain>=data.strainLimit*(1+(p.stats.stability or 0)) then self:overload(focus,index) end
      end
    end
  end
end

function Combat:castFocus(focus,index,target)
  local compiled=focus.compiled
  if compiled.condition=="sixth" and focus.castCount%6~=5 then return end
  local p=self.run.player
  local tx,ty=target and target.x or p.aimX,target and target.y or p.aimY
  if not tx then tx,ty=p.x+1,p.y end
  for repeatIndex=1,compiled.repeatCount do
    self:executeAction(p.x,p.y,tx,ty,compiled,index,repeatIndex)
  end
end

function Combat:executeAction(x,y,tx,ty,compiled,focusIndex,repeatIndex)
  local form=compiled.form
  local area=compiled.area
  if form=="needle" or form=="mortar" or form=="familiar" then
    local baseAngle=U.angleTo(x,y,tx,ty)+(compiled.vectors.spiral and ((self.elapsed*2.1)%6.28) or 0)
    for i=1,compiled.projectileCount do
      local spread=(i-(compiled.projectileCount+1)/2)*0.18
      local speed=form=="mortar" and 260 or (form=="familiar" and 190 or 520)
      self:spawnProjectile(x,y,baseAngle+spread,speed,compiled.damage,form=="mortar" and 0.65 or (form=="familiar" and 2.2 or 1.8),{
        radius=(form=="mortar" and 8 or 4)*area,element=compiled.element,pierce=compiled.pierce,seek=compiled.vectors.seek~=nil,returner=compiled.vectors["return"]~=nil,
        trigger=compiled.trigger,payload=compiled.payload,focusIndex=focusIndex,mortar=form=="mortar",area=area,color=self:elementColor(compiled.element),
      })
    end
  elseif form=="pulse" or form=="blade" then
    local radius=(form=="pulse" and 86 or 68)*area
    self:areaAction(x,y,radius,compiled.damage,compiled.element,focusIndex,compiled)
    self:burst(x,y,radius,self:elementColor(compiled.element),form=="blade" and 10 or 1)
  elseif form=="beam" then
    local angle=U.angleTo(x,y,tx,ty)
    local length=460*compiled.reach
    local ex,ey=x+math.cos(angle)*length,y+math.sin(angle)*length
    for _,e in ipairs(self.enemies) do
      if e.hp>0 and U.pointSegmentDistance(e.x,e.y,x,y,ex,ey)<e.radius+8*area then self:damageEnemy(e,compiled.damage,focusIndex,compiled.element,x,y,compiled) end
    end
    self.particles[#self.particles+1]={kind="line",x=x,y=y,x2=ex,y2=ey,life=0.14,maxLife=0.14,color=self:elementColor(compiled.element),width=8*area}
    self:applyUtilities(x,y,compiled.utilities,focusIndex)
  elseif form=="utility" then
    self:applyUtilities(x,y,compiled.utilities,focusIndex)
  end
end

function Combat:spawnProjectile(x,y,angle,speed,damage,life,extra)
  if #self.projectiles>=C.maxProjectiles then return end
  extra=extra or {}
  extra.x,extra.y=x,y
  extra.vx,extra.vy=math.cos(angle)*speed,math.sin(angle)*speed
  extra.damage,extra.life,extra.maxLife=damage,life,life
  extra.pierce=extra.pierce or 0
  extra.hit={}
  self.projectiles[#self.projectiles+1]=extra
end

function Combat:areaAction(x,y,radius,damage,element,focusIndex,compiled)
  for _,e in ipairs(self.enemies) do
    if e.hp>0 and U.distance2(x,y,e.x,e.y)<(radius+e.radius)^2 then self:damageEnemy(e,damage,focusIndex,element,x,y,compiled) end
  end
  self:applyElement(x,y,element,compiled and compiled.reactionPower or 1,focusIndex,radius*0.45)
  if compiled then self:applyUtilities(x,y,compiled.utilities,focusIndex) end
end

function Combat:applyUtilities(x,y,utilities,focusIndex)
  local p=self.run.player
  if utilities.ward then p.ward=math.min(p.maxWard,p.ward+utilities.ward*(focusIndex and 1 or 0.6)) end
  if utilities.repel then
    for _,e in ipairs(self.enemies) do
      local d2=U.distance2(x,y,e.x,e.y)
      if d2<130^2 then local nx,ny=U.normalize(e.x-x,e.y-y); e.x=e.x+nx*utilities.repel*0.25; e.y=e.y+ny*utilities.repel*0.25 end
    end
  end
  if utilities.magnetize then
    for _,a in ipairs(self.pickups) do local nx,ny=U.normalize(x-a.x,y-a.y); a.x=a.x+nx*utilities.magnetize*0.18; a.y=a.y+ny*utilities.magnetize*0.18 end
  end
  if utilities.transmute then self.materials:claim(x,y,90,"player") end
  if utilities.oil_bloom then self.materials:deposit(x,y,"oil",utilities.oil_bloom,"player",35) end
end

function Combat:elementColor(element)
  if element=="ember" then return C.colors.fire elseif element=="frost" then return C.colors.ice elseif element=="storm" then return {0.4,0.72,1,1}
  elseif element=="acid" then return C.colors.acid elseif element=="brine" then return C.colors.brine elseif element=="force" then return C.colors.brassLight end
  return C.colors.teal
end

function Combat:applyElement(x,y,element,power,focusIndex,radius)
  if not element then return end
  local events=self.materials:applyElement(x,y,element,power,"player",radius)
  for _,event in ipairs(events) do self:recordReaction(event) end
  if element=="storm" and self.materials:conductivity(x,y)>0.12 then
    local candidates={}
    for _,e in ipairs(self.enemies) do if e.hp>0 and (e.wet>0 or self.materials:conductivity(e.x,e.y)>0.12) and U.distance2(x,y,e.x,e.y)<190^2 then candidates[#candidates+1]=e end end
    table.sort(candidates,function(a,b) return U.distance2(x,y,a.x,a.y)<U.distance2(x,y,b.x,b.y) end)
    local lastX,lastY=x,y
    for i=1,math.min(4,#candidates) do
      local e=candidates[i]
      self:damageEnemy(e,5+2*self.run.wave,focusIndex,"storm",lastX,lastY,nil)
      self.particles[#self.particles+1]={kind="line",x=lastX,y=lastY,x2=e.x,y2=e.y,life=0.16,maxLife=0.16,color={0.45,0.75,1,1},width=3}
      lastX,lastY=e.x,e.y
    end
  end
end

function Combat:recordReaction(event)
  self.stats.reactions[event.id]=true
  self.run.stats.reactions[event.id]=true
  self.run.evidence[event.id]=true
  if event.id=="conduction" then self.run.evidence.storm=true elseif event.id=="freeze" then self.run.evidence.frost=true elseif event.id=="burning_oil" then self.run.evidence.ember=true elseif event.id=="corrosion" then self.run.evidence.acid=true end
  self.game.profile.codex.reactions[event.id]=true
  self.floaters[#self.floaters+1]={text=event.label,x=event.x,y=event.y,life=1.0,color=C.colors.brassLight}
end

function Combat:damageEnemy(e,damage,focusIndex,element,sourceX,sourceY,compiled)
  if e.hp<=0 then return end
  if e.behavior=="shield" and sourceX then
    local toSource=U.angleTo(e.x,e.y,sourceX,sourceY)
    local toPlayer=U.angleTo(e.x,e.y,self.run.player.x,self.run.player.y)
    if math.cos(toSource-toPlayer)>0.2 then damage=damage*0.55 end
  end
  if e.modifier=="armored" and not e.armorBroken then damage=damage*0.65; if e.hp<e.maxHp*0.55 then e.armorBroken=true end end
  if e.behavior=="null" and focusIndex then
    if e.lastFocus==focusIndex then e.nullStacks=math.min(5,e.nullStacks+1) else e.nullStacks=math.max(0,e.nullStacks-2) end
    e.lastFocus=focusIndex
    damage=damage*(1-0.10*e.nullStacks)
  end
  if e.acid>0 then damage=damage*(1+math.min(0.45,e.acid)) end
  e.hp=e.hp-damage
  e.hitFlash=0.08
  self.stats.damage=self.stats.damage+damage
  if element=="brine" then e.wet=4 end
  if element=="frost" then e.frozen=math.max(e.frozen,2.5) end
  if element=="acid" then e.acid=math.min(0.6,e.acid+0.12) end
  if element=="force" and sourceX then local nx,ny=U.normalize(e.x-sourceX,e.y-sourceY); e.x=e.x+nx*18; e.y=e.y+ny*18 end
  self:applyElement(e.x,e.y,element,compiled and compiled.reactionPower or 1,focusIndex,compiled and 18*compiled.area or 10)
  if e.hp>0 and e.modifier=="divided" and not e.divided and e.hp<=e.maxHp*0.5 then
    local oldMax=e.maxHp
    local partHp=e.hp*0.5
    e.divided=true
    e.hp=partHp
    e.maxHp=oldMax*0.25
    e.radius=e.radius*0.82
    local clone=self:spawnEnemy(e.id,e.x+e.radius*1.8,e.y,nil)
    if clone then
      clone.divided=true
      clone.hp=partHp
      clone.maxHp=oldMax*0.25
      clone.radius=e.radius
    end
  end
  if e.hp<=0 then self:killEnemy(e,focusIndex,compiled) end
end

function Combat:killEnemy(e,focusIndex,compiled)
  e.hp=0
  self.stats.kills=self.stats.kills+1
  local amount=e.isBoss and 35 or (e.elite and 10 or 1)
  for i=1,amount do
    self.pickups[#self.pickups+1]={x=e.x+love.math.random(-12,12),y=e.y+love.math.random(-12,12),value=e.isBoss and 2 or 1,life=30}
  end
  if e.behavior=="water_death" then self.materials:deposit(e.x,e.y,"water",0.8,"enemy",50) end
  if e.modifier=="catalytic" then self.materials:deposit(e.x,e.y,Data.arenas[self.run.arena].material,0.7,"enemy",45) end
  if compiled and compiled.trigger=="on_kill" then self:executePayload(e.x,e.y,compiled.payload,focusIndex) end
  if e.isBoss then self.run.seals=self.run.seals+1; self.boss=nil end
  self:burst(e.x,e.y,e.radius*2,e.data.color or e.color,6)
end

function Combat:executePayload(x,y,payload,focusIndex)
  if not payload then return end
  if payload.condition=="wet" and not self.materials:isWet(x,y) then return end
  local compiled={form=payload.form or "pulse",element=payload.element,vectors=payload.vectors or {},utilities=payload.utilities or {},damage=10+self.run.wave*1.4,area=1,reach=1,projectileCount=1,pierce=0,repeatCount=1,reactionPower=1,trigger=nil,payload={}}
  self:executeAction(x,y,x+1,y,compiled,focusIndex,1)
end

function Combat:overload(focus,index)
  local data=Data.foci[focus.id]
  focus.strain=0
  focus.overload=1.8
  self.stats.surgeOverloads=self.stats.surgeOverloads+1
  self.run.stats.overloads=self.run.stats.overloads+1
  self.game.audio:play("overload",0.8+index*0.04)
  self.telegraphs[#self.telegraphs+1]={kind="circle",x=self.run.player.x,y=self.run.player.y,radius=74,time=0.8,damage=0,owner="player",effect="overload",focusIndex=index,color=data.color}
  if self.run.weaver=="kest" then self.run.bank=self.run.bank+4; self.run.player.powerBuff=3 end
end

function Combat:updateProjectiles(dt)
  for i=#self.projectiles,1,-1 do
    local p=self.projectiles[i]
    p.life=p.life-dt
    if p.seek then
      local target=self:nearestEnemy(p.x,p.y,170)
      if target then local speed=U.length(p.vx,p.vy); local nx,ny=U.normalize(target.x-p.x,target.y-p.y); p.vx=U.lerp(p.vx,nx*speed,dt*4); p.vy=U.lerp(p.vy,ny*speed,dt*4) end
    end
    if p.returner and not p.returned and p.life<=p.maxLife*0.5 then
      p.returned=true
      p.hit={}
      local speed=U.length(p.vx,p.vy)
      local nx,ny=U.normalize(self.run.player.x-p.x,self.run.player.y-p.y)
      p.vx,p.vy=nx*speed,ny*speed
    end
    p.x,p.y=p.x+p.vx*dt,p.y+p.vy*dt
    for _,e in ipairs(self.enemies) do
      if e.hp>0 and not p.hit[e] and U.distance2(p.x,p.y,e.x,e.y)<(p.radius+e.radius)^2 then
        p.hit[e]=true
        self:damageEnemy(e,p.damage,p.focusIndex,p.element,p.x-p.vx*dt,p.y-p.vy*dt,nil)
        if p.trigger=="on_hit" then self:executePayload(e.x,e.y,p.payload,p.focusIndex) end
        p.pierce=p.pierce-1
        if p.pierce<0 then
          if p.returner and not p.returned then
            p.life=math.min(p.life,p.maxLife*0.5)
            p.pierce=0
          else
            p.life=0
          end
          break
        end
      end
    end
    if p.life<=0 or p.x<0 or p.y<0 or p.x>C.virtualWidth or p.y>C.virtualHeight then
      if p.mortar then
        local compiled={element=p.element,reactionPower=1,utilities={},area=p.area or 1}
        self:areaAction(p.x,p.y,54*(p.area or 1),p.damage*1.2,p.element,p.focusIndex,compiled)
        self:burst(p.x,p.y,60*(p.area or 1),p.color,10)
      elseif p.trigger=="on_expire" then self:executePayload(p.x,p.y,p.payload,p.focusIndex) end
      table.remove(self.projectiles,i)
    end
  end
end

function Combat:nearestEnemy(x,y,radius)
  local best,bestD=nil,radius*radius
  for _,e in ipairs(self.enemies) do local d=U.distance2(x,y,e.x,e.y); if e.hp>0 and d<bestD then best,bestD=e,d end end
  return best
end

function Combat:updateEnemies(dt)
  local p=self.run.player
  for i=#self.enemies,1,-1 do
    local e=self.enemies[i]
    if e.hp<=0 then table.remove(self.enemies,i) else
      e.hitFlash=math.max(0,(e.hitFlash or 0)-dt)
      e.wet=math.max(0,(e.wet or 0)-dt)
      e.frozen=math.max(0,(e.frozen or 0)-dt)
      e.acid=math.max(0,(e.acid or 0)-dt*0.04)
      e.skillClock=(e.skillClock or 0)-dt
      if e.isBoss then self:updateBoss(e,dt) else self:updateEnemyBehavior(e,dt) end
      if U.distance2(p.x,p.y,e.x,e.y)<(p.radius+e.radius)^2 and (e.contactClock or 0)<=0 then
        self:damagePlayer(e.damage,e.name or e.data.name,"enemy")
        e.contactClock=0.45
      end
      e.contactClock=math.max(0,(e.contactClock or 0)-dt)
    end
  end
end

function Combat:updateEnemyBehavior(e,dt)
  local p=self.run.player
  local nx,ny=U.normalize(p.x-e.x,p.y-e.y)
  local speed=e.speed*(e.frozen>0 and 0.48 or 1)
  if e.behavior=="burst" then speed=speed*(0.45+0.75*math.max(0,math.sin(self.elapsed*3+e.x))) end
  if e.behavior=="charge" then
    if e.skillClock<=0 then e.charge=0.65; e.skillClock=3.0 end
    if e.charge>0 then e.charge=e.charge-dt; speed=speed*2.2 end
  end
  if e.behavior=="thief" and #self.pickups>0 then
    local target=self.pickups[1]
    for _,a in ipairs(self.pickups) do if U.distance2(e.x,e.y,a.x,a.y)<U.distance2(e.x,e.y,target.x,target.y) then target=a end end
    nx,ny=U.normalize(target.x-e.x,target.y-e.y)
  end
  e.x,e.y=e.x+nx*speed*dt,e.y+ny*speed*dt
  if e.behavior=="oil" and e.skillClock<=0 then self.materials:deposit(e.x,e.y,"oil",0.25,"enemy",16); e.skillClock=0.8 end
  if e.behavior=="ice" and e.skillClock<=0 then self.materials:deposit(e.x,e.y,"ice",0.22,"enemy",10); e.skillClock=0.65 end
  if e.behavior=="metal" and e.skillClock<=0 then self.materials:deposit(e.x,e.y,"metal",0.20,"enemy",12); e.skillClock=0.7 end
  if e.behavior=="steam" and e.skillClock<=0 then self.materials:deposit(e.x,e.y,"steam",0.28,"enemy",35); e.skillClock=1.1 end
  if e.behavior=="ranged_acid" and e.skillClock<=0 then self:spawnEnemyProjectile(e.x,e.y,p.x,p.y,150,8,"acid"); e.skillClock=2.0 end
  if e.behavior=="repel" and e.skillClock<=0 and U.distance2(e.x,e.y,p.x,p.y)<150^2 then
    self.telegraphs[#self.telegraphs+1]={kind="circle",x=e.x,y=e.y,radius=95,time=0.8,damage=8,owner="enemy",effect="repel",color=C.colors.danger}; e.skillClock=3.2
  end
  if e.behavior=="thaw" and e.skillClock<=0 then self.materials:applyElement(e.x,e.y,"ember",0.6,"enemy",65); e.skillClock=2.2 end
  if e.behavior=="feed_fire" then local dom=self.materials:dominant(e.x,e.y); if dom=="fire" then e.speed=e.data.speed*1.5 end end
end

function Combat:updateBoss(e,dt)
  local ratio=e.hp/e.maxHp
  e.phase=ratio>0.66 and 1 or (ratio>0.33 and 2 or 3)
  local p=self.run.player
  local nx,ny=U.normalize(p.x-e.x,p.y-e.y)
  e.x=U.clamp(e.x+nx*e.speed*dt,100,C.virtualWidth-100)
  e.y=U.clamp(e.y+ny*e.speed*dt,80,C.virtualHeight-100)
  if e.skillClock<=0 then
    local kind=e.phase==1 and "cone" or (e.phase==2 and "circle" or "line")
    self.telegraphs[#self.telegraphs+1]={kind=kind,x=e.x,y=e.y,tx=p.x,ty=p.y,radius=kind=="circle" and 130 or 70,time=1.15,damage=e.damage*(0.8+e.phase*0.2),owner="enemy",effect=e.id,color=C.colors.danger}
    e.skillClock=math.max(1.2,3.1-e.phase*0.4)
  end
end

function Combat:spawnEnemyProjectile(x,y,tx,ty,speed,damage,material)
  local nx,ny=U.normalize(tx-x,ty-y)
  self.enemyProjectiles[#self.enemyProjectiles+1]={x=x,y=y,vx=nx*speed,vy=ny*speed,radius=6,damage=damage,material=material,life=5}
end

function Combat:updateEnemyProjectiles(dt)
  local p=self.run.player
  for i=#self.enemyProjectiles,1,-1 do
    local b=self.enemyProjectiles[i]
    b.x,b.y=b.x+b.vx*dt,b.y+b.vy*dt; b.life=b.life-dt
    if U.distance2(b.x,b.y,p.x,p.y)<(b.radius+p.radius)^2 then
      self:damagePlayer(b.damage,b.material.." projectile","enemy")
      self.materials:deposit(b.x,b.y,b.material,0.5,"enemy",22)
      b.life=0
    end
    if b.life<=0 then table.remove(self.enemyProjectiles,i) end
  end
end

function Combat:updateTelegraphs(dt)
  for i=#self.telegraphs,1,-1 do
    local t=self.telegraphs[i]
    t.time=t.time-dt
    if t.time<=0 then
      if t.effect=="overload" then
        local focus=self.run.foci[t.focusIndex]
        if focus.id=="shield" then self.run.player.ward=math.min(self.run.player.maxWard,self.run.player.ward+22)
        elseif focus.id=="coil" then self:areaAction(t.x,t.y,t.radius,12,"storm",t.focusIndex,{utilities={},reactionPower=1.2,area=1})
        elseif focus.id=="orrery" then self.materials:deposit(t.x,t.y,"fire",0.75,"player",t.radius)
        else self:areaAction(t.x,t.y,t.radius,10,"force",t.focusIndex,{utilities={repel=80},reactionPower=1,area=1}) end
        if focus.compiled.trigger=="on_overload" then self:executePayload(t.x,t.y,focus.compiled.payload,t.focusIndex) end
      else
        local p=self.run.player
        local hit=false
        if t.kind=="circle" then hit=U.distance2(p.x,p.y,t.x,t.y)<(t.radius+p.radius)^2
        elseif t.kind=="line" then hit=U.pointSegmentDistance(p.x,p.y,t.x,t.y,t.tx,t.ty)<28+p.radius
        elseif t.kind=="cone" then
          local d=U.length(p.x-t.x,p.y-t.y); local a=math.abs(math.atan2(math.sin(U.angleTo(t.x,t.y,p.x,p.y)-U.angleTo(t.x,t.y,t.tx,t.ty)),math.cos(U.angleTo(t.x,t.y,p.x,p.y)-U.angleTo(t.x,t.y,t.tx,t.ty))))
          hit=d<250 and a<0.45
        end
        if hit then self:damagePlayer(t.damage,t.effect or "telegraphed attack",t.owner) end
        local material=Data.arenas[self.run.arena].material
        self.materials:deposit(t.tx or t.x,t.ty or t.y,material,0.6,"enemy",50)
      end
      table.remove(self.telegraphs,i)
    end
  end
end

function Combat:fieldDamage(x,y,radius,damage,owner,cause)
  for _,e in ipairs(self.enemies) do if e.hp>0 and U.distance2(x,y,e.x,e.y)<(radius+e.radius)^2 then self:damageEnemy(e,damage,nil,nil,x,y,nil) end end
  if U.distance2(x,y,self.run.player.x,self.run.player.y)<(radius+self.run.player.radius)^2 then
    if owner~="player" or not (self.run.weaver=="orra" and cause=="burning field") then
      local scale=owner=="player" and (Data.weavers[self.run.weaver].mods.reactionDamage or C.playerReactionDamage) or 1
      self:damagePlayer(damage*scale,cause,owner)
    end
  end
end

function Combat:damagePlayer(amount,cause,owner)
  local p=self.run.player
  if p.invuln>0 then return end
  local reduction=(p.stats.armor or 0)/((p.stats.armor or 0)+100)
  amount=amount*(1-U.clamp(reduction,0,0.65))
  if p.ward>0 then local absorbed=math.min(p.ward,amount); p.ward=p.ward-absorbed; amount=amount-absorbed end
  if amount>0 then p.hp=p.hp-amount end
  p.wardDelay=4; p.invuln=0.22; self.shake=math.min(10,self.shake+amount*0.25)
  self.run.stats.damageTaken=self.run.stats.damageTaken+amount
  self.run.deathLog[#self.run.deathLog+1]={time=self.elapsed,cause=cause,owner=owner,amount=amount,hp=p.hp}
  while #self.run.deathLog>8 do table.remove(self.run.deathLog,1) end
  self.game.audio:play("hurt",0.9)
  if p.hp<=0 then self.active=false; self.game:endRun(false,cause) end
end

function Combat:updatePickups(dt)
  local p=self.run.player
  for i=#self.pickups,1,-1 do
    local a=self.pickups[i]; a.life=a.life-dt
    local d2=U.distance2(a.x,a.y,p.x,p.y)
    local magnet=p.magnet*(1+(p.stats.magnet or 0))
    if d2<magnet^2*4 then local nx,ny=U.normalize(p.x-a.x,p.y-a.y); a.x=a.x+nx*260*dt; a.y=a.y+ny*260*dt end
    if d2<(p.radius+7)^2 then
      self:collectAether(a.value)
      table.remove(self.pickups,i)
    elseif a.life<=0 then table.remove(self.pickups,i) end
  end
end

function Combat:collectAether(value)
  local p=self.run.player
  local xpScale=1+(Data.weavers[self.run.weaver].mods.xp or 0)
  p.xp=p.xp+value*xpScale; self.run.bank=self.run.bank+value; self.run.stats.aetherCollected=self.run.stats.aetherCollected+value
  while p.xp>=p.xpNext do
    p.xp=p.xp-p.xpNext; p.level=p.level+1; p.xpNext=8+4*p.level+math.floor(0.35*p.level*p.level)
    self.game:queueLevelUp()
    break
  end
end

function Combat:updateEffects(dt)
  self.shake=math.max(0,self.shake-dt*16)
  for i=#self.particles,1,-1 do local p=self.particles[i]; p.life=p.life-dt; if p.life<=0 then table.remove(self.particles,i) end end
  for i=#self.floaters,1,-1 do local f=self.floaters[i]; f.life=f.life-dt; f.y=f.y-dt*18; if f.life<=0 then table.remove(self.floaters,i) end end
  if self.run.player.powerBuff then self.run.player.powerBuff=math.max(0,self.run.player.powerBuff-dt) end
end

function Combat:burst(x,y,radius,color,count)
  self.particles[#self.particles+1]={kind="burst",x=x,y=y,radius=radius,life=0.35,maxLife=0.35,color=color,count=count or 8}
end

function Combat:checkWaveEnd(dt)
  if self.timeLeft>0 then return end
  if self.boss and self.boss.hp>0 then
    self.overtime=self.overtime+(dt or 1/60)
    if self.overtime<60 then return end
    self.active=false; self.game:endRun(false,"Crucible collapse"); return
  end
  self.active=false
  local remaining=0
  for _,a in ipairs(self.pickups) do remaining=remaining+a.value end
  local conversion=self.game.profile.settings.aetherConversion or (self.run.temper>=3 and 0.25 or 0.40)
  if self.run.temper>=3 then conversion=math.min(conversion,0.25) end
  self.run.bank=self.run.bank+math.floor(remaining*conversion)
  self.pickups={}
  self.run.stats.bestSurge=math.max(self.run.stats.bestSurge,self.run.wave)
  if self.run.wave>=12 and self.run.mode=="endless" then
    self.run.endlessLoop=(self.run.endlessLoop or 0)+1
    self.game:openForge(self)
  elseif self.run.wave>=12 then self.game:endRun(true,"Final Surge cleared") else self.game:openForge(self) end
end

function Combat:skipWave()
  self.timeLeft=0; if self.boss then self.boss.hp=0; self.boss=nil end
end

function Combat:draw()
  local arena=Data.arenas[self.run.arena]
  love.graphics.clear(arena.colors[1])
  UI.setColor(arena.colors[2],0.65)
  local left,top,right,bottom=self:arenaBounds()
  love.graphics.rectangle("fill",left,top,right-left,bottom-top,18,18)
  UI.setColor(C.colors.brass,0.25)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line",left,top,right-left,bottom-top,18,18)
  for i=1,7 do love.graphics.circle("line",C.virtualWidth/2,C.virtualHeight/2,35+i*42) end
  self.materials:draw(self.game.profile.settings.playerEffects or 0.72)
  self:drawPickups()
  self:drawEnemies()
  self:drawProjectiles()
  self:drawTelegraphs()
  self:drawPlayer()
  self:drawParticles()
  self:drawHUD()
end

function Combat:drawPlayer()
  local p=self.run.player
  UI.setColor(C.colors.background)
  love.graphics.circle("fill",p.x,p.y,p.radius+5)
  UI.setColor(Data.weavers[self.run.weaver].color)
  love.graphics.circle("fill",p.x,p.y,p.radius)
  UI.setColor(C.colors.cyan)
  love.graphics.setLineWidth(3)
  love.graphics.circle("line",p.x,p.y,p.radius+3)
  love.graphics.polygon("fill",p.x,p.y-p.radius-8,p.x-5,p.y-p.radius+1,p.x+5,p.y-p.radius+1)
  for i,focus in ipairs(self.run.foci) do
    local angle=self.elapsed*0.55+(i-1)*math.pi*2/math.max(1,#self.run.foci)
    local r=34+((i-1)%2)*8
    local x,y=p.x+math.cos(angle)*r,p.y+math.sin(angle)*r
    UI.setColor(Data.foci[focus.id].color,focus.overload>0 and 0.35 or 1)
    love.graphics.circle("fill",x,y,6)
    UI.setColor(C.colors.background)
    love.graphics.circle("line",x,y,7)
  end
end

function Combat:drawEnemyShape(e)
  local c=e.hitFlash>0 and {1,1,1,1} or (e.data and e.data.color or e.data.color)
  UI.setColor(c)
  local x,y,r=e.x,e.y,e.radius
  local shape=e.data and e.data.shape or "circle"
  if e.isBoss then
    love.graphics.circle("fill",x,y,r)
    UI.setColor(C.colors.danger)
    love.graphics.circle("line",x,y,r+6)
    love.graphics.rectangle("fill",x-r*0.6,y-r*0.5,r*1.2,r)
  elseif shape=="diamond" then love.graphics.polygon("fill",x,y-r,x+r,y,x,y+r,x-r,y)
  elseif shape=="triangle" then love.graphics.polygon("fill",x,y-r,x+r,y+r,x-r,y+r)
  elseif shape=="square" then love.graphics.rectangle("fill",x-r,y-r,r*2,r*2,2,2)
  elseif shape=="hex" then local pts={}; for i=0,5 do pts[#pts+1]=x+math.cos(i*math.pi/3)*r;pts[#pts+1]=y+math.sin(i*math.pi/3)*r end; love.graphics.polygon("fill",pts)
  elseif shape=="ring" then love.graphics.circle("line",x,y,r); love.graphics.circle("fill",x,y,r*0.35)
  elseif shape=="kite" then love.graphics.polygon("fill",x,y-r,x+r*0.7,y,x,y+r*1.2,x-r*0.7,y)
  elseif shape=="wing" then love.graphics.ellipse("fill",x-r*0.5,y,r,r*0.45); love.graphics.ellipse("fill",x+r*0.5,y,r,r*0.45)
  else love.graphics.circle("fill",x,y,r) end
  if e.elite then UI.setColor(C.colors.brassLight); love.graphics.circle("line",x,y,r+4) end
  if e.wet>0 then UI.setColor(C.colors.brine,0.8); love.graphics.arc("line","open",x,y,r+3,0,math.pi*1.5) end
  if e.frozen>0 then UI.setColor(C.colors.ice,0.8); love.graphics.line(x-r,y+r,x+r,y-r) end
end

function Combat:drawEnemies()
  for _,e in ipairs(self.enemies) do if e.hp>0 then
    self:drawEnemyShape(e)
    if e.elite or e.isBoss then UI.bar(e.x-e.radius,e.y-e.radius-9,e.radius*2,4,e.hp,e.maxHp,e.isBoss and C.colors.danger or C.colors.brassLight) end
  end end
end

function Combat:drawProjectiles()
  for _,p in ipairs(self.projectiles) do UI.setColor(p.color or C.colors.teal,self.game.profile.settings.playerEffects or 0.72); love.graphics.circle("fill",p.x,p.y,p.radius or 4) end
  for _,b in ipairs(self.enemyProjectiles) do UI.setColor(C.colors.danger); love.graphics.circle("fill",b.x,b.y,b.radius); UI.setColor(C.colors.text); love.graphics.circle("line",b.x,b.y,b.radius+2) end
end

function Combat:drawPickups()
  UI.setColor(C.colors.cyan)
  for _,a in ipairs(self.pickups) do love.graphics.polygon("fill",a.x,a.y-5,a.x+4,a.y,a.x,a.y+5,a.x-4,a.y) end
end

function Combat:drawTelegraphs()
  for _,t in ipairs(self.telegraphs) do
    local alpha=0.35+0.35*math.abs(math.sin(t.time*12))
    UI.setColor(t.color or C.colors.danger,alpha)
    love.graphics.setLineWidth(3)
    if t.kind=="circle" then love.graphics.circle("line",t.x,t.y,t.radius)
    elseif t.kind=="line" then love.graphics.setLineWidth(20); love.graphics.line(t.x,t.y,t.tx,t.ty); love.graphics.setLineWidth(3)
    elseif t.kind=="cone" then local a=U.angleTo(t.x,t.y,t.tx,t.ty); love.graphics.polygon("line",t.x,t.y,t.x+math.cos(a-0.45)*250,t.y+math.sin(a-0.45)*250,t.x+math.cos(a+0.45)*250,t.y+math.sin(a+0.45)*250) end
  end
end

function Combat:drawParticles()
  for _,p in ipairs(self.particles) do
    local alpha=p.life/p.maxLife; UI.setColor(p.color or C.colors.text,alpha*(self.game.profile.settings.playerEffects or 0.72))
    if p.kind=="line" then love.graphics.setLineWidth(p.width or 3); love.graphics.line(p.x,p.y,p.x2,p.y2)
    else love.graphics.circle("line",p.x,p.y,p.radius*(1-alpha*0.3)) end
  end
  for _,f in ipairs(self.floaters) do UI.setColor(f.color or C.colors.text,f.life); love.graphics.printf(f.text,f.x-80,f.y,160,"center") end
end

function Combat:drawHUD()
  local p=self.run.player
  UI.panel(18,16,258,72)
  UI.bar(32,32,190,18,p.hp,p.maxHp,C.colors.vitality)
  UI.bar(32,58,190,12,p.ward,p.maxWard,C.colors.ward)
  UI.setColor(C.colors.text); love.graphics.print(string.format("%d / %d",math.ceil(p.hp),p.maxHp),100,33)
  UI.setColor(C.colors.text); love.graphics.printf("SURGE "..self.run.wave.." OF 12",C.virtualWidth/2-110,18,220,"center")
  UI.setColor(self.timeLeft<=10 and C.colors.danger or C.colors.brassLight); love.graphics.printf(U.formatTime(self.timeLeft),C.virtualWidth/2-80,43,160,"center")
  if self.boss and self.boss.hp>0 then
    UI.bar(C.virtualWidth/2-260,72,520,16,self.boss.hp,self.boss.maxHp,C.colors.danger)
    UI.setColor(C.colors.text); love.graphics.printf(self.boss.data.name.." — PHASE "..self.boss.phase,C.virtualWidth/2-260,91,520,"center")
  end
  UI.panel(18,C.virtualHeight-60,390,42)
  UI.bar(32,C.virtualHeight-44,280,12,p.xp,p.xpNext,C.colors.teal)
  UI.setColor(C.colors.text); love.graphics.print("LEVEL "..p.level,322,C.virtualHeight-49)
  UI.setColor(C.colors.cyan); love.graphics.print("AETHER "..math.floor(self.run.bank),430,C.virtualHeight-46)
  local startX=C.virtualWidth-332
  for i=1,C.maxFoci do
    local x=startX+(i-1)*52
    UI.setColor(C.colors.panel2); love.graphics.circle("fill",x,C.virtualHeight-39,19)
    local f=self.run.foci[i]
    if f then
      UI.setColor(Data.foci[f.id].color,f.overload>0 and 0.35 or 1); love.graphics.circle("fill",x,C.virtualHeight-39,12)
      local fd=Data.foci[f.id]
      UI.setColor(C.colors.brassLight); love.graphics.arc("line","open",x,C.virtualHeight-39,17,-math.pi/2,-math.pi/2+math.pi*2*U.clamp(f.mana/fd.reservoir,0,1))
    end
    UI.setColor(C.colors.text); love.graphics.print(i,x-3,C.virtualHeight-67)
  end
  UI.setColor(C.colors.muted); love.graphics.print("F1 help   Tab Focus detail   F10 skip Surge (prototype)",18,98)
end

return Combat
