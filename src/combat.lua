local HealthArmorHUD = require("src.health_armor_hud")
local C = require("src.config")
local U = require("src.util")
local Data = require("src.data")
local Formula = require("src.formula")
local Materials = require("src.materials")
local FoundryMap = require("src.foundry_map")
local UI = require("src.ui")

local Combat = {}
Combat.__index = Combat

local function entryId(entry) return type(entry)=="table" and entry.id or entry end

local function angleDelta(from,to)
  return math.atan2(math.sin(to-from),math.cos(to-from))
end

local function smoothstep(t)
  t=U.clamp(t,0,1)
  return t*t*(3-2*t)
end

function Combat:updateFacing(entity,travelX)
  if entity and math.abs(travelX or 0)>0.02 then entity.facing=travelX<0 and -1 or 1 end
end

function Combat:addShake(amount)
  self.shake=math.min(1,(self.shake or 0)+(amount or 0))
end

function Combat:addFlash(color,strength)
  if (self.game.profile.settings.flashes or 1)<=0 then return end
  if (strength or 0)>=(self.flash or 0) then self.flashColor=color or C.colors.text end
  self.flash=math.min(1,math.max(self.flash or 0,strength or 0))
end

local targetingText = {
  nearest="Automatically casts at the nearest living enemy.",
  biased="Automatically casts at an enemy chosen from distance plus 45% of its distance from your aim cursor.",
  material="Automatically favors enemies standing in more conductive material, then considers distance.",
  cluster="Automatically casts at the enemy with the most neighbors inside 110 world units.",
  self="Casts from the Weaver without requiring an enemy target.",
}

function Combat.new(game, run)
  local self = setmetatable({
    game=game, run=run, materials=Materials.new(), enemies={}, projectiles={}, enemyProjectiles={}, pickups={}, telegraphs={}, particles={}, floaters={},
    spawnClock=0, bossClock=0, elapsed=0, timeLeft=0, overtime=0, boss=nil, bossSpawned=false, active=true, stats={kills=0,damage=0,reactions={},surgeOverloads=0},
    shake=0, shakeClock=0, hitShakeCooldown=0, flash=0, flashColor=C.colors.text, ring=1,
    map=run.arena=="foundry" and FoundryMap.new() or nil,
  }, Combat)
  if self.map and self.map.resetInteractive then self.map:resetInteractive() end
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
    self.run.player.stats.weaver=self.run.weaver
    focus.compiled = (self.run.rulesVersion==2 and Formula.compileProgram or Formula.compile)(focus.runes, data, self.run.player.stats)
    if focus.masterwork and Data.masterworks[focus.masterwork] then
      focus.compiled.damage = focus.compiled.damage * 1.45
      focus.compiled.strain = focus.compiled.strain * 0.82
    end
  end
end

function Combat:beginFocusCastAnimation(focus,form)
  focus.castAnimationTime=0
  focus.castFrame=1
  focus.castBeam=form=="beam"
end

function Combat:updateFocusCastAnimations(dt)
  for _,focus in ipairs(self.run.foci) do
    if focus.castAnimationTime then
      focus.castAnimationTime=focus.castAnimationTime+dt
      focus.castFrame=math.min(C.focusCastFrames,math.floor(focus.castAnimationTime/C.focusCastFrameTime)+1)
      local duration=focus.castBeam and C.focusBeamVisualTime or C.focusCastFrames*C.focusCastFrameTime
      if focus.castAnimationTime>=duration then
        focus.castAnimationTime=nil
        focus.castFrame=nil
        focus.castBeam=nil
      end
    end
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
  self.stats = {kills=0,damage=0,reactions={},surgeOverloads=0}
  self.waveAccounted = false
  self.enemies = {}
  self.projectiles = {}
  self.enemyProjectiles = {}
  self.telegraphs = {}
  self.timerCues = {}
  if wave >= 9 then self.ring = 3 elseif wave >= 5 then self.ring = 2 else self.ring = 1 end
  local p = self.run.player
  p.x, p.y = C.virtualWidth/2, C.virtualHeight/2
  p.ward = math.min(p.maxWard, p.ward + p.maxWard*0.4)
  p.invuln = 1.2
  p.animClock, p.animMove, p.animLean, p.hitSquash = 0, 0, 0, 0
  self:refreshFoci()
  self.game.audio:play((wave==4 or wave==8 or wave==12) and "boss" or "select", 0.8 + wave*0.02)
end

function Combat:arenaBounds()
  if self.map then
    local room=self.map.rooms.center
    local inset=self.ring==1 and 40 or (self.ring==2 and 20 or 0)
    return room.x*self.map.runtimeScale+inset, room.y*self.map.runtimeScale+inset,
      (room.x+room.w)*self.map.runtimeScale-inset, (room.y+room.h)*self.map.runtimeScale-inset
  end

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
    animPhase=love.math.random()*math.pi*2,facing=x<C.virtualWidth/2 and 1 or -1,
    modifier=elite and ({"armored","catalytic","echoing","warded","gravitic","divided"})[love.math.random(6)] or nil,
    lastFocus=nil,nullStacks=0,charge=0,chargeWindup=0,attackWindup=0,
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
    id=id,data=data,x=C.virtualWidth/2,y=105,radius=46 + 18*hpScale,facing=1,
    hp=data.hp*hpScale*(1+temper*0.16),maxHp=data.hp*hpScale*(1+temper*0.16),damage=18*(1+temper*0.1),
    speed=26,skillClock=1.5,phase=1,isBoss=true,hitFlash=0,wet=0,frozen=0,acid=0,
  }
  self.enemies[#self.enemies+1] = boss
  self.boss, self.bossSpawned = boss, true
  self.game.audio:play("boss", hpScale)
end

function Combat:interact()
  if not self.map then return end
  local p=self.run.player
  local message=self.map:interactAt(p.x,p.y,58)
  if message then
    self.interactionMessage=message
    self.interactionMessageTime=2.2
    self.game.audio:play("select",0.9)
  end
end
function Combat:update(dt)
  if not self.active then return end
  dt = dt * (self.game.profile.settings.gameSpeed or 1)
  self.elapsed = self.elapsed + dt
  self.interactionMessageTime=math.max(0,(self.interactionMessageTime or 0)-dt)
  self.timeLeft = self.timeLeft - dt
  for _,mark in ipairs({30,10,3}) do
    if self.timeLeft<=mark and not self.timerCues[mark] then
      self.timerCues[mark]=true
      self.game.audio:play(mark<=3 and "danger" or "select",mark==30 and 0.72 or (mark==10 and 0.9 or 1.08))
    end
  end
  local p = self.run.player
  p.invuln = math.max(0, (p.invuln or 0)-dt)
  p.hitSquash = math.max(0, (p.hitSquash or 0)-dt*5.5)
  p.wardDelay = math.max(0, (p.wardDelay or 0)-dt)
  if p.wardDelay <= 0 then p.ward = math.min(p.maxWard,p.ward+8*dt) end
  self:updatePlayer(dt)
  if self.map and self.map.updateInteractive then self.map:updateInteractive(dt,self) end
  if not self.active then return end
  self:updateDirector(dt)
  self:updateFoci(dt)
  self:updateSpells(dt)
  self:updateProjectiles(dt)
  self:updateEnemies(dt)
  if not self.active then return end
  self:updateEnemyProjectiles(dt)
  if not self.active then return end
  self:updateTelegraphs(dt)
  if not self.active then return end
  self.materials:update(dt, function(x,y,radius,damage,owner,cause) self:fieldDamage(x,y,radius,damage,owner,cause) end)
  if not self.active then return end
  self:updatePickups(dt)
  self:updateEffects(dt)
  if (self.run.pendingInsights or 0)>0 then return end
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
  self:updateFacing(p,dx)
  local animBlend=1-math.exp(-dt*12)
  p.animMove=U.lerp(p.animMove or 0,p.moving and 1 or 0,animBlend)
  p.animLean=U.lerp(p.animLean or 0,dx*0.055,1-math.exp(-dt*10))
  p.animClock=(p.animClock or 0)+dt*U.lerp(2.4,11.5,p.animMove)
  local speed=p.speed*(1+(p.stats.speed or 0))
  local dominant = self.materials:dominant(p.x,p.y)
  if self.run.weaver=="orra" and (dominant=="water" or dominant=="brine") then speed=speed*0.8 end
  if dominant=="ice" then local cell=self.materials:getCell(p.x,p.y,false); if not cell or cell.owner~="player" then speed=speed*0.88 end end
  local left,top,right,bottom=self:arenaBounds()
  local nextX=U.clamp(p.x+dx*speed*dt,left+12,right-12)
  local nextY=U.clamp(p.y+dy*speed*dt,top+12,bottom-12)
  if self.map then
    p.x,p.y=self.map:resolveMovement(p.x,p.y,nextX,nextY,12)
  else
    p.x,p.y=nextX,nextY
  end
  local aimX,aimY=self.game:toVirtual(love.mouse.getPosition())
  if self.map then
    local cameraX,cameraY,cameraScale=self:worldCameraTransform()
    local viewportX,viewportY=self.game:toWorldViewport(love.mouse.getPosition())
    p.aimX=(viewportX-cameraX)/cameraScale
    p.aimY=(viewportY-cameraY)/cameraScale
  else
    p.aimX,p.aimY=aimX,aimY
  end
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
  local maxActive=math.min(C.maxEnemies,42+wave*22)
  self.spawnClock=self.spawnClock-dt
  if self.spawnClock<=0 and #self.enemies<maxActive then
    local pool=self:enemyPool()
    local count=1+math.floor(wave/4)
    for _=1,count do
      local id=pool[love.math.random(#pool)]
      local elite=wave>=4 and love.math.random()<math.min(0.09,0.01+wave*0.005)
      self:spawnEnemy(id,nil,nil,elite)
    end
    self.spawnClock=math.max(0.18,0.82-wave*0.035)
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
  self.game.audio:play("cast",0.88+index*0.035)
  self:effectBurst("cast",p.x,p.y,42,0.18)
  self:combatBurst("focus_charge",p.x,p.y,58,0.20,self.elapsed*0.4)
  focus.castPulse=1
  self:beginFocusCastAnimation(focus,compiled.form)
  self:addShake(0.055)
  self:addFlash(C.colors.teal,0.08)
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
      local speed=form=="mortar" and 285 or (form=="familiar" and 215 or 500)
      self:spawnProjectile(x,y,baseAngle+spread,speed,compiled.damage,compiled.range,{
        radius=(form=="mortar" and 8 or 4)*area,element=compiled.element,pierce=compiled.pierce,seek=compiled.vectors.seek~=nil,returner=compiled.vectors["return"]~=nil,
        trigger=compiled.trigger,payload=compiled.payload,focusIndex=focusIndex,mortar=form=="mortar",orbit=compiled.vectors.orbit~=nil,area=area,color=self:elementColor(compiled.element),compiled=compiled,form=form,
      })
    end
  elseif form=="pulse" or form=="blade" then
    local radius=compiled.range
    self:areaAction(x,y,radius,compiled.damage,compiled.element,focusIndex,compiled)
    self:burst(x,y,radius,self:elementColor(compiled.element),form=="blade" and 10 or 1)
  elseif form=="beam" then
    local angle=U.angleTo(x,y,tx,ty)
    local length=compiled.range
    local ex,ey=x+math.cos(angle)*length,y+math.sin(angle)*length
    for _,e in ipairs(self.enemies) do
      if e.hp>0 and U.pointSegmentDistance(e.x,e.y,x,y,ex,ey)<e.radius+8*area then self:damageEnemy(e,compiled.damage,focusIndex,compiled.element,x,y,compiled) end
    end
    self.particles[#self.particles+1]={kind="line",x=x,y=y,x2=ex,y2=ey,life=C.focusBeamVisualTime,maxLife=C.focusBeamVisualTime,color=self:elementColor(compiled.element),width=8*area}
    self:applyUtilities(x,y,compiled.utilities,focusIndex,compiled)
  elseif form=="utility" then
    self:applyUtilities(x,y,compiled.utilities,focusIndex,compiled)
  end
end

function Combat:spawnProjectile(x,y,angle,speed,damage,maxRange,extra)
  if #self.projectiles>=C.maxProjectiles then return end
  extra=extra or {}
  extra.x,extra.y=x,y
  extra.heading,extra.baseSpeed=angle,speed
  extra.vx,extra.vy=math.cos(angle)*speed*0.56,math.sin(angle)*speed*0.56
  extra.damage,extra.travel,extra.maxRange,extra.age=damage,0,math.min(maxRange or 420,760),0
  extra.life,extra.maxLife=(extra.maxRange/math.max(1,speed))*3+0.5,(extra.maxRange/math.max(1,speed))*3+0.5
  extra.curvePhase=love.math.random()*math.pi*2
  extra.curveStrength=extra.mortar and 22 or (extra.form=="familiar" and 30 or 10)
  extra.pierce=extra.pierce or 0
  extra.hit={}
  self.projectiles[#self.projectiles+1]=extra
end

function Combat:areaAction(x,y,radius,damage,element,focusIndex,compiled)
  for _,e in ipairs(self.enemies) do
    if e.hp>0 and U.distance2(x,y,e.x,e.y)<(radius+e.radius)^2 then self:damageEnemy(e,damage,focusIndex,element,x,y,compiled) end
  end
  self:applyElement(x,y,element,compiled and compiled.reactionPower or 1,focusIndex,radius*0.45)
  if compiled then self:applyUtilities(x,y,compiled.utilities,focusIndex,compiled) end
end

function Combat:applyUtilities(x,y,utilities,focusIndex,compiled)
  local p=self.run.player
  local radiusScale=compiled and compiled.utilityRadius or 1
  if utilities.ward then p.ward=math.min(p.maxWard,p.ward+utilities.ward*(focusIndex and 1 or 0.6)) end
  if utilities.repel then
    for _,e in ipairs(self.enemies) do
      local d2=U.distance2(x,y,e.x,e.y)
      if d2<(130*radiusScale)^2 then local nx,ny=U.normalize(e.x-x,e.y-y); e.x=e.x+nx*utilities.repel*0.25; e.y=e.y+ny*utilities.repel*0.25 end
    end
  end
  if utilities.magnetize then
    for _,a in ipairs(self.pickups) do if U.distance2(x,y,a.x,a.y)<(180*radiusScale)^2 then local nx,ny=U.normalize(x-a.x,y-a.y); a.x=a.x+nx*utilities.magnetize*0.18; a.y=a.y+ny*utilities.magnetize*0.18 end end
  end
  if utilities.transmute and not (compiled and compiled.programV2) then self.materials:claim(x,y,90*radiusScale,"player") end
  if utilities.excavate then
    for _,e in ipairs(self.enemies) do
      if e.hp>0 and U.distance2(x,y,e.x,e.y)<(125*radiusScale)^2 then
        local cell=self.materials:getCell(e.x,e.y,false)
        if cell and ((cell.acid or 0)>0.08 or cell.owner=="enemy") then self:damageEnemy(e,utilities.excavate,focusIndex,nil,x,y,{suppressElement=true,suppressTrigger=true}) end
      end
    end
  end
  if utilities.oil_bloom then self.materials:deposit(x,y,"oil",utilities.oil_bloom,"player",35*radiusScale) end
end

function Combat:elementColor(element)
  if element=="ember" then return C.colors.fire elseif element=="frost" then return C.colors.ice elseif element=="storm" then return {0.4,0.72,1,1}
  elseif element=="acid" then return C.colors.acid elseif element=="brine" then return C.colors.brine elseif element=="force" then return C.colors.brassLight end
  return C.colors.teal
end

function Combat:applyElement(x,y,element,power,focusIndex,radius,allowConduction,excludeEnemy)
  if not element then return end
  local events=self.materials:applyElement(x,y,element,power,"player",radius)
  for _,event in ipairs(events) do self:recordReaction(event) end
  if element=="storm" and allowConduction~=false and self.materials:conductivity(x,y)>0.12 then
    local candidates={}
    for _,e in ipairs(self.enemies) do if e~=excludeEnemy and e.hp>0 and (e.conducted or 0)<=0 and (e.wet>0 or self.materials:conductivity(e.x,e.y)>0.12) and U.distance2(x,y,e.x,e.y)<175^2 then candidates[#candidates+1]=e end end
    table.sort(candidates,function(a,b) return U.distance2(x,y,a.x,a.y)<U.distance2(x,y,b.x,b.y) end)
    local lastX,lastY=x,y
    for i=1,math.min(2,#candidates) do
      local e=candidates[i]
      e.conducted=0.65
      self:damageEnemy(e,(5+0.7*self.run.wave)*power,focusIndex,"storm",lastX,lastY,{suppressElement=true,suppressTrigger=true})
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
  self.floaters[#self.floaters+1]={text=event.label or event.id:gsub("_"," "):upper(),x=event.x,y=event.y,life=1.0,color=C.colors.brassLight}
  local effect=event.id=="steam" and "steam" or (event.id=="rime_cloud" and "steam" or (event.id=="corrosion" and "acid" or (event.id=="shatter" and "force" or "impact")))
  self:effectBurst(effect,event.x,event.y,event.id=="burning_oil" and 96 or 72,0.38)
  self.game.audio:play("reaction",event.id=="conduction" and 1.2 or 1)
end

function Combat:damageEnemy(e,damage,focusIndex,element,sourceX,sourceY,compiled)
  if e.hp<=0 or self.run.ended then return end
  compiled=compiled or {}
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
  if element=="force" then
    damage=damage*(compiled.forcePower or 1)
    if e.frozen>0 then damage=damage*1.65 end
  end
  e.hp=e.hp-damage
  e.hitFlash=0.08
  self.game.audio:play("hit",0.90+math.min(0.25,(e.radius or 10)/100))
  self:effectBurst(element=="acid" and "acid" or (element=="force" and "force" or "impact"),e.x,e.y,math.max(34,e.radius*2.4),0.16)
  self:combatBurst("hit_spark",e.x,e.y,math.max(34,e.radius*2.2),0.14,sourceX and sourceY and U.angleTo(sourceX,sourceY,e.x,e.y) or 0)
  if self.hitShakeCooldown<=0 then self:addShake(e.isBoss and 0.14 or 0.035); self.hitShakeCooldown=0.05 end
  self:addFlash(self:elementColor(element),e.isBoss and 0.07 or 0.025)
  self.stats.damage=self.stats.damage+damage
  if not compiled.suppressStatus then
    if element=="brine" then e.wet=4 end
    if element=="frost" then e.frozen=math.max(e.frozen,2.5) end
    if element=="ember" then e.burning=math.max(e.burning or 0,3.2); e.burnPower=math.max(e.burnPower or 0,2.4) end
    if element=="acid" then e.acid=math.min(0.6,e.acid+0.14); e.acidTime=math.max(e.acidTime or 0,4.5); e.acidPower=math.max(e.acidPower or 0,2.0) end
    if element=="force" and sourceX then local nx,ny=U.normalize(e.x-sourceX,e.y-sourceY); local push=18*(compiled.forcePower or 1); e.x=e.x+nx*push; e.y=e.y+ny*push end
  end
  if not compiled.suppressElement then self:applyElement(e.x,e.y,element,compiled.reactionPower or 1,focusIndex,18*(compiled.area or 1),not compiled.suppressConduction,e) end
  if compiled.trigger=="on_hit" and not compiled.suppressTrigger then self:executePayload(e.x,e.y,compiled.payload,focusIndex,e) end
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
  if e.deathProcessed then return end
  e.deathProcessed=true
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
  self:effectBurst(e.isBoss and "masterwork" or "impact",e.x,e.y,e.isBoss and 190 or e.radius*4,0.42)
  self:combatBurst(e.isBoss and "boss_phase" or "hit_spark",e.x,e.y,e.isBoss and 230 or e.radius*5,e.isBoss and 0.70 or 0.22,0)
  if e.isBoss then self:addShake(1); self:addFlash(C.colors.brassLight,0.55) end
end

function Combat:executePayload(x,y,payload,focusIndex,target)
  if not payload then return end
  if payload.condition=="wet" and not ((target and target.wet>0) or self.materials:isWet(x,y)) then return end
  local payloadForm=payload.form or "pulse"
  local payloadVectors=payload.vectors or {}
  local payloadRanges={needle=420,mortar=320,familiar=360,beam=420,pulse=48,blade=54}
  local payloadRange=payloadRanges[payloadForm] or 48
  if payloadForm=="pulse" or payloadForm=="blade" then payloadRange=payloadRange*(payload.areaMultiplier or 1) end
  local compiled={form=payloadForm,element=payload.element,vectors=payloadVectors,utilities=payload.utilities or {},damage=payload.damage or 8,area=payload.areaMultiplier or 1,reach=1,range=payloadRange,projectileCount=1+math.floor(payloadVectors.split or 0),pierce=math.floor(payloadVectors.pierce or 0),repeatCount=1,reactionPower=1,trigger=nil,payload={},utilityRadius=1,forcePower=1,familiarDuration=1,suppressTrigger=true}
  if payload.form then
    self:executeAction(x,y,target and target.x or x+1,target and target.y or y,compiled,focusIndex,1)
  elseif target and target.hp>0 then
    self:damageEnemy(target,payload.damage or 8,focusIndex,payload.element,x,y,{reactionPower=1,area=payload.areaMultiplier or 1,suppressTrigger=true})
    self:applyUtilities(target.x,target.y,payload.utilities or {},focusIndex,compiled)
  else
    self:areaAction(x,y,48*(payload.areaMultiplier or 1),payload.damage or 8,payload.element,focusIndex,compiled)
  end

  local jumpCount=math.floor((payload.vectors and payload.vectors.chain) or 0)
  if jumpCount<=0 then return end
  local hit={}
  if target then hit[target]=true end
  local last=target
  local lastX,lastY=target and target.x or x,target and target.y or y
  for _=1,jumpCount do
    local nextTarget,best=nil,165^2
    for _,enemy in ipairs(self.enemies) do
      local d2=U.distance2(lastX,lastY,enemy.x,enemy.y)
      if enemy.hp>0 and not hit[enemy] and d2<best then nextTarget,best=enemy,d2 end
    end
    if not nextTarget then break end
    hit[nextTarget]=true
    local chainElement=payload.chainElement or payload.element
    self:damageEnemy(nextTarget,payload.chainDamage or (payload.damage or 8)*0.72,focusIndex,chainElement,lastX,lastY,{reactionPower=1,area=0.75,suppressTrigger=true,suppressConduction=true})
    self.particles[#self.particles+1]={kind="line",x=lastX,y=lastY,x2=nextTarget.x,y2=nextTarget.y,life=0.18,maxLife=0.18,color=self:elementColor(chainElement),width=3}
    last=nextTarget
    lastX,lastY=last.x,last.y
  end
end

function Combat:overload(focus,index)
  local data=Data.foci[focus.id]
  focus.strain=0
  focus.overload=1.8
  self.stats.surgeOverloads=self.stats.surgeOverloads+1
  self.run.stats.overloads=self.run.stats.overloads+1
  self.game.audio:play("overload",0.8+index*0.04)
  self:addShake(0.42)
  self:addFlash(C.colors.magenta,0.28)
  self.telegraphs[#self.telegraphs+1]={kind="circle",x=self.run.player.x,y=self.run.player.y,radius=74,time=0.8,damage=0,owner="player",effect="overload",focusIndex=index,color=data.color}
  if self.run.rulesVersion~=2 and self.run.weaver=="kest" then self.run.bank=self.run.bank+4; self.run.player.powerBuff=3 end
end

function Combat:updateProjectiles(dt)
  for i=#self.projectiles,1,-1 do
    local p=self.projectiles[i]
    p.age=p.age+dt
    p.life=p.life-dt
    local progress=U.clamp(p.travel/p.maxRange,0,1)
    if p.orbit and not p.returned then p.heading=p.heading+dt*3.2*(1-progress) end
    if p.seek then
      local target=self:nearestEnemy(p.x,p.y,170)
      if target then p.heading=p.heading+angleDelta(p.heading,U.angleTo(p.x,p.y,target.x,target.y))*math.min(1,dt*4.8) end
    end
    if p.returner and not p.returned and progress>=0.52 then
      p.returned=true
      p.hit={}
      p.heading=U.angleTo(p.x,p.y,self.run.player.x,self.run.player.y)
    end
    if p.returned then p.heading=p.heading+angleDelta(p.heading,U.angleTo(p.x,p.y,self.run.player.x,self.run.player.y))*math.min(1,dt*7) end
    local launchEase=0.56+0.54*smoothstep(progress/0.18)
    local endEase=progress>0.78 and (1-0.48*smoothstep((progress-0.78)/0.22)) or 1
    local speed=p.baseSpeed*launchEase*endEase
    local sway=math.sin(p.age*7.5+p.curvePhase)*p.curveStrength*(1-progress)
    p.vx=math.cos(p.heading)*speed+math.cos(p.heading+math.pi/2)*sway
    p.vy=math.sin(p.heading)*speed+math.sin(p.heading+math.pi/2)*sway
    local stepX,stepY=p.vx*dt,p.vy*dt
    p.x,p.y=p.x+stepX,p.y+stepY
    p.travel=p.travel+U.length(stepX,stepY)
    for _,e in ipairs(self.enemies) do
      if e.hp>0 and not p.hit[e] and U.distance2(p.x,p.y,e.x,e.y)<(p.radius+e.radius)^2 then
        p.hit[e]=true
        self:damageEnemy(e,p.damage,p.focusIndex,p.element,p.x-stepX,p.y-stepY,p.compiled)
        p.pierce=p.pierce-1
        if p.pierce<0 then
          if p.returner and not p.returned then
            p.returned=true
            p.hit={}
            p.pierce=0
            p.heading=U.angleTo(p.x,p.y,self.run.player.x,self.run.player.y)
          else
            p.expired=true
          end
          break
        end
      end
    end
    if p.travel>=p.maxRange or p.life<=0 or p.x<0 or p.y<0 or p.x>C.virtualWidth or p.y>C.virtualHeight then p.expired=true end
    if p.expired then
      if p.compiled and p.compiled.programV2 and (p.travel>=p.maxRange or p.life<=0) then self:spellEvent(p.compiled,"on_expire",p.x,p.y,p.focusIndex) end
      if p.mortar then
        local compiled=p.compiled and p.compiled.programV2 and p.compiled or {element=p.element,reactionPower=1,utilities={},area=p.area or 1}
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
    if self.run.ended then return end
    local e=self.enemies[i]
    if e.hp<=0 then table.remove(self.enemies,i) else
      e.hitFlash=math.max(0,(e.hitFlash or 0)-dt)
      e.wet=math.max(0,(e.wet or 0)-dt)
      e.chilled=math.max(0,(e.chilled or 0)-dt)
      e.frozen=math.max(0,(e.frozen or 0)-dt)
      e.acid=math.max(0,(e.acid or 0)-dt*0.04)
      e.conducted=math.max(0,(e.conducted or 0)-dt)
      e.burning=math.max(0,(e.burning or 0)-dt)
      e.acidTime=math.max(0,(e.acidTime or 0)-dt)
      e.dotClock=(e.dotClock or 0)-dt
      if e.dotClock<=0 and ((e.burning or 0)>0 or (e.acidTime or 0)>0) then
        local dot=(e.burning or 0)>0 and (e.burnPower or 2.4) or 0
        dot=dot+((e.acidTime or 0)>0 and (e.acidPower or 2.0) or 0)
        self:damageEnemy(e,dot,nil,(e.burning or 0)>0 and "ember" or "acid",nil,nil,{suppressElement=true,suppressTrigger=true,suppressStatus=true})
        e.dotClock=0.72
      end
      if e.hp>0 then
        e.skillClock=(e.skillClock or 0)-dt
        local oldX=e.x
        if e.isBoss then self:updateBoss(e,dt) else self:updateEnemyBehavior(e,dt) end
        self:updateFacing(e,e.x-oldX)
        if U.distance2(p.x,p.y,e.x,e.y)<(p.radius+e.radius)^2 and (e.contactClock or 0)<=0 then
          self:damagePlayer(e.damage,e.name or e.data.name,"enemy")
          e.contactClock=0.45
        end
        e.contactClock=math.max(0,(e.contactClock or 0)-dt)
      end
    end
  end
end

function Combat:updateEnemyBehavior(e,dt)
  local p=self.run.player
  local nx,ny=U.normalize(p.x-e.x,p.y-e.y)
  local speed=e.speed*(e.frozen>0 and 0.20 or ((e.chilled or 0)>0 and 0.65 or 1))
  if e.behavior=="burst" then speed=speed*(0.45+0.75*math.max(0,math.sin(self.elapsed*3+e.x))) end
  if e.behavior=="charge" then
    if (e.chargeWindup or 0)>0 then
      e.chargeWindup=e.chargeWindup-dt
      speed=speed*0.16
      if e.chargeWindup<=0 then
        e.charge=0.55
        self.game.audio:play("enemy_attack",0.92)
        self:combatBurst("enemy_charge",e.x+e.chargeDirX*28,e.y+e.chargeDirY*28,96,0.24,math.atan2(e.chargeDirY,e.chargeDirX),true)
        self:addShake(0.09)
      end
    elseif e.charge>0 then
      e.charge=e.charge-dt
      nx,ny=e.chargeDirX or nx,e.chargeDirY or ny
      speed=speed*2.55
    elseif e.skillClock<=0 then
      e.chargeWindup=0.58
      e.chargeDirX,e.chargeDirY=nx,ny
      e.skillClock=3.0
      self.game.audio:play("charge",0.86)
    end
  end
  if e.behavior=="ranged_acid" then
    if (e.attackWindup or 0)>0 then
      e.attackWindup=e.attackWindup-dt
      speed=speed*0.42
      if e.attackWindup<=0 then
        self:spawnEnemyProjectile(e.x,e.y,e.attackTargetX,e.attackTargetY,150,8,"acid")
        self.game.audio:play("enemy_attack",1.08)
        self:combatBurst("enemy_bolt",e.x,e.y,58,0.18,U.angleTo(e.x,e.y,e.attackTargetX,e.attackTargetY),true)
        self:addShake(0.055)
      end
    elseif e.skillClock<=0 then
      e.attackWindup=0.52
      e.attackTargetX,e.attackTargetY=p.x,p.y
      e.skillClock=2.0
      self.game.audio:play("charge",1.08)
    end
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
  if e.behavior=="repel" and e.skillClock<=0 and U.distance2(e.x,e.y,p.x,p.y)<150^2 then
    self.telegraphs[#self.telegraphs+1]={kind="circle",x=e.x,y=e.y,radius=95,time=0.8,maxTime=0.8,damage=8,owner="enemy",effect="repel",color=C.colors.danger}; e.skillClock=3.2
    self.game.audio:play("charge",0.76)
  end
  if e.behavior=="thaw" and e.skillClock<=0 then self.materials:applyElement(e.x,e.y,"ember",0.6,"enemy",65); e.skillClock=2.2 end
  if e.behavior=="feed_fire" then local dom=self.materials:dominant(e.x,e.y); if dom=="fire" then e.speed=e.data.speed*1.5 end end
end

function Combat:updateBoss(e,dt)
  local ratio=e.hp/e.maxHp
  local nextPhase=ratio>0.66 and 1 or (ratio>0.33 and 2 or 3)
  if nextPhase~=(e.phase or 1) then
    e.phase=nextPhase
    self:combatBurst("boss_phase",e.x,e.y,230,0.72,0,true)
    self:addShake(0.82)
    self:addFlash(C.colors.danger,0.42)
    self.game.audio:play("boss_slam",0.80+e.phase*0.08)
  else e.phase=nextPhase end
  local p=self.run.player
  local nx,ny=U.normalize(p.x-e.x,p.y-e.y)
  e.x=U.clamp(e.x+nx*e.speed*dt,100,C.virtualWidth-100)
  e.y=U.clamp(e.y+ny*e.speed*dt,80,C.virtualHeight-100)
  if e.skillClock<=0 then
    local kind=e.phase==1 and "cone" or (e.phase==2 and "circle" or "line")
    self.telegraphs[#self.telegraphs+1]={kind=kind,x=e.x,y=e.y,tx=p.x,ty=p.y,radius=kind=="circle" and 130 or 70,time=1.15,maxTime=1.15,damage=e.damage*(0.8+e.phase*0.2),owner="enemy",effect=e.id,color=C.colors.danger,boss=true}
    self.game.audio:play("danger",0.82+e.phase*0.08)
    e.skillClock=math.max(1.2,3.1-e.phase*0.4)
  end
end

function Combat:spawnEnemyProjectile(x,y,tx,ty,speed,damage,material)
  if #self.enemyProjectiles>=C.maxEnemyProjectiles then return end
  local heading=U.angleTo(x,y,tx,ty)
  local maxRange=math.min(460,math.max(300,U.length(tx-x,ty-y)+70))
  self.enemyProjectiles[#self.enemyProjectiles+1]={x=x,y=y,heading=heading,baseSpeed=speed,vx=math.cos(heading)*speed*0.52,vy=math.sin(heading)*speed*0.52,radius=6,damage=damage,material=material,life=4,age=0,travel=0,maxRange=maxRange,curvePhase=love.math.random()*math.pi*2}
end

function Combat:updateEnemyProjectiles(dt)
  local p=self.run.player
  for i=#self.enemyProjectiles,1,-1 do
    if self.run.ended then return end
    local b=self.enemyProjectiles[i]
    b.age=b.age+dt
    b.life=b.life-dt
    local progress=U.clamp(b.travel/b.maxRange,0,1)
    local speed=b.baseSpeed*(0.52+0.56*smoothstep(progress/0.22))*(progress>0.82 and (1-0.38*smoothstep((progress-0.82)/0.18)) or 1)
    local sway=math.sin(b.age*5.6+b.curvePhase)*16*(1-progress)
    b.vx=math.cos(b.heading)*speed+math.cos(b.heading+math.pi/2)*sway
    b.vy=math.sin(b.heading)*speed+math.sin(b.heading+math.pi/2)*sway
    local dx,dy=b.vx*dt,b.vy*dt
    b.x,b.y=b.x+dx,b.y+dy
    b.travel=b.travel+U.length(dx,dy)
    if U.distance2(b.x,b.y,p.x,p.y)<(b.radius+p.radius)^2 then
      self:damagePlayer(b.damage,b.material.." projectile","enemy")
      self.materials:deposit(b.x,b.y,b.material,0.5,"enemy",22)
      b.life=0
    end
    if b.life<=0 or b.travel>=b.maxRange or b.x<0 or b.y<0 or b.x>C.virtualWidth or b.y>C.virtualHeight then table.remove(self.enemyProjectiles,i) end
  end
end

function Combat:updateTelegraphs(dt)
  for i=#self.telegraphs,1,-1 do
    if self.run.ended then return end
    local t=self.telegraphs[i]
    t.time=t.time-dt
    if t.time<=0 then
      if t.effect=="overload" then
        local focus=self.run.foci[t.focusIndex]
        local overloadForm=focus.compiled and focus.compiled.trigger=="on_overload" and focus.compiled.payload.form or "pulse"
        self:beginFocusCastAnimation(focus,overloadForm)
        if focus.compiled.version==2 then self:programOverload(focus,t.focusIndex,t.x,t.y)
        elseif focus.id=="shield" then self.run.player.ward=math.min(self.run.player.maxWard,self.run.player.ward+22)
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
        local resolveX=t.kind=="circle" and t.x or (t.tx or t.x)
        local resolveY=t.kind=="circle" and t.y or (t.ty or t.y)
        self.materials:deposit(resolveX,resolveY,material,0.6,"enemy",50)
        self:effectBurst("danger",resolveX,resolveY,t.kind=="circle" and t.radius*1.8 or 92,0.30)
        if t.kind=="circle" then
          self:combatBurst("boss_slam",t.x,t.y,t.radius*2.55,0.38,0,true)
        elseif t.kind=="line" then
          local mx,my=(t.x+t.tx)/2,(t.y+t.ty)/2
          self:combatBurst("boss_beam",mx,my,U.length(t.tx-t.x,t.ty-t.y),0.32,U.angleTo(t.x,t.y,t.tx,t.ty),true)
        else
          local angle=U.angleTo(t.x,t.y,t.tx,t.ty)
          self:combatBurst("enemy_charge",t.x+math.cos(angle)*80,t.y+math.sin(angle)*80,170,0.32,angle,true)
        end
        self.game.audio:play(t.boss and "boss_slam" or "enemy_attack",t.kind=="line" and 1.12 or 0.86)
        self:addShake(t.boss and 0.92 or 0.32)
        self:addFlash(C.colors.danger,t.boss and 0.36 or 0.16)
      end
      table.remove(self.telegraphs,i)
    end
  end
end

function Combat:fieldDamage(x,y,radius,damage,owner,cause)
  if self.run.ended then return end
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
  if self.run.ended or p.hp<=0 then return end
  if p.invuln>0 then return end
  local wardBefore=p.ward
  local reduction=(p.stats.armor or 0)/((p.stats.armor or 0)+100)
  amount=amount*(1-U.clamp(reduction,0,0.65))
  if p.ward>0 then local absorbed=math.min(p.ward,amount); p.ward=p.ward-absorbed; amount=amount-absorbed end
  if amount>0 then p.hp=p.hp-amount end
  p.hitSquash=1
  p.wardDelay=4; p.invuln=0.22
  self:addShake(wardBefore>0 and 0.38 or 0.62)
  self:addFlash(C.colors.danger,wardBefore>0 and 0.18 or 0.34)
  self.run.stats.damageTaken=self.run.stats.damageTaken+amount
  self.run.deathLog[#self.run.deathLog+1]={time=self.elapsed,cause=cause,owner=owner,amount=amount,hp=p.hp}
  while #self.run.deathLog>8 do table.remove(self.run.deathLog,1) end
  if wardBefore>0 and p.ward<=0 then self.game.audio:play("ward",0.9); self:effectBurst("ward",p.x,p.y,92,0.28) end
  if amount>0 then self.game.audio:play("hurt",0.9); self:effectBurst("danger",p.x,p.y,58,0.18) end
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
  if self.run.ended or self.run.player.hp<=0 then return end
  local p=self.run.player
  local xpScale=1+(Data.weavers[self.run.weaver].mods.xp or 0)
  p.xp=p.xp+value*xpScale; self.run.bank=self.run.bank+value; self.run.stats.aetherCollected=self.run.stats.aetherCollected+value
  self.game.audio:play("pickup",0.94+math.min(0.18,value*0.04))
  while p.xp>=p.xpNext do
    p.xp=p.xp-p.xpNext; p.level=p.level+1; p.xpNext=8+4*p.level+math.floor(0.35*p.level*p.level)
    self.game:queueLevelUp()
  end
end

function Combat:updateEffects(dt)
  self.shake=math.max(0,(self.shake or 0)-dt*2.8)
  self.shakeClock=(self.shakeClock or 0)+dt
  self.hitShakeCooldown=math.max(0,(self.hitShakeCooldown or 0)-dt)
  self.flash=math.max(0,(self.flash or 0)-dt*4.8)
  self:updateFocusCastAnimations(dt)
  for _,focus in ipairs(self.run.foci) do focus.castPulse=math.max(0,(focus.castPulse or 0)-dt*5.5) end
  for i=#self.particles,1,-1 do local p=self.particles[i]; p.life=p.life-dt; if p.life<=0 then table.remove(self.particles,i) end end
  for i=#self.floaters,1,-1 do local f=self.floaters[i]; f.life=f.life-dt; f.y=f.y-dt*18; if f.life<=0 then table.remove(self.floaters,i) end end
  if self.run.player.powerBuff then self.run.player.powerBuff=math.max(0,self.run.player.powerBuff-dt) end
end

function Combat:burst(x,y,radius,color,count)
  self.particles[#self.particles+1]={kind="burst",x=x,y=y,radius=radius,life=0.35,maxLife=0.35,color=color,count=count or 8}
end

function Combat:effectBurst(effect,x,y,size,duration)
  if #self.particles>=220 then return end
  self.particles[#self.particles+1]={kind="effect",effect=effect,x=x,y=y,radius=size,life=duration or 0.25,maxLife=duration or 0.25,color=C.colors.text}
end

function Combat:combatBurst(effect,x,y,size,duration,rotation,enemy)
  if #self.particles>=220 then return end
  self.particles[#self.particles+1]={kind="combat_effect",effect=effect,x=x,y=y,radius=size,rotation=rotation or 0,enemy=enemy,life=duration or 0.25,maxLife=duration or 0.25,color=C.colors.text}
end

function Combat:worldCameraTransform()
  local scale=self.map and (self.map.viewportScale or 1) or 1
  local viewportWidth=self.map and self.map.viewportWidth or C.worldViewportWidth
  local viewportHeight=self.map and self.map.viewportHeight or C.worldViewportHeight
  local worldWidth=self.map and self.map.logicalWidth or C.virtualWidth
  local worldHeight=self.map and self.map.logicalHeight or C.virtualHeight
  local minX=viewportWidth-worldWidth*scale
  local minY=viewportHeight-worldHeight*scale
  local p=self.run.player
  local x=U.clamp(viewportWidth*0.5-p.x*scale,minX,0)
  local y=U.clamp(viewportHeight*0.5-p.y*scale,minY,0)
  return x,y,scale
end
function Combat:cameraOffset()
  local strength=self.game.profile.settings.shake or 0.35
  if strength<=0 or (self.shake or 0)<=0 then return 0,0 end
  local amplitude=2.67*strength*self.shake
  local clock=self.shakeClock or self.elapsed
  return math.sin(clock*91.7+0.8)*amplitude,math.sin(clock*73.1+2.4)*amplitude*0.72
end

function Combat:checkWaveEnd(dt)
  if not self.active or self.run.ended or (self.run.pendingInsights or 0)>0 then return end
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

function Combat:drawWorld()
  local arena=Data.arenas[self.run.arena]
  local cameraX,cameraY,cameraScale=self:worldCameraTransform()
  love.graphics.push()
  love.graphics.translate(cameraX,cameraY)
  love.graphics.scale(cameraScale,cameraScale)
  local illustrated=self.game.assets and self.game.assets:drawArena(self.run.arena,0,0,C.virtualWidth,C.virtualHeight,1)
  UI.setColor(arena.colors[2],illustrated and 0.10 or 0.65)
  local left,top,right,bottom=self:arenaBounds()
  love.graphics.rectangle("fill",left,top,right-left,bottom-top,18,18)
  UI.setColor(C.colors.brass,illustrated and 0.42 or 0.25)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line",left,top,right-left,bottom-top,18,18)
  self:drawArenaAmbience()
  self.materials:draw(self.game.profile.settings.playerEffects or 0.72,self.game.assets)
  self:drawPickups()
  self:drawEnemies()
  self:drawProjectiles()
  self:drawTelegraphs()
  self:drawPlayer()
  self:drawParticles()
  if self.map and self.map.drawInteractive then self.map:drawInteractive(self.game.assets) end
  love.graphics.pop()
end

function Combat:drawUI()
  self:drawScreenEffects()
  self:drawHUD()
end

function Combat:draw()
  self:drawWorld()
  self:drawUI()
end
function Combat:drawScreenEffects()
  local flashSetting=self.game.profile.settings.flashes or 1
  if self.flash>0 and flashSetting>0 then
    local color=self.flashColor or C.colors.text
    love.graphics.setColor(color[1],color[2],color[3],self.flash*flashSetting*0.12)
    love.graphics.rectangle("fill",0,0,C.virtualWidth,C.virtualHeight)
  end
  local hit=self.run.player.hitSquash or 0
  if hit>0 and flashSetting>0 then
    local alpha=hit*flashSetting*0.22
    love.graphics.setColor(C.colors.danger[1],C.colors.danger[2],C.colors.danger[3],alpha)
    love.graphics.rectangle("fill",0,0,C.virtualWidth,18)
    love.graphics.rectangle("fill",0,C.virtualHeight-18,C.virtualWidth,18)
    love.graphics.rectangle("fill",0,18,18,C.virtualHeight-36)
    love.graphics.rectangle("fill",C.virtualWidth-18,18,18,C.virtualHeight-36)
  end
end

function Combat:drawArenaAmbience()
  if not self.game.assets then return end
  local effect=self.run.arena=="archive" and "steam" or (self.run.arena=="garden" and "acid" or "impact")
  for i=1,7 do
    local angle=i*2.399+self.elapsed*0.035
    local radius=285+(i%3)*48
    local x=C.virtualWidth/2+math.cos(angle)*radius*1.48
    local y=C.virtualHeight/2+math.sin(angle)*radius*0.82
    local pulse=0.045+0.035*(0.5+0.5*math.sin(self.elapsed*1.3+i))
    self.game.assets:drawImpact(effect,x,y,36+(i%2)*18,angle,pulse)
  end
end

-- Preserve the established on-screen art size without changing camera or combat geometry.
function Combat:spriteScale()
  local _,_,cameraScale=self:worldCameraTransform()
  return 0.5/cameraScale
end

function Combat:drawPlayer()
  local p=self.run.player
  local spriteScale=self:spriteScale()
  local motion=p.animMove or 0
  local phase=p.animClock or 0
  local stride=math.abs(math.sin(phase))
  local idle=math.sin(phase*0.75)
  local hit=p.hitSquash or 0
  local scaleX=1+motion*stride*0.10+(1-motion)*idle*0.018+hit*0.18
  local scaleY=1-motion*stride*0.085-(1-motion)*idle*0.014-hit*0.15
  local bob=motion*stride*3+(1-motion)*idle*0.7-hit*1.5
  local rotation=(p.animLean or 0)+motion*math.sin(phase)*0.018
  UI.setColor(C.colors.background,0.72)
  love.graphics.ellipse("fill",p.x,p.y+p.radius+5,p.radius*(1.35+stride*motion*0.12),p.radius*0.62)
  if self.game.assets then self.game.assets:drawFieldStatus("player",p.x,p.y+7,62,-self.elapsed*0.15,0.34) end
  local drawn=self.game.assets and self.game.assets:drawWeaver(self.run.weaver,p.x,p.y+(p.radius+15-bob)*spriteScale,78*spriteScale,p.invuln>0 and 0.82 or 1,(p.facing or 1)<0,scaleX,scaleY,rotation)
  if not drawn then
    UI.setColor(Data.weavers[self.run.weaver].color)
    love.graphics.circle("fill",p.x,p.y,p.radius)
    UI.setColor(C.colors.cyan)
    love.graphics.polygon("fill",p.x,p.y-p.radius-8,p.x-5,p.y-p.radius+1,p.x+5,p.y-p.radius+1)
  end
  for i,focus in ipairs(self.run.foci) do
    local angle=self.elapsed*0.55+(i-1)*math.pi*2/math.max(1,#self.run.foci)
    local r=(34+((i-1)%2)*8)*spriteScale
    local x,y=p.x+math.cos(angle)*r,p.y+math.sin(angle)*r
    local focusAlpha=focus.overload>0 and 0.35 or 1
    local readySoon=(focus.cooldown or 0)>0 and focus.cooldown<0.24 and focus.mana>=(focus.compiled and focus.compiled.mana or math.huge)
    if self.game.assets and (readySoon or (focus.castPulse or 0)>0) then
      local pulse=readySoon and (1-focus.cooldown/0.24) or focus.castPulse
      self.game.assets:drawCombatEffect("focus_charge",x,y,(34+pulse*20)*spriteScale,-self.elapsed*2.2,pulse*0.42*(self.game.profile.settings.playerEffects or 0.72))
    end
    local focusDrawn=self.game.assets and self.game.assets:drawFocus(focus.id,x,y,25*spriteScale,focusAlpha,-angle*0.08,focus.castFrame)
    if not focusDrawn then UI.setColor(Data.foci[focus.id].color,focusAlpha); love.graphics.circle("fill",x,y,6) end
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
end

function Combat:drawEnemyStatus(e)
  local x,y,r=e.x,e.y,e.radius
  if not self.game.assets then return end
  if e.elite then self.game.assets:drawFieldStatus("elite",x,y+r*0.35,r*4.6,-self.elapsed*0.22,0.34) end
  local statusY=y-r-7
  if e.wet>0 then self.game.assets:drawFieldStatus("wet",x-r*0.58,statusY,25,0,0.86) end
  if e.frozen>0 then self.game.assets:drawFieldStatus("frozen",x,statusY,29,0,0.90) end
  if (e.acidTime or 0)>0 then self.game.assets:drawFieldStatus("acid",x+r*0.58,statusY,26,self.elapsed*0.12,0.84) end
end

function Combat:drawEnemies()
  local spriteScale=self:spriteScale()
  for _,e in ipairs(self.enemies) do if e.hp>0 then
    if self.game.assets then
      if e.isBoss then
        self.game.assets:drawCombatEffect("boss_phase",e.x,e.y,170+e.phase*18+math.sin(self.elapsed*2.2)*7,self.elapsed*0.12,0.13+e.phase*0.025)
      elseif e.elite then
        self.game.assets:drawCombatEffect("elite_aura",e.x,e.y,e.radius*4.8,-self.elapsed*0.35,0.24)
      end
      if (e.chargeWindup or 0)>0 then
        local progress=1-U.clamp(e.chargeWindup/0.58,0,1)
        local angle=math.atan2(e.chargeDirY or 0,e.chargeDirX or 1)
        self.game.assets:drawCombatEffect("enemy_charge",e.x+math.cos(angle)*32,e.y+math.sin(angle)*32,72+progress*42,angle,0.18+progress*0.34)
        UI.setColor(C.colors.danger,0.45+progress*0.35); love.graphics.line(e.x,e.y,e.x+math.cos(angle)*92,e.y+math.sin(angle)*92)
      elseif (e.attackWindup or 0)>0 then
        local progress=1-U.clamp(e.attackWindup/0.52,0,1)
        local angle=U.angleTo(e.x,e.y,e.attackTargetX or e.x+1,e.attackTargetY or e.y)
        self.game.assets:drawCombatEffect("enemy_bolt",e.x,e.y,34+progress*30,angle,0.16+progress*0.42)
      end
    end
    UI.setColor(C.colors.danger,0.48)
    love.graphics.setLineWidth(e.elite and 3 or 2)
    love.graphics.arc("line","open",e.x,e.y+2,e.radius+4,0,math.pi)
    local drawn=false
    if self.game.assets then
      local pace=(5.2+math.min(e.speed,110)*0.035)*(e.frozen>0 and 0.45 or 1)
      local phase=self.elapsed*pace+(e.animPhase or 0)
      local stride=math.abs(math.sin(phase))
      local hit=e.hitFlash>0 and 1 or 0
      local scaleX=1+stride*0.075+hit*0.14
      local scaleY=1-stride*0.065-hit*0.13
      local bob=stride*2.2-hit*1.2
      local rotation=math.sin(phase)*0.022
      if e.isBoss or self.game.assets.specialistBossIndex[e.id] then
        local size=e.isBoss and math.max(160,e.radius*2.9) or math.max(92,e.radius*6.4)
        local anchorY=e.y+(e.radius+(e.isBoss and 50 or 14)-bob)*spriteScale
        drawn=self.game.assets:drawSpecialistBoss(e.id,e.x,anchorY,size*spriteScale,1,(e.facing or 1)<0,scaleX,scaleY,rotation)
      else
        drawn=self.game.assets:drawEnemy(e.id,e.x,e.y+(e.radius+10-bob)*spriteScale,math.max(50,e.radius*4.8)*spriteScale,1,(e.facing or 1)<0,scaleX,scaleY,rotation)
      end
    end
    if not drawn then self:drawEnemyShape(e) end
    self:drawEnemyStatus(e)
    if e.elite or e.isBoss then UI.bar(e.x-e.radius,e.y-e.radius-9,e.radius*2,4,e.hp,e.maxHp,e.isBoss and C.colors.danger or C.colors.brassLight) end
  end end
end

function Combat:drawProjectiles()
  for _,p in ipairs(self.projectiles) do
    local progress=U.clamp((p.travel or 0)/(p.maxRange or 1),0,1)
    local arc=p.mortar and math.sin(progress*math.pi)*28 or 0
    local drawn=self.game.assets and self.game.assets:drawEffect(self.game.assets:effectForElement(p.element),p.x,p.y-arc,math.max(32,(p.radius or 4)*6),math.atan2(p.vy,p.vx),self.game.profile.settings.playerEffects or 0.72)
    if not drawn then UI.setColor(p.color or C.colors.teal,self.game.profile.settings.playerEffects or 0.72); love.graphics.circle("fill",p.x,p.y-arc,p.radius or 4) end
  end
  for _,b in ipairs(self.enemyProjectiles) do
    local angle=math.atan2(b.vy,b.vx)
    UI.setColor(C.colors.danger,0.42); love.graphics.setLineWidth(math.max(2,b.radius*0.8)); love.graphics.line(b.x-math.cos(angle)*16,b.y-math.sin(angle)*16,b.x,b.y)
    local drawn=self.game.assets and self.game.assets:drawCombatEffect("enemy_bolt",b.x,b.y,44,angle,0.88)
    if not drawn then UI.setColor(C.colors.danger); love.graphics.circle("fill",b.x,b.y,b.radius); UI.setColor(C.colors.text); love.graphics.circle("line",b.x,b.y,b.radius+2) end
  end
end

function Combat:drawPickups()
  local clusters={}
  if #self.pickups<=40 then
    for _,a in ipairs(self.pickups) do clusters[#clusters+1]={x=a.x,y=a.y,value=a.value,count=1} end
  else
    local buckets={}
    for _,a in ipairs(self.pickups) do
      local key=math.floor(a.x/62)..":"..math.floor(a.y/62)
      local bucket=buckets[key]
      if not bucket then bucket={x=0,y=0,value=0,count=0}; buckets[key]=bucket end
      bucket.x=bucket.x+a.x*a.value; bucket.y=bucket.y+a.y*a.value; bucket.value=bucket.value+a.value; bucket.count=bucket.count+1
    end
    for _,bucket in pairs(buckets) do bucket.x=bucket.x/bucket.value; bucket.y=bucket.y/bucket.value; clusters[#clusters+1]=bucket end
  end
  for _,a in ipairs(clusters) do
    local size=28+math.min(18,math.sqrt(a.value or 1)*3)
    local drawn=self.game.assets and self.game.assets:drawEffect(self.game.assets.effectIndex.aether,a.x,a.y,size+self.elapsed%1*3,0,0.72)
    if not drawn then UI.setColor(C.colors.cyan); love.graphics.circle("fill",a.x,a.y,4) end
    if (a.count or 1)>2 then
      love.graphics.setFont(self.game.fonts.small); UI.setColor(C.colors.text,0.9); love.graphics.printf("×"..a.count,a.x+6,a.y-7,34,"left"); love.graphics.setFont(self.game.fonts.normal)
    end
  end
end

function Combat:drawTelegraphs()
  for _,t in ipairs(self.telegraphs) do
    local alpha=0.35+0.35*math.abs(math.sin(t.time*12))
    local progress=1-U.clamp(t.time/(t.maxTime or (t.effect=="overload" and 0.8 or 1.15)),0,1)
    if t.effect=="overload" and self.game.assets then self.game.assets:drawFieldStatus("target",t.x,t.y,t.radius*2.35,-self.elapsed*0.3,alpha*0.58) end
    if t.owner=="enemy" and self.game.assets then
      if t.kind=="circle" then self.game.assets:drawFieldStatus("hostile",t.x,t.y,t.radius*2.35,self.elapsed*0.08,0.16+progress*0.34)
      elseif t.kind=="line" then
        local mx,my=(t.x+t.tx)/2,(t.y+t.ty)/2
        self.game.assets:drawCombatEffect("boss_beam",mx,my,U.length(t.tx-t.x,t.ty-t.y),U.angleTo(t.x,t.y,t.tx,t.ty),0.05+progress*0.16)
      elseif t.kind=="cone" then
        local angle=U.angleTo(t.x,t.y,t.tx,t.ty)
        self.game.assets:drawCombatEffect("enemy_charge",t.x+math.cos(angle)*76,t.y+math.sin(angle)*76,155,angle,0.05+progress*0.14)
        for marker=1,3 do local d=48+marker*48; self.game.assets:drawFieldStatus("hostile",t.x+math.cos(angle)*d,t.y+math.sin(angle)*d,62+marker*8,angle,0.10+progress*0.22) end
      end
    end
    UI.setColor(t.color or C.colors.danger,alpha)
    love.graphics.setLineWidth(3)
    if t.kind=="circle" then
      love.graphics.circle("line",t.x,t.y,t.radius)
    elseif t.kind=="line" then
      local nx,ny=U.normalize(-(t.ty-t.y),t.tx-t.x)
      UI.setColor(t.color or C.colors.danger,alpha*0.20); love.graphics.setLineWidth(18); love.graphics.line(t.x,t.y,t.tx,t.ty)
      UI.setColor(t.color or C.colors.danger,alpha); love.graphics.setLineWidth(2.5)
      love.graphics.line(t.x+nx*12,t.y+ny*12,t.tx+nx*12,t.ty+ny*12)
      love.graphics.line(t.x-nx*12,t.y-ny*12,t.tx-nx*12,t.ty-ny*12)
    elseif t.kind=="cone" then
      local a=U.angleTo(t.x,t.y,t.tx,t.ty)
      local x1,y1=t.x+math.cos(a-0.45)*250,t.y+math.sin(a-0.45)*250
      local x2,y2=t.x+math.cos(a+0.45)*250,t.y+math.sin(a+0.45)*250
      UI.setColor(t.color or C.colors.danger,alpha); love.graphics.setLineWidth(2.5); love.graphics.line(t.x,t.y,x1,y1); love.graphics.line(t.x,t.y,x2,y2)
    end
  end
end

function Combat:drawParticles()
  for _,p in ipairs(self.particles) do
    local alpha=p.life/p.maxLife; UI.setColor(p.color or C.colors.text,alpha*(self.game.profile.settings.playerEffects or 0.72))
    if p.kind=="effect" and self.game.assets then self.game.assets:drawImpact(p.effect,p.x,p.y,p.radius*(0.78+(1-alpha)*0.48),0,alpha*(self.game.profile.settings.playerEffects or 0.72))
    elseif p.kind=="combat_effect" and self.game.assets then self.game.assets:drawCombatEffect(p.effect,p.x,p.y,p.radius*(0.82+(1-alpha)*0.42),p.rotation or 0,alpha*(p.enemy and 1 or (self.game.profile.settings.playerEffects or 0.72)))
    elseif p.kind=="line" then love.graphics.setLineWidth(p.width or 3); love.graphics.line(p.x,p.y,p.x2,p.y2)
    elseif self.game.assets then self.game.assets:drawEffect(self.game.assets:effectForColor(p.color),p.x,p.y,p.radius*(1.25+(1-alpha)*0.75),0,alpha*(self.game.profile.settings.playerEffects or 0.72))
    else love.graphics.circle("line",p.x,p.y,p.radius*(1-alpha*0.3)) end
  end
  for _,f in ipairs(self.floaters) do UI.setColor(f.color or C.colors.text,f.life); love.graphics.printf(f.text,f.x-80,f.y,160,"center") end
end

function Combat:drawHUD()
  local p=self.run.player
  local armor=p.stats.armor or 0
  local armorReduction=U.clamp(armor/(armor+100),0,0.65)
  local pixelHUD=HealthArmorHUD.ready()
  if pixelHUD then HealthArmorHUD.drawValues(self.game,p) end
  if not pixelHUD then
    UI.panel(18,16,258,72)
    UI.bar(32,32,190,18,p.hp,p.maxHp,C.colors.vitality)
    UI.bar(32,58,190,12,p.ward,p.maxWard,C.colors.ward)
    UI.setColor(C.colors.text);love.graphics.print(string.format("%d / %d",math.ceil(p.hp),p.maxHp),100,33)
  end
  local hx,hy,hw,hh=18,16,258,38
  local ax,ay,aw,ah=18,52,258,36
  if pixelHUD then
    hx,hy,hw,hh=HealthArmorHUD.rect(self.game,16,28,160,20)
    ax,ay,aw,ah=HealthArmorHUD.rect(self.game,16,48,160,20)
  end
  UI.queueTooltip(hx,hy,hw,hh,"HEALTH",string.format("%d of %d. Reaching zero ends the run. Your %.0f Armor currently reduces each incoming hit by %.1f%% before Shield absorbs it; reduction is capped at 65%%.",math.ceil(p.hp),p.maxHp,armor,armorReduction*100),360)
  UI.queueTooltip(ax,ay,aw,ah,"ARMOR / SHIELD",string.format("%d of %d. Shield absorbs Armor-reduced damage before Health. After 4 seconds without a hit it regenerates at 8 Shield per second; current recharge delay: %.1fs.",math.ceil(p.ward),p.maxWard,math.max(0,p.wardDelay or 0)),370)
  UI.setColor(C.colors.text); love.graphics.printf("SURGE "..self.run.wave.." OF 12",C.virtualWidth/2-110,18,220,"center")
  UI.setColor(self.timeLeft<=10 and C.colors.danger or C.colors.brassLight); love.graphics.printf(U.formatTime(self.timeLeft),C.virtualWidth/2-80,43,160,"center")
  local timerDetail=self.boss and self.boss.hp>0 and self.timeLeft<=0 and string.format("The timer has expired, but %s is alive. Kill it before 60 seconds of overtime elapse or the Crucible collapses.",self.boss.data.name) or "When this reaches zero, the Surge ends after every pending Insight choice is resolved. On boss Surges, a living boss forces up to 60 seconds of overtime."
  UI.queueTooltip(C.virtualWidth/2-110,14,220,52,"SURGE TIMER",timerDetail,370)
  if self.boss and self.boss.hp>0 then
    UI.bar(C.virtualWidth/2-260,72,520,16,self.boss.hp,self.boss.maxHp,C.colors.danger)
    UI.setColor(C.colors.text); love.graphics.printf(self.boss.data.name.." — PHASE "..self.boss.phase,C.virtualWidth/2-260,91,520,"center")
    local phaseKinds={"cone","circle","line"}
    local bossInterval=math.max(1.2,3.1-self.boss.phase*0.4)
    local bossMultiplier=0.8+self.boss.phase*0.2
    UI.queueTooltip(C.virtualWidth/2-260,72,520,42,self.boss.data.name,string.format("%.0f / %.0f HP. Phase %d uses a %s telegraph every %.1fs at %.1f× its current %.0f contact damage. Resolved attacks deposit %s. Defeat drops 35 pickups worth 2 Aether each and adds one Seal.",self.boss.hp,self.boss.maxHp,self.boss.phase,phaseKinds[self.boss.phase],bossInterval,bossMultiplier,self.boss.damage,Data.arenas[self.run.arena].material),420)
  end
  UI.panel(18,C.virtualHeight-60,390,42)
  UI.bar(32,C.virtualHeight-44,280,12,p.xp,p.xpNext,C.colors.teal)
  UI.setColor(C.colors.text); love.graphics.print("LEVEL "..p.level,322,C.virtualHeight-49)
  UI.setColor(C.colors.cyan); love.graphics.print("AETHER "..math.floor(self.run.bank),430,C.virtualHeight-46)
  local xpScale=1+(Data.weavers[self.run.weaver].mods.xp or 0)
  UI.queueTooltip(18,C.virtualHeight-60,390,42,"AETHER EXPERIENCE",string.format("%.0f of %d toward the next Insight. Each pickup grants its value × %.2f to this bar. When it fills, combat pauses and you choose one of three fully described upgrades.",p.xp,p.xpNext,xpScale),390)
  UI.queueTooltip(420,C.virtualHeight-60,130,42,"FORGE AETHER",string.format("%.0f banked. Every collected pickup adds its unmodified value here as spendable currency. The same Aether can fund Market offers and rerolls without removing earned Insight XP.",self.run.bank),370)
  local startX=C.virtualWidth-332
  for i=1,C.maxFoci do
    local x=startX+(i-1)*52
    UI.setColor(C.colors.panel2); love.graphics.circle("fill",x,C.virtualHeight-39,19)
    local f=self.run.foci[i]
    if f then
      local iconAlpha=f.overload>0 and 0.35 or 1
      local iconDrawn=self.game.assets and self.game.assets:drawFocus(f.id,x,C.virtualHeight-39,31,iconAlpha,self.elapsed*0.06+i*0.12,f.castFrame)
      if not iconDrawn then UI.setColor(Data.foci[f.id].color,iconAlpha); love.graphics.circle("fill",x,C.virtualHeight-39,12) end
      local fd=Data.foci[f.id]
      UI.setColor(C.colors.brassLight); love.graphics.arc("line","open",x,C.virtualHeight-39,17,-math.pi/2,-math.pi/2+math.pi*2*U.clamp(f.mana/fd.reservoir,0,1))
      local state=f.overload>0 and ("OVERLOADED for "..string.format("%.1fs",f.overload)) or ("Heat "..math.floor(f.strain).." / "..fd.strainLimit)
      local haste=1+(p.stats.haste or 0)
      local stability=1+(p.stats.stability or 0)
      local cadence=(fd.interval+fd.reset/f.compiled.repeatCount)/haste
      local effectiveLimit=fd.strainLimit*stability
      local focusDetail=string.format("%s\n%s\n%s\n%s\nCURRENT CAST: %s\nEvery %.2fs · %.0f Mana per cast · %.0f Heat per cast\nMana %.0f/%.0f · Heat %.0f/%.0f · %s%s",fd.summary,fd.pairs,targetingText[fd.targeting] or fd.targeting,fd.quirk,Formula.explain(f.compiled),cadence,f.compiled.mana,f.compiled.strain,f.mana,fd.reservoir,f.strain,effectiveLimit,state,fd.overloadText and ("\n"..fd.overloadText) or "")
      UI.queueTooltip(x-23,C.virtualHeight-70,46,52,i.." · "..fd.name.." · "..fd.role,focusDetail,450)
    else
      UI.queueTooltip(x-23,C.virtualHeight-70,46,52,"EMPTY FOCUS SLOT","Buy another Focus in the Forge to add an independent automatic cast.",300)
    end
    UI.setColor(C.colors.text); love.graphics.print(i,x-3,C.virtualHeight-67)
  end
  local helpX,helpY=18,98
  if pixelHUD then helpX,helpY=HealthArmorHUD.rect(self.game,16,84,0,0) end
  UI.setColor(C.colors.muted);love.graphics.print("F1 help   Tab Focus detail   F10 skip Surge (prototype)",helpX,helpY)
end

require("src.spell_runtime")(Combat)

return Combat
